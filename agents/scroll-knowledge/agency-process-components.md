# Agency process, pricing, WordPress delivery + prebuilt component ecosystems

## Design-to-build pipeline
- Write the narrative in **plain prose first, zero visual thinking** (journey steps, tension, reveal) — then design. Storyboard each scroll scene as low-fi film-style sketches (exposes ~80% of narrative inconsistencies pre-dev).
- 5 phases: story structure → content segmentation into scroll sections → interaction design → technical architecture → testing.
- **Developers join during art direction, not after** — integration built alongside narrative.
- Resist "scrollytelling everywhere": anchor it on the one page whose narrative justifies it.
- Prototyping: Figma CANNOT express scroll-trigger logic (layout review only); hybrid = Figma ideation → Rive for production micro-interactions (state machines export to runtime) → Spline for 3D; AE→Lottie locks exact timing into a dev-consumable file.

## Motion specs
- Four mandatory fields: Element (component + property), Transformation (explicit values — "move 300px left"), Duration (ms; UI rarely >1s), Motion curve (named bezier from a shared library). Plus Delay + Choreography (timeline chart; free Figma "Motion Specsheet library").
- Tokenize durations (`F2` = 200ms); easing taxonomy: entrance = ease-out, exit = ease-in, standard = ease-in-out.
- Spec sentence: "Input fields slide up from bottom on focus, 200ms, ease-out."
- Flag for review: motion covering >1/3 viewport or flashing >3×.

## Pricing & scoping (real numbers)
- Animation work: $300 simple → $2,000+ complex scroll pieces; agency hourly $40–120; premium animated sites $3k–30k.
- Metabole (premium EU studio): scrollytelling SECTION in an existing site €8k–15k; full-page experience €25k–60k — they sell sections over full pages unless narrative demands.
- Bake in 20–50 strategy hours; line-item the testing of interactions BETWEEN animated sections.
- Client ROI framing: "positioning capital," tracked via scroll depth, dwell time, qualified-lead conversion.

## WordPress / page-builder delivery
- Elementor lanes: (1) Animation Addons plugin (no-code GSAP ScrollTrigger UI — choose when client self-edits); (2) enqueue GSAP via functions.php / Code Snippets; (3) HTML widget + classes.
- Bricks: per-element custom JS makes hand-coded ScrollTrigger natural (BricksLabs horizontal-scroll recipe); Next Bricks addon = no-code GSAP lane.
- Handoff rule: plugin-based when client maintains the site; code-snippet lane only with a maintenance contract (builder DOM/classes change under updates and break selectors).

## Prebuilt component ecosystems (React)
- **Aceternity UI** (~200+ free, Tailwind + Motion, some Three.js — those add ~600KB and tank low-end FPS; MIT). Signature scroll pieces: Sticky Scroll Reveal, Tracing Beam, Container Scroll (tilting hero screen), Hero Parallax, Parallax Scroll grid, MacBook Scroll, Timeline, Gemini Effect (multi-path SVG stroke scrub). Internals are uniform `useScroll({target, offset}) + useTransform` with hardcoded ranges → customization = edit offsets/ranges/colors inline. All need 'use client'.
- **Magic UI** (~150, Motion-only, MIT, sub-5KB each, cleanest shadcn CLI: `npx shadcn add "@magicui/..."`). Scroll: Scroll Progress, **Text Reveal** (pinned per-word opacity scrub — flagship), Scroll Based Velocity (Motion equivalent of the GSAP timeScale marquee), Blur Fade. Magic = restrained dev-tool polish; Aceternity = theatrical dark-SaaS.
- **React Bits** (110+, 4 flavors CSS/Tailwind × JS/TS; default plain-CSS flavor is RSC-safe, no 'use client'; heavier ones pull **GSAP**/Three/OGL/Matter — the main copy-paste library with GSAP underpinnings). License MIT + Commons Clause (fine in client work; can't resell the library). Vue port: Vue Bits.
- Others on the shadcn registry: Animate UI, Motion-Primitives (in-view entrances), ui-layouts.com (alt Sticky Scroll/Hero Scroll), Cult UI, 21st.dev (community marketplace; ~21 scroll components). **shadcn CLI v4 (Mar 2026)**: namespaced cross-registry installs — directly consumable by Claude Code (`npx shadcn add @namespace/component`).
- **Osmo (osmo.supply)** — the GSAP-native paid vault (Dennis Snellenberg / Ilja van Eck): 150+ production components, vanilla JS + Webflow flavors, page transitions, navs. ~€25/mo quarterly, €599 lifetime; unlimited client projects, no redistribution. The prebuilt lane for GSAP/Lenis/Webflow projects (≠ gsapvault.com).

## Tailwind v4 + animation utilities
- v4 killed tailwind.config keyframes — custom animations live in CSS `@theme` as `--animate-*` tokens with inline @keyframes; v3-era component keyframes need porting.
- **tw-animate-css** = successor to abandoned tailwindcss-animate (what shadcn adopted for v4): `animate-in/out`, `fade-in-*`, `slide-in-from-*`, `zoom-in-*` + duration/delay modifiers. Triggered only — pair with IO or animation-trigger.
- **tailwindcss-motion** (Rombo): `motion-preset-fade/slide/blur/bounce`, composable utilities, spring easings. Time-based, not scrubbed.
- True scroll-driven Tailwind utilities = small community plugins exposing timeline-view/animate-range — thin sugar over native CSS.

## Customization & judgment
- Copy-paste = ownership: edit useTransform ranges/offset arrays/stagger/classes directly; no upstream fixes — diff against source page when broken.
- First edit: swap hardcoded slate/black palettes to shadcn CSS variables (bg-background etc.) — stock palettes fight client brand tokens.
- Bundle: Motion-based libs share one ~34KB gzip Motion dep (LazyMotion + `m` cuts to ~4.6KB); don't mix one-off Three.js components into DOM pages.
- Coexistence: Motion's useScroll reads native scroll → Motion-based prebuilt sections keep working under Lenis (acceptable exception to one-engine rule for ISOLATED sections); don't scrub the same element from both engines; pinning-heavy scenes still get rebuilt in ScrollTrigger.
- **Most prebuilt components ship WITHOUT reduced-motion handling — adding the useReducedMotion() guard is a mandatory post-copy edit.**
- Prebuilt wins: $700-tier landing pages (Sticky Scroll Reveal + Text Reveal + Blur Fade = 80% of "feels premium" in <1hr), standard SaaS heroes. Hand-roll: multi-section orchestration, pinned narratives, signature brand motion, tight perf budgets.

Sources: Metabole scrollytelling guide · IBM UX motion specs · PkgPulse ecosystem guides · ui.aceternity.com · magicui.design · reactbits.dev · osmo.supply · shadcn CLI v4 changelog · animation-addons.com · brickslabs.com
