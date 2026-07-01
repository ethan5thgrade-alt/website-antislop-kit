# De-Slop Rubric & Scorecard

Source: 103-agent deep-research run (2026-06-17, 21 sources, 25 claims 3-vote verified, 16 confirmed). Weights are editorial — calibrate against real client outcomes over time.

---

## The confirmed AI-slop signature (a CLUSTER — score the pattern, not one trait)

- Purple/indigo **accent** (origin: Tailwind UI default `bg-indigo-500`, ~2020)
- `Inter` / `Roboto` doing *every* type job — display, body, and labels all one neutral sans
- **Centered hero + single CTA → three-icon feature-card grid** (the formula)
- White/light-gray backgrounds, **everything rounded**, faint low-opacity shadows
- A layout **skeleton that doesn't reflect the actual content**
- Stock-photo clichés (the "smiling woman in a headset"), generic AI illustration
- Hollow filler copy with no specific claims

Throughline: **layout doesn't follow content.** The "I've seen this exact page before" feeling is itself a valid heuristic.

---

## Scorecard (sum = 100)

### A · Visual Intentionality — 25
| Item | Pts | Lose points when… |
|------|-----|--------------------|
| Accent / gradient | 5 | default purple-indigo accent or blue-purple hero gradient, no deliberate palette |
| Font pairing | 5 | one sans (Inter/Roboto) for everything; no type contrast |
| Layout not formula | 5 | centered-hero + three-icon-cards skeleton; structure ignores content |
| No rounded/shadow uniformity | 5 | every element same radius + same faint shadow on reflex |
| Real photos | 5 | stock clichés or generic AI imagery instead of real assets |

### B · Craft Fundamentals — 20
| Item | Pts | Lose points when… |
|------|-----|--------------------|
| Type roles | 5 | no clear display/body/label hierarchy |
| Palette + contrast | 5 | more than ~3 base colors, or muddy/accidental color |
| Layout/whitespace/alignment | 5 | cramped or arbitrary spacing; misaligned grid |
| Copy voice | 5 | vague filler, no concrete/specific claims |

> **A + B are governed by the Section F micro-craft polish pass** (`craft-polish.md`). Tally the polish items first: **≥90% passing** → A/B can reach full marks; **70–89%** → cap A/B at ~80% of points; **<70%** → hard-cap A and B at B+ no matter how strong the big-picture design. The big move and the small details are scored together.

### C · Clarity (3C) — 15
| Item | Pts | Test |
|------|-----|------|
| 5-Second Test | 8 | after 5s can a stranger say what this is + what to do? |
| IA + CTA | 7 | clear information architecture; one obvious primary action |

### D · Credibility / Trust — 15
| Item | Pts | Lose points when… |
|------|-----|--------------------|
| Real photos | 5 | no genuine team/office/product imagery |
| Trust signals | 5 | no reviews, licenses, guarantees, real contact, address |
| Professional finish | 5 | typos, broken links, inconsistent detailing |

### E · Non-Visual Gates — 25  (durable, W3C-anchored)
| Item | Pts | Standard / test |
|------|-----|-----------------|
| Contrast incl. hover/focus | 7 | WCAG AA 4.5:1 body, 3:1 large — check interactive states too (SC 1.4.3) |
| No horizontal scroll | 6 | none from 320px → 1920px (SC 1.4.10 Reflow) |
| Keyboard / Tab | 6 | every interactive element reachable + operable by Tab (SC 2.1.1) |
| Core Web Vitals + form friction | 6 | passing CWV; minimal field count, clear errors |

**Gate rule:** a hard failure on contrast, horizontal-scroll, or keyboard caps the site below the "ship" band regardless of total — note it explicitly.

---

## Bands

- **85–100 — Ship.** Intentional and accessible. Minor polish at most.
- **70–84 — Minor de-slop.** Good bones, a few tells to remove before handoff.
- **50–69 — Rework.** Reads templated and/or fails gates. Needs a focused pass; recommend a design brief.
- **< 50 — Redesign.** Generic skeleton; start from a brief, don't patch.

---

## De-slop fix checklist (order of impact)

1. Kill the default purple/indigo accent → restrained 2–3 color palette + one intentional accent.
2. Give type **roles** — distinct display/body/label fonts with real contrast (serif + mono works).
3. Break the centered-hero / three-card formula — let layout follow the content.
4. Drop the uniform rounded-corner + faint-shadow defaults.
5. Swap stock clichés for real photos.
6. Rewrite filler into specific copy (pair with `avoid-ai-writing`).
7. Pass the gates: contrast incl. hover/focus, no horizontal scroll 320–1920px, keyboard/Tab, trust signals.

---

## Report template

```
## De-Slop Audit — <target>
Assessed: <visual / non-visual / what was skipped and why>

SCORE: <NN>/100 — <BAND VERDICT>

| Cat | Score | Notes |
|-----|-------|-------|
| A Visual Intentionality | x/25 | … |
| B Craft Fundamentals    | x/20 | … |
| C Clarity (3C)          | x/15 | … |
| D Credibility/Trust     | x/15 | … |
| E Non-Visual Gates      | x/25 | … (flag any hard gate failure) |

Polish (Section F): <N>/<M> passing — top misses: …

### Top fixes (highest leverage first)
1. …
2. …
3. …

### Caveats
<what's uncertain or unassessed; visual tells are time-sensitive; one trait ≠ proof>
```
