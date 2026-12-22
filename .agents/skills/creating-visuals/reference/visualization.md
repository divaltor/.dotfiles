# Drawing the visual

`SKILL.md` picks the chart type and each template documents its fields. This file covers what neither settles: transforms, scales, labels, and how to compose `diagram.html` and `blocks.html`.

Decide in order: **claim -> data -> transform -> form -> encoding -> scales -> guides**. Plotting raw data first and inventing a title afterward produces charts that do not prove their headline.

## Transform data to match the claim

- **"X is 38% of Y":** `stacked` with the claimed part first, so it shares the zero baseline, or `bars` with `share: true`.
- **Unequal group sizes:** plot a rate per unit and name the denominator in the caption.
- **Utilization vs headroom (`used <= requested <= allocatable`):** `timeseries` with `envelope`; these quantities do not add up, so never stack them.
- **Options compared on attributes:** show only the rows that differ, count the identical ones you omitted, and color only the winning cells.

Never use pies, donuts, bubbles, treemaps, dual y axes, 3D, or smoothed telemetry traces. Position and length carry comparisons; color highlights the claim or separates stages.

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
| **Split / deferral** | Work or memory leaves a shared stage for a later/optional stage | One full-width `before` bar splits along an exact vertical projection guide into retained (`--accent`) + vacated (`4 5` dash + stipple), with transfer arrows to the new owner. |
| **Routing (before/after)** | A pipeline adds a cache/queue/guard or drops a hop | Keep unchanged nodes at identical `x` in both rows so only the changed hop moves. Mark added with `+`, removed with `−` and dashed outline. |
| **Overlap / boundary** | Permissions, locks, or time windows intersect | Align both scopes on one axis; tint or stipple only the intersection. |
| **Fan-in / batching** | Parallel tasks join on a barrier or stream in chunks | Draw repeated units at constant pitch projecting into the barrier, with one dimension on the chunk or wait bound. |
| **Relation / interface** | A schema key or adapter unifies N callers | Place callers on one edge and the shared contract on the opposite edge; highlight only the changed edge in `--accent`. |

### Drafting rules

- **Stroke hierarchy (never thick borders):** active/result `1.5px` `--accent` (`6.5%` fill), retained neutral `1.25px` `--ink` (`0.85` opacity), secondary/before `1.25px` `--ink` (`0.4` opacity, `--base-fill`), projection guides `1px` `--ink` (`0.18` opacity) with **8px clearance** from shapes, vacated regions `1.25px` `4 5` dash + stipple (see [taste.md](taste.md)).
- **Transfer arrows:** `1.25px`, `4 5` dash, open 45 deg arrowhead, orthogonal elbows with rounded corners (`Q`) so every arrowhead enters strictly vertically or horizontally. Never draw arrows for unchanged parts; use projection guides.
- **Dimensions:** split dimension lines with open `<` `>` arrowheads only for totals or multi-part spans not already labeled by a single box. Never draw unlabeled dimension arrows or corner ticks.

## Free block and architecture diagrams (`templates/blocks.html`)

Use when explaining system topologies, cloud infra, codebase module layers, state pipelines, or unusual concepts where nested boundaries and free 2D routing tell the story faster than a before/after diff.

### Block kinds

- **`tile`:** infrastructure, external services, actors, and conceptual stations.
- **`module`:** packages, layers, and domain boundaries, with an optional method list.
- **`node`:** pipelines, state machines, and decision stages.
- **`callout`:** one short annotation on the canvas.

### Layout rules

- **Groups:** nest at most 2 levels deep.
- **Routing:** set `route` and `via` so elbows route through open bands between rows/columns, never across node boxes.
- **Edge semantics:** `accent` solid = primary request/data flow; `neutral` solid = internal/secondary connection; `dashed` = async, deploy, retry, or dev-time edge; `success` / `warning` / `worse` = explicit outcome branches.
