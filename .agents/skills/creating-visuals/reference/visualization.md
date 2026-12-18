# Drawing the visual

Read this when transforming data to a claim, choosing scales/labels, authoring `templates/diagram.html`, or composing `templates/blocks.html`.

## Layer order

Decide in order: **claim -> data -> transform -> form -> encoding -> scales -> guides**. Plotting raw data first and inventing a title afterward produces charts that do not prove their headline.

## Transform data to match the claim

- **Conceptual or comparative two-curve shift ("X peaks then narrows as Y absorbs it"):** use `curve` (Fritsch–Carlson monotone cubic splines with zero overshoot, `0.15 @ 12px` stippled floor under the lower curve, `6.5%` accent band between curves, `1.5px` dashed accent upper curve + solid muted lower curve, hollow vertex rings, and optional peak drop-line). When conceptual rather than measured, end the caption with `A sketch, not measured data.`
- **Before/after reduction across 1..N items:** use `reduction` (**Shared · Line** on **Span · Above**): full-width bars (`plotX0 = 0`), no bar dots, `6.5%` accent retained bar + `0.15 @ 12px` stippled vacated span, edge-anchored `after`, `−delta (−%)`, and `before` directly above the bar edges, sharing one line with the untruncated row name and auto-lifting the name only when a long identifier or narrow retained bar would collide.
- **"X got 3x faster" or cross-unit growth:** use `indexed` (each series normalized to its own baseline with a dashed `1x` rule).
- **"X is 38% of Y":** use `stacked` (claimed part first so it shares the zero baseline) or `bars` with `share: true`.
- **"N% finish within X":** use `cumulative` (smooth monotone cumulative share curve, optional `scale: 'log'`, stippled baseline floor, `6.5%` shaded improvement band, dashed `N%` rule, and hollow crossing rings).
- **Small sample distribution (<30 runs):** use `strip` so every individual measurement shows alongside the median rather than hiding spread.
- **How a number is derived (cost, memory budget, capacity):** use `ledger` (one term per row, operator, tabular value, source/assumption, `=` subtotals; supports side-by-side before/after).
- **Comparing options on attributes:** use `matrix` (up to 4 columns, only differing rows shown + omitted identical count, accent text only on winning cells).
- **What changed between versions:** use `changes` (one row per behavior; before, after, and an optional mono migration column). Show the new value next to the old one instead of striking the old one out. Every untoned cell is muted and only the after cells that break callers turn red, so red is the darkest thing in the table and the reader scans it to find the migrations.
- **Two measures per item / tradeoff:** use `scatter` (stippled safe-budget zone below `yRule` or left of `xRule`, hollow rings, direct point labels, optional smooth dashed `1.5px` before->after vectors).
- **Unequal group sizes:** plot a rate per unit and name the denominator in the caption.
- **Step-by-step budget or PR stack:** use `waterfall` (stippled `before` baseline, `6.5%` accent dashed saving steps, Crimson regression step, solid `1.5px` accent `after` column, dotted connectors, zero bar dots).
- **Utilization vs headroom (`used <= requested <= allocatable`):** use `timeseries` with `envelope` instead of stacking non-additive quantities.

Never use pies, donuts, bubbles, treemaps, dual y axes, overshooting splines, or 3D. Use monotone cubic splines (`computeMonotoneSegments`) only on `curve` and `cumulative`, never on noisy telemetry traces (`timeseries`, `indexed`). Position and length carry comparisons; color highlights the claim or separates stages.

## Scales and direct labels

- **Zero baseline on every bar chart (`reduction`, `stacked`, `grouped`, `columns`, `waterfall`, `bars`).** Length encodes value; truncating zero exaggerates the change. Line charts (`timeseries`, `indexed`) and `scatter` may start above zero when needed, with 3-5 round ticks.
- **Log scale** past ~2 orders of magnitude (human ticks `1, 10, 100, 1k`, never exponents), stated in the subtitle.
- **Direct labels over legends.** Put values at bar ends or inside tall vertical bars, and label lines directly at their peak or right edge (`paint-order: stroke; stroke: var(--bg); stroke-width: 5px` halo). Use a swatch legend only when marks cannot hold names (e.g. `columns`, `blocks`).
- **`timeseries` line labels are fitted after fonts load:** each one is measured, kept inside its plot (never over the tick labels), and moved below an event or earlier line label it would hit; overlapping x ticks are dropped left to right. `dx`/`dy` are viewBox pixels for the starting position only, so pick a side of the line, not exact coordinates. The fitter does not avoid the lines themselves; check those in the render.
- **Partial periods** use `partial: true` (dashed final segment + hollow end dot + `so far` label) so an incomplete window never reads as a drop.
- **Long tail rows** in `bars` use `rest: true` and name the count (`Six other teams`, never `Other`).
- **Units on the top/last tick only.** Never rotate tick labels. Keep at most three annotations (dashed event rule, shaded `bands`, or horizontal `rules`).
- **Long code identifiers** go in mono on their own line above a horizontal row (`reduction`, `grouped`).

## Blueprint delta diagrams (`templates/diagram.html`)

Use for tight before/after structural diffs. Name the single construction relationship in one sentence before editing the SVG. Never draw spot art or metaphors (clouds, gears, locks).

