# BUAN 314/370 project: SB 328 and teen drivers' share of morning crashes

Exploratory data analysis of whether California's later high school start time law (SB 328, in effect July 1, 2022) changed teen drivers' share of morning crashes. The problem statements and data source scorecard are in `Milestone_1_Proposal.docx`. Project rules for Claude Code are in `CLAUDE.md`.

## Folder layout

```
CLAUDE.md                  project rules for Claude Code
README.md                  this page
Milestone_1_Proposal.docx  proposal (Word version)
data/
  downloads/               TIMS downloads go here (not on GitHub)
  raw/                     the 58 county files merged by Claude (not on GitHub; never edited)
  processed/               cleaned tables made by the scripts (not on GitHub)
documentation/
  proposal.md              proposal from Parts 1 and 2 (statements (a) and (b) revised 2026-12-09)
  data_provenance.md       sources, checksums, rows and columns of the raw files (written by 01_get_raw_data.R)
  provenance_fields.md     version, license, coverage and limits, with publisher sources (edited by hand)
  data_audit.md            profile of every raw column (02)
  cleaning_plan.md         every cleaning step with Katie's decision
  wrangling_log.md         every step that changes rows or columns
  codebook.md              variable definitions (04); codebook_rules.csv is its machine-readable copy
  eda_plan.md              sub-questions, expectations and findings
  figure_style.md          project figure style and palette
  interactive_plan.md      HTML report plan: every figure, interactions, explorer, takeaways
  model_plan.md            predictors, expected directions and modelling decisions
  prompt_log.md            every prompt and what was done
scripts/
  00_merge_tims_county.R   R version of Claude's merge, to rebuild the county files
  00_check_raw_data.R      checks the county files against the expected totals
  01_get_raw_data.R        gets the data dictionary and writes data_provenance.md
  02_audit_raw_data.R      read-only audit of the raw files
  03_clean_data.R          cleaning steps 1-22 -> data/processed/drivers.rds, county_month.rds, county.rds
  04_make_codebook.R       writes documentation/codebook.md
  05_validate.R            checks the processed data against the codebook and the wrangling log
  06_explore.R             exploration tables, correlation matrix and heat map, predictor candidates
  07_figure_style_sample.R palette files and the style sample figure
  08_figures.R             report figures 5, 7, 9, 11, 13, 15 and 16
  09_model_variables.R     model steps 23-31 -> model_variables.rds, model_county_year.rds
  10_model_regression.R    model (a), pooled ordinary least squares on 240 county-school-years
  11_model_panel.R         model (a), the same rows with fixed effects for the 40 units
  12_model_classification.R model (b), linear probability model on the 120 after-period county-school-years
  13_model_cases.R         predictions from models (a) and (b) for three decision-maker cases
  14_interactive_figures.R interactive versions in R/plotly (heat map, Figures 7 and 15, explorer) -> output/interactive/
  figure_style.R           shared figure style (sourced by the figure scripts)
output/
  figures/                 figures (PDF and PNG)
  tables/                  tables (CSV files are not on GitHub)
  style/                   palette for the HTML report
scratch/                   quick trials (not on GitHub)
```

## Raw data: not in this repository

The raw crash data are not stored here. The 58 county files total about 974 MiB (Los Angeles alone is 290 MiB, over GitHub's 100 MiB limit), the TIMS terms ask for attribution and do not address reposting, and the records describe real people. Anyone who wants to reproduce the project downloads the data themselves using the guide below, then runs the check script.

## Download guide

**Source:** Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center, University of California, Berkeley: https://tims.berkeley.edu. The underlying data are SWITRS crash reports compiled by the California Highway Patrol.

**Account:** TIMS needs a free account (approved instantly). Sign in before downloading.

**Tool:** SWITRS Query & Map.

**Settings for each county:**

| Setting | Value |
|---|---|
| Date | 09/01/2016 to 05/31/2025 (2025 is provisional and may change) |
| County | one county at a time, all 58 counties |
| City | All |
| State Route | leave blank |
| Day of Week (crash filter) | 1 Monday, 2 Tuesday, 3 Wednesday, 4 Thursday, 5 Friday |
| All other filters | none (TIMS includes only fatal and injury crashes; property-damage-only crashes are not available) |

**Tables to download for each county:** Crashes, Parties and Victims. TIMS names them `Crashes.csv`, `Parties.csv` and `Victims.csv`.

**How this project's files were made.** Claude downloaded `Crashes.csv`, `Parties.csv` and `Victims.csv` from TIMS for each of the 58 counties using the settings above (dates 09/01/2016 to 05/31/2025, Day of Week Monday to Friday, no other filters). Claude then merged each county's three files into one county file in the chat "Merging CSVs in R by case_id". The downloaded data cover crashes from September 1, 2016 to May 31, 2025; Claude made the merged county files November 30 – December 2, 2026 (Pacific time). TIMS keeps only the last 10 years of final data, so a later download may start after September 2016.

The merged files have this structure:

1. Start from the Parties table and attach each party's crash from the Crashes table by `CASE_ID` (one row per party).
2. Attach victims from the Victims table by `CASE_ID` + `PARTY_NUMBER`, keeping parties that have no victims (their victim columns are left blank). A party with several victims appears once per victim.
3. Keep each shared column once: the 80 crash columns, then 32 party columns, then 9 victim columns (121 columns in all). `CASE_ID`, `PARTY_NUMBER`, `ACCIDENT_YEAR`, `COUNTY` and `CITY` are not repeated.
4. Save as `<county>_merged_crashes_parties_victims.csv`, lower-case with underscores (for example `san_luis_obispo_merged_crashes_parties_victims.csv`), in `data/raw/`.

**To rebuild them yourself:** every county's downloads have the same three names, so rename each set as you save it (for example `alpine_Crashes.csv`, `alpine_Parties.csv`, `alpine_Victims.csv`) into `data/downloads/`, then run `Rscript scripts/00_merge_tims_county.R`. That script is the R version of the merge from the same chat (paths and output names adapted to this project; join logic unchanged). A round-trip test on Alpine, Sierra and Alameda reproduced the same rows, columns and values. One formatting difference: the Alameda file writes missing values as the text NA, while the other files leave them blank; read both as missing.

**Data dictionary:** TIMS SWITRS codebook, https://tims.berkeley.edu/help/crashdata/switrs-codebook.php

## Check the download

From the project folder, run:

```
Rscript scripts/00_check_raw_data.R
```

It reads the files in `data/raw/` without changing them (treating blank and NA as missing) and checks them against the totals used in this project:

| Check | Expected |
|---|---|
| County files | 58, one county each |
| Columns | 121, the same in every file |
| Rows | 2,684,376 |
| Duplicate `CASE_ID` + `PARTY_NUMBER` + `VICTIM_NUMBER` | 0 |
| Crash dates | 2016-09-01 to 2025-05-30 |

The script needs the R package `data.table`.

## Credit

Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center, University of California, Berkeley.
