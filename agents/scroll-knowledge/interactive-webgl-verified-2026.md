# Interactive / WebGL / 3D — Verified Reference (2026-06)

Provenance: 110-agent deep-research run with 3-vote adversarial verification
(27 sources, 127 claims → 23 confirmed / 2 killed). Confidence + citations are
inline. Pairs with [webgl-studio-architecture.md], [performance-budgets.md],
[custom-motion-feel.md], [cinematography-maps-postfx.md]. Treat unverified items
in the "Gaps" section as still-to-be-sourced — do NOT present them as fact.

## 1 · The core high-end technique: DOM drives, WebGL follows
The signature of Awwwards-tier sites is **DOM/WebGL sync**, not "3D." Lay out the
page in the DOM, then track "proxy" DOM elements in normal flow and draw Three.js
objects in their place at matching scale/position.
- Canonical lib: **`r3f-scroll-rig`** (R3F + Three.js + Lenis). Same pattern in
  drei `View`/`Html` and **Lusion `WebGL-Scroll-Sync`**. [primary: github.com/14islands/r3f-scroll-rig — 3-0]
- **Smooth scroll is mandatory, not aesthetic:** native scroll updates
  independently of the rAF tick, so DOM↔WebGL can't stay frame-perfect. Read
  scroll from **Lenis** or **GSAP ScrollSmoother** in sync with `gsap.ticker`
  so Three.js planes update on the same tick that renders. [Codrops + Lusion — 3-0]
- Canonical scroll-WebGL gallery: `PlaneGeometry` scaled to each HTML image via
  `getBoundingClientRect`, image as texture, `uProgress` shader uniform animated
  on viewport entry (ScrollTrigger).

## 2 · 2026 inflection: WebGPU + TSL
Production sites run **Three.js + R3F with TSL** (Three.js Shading Language):
node-based materials that **compile to BOTH WebGL and WebGPU**, giving automatic
WebGL fallback. Target WebGPU without dropping compatibility. [primary — 3-0]
TIME-SENSITIVE: three.js WebGPURenderer hit production maturity + Safari shipped
WebGPU in 2026 — re-verify periodically.

## 3 · 3D asset pipeline (spec-level, most durable)
- **Geometry:** **Draco** = geometry ONLY (no morph targets/animation).
  **Meshopt** (`EXT_meshopt_compression`) = geometry + morph targets + keyframe
  animation. → rigged/animated models need Meshopt. [gltf-transform.dev, Khronos — 3-0]
- **Textures:** **KTX2/Basis** — **UASTC** (high quality, larger) vs **ETC1S**
  (small, lower quality). They transcode to native GPU formats and **stay
  compressed in VRAM** — cut GPU memory, not just download. [Binomial, Khronos — 3-0]
- **One-pass tool:** **`gltfpack`** (meshoptimizer) — vertex-cache opt,
  quantization, mesh-merging (cuts draw calls), animation resampling, node
  pruning. Default = GPU-optimized `.glb`; `-c` = compressed for download. [meshoptimizer.org — 3-0]

## 4 · Performance: the compositor is the whole game
- **S-Tier (smooth even under blocked main thread):** only `transform`,
  `opacity`, `filter`, `clip-path` — **and ONLY via CSS/WAAPI.** GSAP-driven
  transforms run on the **main thread** and ARE jank-vulnerable. (Only
  non-unanimous claim, 2-1 — do not over-read "transforms are always free.") [motion.dev]
- **Worst-tier:** animating `width`/`margin`/`border`/layout props → reflow that
  scales with DOM tree size.
- **Bottleneck is render work, not JS runtime** (JS calc = sub-millisecond).
- **GPU/battery control for scroll-WebGL:** (1) R3F `frameloop="demand"` —
  render only when a mesh is in view; (2) **selective rendering** — off-screen
  scenes skip their ENTIRE render pass (no draw calls, no GPU work). [r3f-scroll-rig, Shader.se — 3-0]

## 5 · Canonical GSAP scroll techniques
- **Scrub:** `scrub: true` = instant scrollbar link; `scrub: 0.5` = 0.5s catch-up.
- **Pin:** ScrollTrigger pins trigger + auto-adds padding (`pinSpacing`).
- **Velocity skew:** `clamp(self.getVelocity() / -300)` → `skewY`, clamp ±20°,
  apply via `gsap.quickSetter` (NOT a per-frame tween). [gsap.com + official CodePen eYpGLYL — 3-0]
- GSAP went fully free in 2025; v3 API current.

## 6 · The slop line (empirical UX)
NN/g: scroll-triggered animation creates **artificial delay users read as system
lag** ("I hate that it has to load every single section"). **Even ~1s is
noticeable.** RULE: **animate only secondary/supporting content, NEVER primary
bodies of text.** [NN/g — 3-0]

## 7 · Accessibility gate (hard requirement)
`prefers-reduced-motion` is WCAG-recognized (**Technique C39 / SC 2.3.3**).
Scroll-driven element movement beyond content scroll can **trigger vestibular
disorders** → parallax/scroll-motion is a primary suppression target. [W3C — 3-0]

## Decision guide — reach for X when…
- **CSS/WAAPI transforms** → simple reveals/hovers that must survive a busy main thread.
- **GSAP + ScrollTrigger** → orchestrated scroll sequences, pins, scrubs, velocity (main-thread, accept it).
- **Lenis / ScrollSmoother** → DOM↔WebGL must align, or you want controlled scroll feel.
- **Three.js + R3F + r3f-scroll-rig** → WebGL synced to DOM layout.
- **TSL / WebGPU** → cutting-edge shaders that still need a WebGL fallback.
- **Draco** → static geometry · **Meshopt** → animated/rigged · **gltfpack -c + KTX2** → always pre-ship.
- **frameloop="demand" + selective rendering** → any scroll-driven WebGL.

