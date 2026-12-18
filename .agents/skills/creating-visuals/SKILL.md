---
name: creating-visuals
description: "Creates clean still PNG charts, conceptual curves, diagrams, timelines, and block architectures (light warm off-white or dark Graphite 900) in Geist Sans and Geist Mono. Covers conceptual/comparative trajectories, architecture and cloud topologies, codebase module layers, request and state pipelines, before/after PR deltas, indexed growth, cumulative distributions, strip plots, scatter tradeoffs, derivation ledgers, comparison matrices, and async timelines. Use whenever asked to visualize, diagram, chart, illustrate, present, or visually explain architecture, code structure, system behavior, concepts, measurements, tradeoffs, or PR changes as an image or card. Not for videos (use package-my-work)."
---

# Creating visuals

One static PNG (1080 CSS px at 2x) read in Slack, Jira, docs, or a PR in 30 seconds. One image carries one claim or one system view; text only names what the picture shows.

Read [reference/visualization.md](reference/visualization.md) when choosing a data transform, authoring `diagram.html`, or composing `blocks.html`. Read [reference/taste.md](reference/taste.md) when changing CSS tokens or custom SVG styling. For standard charts, timelines, and block diagrams, edit only `DATA` in the template; the templates already encode the tokens, typography, themes, and layout.

## 1. Pick the picture

```
What does the work explain or change for the reader?
├── Moves, compares, or illustrates trajectories and numbers (memory, CPU, latency, cost, concepts)
│   → templates/chart.html (edit DATA only)
│     ├── conceptual or comparative two-curve shift     → type: 'curve'
│     ├── before/after across 1..N items                → type: 'reduction'
│     ├── step-by-step attribution (PR stack/budget)    → type: 'waterfall'
│     ├── parts of a total, before and after            → type: 'stacked' (`horizontal` | `vertical`)
│     ├── 3+ successive stages (long labels)            → type: 'grouped'
│     ├── 3+ successive stages (short labels)           → type: 'columns'
│     ├── trace over time / spikes / headroom / bands   → type: 'timeseries' (+ optional envelope)
│     ├── "Nx faster" / growth vs baseline (1x)         → type: 'indexed'
│     ├── "N% finish within X" / CDF (linear or log)    → type: 'cumulative'
│     ├── <30 individual runs / spread before & after   → type: 'strip'
│     ├── two-variable tradeoff (e.g. latency vs RAM)   → type: 'scatter'
│     ├── ranking or counts (+ optional share & tail)   → type: 'bars'
│     ├── how a cost/budget/number is computed          → type: 'ledger'
│     └── options compared across differing attributes  → type: 'matrix'
├── Fixes behaviour about time or order (leak, race, retry, lifetime)
│   → templates/timeline.html (edit DATA only)
├── Changes who calls whom, in what order, or what commits together (calls, transactions, handshakes)
│   → templates/sequence.html (edit DATA only: before/after panels of numbered messages, span brackets)
├── Changes which storage blocks a filter reads (sort key, encoding, partitioning, zone maps)
│   → templates/strips.html (edit DATA only: one panel per case, block strips on one sorted axis, filter window)
├── Changes a tight before/after structural mechanism (split, hop, overlap)
│   → templates/diagram.html (5 constructions in reference/visualization.md)
├── Explains architecture, stack topology, code modules, or free-flow systems
│   → templates/blocks.html (edit DATA only: tile/module/node blocks, nested groups, auto-routed edges)
├── Sweeps the codebase (lint, upgrade, migration)
│   → type: 'bars' for the counts + timeline.html for the one real bug
├── Fixes a wrong value with no number to measure
│   → no image: write one sentence in the message
└── Several unrelated changes
    → one image each, at most 3
```

When a reference image is supplied, match its visual construction (outlines, fills, hatching, guides) before choosing a template; typography alone is not a match.

## 2. Gather verified facts and drop bookkeeping

