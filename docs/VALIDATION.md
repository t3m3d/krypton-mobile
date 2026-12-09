# Validation record — increment 3

- 23 Krypton library modules, 95 function declarations, 6 shader source files, 26 authored native regression assertions.
- PASS: balanced delimiters in 26 .k files (lexical check only), unique library function names, one module declaration per library, no C/C++/Objective-C/header/CMake files.
- PASS: 22 independent arithmetic checks for AArch64 B/BL and MOVZ encoding formulas (Python verification of math, not executing Krypton).
- Native suite: BLOCKED (exit 77), no actual Krypton kcc installed. 0 native assertions executed.
- Shader compilation, OS integration, mobile packaging and device tests: not run.
- GitHub: dedicated kryptonlang/krypton-mobile lookup returned 404; no remote created or pushed. No Codex session launched.

No claim of production readiness or measured parity.

## Increment 4 — Continuum (2026-12-09)

- Source inventory: 27 library modules, 115 library functions, 6 shaders, 3 examples, 51 authored native assertions (25 new Continuum cases).
- PASS: lexical delimiter balance in all 32 Krypton files, unique library function names, one module declaration per library, no C/C++/Objective-C/header/CMake files.
- PASS: shell launcher syntax (`sh -n`).
- PASS: independent arithmetic check of all 32,768 RNG inputs: outputs are in range, one-step mapping is bijective, intermediates are below 1 billion, and seed 7 yields 26220 (sample modulo 100 = 20). This is a Python check of the formula, not execution of Krypton source.
- BLOCKED: native suite and Continuum demo both exited 77 because the actual Krypton compiler is unavailable. 0 of 51 native assertions executed. No native shader, mobile or cross-device test.
- No GitHub repository created or pushed, no Codex session launched. Existing separate-repo access blocker remains.

The implementation is a draft library, not compiler-native syntax or a production security boundary. Graph checkpointing, actual heap/scheduler integration, persistence and authenticated cross-device transfer remain open.

## Increment 5 — hardening (2026-12-09)

- Inventory: 34 library modules, 158 library functions, 8 shaders, 3 examples and 94 authored native assertions (43 new).
- PASS: lexical delimiter checks in all 40 Krypton source files, unique library functions/modules, no forbidden C/C++/Objective-C source/header/CMake files; shell launcher syntax.
- PASS: independent Python arithmetic comparison of 20,000 randomly generated ADD/SUB and LDR/STR encodings to architectural bit-field formulas; 1,000 signed fractional physics sequences; 1,000 virtual-list ranges compared with row intersection; normalized matching Gaussian blur weights. These are independent checks of algorithms/coefficients, not execution of Krypton or shader compilation.
- BLOCKED: native launcher exit 77 because matching Krypton compiler not available on this x86_64 host. 0/94 native assertions executed. Shader compiler, mobile linking/packaging, device and performance checks not performed.
- Separate repository previously returned 404. No push or Codex launch in this pass.

Known limitations: checked GC still a bounded explicit graph, scheduler is cooperative, frame and render graph validate metadata only, transfer requires trusted host authentication and durable anti-replay state, fixed-height virtualization only, collision resolution discrete only. No production readiness or parity claim.
