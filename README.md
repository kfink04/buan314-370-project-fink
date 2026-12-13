# Do later high school start times change teen drivers' share of morning crashes? Evidence from California's SB 328

**Katie Fink** · BUAN-314 Descriptive Analytics and Data Management · December 2026

**Interactive report:** https://kfink04.github.io/buan314-370-project-fink/

**Postmortem:** [documentation/postmortem.md](documentation/postmortem.md) (evidence behind it: [documentation/postmortem_evidence.md](documentation/postmortem_evidence.md))

An exploratory data analysis of whether California's SB 328, which since July 1, 2022 has required high schools to start no earlier than 8:30 a.m., changed teen drivers' share of morning crashes. It uses police-reported fatal and injury crashes from TIMS (SWITRS) for school-month weekdays in the before period (school years 2016-17 to 2018-19) and the after period (2022-23 to 2024-25).

## Reports

| | Link |
|---|---|
| Static report | *link to add* |
| Interactive report | https://kfink04.github.io/buan314-370-project-fink/ (built by GitHub Pages from `docs/index.html`) |

## Problem statements

Definitions that apply to all three:

- **Teen share:** among drivers aged 16-18 or 25-64 in police-reported fatal and injury crashes in a given time window, the percentage aged 16-18.
- **School month:** weekdays from September 1 to May 31, excluding December 18-31.
- **Before and after periods:** the before period is school years 2016-17 to 2018-19, and the after period is 2022-23 to 2024-25.

The statements below are copied from `documentation/proposal.md`.

**1. Descriptive.** For the California Legislature and legislatures in other states deciding whether to keep, repeal, or adopt an 8:30 a.m. minimum high school start time, did the teen share in 6-9 a.m. crashes fall from the before period to the after period by more than one standard deviation of the before-period monthly share? Each row is one driver in one police-reported California fatal or injury crash on a school-month weekday. The answer gives lawmakers the change in percentage points compared with the before-period monthly swing.

**2. Predictive.** This statement has two parts.

- **(a) Regression.** As of July 1, 2022, using only before-period data, what would the teen share in 6-9 a.m. crashes (in percent) have been in each California county in each school year of the after period if SB 328 had not passed?
  - Each row is one county-school-year. The 19 counties with fewer than one before-period crash per school-month weekday are pooled into one unit. That gives 240 rows: 40 units over 6 school years.
  - The gap between actual and predicted shares gives legislatures the law's estimated effect in percentage points.
- **(b) Classification.** Will a county's teen share in 6-9 a.m. crashes in an after-period school year fall below that county's before-period share (yes/no)?
  - The model predicts this from before-period data only: county size group, before-period baseline share, before-period afternoon teen share, and parties per crash.
  - The rows are the 120 after-period county-school-years (40 units over 3 school years).

**3. Prescriptive.** Should the California Legislature keep or repeal its 8:30 a.m. minimum high school start time, and should other states' legislatures adopt one?
- The objective is to minimize the statewide teen share in 6-9 a.m. crashes per school year.
- The constraints are that the teen shares in 3-7 p.m. crashes and in all-day crashes must not rise from the before period to the after period. A rise counts only if its 95% confidence interval excludes zero.
- The answer gives a keep, repeal, or adopt recommendation, with the change in the statewide morning teen share and its 95% confidence interval.

## Data: source, license and how to get it

**Source.** Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center (SafeTREC), University of California, Berkeley: https://tims.berkeley.edu. The underlying data are SWITRS crash reports compiled by the California Highway Patrol. The data dictionary is the TIMS SWITRS codebook: https://tims.berkeley.edu/help/crashdata/switrs-codebook.php. Script 01 saves a copy of it in `data/raw/`.

