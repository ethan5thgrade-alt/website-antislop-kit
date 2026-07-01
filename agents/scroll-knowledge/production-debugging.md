# Production debugging — symptom → cause → fix (beyond GSAP's official mistakes page)

## pinnedContainer & nested pinning
- Trigger inside a pinned section fires too early/late → ST auto-offsets only triggers BELOW a pin in flow, not INSIDE one → `pinnedContainer: '.outer-pinned'` on the inner trigger. Not needed when the outer pin has `pinSpacing: false`.
- True pin-inside-pin doesn't work (inner won't stick / teleports) → can't fix an element whose ancestor is already fixed → restructure as sibling pins, or fake the inner pin with a y counter-tween scrubbed over the outer pin's range. pinnedContainer fixes triggering, never pinning.
- Callbacks in pinned scenes fire at scroll-distance positions, not visual moments → debug with markers + numbers, adjust start/end in pinned-scroll distance.

## containerAnimation limits
- `pin: true` and `snap` silently do nothing on containerAnimation triggers → fake snap via the OUTER vertical trigger (`snap: 1/(panels-1)`); fake inner pin with an x counter-tween inside the container timeline.
- Positions drift → container tween must be `ease: 'none'` (ST can't invert a nonlinear scroll→x map), and don't animate the trigger element horizontally.
- Real `overflow-x: scroll` element ≠ containerAnimation → use `scroller: el, horizontal: true`. Trigger never fires inside a scroll div = forgot `scroller:`.

## Pin-spacer failures
- Pin inside `display: flex` parent → overlap / can't scroll to end → pinSpacing auto-defaults to false under flex → set `pinSpacing: 'margin'` or wrap in a block div and pin that.
- Pinned grid child jumps/resizes at pin start → .pin-spacer becomes the grid child; placement props stop applying; % sizes resolve against spacer → put layout placement on a wrapper, pin the inner; or style `.pin-spacer` explicitly.
- Styles vanish when pinning initializes → `.parent > .child` / :nth-child selectors broken by spacer insertion → avoid positional selectors on pinned elements.
- One-frame jump at pin start, no transform ancestors → margin collapse stops when wrapped → swap collapsed margins for parent padding.
- "Rubbery"/laggy pin → CSS `transition: all` (or on transform) fighting per-frame transforms → remove transitions on anything ST moves. (Top recurring "jumpy pin" cause.)
- Video/iframe restarts at pin start → `pinReparent: true` moves the node (media reloads) → don't pinReparent media; remove the ancestor transform/will-change/**filter/perspective/contain** instead (all of those create containing blocks that kill fixed — not just transform).
- Ghost gaps / leftover spacers after teardown → kill() without revert → `ctx.revert()` / `st.kill(true)`. React StrictMode without useGSAP = NESTED pin-spacers, page grows every HMR.

## Pin jump / flicker / refresh loops
- Pin instantly completes → computed start === end (zero-height trigger pre-image-load, or no honest distance) → markers + verify start≠end.
- Page flickers, endless re-measure → pin toggles total height across the scrollbar threshold → scrollbar appears/disappears → resize→refresh loop → `html { overflow-y: scroll }` or `scrollbar-gutter: stable`.
- Subtle Safari/Firefox offset/jitter with `overflow-x: hidden` on html/body → hidden creates a scroll container on body in some engines → use `overflow-x: clip` (clips without a scroll container) or clip an inner wrapper.
- 1px jitter pinning inside a custom scroller div → wrong `pinType` → native-scrolling div wants `pinType: 'fixed'`; transform-smoothed content wants `'transform'` (the default for non-body scrollers).

## Lenis ↔ ScrollTrigger desync
- Micro-jitter → Lenis `autoRaf` AND gsap.ticker both advancing it → `new Lenis({ autoRaf: false })` when GSAP owns the clock.
- Pinned scenes lurch after a main-thread stall → missing `gsap.ticker.lagSmoothing(0)` (GSAP "makes up" lost time while Lenis's lerp paused).
- Can't reach new bottom after DOM injection → Lenis caches scroll limit → `lenis.resize()` THEN `ScrollTrigger.refresh()` (that order).
- Hash anchor scrolls then snaps back → native jump didn't update Lenis's lerp target → `lenis.scrollTo('#id')` or `new Lenis({ anchors: true })` (v1.1.16+).
- scrollTo a target inside/after a pin lands wrong → rects exclude pin travel → compute from the trigger: `lenis.scrollTo(st.start + progress * (st.end - st.start))`.
- ST `snap` rubber-bands under Lenis → two writers on scrollTop → use Lenis's snap plugin instead; never both.
- Native CSS scroll-snap dead under Lenis → lerped programmatic scroll defeats it → remove CSS snap, use Lenis snap plugin.
- **Never combine `ScrollTrigger.normalizeScroll(true)` with Lenis** → both intercept input → fights/frozen iOS scroll. Pick one.
- After normalizeScroll, nested carousels/maps stop responding to touch → it preventDefaults touchmove globally → `normalizeScroll({ allowNestedScroll: true })`.

## Lazy images & dynamic content
- Positions drift down-page with `loading="lazy"` images above → each late load grows layout post-measure; refreshing WHILE inside a pin itself jumps → real fix = reserve space (width/height attrs or aspect-ratio on every lazy image — also fixes CLS); eager-load above the fold; fallback: per-image onload → debounced refresh. (Window `load` does NOT cover lazy images.)
- Scrubbed scenes jump when content injected ABOVE viewport → stale positions + browser scroll anchoring moving scrollTop → `overflow-anchor: none` when self-compensating; add injected height to scrollTop before refresh (infinite-scroll-up pattern).

## position: fixed inside pins
- Fixed child fine while pinned, jumps after unpin → post-pin the section is transform-driven, turning the fixed child's containing block into the ancestor → use `position: absolute` inside pinned trees (pinned container is effectively fixed during the pin anyway) or portal the element outside.

## Diagnostics
- Markers misplaced ≠ trigger bug — markers are body-positioned and render offset inside transformed/custom scrollers → trust `st.start`/`st.end` numbers in console.
- pin-spacer width explodes on large screens → %-width pinned elements re-resolve against spacer → size pinned elements in viewport/fixed units.

Sources: GSAP forums (pinnedContainer, flex-breaks-pinning, spacer threads, lazy-image threads) · ScrollTrigger docs · Lenis README + issues #103/#288
