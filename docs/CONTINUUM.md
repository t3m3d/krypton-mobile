# Krypton Continuum — developer guide

**Increment 4 · 2026-12-09 · Experimental, source-only API v1**

Continuum is intended to give Krypton native deterministic execution, rewindable debugging, portable application checkpoints, game rollback and capability-aware execution across platforms. The first implementation is an opt-in scalar state machine, not a new compiler feature yet. No mobile binary, language keywords, heap serialization, encrypted transport or OS permission integration has been verified. Individual concepts already exist elsewhere; see [the original design and milestones](CONTINUUM-DESIGN.md).

## 1. Getting started

Obtain a matching Krypton compiler, frontend and standard library. Extract the complete mobile package. From its root, run:

```sh
KRYPTON_ROOT=/absolute/path/to/krypton \
KCC=/absolute/path/to/kcc sh scripts/test-native.sh

KRYPTON_ROOT=/absolute/path/to/krypton \
KCC=/absolute/path/to/kcc sh scripts/test-native.sh demo
```

On macOS ARM64, `KCC` may be the matching upstream `bootstrap/kcc_driver_macos_aarch64` binary. Do not confuse it with Kerberos `kcc`. Exit 77 means prerequisites are missing, not a pass. The script combines ordinary Krypton library sources into one entry compilation unit to avoid unverified local import rules; compilation uses Krypton only. The example is `examples/continuum_demo.k`. Once module import integration is verified, prefer imports rather than concatenation. No new syntax needs to be added to the compiler for this prototype.

Expected demo output (not observed in a native run):

```text
position=12
random=20
virtual-ms=16
rewind-position=12
CONTINUUM DEMO OK
```

## 2. Mental model

State is a small immutable canonical string containing the schema ID, event sequence, virtual milliseconds, seeded RNG state and eight signed integer slots. The developer assigns stable meanings to the slots; e.g. slot 0 = player position, slot 1 = last random sample, slot 2 = screen ID, slot 3 = score. Treat the meaning of a schema ID as immutable. Choose a new schema ID if any field meaning changes. Use events as the only mutation path. External operations, rendering, native handles, audio and OS resources remain outside the replayable region.

```krypton
let state = kcStateNew(101, 7)
state = kcApply(state, kcEvent(1, 0, 10))
state = kcApply(state, kcEvent(2, 0, 5))
print(kcSlot(state, 0))
```

Expected value: `15`. For fallible operations, store the return in a temporary and commit only if it is nonempty. Do not blindly replace valid state on failure. Policy, log and ring structs have a single logical owner; do not rely on copy-on-write behavior of Krypton structs or concurrently mutate them.

## 3. API reference

All entries below are implemented as draft Krypton source, not verified native APIs. `""` means rejected or unavailable unless otherwise noted. Pass states, logs and rings constructed by these APIs. Log/ring structs are trusted local objects, not an untrusted wire format.

### State and checkpoints (`continuum/state.k`)

| Function | Result / contract |
|---|---|
| `kcStateNew(schema, seed)` | New state, schema 1–999999, seed 0–32767. All slots and counters zero. |
| `kcStateValid(state)` | 1 for valid canonical state, otherwise 0. |
| `kcSlot(state, slot)` | Canonical decimal value for slot 0–7. Use `toInt` after successful return when arithmetic is needed. |
| `kcCheckpoint(state)` | Validated portable checkpoint string. No disk I/O. |
| `kcRestore(snapshot, schema)` | Validated snapshot only if exact schema matches. No resources recreated. |

`kcInteger` and `kcStateReplace` are internal implementation helpers. Do not call the latter directly to modify metadata or bypass the event protocol.

### Events and replay (`continuum/replay.k`)

| Function | Result / contract |
|---|---|
| `kcEvent(op, slot, value)` | Canonical event text; rejects malformed or out-of-range inputs. |
| `kcApply(state, eventText)` | New state; increments sequence once on success. No side effects. |
| `kcLogNew(initial, capacity)` | Local log, capacity 1–64 events. |
| `kcLogAppend(logBox, eventText)` | Updated log including event and exact post-state. Rejects full or invalid log entry. |
| `kcReplay(logBox, count)` | Replays prefix 0–count, compares every post-state; returns reconstructed state or empty on divergence. |

