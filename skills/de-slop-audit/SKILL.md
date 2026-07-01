---
name: de-slop-audit
description: Audit a website (live URL or local code) against the de-slop rubric — score it 0-100, flag the AI-slop tells, and produce prioritized fixes. Use when asked to "de-slop" a site, "audit a site for AI slop", "score this website", "does this look AI-generated", "grade this client site", or review whether a design reads as professional/human-made vs. templated. Grades the small craft details — typography, spacing, states, polish — not just the big layout. Use on any website you build or ship.
metadata:
  author: Ethan Strauss
  type: design-audit
  tags: design audit ai-slop quality scorecard accessibility
  source: 103-agent deep-research run 2026-06-17 (see reference_deslop_design memory)
---

# De-Slop Audit

Grade a website on how professional and intentional it looks versus generic "AI slop," then hand back a prioritized fix list. Output is a **0–100 score** with a band, a per-category breakdown, and the concrete changes that move the needle most.

The full rubric, scoring weights, and report template live in `reference/rubric.md`; the granular micro-craft polish checklist (the small details that make the meaningful difference) lives in `reference/craft-polish.md`. **Read both before scoring — and apply craft-polish.md whenever you BUILD a site, not just when you audit one.**

## Core principle

AI slop = **mode collapse**: AI samples the statistical median of its training data, so it converges to competent-but-generic unless steered. A site reads as human-made when **every choice is content-driven and intentional**. You are grading *intentionality*, not taste.

**Honesty rule (non-negotiable):** the visual tells are a **cluster signal, not single smoking guns**. Never fail a site just because it uses purple or Inter. Flag the *pattern* (default accent + one-font-everywhere + hero/three-card formula + content-blind layout), not one isolated trait. The visual signature is time-sensitive and will weaken as AI builders improve; the WCAG/non-visual gates are durable. Report calibrated, proven-vs-uncertain — no hype.

## When to use

- "De-slop this site" / "does this look AI-generated?" / "grade this client site"
- Pre-handoff QA on agency client work
- Comparing a draft against the professional bar before shipping

## Inputs (auto-detect)

1. **Live URL** — fetch + visually inspect. Use the `agent-browser` or `webapp-testing` skill to screenshot at 1440px and 375px and to run the keyboard/Tab pass; use `WebFetch` for copy/IA. Use PageSpeed Insights for Core Web Vitals if reachable.
2. **Local site/code** — read the HTML/CSS/Tailwind config. Grep for the tells (indigo/violet accent, `Inter`/`Roboto` as the only family, uniform `rounded-*` + faint `shadow-*`, centered hero followed by a three-`grid-cols` icon-card block).
3. **Screenshot only** — score the visual categories (A–D), mark the non-visual gates (E) as "not assessed — needs live site."

## Process

1. **Identify the target** and gather what you can (visual + non-visual). State up front what you could and couldn't assess.
2. **Score each category A–E** using `reference/rubric.md`. For every deduction, name the specific tell and where it appears.
3. **Run the micro-craft polish pass** from `reference/craft-polish.md` — tally `N/M` items passing and note the top misses. This governs A/B scoring: under 70% passing hard-caps categories A and B regardless of the big-picture design (a site reads unfinished even when the layout is good).
4. **Run the gates honestly.** Contrast (4.5:1 body / 3:1 large incl. hover+focus), no horizontal scroll 320–1920px, full keyboard/Tab operability. A site that fails a gate cannot land in the "ship" band no matter how pretty.
5. **Produce the report** in the template format: total score + band, the `Polish (Section F): N/M` line with named misses, category table, the 3–5 highest-leverage fixes (ordered by impact), and a one-line honest caveat about what's uncertain or unassessed.
6. **If the verdict is "rework" or "redesign"**, don't start coding — recommend a design brief first (per the design-brief-first standing order) and offer to draft it, then route through the `ui-ux-pro-max` / `frontend-design` skills.

## Output

Always end with the score, the band verdict (`85–100 ship · 70–84 minor de-slop · 50–69 rework · <50 redesign`), the `Polish (Section F): N/M passing` line, and the prioritized fixes. Keep the voice senior-dev and direct. Pair fixes with `ui-ux-pro-max` (palettes/type/layout) and `avoid-ai-writing` (copy) when proposing the actual remedy.