**License and terms of use.**
- **Terms:** the TIMS terms of use (https://tims.berkeley.edu/about.php) say all material is copyrighted to UC Regents and the data are provided as is. Anyone who publishes work using TIMS data must acknowledge the source with this citation: *Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center, University of California, Berkeley.*
- **Limits:** the data may not be used in connection with pending litigation. No TIMS page restricts academic use.
- **Details:** see `documentation/provenance_fields.md`.

**The raw data are not in this repository.**
- **Size:** the 58 county files total about 974 MB, and Los Angeles alone (290 MB) is over GitHub's file limit.
- **Terms and privacy:** the TIMS terms do not address reposting, and the records describe real people.
- **What is here instead:** only scripts, documentation and aggregate results.

**How to get the data.**

1. Create a free TIMS account at https://tims.berkeley.edu (approved instantly) and sign in.
2. Open **SWITRS Query & Map**.
3. Download each of the 58 counties with these settings:

   | Setting | Value |
   |---|---|
   | Date | 09/01/2016 to 05/31/2025 (2025 data are provisional and may change) |
   | County | one county at a time, all 58 counties |
   | City | All |
   | State Route | leave blank |
   | Day of Week (under the optional filters) | 1 Monday, 2 Tuesday, 3 Wednesday, 4 Thursday, 5 Friday |
   | All other filters | none (TIMS has only fatal and injury crashes; property-damage-only crashes are not available) |

   Run the query, then click **Download**.
4. For each county, download the **Crashes**, **Parties** and **Victims** tables. TIMS names every download `Crashes.csv`, `Parties.csv` and `Victims.csv`, so rename each county's set as you save it (for example `alpine_Crashes.csv`, `alpine_Parties.csv`, `alpine_Victims.csv`).
5. Put all the renamed files in `data/downloads/`. When you run everything (below), `run_all.R` merges them into one file per county in `data/raw/` (`scripts/00_merge_tims_county.R`). If you already have the merged files `<county>_merged_crashes_parties_victims.csv`, put them in `data/raw/` instead.

**Notes on the download.**
- **TIMS window:** TIMS keeps only the last 10 years of final data, so a later download may start after September 2016.
- **Expected totals:** the first step of the run (`scripts/00_check_raw_data.R`) checks the files against this project's totals: 58 files, 121 columns, 2,684,376 rows, no duplicate crash-party-victim keys, and crash dates from 2016-09-01 to 2025-05-30.
- **Merge note:** the Alameda file writes missing values as the text NA, while the other files leave them blank. The scripts read both as missing.

## Software

| Software | Version | Notes |
|---|---|---|
| R | 4.3.3 (the committed results and the check run); script 01 was also run with 4.6.1 | https://cran.r-project.org |
| RStudio Desktop | any recent version | https://posit.co/download/rstudio-desktop. It includes pandoc, which saves each interactive page as a single HTML file; without pandoc the page is saved with a `lib` folder beside it. |
| data.table | 1.14.10 | all scripts |
| plotly | 4.10.4 | interactive pages (script 14) |
| htmlwidgets, htmltools, jsonlite | 1.6.4, 0.5.7, 1.8.8 | interactive pages (script 14) |
| dplyr, purrr, readr, stringr | 1.1.4, 1.0.2, 2.1.5, 1.5.1 | only for merging TIMS downloads (script 00_merge) |

The version numbers are the ones that produced the committed results and the check run. They are recorded in `renv.lock` (which R can reinstall from) and in `documentation/package_versions.txt` (plain text). You don't need to install anything by hand: `run_all.R` installs any missing package from CRAN the first time, at the current version. To use exactly the recorded versions instead, run `install.packages("renv")` and then `renv::restore()` in the Console before running everything. This step is optional. On a newer version of R, restoring older package versions may need build tools (Rtools on Windows, Xcode Command Line Tools on Mac). If `renv::restore()` fails, skip it and let `run_all.R` install the current versions. Each run writes the R and package versions it used to `output/logs/session_info.txt`.

## How to run everything

You need only R and RStudio, plus an internet connection the first time (for the packages and the data dictionary).

1. **Download this repository.** On GitHub click **Code > Download ZIP**, then unzip it.
2. **Add the data.** Put the TIMS downloads in `data/downloads/`, or the 58 merged county files in `data/raw/`, as described in "How to get the data" above.
3. **Open the project.** Double-click `sb328_teen_crashes.Rproj`. RStudio opens with the project folder as the working directory.
4. **Run.** In the RStudio Console type `source("run_all.R")` and press Enter. Each step prints a line as it finishes, for example `[ 4/17] 03_clean_data.R  done  1m 44s`. The run ends with "All 17 steps finished", or "All 18 steps finished" if it first had to merge TIMS downloads from `data/downloads/`.
5. **See the results.**
   - Static figures (PNG and PDF) are in `output/figures/`, and tables in `output/tables/`.
   - The interactive pages are in `output/interactive/`; open them in a web browser.
   - Each step's full output is in `output/logs/`.
6. **Build the static report.** The last step (`scripts/15_paper_outputs.R`) writes every number, table and figure the report uses into `report/static/`. Upload the whole `report/static` folder to Overleaf (New Project > Upload Project, as a ZIP), set the compiler to pdfLaTeX (Menu > Compiler) and click Recompile; Overleaf runs BibTeX itself. Only standard packages are used. To compile on your own computer instead: `pdflatex main`, `bibtex main`, then `pdflatex main` twice, inside `report/static`. A ready-made upload, `report/overleaf_report.zip`, holds exactly these files, and the compiled report is `report/Later_Bells_Later_Crashes.pdf`.

**Expected run time:** about 8 minutes (7 min 55 s in the check run on 2026-12-10), plus a few minutes the first time to install the packages. The longest steps are the raw-data audit (02, about 3 minutes) and cleaning (03, about 2 minutes). If `run_all.R` has to merge TIMS downloads first, allow extra time for that.

**Checking the result:**
- Step 05 (validation) must report `129 tests: 129 PASS, 0 FAIL`. This line is at the end of `output/logs/05_validate.log`.
- The check run, from a clean copy of this repository, rebuilt every processed file and every committed figure and table identically.
- Steps 03 and 09 add a block to `documentation/wrangling_log.md` on every run, because that file is the project's record of every data change.

## Folder map

```
README.md                     this page
renv.lock                     R and package versions, for renv::restore()
run_all.R                     master script: runs every step in order (see "How to run everything")
sb328_teen_crashes.Rproj      RStudio project file: open this first
CLAUDE.md                     project rules followed by the AI assistant
Milestone_1_Proposal.docx     proposal (Word version)
data/                         not on GitHub except the empty folders
  downloads/                  TIMS downloads go here
  raw/                        58 merged county files and the data dictionary (never edited)
  processed/                  cleaned tables written by the scripts
documentation/
  proposal.md                 problem statements, data, correlations and source scorecard
  provenance_fields.md        version, license, coverage and limits, with publisher sources
  data_provenance.md          files, sizes and checksums of the raw data (script 01)
  data_audit.md               profile of every raw column (script 02)
  cleaning_plan.md            every cleaning step with the decision behind it
  wrangling_log.md            every step that changes rows or columns (scripts 03 and 09)
  codebook.md                 variable definitions (script 04); codebook_rules.csv is its machine-readable copy
  eda_plan.md                 sub-questions, expectations and findings
  figure_style.md             figure style and color palette
  interactive_plan.md         interactive report plan and takeaways
  model_plan.md               predictors, expected directions and modelling decisions
  model_interpretation.md     interpretation of the models
  package_versions.txt        R and package versions (plain-text copy of renv.lock)
  prompt_log.md               every prompt given to the AI assistant and what was done
scripts/                      numbered R scripts (see the table below) and figure_style.R
docs/
  index.html                  the interactive report: one hand-written HTML file (styling, script and data inside); open it by double-clicking

report/
  static/                     the static report in LaTeX: main.tex, sections/, references.bib, figures/ and tables/ (written by script 15)
  overleaf_report.zip         the report/static files Overleaf needs, ready to upload
  Later_Bells_Later_Crashes.pdf  the compiled report
output/
  figures/                    static figures, PNG and PDF
  interactive/                interactive HTML pages, and page_data.json, the one data file the HTML report page reads
  tables/                     tables behind every figure and model
  style/                      palette files for the HTML and LaTeX reports
  check/                      model objects and check extracts (not on GitHub)
  logs/                       output of each step of run_all.R (not on GitHub)
scratch/                      quick trials (not on GitHub)
```

## Scripts

`run_all.R` runs these in the order shown. The order follows the numbers except that 09 runs right after 03, because 04 and 05 also document and check the two model files 09 writes. Every script is run from the project folder.

| Run order | Script | What it does | Reads | Writes |
|---|---|---|---|---|
| (only if needed) | `00_merge_tims_county.R` | Merges each county's TIMS Crashes, Parties and Victims downloads into one file per county; refuses to overwrite a file that exists | `data/downloads/*Crashes*.csv`, `*Parties*.csv`, `*Victims*.csv` | `data/raw/<county>_merged_crashes_parties_victims.csv` |
| 1 | `00_check_raw_data.R` | Checks the county files against the expected totals (files, columns, rows, duplicates, dates); read-only | `data/raw/*.csv` | nothing (prints the checks) |
| 2 | `01_get_raw_data.R` | Downloads the data dictionary if it is missing or has changed, and records the provenance of every raw file | `data/raw/`, `documentation/provenance_fields.md`, the TIMS codebook web page | `data/raw/switrs-codebook.php` (if missing), `documentation/data_provenance.md` |
| 3 | `02_audit_raw_data.R` | Read-only audit: profiles every raw column and lists problems (duplicates, impossible values, inconsistent categories, wrong types) | `data/raw/` | `documentation/data_audit.md` |
| 4 | `03_clean_data.R` | Applies the approved cleaning steps 1-22 in order, checking every count against the plan | `data/raw/*.csv` | `data/processed/drivers.rds` (2,099,850 rows), `county_month.rds` (3,132), `county.rds` (58); adds to `documentation/wrangling_log.md` |
| 5 | `09_model_variables.R` | Model steps 23-31: leave-one-year-out baseline, size group, before-period afternoon share and parties per crash; builds the county-school-year table with the 19 smallest counties pooled | `data/processed/drivers.rds`, `county_month.rds`, `county.rds` | `data/processed/model_variables.rds` (3,132), `model_county_year.rds` (240); adds to `documentation/wrangling_log.md` |
| 6 | `04_make_codebook.R` | Writes the codebook: definitions quoted from the data dictionary, observed values computed from the processed files | `data/processed/*.rds`, `data/raw/switrs-codebook.php` | `documentation/codebook.md`, `documentation/codebook_rules.csv` |
| 7 | `05_validate.R` | Checks unique identifiers, row counts, codebook ranges and values, and the wrangling-log accounting; stops if any test fails | `data/processed/*.rds`, `documentation/codebook_rules.csv`, `documentation/wrangling_log.md` | nothing (prints 129 tests) |
| 8 | `06_explore.R` | Exploration tables for the 12 sub-questions, correlation matrix and heat map, predictor candidates | `data/processed/*.rds`, `documentation/codebook.md`, `documentation/proposal.md` | `output/tables/sq01-sq12_*.csv`, `correlation_*.csv`, `predictor_candidates_*.csv`; `output/figures/correlation_heatmap.(png/pdf)`, `correlation_heatmap_full.png`; `output/check/` extracts |
| 9 | `07_figure_style_sample.R` | Writes the palette for the reports and draws a style sample | `scripts/figure_style.R` | `output/style/palette.css`, `palette.json`, `palette.tex`; `output/figures/style_sample.(png/pdf)` |
| 10 | `08_figures.R` | Report figures 5, 7, 9, 11, 13, 15 and 16, with the table behind each | `data/processed/drivers.rds`, `documentation/codebook.md` | `output/figures/fig05-fig16_*.(png/pdf)`, `output/tables/fig*_data.csv` |
| 11 | `10_model_regression.R` | Model (a): ordinary least squares on the 240 county-school-years | `data/processed/model_county_year.rds`, `documentation/codebook.md` | `output/tables/model_a_*.csv/.txt`, `output/figures/model_a_pred_vs_actual`, `model_a_residuals` (png/pdf), `output/check/model_a_fit.rds` |
| 12 | `11_model_panel.R` | Model (a), panel version with fixed effects for the 40 units | `data/processed/model_county_year.rds` | `output/tables/model_a_panel_*.csv/.txt`, `output/figures/model_a_panel_*` (png/pdf), `output/check/model_a_panel_fit.rds` |
| 13 | `12_model_classification.R` | Model (b): linear probability model on the 120 after-period county-school-years | `data/processed/model_county_year.rds`, `documentation/codebook.md` | `output/tables/model_b_*.csv/.txt`, `output/figures/model_b_predicted_by_actual` (png/pdf), `output/check/model_b_fit.rds` |
| 14 | `13_model_cases.R` | Predictions from models (a) and (b) for three cases (large urban, mid-size, small rural); flags values outside the data's range | `data/processed/county.rds`, `model_county_year.rds`, `output/check/model_a_fit.rds`, `model_b_fit.rds` | `output/tables/model_cases.csv` |
| 15 | `14_interactive_figures.R` | Interactive pages: heat map, Figure 7, Figure 15 and the Figure 13 explorer | `output/tables/correlation_matrix*.csv`, `fig07_*_data.csv`, `fig15_*_data.csv`, `data/processed/drivers.rds` | `output/interactive/heatmap_interactive.html`, `fig07_interactive.html`, `fig15_interactive.html`, `fig13_explorer.html` |
| 16 | `15_paper_outputs.R` | Numbers, tables and figures for the LaTeX paper: every number in the paper's text as a named LaTeX command, the paper's tables as .tex files, and copies of its figures | `data/processed/*.rds`, `output/tables/*.csv`, `output/check/model_*_fit.rds`, `output/figures/*.pdf`, `documentation/codebook.md`, `documentation/wrangling_log.md` | `paper-project/replication/output/numbers.tex`, `tab_*.tex`, `fig_*.pdf`; the same files copied to `report/static/tables/` and `report/static/figures/`; `output/tables/report_values.csv`, the report's numbers that no other output table holds, each with where it comes from; `output/tables/key_variables.csv` and `cleaning_steps.csv`, Tables 1 and 2 for the HTML report |
| 17 | `16_export_page_data.R` | Data for the HTML report page: exactly the summary tables each view in `documentation/interactive_plan.md` needs (Figures 5, 9, 11, 13, 15 and 16, the correlation heat map and the explorer by place, crash severity and morning window), with codebook labels, in one file, and writes the same data, the project palette and the report's numbers into the marked blocks of `docs/index.html`; records what it summarised, grouped and rounded in the wrangling log | `data/processed/drivers.rds`, `county_month.rds`, `county.rds`, `documentation/codebook.md`, `output/style/palette.css`, `report/static/tables/numbers.tex`, `output/tables/key_variables.csv`, `cleaning_steps.csv` | `output/interactive/page_data.json`; the data, palette and number blocks of `docs/index.html`; a block in `documentation/wrangling_log.md` |
| (sourced) | `figure_style.R` | Shared figure style: one fixed color per category, sizes and drawing helpers | nothing | nothing |

## AI-use statement

*Draft for Katie to edit.*

I used Claude (Anthropic), an AI assistant, throughout this project.

- **What Claude did:**
  - Downloaded and merged the TIMS county files.
  - Wrote and ran the R scripts.
  - Drafted the documentation, figures and model write-ups.
  - Checked results against the data.
- **What I decided:** every decision about the analysis, including the problem statements, which cleaning steps to apply, the predictors and model choices, and how each figure looks. Each decision is recorded with its date in the plans in `documentation/`.
- **The rules Claude followed:** `CLAUDE.md`. Claude was never to change the raw data, to publish anything but aggregates, or to interpret results unless I asked.
- **The record:** every prompt I gave and what was done in response is logged in `documentation/prompt_log.md`. I reviewed the outputs and wrote the interpretation in `documentation/model_interpretation.md`; Claude made only the wording fixes I accepted.
- **What the results claim:** the results describe association, not cause.

## Credit

Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center, University of California, Berkeley.
