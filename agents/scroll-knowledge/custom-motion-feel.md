# Custom motion feel — easing, springs, inertia, spec translation

## CustomEase authoring
- `CustomEase.create("id", data)` — data = raw `cubic-bezier()` string (paste from cubic-bezier.com/Figma) or SVG path (`"M0,0 C0.2,0 0.1,1 1,1"`; M C S L Z; any coordinate space auto-normalizes). X must increase monotonically; **Y may exceed 0–1** — that's how you encode overshoot/anticipation a single cubic-bezier can't.
- Builds a lookup table at create time → **create all eases once at module scope**, never inside tweens/loops.
- `CustomEase.getSVGData("id", {width, height, path: "#viz"})` renders any ease to SVG — build an in-page ease-review tool for art-director sign-off; compare dev curve next to AE/Figma screenshot to catch mistranslation instantly.
- Multi-segment CustomEase can't round-trip to one CSS cubic-bezier; port complex eases to CSS via `linear(...)` sampling (Jake Archibald's linear-easing-generator) — encodes springs/bounces in pure CSS.
- Agency "signature ease" pattern — register one branded ease, use everywhere. The widely-copied "osmo ease": `CustomEase.create("osmo", "0.625, 0.05, 0, 1")` (aggressive in, long luxurious out).
- Premium family anchors: easeOutExpo `cubic-bezier(0.16, 1, 0.3, 1)`, easeOutQuint `cubic-bezier(0.22, 1, 0.36, 1)`, easeInOutExpo `cubic-bezier(0.87, 0, 0.13, 1)` — all strong-out/late-settle.
- `gsap.registerEase("name", p => …)` accepts any progress function — hook for spring solvers.

## CustomBounce / CustomWiggle
- `CustomBounce.create("myBounce", {strength: 0.7, squash: 3})` — strength 0–1 (0.9 many bounces); squash 2 typical, 4 exaggerated; `endAtStart: true` = drop-and-return loop.
- Squash-and-stretch idiom — two simultaneous tweens, one element, `transformOrigin: "center bottom"`:
  ```js
  gsap.from(el, { y: -200, duration: 2, ease: "myBounce" });
  gsap.to(el, { scaleX: 1.4, scaleY: 0.6, duration: 2, ease: "myBounce-squash", transformOrigin: "center bottom" });
  ```
- `CustomWiggle.create("w", {wiggles: 6, type: "easeOut"})` — types: easeOut (settle/jiggle), easeInOut (head-shake), anticipate (wind-up), uniform (alarm), random. Intensity comes from the tween's DELTA (`rotation: 30` > `rotation: 10`), not the ease. Camera-shake: wiggle x/y/rotation, 6–10 wiggles, small deltas, on scroll-velocity spikes.

## Spring physics — the numbers
- ζ (damping ratio) = `damping / (2·√(stiffness·mass))` — THE feel number: <1 overshoots, =1 critically damped, >1 sluggish.
- Speed scales with √(stiffness/mass); to change speed without changing bounce, scale damping by √(k·m) to hold ζ.
- Settle time ≈ `4 / (ζ·ω₀)` where ω₀ = √(k/m).
- Feel bands: ζ 0.5–0.7 playful; **ζ 0.8–1.0 "iOS premium"** (barely-there overshoot); >1 reads broken.
- Framer Motion defaults (stiffness 100, damping 10, mass 1) → ζ≈0.5 noticeably bouncy. Prefer perceptual API for design matching: `{type:"spring", duration: 0.8, bounce: 0.25}` (bounce ≈ 1−ζ), or `visualDuration`.
- react-spring vocabulary (tension/friction): default {170,26}, gentle {120,14}, wobbly {180,12}, stiff {210,20}, slow {280,60}, molasses {280,120}.
- Bake a spring into GSAP (underdamped closed form; tween duration MUST equal settle time T):
  ```js
  function springEase(z = 0.7, w0 = 12) {
    const wd = w0 * Math.sqrt(1 - z*z), T = 4 / (z * w0);
    return { dur: T, ease: gsap.registerEase("spring", p => {
      const t = p * T;
      return 1 - Math.exp(-z*w0*t) * (Math.cos(wd*t) + (z*w0/wd) * Math.sin(wd*t));
    })};
  }
  ```

## InertiaPlugin — flick feel
- Glides properties to rest from velocity; duration auto = velocity ÷ resistance (keep resistance constant so fast flicks travel farther — the physical expectation); clamp `duration: {min, max}`.
- `InertiaPlugin.track(el, "x,y")` ≥0.5s BEFORE the inertia tween (needs a sample window); then `inertia: {x: {velocity: "auto"}}`.
- Flick-to-snap carousels: `inertia: {x: {velocity: "auto", end: gsap.utils.snap(slideWidth), max: 0, min: -trackWidth}}` — momentum first, lands exactly on a slide. Pairs with Draggable (`inertia: true`) and Observer for dials/wheels.

## Lenis easing — what reads premium
- Two exclusive modes: **lerp** (exponential decay, default 0.1 — continuous fluid drift) vs **duration+easing** (each wheel input plays a fixed eased animation — more "designed"). easing ignored if lerp set.
- Lenis default ease = `t => Math.min(1, 1.001 - Math.pow(2, -10*t))` (easeOutExpo) — the de-facto premium scroll curve. Softer: easeOutCubic `t => 1-Math.pow(1-t,3)`. **Never ease-IN on scroll** (feels laggy on input); premium = instant response + long decay tail. duration 1.0–1.2; >1.5 feels like the page ignores the user.

## Per-scene scrub discipline
- Text masks/counters synced to copy → `scrub: true` (lag desyncs words from scroll). Canvas sequences/camera moves → 0.5–1. Background parallax/decoration → 1–2 (drift is the point).
- **Don't double-smooth**: with Lenis/ScrollSmoother already lerping, high scrub stacks lag-on-lag → mushy. Drop to true or ≤0.5 under a smoother.
- Siblings that must stay aligned share one scrub value — mismatch reads as a bug.

## Translating AE / Figma specs
- AE graph editor ↔ cubic-bezier: same math, different axes. AE keyframe influence % = handle X; "Easy Ease" (33/33) ≈ `cubic-bezier(0.33, 0, 0.67, 1)`.
- **Flow** (AE plugin, aaeplugins.com) is the handoff bridge — its two curve points ARE the four cubic-bezier numbers; copy verbatim. Reverse: curveeditor.com exports AE expressions from a web bezier.
- Multi-keyframe AE moves: (1) rebuild as GSAP timeline, one ease per segment with proportional durations; (2) Bodymovin/Lottie export and scrub (exact curves, zero translation); (3) sample whole compound curve into one CustomEase path.
- Figma spring handles are damping-ratio controls (horizontal = speed, vertical = overshoot/ζ), solved with WebKit SpringSolver — convert by matching ζ and settle time, not by eye. Designer hands you Figma spring + duration → `visualDuration` = their duration, `bounce ≈ 1 − ζ` from the vertical handle.

Sources: gsap.com CustomEase/CustomWiggle/Inertia docs · figma.com/blog/how-we-built-spring-animations · maximeheckel.com spring physics · Flow (aaeplugins.com) · curveeditor.com
