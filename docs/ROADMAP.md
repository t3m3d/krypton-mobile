# Krypton Mobile 3.0 — integration roadmap and progress

**Updated 2026-12-09 | Baseline: Increment 5 (Hardening) | Pre-alpha source prototype**

## Current position

The separate mobile source package contains 34 Krypton library modules, 158 library function declarations, eight shader sources, three example programs, and 94 authored native regression assertions. Increment 5 adds seven modules, 43 functions, two shader sources and 43 assertions. Native execution remains blocked. See [Increment 5 hardening guide](HARDENING.md). No C/C++/Objective-C source or Clang/LLVM compilation fallback is part of the mobile package. Standard platform ABI interoperability and official SDK signing, packaging, and GPU tools remain allowed. The original C reference is preserved separately, not a dependency.

Status terminology: **Draft** = source exists but has not been compiled; **Checked** = limited non-native check recorded; **Open** = substantive implementation or integration remains; **Blocked** = required environment or access unavailable. No area is certified production-ready.

| Workstream | Current status / implemented source | Next completion gate |
|---|---|---|
| Compiler / ABI | Draft: scalar call plan, AArch64 B/BL, MOVZ, ADD/SUB and LDR/STR encoders, target definitions | Integrate with real frontend/backend; emit relocatable mobile objects, validate ABI and loaders |
| Type system | Draft: nominal types, nullability, arity and parameter checks, declared effect-set subset check | Parser/AST integration, static diagnostics, generics, Objective-K signature checks |
| GC | Draft: explicit graph, eight edges per slot, generation-safe handles, bounded marking, barriers, root leases, checked mutation and slot statistics | Precise heap integration, stack maps, generational collection, safepoints, latency tests |
| Concurrency | Draft: cooperative scheduler, task relationships, cancellation, reaping and checked structured completion | Compiler async/await, structured join, native executor, synchronization |
| Native platforms | Draft: Android/iOS/simulator target and lifecycle descriptors, generation/activation guards | Real Android JNI and UIKit/Objective-K hosts, SDK linking, signing, emulator and device launch |
| SmackUI | Draft: adaptive layout, state, touch, controls, navigation, semantics, queue, spring, material and frame governor, hinge-safe panes, virtual lists, semantic hit bounds, generation-bound frame transactions | Integrate upstream SmackUI, GPU submission, real text/IME and accessibility; measure frame pacing |
| GPU and glass | Draft: Metal/GLSL shader sources, separable blur, resource retirement, ordered pass validation, protected-backdrop fallback | Compile shader families; native render graph, resource barriers and visual tests |
| Games | Draft: fractional fixed-step kinematics, AABB checks and discrete resolution, CPU particle pool, sprite shaders, extension descriptors | ECS, collision resolution, 3D, audio, controller, multiplayer and store integrations |
| Services | Draft: request and capability contracts, generation/deadline correlation | Native permissions, networking/TLS, secure storage, databases, sensors |
| Tooling | Draft: preview revision model and native test launcher | Compiler-enabled regression suite, debugger, profiler, live previews, packaging |
| Krypton Continuum | Draft: scalar checkpoints, deterministic transitions, virtual clock, seeded RNG, replay, effect policy, game rollback ring, verified append/branch and host-verified transfer acceptance | Native test gate, compiler effects and graph serialization, scheduler/GC safe points, see [CONTINUUM.md](CONTINUUM.md) |

## Validation and blockers

- Increment 3 recorded lexical delimiter checks, naming checks and archive integrity; 22 independent arithmetic checks of narrow AArch64 encoders passed. These are not native execution results.
- Native regression assertions: 0 of 94 executed; matching Krypton compiler unavailable at prior validation. The mobile SDKs, shader toolchains and devices were not available. No mobile binary, shader runtime or benchmark has been verified.
- Separate repository `kryptonlang/krypton-mobile` previously returned 404. No remote push or Codex launch has been performed. Do not push to the main Krypton repo in lieu of the requested separate repo.
- The source package is independent. Integrate compiler changes upstream through reviewed patches; do not fork SmackUI permanently or silently change licensing.

## Recommended execution order

1. Provision matching kcc/frontend/stdlib and SDKs. Run authored tests and fix compilation/runtime failures; retain reproducible logs.
2. Establish native Android ARM64 and iOS ARM64/simulator launch with direct Krypton output, initially a minimal lifecycle and screen. Verify relocations, imports, platform ABI, signing, and loader acceptance.
3. In parallel with desktop regression tests, integrate precise GC roots and compiler type checking, then async lowering. Profile allocation and pause budgets before claiming 60/120 Hz performance.
4. Connect shared SmackUI and Objective-K/libobjk to actual native hosts; submit GPU commands and verify shaders, touch, text, accessibility, lifecycle and resource cleanup.
5. Build service adapters and game features against working targets, then add tooling, release and comparison gates.
6. Compile and debug the Increment 5 Continuum prototype on desktop, then integrate it with GC/scheduler/SmackUI after contracts stabilize. See the C0–C5 milestones in [CONTINUUM.md](CONTINUUM.md). It must not delay the minimal mobile launch gate.

