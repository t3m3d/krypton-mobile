# Mobile ABI — draft native contract

The earlier C reference is not included or used by this source package. Krypton modules expose internal struct-like records, not a stable binary ABI. A mobile host will need a separately versioned ABI with opaque native handles, explicit ownership, copied buffers, stable errors, size/version fields, and callback lifetimes. No unverified pointer conversion or raw language value may cross the boundary.

- `compiler/abi_plan.k` plans scalar integer/pointer args in x0–x7 then aligned stack slots; it is not an ABI implementation. Reject unimplemented FP, aggregate, variadic, and platform-special conventions.
- `compiler/aarch64_encoding.k` emits four-byte instruction buffers for a small subset; these are not full executable output.
- Geometry uses logical units, top-left origin. GPU uniforms are in pixels, converted by backend. Sprite shaders assume positive viewport height on Vulkan and top-left UV convention. Glass uniform block is four 16-byte float vectors (64 bytes). Linear premultiplied RGBA output, blend ONE / ONE_MINUS_SRC_ALPHA. Use resolved authorized backdrops; do not capture protected content.
- Lifecycle calls serialized on owner/UI thread; cancel touches and suspend frames on pause, release or rebuild GPU resources on surface loss.
- Host supplies permission and capability states using real OS APIs, not application assertions. Registry is a descriptor, not an entitlement system.
- System ABI declarations are permitted; no external C shim. SDK libraries may themselves be implemented in C/Objective-C. Official SDK linker, shader tools and signing are distinct from using Clang to compile Krypton code.
