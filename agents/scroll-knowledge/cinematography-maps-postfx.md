# 3D camera cinematography, scrollytelling maps, post-processing

## Camera craft for scroll scenes
- Vocabulary that changes the feel: **dolly** = move the camera (parallax between near/far objects — feels physical); **zoom** = change FOV/focal length (flat magnification — feels optical). Scroll stories usually want DOLLY for travel and reserve FOV changes for effect.
- **Dolly zoom (Vertigo effect)**: move camera forward while widening FOV (or back + narrowing) keeping subject size constant — `fov = 2·atan(frustumHeight/2 / distance)` solved per frame as distance changes. Scrubbed by scroll = the single most cinematic cheap trick for a product reveal climax.
- **Spline camera paths**: `THREE.CatmullRomCurve3(points)` → `curve.getPointAt(progress)` for position + either `curve.getPointAt(progress + ε)` lookahead or a separate lookAt-target curve. Two curves (position + target) scrubbed together is the standard cinematic rig (DEPT agency pattern). Bake complex paths in Blender instead when art direction is heavy.
- **camera-controls** (yomotsu) — OrbitControls replacement with smooth damped transitions: `dollyTo`, `setLookAt(...args, true)` (animated), `lerpLookAt`, focal offsets. Scrub `setLookAt` targets per scene for "guided orbit" stories where the user can also drag.
- **three-story-controls** (NYT!) — purpose-built camera toolkit for 3D scrollytelling: ScrollAdaptor maps scroll to camera-rig poses, StoryPoints pattern, FreeMovement fallback. The data-journalism-grade option.
- Focal/FOV grammar: 35 fov ≈ product photography; <25 ≈ telephoto compression (luxury, flattening); >60 ≈ wide drama/distortion (use sparingly, distorts edges).
- Camera shake on velocity: CustomWiggle recipe from custom-motion-feel.md applied to camera position/rotation, amplitude from `|velocity|`.

## drei catalog for scroll scenes (beyond useScroll)
- `<ScrollControls pages damping>` creates an HTML scroll container in FRONT of the canvas; `<Scroll>` moves 3D children with scroll; `<Scroll html>` moves DOM overlay children in sync.
- `useIntersect(visible => ...)` — per-mesh visibility callback for render culling/lazy effects inside the scroll world.
- `<Preload all />` — pre-compiles/uploads everything during startup (pairs with the loader-screen pattern).
- `<View>` — multiple scenes tracking DOM divs on one canvas (scissor pattern packaged).
- `<PerformanceMonitor>`, `<AdaptiveDpr>`, `performance.regress()` — quality ladder (see webgl-studio-architecture.md).
- Caveat: drei `<Html>` inside `<ScrollControls>` has known positioning issues — prefer `<Scroll html>` for overlay DOM.

## Post-processing scrubbed by scroll (pmndrs postprocessing / react-postprocessing)
- `<EffectComposer>` merges effects into minimal passes — much faster than three's legacy EffectComposer chain (which is also dead in WebGPU; TSL nodes replace it there).
- **Bloom is selective by materials**: set `luminanceThreshold: 1` so nothing glows by default, then push chosen materials' colors above 1 (`emissiveIntensity`, color values >1 with `toneMapped={false}`) — "the neon sign turns on as you scroll" = scrub emissiveIntensity, not bloom settings. SelectiveBloom exists but plain Bloom + lifted colors performs better.
- **DepthOfField**: scrub `focusDistance`/`bokehScale` for rack-focus storytelling (focus pulls from foreground product to background context — a film-language beat almost nobody uses on the web).
- Scrub effect uniforms imperatively: keep a ref to the effect, set `effect.uniforms.get('...')value` or props via useFrame from scroll progress — don't re-render React per scroll tick.
- Budget rule: post-processing is full-screen overdraw — the FIRST thing the quality ladder drops on weak GPUs (≤2–3 fullscreen passes on mid-range mobile, see performance-budgets.md). Chromatic aberration + vignette + noise are nearly free; bloom and DOF are not.

## Scrollytelling maps (Mapbox/MapLibre)
- **mapbox/storytelling template** (github) = the production standard for map stories: a config of chapters `{id, title, description, location: {center, zoom, pitch, bearing}, mapAnimation: 'flyTo'|'easeTo'|'jumpTo', onChapterEnter: [{layer, opacity}], onChapterExit: [...]}` — scrollama drives chapter enter/exit, map `flyTo`s between configured views, layer opacities crossfade per chapter.
- Use the template's `helper.html` to dial in center/zoom/pitch/bearing per chapter interactively.
- The pattern generalizes: sticky map (or any stateful graphic) + scrollama steps + a chapters config object = the entire data-journalism scrollytelling genre (SF Chronicle, WaPo standard).
- MapLibre GL is the drop-in open-source fork when the client won't pay Mapbox; same API surface for this pattern. `flyTo` with custom `curve`/`speed` params controls the cinematic feel; `pitch` + `bearing` changes read as drone moves.
- Cost note: Mapbox bills by map loads — a viral scrollytelling piece can get expensive; MapLibre + free tiles (OpenFreeMap/Protomaps) is the zero-spend lane.

Sources: medium dolly-zoom three.js · deptagency cinematic camera path · github.com/yomotsu/camera-controls · nytimes.github.io/three-story-controls · react-postprocessing docs · github.com/mapbox/storytelling · docs.mapbox.com scroll-fly-to
