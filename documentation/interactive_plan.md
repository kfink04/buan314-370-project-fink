# Interactive plan for the HTML report

Written 2026-12-09. Plan only: nothing here is built yet.

**Decision maker.** A member of the California Senate or Assembly Education Committee, or the matching committee in another state, deciding whether to keep, repeal or adopt an 8:30 a.m. minimum high school start time (SB 328).

**What the page must do.**
- Rebuild every figure in the LaTeX report in the page's own CSS and JavaScript, with no images pasted in.
- Make at least three figures interactive.
- Include one explorer in which at least two controls change a chart and a summary number or table.

**Interactions Katie chose to build:** Figure 15, Figure 13 and the correlation heat map, plus the explorer.

*Revised 2026-12-12 (later):* the explorer was first rebuilt around which counties' share fell; Katie then replaced it with a place x crash severity x morning window explorer (row below). The school-year-range control she mentioned is not built: the page compares the fixed before and after periods.

*Revised 2026-12-12:* Figure 7 dropped from the page, as from the LaTeX report (its row below is removed; Figure 16 still shows all 54 monthly shares). The model figures of the LaTeX report are not on the page.

*Revised 2026-12-09:* the heat map replaced Figure 7 as the third interactive view, and Figure 7 lost its school-year stepping. Six small panels, one per school year, would show that stepping just as well.

**Data rule for every view.** The page holds only summary tables made from `data/processed/drivers.rds`, never driver rows. The CLAUDE.md privacy rules carry over:
- Only aggregates are shown.
- Small counties are grouped, and any cell with fewer than 5 teen drivers shows "<5".
- There are no single county-month tables.

`scripts/16_export_page_data.R` (built 2026-12-12) writes the data every view below needs into one file, `output/interactive/page_data.json`, from the processed data, with codebook labels. Its sections are `fig05`, `fig09`, `fig11`, `fig13`, `explorer`, `fig15`, `fig16_monthly`, `fig16_box` and `heatmap`; each matches the table in `output/tables/` named in the row. What it summarised, grouped and rounded is in `documentation/wrangling_log.md`.

The limit is about 5,000 data points per view. Every view here needs far fewer, so no view needs a sample, and nothing is lost to the limit.

## One row per report figure, plus the explorer

