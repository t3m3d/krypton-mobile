# Krypton Continuum — proposed language-native execution continuity

**Historical C0 design proposal, 2026-12-09.** Increment 4 implements a limited draft scalar replay/checkpoint API; see [the current guide](CONTINUUM.md). Compiler syntax, graph checkpointing, and mobile transport remain unimplemented.

## Differentiator

Combine opt-in deterministic execution regions, compiler-checked capability/effect declarations, portable logical checkpoints, and replayable event streams. Integrate with the Krypton scheduler, GC, Objective-K and SmackUI rather than relying on app-specific save/replay code. The individual concepts are not novel in isolation; do not claim a world first or guaranteed platform parity. SwiftUI SceneStorage and Compose saved state already support UI restoration. Research languages such as Koka already implement effect systems.

## Contracts

- Deterministic regions execute against virtual time, seeded randomness, canonical input ordering and a deterministic task schedule. FFI and other nondeterministic effects are rejected or explicitly recorded. GC and GPU timing cannot be observed as deterministic inputs. Do not promise byte-identical GPU output.
- Checkpoint only opted-in, versioned logical state at safe points. Serialize object graph IDs and declared fields, preserve cycles and aliases, exclude native pointers, OS handles, GPU resources, credentials and raw process memory. Rebind approved resources at restore; validate sizes, schema, graph references and migrations before allocation.
- Effects specify least-privilege resource use and propagate through the compiler call graph. Deny undeclared effects and unsafe FFI in restricted regions. Enforce OS consent and revocation independently; static capability declarations do not replace permissions or OS sandboxing. Generate reviewable permission/privacy inventory drafts, never fabricate purpose statements.
- Replay reads recorded results without repeating external side effects. Do not resend messages, charges, writes or network calls. Sensitive event data is excluded by default; opt-in, bounded retention, redaction, encryption using vetted platform facilities, and explicit export consent are mandatory.
- Cross-device resume transfers data only between compatible, authenticated, already-installed app versions; use encrypted transport, replay protection, conflict/version checks, and fresh permissions on destination. Never move executable memory or downloaded feature code. Respect App Store and Android policies.
- Game rollback is a bounded ring of simulation snapshots and deterministic input events, with authoritative reconciliation. Rendering/audio and irreversible effects stay outside the rollback region.

## Implementation milestones and gates

| Stage | Deliverable | Acceptance gate |
|---|---|---|
| C0 | Language/runtime design, portable schema, effect taxonomy | Review compiler syntax, ownership and security threat model |
| C1 | Pure Krypton deterministic event log, virtual clock, state snapshot and replay runner | Same logical inputs yield same canonical state across repeated native runs; divergence detected; no external effects repeated |
| C2 | Compiler effect checks and checkpointable type validation | Negative tests reject raw pointers, secret fields and undeclared effects; positive tests preserve cycles and aliasing |
| C3 | GC/scheduler safe-point integration and SmackUI navigation state | Kill/relaunch and restore approved state; native resources rebuilt, not serialized |
| C4 | Game rollback and debugger trace inspector | Late input corrected in bounded simulation; bounded memory/time; sensitive events omitted |
| C5 | Android/iOS/Kryptos continuity with authenticated transfer | Device-to-device resume with matching schema; denied permission and incompatible version fail closed; no new code downloaded |

## Reference points

- Apple SwiftUI state restoration: https://developer.apple.com/documentation/swiftui/restoring-your-app-s-state-with-swiftui
- Android Compose saved UI state: https://developer.android.com/develop/ui/compose/state-saving
- Koka effect types: https://koka-lang.github.io/koka/doc/index.html
- Apple App Review Guidelines (including 2.5.2): https://developer.apple.com/app-store/review/guidelines/
- Apple privacy manifest: https://developer.apple.com/documentation/bundleresources/adding-a-privacy-manifest-to-your-app-or-third-party-sdk

## Proposed landing locations

`compiler/effects.k`, `runtime/continuum/`, `tooling/replay/`, `game/rollback.k` and SmackUI checkpoint hooks are proposed paths only. New language syntax must be designed against the actual parser. C/C++/Clang/LLVM fallback is prohibited, as elsewhere in Krypton Mobile.
