# Increment 3: engineering status and acceptance gates

All Krypton and Objective-K source is experimental, not compiled in the authoring environment. No shaders compiled or device binaries produced. The compiler and mobile SDKs are not available here. The native regression suite is authored but not executed. Source-level checks are not language/compiler tests.

| Area | Draft source | Remaining integration |
|---|---|---|
| GC | Eight edges/slot, epoch toggle, bounded scanning, generation-safe handles, conservative mark-phase barriers | Actual heap, stack maps, root enumeration, remembered sets, young/old generations, precise barriers, safepoints, concurrency, benchmarks |
| Type safety | Nominal/nullability and arity/parameter checks | Parser/AST, generics, inference, flow refinement, Objective-K compiler signatures |
| Concurrency | Round-robin task dispatch, caller-reported yields/wakes, descendant cancellation, terminal reaping | Compiler async/await lowering, parent join, task groups, OS executor/waits, threads and synchronization |
| SmackUI | Layout, touch, controls, navigation, semantic focus, queue, fixed-point spring, material and quality governor | Real UI tree integration, text/IME, screen readers, Metal/Vulkan render graph, clipping/compositing, performance and visual tests |
| Games | Fixed-step clock, kinematics, AABB overlap, GPU retirement, static extension descriptors, sprite/glass shaders | ECS, collision response, 3D pipeline, audio/controller/network/store adapters, asset pipeline |
| Targets | ABI scalar argument planner, instruction-byte encoders, target/lifecycle descriptors | Wire into compiler, PIC/relocations, full ABI including floats and structures, dynamic loader imports, native host, link/packaging |
| Tooling | Preview revision model, test launcher | Actual debugger, profiler, hot reload and live previews, signing and build commands |
| Services | Fail-closed request and capability contracts | Native OS permission validation and adapters for TLS, Keychain/Keystore, storage/database, sensors |

## Collector invariants

This is an explicit reference graph over immutable struct-like records, not a real allocator. Capacity 1–1024; eight outgoing edges; slot generation capped below 1,000,000 (handle remains below upstream integer ceiling). New allocations are rooted. Allocation and mutation allowed during mark; insertion marks child conservatively, forcing another scan. Root addition marks its node; removing edges/roots may retain floating garbage until next collection. Mutations are silently rejected during sweep and must be retried by caller. The epoch toggles 0/1 only because every surviving used slot was marked in the completed prior cycle. Work budget counts slots, not wall time; repeated mutations may delay completion. No concurrent access. A true production collector must replace these constraints.

## Numerical contract

Upstream SmackUI geometry reports a restricted native integer range. Springs use milli-units and milliseconds, clamp input position to +/-100000, substep by <=4 ms with <=64 ms catchup. Glass opacity/refraction use permille; physics uses bounded integer units, discards excess catchup and does not resolve collisions. Scalar call plan supports only integer/pointer args, with stack rounded to 16 bytes. AArch64 encoders cover narrow forms only and need compiler byte-buffer validation.

## Acceptance gates

1. Run native contract suite with matching kcc and stdlib; compile examples separately on supported desktop host.
2. Replace collector prototype with precise heap GC, test cycles, stale handles, barriers, roots, collection latency and allocation while marking/sweeping.
3. Integrate semantic checks and compiler async lowering; test structured join, cancellation, errors, races and OS wait integration.
4. Build Android ARM64 shared library and iOS ARM64 app/simulator using native compiler output and official SDK tools; verify binary loader metadata, relocation, ABI, signing and launch.
5. Compile both shader families; test native resource barriers, backdrop exclusion, screenshot parity, 60/120 Hz device frame pacing, screen readers, IME and dynamic type.
6. Validate real platform services with permission denial/revocation, cancellation, TLS verification, secure storage and offline flows. Never implement bespoke cryptography.
7. Run native release and performance suites; no parity or superiority claims without device measurements.

## Increment 4 — Continuum

Draft implementation: `continuum/state.k`, `continuum/replay.k`, `continuum/capabilities.k`, `game/rollback.k`. Adds 25 regression assertions and a demo. Scalar schema only; no automatic heap serialization, compiler effect enforcement, OS permissions, persistent storage, or device transfer. See [developer guide](CONTINUUM.md) for usage, exact limits and C0–C5 gates.

## Increment 5 superseding update

See [Hardening guide](HARDENING.md) for the new modules, APIs and compatibility changes; [ROADMAP.md](ROADMAP.md) is the current inventory and completion plan. All 94 native assertions remain unexecuted.
