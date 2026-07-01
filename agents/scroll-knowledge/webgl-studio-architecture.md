# Studio WebGL scroll-site architecture

## Canonical app skeleton (vanilla studio pattern)
- One `App` class composing 4 modules — `Pages` (router/transitions; wraps Taxi.js returning promises so transitions sequence with animations), `Scroll` (thin Lenis wrapper, subscribe/unsubscribe), `Dom` (DOM-side animation), `Gl` (ALL WebGL). ONE requestAnimationFrame in App.render(), one time value passed down, one resize fanned out. Modules never own loops or listeners. (Gabriel Contassot Codrops case study; mirrors Bizarro/Active Theory style.)
- **Track class pattern** (hand-rolled ScrollTrigger for GL): `Observe` wraps IntersectionObserver (inview flag); `Track extends Observe` computes 0–1 journey-through-viewport from cached bounds + scroll offset. Bounds recalc only on resize; rendering skipped when !inview.
- Event-bus variant: tiny emitter (mitt) with events `tick(time, dt)`, `resize(w,h,dpr)`, `scroll(current, velocity)`, `pagein/pageout`. Bruno Simon's "Experience" structure is the copied reference: singleton Experience → Sizes, Time, Camera, Renderer, Resources, World; each an EventEmitter.
- Studio stacks: Astro or plain Vite + **Taxi.js** (Barba successor) rather than React; GL components must destroy/recreate per page transition.
- **Alien.js** (pschroen): WebGL utilities + render-pipeline helpers used in SOTD portfolios — Photoshop-style stack of render layers, each individually scalable for perf.

## ogl vs three.js
- **ogl**: zero deps, ~10× smaller, three-like API; no loaders/materials ecosystem — you write every shader. Pick for DOM-driven shader sites (galleries, image distortion, marquees). Ships `Flowmap` (mouse-trail distortion), `Post`, MSDF `Text` — exactly the scroll-gallery primitives.
- **three.js** when: glTF, PBR/environment lighting, post chains, instancing, team familiarity.
- **curtains.js is legacy** (dev stopped ~v8, 2022). Successor: **gpu-curtains** (WebGPU-first, WebGL2 fallback, same DOM-plane-sync concept). New builds: ogl hand-roll or gpu-curtains.
- Contassot uses Twgl + a single fullscreen TRIANGLE (not quad — remapped UVs, no diagonal seam, less overdraw) for page background-color transitions, colors from data- attributes, tweened by GSAP.

## Preloaders (real progress)
- Two legitimate camps: fake/aesthetic (fixed ~2.8s count balanced against tiny payloads) vs **weighted real progress**: manifest `{name, type, url, weight}` with weight = file size; progress = Σ loaded weights / Σ total. Per-file byte progress via fetch + ReadableStream against Content-Length. three's LoadingManager.onProgress counts FILES not bytes — lies with one big glb.
- Resolve with a minimum display time: `Promise.all([loadPromise, delay(800)])`.
- **Hide first-frame cost inside the loader**: `renderer.compileAsync(scene, camera)` (KHR_parallel_shader_compile, non-blocking) + `renderer.initTexture(tex)` per texture — the fix for "loader hits 100% then freezes".
- Progressive priority: hero assets → resolve loader → below-fold scenes load in background gated by IO/scroll. R3F: useGLTF.preload + Suspense per section; `<link rel="preload">` the first-scene glb; wireframe/low-poly placeholder hot-swapped on load.

## Assets & memory
- Atlas gallery thumbnails/UI sprites (one texture + UV offsets) — per-image textures = bind per draw, expensive on mobile GPUs.
- KTX2 split: UASTC for hero/normal maps (quality), ETC1S for secondary (size). A 200KB PNG can occupy 20MB+ VRAM decoded; Basis stays compressed (~10×).
- `BatchedMesh` (r156+) = different geometries, one material, one draw. Target **<100 draw calls/frame**; watch `renderer.info.render.calls`.
- Disposal on page transitions: geometry/material/texture/renderTarget `.dispose()` + ImageBitmap-backed GLTF textures need `texture.source.data.close?.()` (known leak). Growing `renderer.info.memory.*` across routes = leak detector.

## Render-on-demand
- Scroll sites are the ideal on-demand case. R3F: `frameloop="demand"` + `invalidate()` from Lenis scroll callback + pointer handlers. Vanilla: dirty flag checked in the single rAF, early-return before renderer.render.
- Caveat: velocity-decay effects need frames after scroll stops — keep invalidating while `|target−current| > ε`.
- `renderer.setAnimationLoop()` over raw rAF (XR-safe, clean teardown).
- Continuous loops only when an ambient time-based shader animates everywhere; then pause via IO on canvas + visibilitychange.

## Multi-scene single canvas
- Standard: one fullscreen fixed canvas, multiple logical scene components, each owning meshes + a Track/ScrollTrigger binding. Two styles:
  1. **Shared scene graph**: all sections' objects in one Scene along a scroll axis; camera/content translates with smoothed scroll; cull via per-object visible flags.
  2. **Scissor pattern** (three's webgl_multiple_elements example): per DOM placeholder, per frame: getBoundingClientRect → skip offscreen → setScissor/setViewport → render that scene+camera. One context, N scenes — avoids the ~8–16 WebGL context browser limit. R3F packaging: **drei `<View>`**.
- Scene module interface studios converge on: `init/show/hide/update(time, scroll)/resize/destroy`, mounted by a SceneManager keyed by route/section; scene-to-scene transitions via render targets crossfaded in a final composite quad.

## Quality tiers & degradation
- **detect-gpu** (pmndrs) at startup: returns `{tier, fps, isMobile, gpu}` from renderer-string benchmark matching. Tiers: 0 = ship non-WebGL fallback; 1 ≥15fps; 2 ≥30fps; 3 ≥60fps. Weaknesses: Apple masks renderer strings; new GPUs miss the DB → treat as initial guess.
- Map tiers to ONE config object `{dpr, shadowMapSize, postprocessing[], particleCount, msaaSamples}` — not scattered ifs. Shadow maps: 512–1024 mobile / 1024–2048 desktop / 4096 hero.
- **Runtime adaptation beats static**: rolling avg frame time over 30–60 frames; >20ms → step down a ladder (post-processing first, then DPR 1.5→1.25→1, then effect density); step back up after sustained headroom. R3F: `<PerformanceMonitor onDecline/onIncline>`, `<AdaptiveDpr>`, `performance.regress()` (lowers res during scroll, restores at rest — purpose-built for scroll sites).
- Tier 0 always gets a real fallback page (static renders of scenes as images) — reduced-motion-as-second-design philosophy.
- WebGPU expectation: 2–10× only in draw-call-heavy/compute scenarios; WebGL fine under ~100 draw calls.

## Case-study reading list
Codrops: Gabriel Contassot '24, Oscar Pico '24 (ogl), Stas Bondar '25, Stefan Vitasović (Next+R3F), Rogier de Boevé '24 (layered render pipeline, Alien.js).

Sources: tympanus.net case studies · github.com/oframe/ogl · github.com/pmndrs/detect-gpu · r3f scaling-performance docs · utsubo 100 three.js tips
