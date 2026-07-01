# The finish kit — cursors, magnetic UI, image transitions, Framer, anime.js v4

What separates a scroll site that's "done" from one that feels FINISHED: the layer of pointer-reactive polish around the scroll story.

## Magnetic buttons
- Pattern: on pointermove within a radius, compute offset from element center, apply proportional transform; on leave, tween back with elastic ease.
  ```js
  el.addEventListener('pointermove', (e) => {
    const r = el.getBoundingClientRect();
    const x = e.clientX - (r.left + r.width / 2), y = e.clientY - (r.top + r.height / 2);
    gsap.to(el, { x: x * 0.35, y: y * 0.35, duration: 0.4, ease: 'power3.out' });
  });
  el.addEventListener('pointerleave', () =>
    gsap.to(el, { x: 0, y: 0, duration: 0.9, ease: 'elastic.out(1, 0.4)' }));
  ```
- Strength 0.2–0.4; move the label MORE than the button shell (nested magnetic, ~1.5×) for depth. Use `gsap.quickTo` for the move tweens (per-pointer-move perf). Desktop only — gate behind `(hover: hover) and (pointer: fine)`.

## Custom cursors
- One fixed element tracked with `gsap.quickTo(cursor, 'x'/'y', {duration: 0.3–0.6, ease: 'power3'})` — the LAG is the luxury (instant tracking looks like a bug; the native cursor already does that).
- States via data-attribute/class on hover targets: scale up over links, morph to "drag" label over carousels, blend-mode `difference` over images, shrink-dot over text. Hide native cursor only when the custom one fully replaces affordances (`cursor: none` is an a11y risk — keep native cursor + custom as a FOLLOWER on conservative projects).
- Velocity stretch: scale the cursor along its movement vector (rotate to `atan2(vy,vx)`, scaleX by speed) — same exponential-decay smoothing as everything else. Touch devices: disable entirely.

## WebGL image transitions (displacement maps)
- The classic: two textures + a grayscale displacement texture; fragment shader offsets UVs of both images by `disp.r * intensity`, crossfades by progress — GSAP tweens `progress` 0→1 on hover/click/scroll-enter.
  ```glsl
  vec2 d = texture2D(uDisp, vUv).rg * uIntensity;
  vec4 a = texture2D(uTex1, vUv + d * uProgress);
  vec4 b = texture2D(uTex2, vUv - d * (1.0 - uProgress));
  gl_FragColor = mix(a, b, uProgress);
  ```
- Displacement textures = clouds/noise/liquid/ink scans — each gives a different transition character (Codrops "Creative WebGL Image Transitions" catalogs ~20 variants). Hover ripple variant: feed pointer position as uniform, expand displacement radially from it.
- Ready-made: robin-dela/hover-effect (three-based), or ogl plane + the shader above (lighter). Scroll application: drive uProgress from section progress for slideshow-on-scroll scenes.

## Framer (the tool) — when the client is on it
- Framer's scroll stack is native Motion: **Scroll Transforms** (scrub position/scale/rotate/opacity against scroll, visual UI), **Appear effects** + scroll variants, combinable with hover/click variants. For custom behavior: **code overrides** (React HOCs using useScroll/useTransform) and code components from the marketplace.
- Webflow ↔ Framer 2026 decision: Webflow has native GSAP integration (late 2025) in the Designer — ScrollTrigger/SplitText sequences with real control; Framer is faster for designer-led scroll polish via Motion. Rule: marketing site, designer maintains it, fast iteration → Framer; complex orchestrated scroll narrative, performance tuning, CMS scale → Webflow+GSAP or code.
- Framer publishes React → its sites hydrate; heavy scroll pages on Framer ship more JS than equivalent Webflow/static builds — check INP on mid-range mobile before promising performance.

## anime.js v4 onScroll (when the project uses anime)
- `import { animate, onScroll } from 'animejs'`:
  ```js
  animate('.el', { translateX: [0, 500],
    autoplay: onScroll({ target: '.el', container: '.scroller',
      enter: 'bottom top', leave: 'top bottom',   // threshold syntax
      sync: true,    // true = scrub; or a number = smoothing (lerp-like); omit = play-on-enter
      debug: true }) // visual markers, ScrollTrigger-style
  });
  ```
- Returns a ScrollObserver: `.link(anim)`, `.refresh()`, `.revert()`. `sync: 0.5` gives scrub-with-lag. It's a competent mini-ScrollTrigger now — fine for sites already on anime v4; still no pinning (pair with CSS sticky).

Sources: gsapvault magnetic-cursor · GSAP forums magnetic threads · Codrops creative WebGL image transitions + liquid distortion · robin-dela/hover-effect · framer.com/academy scroll lessons · animejs.com/documentation/events/onscroll
