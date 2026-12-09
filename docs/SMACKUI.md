# SmackUI visual and performance specification

Reference points: Apple Liquid Glass https://developer.apple.com/documentation/TechnologyOverviews/adopting-liquid-glass and Google Material 3 Expressive https://developer.android.com/develop/ui/compose/designsystems/material3 . Aim to exceed them in cross-platform coherence, customization and inspectability; match native quality, not copy proprietary assets or claim benchmark wins before testing.

## Identity
Working name for material family: Smack Prism. Purple/green are optional brand accents, never mandatory. Use perceptual color roles (surface, on-surface, accent, danger, outline), variable typography, consistent radius scale, 4-unit spacing and dynamic contrast. Use glass sparingly for floating controls; content remains legible. Provide solid, translucent and refractive variants and low-power fallback.

## Components and interaction
First: button, toggle, slider, text field, segmented control, card, app bar, bottom navigation, sheet, list, dialog, search, progress. Then adaptive rails, split view, menus, charts, virtualized grids, rich text, drag/drop and custom shaders. All support states, focus, hover, disabled, error, keyboard and native semantics. Touch target minimum 48 logical units (expand hit area without overlap). Text scale, RTL, high contrast, reduced transparency, reduced motion, VoiceOver/TalkBack and switch controls are release gates.

## Rendering and motion
Retained semantic tree + render graph; layout invalidation, stable identity and cached text glyphs; clipping, batching, texture atlases, dirty regions, linear-light compositing. Native Metal/Vulkan pipelines; avoid full-screen blur on every frame; frame-budgeted quality tiers and battery policy. Interruptible motion must carry current position/velocity; reduce-motion jumps to final state or uses short fades. Respect display refresh and never block UI thread on GPU or IO.

## Measurable goals (not measured results)
On a named reference device, 60 Hz frame budget 16.67 ms, 120 Hz 8.33 ms; target p95 frame time within budget on standard benchmark scenes after warm-up, <1% missed frames over 60 s; report p50/p95/p99, GPU and CPU separately. Target no sustained memory growth over repeated navigation/rotation, no leaks of platform handles, accessibility contrast at least WCAG AA for ordinary text, no unlabeled actionable nodes, no animation when reduced motion disables it. Benchmark against equivalent native layouts with matching workload, power mode and device; report cold/warm separately. Measure visual quality via screenshot diffs, human review and accessibility checks. No universal claim of superiority.

## Increment 5

Added foldable hinge layout, fixed-height virtual lists, semantic hit bounds, surface/activation-bound frame transactions, protected-backdrop policy, validated ordered pass graph and paired separable blur shader drafts. See [Hardening guide](HARDENING.md). Native GPU execution and accessibility integration are still unverified.