Event operation codes:

| Op | Purpose | Slot | Value |
|---|---|---|---|
| 1 | Set | 0–7 | −1,000,000 to 1,000,000 |
| 2 | Add | 0–7 | Same; result must also stay in range |
| 3 | Advance virtual time | 0 | 0–1000 ms |
| 4 | Seeded random | 0–7 | Exclusive upper bound 1–32768 |

Time and sequence stop at 1,000,000,000. The LCG is `(seed * 25173 + 13849) % 32768`; random output is new seed modulo requested bound. This has modulo bias and is not suitable for cryptography, gambling, tokens or secret generation. It is intended for repeatable small simulations. No wall-clock reads occur. Capacity is a logical count, not an actual heap memory budget; profile native allocations before adopting in games.

### Effect policy (`continuum/capabilities.k`)

| Function | Result / contract |
|---|---|
| `kcPolicyNew()` | Policy with no grants. |
| `kcPolicySet(p, effectName, allowed)` | Updated policy, allowed 0 or 1. Invalid effects rejected. |
| `kcEffectDecision(p, mode, effectName, osConsent)` | `deny` or `host-review`; **never an execution authorization**. |

Recognized names: `network.read`, `network.write`, `storage.read`, `storage.write`, `sensor.read`, `clock.read`, `payment`, `notification`. Only mode `live` can produce `host-review`, and only with an explicit policy grant and `osConsent == "granted"`. Pure, replay and unknown modes deny all external I/O. Unknown names deny. The string consent flag is a placeholder for a future trusted OS adapter, not proof of permission. Real code must independently validate current consent, identity, purpose, revocation, foreground restrictions and applicable OS rules. This policy cannot prevent arbitrary Krypton or FFI code from bypassing it; compiler-enforced effect checking is future work.

### Game rollback (`game/rollback.k`)

| Function | Result / contract |
|---|---|
| `kcRingNew(schema, capacity)` | Empty ring, 1–64 snapshots. |
| `kcRingPush(ring, snapshot)` | Updated ring; first sequence arbitrary, subsequent sequences consecutive. Oldest checkpoint overwritten on wrap. |
| `kcRingGet(ring, seq)` | Exact retained checkpoint, otherwise empty. |
| `kcRingTruncate(ring, seq)` | Keep checkpoint at seq, discard future checkpoints. Reject missing seq. |

## 4. Record, rewind and replay

```krypton
let startState = kcStateNew(101, 7)
let trace = kcLogNew(startState, 8)
trace = kcLogAppend(trace, kcEvent(2, 0, 12))
trace = kcLogAppend(trace, kcEvent(3, 0, 16))
trace = kcLogAppend(trace, kcEvent(4, 1, 100))
let currentState = kcReplay(trace, 3)
let earlierState = kcReplay(trace, 1)
```

The same inputs, initial seed and schema yield the same logical state under the defined integer transition semantics. Actual cross-platform determinism needs native tests. A rewind produces a historical state; it does not rewind the CPU stack, undo disk writes or reverse external actions. A full log rejects new events instead of silently dropping evidence. To start a new segment, checkpoint the last validated state and create a fresh log. Keep a separately authorized history if needed. Never record credentials or identifiable user data in this prototype.

## 5. Application recovery and SmackUI

Assign small non-sensitive screen/selection IDs to state slots, then translate validated IDs into views using app-owned lookup tables. Example: schema 202, slot 0 = tab ID, slot 1 = item selection ID, slot 2 = scroll offset in logical pixels. On app resume, rebuild the navigation stack and recreate native UI/GPU handles; never deserialize a pointer or call arbitrary routes from an untrusted checkpoint. `kcCheckpoint` only returns text. Disk persistence, atomic replacement, encrypted storage, expiry, corruption recovery and OS lifecycle callbacks must be implemented before shipping. The first prototype has no automatic SmackUI integration.

Example checkpoint handling:

```krypton
let state = kcStateNew(202, 7)
state = kcApply(state, kcEvent(1, 0, 2))
let checkpointText = kcCheckpoint(state)
let resumed = kcRestore(checkpointText, 202)
if resumed != "" { print(kcSlot(resumed, 0)) }
```

