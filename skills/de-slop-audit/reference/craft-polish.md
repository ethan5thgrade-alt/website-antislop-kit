# Section F — Micro-Craft Polish Pass

The granular layer under scorecard categories **A (Visual Intentionality)** and
**B (Craft Fundamentals)**. These are the small, individually-invisible defaults
that collectively separate a crafted site from AI slop. Each is low-effort
(usually one line) and high-payoff.

**How to use:**
- When *building*, apply every applicable item before calling a site "done."
- When *auditing*, tally pass/fail → report as `Polish: N/M`. A site that fails
  many of these **cannot earn full A or B points**, no matter how good the big
  layout move looks. Treat <70% polish-pass as a hard cap of B+ on A and B.

The reason these get skipped is structural: each has no visible diff in
isolation, so the statistical-median default omits all of them — and a hundred
omissions is what "AI slop" *is*.

---

## F1 · Typography
- [ ] **Tracking scales with size.** Big display tightened (`letter-spacing: -0.02em`→`-0.04em`); small uppercase labels loosened (`+0.06em`→`+0.1em`). Default tracking on a 48px+ headline is the #1 amateur tell.
- [ ] **Line-height by role:** headings `1.05–1.2`, body `1.5–1.65`. Not one value everywhere.
- [ ] **Measure capped** at ~66ch (`max-width: 66ch`) on body text blocks.
- [ ] **`text-wrap: balance`** on headings, **`text-wrap: pretty`** on body — removes orphans/widows.
- [ ] **Real punctuation:** curly quotes `" "`, em-dash `—`, true apostrophe `’`, non-breaking spaces before units / on the last 2 words of a heading. No straight quotes.
- [ ] **Body size 17–19px** for marketing (not the 16px default); captions/labels 13–14px.
- [ ] **Font features on:** kerning + ligatures; **`font-variant-numeric: tabular-nums`** for prices/stats so digits don't jitter.
- [ ] **Weight contrast** between heading and body (e.g. 600/700 vs 400). No faux-bold, no single weight everywhere.

```css
h1 { letter-spacing: -0.03em; line-height: 1.1; text-wrap: balance; }
p  { line-height: 1.6; max-width: 66ch; text-wrap: pretty; }
.label { text-transform: uppercase; letter-spacing: 0.08em; font-size: 0.8125rem; }
.price { font-variant-numeric: tabular-nums; }
html { -webkit-font-smoothing: antialiased; text-rendering: optimizeLegibility; }
```

## F2 · Color & depth
- [ ] **No pure black on pure white.** Off-black text (`#141414`–`#1a1a1a`) on off-white (`#fafafa`–`#fcfcfc`).
- [ ] **Tinted neutrals** — grays carry a faint brand hue (warm/cool), never dead `#808080`.
- [ ] **Hairline borders** at low opacity (`rgba(0,0,0,0.07)`) instead of solid gray dividers.
- [ ] **Layered shadows** (2–3 stacked, low opacity) for real depth — not one faint default `box-shadow`.
- [ ] **Accent is deliberate**, used sparingly for emphasis/CTA — not a default indigo wash.

```css
:root { --ink: #161616; --paper: #fbfbfa; --hairline: rgba(20,20,20,.08); }
.card { box-shadow: 0 1px 2px rgba(0,0,0,.04), 0 8px 24px rgba(0,0,0,.06); }
```

## F3 · Motion & interaction state
- [ ] **Every interactive element has hover + `:focus-visible`.** Transitions **150–220ms ease-out** on `color/transform/opacity` — never `transition: all`.
- [ ] **Active/pressed feedback** (`transform: scale(.98)` or darken).
- [ ] **`scroll-margin-top`** on anchored sections so headings clear a sticky nav.
- [ ] **Styled `::selection`** in a brand tint.
- [ ] **Sticky nav** gains border/blur **on scroll**, not from page load.
- [ ] **`prefers-reduced-motion`** respected — disable non-essential motion.

```css
a, button { transition: color .18s ease-out, transform .18s ease-out; }
button:active { transform: scale(.98); }
:where(section[id]) { scroll-margin-top: 5rem; }
::selection { background: color-mix(in srgb, var(--accent) 25%, transparent); }
@media (prefers-reduced-motion: reduce) { * { animation: none !important; transition: none !important; } }
```

## F4 · Layout & rhythm
- [ ] **Generous section padding** — 80–120px vertical on desktop. Cramped = templated.
- [ ] **One spacing scale** (4/8px base) applied consistently.
- [ ] **Intentional, non-uniform radii** — not everything `rounded-xl`.
- [ ] **Consistent container max-width + gutters**; content doesn't run edge-to-edge on wide screens.
- [ ] **Optical alignment** nudges where math alignment looks off (icons next to text, quote marks).

## F5 · Assets & performance (invisible until wrong)
- [ ] **`aspect-ratio` on every image** → zero layout shift (CLS).
- [ ] **LCP image** `fetchpriority="high"` + preload; below-fold `loading="lazy"`.
- [ ] **`font-display: swap`** + preload the 1–2 real fonts (no FOUT/FOIT).
- [ ] **Modern formats** (webp/avif) with responsive `srcset`.
- [ ] **The forgotten set:** favicon, `apple-touch-icon`, `og-image`, real `<title>` + meta description, styled **404**.

## F6 · Microcopy & finish
- [ ] **CTAs state the outcome** — "Get a free quote", not "Submit".
- [ ] **Form polish:** clear labels, helpful placeholders, visible error + success states, `autocomplete` attrs, correct input `type`/`inputmode`.
- [ ] **No lorem, no `#` dead links, no console errors.**
- [ ] **Consistent date/number/currency formatting.**

---

## Polish tally → scorecard

Count applicable items passed.
- **≥ 90% pass** → A and B can reach full marks.
- **70–89%** → cap A and B at ~80% of their points; list the misses as quick wins.
- **< 70%** → hard cap A and B at B+ regardless of the big-picture design; the
  site reads unfinished even if the layout is good.

Report line: `Polish (Section F): N/M passing — top misses: …`
