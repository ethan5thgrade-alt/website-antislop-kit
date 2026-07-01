# React / Next.js production integration

## @gsap/react — useGSAP exact API
- `npm i @gsap/react`; `gsap.registerPlugin(useGSAP)` (yes, register the hook like a plugin).
- Signatures: `useGSAP(func)`, `useGSAP(func, deps[])`, `useGSAP(func, { scope, dependencies, revertOnUpdate })`, and config-only `const { context, contextSafe } = useGSAP({ scope })`.
- **Default deps = `[]`** (runs once) — unlike useEffect. Pass `dependencies` explicitly for re-runs on state change.
- `revertOnUpdate: true` reverts all GSAP objects on every dep change; default false reverts only on unmount.
- Internally gsap.context + isomorphic effect — SSR-safe; never hand-roll useIsomorphicLayoutEffect for GSAP.
- **contextSafe** — anything creating tweens AFTER the hook body (clicks, timeouts, resize) must be wrapped or it leaks past cleanup:
  ```js
  const { contextSafe } = useGSAP({ scope: container });
  const onClick = contextSafe(() => gsap.to('.box', { rotation: 180 }));
  // or inside the callback: useGSAP((context, contextSafe) => { ... }, { scope })
  ```
  contextSafe'd fns inherit the scope for selector text. Listeners still need manual removeEventListener in the returned cleanup.
- gsap.context() raw: only outside React / class components. Don't nest a manual context inside useGSAP.

## Strict mode / hydration
- React 18/19 dev strict mode double-mounts; useGSAP survives (full revert on synthetic unmount). Without it: duplicate pin-spacers, doubled markers, from() capturing animated state (element stuck invisible), "pin works from bottom but not from top".
- Hydration mismatches = GSAP writing inline styles before hydration. Fixes: ALL gsap calls inside useGSAP; never gsap.set() at module scope or during render; guard measurements behind the effect.
- useGSAP runs post-hydration → `gsap.from()` reveals FLASH content first (FOUC). Production pattern: initial state in CSS (`opacity: 0` / `visibility: hidden`), animate with `gsap.to()`/`autoAlpha`. Don't pre-hide via SSR'd inline styles.

## Next.js App Router
- `'use client'` in any file importing @gsap/react. Architecture: server components for data/layout; animation in leaf client components accepting `children` (RSC children pass through serialized — a client wrapper does NOT force children client-side).
- registerPlugin at module top of client file is safe (plugins no-op without window). Lazy-load heavy plugins: `useGSAP(async () => { const { ScrollTrigger } = await import('gsap/ScrollTrigger'); ... })` or `next/dynamic(..., { ssr: false })` for whole scenes.
- Route changes: layout.tsx persists, page.tsx remounts. For animations in persistent layouts: key a wrapper with usePathname (`<div key={pathname}>`) or use template.tsx (remounts by design). NEVER `ScrollTrigger.killAll()` in component cleanup — kills other components' triggers.
- ScrollTrigger (3.7+) sets `history.scrollRestoration = 'manual'` → breaks Next's scroll-to-top on nav. Fix: `window.scrollTo(0,0)` in a pathname effect (or `lenis.scrollTo(0, { immediate: true })`).
- Refresh timing after nav: `requestAnimationFrame(() => ScrollTrigger.refresh())`; `document.fonts.ready.then(refresh)`; next/image → refresh in onLoad or reserve dimensions.
- Reload bug: browser restores scroll before ST measures → spurious onEnter/onToggle for everything above restored position.

## lenis/react (package `lenis`, import `lenis/react`)
- @studio-freight/react-lenis and hamo are RETIRED. Current: `import { ReactLenis, useLenis } from 'lenis/react'`.
- `<ReactLenis root>` drives the html scroller + exposes instance to useLenis; `root="asChild"` for custom wrappers; instance via `lenisRef.current?.lenis`.
- `useLenis(callback, deps, priority)` — idiomatic one-liner: `useLenis(ScrollTrigger.update)`.
- Canonical wiring (client component wrapping children in root layout):
  ```jsx
  'use client';
  const lenisRef = useRef(null);
  useEffect(() => {
    const update = (t) => lenisRef.current?.lenis?.raf(t * 1000);
    gsap.ticker.add(update); gsap.ticker.lagSmoothing(0);
    return () => gsap.ticker.remove(update);
  }, []);
  <ReactLenis root ref={lenisRef} options={{ autoRaf: false }}>{children}</ReactLenis>
  ```
  **`autoRaf: false` is load-bearing** — internal rAF + gsap.ticker double-advance is the #1 React jitter cause.
- Lenis animates NATIVE scroll → no scrollerProxy needed with `root` (unlike Locomotive). Only nested-wrapper mode needs proxying.
- Framer Motion coexistence: drive Lenis from Motion's `frame.update()` when Motion owns the loop.
- Import `lenis/dist/lenis.css` or you get two scrollbars / no smoothing.

## Production bug quick table
- Pin works once, breaks after client nav → stale trigger in persistent layout / missing refresh → key-by-pathname + rAF refresh.
- Pin-spacer wrong dimensions in dev only → strict-mode double-create without useGSAP.
- from() element stuck invisible after fast nav-back → context not reverted → useGSAP or immediateRender: false.
- Markers drift → late layout shift (fonts/next-image) → refresh hooks.

Sources: github.com/greensock/react · gsap.com/resources/React/ · darkroomengineering/lenis packages/react · GSAP forums (hydration Next 15, scroll position after route change)