| View | Sub-question it serves | Static or interactive | What the reader can do | What changes on screen | Data it needs (from `data/processed`) | Data points | Takeaway (Katie, approved 2026-12-09) |
|---|---|---|---|---|---|---|---|
| **Figure 5**: morning teen share, Before vs After (dot plot) | SQ5: What is the morning teen share in the before period and in the after period? | Static | Read it | Nothing | From `drivers.rds`, rows with school month, period Before or After, age 16–18 or 25–64, 6:00–8:59. Summary: teen drivers and all drivers per period (2 rows), plus the Before monthly mean and SD for the band (2 numbers). Same as `fig05_share_before_after_data.csv`. 139,303 rows summarised. | 6 | The morning teen share barely changed after SB 328: it went from 4.22% to 4.13%, a drop of 0.09 points. That's much smaller than its usual month-to-month swing of about 0.48 points. |
| **Correlation heat map** | Part 6: which county-month variables move with the two targets (`teen_share_morning`, `below_baseline`) | **Interactive** | Hover over any cell. Click a variable's name to sort the matrix by its correlation with that variable (starts sorted as in the static figure). | Hover: a tooltip shows both variable names (codebook labels), the correlation r, and the number of county-months behind that pair. Click: rows and columns reorder by \|r\| with the chosen variable, and its row is outlined. | From `county_month.rds`: the 35 × 35 correlation matrix already in `correlation_matrix.csv` (pairwise complete rows), plus the 35 × 35 table of rows behind each pair in `correlation_matrix_rows.csv` (1,055 to 2,605 county-months), with codebook labels. It holds correlations and counts of rows only, with no county-month values. | 1,225 r + 1,225 n | Few county-month measures move with the morning teen share. The strongest are the all-day teen share (0.48) and the county's own before-period baseline (0.43), while county size (−0.07) and crash characteristics show almost none. |
| **Figure 9**: percent change in drivers, teens vs adults (bars) | SQ9: Did the teen share fall because fewer teens crashed in the morning, or because more adults aged 25–64 did? | Static | Read it | Nothing | Same rows as Figure 5. Drivers per period × `age_group` (4 cells) and school-month weekdays per period (555, 556). Same as `fig09_percent_change_data.csv`. | 8 | Teen and adult morning crash involvement fell by almost the same proportion (27% and 26% per weekday). The drop in teen crashes went along with a drop in morning crashes overall, not a change specific to teens. |
| **Figure 11**: teen share by severity (slope chart) | SQ11: Does the before-to-after change differ between fatal or severe-injury crashes and other injury crashes? | Static | Read it | Nothing | Same rows as Figure 5. Teen drivers and drivers by severity group (codes 1–2 vs 3–4) × period (4 rows), plus the all-driver line (2 rows). Same as `fig11_severity_share_data.csv`. | 6 | The teen share rose in fatal or severe-injury crashes, from 3.48% to 4.25%, but that rests on only 126 and 146 teen drivers. In other injury crashes, which hold 95% of drivers, it barely moved. |
| **Figure 13**: teen share by hour, 5–10 a.m. | SQ13: Did teen crashes shift later within the morning? | **Interactive** | Turn the Before and After lines on and off. Switch the chart between "teen share" and "teen drivers per school day". Hover over an hour. | Toggle: one line hides or shows. Switch: the vertical axis and the lines change measure. Hover: the hour's share, counts and per-day figure. | From `drivers.rds`, rows with school month, period Before or After, age 16–18 or 25–64, hour 5–10 (220,264 rows). Summary: teen drivers and drivers by `hour` × `period` (12 rows), plus school days (555 Before, 556 After). Same as `fig13_share_by_hour_data.csv`. | 12 | Within the morning, teen crashes moved later. The teen share's peak shifted from 7 a.m. to 8 a.m., and teen drivers per school day at 7 a.m. fell by half (3.24 to 1.56). That pattern is consistent with later school start times. |
| **Figure 15**: county shares, after vs before (scatter) | SQ15: Which counties sit above or below their before-period morning teen share? (also serves SQ12) | **Interactive** | Hover over any dot, and drag a box to zoom into the crowded 3–6% cluster (double-click resets) | Hover: a tooltip shows the county or group name, the before and after shares with teen drivers of all drivers, and the change in points. Zoom: the axes rescale, and the 45° line and the "fell" shading stay. | Same rows as Figure 5, summed by county × period for the 39 counties with at least 5 teen drivers in each period, plus one group of 19 small counties (40 rows: teen drivers and drivers per period, change). Same as `fig15_county_scatter_data.csv`. Period-level only, with no county-months. The page checks that the minimum teen count is at least 5. | 40 | 26 of 40 counties or county groups saw the teen share fall. But Los Angeles and San Diego, which hold the most drivers, changed by less than 0.2 points, and the large swings came from small counties. |
| **Figure 16**: spread of the 54 monthly shares (box plot with dots) | SQ16: Do the after-period monthly shares stay inside the before-period month-to-month swing? | Static | Read it | Nothing | The 54 monthly rows (teen drivers and drivers by school year × month), plus the box statistics per period (min, Q1, median, Q3, max, SD) and the Before mean ± 1 SD. Same as `fig16_monthly_spread_data.csv`. | 54 + 14 | The after-period months stayed inside the before-period swing: 25 of 27 fell within its range, with a similar spread (SD 0.463 vs 0.475). The after period looks like normal month-to-month variation. |
| **Explorer**: "Did teen morning crashes shift, and where?" (Katie, 2026-12-12, second version; replaces the county-change explorer) | SQ5, SQ11, SQ12 and SQ13 together: whether teen drivers' share and timing of morning crashes shifted after SB 328, and where in the state | **Interactive** | **Place:** all of California, one of the three county size groups, or one county (counties with fewer than 5 teen drivers in a period combined within their size group). Starts at **All of California**. **Crash severity:** all injury crashes, fatal or severe injury (codes 1-2), other injury (codes 3-4). Starts at **All injury crashes**. **Morning window:** 5:00-7:59, 6:00-8:59, 7:00-9:59 or 8:00-10:59. Starts at **6:00-8:59**. All three are drop-down lists, so they work by touch and by keyboard. | **Chart:** the teen share by hour, 5 to 10 a.m., Before and After, for the chosen place and severity, with the chosen window shaded; hover, tap or keyboard on an hour for counts. **Summary:** a title sentence with the share before and after in the window and the change, a timing line with each period's peak hour, and a table (teen drivers, drivers, teen share, teen drivers per school day, Before, After and change). Counts under 5 teen drivers show as <5 with no share; if nothing can be shown, a message says so. At the starting values: 4.22% to 4.13%, peaks 7 a.m. and 8 a.m. | From `drivers.rds` (hours 5-10) and `model_variables.rds` (size_group): teen drivers and drivers by place x severity x hour x period (1,620) and by place x severity x window x period (1,080), with teen counts under 5 published as missing. Page data section `explorer`. | 2,700 | — (the reader sets the controls) |