## Guardrail checklist (ship gate for heavy interactive)
- [ ] `prefers-reduced-motion` honored (kill scroll-driven movement especially)
- [ ] No scroll animation on primary reading content (secondary only)
- [ ] Animate only transform/opacity/filter/clip-path — never layout props
- [ ] WebGL on-demand / selective — off-screen scenes skip their render pass
- [ ] Models: gltfpack + Draco/Meshopt (per animation needs) + KTX2 textures
- [ ] WebGL fallback (or TSL dual-compile) for unsupported GPUs
- [ ] No perceptible (>~1s) delay added to content access

## 8 · 2D motion decision matrix (filled 2026-06 via inline search)
Confidence: the *direction* (Rive = small binary + GPU + interactive; Lottie =
AE workflow, bigger JSON, playback-first) is well-corroborated across sources.
Exact FPS figures come from ONE vendor-adjacent MOBILE benchmark — treat as
illustrative, not a measured web number.

| Tool | Format / size | Runtime cost | Interactivity | Authoring | Reach for when… |
|------|---------------|--------------|---------------|-----------|-----------------|
| **CSS** | none (markup) | compositor (transform/opacity) — cheapest | none beyond `:hover`/state | hand-coded | ~80% of UI motion: hovers, spinners, reveals, state transitions. The default. |
| **SVG + CSS/GSAP** | tiny vector | cheap–moderate | via CSS/JS | hand or designer | icon/logo animation, line/path draws — avoids Lottie's lib tax |
| **SMIL (`<animate>`)** | in-SVG | — | declarative only | hand | basically NEVER — browser-support/maintenance dead end; use CSS or JS |
| **GSAP** | JS engine (~core 23KB min, ~half gzipped) + plugins | main-thread (jank-vulnerable under load) | full programmatic | code | orchestrated multi-step sequences, scroll-linking (ScrollTrigger), precise control. MIT-licensed since 2025 (Webflow). |
| **Lottie** | `.json` (bloaty) / `.lottie` 50–70% smaller; lib ~60KB gz | SVG renderer (DOM-heavy) OR Canvas/WebGL2 (+OffscreenCanvas worker via dotlottie-web) | playback-first; a State Machine landed in LottieFiles' web Creator late 2025 (vendor claim) | After Effects → Bodymovin (designers' existing tool) | complex illustrative/character animation authored by motion designers, mostly played back |
| **Rive** | `.riv` binary, ~10–15× smaller than Lottie JSON | WASM + GPU renderer | native **State Machine** (inputs/conditions, no code) — built for interactivity | proprietary Rive editor (learning curve, smaller ecosystem) | interactive characters/UI reacting to input/state/scroll; tight size + perf budgets |

Key numbers (cite + caveat):
- Rive vs Lottie size: Duolingo reported ~**15× smaller** swapping Lottie→Rive (illustrative example 240KB→16KB). [rive.app + multi-source]
- One **mobile** benchmark: Lottie ~17fps vs Rive ~60fps — vendor-adjacent (callstack), NOT web-measured; magnitude corroborated, exact fps varies.
- The "**60KB Lottie tax**": a single CSS-animated SVG icon avoids the ~60KB-gzipped lottie-web runtime; SVG was ~80.6% of animation exports (Aug 2025) — for one icon, CSS+SVG wins.
- dotlottie-web backends: Software (Canvas2D) / WebGL2 / WebGPU (experimental) + `DotLottieWorker` (OffscreenCanvas).

Decision shortcuts:
- Single icon / spinner / hover → **CSS** (never pay Lottie's lib tax for one icon).
- Designer-authored illustration, playback only → **Lottie/dotLottie**.
- Same, but it must react to input/state/scroll, or size+perf is tight → **Rive**.
- Code-orchestrated sequence or scroll-linked → **GSAP**.
- SVG line/logo draw → **SVG + CSS/GSAP** (NOT SMIL).

Honesty: the Lottie↔Rive interactivity gap is narrowing (LottieFiles State Machine, late 2025 — vendor messaging, unverified by independent test). Rive's real cost is the proprietary editor + smaller community, not the runtime.
Sources: rive.app/blog/rive-as-a-lottie-alternative, lottiefiles.com/blog (Rive comparison), callstack.com (mobile benchmark), github.com/lottiefiles/dotlottie-web, artofstyleframe.com (CSS vs GSAP 2026), css-tricks.com/comparison-animation-technologies.

## Gaps — NOT verified, do not state as fact (see [performance-budgets.md])
- **Hard budgets unverified:** no surviving claims on target poly counts, GLB /
  texture file-size caps, draw-call ceilings, LOD thresholds, or measured
  LCP/INP/CLS deltas. Source separately (Three.js Journey, model-viewer guidance,
  studio postmortems) before quoting numbers.
- **2D motion matrix:** FILLED in §8 (inline search 2026-06). Caveat: exact FPS
  figures are one vendor-adjacent MOBILE benchmark — cite as illustrative, and the
  late-2025 Lottie State Machine is vendor messaging, not independently verified.
- **Pricing/scoping unverified:** how Active Theory / Lusion / Resn / Immersive
  Garden / Unseen scope+price bespoke 3D — no claims survived (see [agency-process-components.md]).
- **Killed claims (do NOT use):** "reverse-order FBO scene transition" (0-3);
  "GSAP+Three+Astro+Barba is THE canonical stack" (1-2 — one valid combo, not canonical).
