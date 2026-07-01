# The De-Slop Design Playbook

A distilled agency reference for what separates professional, human-made websites from
"AI slop." Distilled from a large deep-research run (21 sources, 25 claims adversarially
verified). Use it as the shared standard the agents and skills in this kit are graded against.

## Root cause of "AI slop"

**Mode collapse.** An AI samples the high-probability *median* of its training data, so it
converges to competent-but-generic output unless it is deliberately steered. Professional
sites read as human because **every choice is content-driven and intentional.**

The purple/indigo accent so common in AI output traces literally to the old Tailwind UI
default `bg-indigo-500` (~2020). Treat it as a symptom, not the disease.

## The confirmed slop signature (a CLUSTER — no single tell proves it)

- Purple/indigo accent, or a blue-purple hero gradient
- `Inter` / `Roboto` doing every type job (display, body, and labels all one neutral sans)
- Centered hero + one CTA → three-equal-icon feature-card grid
- White/gray background, everything one rounded radius, the same faint shadow everywhere
- A layout skeleton that doesn't reflect the actual content
- Stock-photo clichés (the woman-in-a-headset)
- Hollow copy with no specific claims

**Throughline: the layout doesn't follow the content.**

## The de-slop checklist

1. Kill the default purple/indigo accent → a restrained 2–3 color palette + one intentional accent.
2. Give type **roles** — distinct display / body / label fonts with real contrast (serif + mono works). Not one sans everywhere.
3. Break the centered-hero / three-card formula. **Layout follows content.**
4. Drop the uniform rounded + faint-shadow defaults. Intentional, non-uniform radii; layered shadows.
5. Real photos over stock.
6. Specific copy, not filler. Real claims or none.
7. Pass the non-visual gates (below).

## Non-visual gates (durable, W3C-anchored — these don't go out of fashion)

- **Contrast:** WCAG AA 4.5:1 body / 3:1 large text — *including hover and focus states* (SC 1.4.3). Orange/yellow-on-light is where it usually fails; compute the ratio, don't eyeball.
- **Reflow:** no horizontal scroll from 320px to 1920px (SC 1.4.10).
- **Keyboard:** fully Tab-operable with a visible focus ring on every interactive element (SC 2.1.1).
- **Trust + IA:** real trust signals, a coherent information architecture, and passing Core Web Vitals.

## Audit spine

3C (**Clarity / Credibility / Conversion**) + the 5-Second Test + the Tab Test + a form-friction count.

## The 0–100 scorecard

Weights are editorial — calibrate to real outcomes.

| Category | Weight |
|----------|--------|
| A · Visual Intentionality | 25 |
| B · Craft Fundamentals | 20 |
| C · Clarity / 3C | 15 |
| D · Credibility / Trust | 15 |
| E · Non-Visual Gates | 25 |

**Bands:** 85–100 ship · 70–84 minor de-slop · 50–69 rework · <50 redesign.

## Honesty caveats

The absolute versions of these claims were deliberately *killed* during verification —
"Inter is THE tell," "the purple-blue gradient is THE tell," "one fixed page sequence,"
"brief specificity alone determines quality." Treat purple/Inter as **cluster members, not
proof.** Visual tells are time-sensitive and will fade as AI builders improve — refresh this
list periodically. The craft principles and the WCAG gates are the durable part.
