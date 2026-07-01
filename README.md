# Website Anti-Slop Kit for Claude Code

Everything needed to make Claude build websites that look like a real agency made them —
not a template, not "AI slop." This is a portable bundle of **2 custom agents** (including a
dedicated motion-design agent) and **24 supporting skills**, plus a step-by-step install
guide and the de-slop design playbook they're all graded against.

It contains **every skill the two agents actually invoke** — so it's a complete, self-contained
copy-paste, not a partial one.

Drop it into any machine's Claude Code config and Claude gains a full design-engineering
pipeline: read the brief → commit to an intentional direction → build for real → animate →
de-slop the copy → verify in a live browser against an accessibility + anti-slop gate.

---

## What's inside

### The 2 agents (the brains)

| Agent | What it does |
|-------|--------------|
| **`website-designer`** | The orchestrator. Builds/redesigns premium sites end-to-end. Runs a non-negotiable pipeline (brief → direction → build → motion → copy → **verify gate**) and pulls the right skill at each step. Won't declare "done" until it's screenshotted the running site and passed a de-slop + WCAG gate. |
| **`scroll-animation-expert`** | The **motion-design agent**. Scroll-driven animation, scrollytelling, pinned/scrubbed sections, parallax, Apple-style image-sequence scrubs, 3D scroll scenes (Three.js/R3F), WebGL shaders, Lenis smooth-scroll, and the Blender→web asset pipeline. Ships with a **13-file knowledge base** (`agents/scroll-knowledge/`) of exact, verified 2026 recipes. `website-designer` delegates all non-trivial motion to it. |

### The 24 skills (the hands)

**Anti-slop core — the whole point of the kit**
- `de-slop-audit` — score a site 0–100 against the de-slop rubric, flag the AI tells, give prioritized fixes
- `avoid-ai-writing` — strip AI-isms from copy (em-dash tells, "seamless/elevate/real" inflation, fake stats)
- `web-design-guidelines` — review UI code against the Web Interface Guidelines (a11y, UX, states)
- `writing-guidelines` — review prose against a writing handbook (voice, tone, clarity)

**Design taste & direction — reach past the median**
- `design-taste-frontend` — anti-slop frontend skill; brief inference + anti-default discipline (the backbone of step 1)
- `frontend-design` — Anthropic's distinctive-frontend generator; the `website-designer` build step calls it by name to avoid generic AI aesthetics
- `high-end-visual-design` — the exact fonts, spacing, shadows, and structure that make a site feel expensive; blocks the cheap defaults
- `impeccable` — design/critique/polish for any interface (hierarchy, cognitive load, micro-interactions, edge/empty states)
- `redesign-existing-projects` — audit an existing site, find the generic patterns, upgrade without breaking function

**Design systems & assets**
- `ui-ux-pro-max` — the flagship design-intelligence skill: 50+ styles, 161 palettes, 57 font pairings, UX guidelines, chart types, across 10 stacks
- `design` — comprehensive: logos, brand identity, corporate identity program, banners, icons, social images
- `ui-styling` — shadcn/ui + Radix + Tailwind components, accessible patterns, theming, dark mode
- `design-system` — three-layer design tokens (primitive → semantic → component), spacing/type scales, component specs
- `brand` — brand voice, visual identity, messaging frameworks, consistency
- `banner-design` — heroes, social, ads, print; multiple art directions
- `canvas-design` — static visual art (.png/.pdf) via a design philosophy
- `theme-factory` — 10 preset themes + on-the-fly theme generation for any artifact

**Aesthetic style packs (pull when the brief calls for a defined look)**
- `minimalist-ui` — warm editorial / calm, typographic contrast, flat bento, no gradients
- `industrial-brutalist-ui` — raw Swiss-print × military-terminal, rigid grids, extreme type-scale contrast

**Motion (in-code, complements the scroll agent)**
- `react-view-transitions` — native View Transition API: page/route transitions, shared-element and enter/exit animation without a heavy lib

**Build & output discipline**
- `web-artifacts-builder` — multi-component React/Tailwind/shadcn artifacts
- `full-output-enforcement` — bans placeholder/"// rest of sections" truncation on long generations

**Verify (the gate)**
- `webapp-testing` — drive a real browser with Playwright: verify behavior, screenshot, read console
- `verification-before-completion` — evidence-before-assertions; no "it works" without running it

### `reference/deslop-design-playbook.md`
The shared standard: the AI-slop signature, the de-slop checklist, the durable W3C gates, and
the 0–100 scorecard. Every agent above is graded against this.

---

## Install (for someone else's Claude)

