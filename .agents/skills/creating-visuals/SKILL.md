---
name: creating-visuals
description: "Creates clean still PNG charts, conceptual curves, diagrams, timelines, and block architectures (light warm off-white or dark Graphite 900) in Geist Sans and Geist Mono. Covers conceptual/comparative trajectories, architecture and cloud topologies, codebase module layers, request and state pipelines, before/after PR deltas, indexed growth, cumulative distributions, strip plots, scatter tradeoffs, derivation ledgers, comparison matrices, and async timelines. Use whenever asked to visualize, diagram, chart, illustrate, present, or visually explain architecture, code structure, system behavior, concepts, measurements, tradeoffs, or PR changes as an image or card. Not for videos (use package-my-work)."
---

# Creating visuals

One static PNG (1080 CSS px at 2x) read in Slack, Jira, docs, or a PR in 30 seconds. One image carries one claim or one system view; text only names what the picture shows.

Each template opens with a comment that documents its `DATA` fields; edit only `DATA`, because the template already sets tokens, typography, themes, and layout. Read [reference/visualization.md](reference/visualization.md) when choosing scales or labels, or when working in `diagram.html` or `blocks.html`. Read [reference/taste.md](reference/taste.md) before writing or changing CSS or SVG, which includes every `diagram.html`.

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
│     ├── options compared across differing attributes  → type: 'matrix'
│     └── behavior changes between versions             → type: 'changes' (before, after, migration; tone only breaking cells)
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
- A conceptual or illustrative figure (`type: 'curve'`, arithmetic block spans) ends its caption with one plain sentence that says so, such as `A sketch, not measured data.` Keep it unbolded: it is a disclosure, not the headline.
- Copy measured numbers verbatim; compute deltas and percentages from the values on the page so a reader can check them.
- Never show PR numbers, Jira keys, branch names, commit SHAs, tool versions, file paths (unless code structure is the diagram's subject), test names, or author names. Rename "dev" and "PR #1635" to `before` and `after`.
- Omit collection timestamps, comparison windows, rollout times, and repro commands unless time is the chart's subject or the user asked for them.
- Code appears only as inline identifiers (`execute()`, `gc.freeze()`), module method lists in `blocks.html`, or one exact diff line. Never show before/after code blocks.

## 3. Fill `DATA` from the claim down

- **Title:** the finding or subject in sentence case, at most 14 words (`Deferring imports cut worker memory by 32%` or `How models absorb the harness`). Every number in a measured title must appear as a mark or follow from two marks (`2.7×` from `368.3` and `134.2`). State the comparison; never restate a panel name or message label.
- **Caption (`lead` + `note`):** 1-2 sentences with only the cause, method, or caveat the marks cannot show. `lead` is an optional bold opener, such as `Measured in staging.`, and is a complete caption alone.
- **Measure (`measure`):** the quantity the axis measures in the reader's words, such as `Image size`, without the unit the last tick already shows. Comparison charts also need `better: 'lower'` or `'higher'`, so the reader never has to infer which side is good. The page refuses to render without them.
- **Claim first:** the title and caption open the figure, with no `FIG. 01` numbering, subject line, or type label above them, even in a set. `header: 'bottom'` moves them under the plot in `chart.html`, `sequence.html`, and `strips.html` only.
- **Theme and color:** the light theme and default colors need no config. Use `?theme=dark` for dark and `?accent=<alias-or-css>` for another accent. Never use `--worse` for a category that is not a regression or failure.
- **Facts (`facts`, optional, up to 3):** supporting measurements with no mark, such as what stayed unchanged or what it costs. Each `text` is one short sentence that keeps the evidence a reviewer would check: item names with their sizes (`scikit-learn and scipy (−204 MB)`), not bare names. Drop a fact the reader can compute from the marks, and never repeat its breakdown in the caption.
- **`method` / `source`:** only when requested or when the method is the subject.

## 4. Text and design gate

Run this checklist over every string and element before rendering:

- **Say each fact once.** List every number and phrase on the page with where it appears. Marks carry values, the title states the claim, the caption adds cause or caveat, and facts add numbers with no mark. Only the title's headline number may also appear as a mark; cut every other repeat from the layer that does not own it.
- **Labels are values, not sentences.** Write `reads 11 days`, not `reads 11 days of every column`; `134.2 MB/s`, not `median 134.2 MB/s`. A value label keeps its unit, so the reader never looks down at the axis to read it; a word every row would repeat (`median`, `filter column`) goes once in the measure, the first panel, or the caption.
- **Name a thing once.** A group heading never repeats the title, a later panel drops the sublabels an earlier panel gave, and panel names say the case (`autocommit on`), not `after: autocommit on` when color already marks before and after.
- **Plain copy:** no em dashes, no filler (`crucial`, `significantly`, `not just`), one noun per concept, real minus (`−`, `\u2212`).
- **Earn every pixel:** ask "what breaks if this is gone?" and delete decoration, boxes around charts, dots on bar ends, legends replaceable by direct labels, and redundant bottom prose.
- **Checked for you:** `check.py` rejects gradients, shadows, and `font-variant-ligatures` anywhere, and pills and all-caps labels in hand-written SVG. It does not read the text in `DATA`; that is this checklist's job.

## 5. Check, render, and inspect

Run Python through `uv run`, adding packages with `--with` (for example `uv run --with pillow python inspect.py`).

1. Copy the template to `.amp/in/artifacts/<topic>/page.html` (ensure `/.amp/in/` is in `.git/info/exclude`), keeping only the entries needed in `DATA`.
2. Run `uv run python <skill>/scripts/check.py .amp/in/artifacts/<topic>/page.html` (e.g. `.agents/skills/creating-visuals/scripts/check.py`) and fix every error.
3. Run `<skill>/scripts/render.sh .amp/in/artifacts/<topic>/page.html .amp/in/artifacts/<topic>/out/<name>.png`. Pass `?chart=<type|index>` (for `chart.html`), `?diagram=<id|index>` (for `blocks.html`), and/or `&theme=dark` as needed. Never take a DOM element screenshot; it drops canvas padding.
4. Inspect the rendered PNG visually: margins intact on all four sides, every title number present as a mark, zero label overlap or edge clipping, `->` renders as two characters, and every arrow in diagrams enters its target orthogonally without crossing text.
5. Embed the PNG in the reply, keep `page.html` beside it, and note how to re-render.
