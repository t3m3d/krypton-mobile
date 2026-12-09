# Krypton Mobile 3.0 — Increment 5 hardening guide

Date: 2026-12-09. **Source draft, not a compiled SDK.** All code examples use proposed library functions implemented in this package; compilation against matching upstream Krypton is still required. The examples deliberately use explicit state passing. Do not mistake these helpers for compiler syntax, native host bindings or OS permissions.

## 1. Build and validate first

From the extracted repository root:

```sh
export KRYPTON_ROOT=/path/to/matching/krypton
KCC=/absolute/path/to/actual/kcc sh scripts/test-native.sh
KCC=/absolute/path/to/actual/kcc sh scripts/test-native.sh demo
```

The launcher combines library modules into one test translation unit for this initial gate, compiles using Krypton, and executes the program. Exit 77 is blocked, not passed. Do not use Apple's unrelated Kerberos kcc. Pin the matching compiler, frontend and standard library revision. Record platform and compiler versions and test output. The source is deliberately independent of the main repository; no fallback to C, C++, Objective-C, Clang or LLVM compiler generation is permitted. Official platform linkers, SDK packaging/signing and GPU shader tools are allowed.

## 2. Runtime safety and GC

`mgcAlloc(g)` returns a struct with `heap` and `ref`; a zero reference means allocation failed or is blocked. The bounded collector has phases 0 idle, 1 mark, 2 sweep. It handles explicit graphs, not the actual language heap. Legacy boolean-root operations remain for compatibility; hosts should use checked mutations. Always replace the heap with the returned heap, even when inspecting status.

```krypton
let heapBox = mgcNew(16)
let allocation = mgcAlloc(heapBox)
heapBox = getField(allocation, "heap")
let handle = getField(allocation, "ref")
let lease = mgcLease(heapBox, handle, 1)
heapBox = getField(lease, "heap")
// Continue only if status is "ok". A separate subsystem may hold a second lease.
let change = mgcSetRootChecked(heapBox, handle, 0)
heapBox = getField(change, "heap")
```

| API | Meaning |
|---|---|
| `mgcLease(g, ref, delta)` | `delta` is +1 acquire or -1 release. Up to 1024 concurrent leases per object; underflow/overflow rejected. A lease is separate from the original boolean root. |
| `mgcSetRootChecked(g, ref, rooted)` | Set boolean root (0/1) with explicit status. |
| `mgcSetEdgeChecked(g, parent, edgeIndex, child)` | Set one of eight edges; zero clears. Stale references rejected. |
| `mgcStats(g)` | Returns live/rooted slot count and phase; a bounded scan, not a real heap profiler. |

Mutation results carry `heap` and `status`: `ok`, `busy` during sweep, or `invalid`. On busy, advance collection through safe points and retry only after revalidating handles. The host must keep objects needed across callbacks rooted *before* sweeping. No thread-safety, finalizers, write-barrier insertion, precise stack maps or actual heap reclamation is claimed. Real GC integration needs a root/handle ownership ABI, allocation pressure policy, remembered sets, generational nursery, native callback roots, safepoints, and pause/throughput measurements.

## 3. Structured tasks

`schedulerFinishChecked(s, id, result)` completes a running task only after every direct child is reaped. It returns `scheduler` and status `ok`, `join-required`, or `invalid`. Drive other runnable children using `schedulerPoll`; report child outcomes, cancel on failure as your task-group policy requires, and reap children before completing the parent. The existing `schedulerReport` remains a low-level primitive and can bypass the join check; high-level structured tasks must not call it directly to complete a parent. `schedulerHasLiveChild` reports outstanding direct children in states below terminal. A host must still implement wakeups, deadlines, real async lowering, actor isolation and synchronization. This is not an OS-thread executor.

## 4. Mobile lifecycle and SmackUI rendering

```krypton
let life = lifecycleEvent(lifecycleNew(), "surfaceReady")
life = lifecycleEvent(life, "resume")
let frame = frameBegin(life, 128, 1)
frame = frameAdd(frame, renderCommand("rect", 0, 0, 300, 100, 0))
frame = frameSeal(frame)
let ready = frameCanSubmit(frame, life, 0)
// The native host, not this library, actually submits GPU work.
```

Use `lifecycleSurfaceLost(life, generation)` for callbacks carrying a specific surface generation; late callbacks from replaced surfaces must not destroy the current surface. `frameBegin` binds the frame to both surface generation and foreground activation. `frameCanSubmit` rejects an old generation, a frame from before pause/resume, a failed/unsealed queue, or an ID at or below the last successfully submitted frame ID. IDs are monotonic per host session. The host updates its last ID only when a submission succeeds. No real GPU execution or presentation timing occurs in this API. Treat render-state ownership as single-threaded until a synchronization model is integrated.

