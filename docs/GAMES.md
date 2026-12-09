# SmackUI Games — native game SDK roadmap

Scope: a single Krypton/Objective-K programming model for UI and games, with native platform integration. Working C reference code is not production Krypton code. The goal is to compete on visual quality, developer experience, performance, portability and accessibility; superiority must be measured, never assumed.

## Current native-source draft

- `game/physics.k`: bounded integer kinematics, AABB overlap detection and 8 ms fixed-step clock. No collision response or 3D renderer.
- `game/resources.k`: explicit retirement state; actual GPU release must be performed by the backend after a completion fence.
- `game/extensions.k`: static adapter capability/permission registry; no dynamic code loading and no native services implemented.
- `game/shaders/`: matching sprite and glass shaders in MSL and GLSL. Instanced sprites use 48-byte stride. Glass uses a 64-byte uniform block and a five-tap blur approximation, not a full production backdrop render graph. Top-left pixel/UV convention, positive viewport height Vulkan, premultiplied linear output. Requires actual native shader compilation and GPU testing.
- Earlier C game references are not included and no C build/test results apply to this package.

## Stage 1 — 2D and shared SmackUI scene engine

- Integrate stable scene/node identities and explicit parent ownership with Objective-K and libobjk. Shared transform, clipping, gesture, accessibility and animation primitives; keep interactive overlays distinct from simulation.
- Scene stack, cameras, tilemaps, texture atlases, skeletal and frame animation, particles, nine-slice, text, sprite batching, depth/layer sorting, instanced sprites, GPU picking where appropriate, screenshot fixtures.
- Physics broad phase (spatial hash/tree), swept collision, shapes, impulses, joints, triggers, deterministic replay tests; opt-in fixed-point for lockstep.
- Gameplay: ECS component pools, input actions, controller mapping/deadzones, multi-touch, state machines, pathfinding, navigation, behavior trees, save schema and editor inspector. Avoid per-frame heap allocation.
- Audio mixer with streaming music, voice pools, spatial sound, interruption and route handling. GPU/audio handles released at appropriate fence or callback boundaries, never by a GC finalizer.

## Stage 2 — 3D and advanced visual effects

- Shared render graph, resource lifetimes, pass dependencies, swapchain recovery, shader reflection and validated material schema. Metal and Vulkan adapters behind one capability-negotiated interface, no desktop syscall assumptions.
- Meshes, glTF 2.0 asset validation/import, skinning, PBR metallic/roughness, HDR linear lighting, tone mapping, shadows, image-based lighting, postprocessing, bloom, depth of field, temporal/spatial AA and upscaling, GPU particles and compute.
- SmackUI glass: bounded refraction, downsampled backdrop blur, masks, specular edges and chromatic dispersion only where appropriate. Explicit contrast fallback, reduced transparency and motion; don't capture secure surfaces.
- Advanced optional features: mesh shading, ray tracing, variable-rate shading, upscaling/frame generation, HDR display, dynamic resolution; only expose on supported devices with reliable fallbacks. No assumption that every iPhone/Android GPU supports each feature.

## Stage 3 — native extensions

| Feature | iOS adapter | Android adapter |
| --- | --- | --- |
| GPU rendering | Metal / MetalKit | Vulkan + AGDK frame pacing |
| 2D/3D interop | SpriteKit / RealityKit when justified | Native Vulkan / platform AR integration |
| Lifecycle and refresh | UIKit scenes + display link | GameActivity + frame pacing / Choreographer |
| Controllers | Game Controller | AGDK Game Controller |
| Haptics | Core Haptics | Vibrator / VibrationEffect |
| Audio | AVAudioEngine, PHASE where appropriate | Oboe / AAudio |
| Achievements, leaderboards, identity | GameKit / Game Center | Play Games Services |
| Multiplayer | GameKit or game-owned transport | Game-owned transport; Play Games identity where available |
| Purchases | StoreKit | Play Billing |
| Cloud saves | GameKit saved games / CloudKit as appropriate | Play Games saved games or game-owned storage |
| AR | ARKit / RealityKit | ARCore (optional) |
| Capture | ReplayKit, consent-based | MediaProjection, consent-based |
| Thermal/energy | ProcessInfo thermal state, Instruments | ADPF, Android GPU Inspector / Perfetto |

Adapter availability must be queried, with OS/version/hardware/account checks. A registered adapter is not proof of entitlement or permission. Store transactions verified server-side where applicable; credentials stay in Keychain/Keystore, not game saves. Cloud conflict handling and offline mode required. No promise of direct equivalence for unavailable platform features.

## Stage 4 — SDK tooling and production GC

- Krypton-native backend, AOT library targets, ABI/ownership audits, compiler-inserted stack roots and write barriers, weak references, pinned FFI buffers, thread safepoints, allocation telemetry and generational/incremental GC investigation.
- Asset pipeline: image/audio/mesh/shader compilation, validated bounded decoders, compression, manifests, content hashes, size budgets, sandboxed paths and dependency verification. No runtime executable downloads. Scene editor, preview, shader inspector, performance HUD, device hot iteration for development only, store packaging templates.
- Public/proprietary boundary remains as in LICENSE-NOTES.md; no proprietary component source or socam binary imported. Platform SDKs used only under their own terms.

## Release gates and competitive benchmark

Compare equivalent scenes against SpriteKit, RealityKit/Metal, Jetpack Compose for UI and Android Vulkan/AGDK games. Use representative low/mid/high-tier devices, sustained 30-minute run, p50/p95/p99 CPU/GPU frame time, dropped frames, input-to-display latency, startup, peak/resident memory, collection pause and thermal/battery measurements. Target 60 Hz (16.67 ms), 120 Hz (8.33 ms) where supported; reserve explicit GC budget (initial target <=0.5 ms p99 measured, not guaranteed). Report device/OS/refresh/configuration and quality setting. Test device loss, orientation, suspend/resume, interruptions, dynamic text and screen-reader navigation. No claim of parity or superiority until evidence demonstrates it.

## Official references

- Apple game development: https://developer.apple.com/games/get-started/
- SpriteKit: https://developer.apple.com/documentation/spritekit
- RealityKit: https://developer.apple.com/documentation/realitykit
- Android game APIs: https://developer.android.com/games/reference
- Android frame pacing: https://developer.android.com/games/sdk/frame-pacing/

## Continuum rollback (Increment 4)

`game/rollback.k` adds a sequence-indexed ring of canonical scalar checkpoints (capacity 1–64) with eviction, rewind and future-branch invalidation. See [Continuum usage](CONTINUUM.md#6-game-rollback-and-corrected-inputs). The native tests are authored but blocked; this is not a network rollback engine or integration with the existing physics module yet.

## Increment 5

Added fractional signed movement, discrete static AABB collision resolution, bounded deterministic CPU particles, ordered render-pass validation and stronger Continuum branching. These are source prototypes; no continuous collision solver, real GPU particles, 3D, audio or controller bindings are claimed. See [Hardening guide](HARDENING.md).
