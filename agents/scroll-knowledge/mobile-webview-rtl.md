# Mobile reality — in-app browsers, touch conflicts, iOS deep quirks, RTL

## In-app browsers (Instagram / TikTok / Facebook webviews) — where social traffic actually lands
- iOS IG/TikTok/FB = custom **WKWebView** (not SFSafariViewController); Android = System WebView (Chromium — modern features work IF the device's WebView is updated; budget Androids lag).
- **Detection is UA-based and reliable**: `/\b(FBAN|FBAV|FB_IAB|Instagram|musical_ly|Bytedance|TikTok|Snapchat|Line\/)/i`.
- **Treat in-app as its own device tier**: on match, disable Lenis/smooth scroll and Observer decks, skip heavy pinned WebGL, fall back to CSS/IO reveals. Test by DMing yourself the link — emulators don't reproduce these webviews.
- **`svh` behaves like `dvh` in IG/FB webviews** (webview folds its toolbar into the calc) → svh-sized sections jump mid-scroll despite svh being "stable" in real browsers. Fix: measure `visualViewport.height` once at load → `--vh` custom property; update only on visualViewport resize **when width changed** (skips keyboard resizes). IG/FB top bar is persistent, so load-time measurement holds.
- Missing in WKWebView in-app: third-party service workers, Web Push; `window.open`/`target="_blank"` open in the SAME in-app instance; separate cookie jar (no shared logins — affects gated demos).
- TikTok and Meta **inject their own JS** (tap/keystroke observers) → extra non-passive listeners you didn't add degrade scroll responsiveness; unfixable, budget for it.
- WebKit throttles rAF to 30fps in **cross-origin iframes until first interaction** (and in Low Power Mode) — embeds start choppy, "wake up" on tap.
- **IG iOS swipe-down-to-close**: at scrollTop 0 a downward swipe can drag the whole sheet closed — never scroll-hijack the first viewport; let it scroll natively.
- Escape hatches: Android `intent://...#Intent;scheme=https;package=com.android.chrome;end` works (~64% have Chrome); **iOS has no programmatic escape** — detect + banner: "Tap ⋯ → Open in external browser." QR codes bypass webviews entirely.

## Touch gesture conflicts
- **`touch-action` is read at gesture start** — JS changes during a gesture do nothing. Declare statically in CSS.
- Horizontal DRAG carousel in a vertical page: `touch-action: pan-y` on the element (browser keeps vertical, JS owns horizontal). "Finger on carousel locks the page" = element had `touch-action: none` (GSAP Draggable default) → `allowNativeTouchScrolling: true`.
- The classic pinned-horizontal section (vertical scroll drives xPercent) has NO gesture conflict — conflicts only appear with real horizontal input.
- Observer decks need preventDefault + touch-action: none → kills pinch-zoom (WCAG violation). `pan-x pan-y` preserves pinch; `manipulation` only removes double-tap delay.
- **iOS rubber-band**: during top bounce `window.scrollY` goes NEGATIVE (and past-max at bottom) → clamp every raw scroll read (`gsap.utils.clamp(0, max)`); ScrollTrigger progress is pre-clamped, raw listeners are not.
- Pull-to-refresh: with transform-based smooth scroll the body is "always at top" → every downward swipe triggers PTR → `overscroll-behavior-y: contain` on html (Safari 16+; `none` also kills rubber band).
- Inner horizontal scroller chaining momentum into the page → `overscroll-behavior-x: contain`.
- **iOS edge-swipe history nav cannot be disabled** — inset interactive horizontal zones from screen edges.

## iOS Safari deep quirks
- `env(safe-area-inset-*)` = 0 unless `viewport-fit=cover` in the viewport meta. Bottom inset 34pt on Face ID phones. Fixed bottom CTAs: `padding-bottom: max(16px, env(safe-area-inset-bottom))`.
- **`height: 100%` on html/body breaks viewport-fit=cover full-bleed** — use viewport units/dvh for pinned scenes; zero body padding (iOS adds implicit safe-area padding).
- Fixed top-0 headers sit below the status bar at rest, behind it mid-scroll → pad with safe-area-inset-top.
- Safe-area values change with orientation/toolbar → refresh ScrollTriggers on orientationchange after ~300ms (iOS reports stale dimensions immediately).
- **Low Power Mode = 30fps rAF AND CSS animations, undetectable via API**. Heuristic: rAF deltas ~33ms steady ⇒ throttled → lower Lenis lerp / disable smoothing (lerp at 30fps feels syrupy). Scrubbed position-driven animation degrades fine; physics must be delta-time-based.
- **Status-bar tap = instant scroll-to-top** with no momentum → Lenis desyncs (same class as hash anchors) → detect large native jump, `lenis.scrollTo(0, { immediate: true })`.
- `background-attachment: fixed` still ignored on iOS (transformed pseudo-element instead). `-webkit-overflow-scrolling: touch` is obsolete and creates a stacking context that breaks z-order.

## RTL & vertical writing modes
- `scrollLeft` in RTL standardized: 0 at the right (start) edge, NEGATIVE going left, all evergreen browsers.
- **ScrollTrigger has no RTL mode** — `horizontal: true` + dir=rtl misreports positions. Patterns: keep scroll machinery LTR and flip layout (row-reverse), or tween positive x with `dir` factor: `const dir = getComputedStyle(el).direction === 'rtl' ? -1 : 1`.
- **CSS scroll-driven animations are logical for free** — `scroll(inline)` follows writing direction; the safest tier for Arabic/Hebrew. It's the JS layers that break.
- `writing-mode: vertical-rl` (Japanese editorial): document scrolls horizontally right→left NATIVELY, wheel input auto-maps — a "horizontal scroll site" with zero hijacking. Test Safari; many JP award sites still ship translated-wheel + transform.
- Use logical properties (inset-inline-start, scroll-margin-inline) so offsets mirror automatically; hardcoded `left`/x in animation code is an RTL bug waiting.
- Lenis has no first-class RTL horizontal — prefer native scroll + CSS timelines for RTL galleries.

Sources: medium svh in-app fix · github am-i-inapp-browser · WebKit bugs 168837/215745 · specialagentsqueaky rubber-band · css-tricks overscroll-behavior + notch · GSAP forums RTL threads