### Foldables and virtual lists

`mobileContent` validates logical size/insets and returns the safe content rectangle. `adaptiveSplit(content, hingeX, hingeWidth, minPane)` supports a vertical, full-height hinge or crease inside that rectangle. It yields `primary` and optionally `secondary`. If two panes cannot fit, it selects the larger valid side without crossing an occluding hinge; returns empty for invalid geometry or insufficient space. Horizontal hinges, partial cutouts, posture events, native measurement and density mapping are future integration work.

`virtualRows(count, rowHeight, viewport, offset, overscan)` computes `first` and `endExclusive` indices and the clamped `offset`. Fixed row heights only; count <=100,000; row height <=1,000; viewport <=10,000; overscan <=64. Instantiate only those rows, reuse stable IDs and preserve focus on recycling. A native list adapter and variable-height layout remain open.

`semanticSetBounds(tree, id, x, y, w, h)` associates a half-open logical rectangle. `semanticHit(tree, x, y)` searches in reverse insertion order, excluding disabled nodes and groups. Host accessibility APIs must supply real labels, roles, actions, focus and screen coordinates; this function is not a substitute for VoiceOver or TalkBack.

## 5. GPU, advanced materials and game engine

Use `glassForSurface(dark, reducedTransparency, backdropPermission, thermalLevel)` before requesting any backdrop capture. The `capture` field is 0 unless capture is explicitly allowed, reduced transparency is off, and thermal level is in 0..2. Level 2 reduces blur radius; level 3 forces an opaque material. The host must enforce protected-content restrictions before copying or binding a texture. The fallback color must not sample the protected framebuffer. Never treat this policy helper as an OS-enforced security guarantee.

### Render graph

```krypton
let graph = graphImport(graphNew(), 1)
graph = graphPass(graph, "blur-x", 1, 0, 2)
graph = graphPass(graph, "blur-y", 2, 0, 3)
graph = graphPass(graph, "glass", 3, 0, 4)
graph = graphSeal(graph, 4)
let valid = graphReady(graph)
```

A maximum of 32 passes and 64 resource IDs. `graphImport` registers a resource supplied by the host. `graphPass` declares up to two inputs (0 means unused) and one previously unwritten output. Reads must already exist; read/write aliasing and duplicate writers are rejected. `graphSeal` requires a produced final resource; a failed graph is sticky. The host assigns native textures, manages synchronization, inserts actual Metal/Vulkan resource barriers and submits. The example is illustrative: a real glass pass also needs a normal-map resource and correctly bound uniforms. A valid graph is not proof of GPU correctness.

`game/shaders/backdrop_blur.frag` and `.metal` are paired separable 9-tap blur passes. Use `glass.vert` / matching fullscreen vertex output, a linear opaque sanitized input, two separate render targets, direction `(1/width,0)` then `(0,1/height)` and radius multiplier 0..4. `Blur` uniform is one vec4 (16 bytes); `step.xy` is texel direction, `step.z` is multiplier. Composite the glass pass using premultiplied alpha. Shader compilation and visual checks are pending; do not sample protected or unknown surfaces. Shader languages are permitted and do not reintroduce C runtime compilation.

### Games

`bodyStep` now accumulates signed sub-unit remainders (`rx`,`ry`) so 1 unit/s movement is preserved under 8 ms fixed steps. At the world bounds outward fractional motion is discarded. `bodyResolveStatic(a,b,axisName)` resolves a discrete overlapping AABB along the requested x/y axis according to movement direction, resets velocity and remainder on that axis. It is not continuous collision detection, does not resolve stationary penetration, and does not implement a full solver.

`particlePoolNew(capacity)` creates 1..256 deterministic particle slots. `particleSpawn(pool,x,y,vx,vy,lifetimeMs)` uses first free slot; full pools drop spawns; lifetime 1..60,000ms. `particleStep(pool,ms)` advances particles and expires slots; clamps to 0..32ms. Use fixed 8ms game clock steps and explicit draw commands to render. It is a CPU state prototype, not GPU particles, ECS or a full 3D engine. Keep deterministic simulation separate from nondeterministic rendering and real-world effects.

## 6. Continuum: stronger replay and transfer boundary

