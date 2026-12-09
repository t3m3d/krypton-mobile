# Krypton Mobile — 3.0 development foundation (increment 5: hardening)

Source-only native Krypton/Objective-K development package. No C, C++, Objective-C, CMake, Clang or LLVM build fallback. GPU shader languages and official OS packaging/signing tools are allowed; platform libraries are accessed through verified native ABI bindings once those exist. Shell scripts orchestrate native tests only. No production mobile app or compiler fork is included.

## Source modules

- `compiler/`: mobile type/signature contracts, scalar AAPCS64 call planning, AArch64 instruction byte encoders (MOVZ, B/BL, RET, NOP, ADD/SUB, LDR/STR), and effect contracts. These do not modify the actual compiler.
- `runtime/`: bounded explicit-root multi-edge graph collector with conservative insertion barriers during marking, root leases and checked mutations, cooperative scheduler with cancellation, reaping and checked structured completion, standalone task transitions. No real heap integration or compiler async lowering.
- `smackui/`: safe-area layout, pointer and multi-touch state, navigation, control state, fixed-point springs, glass parameters, semantic tree, bounded render queue, quality governor, hinge-safe panes, virtual lists and generation-bound frames.
- `game/`: fraction-preserving fixed-step kinematics/AABB overlap and discrete resolution, particles and ordered render graph, frame clock, fence-based resource retirement, static extension capability registry, Metal and Vulkan sprite/glass/blur shader sources.
- `platform/`: native target descriptors and generation/activation-aware lifecycle model; no actual JNI/UIKit/Metal/Vulkan host bridges.
- `services/`: fail-closed request/permission state model and session correlation; no OS calls.
- `continuum/`: bounded scalar checkpoints, replay, effect policy and host-verified logical transfer envelope; no real transfer/authentication.
- `tooling/`: revision-based preview invalidation; no live compiler/device transport.
- `examples/`: upstream SmackUI software example and Objective-K model compile probe (desktop, not mobile).
- `tests/`: native regression entry and a shell test launcher.

## Test on an installed Krypton toolchain

```sh
KRYPTON_ROOT=/path/to/matching/krypton \
KCC=/path/to/kcc ./scripts/test-native.sh
```

Use the actual Krypton compiler, not the unrelated Kerberos `kcc`. The launcher concatenates draft modules for the first test to avoid unverified relative import resolution, compiles through Krypton, then runs the resulting executable. Exit 77 means the compiler or root is absent. This is not a passing test. The module syntax is modeled on upstream `stdlib/smack/geometry.k` and the Objective-K example follows `docs/objective_k.md`; no native syntax/ABI verification was possible in this environment.

## Critical open gates

Production GC and stack maps; compiler type/async integration; Android ELF and iOS Mach-O native executable/shared library emission; mobile SDK bindings; actual GPU submissions; native accessibility, audio, networking, secure storage and hardware adapters; package signing; device testing. See [implementation status](docs/IMPLEMENTATION.md), [roadmap](docs/ROADMAP.md), [visual goals](docs/SMACKUI.md), and [games](docs/GAMES.md). No measured Swift/Kotlin parity yet. License boundaries in [LICENSE-NOTES.md](LICENSE-NOTES.md).

## Continuum and roadmap update (2026-12-09)

See [current progress and roadmap](docs/ROADMAP.md), the [Krypton Continuum developer guide](docs/CONTINUUM.md), and [original design](docs/CONTINUUM-DESIGN.md). Increment 4 adds scalar checkpoints, deterministic event replay, virtual clock and seeded randomness, a default-deny effect policy and a bounded game rollback ring. Native compilation and mobile integration remain unverified. Run `sh scripts/test-native.sh demo` with the matching compiler and root to exercise the draft Continuum demo.

## Increment 5 — hardening (2026-12-09)

34 Krypton library modules, 158 library functions, eight shader sources and 94 authored native assertions. See [hardening usage guide](docs/HARDENING.md), [roadmap](docs/ROADMAP.md) and [validation](docs/VALIDATION.md). New source adds checked GC leases, structured task completion, lifecycle-safe render frames, foldable panes, list virtualization, semantic hit testing, protected-backdrop fallback, ordered render graph, separable blur, fractional physics, particles, replay branching and host-verified transfer envelopes, effect-set checking, service request correlation and additional AArch64 encoders. This is an uncompiled source draft. Native platform integration, actual heap collection, GPU submissions and real cross-device authentication remain open.