## 6. Game rollback and corrected inputs

In this example each event is a simulation step. In a full engine, assign one canonical checkpoint per tick after all tick inputs have been applied. Do not conflate the current event sequence with a production simulation tick index.

```krypton
let base = kcStateNew(303, 0)
let history = kcRingNew(303, 8)
history = kcRingPush(history, base)
let stepOne = kcApply(base, kcEvent(2, 0, 12))
history = kcRingPush(history, stepOne)
let predicted = kcApply(stepOne, kcEvent(2, 0, 12))
history = kcRingPush(history, predicted)
let rewindState = kcRingGet(history, 1)
if rewindState != "" {
 history = kcRingTruncate(history, 1)
 let corrected = kcApply(rewindState, kcEvent(2, 0, -2))
 history = kcRingPush(history, corrected)
 print(kcSlot(corrected, 0))
}
```

Expected corrected position = 10 (previous prediction = 24). Keep input history separately and resimulate subsequent ticks from the correction. This prototype provides local snapshot history, not network transport, authoritative reconciliation, anti-cheat or automatic physics replay. Only publish irreversible side effects after authoritative confirmation. Rendering and audio should consume committed state without entering replay. If the necessary snapshot was evicted, request a full authoritative state rather than inventing history.

## 7. Capability example

```krypton
let p = kcPolicyNew()
p = kcPolicySet(p, "network.read", 1)
print(kcEffectDecision(p, "live", "network.read", "granted"))
print(kcEffectDecision(p, "replay", "network.read", "granted"))
```

Expected `host-review` then `deny`. No network access takes place. Future live adapters can record approved, sanitized results as deterministic input events; replay reads recorded inputs, never repeats external actions. The current scalar event log cannot capture arbitrary network results.

## 8. Format and limits

Checkpoint format: `1,schema,sequence,virtualMs,seed,s0,s1,s2,s3,s4,s5,s6,s7` (13 comma-separated canonical decimal fields). No whitespace, plus signs, leading zeros, negative zero, trailing delimiters or extra fields. The input is limited to 160 characters and parsed before accepting. Decimal validation bounds intermediate arithmetic to 1 billion. The format is versioned but is not authenticated or encrypted; canonical validation detects malformed input, not malicious editing of valid values. Do not treat snapshots as proof of identity, permissions, purchases, game scores or entitlements. Do not transport logs/rings as raw structs. No arbitrary graph, strings, object IDs, aliases, GC pointers, scheduler continuations or native resources are serialized in v1.

## 9. Next implementation phases

| Phase | Status / completion gate |
|---|---|
| C0 design | Documented; compiler syntax and threat model still need review. |
| C1 core | Draft scalar state, virtual clock, RNG, replay, capability policy and rollback source; run all native tests and verify deterministic results on multiple backends. |
| C2 language | Integrate effect analysis and checkpointable types into real AST/type checking. Reject unsafe FFI, undeclared effects, secrets and raw native handles; add graph IDs, schema migrations and alias/cycle tests. |
| C3 runtime/UI | Integrate precise GC, scheduler safe points, logical continuations and SmackUI/Objective-K state; test process kill and resource recreation. |
| C4 debugging/games | Trace inspector, bounded multi-event simulation ticks, authoritative reconciliation, input redaction and profiling. |
| C5 cross-device | Authenticated, encrypted transfer using vetted platform facilities, explicit consent, compatible installed app versions, replay protection, conflict handling and fresh OS permissions. No executable transfer. |

Compiler syntax such as checkpointable types or effect declarations is a design goal only. Do not document invented syntax as valid. The immediate priority remains getting the native compiler and existing mobile backends working, then validating these contracts before exposing a public SDK.

## Increment 5 extensions

See [Hardening guide, section 6](HARDENING.md#6-continuum-stronger-replay-and-transfer-boundary) for `kcLogAppendVerified`, `kcLogBranch`, `kcTransferEnvelope`, `kcTransferAccept` and effect-set contracts. The envelope is not an authenticated transport; an independent host verification decision is required. No automatic graph serialization or compiler syntax is implemented.
