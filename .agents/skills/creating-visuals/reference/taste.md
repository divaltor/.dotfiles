# Taste: Editorial clarity on Paper and Graphite

Visual rules for a calm still image. Every rule carries its why so it generalizes to custom diagrams and edge cases.

## Attention and hierarchy

- **Supporting chrome recedes; only the claim is at full strength.** Ticks, gridlines, and notes use `--muted` and smaller type; titles, highlighted marks, and values use `--ink` or `--accent`.
  Why: an image read in 30 seconds in Slack cannot split attention between axes and the finding.
- **Build hierarchy from lightness first, then size, then weight.** Two neutral text levels (`--ink`, `--muted`), weight `500` on titles and highlighted mono values; `--muted` still clears 4.5:1 contrast.
  Why: contrast holds up when Slack or Jira scales the PNG down.
- **Structure is felt, not seen.** No figure number, subject rail, or type label sits above the title. The title + caption block (`68ch`) opens the figure, so the reader gets the claim before the evidence; `header: 'bottom'` moves it under the plot. Never box a chart.
  Why: the figure stands as the primary object instead of competing with a stacked banner header, and borders never compete with data marks.
- **Spaced uppercase Geist Mono is reserved strictly for instrumentation.** Use tracked uppercase mono (`10.5–11.5px`, `0.08em–0.14em` tracking) only on axis footers (`MODEL GENERATION →`), stipple-region tags (`ABSORBED INTO WEIGHTS`), and peak callouts. Keep all prose, titles, and ordinary data labels in sentence case.
  Why: instrumentation tags read as architectural coordinates without shouting over the title or prose.

## Color and marks

- **Two locked canvases:** warm off-white (light) and Graphite 900 (dark). Swap accents, never the canvas. Icon tiles stay white in dark mode so brand marks keep their real colors.
- **Text-bearing accents clear 4.5:1 on their canvas.** Default light Blue is close to that limit (4.64:1), so never lighten it; make pastel fills by tinting it against the canvas.
- **One hue, one meaning.** `--accent` (soft Blue) carries the primary claim; `--stage-next` (Orange) marks a second measured stage or series; `--success` (Sage) marks healthy/pass states in flows; `--warning` (Amber) marks caution/retry; `--worse` (Crimson) is strictly for regressions or broken states.
- **Series must differ for color-blind readers.** Two colored series in one chart use `--accent` (Blue) and `--stage-next` (Orange); every further series uses `--context` gray or a direct label. Never give two series two shades of one hue: Blue and Sky differ by 3 to 5 Oklab ΔE under simulated protanopia, deuteranopia, and tritanopia, while Blue and Orange differ by 22 to 27. Orange and `--worse` Crimson merge for red-green color-blind readers, so never use both in one chart.
  Why: about 1 in 12 men cannot separate red from green, and every reader loses same-hue pairs once Slack scales the PNG down.
- **Unified stroke, tint, and stipple grammar.**
  - **Dot-matrix stipple (`0.15` opacity, `12px` pitch, `r=1.15`):** fills background, baseline, absorbed-floor, vacated-span, and safe-budget regions (`chart.html`, `timeline.html`, `diagram.html`), replacing diagonal 45° hatching.
  - **`6.5%` accent band/fill:** soft wash on active lift bands (`curve`, `cumulative`), retained result bars (`reduction`, `waterfall`), and savings steps.
  - **`1.5px` crisp strokes (`vector-effect: non-scaling-stroke`):** `1.5px` dashed `--accent` for primary comparative curves (`curve`, `cumulative`), savings steps (`waterfall`), and improvement vectors (`scatter`); `1.35px` solid `--muted` for baseline trajectories; `1.5px` solid `--accent` for retained bars (`3px` radius).
  - **Hollow circular ring markers (`fill: var(--bg)`, `1.5px` stroke):** mark vertices, endpoints, and threshold/peak anchors on curves and scatter plots. Never place dots on bar ends (`reduction`, `waterfall`, `stacked`, `grouped`, `columns`).

## Typography

- **Geist Sans + Geist Mono at `0.94em`.** Titles use `Geist` `500` (`24px/1.24`, `-0.025em` tracking, `text-wrap: balance`); body captions use `Geist` `400` (`15.5px/1.54`, `max-width: 68ch`, `text-wrap: pretty`); ticks, values, and instrumentation rails use `Geist Mono`.
  Why: Geist Sans and Geist Mono share optical proportions and x-height, giving charts and prose one cohesive editorial voice.
- **Tabular numerals everywhere digits align; real minus `−` (`\u2212`); mono ligatures off.** Always set `font-feature-settings: 'calt' 0, 'liga' 0, 'dlig' 0` (never `font-variant-ligatures`, which `font:` shorthands reset).
  Why: columns compare cleanly only with tabular digits, and ligatures turn `->` into an arrow that misquotes code.

## Tokens

Values live in the `:root` and `[data-theme='dark']` blocks of each template. When you change one, change it in all 6 templates.

- `--bg` canvas, `--surface` code lines, cards, and nested groups, `--base-fill` baseline (`before`) bars and quiet envelopes.
- `--line` gridlines and dividers, `--line-strong` group borders and node frames, `--grid` the optional grid in `blocks.html`.
- `--ink` titles, primary labels, and values, `--muted` captions, ticks, and notes, `--context` secondary marks and quiet traces.
- `--accent`, `--stage-next`, `--success`, `--warning`, `--worse`: see "One hue, one meaning". `--coral` is a warm preset or vendor group.

Accent aliases that follow the theme: `blue` (default), `sky`, `coral`, `sage`, `amber`, `crimson`, `mono`.
