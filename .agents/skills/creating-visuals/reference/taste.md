# Taste: Editorial clarity on Paper and Graphite

Visual rules for a calm still image. Every rule carries its why so it generalizes to custom diagrams and edge cases.

## Attention and hierarchy

- **Supporting chrome recedes; only the claim is at full strength.** Ticks, gridlines, and notes use `--muted` and smaller type; titles, highlighted marks, and values use `--ink` or `--accent`.
  Why: an image read in 30 seconds in Slack cannot split attention between axes and the finding.
- **Build hierarchy from lightness first, then size, then weight.** Two neutral text levels (`--ink`, `--muted`), weight `600` only on the title; `--muted` still clears 4.5:1 contrast.
  Why: contrast holds up when Slack or Jira scales the PNG down.
- **Structure is felt, not seen.** Use whitespace and shared left edges first, hairline rules (`--line`) second, surfaces (`--surface`) only for real containers like code lines, architecture modules, or group boundaries. Never box a chart.
  Why: borders multiply noise and compete with data marks.
- **Unboxed metric glyphs only.** When tagging a metric domain (`CPU`, `Memory`, `I/O`, `Latency`, `Cost`), use an unboxed 16px 1.35px-stroke glyph + sentence-case label above the title, never a bordered pill or uppercase eyebrow.
  Why: pills read as interactive buttons on a static image; uppercase eyebrows shout over the claim.

## Color and marks

Base palette drawn from the Paper / Stone / Slate / Graphite / Blue / Sky / Coral / Amber / Sage / Crimson system.

- **Light theme (default): warm off-white canvas (`#FAF9F5`).** Lighter than Paper 50 without becoming pure white, while keeping ink (`#1F1E1C`, 15.81:1) and accents sharp.
- **Dark theme (`?theme=dark` or `DATA.theme = 'dark'`): Graphite 900 canvas (`#1F1E1C`).** Uses pastel Blue (`oklch(0.75 0.11 255)`, 7.50:1) and `400`-level semantic accents (`#6BA8D9`, `#EC7E65`, `#90AA8D`, `#F17771`) so strokes and text stay readable (>6.4:1) without neon glare. Icon tiles stay white (`#FFFFFF`) so brand marks keep their real colors.
- **AA-checked accent ramps.** On light `#FAF9F5`, soft Blue (`oklch(0.55 0.14 255)`) clears 4.64:1; the other text-bearing accents use their `600` shades (`Sky 600` 4.98:1, `Crimson 600` 5.01:1, `Sage 600` 4.88:1, `Coral 600` 5.37:1, `Amber 600` 5.12:1). Keep the light Blue at this lightness for readable labels; pastel fills come from tinting it against the canvas.
- **One hue, one meaning.** `--accent` (soft Blue) carries the primary claim; `--stage-next` (Sky) marks a second measured stage; `--success` (Sage) marks healthy/pass states in flows; `--warning` (Amber) marks caution/retry; `--worse` (Crimson) is strictly for regressions or broken states.
- **Grounded baselines, light-tinted claims.** Baseline (`before`) bars fill with `--base-fill` (`#EFEBE2` light / `#2B2A27` dark) and a `1.25px` `0.4`-opacity ink outline; changed bars use a `1.5px` stroke and `9%` tint. Every bar uses a `4px` corner radius.
  Why: hollow transparent baselines read unfinished on the warm off-white canvas, while solid fills overpower direct value labels and hide projection guides.
- **Hatch only removed or broken spans at 1:1 pixels.** Never hatch rankings or healthy runs.
  Why: hatching isolates vacated work or broken intervals without introducing another hue.

## Typography

- **Inter (variable `opsz`) + Geist Mono at `0.94em`.** Tracking scales with size (`-0.022em` at 34px, `-0.011em` at 19px, `0` at 17px and below); leading scales inversely (`1.15` title, `1.45` body/notes).
  Why: Geist Mono's x-height (`0.530`) is wider than Inter (`0.546`); `0.94em` stops inline identifiers from reading oversized.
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
| `--stage-next` | `#3071A1` (`sky-600`) | `#6BA8D9` (`sky-400`) | Second measured stage or secondary flow |
| `--worse` | `#C23B3B` (`crimson-600`) | `#F17771` (`crimson-400`) | Regression, error, or broken state only |
| `--success` | `#5B7457` (`sage-600`) | `#90AA8D` (`sage-400`) | Healthy/passing path in block diagrams |
| `--warning` | `#906102` (`amber-600`) | `#E5B46C` (`amber-300`) | Retry/caution path in block diagrams |
| `--coral` | `#B1432C` (`coral-600`) | `#EC7E65` (`coral-400`) | Warm accent preset or vendor group |
| `--grid` | `#E6E3DC` | `#292825` | Optional 24px engineering grid in `blocks.html` |

### Theme and accent overrides (`?theme=`, `?accent=`, or `DATA.colors`)

Keep the warm off-white (light) and Graphite 900 (dark) bases locked; swap theme with `?theme=dark` (or `DATA.theme = 'dark'`) and optionally swap accent tokens via `?accent=<alias-or-css>` or `DATA.colors`:

- **Built-in theme-aware aliases:** `blue` (default), `sky`, `coral`, `sage`, `amber`, `crimson`, `ft` (coral + sky + deep crimson), plus legacy `peach`, `green`, `teal`. Any raw CSS color also works directly.
