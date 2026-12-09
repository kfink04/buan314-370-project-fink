# Interactive plan for the HTML report

Written 2026-12-09. Plan only: nothing here is built yet.

**Decision maker.** A member of the California Senate or Assembly Education Committee, or the matching committee in another state, deciding whether to keep, repeal or adopt an 8:30 a.m. minimum high school start time (SB 328).

**What the page must do.**
- Rebuild every figure in the LaTeX report in the page's own CSS and JavaScript, with no images pasted in.
- Make at least three figures interactive.
- Include one explorer in which at least two controls change a chart and a summary number or table.

**Interactions Katie chose to build:** Figures 15, 7 and 13. Figure 13 also serves as the explorer.

**Data rule for every view.** The page holds only summary tables made from `data/processed/drivers.rds`, never driver rows. The CLAUDE.md privacy rules carry over:
- Only aggregates are shown.
- Small counties are grouped, and any cell with fewer than 5 teen drivers shows "<5".
- There are no single county-month tables.

A new numbered script (proposed: `scripts/09_export_html_data.R`) will write each table below as a small JSON file. The table names below are the ones that script would write; most already exist as `output/tables/figNN_*_data.csv`.

The limit is about 5,000 data points per view. Every view here needs far fewer, so no view needs a sample, and nothing is lost to the limit.

## One row per report figure, plus the explorer

| View | Sub-question it serves | Static or interactive | What the reader can do | What changes on screen | Data it needs (from `data/processed`) | Data points |
|---|---|---|---|---|---|---|
| **Figure 5**: morning teen share, Before vs After (dot plot) | SQ5: What is the morning teen share in the before period and in the after period? | Static | Read it | Nothing | From `drivers.rds`, rows with school month, period Before or After, age 16–18 or 25–64, 6:00–8:59. Summary: teen drivers and all drivers per period (2 rows), plus the Before monthly mean and SD for the band (2 numbers). Same as `fig05_share_before_after_data.csv`. 139,303 rows summarised. | 6 |
| **Correlation heat map** | Part 6: which county-month variables move with the two targets (`teen_share_morning`, `below_baseline`) | Static | Read it | Nothing | From `county_month.rds`: the 35 × 35 correlation matrix already in `correlation_matrix.csv`, with codebook labels, plus the number of rows used. It holds correlations only, with no county-month values. | 1,225 |
| **Figure 7**: monthly morning teen share, 54 months | SQ7: How did the monthly morning teen share move across all 54 before- and after-period school months? | **Interactive** | Hover over a month, and step through the six school years with a slider or a play button | Hover: a tooltip shows the month and school year, the share, teen drivers of all drivers, and whether the month sits below the Before mean. Step: the current school year is highlighted, the other years fade, and the "below the mean" count for that year updates. | Same rows as Figure 5, summed by `school_year` × `month` (54 rows: teen drivers, drivers, share, below-mean flag), plus the Before mean and SD. Same as `fig07_monthly_shares_data.csv`. Months are statewide, so no county-month cells. | 54 |
| **Figure 9**: percent change in drivers, teens vs adults (bars) | SQ9: Did the teen share fall because fewer teens crashed in the morning, or because more adults aged 25–64 did? | Static | Read it | Nothing | Same rows as Figure 5. Drivers per period × `age_group` (4 cells) and school-month weekdays per period (555, 556). Same as `fig09_percent_change_data.csv`. | 8 |
| **Figure 11**: teen share by severity (slope chart) | SQ11: Does the before-to-after change differ between fatal or severe-injury crashes and other injury crashes? | Static | Read it | Nothing | Same rows as Figure 5. Teen drivers and drivers by severity group (codes 1–2 vs 3–4) × period (4 rows), plus the all-driver line (2 rows). Same as `fig11_severity_share_data.csv`. | 6 |
| **Figure 13**: teen share by hour, 5–10 a.m. | SQ13: Did teen crashes shift later within the morning? | **Interactive**, and it is the explorer (next row) | Turn the Before and After lines on and off. Switch the chart between "teen share" and "teen drivers per school day". Hover over an hour. | Toggle: one line hides or shows. Switch: the vertical axis and the lines change measure. Hover: the hour's share, counts and per-day figure. | From `drivers.rds`, rows with school month, period Before or After, age 16–18 or 25–64, hour 5–10 (220,264 rows). Summary: teen drivers and drivers by `hour` × `period` (12 rows), plus school days (555 Before, 556 After). Same as `fig13_share_by_hour_data.csv`. | 12 |
| **Figure 15**: county shares, after vs before (scatter) | SQ15: Which counties sit above or below their before-period morning teen share? (also serves SQ12) | **Interactive** | Hover over any dot, and drag a box to zoom into the crowded 3–6% cluster (double-click resets) | Hover: a tooltip shows the county or group name, the before and after shares with teen drivers of all drivers, and the change in points. Zoom: the axes rescale, and the 45° line and the "fell" shading stay. | Same rows as Figure 5, summed by county × period for the 39 counties with at least 5 teen drivers in each period, plus one group of 19 small counties (40 rows: teen drivers and drivers per period, change). Same as `fig15_county_scatter_data.csv`. Period-level only, with no county-months. The page checks that the minimum teen count is at least 5. | 40 |
| **Figure 16**: spread of the 54 monthly shares (box plot with dots) | SQ16: Do the after-period monthly shares stay inside the before-period month-to-month swing? | Static | Read it | Nothing | The same 54 monthly rows as Figure 7, plus the box statistics per period (min, Q1, median, Q3, max, SD) and the Before mean ± 1 SD. Same as `fig16_monthly_spread_data.csv`. | 54 + 14 |
| **Explorer**: "Does the result depend on the morning window or the crash severity?" (built on Figure 13) | SQ5, SQ11 and SQ13 together: how the before-to-after change in the teen share depends on which morning hours and which crashes are counted | **Interactive** | **Control 1, morning window:** a 3-hour window, choosing among 5:00–7:59, 6:00–8:59, 7:00–9:59 and 8:00–10:59. Starts at **6:00–8:59**, the project's definition. **Control 2, crash severity:** All injury crashes, Fatal or severe injury (codes 1–2), Other injury (codes 3–4). Starts at **All injury crashes**. | **Chart:** Figure 13's hourly lines are redrawn for the chosen severity, and the chosen window is shaded. **Summary table, updates on every change:** <br>• teen drivers and all drivers, Before and After <br>• the morning teen share, Before and After <br>• the change in percentage points <br>• the teen drivers per school day, Before and After. <br>At the starting values it shows 4.22% to 4.13%, matching Figure 5. | From `drivers.rds`, the same 220,264 rows as Figure 13. Summary: teen drivers and drivers by `hour` (5–10) × `period` × severity group (2) = 24 cells, plus school days per period. The page adds up the cells for the chosen window and severity. The smallest cell has 17 teen drivers (fatal or severe, 5 a.m., Before), so no cell needs "<5". The page shows "<5" anyway if any cell ever falls below 5. | 24 cells (48 numbers) |