> Requires [Claude Code](https://claude.com/claude-code). Config lives in `~/.claude/` on
> Mac/Linux. The kit installs agents into `~/.claude/agents/` and skills into `~/.claude/skills/`.

### Option A — one command (recommended)

From inside the kit folder:

```bash
./install.sh
```

It copies both agents (with the scroll knowledge base) and all 24 skills into `~/.claude/`,
backing up anything it would overwrite to `~/.claude/_antislop-kit-backup-<timestamp>/`.
Re-runnable and safe.

> Using a non-default config location? Set it first: `CLAUDE_CONFIG_DIR=/path/to/.claude ./install.sh`

### Option B — manual

```bash
mkdir -p ~/.claude/agents ~/.claude/skills
cp -R agents/*  ~/.claude/agents/
cp -R skills/*  ~/.claude/skills/
```

### Verify it worked

1. Restart Claude Code (or start a new session).
2. Run `/agents` — you should see **website-designer** and **scroll-animation-expert**.
3. Run `/skills` — you should see the 24 skills (search "slop", "design", "scroll").
4. Smoke test: *"Use the website-designer agent to build a landing page for a roofing company."*
   Claude should state its design read, name the system it's using, and finish by
   screenshotting the running site and reporting a de-slop score.

---

## How to use it

You mostly just **ask for the work** — the `website-designer` agent auto-routes to the right
skills. But you can also invoke pieces directly.

**Build a whole site (let the agent drive):**
> "Build a portfolio site for a wedding photographer — moody, editorial, not a template."

The agent will: declare the design read → commit to a direction (pulling `design-taste-frontend`
+ `high-end-visual-design`) → build with real content → delegate scroll motion to
`scroll-animation-expert` → run the copy through `avoid-ai-writing` → and **verify in a browser +
run `de-slop-audit`** before saying it's done.

**Just the motion:**
> "Add an Apple-style pinned image-sequence scrub to the hero." → routes to `scroll-animation-expert`.

**Just an audit (existing site):**
> "Run de-slop-audit on https://example.com and give me prioritized fixes."

**Just clean the copy:**
> "Run avoid-ai-writing over this landing page copy."

### The pipeline the `website-designer` enforces

1. **Brief + design read** — states the read in one line; asks at most one question.
2. **Design direction** — commits to a specific aesthetic; names fonts, palette, spacing, motion budget.
3. **Build** — production-grade, complete code, real content, no placeholders.
4. **Motion** — cheapest tier that delivers; scroll work → `scroll-animation-expert`; `prefers-reduced-motion` always.
5. **Copy** — every headline/paragraph/button through `avoid-ai-writing`.
6. **Verify (the gate)** — real browser, screenshots at 1440px + 375px, keyboard pass, `de-slop-audit` + `web-design-guidelines`, target 85+/100. A hard fail on contrast/reflow/keyboard caps the score regardless of looks.

---

## The one external dependency (can't be bundled — it's a server)

- **`chrome-devtools` MCP server** — lets the verify step drive a real Chrome (navigate, screenshot,
  read console, pull performance/a11y signals). It's a running server, not a file, so it can't live in
  this folder. Without it, the agent falls back to headless Chrome or the `webapp-testing` (Playwright)
  skill, which **is** already in this kit — so the verify gate still works, just with fewer signals.

Everything else the two agents reference is inside this folder.

## Deliberately NOT bundled (so you know it wasn't an oversight)

- **`brand-guidelines`** — applies *Anthropic's own* brand colors/typography. It would actively push
  client sites toward one company's look. Excluded on purpose.
- **`slides` / `pptx` / presentation skills** — presentations, not websites.
- **`prototype`** — builds throwaway prototypes; the `website-designer` philosophy is the opposite
  ("commit to a direction, don't improvise"). Left out to avoid working against the agent.
- **Optional, if you want them:** `composition-patterns` (React patterns for scalable component APIs)
  and `algorithmic-art` (generative p5.js visuals for hero backgrounds). Neither is referenced by the
  agents, so they're not required — copy them from `~/.claude/skills/` if you want the extra reach.

---

## Notes

- **Agents vs skills:** *Agents* are autonomous sub-processes you invoke by name (they get their own
  context). *Skills* are on-demand instruction packs the model loads when relevant. This kit ships both;
  the agents orchestrate, the skills execute.
- **Portability:** everything here is plain Markdown + small helper scripts. No secrets, no machine-specific
  paths inside the agents/skills. Safe to zip and hand to anyone.
- **The visual tells age; the gates don't.** The purple/Inter "slop signature" will fade as AI builders
  improve — refresh `deslop-design-playbook.md` periodically. The WCAG gates and craft principles are durable.
