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

Base palette drawn from the Paper / Stone / Slate / Graphite / Blue / Orange / Sky / Coral / Amber / Sage / Crimson system.

- **Light theme (default): warm off-white canvas (`#FAF9F5`).** Lighter than Paper 50 without becoming pure white, while keeping ink (`#1F1E1C`, 15.81:1) and accents sharp.
- **Dark theme (`?theme=dark` or `DATA.theme = 'dark'`): Graphite 900 canvas (`#1F1E1C`).** Uses pastel Blue (`oklch(0.75 0.11 255)`, 7.50:1) and `400`-level semantic accents (`#F0A15A`, `#EC7E65`, `#90AA8D`, `#F17771`) so strokes and text stay readable (>6.4:1) without neon glare. Icon tiles stay white (`#FFFFFF`) so brand marks keep their real colors.
- **AA-checked accent ramps.** On light `#FAF9F5`, soft Blue (`oklch(0.55 0.14 255)`) clears 4.64:1; the other text-bearing accents use their `600` shades (Orange `#A85A00` 4.83:1, `Crimson 600` 5.01:1, `Sage 600` 4.88:1, `Coral 600` 5.37:1, `Amber 600` 5.12:1). Keep the light Blue at this lightness for readable labels; pastel fills come from tinting it against the canvas.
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

| Token | Light (warm off-white) | Dark (`Graphite 900`) | Use |
| --- | --- | --- | --- |
| `--bg` | `#FAF9F5` (warm off-white) | `#1F1E1C` (`graphite-900`) | Canvas |
| `--surface` | `#EDEBE6` (`paper-100`) | `#252420` (`paper-900`) | Code lines, module cards, nested groups |
| `--base-fill` | `#EFEBE2` (`stone-100`) | `#2B2A27` | Baseline (`before`) bars, quiet envelopes |
| `--line` | `#D9D7D2` (`paper-200`) | `#3B3A38` (`graphite-800`) | Gridlines and hairline dividers |
| `--line-strong` | `#BFBDB9` (`paper-300`) | `#535250` (`graphite-700`) | Group borders, node frames |
| `--context` | `#A3A19D` (`paper-400`) | `#6D6C69` (`graphite-600`) | Secondary marks and quiet traces |
| `--muted` | `#6D6C67` (`paper-600`) | `#A3A19F` (`graphite-400`) | Subtitles, ticks, notes, metric labels |
| `--ink` | `#1F1E1C` (`graphite-900`) | `#F3F1EC` (`paper-50`) | Titles, primary labels, values |
| `--accent` | `oklch(0.55 0.14 255)` (soft Blue, ≈ `#3072C1`) | `oklch(0.75 0.11 255)` (pastel Blue, ≈ `#7EB1F3`) | Primary result or main flow |
| `--stage-next` | `#A85A00` (orange) | `#F0A15A` (orange) | Second measured stage, series, or secondary flow |
| `--worse` | `#C23B3B` (`crimson-600`) | `#F17771` (`crimson-400`) | Regression, error, or broken state only |
| `--success` | `#5B7457` (`sage-600`) | `#90AA8D` (`sage-400`) | Healthy/passing path in block diagrams |
| `--warning` | `#906102` (`amber-600`) | `#E5B46C` (`amber-300`) | Retry/caution path in block diagrams |
| `--coral` | `#B1432C` (`coral-600`) | `#EC7E65` (`coral-400`) | Warm accent preset or vendor group |
| `--grid` | `#E6E3DC` | `#292825` | Optional 24px engineering grid in `blocks.html` |

### Theme and accent overrides (`?theme=`, `?accent=`, or `DATA.colors`)

Keep the warm off-white (light) and Graphite 900 (dark) bases locked; swap theme with `?theme=dark` (or `DATA.theme = 'dark'`) and optionally swap accent tokens via `?accent=<alias-or-css>` or `DATA.colors`:

- **Built-in theme-aware aliases:** `blue` (default), `sky`, `coral`, `sage`, `amber`, `crimson`, `mono` (achromatic ink), plus legacy `peach`, `green`, `teal`. Any raw CSS color also works directly.
