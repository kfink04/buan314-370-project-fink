# Figure style

Every figure loads `scripts/figure_style.R`. `scripts/07_figure_style_sample.R` writes the same colors for the reports and draws `output/figures/style_sample.png` (and `.pdf`).

## Category colors

| Variable | Category | Color | Shown as |
|---|---|---|---|
| period | Before | `#257de0` (blue) | Before (2016-17 to 2018-19) |
| period | After | `#f47230` (orange) | After (2022-23 to 2024-25) |
| age_group | 16-18 | `#6a4ce2` (violet) | Aged 16-18 |
| age_group | 25-64 | `#00b894` (aqua) | Aged 25-64 |
| severity group | Fatal or severe injury | `#ee7fac` (magenta) | Fatal or severe injury |
| severity group | Other injury | `#008a17` (green) | Other injury |

Neutral colors:

| Use | Color |
|---|---|
| Background | `#ffffff` |
| Text | `#222222` |
| Axis text | `#444444` |
| Gridlines | `#e6e6e6` |
| Reference band (e.g. ±1 SD) | `#efefef` |
| Reference line | `#8a8a8a` |

`county`, `month` and `school_year` are never colored. Counties are labelled rows, and months and school years go on the time axis.

## Rules

1. **Same color everywhere.** A category keeps its color in every figure and in both reports.
2. **One colored variable per figure.** Some categories of different variables are too close to tell apart for readers with color-vision deficiency (see the check below), so `fig_palette()` refuses to mix variables. Show a second variable by grouping, panels or labels instead.
3. **Every colored mark is labelled.** After, 25-64 and Fatal or severe injury are below 3:1 contrast on white, so every colored mark also gets a text label or a legend entry. Text is drawn in the text colors, never in the series color.
4. **Page and text.** White background, light gridlines, no box. The page is 16:9 (10 × 5.625 in). Base text is 16 pt, axis text 14 pt and titles 20 pt, readable on a slide. Each figure is saved as PDF (for the LaTeX report) and PNG at 200 dpi (for slides).

## Files for the reports

| File | Report | What it holds |
|---|---|---|
| `output/style/palette.css` | HTML | CSS custom properties, e.g. `--period-before`. Copy into the `<style>` block, because the report must be one self-contained file. |
| `output/style/palette.json` | HTML | The same colors and display names, for the report's JavaScript. |
| `output/style/palette.tex` | LaTeX | `\definecolor` lines (e.g. `periodbefore`) for `\usepackage{xcolor}`. |

## Color-vision check (2026-12-08)

The colors come from the dataviz skill's validated categorical palette. Each candidate pair was run through that skill's validator, `validate_palette.js`, in light mode against the white background. How the validator works:

- It simulates protanopia and deuteranopia, and reports tritanopia, using the Machado, Oliveira and Fernandes (2009) model.
- It measures the color difference between the two simulated colors as OKLab ΔE × 100.
- The target is ΔE ≥ 8 under simulated CVD, with a floor of 6. The floor is allowed only with labels.
- It also requires ΔE ≥ 15 under normal vision, and checks the lightness band, the chroma floor and contrast against the background.

**Pairs that appear together in a figure** (the two categories of each variable):

| Pair | Worst under protan/deutan | Tritan | Normal vision | Result |
|---|---|---|---|---|
| Before vs After | 26.6 (protan) | 31.8 | 35.2 | PASS |
| 16-18 vs 25-64 | 27.0 (deutan) | 20.5 | 33.7 | PASS |
| Fatal or severe vs Other injury | 18.1 (protan) | 31.8 | 36.1 | PASS |

All six colors pass the lightness and chroma checks.

**Contrast warnings.** Three colors are below 3:1 against white: After (2.88), 25-64 (2.54) and Fatal or severe injury (2.54). Rule 3 (labels) answers this.

**Pairs across variables.** These never share a figure (rule 2). Four of them would fail:

| Pair | Simulated CVD | Normal vision |
|---|---|---|
| Before vs 16-18 | 4.9 | 12.4 |
| After vs Other injury | 3.6 | — |
| 25-64 vs Fatal or severe injury | 4.4 | — |
| After vs Fatal or severe injury | — | 14.0 |

**No set of six can pass together.** As the validator's palette notes say, no six (or even four) hues from the palette pass when every pair is compared. That is why each figure colors by one variable only.