"Takeaway" is what the decision maker should take from each figure. Katie approved all eight on 2026-12-09 (seven remain after Figure 7 was dropped). They describe association, not cause.

## Why each interaction is worth building, and where it isn't

- **Figure 15, hover and zoom.**
  - *Reason:* only 6 of the 40 dots can be named in print, and hovering is the only way a committee member can find their own county and see whether its change rests on 400 drivers or 40,000.
  - *Could a static figure do as well?* No. A sorted list of all 40 would name them, but it would lose the comparison with the no-change line. Zoom is the weaker half: the overlap is only moderate, so zoom is optional.
- **Correlation heat map, hover and sort by variable.**
  - *Reason:* print shows only colors for 1,225 cells, so hover is the only way to read an exact correlation and the number of county-months behind it. Sorting by `teen_share_morning` or `below_baseline` puts the variables that move with each target at the top.
  - *Could a static figure do as well?* No. Printing all 1,225 values would make the figure unreadable. The static version needs a separate table (the 106 pairs with |r| ≥ 0.2) to give the same answer.
- **Figure 13, line toggles and the share/count switch.**
  - *Reason:* switching between share and teens per school day in one place lets the reader check, hour by hour, whether a change in the share comes from fewer teens or from more adults.
  - **Flag:** the toggles for the Before and After lines add little. With only two lines across six hours, they don't hide each other, so the static two-panel Figure 13 already shows the same thing. On the page, Figure 4 (this figure) has hover, tap and keyboard reading, period toggles and a study-window zoom (built 2026-12-12).
- **Explorer, place, crash severity and morning window (2026-12-12).**
  - *Reason:* a legislator's first questions about "4.22% to 4.13%" are whether it holds in their county or county type, for serious crashes only, or for another morning window, and whether the peak moved there too. The explorer answers each directly.
  - *Could a static figure do as well?* No: 45 places x 3 severities x 4 windows is 540 combinations.

## Check: is every report figure in the plan?

The page shows Figures 5, 9, 11, 13, 15 and 16, plus the correlation heat map. That is 7 figures, and every one has a row above. Figure 7 was dropped from both reports on 2026-12-12. The style sample (`output/figures/style_sample.*`) only shows the palette and is not a report figure, so it has no row.

If Katie drops a figure from the LaTeX report, its row here should be removed too, so the two reports stay the same.

Interactive views counted toward the three: Figure 15, Figure 13 and the correlation heat map. The explorer is separate: three controls (place, crash severity, morning window) change an hourly chart, a summary sentence and a table.