- Measure before drawing for empirical charts. Every number and causal claim needs a source you can point to (diff hunk, command output, test run). If you cannot trace "X caused Y" in code, cut the claim.
- For conceptual or illustrative figures (`type: 'curve'`), state `lead: 'Illustrative, not measured.'` explicitly in the bottom caption so an illustrative shape never masquerades as telemetry.
- Copy measured numbers verbatim; compute deltas and percentages from the values on the page so a reader can check them.
- Never show PR numbers, Jira keys, branch names, commit SHAs, tool versions, file paths (unless code structure is the diagram's subject), test names, or author names. Rename "dev" and "PR #1635" to `before` and `after`.
- Omit collection timestamps, comparison windows, rollout times, and repro commands unless time is the chart's subject or the user asked for them.
- Code appears only as inline identifiers (`execute()`, `smaps_rollup`), module method lists in `blocks.html`, or one exact diff line. Never show before/after code blocks.

## 3. Fill `DATA` from the claim down

- **Top hairline rail (`fig`, `rail`, optional `railMetric`):** charts open with a single-line monospace rail (`FIG. 01 / SUBJECT`) above a hairline separator, followed immediately by the plot. Omit `railMetric`, stage index numbers (`01`–`06`), and redundant summary readouts whenever the marks already carry those values directly.
- **Bottom editorial block (`title`, optional `lead`, `note`):** sits directly under the plot beneath a subtle hairline divider.
  - **Title:** concise finding or subject in `Geist` 500, at most 14 words (`Deferring imports cut sampled task-process RSS by 32%` or `How models absorb the harness`). Every number in a measured title must appear as a labeled mark.
  - **Lead + caption (`lead` + `note`):** 1–2 sentences capped at ~68ch (`lead` sets a bold opener like `Illustrative, not measured.` or `Measured in worker pods.`). Add only what the marks leave open; never repeat a delta already labeled on the plot.
- **Theme (`theme`, optional):** defaults to light (`#FAF9F5` warm off-white canvas, `#1F1E1C` Graphite 900 ink). Pass `?theme=dark` to `render.sh` or set `theme: 'dark'` in `DATA` for dark (`#1F1E1C` Graphite 900 canvas, `#F3F1EC` Paper 50 ink, `400`-level accents).
- **Marks & Colors (`accent` / `colors`, optional):** default soft Blue (`--accent`), Sky (`--stage-next`), Crimson (`--worse`), Sage (`--success`), Amber (`--warning`) need no config. Override accents per chart via `?accent=<alias-or-css>` or `DATA.accent` / `DATA.colors`. Built-in theme-aware aliases: `blue` (default), `sky`, `coral`, `sage`, `amber`, `crimson`, `ft`, `mono` (plus `peach`, `green`, `teal`); any raw CSS color also works. Never use `--worse` as an arbitrary category.
- **Optional extras:**
  - `facts` (optional, up to 3 columns `{ label, value, text, color }`): supporting measurements (what stayed unchanged, what it costs). Skip when marks already carry the story; never pad.
  - `method` / `source`: omit by default; include only when requested or when the method is the subject.

## 4. Text and design gate

Run this checklist over every string and element before rendering:

- **No slop copy:** zero em dashes, zero hedged filler (`crucial`, `leverage` in prose, `significantly`, `not just`), sentence case on all prose/titles/labels (spaced uppercase Geist Mono is reserved strictly for top `FIG.` rails, axis footers, stipple-region tags, and peak callouts), one consistent noun per concept, real minus (`−`, `\u2212`).
- **Earn every pixel:** ask "what breaks if this is gone?" and delete decoration, bar endpoint dots (hollow rings belong on curve/scatter vertices, never on bars), legends replaceable by direct labels, and redundant bottom prose.
- **Hard bans (enforced by `check.py`):** no boxes around charts, no pill chips/badges, no uppercase sans prose, no shadows, no gradients, no `font-variant-ligatures` (use `font-feature-settings: 'calt' 0, 'liga' 0, 'dlig' 0` so `->` never ligatures).

## 5. Check, render, and inspect

Run Python through `uv run`, not raw `python3`. Add dependencies with `--with`, for example `uv run --with pillow python inspect.py`; use `uv run python` for standard-library-only scripts. This keeps image tooling independent of the system Python environment.

1. Copy the template to `.amp/in/artifacts/<topic>/page.html` (ensure `/.amp/in/` is in `.git/info/exclude`), keeping only the entries needed in `DATA`.
2. Run `uv run python <skill>/scripts/check.py .amp/in/artifacts/<topic>/page.html` (e.g. `.agents/skills/creating-visuals/scripts/check.py`) and fix every error.
3. Run `<skill>/scripts/render.sh .amp/in/artifacts/<topic>/page.html .amp/in/artifacts/<topic>/out/<name>.png`. Pass `?chart=<type|index>` (for `chart.html`), `?diagram=<id|index>` (for `blocks.html`), and/or `&theme=dark` as needed. Never take a DOM element screenshot; it drops canvas padding.
4. Inspect the rendered PNG visually: margins intact on all four sides, every title number present as a mark, zero label overlap or edge clipping, `->` renders as two characters, and every arrow in diagrams enters its target orthogonally without crossing text.
5. Embed the PNG in the reply, keep `page.html` beside it, and note how to re-render.