`kcLogAppendVerified(log,event)` verifies the complete existing replay log before appending; use for imported logs. `kcLogBranch(log,count)` verifies the retained prefix, builds a fresh log with the same capacity and initial state, and discards the original future from the new branch. It does not verify the discarded tail, nor mutate the original trace. Malformed count/capacity metadata now fails before conversion. For the existing scalar-state API, see [CONTINUUM.md](CONTINUUM.md).

```krypton
let state = kcStateNew(42, 7)
let logBox = kcLogNew(state, 8)
logBox = kcLogAppend(logBox, kcEvent(2, 0, 12))
let envelope = kcTransferEnvelope("org.krypton.demo", "build-1", kcReplay(logBox, 1))
// Only an authenticated, authorized host can provide verified=1.
// Example uses verified=0: this MUST reject an unverified envelope.
let restored = kcTransferAccept(envelope, "org.krypton.demo", "build-1", 42, 0, 0)
```

`kcTransferEnvelope(appId,buildId,snapshot)` returns a version 1 logical envelope with app/build identities and the canonical scalar snapshot. Identity tokens allow ASCII letters, digits, `.`, `_`, `-`, max 64. `kcTransferAccept(e,appId,buildId,schema,lastSequence,verified)` requires exact identity/build/schema match and sequence strictly newer than trusted last accepted sequence. `lastSequence=-1` is initial. `verified` is a trusted *out-of-band* host verification decision; it must never be read from an untrusted payload. This library does not encrypt, sign, authenticate, transfer, authorize, or persist data. Use platform crypto/secure storage or audited Krypton cryptography, include stream ID, owner/device identity, expiry and anti-replay metadata in the authenticated bytes, and atomically persist acceptance with the restored state. Protect keys in platform key stores. Explicitly handle migration, conflicts, revocation, consent and rollback. Do not persist raw pointers, secrets or replay real-world effects. Local historical rollback is separate from cross-device freshness policy. Cross-device syncing and compiler-native `checkpointable` syntax are still open.

### Effect declarations

`effectContractNew()` starts an empty/pure effect set. `effectContractAdd(set,name)` adds a known effect from `kcEffectKnown`. `effectContractAllows(caller,callee)` tests whether a declared callee effect set is a subset of the caller's set. This is a semantic helper, not actual parser/type checker integration. Before calling it a security guarantee, propagate transitive effects to fixed point, include virtual dispatch, imports and native/FFI calls, reject unknown effects, and enforce sandboxed host dispatch. Continue to require OS permissions and user consent even when an effect is declared.

## 7. Native services

`serviceSessionNew(generation)` creates a request session. `serviceSessionIssue(s,serviceName,consent,deadline)` returns `session` and `request`. Retain the returned session, not the prior one; request IDs are monotonically allocated within a generation. Deadlines are bounded host monotonic milliseconds. `serviceSessionComplete(s,req,generation,id,nowMs,statusName,resultText)` ignores mismatched callbacks and cancels the correct request if the session is closed, superseded or deadline reached. It never exposes result text for cancelled/error completion. `serviceSessionClose(s)` prevents new requests. Keep current requests in a trusted registry; do not reuse session generation; do not call adapters for denied requests. Real cancellation, data deletion, consent revocation and I/O must be implemented by platform adapters. Do not accept spoofed callbacks from untrusted input.

## 8. Compiler and native targets

Added `arm64AddSubImm(dst,src,imm,subtract)` (ADD/SUB 64-bit, imm12, no shift) and `arm64LoadStore64(reg,baseReg,byteOffset,loadFlag)` (unsigned 8-byte-scaled offset, 0..32760; base 31 means SP). Both return 4-byte little-endian buffer or 0 on invalid operands. `arm64Branch` rejects invalid link flags. These are instruction encoders, not full codegen, linking, relocation or executable output. Mobile type descriptors reject empty names and nonboolean nullability. Effect contracts remain separate from compiler lowering.

Next integration: audit upstream native AArch64 backends, integrate object-file emission and relocations, verify platform ABI and unwind information, then build a minimal Android shared library and iOS app. Use SDK-supported linkers/signing; no C/Clang/LLVM compilation fallback. The native Android and iOS UI, services and GPU paths remain unimplemented.

## 9. Verification and acceptance

See [VALIDATION.md](VALIDATION.md) for exact independent checks and native blockers. All new library source and examples remain uncompiled. The native test gate covers the old 51 assertions plus 43 hardening assertions (94 total). After it passes, verify shader compilation, minimal loader acceptance, device lifecycle/touch/IME/accessibility, GC safe points, power/performance, and cross-device checkpoint authenticity. A mobile beta requires actual signed-device runs and reproducible logs; comparable measured workloads are required for any parity or superiority claims.