The detailed original phase requirements are retained below. They are acceptance criteria, not a list of completed features.


## 0 — Reproducible SDK and compiler audit
- Record source revision, compiler version, upstream tests and host matrix.
- Inventory `compiler/linux_aarch64/elf.k`, `compiler/macos_arm64/macho_arm64_self.k`, driver, runtime, stdlib imports, headers and calling conventions. Existing desktop executables are not mobile libraries.
- Audit non-collecting Linux bump allocation and macOS process/ownership limitations; mobile long-running apps require deterministic resource cleanup and bounded memory.
- Select min OS versions after SDK/device research (no minimum OS versions are selected yet).

## 1 — Native targets and runtime
- Android arm64-v8a first; x86_64 emulator next. Emit PIC relocatable ELF object with symbols, relocations, unwind information and proper AAPCS64 alignment; link via a permitted native SDK linker or Krypton-owned linker (no Clang/LLVM compiler fallback) to libkrypton_mobile.so. Use Bionic/platform APIs, not desktop raw syscalls. Test 16 KiB page support, JNI attach/detach and visibility.
- iOS arm64 device and arm64 simulator first; optional x86_64 simulator. Emit Mach-O relocatable objects with correct platform/load metadata, symbol naming, relocations, unwind info and Apple ARM64 ABI. Link via Xcode SDK linker, package static lib/XCFramework, sign app through Xcode. Never reuse macOS executables on iOS.
- Provide explicit C ABI for scalar values, copied UTF-8 slices, buffer ownership, callbacks, errors and opaque handles. No raw Krypton handles crossing boundary. Runtime allocation and lifecycle tests, no JIT/downloaded executable code for iOS shipping.
- Add capability matrix, explicit unsupported-target diagnostics, cross-target tests, inspect symbols and relocations with readelf/otool or approved SDK inspection tools. Keep desktop self-host regression suite green.

## 2 — Mobile host and shared SmackUI
- Host owns main thread, display link, lifecycle, surface recreation, safe areas, orientation, density, IME, haptics and OS permissions. Core owns view state, animation, layout, semantic tree and drawing commands.
- Android: Activity, SurfaceView/ANativeWindow, Choreographer, JNI, accessibility virtual nodes, Android Keystore, window insets, predictive back, touch and fold posture.
- iOS: UIKit lifecycle/scenes, CAMetalLayer or MTKView, CADisplayLink, UIKit text input, UIAccessibility elements, Keychain, gestures and safe areas.
- Existing `k:smack/geometry`, `view`, `compositor` are seed; do not fork permanently. Reuse Objective-K/libobjk ownership and dispatch after audit; OKUI shares adapter interfaces, not desktop widgets. Use external socam only as permitted desktop host tool, not mobile runtime.
- Software renderer reference frames first; add deterministic visual fixtures and event replay. Use stable node identity, incremental dirty layout and event routing. Implement multi-touch, capture/cancel, scrolling, fling, gestures, keyboard, RTL, font fallback, grapheme clusters and bidi.

## 3 — GPU and flagship visual system
- Shared render graph: draw lists, retained layers, clipping, masks, rounded SDFs, signed-distance shadows, linear-light premultiplied blending; Metal shaders on Apple and Vulkan SPIR-V on Android/Linux. GPU capability gates and software/opaque fallbacks.
- Backdrop downsample/blur, refraction with bounded displacement, tint, edge highlights, depth, dynamic lighting; no blur over protected content. GPU resource lifetime and resize/context loss handling.
- Shared motion engine: interruption-safe spring state, keyframes, gestures, velocity tracking, shared-element morphing, reduced motion; high-refresh and battery-aware policy.
- Typography and semantic colors, responsive navigation, list virtualization, native text/IME, accessible inputs and dynamic type. Native controls as appropriate for secure text and OS-required flows.

## 4 — SDK, tooling and release
- Krypton/Objective-K declarations and type safety; design tokens, components, preview inspector, native debug overlays, shader diagnostics, snapshots and templates. Proposed CLI names only until implemented: `kmobile init`, `build`, `run`, `preview`, `doctor`.
- CI: desktop regression, host tests, Android ARM64 physical and x86_64 emulator, iOS simulator and physical device, screenshot diffs, accessibility checks and profiling. Pin SDK versions, verify licenses, SBOM, signing separation and reproducible unsigned artifacts.
- Test native iOS/Android app bundles, permissions, store policies and privacy manifests/data safety before beta. Release only after device gates and owner license approval.

## Release gates
Each phase requires reproducible commands and logs. Compare equivalent screens
with native UIKit/SwiftUI and Compose Material 3: frame pacing, input latency,
startup, memory and energy; see SMACKUI.md. No claim of parity or superiority
without evidence. Keep this mobile repo independent; propose upstream fixes
as separate changes to Krypton.

## 5 — SmackUI Games and extensions
See [GAMES.md](GAMES.md) for implementation status, platform adapters, game-engine milestones, visual targets and release gates. Shared game features must not bypass the native target/GC/ownership gates above.