## Why each interaction is worth building, and where it isn't

- **Figure 15, hover and zoom.**
  - *Reason:* only 6 of the 40 dots can be named in print, and hovering is the only way a committee member can find their own county and see whether its change rests on 400 drivers or 40,000.
  - *Could a static figure do as well?* No. A sorted list of all 40 would name them, but it would lose the comparison with the no-change line. Zoom is the weaker half: the overlap is only moderate, so zoom is optional.
- **Figure 7, hover and stepping through school years.**
  - *Reason:* the 54 months carry only their initials in print, so hover is the only way to read which month is which and its counts. Stepping year by year shows whether the after months below the mean are bunched in one year (for example 2024-25) or spread across all three.
  - **Flag:** stepping through years could be shown almost as well statically, with six small panels, one per school year. The hover half is the part the static figure can't replace.
- **Figure 13, line toggles and the share/count switch.**
  - *Reason:* switching between share and teens per school day in one place lets the reader check, hour by hour, whether a change in the share comes from fewer teens or from more adults.
  - **Flag:** the toggles for the Before and After lines add little. With only two lines across six hours, they don't hide each other, so the static two-panel Figure 13 already shows the same thing. The interaction earns its place mainly through the explorer controls in the next item.
- **Explorer, morning window and severity.**
  - *Reason:* a committee member's first question about "4.22% to 4.13%" is likely whether it holds if you count 7–10 a.m. instead, or only serious crashes. The explorer answers that directly, and no single static figure can show all 12 combinations.
  - *Could a static figure do as well?* Only as a 4 × 3 table of 12 shares, which would lose the hourly chart.

## Check: is every report figure in the plan?

The report figures made by the numbered scripts are Figures 5, 7, 9, 11, 13, 15 and 16, plus the correlation heat map. That is 8 figures, and every one has a row above. The style sample (`output/figures/style_sample.*`) only shows the palette and is not a report figure, so it has no row.

If Katie drops a figure from the LaTeX report, its row here should be removed too, so the two reports stay the same.

Interactive views: Figures 7, 13 and 15, which meets the minimum of three. The explorer is built on Figure 13 and has two controls (window and severity) that change a chart and a summary table.