| Construction | Use when | Geometry rule |
| --- | --- | --- |
| **Split / deferral** | Work or memory leaves a shared stage for a later/optional stage | One full-width `before` bar splits along an exact vertical projection guide into retained (`--accent`) + vacated (`4 5` dash + hatch), with transfer arrows to the new owner. |
| **Routing (before/after)** | A pipeline adds a cache/queue/guard or drops a hop | Keep unchanged nodes at identical `x` in both rows so only the changed hop moves. Mark added with `+`, removed with `−` and dashed outline. |
| **Overlap / boundary** | Permissions, locks, or time windows intersect | Align both scopes on one axis; tint (`0.08`) or hatch only the intersection. |
| **Fan-in / batching** | Parallel tasks join on a barrier or stream in chunks | Draw repeated units at constant pitch projecting into the barrier, with one dimension on the chunk or wait bound. |
| **Relation / interface** | A schema key or adapter unifies N callers | Place callers on one edge and the shared contract on the opposite edge; highlight only the changed edge in `--accent`. |

### Drafting rules

- **Stroke hierarchy (never thick borders):** active/result `1.5px` `--accent` (`6.5%` fill), retained neutral `1.25px` `--ink` (`0.85` opacity), secondary/before `1.25px` `--ink` (`0.4` opacity, `--base-fill`), projection guides `1px` `--ink` (`0.18` opacity) with **8px clearance** from shapes, vacated regions `1.25px` `4 5` dash + `0.15 @ 12px` dot-matrix stipple.
- **Transfer arrows:** `1.25px`, `4 5` dash, open 45 deg arrowhead, orthogonal elbows with rounded corners (`Q`) so every arrowhead enters strictly vertically or horizontally. Never draw arrows for unchanged parts; use projection guides.
- **Dimensions:** split dimension lines with open `<` `>` arrowheads only for totals or multi-part spans not already labeled by a single box. Never draw unlabeled dimension arrows or corner ticks.
- **Timelines (`templates/timeline.html`):** one shared axis of stage boxes; adjacent `set` and `broken` regions merge into one outlined run, with hatching only over broken intervals. Cleared intervals use dashed outlines. Event guides stay 8px clear of bars and text.
- **Sequences (`templates/sequence.html`):** 3 to 4 lifelines, one stacked panel per case, one numbered message per row. Requests are solid and `reply: true` results are dashed; color only the failing message (`worse`) and the one the title names (`accent`). Right-gutter brackets group messages that share a transaction or lock, dashed when the work did not hold. Labels sit on a `--bg` box so lifelines never cross text, and the page refuses to render a label that runs into the gutter.
- **Block strips (`templates/strips.html`):** one panel per case on one shared sorted axis, the filter as a shaded window across all panels. Each panel has exactly one `key` strip; its blocks overlapping the window set the read range, and every other strip highlights only the blocks in that range, so the picture derives the read cost instead of asserting it. Blocks keep a 4px gap and read blocks alone carry the accent stroke. Set `span` from arithmetic (block size ÷ value size ÷ rows per unit); say in the caption that spans come from arithmetic

## Free block and architecture diagrams (`templates/blocks.html`)

Use when explaining system topologies, cloud infra, codebase module layers, state pipelines, or unusual concepts where nested boundaries and free 2D routing tell the story faster than a before/after diff.

### Block kinds

- **`tile`:** 60x60 icon tile (`light`, `dark`, `tinted`, or `bare`) + centered title + mono role below. Best for infrastructure, external services, actors, and conceptual stations. Accepts built-in icon keys (`user`, `globe`, `server`, `database`, `cache`, `layers`, `cloud`, `shield`, `queue`, `clock`, `terminal`, `code`, `worker`, `router`, `webhook`, `box`, `zap`, `search`, `file`, `lock`, `key`, `git`, `sparkle`, `bell`, `mail`, `chart`) or custom `svg` / `img` data URIs.
- **`module`:** structured component card (title, mono path/role, optional `items` list of methods or responsibilities, optional accent bar). Best for codebase structure, packages, layers, and domain boundaries.
- **`node`:** compact architectural box (optional inline icon, title, subtitle, `solid` / `dashed` / `double` frame). Best for pipelines, state machines, and decision stages.
- **`callout`:** lightweight dashed or borderless annotation block anchored on the canvas.

### Collision and anchoring rules (automated in `blocks.html`)

- **A `tile` node is its tile plus its text below.** Horizontal edges connect tile mid-height (`tileTop + 30`); vertical edges connect **node box bottom to tile top** so arrows never cross label text.
- **Nested groups auto-size from `contains`.** List child node and child group IDs in `contains`; `blocks.html` computes symmetric padding and 44px top headroom for the unbroken top-left group label. Nest at most 2 levels deep.
- **Center connected cards with `cy`, not `y`.** `module` and `node` heights depend on fonts and item counts, so a guessed `y` leaves a horizontal edge between two cards off both centers. Give cards joined by a horizontal edge the same `cy`; `blocks.html` sets their tops after measuring them.
- **Orthogonal routing only.** Use `route: 'auto' | 'straight' | 'hv' | 'vh' | 'hvh' | 'vhv'` with optional `via` corridor coordinates so elbows route through open bands between rows/columns, never across node boxes.
- **Edge semantics:** `accent` solid = primary request/data flow; `neutral` solid = internal/secondary connection; `dashed` = async, deploy, retry, or dev-time edge; `success` / `warning` / `worse` = explicit outcome branches.
- **Dual theme & grid:** set `grid: 'lines'` (24px engineering paper), `'dots'`, or `false`; toggle dark mode with `theme: 'dark'` or `?theme=dark`. Tiles stay white in dark mode so brand marks keep their real colors.
