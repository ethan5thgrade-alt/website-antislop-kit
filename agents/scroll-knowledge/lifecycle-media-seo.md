# Page lifecycle, media, SEO & loading orchestration

## bfcache (back/forward cache) — the invisible animation killer
- Back-navigation restores the page FROZEN, not rebuilt: DOM keeps all GSAP-modified inline styles, animations stopped mid-state, Lenis's lerp state stale. Users hitting "back" see a half-animated corpse.
- Fix pattern: `window.addEventListener('pageshow', (e) => { if (e.persisted) { ScrollTrigger.refresh(); /* or full kill + re-init; resync Lenis: lenis.scrollTo(window.scrollY, { immediate: true }) */ } })`. Cleanup in `pagehide`, re-setup in `pageshow`.
- Spec quirk: `history.scrollRestoration = 'manual'` does NOT apply when `pageshow.persisted === true` — bfcache restores scroll itself regardless.
- Don't add `unload` listeners (they disable bfcache entirely — slower back-nav sitewide); `beforeunload` conditionally too.

## Memory-leak debugging workflow (animation sites)
- Chrome Memory panel → Heap snapshot → filter class list by **"Detached"** → detached DOM trees = elements removed but still referenced (killed-but-not-reverted triggers, listeners, closures over removed sections).
- Workflow: snapshot → navigate/route-swap a few times → second snapshot → comparison view → growing Detached count = leak. **Retainers panel** tells you WHAT holds the reference (look for GSAP timelines, ScrollTrigger arrays, event listeners).
- Allocation timeline (blue bars = still-held allocations) for finding which interaction leaks.
- The usual suspects on scroll sites: `st.kill()` without revert (pin-spacers), unremoved gsap.ticker callbacks, Lenis instances per route, Three.js geometries/textures without dispose (check `renderer.info.memory`).

## Scroll-controlled / background video
- Autoplay contract: `autoplay muted loop playsinline` — all four. iOS requires muted + playsinline to even consider it; without playsinline iOS forces fullscreen. Android Data Saver can still block loading.
- IO play/pause pattern: play at ≥50% visible, pause when out — saves battery, and keeps decode resources for the visible scene.
- Background loops: 5–12s sweet spot; **HLS beats MP4** for anything substantial (adaptive bitrate; hls.js on Chromium/Firefox, native on Safari). For SCRUBBED video stick to the WebCodecs/keyframe-dense paths in the core manual — HLS is for playback, not scrubbing.
- Always a `poster` (it's the LCP candidate); `preload="metadata"` until near viewport.

## How Googlebot actually sees scroll-animated pages
- Two waves: raw HTML crawl (fast, frequent) → Web Rendering Service (Chromium render, executes JS, waits for network idle — sometimes days later, budget-dependent).
- **WRS scrolls the viewport but not exhaustively** — `loading="lazy"` images far below the fold may never load during render → missing from Google Images, alt text lost. Eager-load anything SEO-relevant.
- Google indexes what's in the rendered DOM — **`opacity: 0` content in the DOM is fine** (the FOUC-prevention pattern is SEO-safe), but content mounted on click/hover/scroll-trigger (not in DOM until interaction) is INVISIBLE to Google. `visibility: hidden`/`display: none` content is devalued; content added 3–5s late may miss the render snapshot.
- Pinned sections are just DOM order to Google — fine. Canvas/WebGL text doesn't exist to crawlers — the DOM-twin rule is an SEO rule, not just a11y.
- Verify with Search Console URL Inspection → rendered HTML; or curl the Google cache. SSR/SSG the content layer (animations enhance on top) is the bulletproof architecture.

## Loading orchestration (animation-heavy landing pages)
- **Astro islands** is the strongest architecture for scroll-heavy marketing sites: zero JS by default, each interactive scene an island; `client:visible` directive = a scene's JS loads only when scrolled near — automatic code-splitting along the scroll axis. Pair with vanilla GSAP for the page-level scroll story (no hydration needed at all).
- **Partytown** moves GTM/GA4/Pixel to a web worker — third-party tags are main-thread poison for scroll smoothness (each adds non-passive listeners and long tasks straight into INP). On any animation-heavy client site with marketing tags, Partytown (or at minimum `defer` + delayed tag injection until first scroll/idle) is part of the animation work.
- Loading order for a flagship page: critical CSS + hero poster → hero interactive → fonts (`document.fonts.ready` → refresh) → below-fold scene assets gated by IO → tags last (idle/worker).

Sources: web.dev/bfcache · whatwg/html#350 · Chrome DevTools memory docs · Mux video best-practices · Chrome autoplay policy · Google JS SEO docs + WRS analyses · Astro islands/partytown docs
