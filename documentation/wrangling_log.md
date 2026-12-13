# Wrangling log

One row per step that changes rows or columns. Every step runs in a numbered script in `scripts/`.

Baseline: 58 raw files in data/raw, 2,684,376 rows, 121 columns (one row = one victim of one party in one crash). The raw files are never changed, renamed or deleted.

Before 2026-12-08, all work (profiling, the audit in data_audit.md, the proposal's correlation checks) was read-only and in memory; nothing was saved as processed data.

Scripts that read the processed data without changing it are not logged step by step. scripts/15_paper_outputs.R (added 2026-12-11) is one of them: it reads data/processed, output/tables, the model fits, the codebook and this log, and writes only the paper's numbers, tables and figure copies to paper-project/replication/output and report/static (tables/ and figures/; added 2026-12-12). No row, column or value in data/processed changes. The 2026-12-12 edits to scripts/06_explore.R and scripts/08_figures.R changed only two figure captions (Figure 7's note about the HTML version and Figure 3's "(Figure 5)"), not the data. On 2026-12-13 the titles of five figures were changed to match the interactive page (scripts/08_figures.R for Figures 2, 3 and 5, scripts/10_model_regression.R for Figure 8, scripts/12_model_classification.R for Figure 9); only the title text changed, not the data. Later on 2026-12-12 script 15 also began writing output/tables/key_variables.csv and output/tables/cleaning_steps.csv, the rows of the paper's Tables 1 and 2 saved as CSV so the HTML page can show the same tables; these are copies of table rows, not changes to the data.

scripts/16_export_page_data.R (added 2026-12-12) also reads the processed data without changing it. It writes the summaries the HTML page (docs/index.html) needs, and each run adds a "Run of scripts/16_export_page_data.R" block below. The 2026-12-12 blocks differ only in the page sections added as the page was built (Tables 1 and 2 at 17:49 and 17:53, Tables 4 to 7 as step P10 at 18:01, Figures 8 and 9 as step P11 in the next block); the last block describes the current page data.

The steps below follow the decisions in documentation/cleaning_plan.md (step numbers match the plan). Outputs are in data/processed (not posted): drivers.rds, county_month.rds, county.rds.


### Run of scripts/03_clean_data.R on 2026-12-08 14:32 PST (R 4.3.3)

*Superseded by the next run below, which repeats steps 1-21 with the same results and adds step 22 (approved 2026-12-08). The processed files now come from that run.*

Raw files unchanged (checksums match). Steps 1-15 and 20-21 count rows of the driver table; steps 16-17 and 19 count rows of the county-month table; step 18 counts rows of the county table (0 rows before = new table).

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 1 | Read all 58 county files, keeping every column except the 12 privacy columns (121 -> 109 columns). Not read: OFFICER_ID, LATITUDE, LONGITUDE, POINT_X, POINT_Y, PRIMARY_RD, SECONDARY_RD, BEAT_NUMBER, REPORTING_DISTRICT, RACE, PARTY_SOBRIETY, PARTY_DRUG_PHYSICAL. | Decision 1B: CLAUDE.md privacy rule. | 2,684,376 | 2,684,376 | scripts/03_clean_data.R |
| 2 | Read every column as text; the text NA (Alameda only) set to blank. 2,547,034 cells changed from NA to blank in 39 columns (0 in the 13 analysis columns, as planned). | Decision 2A: types are set on purpose in step 11, and Alameda's NA means blank. | 2,684,376 | 2,684,376 | scripts/03_clean_data.R |
| 3 | Trimmed spaces at the start or end of values in all kept columns. 8,158,012 values trimmed: COLLISION_TIME 169,133 (as planned); other columns: PRIMARY_RAMP 2,565,931; SECONDARY_RAMP 2,548,725; OAF_VIOL_CAT 2,414,436; ROUTE_SUFFIX 186,951; CHP_VEHTYPE_AT_FAULT 130,093; POSTMILE_PREFIX 120,418; PCF_VIOL_CATEGORY 12,688; VEHICLE_MAKE 9,522; PCF_CODE_OF_VIOL 56; PED_ACTION 21; VICTIM_SAFETY_EQUIP_2 19; VICTIM_SAFETY_EQUIP_1 7; MOVE_PRE_ACC 6; VICTIM_EJECTED 6. | Decision 3A: a space carries no meaning. | 2,684,376 | 2,684,376 | scripts/03_clean_data.R |
| 4 | Kept one row per CASE_ID + PARTY_NUMBER, then only drivers (PARTY_TYPE 1). Removed 339,955 repeated rows of the same party (no party lost) and 244,571 non-driver parties. Victim columns on each driver row are those of the party's first row in the file. | Decision 4A: the proposal's definition of a driver; stops a driver counting once per victim. | 2,684,376 | 2,099,850 | scripts/03_clean_data.R |
| 5 | Parties with PARTY_TYPE '-' (not stated) treated as non-drivers. 1,014 parties; already removed within step 4's non-driver count, so 0 more rows here. | Decision 5A: the proposal defines a driver as PARTY_TYPE 1; report as a limitation. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 6 | PARTY_AGE 998 (unknown) set to missing; rows kept. 108,840 values set to missing. | Decision 6A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 7 | Ages under 15 or over 100 kept as recorded. 2,651 values left unchanged (0 changes). | Decision 7C (they fall in age group Other, outside the teen share). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 8 | COLLISION_TIME padded to 4 digits; unknown times (2500-2559) set to missing; rows kept. 144,265 values padded; 2,887 set to missing. | Decision 8A + 8C. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 9 | LIGHTING '-' (not stated) set to missing; rows kept. 5,766 values set to missing. | Decision 9A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 10 | Blank PARTY_COUNT left missing (no fill); rows kept. 2 values stay missing. | Decision 10A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 11 | Set types and codebook labels on the analysis columns (date, whole numbers, labelled factors, TRUE/FALSE, county in title case). 0 values failed to convert; the other 96 columns stay as text with their original names. | Decision 11A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 12 | Renamed the 13 analysis columns to short lowercase names. CASE_ID -> crash_id; PARTY_NUMBER -> party_id; COLLISION_DATE -> crash_date; COLLISION_TIME -> crash_time_hhmm; ACCIDENT_YEAR -> year; DAY_OF_WEEK -> weekday; COUNTY -> county; COLLISION_SEVERITY -> severity; PARTY_COUNT -> n_parties; LIGHTING -> lighting; PARTY_TYPE -> party_type; PARTY_AGE -> age; AT_FAULT -> at_fault | Decision 12A; each rename recorded in codebook.md. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 13 | Added school_month, school_year, period, law_on and month; rows kept. Before 598,894; After 482,447; Between 466,006; Not school month 552,503. | Decision 13A (proposal definitions). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 14 | Added age_group and teen; rows kept. 16-18 71,817; 25-64 1,410,150; Other 509,043 (includes the 2,651 implausible ages); Unknown 108,840. | Decision 14A (proposal definition). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 15 | Added hour (0-23) and window (Morning 6:00-8:59, Afternoon 15:00-18:59, Other; missing when time unknown); rows kept. 2,887 drivers with no hour. In scope, morning: Before 3,369 teens of 79,852; After 2,455 teens of 59,451. | Decision 15A (proposal windows). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 16 | Built the county-month table: drivers aged 16-18 or 25-64, teen drivers and teen share for morning, afternoon and all day. New table, 3,132 rows (58 counties x 54 school months); 527 morning shares missing (no drivers). Driver table unchanged at 2,099,850 rows. | Decision 16A (planned step 4). | 0 | 3,132 | scripts/03_clean_data.R |
| 17 | Added baseline_share (average of the county's before-period morning shares for that calendar month) and below_baseline (1 = after-period morning share below it, ties 0). 1,055 labelled rows (681 yes, 374 no) in 55 counties; 246 after-period rows with a share but no baseline above 0 kept with the target missing. | Decision 17A + 17C. | 3,132 | 3,132 | scripts/03_clean_data.R |
| 18 | Built the county table: county_size = before-period school-month weekday crashes per weekday. 58 rows; divisor 555 weekdays. | Decision 18A (divisor corrected from 585 to 555). | 0 | 58 | scripts/03_clean_data.R |
| 19 | Exact counts kept in the processed tables (never posted); '<5' or grouping to be applied only in published output. 2,230 county-months have fewer than 5 morning teen drivers. | Decision 19A (CLAUDE.md privacy rule). | 3,132 | 3,132 | scripts/03_clean_data.R |
| 20 | Audit problems in the 96 non-analysis columns left as read (not fixed). They remain documented in documentation/data_audit.md. | Decision 20A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 21 | Final check: all counts reproduce. 2,099,850 drivers; 598,894 Before; 482,447 After; 58 counties; 2,605 county-months; 1,055 labelled (681 yes, 374 no). | Decision 21A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |

### Run of scripts/03_clean_data.R on 2026-12-08 14:55 PST (R 4.3.3)

Raw files unchanged (checksums match). Steps 1-15 and 20-22 count rows of the driver table; steps 16-17 and 19 count rows of the county-month table; step 18 counts rows of the county table (0 rows before = new table).

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 1 | Read all 58 county files, keeping every column except the 12 privacy columns (121 -> 109 columns). Not read: OFFICER_ID, LATITUDE, LONGITUDE, POINT_X, POINT_Y, PRIMARY_RD, SECONDARY_RD, BEAT_NUMBER, REPORTING_DISTRICT, RACE, PARTY_SOBRIETY, PARTY_DRUG_PHYSICAL. | Decision 1B: CLAUDE.md privacy rule. | 2,684,376 | 2,684,376 | scripts/03_clean_data.R |
| 2 | Read every column as text; the text NA (Alameda only) set to blank. 2,547,034 cells changed from NA to blank in 39 columns (0 in the 13 analysis columns, as planned). | Decision 2A: types are set on purpose in step 11, and Alameda's NA means blank. | 2,684,376 | 2,684,376 | scripts/03_clean_data.R |
| 3 | Trimmed spaces at the start or end of values in all kept columns. 8,158,012 values trimmed: COLLISION_TIME 169,133 (as planned); other columns: PRIMARY_RAMP 2,565,931; SECONDARY_RAMP 2,548,725; OAF_VIOL_CAT 2,414,436; ROUTE_SUFFIX 186,951; CHP_VEHTYPE_AT_FAULT 130,093; POSTMILE_PREFIX 120,418; PCF_VIOL_CATEGORY 12,688; VEHICLE_MAKE 9,522; PCF_CODE_OF_VIOL 56; PED_ACTION 21; VICTIM_SAFETY_EQUIP_2 19; VICTIM_SAFETY_EQUIP_1 7; MOVE_PRE_ACC 6; VICTIM_EJECTED 6. | Decision 3A: a space carries no meaning. | 2,684,376 | 2,684,376 | scripts/03_clean_data.R |
| 4 | Kept one row per CASE_ID + PARTY_NUMBER, then only drivers (PARTY_TYPE 1). Removed 339,955 repeated rows of the same party (no party lost) and 244,571 non-driver parties. Victim columns on each driver row are those of the party's first row in the file. | Decision 4A: the proposal's definition of a driver; stops a driver counting once per victim. | 2,684,376 | 2,099,850 | scripts/03_clean_data.R |
| 5 | Parties with PARTY_TYPE '-' (not stated) treated as non-drivers. 1,014 parties; already removed within step 4's non-driver count, so 0 more rows here. | Decision 5A: the proposal defines a driver as PARTY_TYPE 1; report as a limitation. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 6 | PARTY_AGE 998 (unknown) set to missing; rows kept. 108,840 values set to missing. | Decision 6A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 7 | Ages under 15 or over 100 kept as recorded. 2,651 values left unchanged (0 changes). | Decision 7C (they fall in age group Other, outside the teen share). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 8 | COLLISION_TIME padded to 4 digits; unknown times (2500-2559) set to missing; rows kept. 144,265 values padded; 2,887 set to missing. | Decision 8A + 8C. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 9 | LIGHTING '-' (not stated) set to missing; rows kept. 5,766 values set to missing. | Decision 9A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 10 | Blank PARTY_COUNT left missing (no fill); rows kept. 2 values stay missing. | Decision 10A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 11 | Set types and codebook labels on the analysis columns (date, whole numbers, labelled factors, TRUE/FALSE, county in title case). 0 values failed to convert; the other 96 columns stay as text with their original names. | Decision 11A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 12 | Renamed the 13 analysis columns to short lowercase names. CASE_ID -> crash_id; PARTY_NUMBER -> party_id; COLLISION_DATE -> crash_date; COLLISION_TIME -> crash_time_hhmm; ACCIDENT_YEAR -> year; DAY_OF_WEEK -> weekday; COUNTY -> county; COLLISION_SEVERITY -> severity; PARTY_COUNT -> n_parties; LIGHTING -> lighting; PARTY_TYPE -> party_type; PARTY_AGE -> age; AT_FAULT -> at_fault | Decision 12A; each rename recorded in codebook.md. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 13 | Added school_month, school_year, period, law_on and month; rows kept. Before 598,894; After 482,447; Between 466,006; Not school month 552,503. | Decision 13A (proposal definitions). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 14 | Added age_group and teen; rows kept. 16-18 71,817; 25-64 1,410,150; Other 509,043 (includes the 2,651 implausible ages); Unknown 108,840. | Decision 14A (proposal definition). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 15 | Added hour (0-23) and window (Morning 6:00-8:59, Afternoon 15:00-18:59, Other; missing when time unknown); rows kept. 2,887 drivers with no hour. In scope, morning: Before 3,369 teens of 79,852; After 2,455 teens of 59,451. | Decision 15A (proposal windows). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 16 | Built the county-month table: drivers aged 16-18 or 25-64, teen drivers and teen share for morning, afternoon and all day. New table, 3,132 rows (58 counties x 54 school months); 527 morning shares missing (no drivers). Driver table unchanged at 2,099,850 rows. | Decision 16A (planned step 4). | 0 | 3,132 | scripts/03_clean_data.R |
| 17 | Added baseline_share (average of the county's before-period morning shares for that calendar month) and below_baseline (1 = after-period morning share below it, ties 0). 1,055 labelled rows (681 yes, 374 no) in 55 counties; 246 after-period rows with a share but no baseline above 0 kept with the target missing. | Decision 17A + 17C. | 3,132 | 3,132 | scripts/03_clean_data.R |
| 18 | Built the county table: county_size = before-period school-month weekday crashes per weekday. 58 rows; divisor 555 weekdays. | Decision 18A (divisor corrected from 585 to 555). | 0 | 58 | scripts/03_clean_data.R |
| 19 | Exact counts kept in the processed tables (never posted); '<5' or grouping to be applied only in published output. 2,230 county-months have fewer than 5 morning teen drivers. | Decision 19A (CLAUDE.md privacy rule). | 3,132 | 3,132 | scripts/03_clean_data.R |
| 20 | Audit problems in the 96 non-analysis columns left as read (not fixed). They remain documented in documentation/data_audit.md. | Decision 20A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 21 | Final check: all counts reproduce. 2,099,850 drivers; 598,894 Before; 482,447 After; 58 counties; 2,605 county-months; 1,055 labelled (681 yes, 374 no). | Decision 21A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 22 | Dropped 14 raw columns whose values fall outside the codebook (driver table 118 -> 104 columns). PRIMARY_RAMP, SECONDARY_RAMP, OAF_VIOL_CAT, SIDE_OF_HWY, INTERSECTION, COUNT_PED_INJURED, COUNT_PED_KILLED, VICTIM_SAFETY_EQUIP_2, ROAD_SURFACE, VICTIM_EJECTED, VICTIM_SAFETY_EQUIP_1, CONTROL_DEVICE, PCF_CODE_OF_VIOL, MOVE_PRE_ACC | Approved by Katie 2026-12-08: none is used by the proposal, and they failed scripts/05_validate.R. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |

### Run of scripts/09_model_variables.R on 2026-12-09 13:32 PST (R 4.3.3)

*Superseded by the next run of scripts/09_model_variables.R (2026-12-09), which repeats steps 23-26 and adds steps 27-31.*

New file data/processed/model_variables.rds (keys county, school_year, month; same 3,132 rows as county_month.rds). No existing processed file changed; no rows dropped.

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 23 | Added baseline_share_loyo: mean of the county's before-period morning teen shares for the same calendar month, leaving out the row's own school year. Equal to baseline_share on every after-period row. 1,263 before-period rows with a share have it (of 1,304). | Katie 2026-12-09 (model_plan.md): the full baseline contains a before-period row's own outcome; leave one year out. | 3,132 | 3,132 | scripts/09_model_variables.R |
| 24 | Added size_group from county_size (before-period crashes per school-month weekday): Under 1, 1-10, Over 10 (1 and 10 go to the higher group). Counties: Under 1 19; 1-10 26; Over 10 13. | Katie 2026-12-09 (model_plan.md): predictor for both models. | 3,132 | 3,132 | scripts/09_model_variables.R |
| 25 | Added bp_share_afternoon: the county's mean before-period afternoon teen share over its before-period school months (months with no afternoon drivers left out). 58 counties have it; 0 have none. | Katie 2026-12-09 (model_plan.md): predictor for both models, known before the outcome. | 3,132 | 3,132 | scripts/09_model_variables.R |
| 26 | Added bp_party_count: mean over the county's before-period school months of the monthly mean parties per crash (school-month drivers, all hours and ages). 58 counties have it; 0 have none. | Katie 2026-12-09 (model_plan.md): predictor for model (b), known before the outcome. | 3,132 | 3,132 | scripts/09_model_variables.R |

### Run of scripts/09_model_variables.R on 2026-12-09 13:51 PST (R 4.3.3)

Steps 23-27 count rows of the new file data/processed/model_variables.rds (keys county, school_year, month; same 3,132 rows as county_month.rds). Steps 28-31 count rows of the new file data/processed/model_county_year.rds (0 rows before = new table). No existing processed file changed; no rows dropped.

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 23 | Added baseline_share_loyo: mean of the county's before-period morning teen shares for the same calendar month, leaving out the row's own school year. Equal to baseline_share on every after-period row. 1,263 before-period rows with a share have it (of 1,304). | Katie 2026-12-09 (model_plan.md): the full baseline contains a before-period row's own outcome; leave one year out. | 3,132 | 3,132 | scripts/09_model_variables.R |
| 24 | Added size_group from county_size (before-period crashes per school-month weekday): Under 1, 1-10, Over 10 (1 and 10 go to the higher group). Counties: Under 1 19; 1-10 26; Over 10 13. | Katie 2026-12-09 (model_plan.md): predictor for both models. | 3,132 | 3,132 | scripts/09_model_variables.R |
| 25 | Added bp_share_afternoon: the county's mean before-period afternoon teen share over its before-period school months (months with no afternoon drivers left out). 58 counties have it; 0 have none. | Katie 2026-12-09 (model_plan.md): predictor for both models, known before the outcome. | 3,132 | 3,132 | scripts/09_model_variables.R |
| 26 | Added bp_party_count: mean over the county's before-period school months of the monthly mean parties per crash (school-month drivers, all hours and ages). 58 counties have it; 0 have none. | Katie 2026-12-09 (model_plan.md): predictor for model (b), known before the outcome. | 3,132 | 3,132 | scripts/09_model_variables.R |
| 27 | Pooled the 19 counties with size_group Under 1 (Alpine, Amador, Calaveras, Colusa, Del Norte, Glenn, Inyo, Lake, Lassen, Mariposa, Modoc, Mono, Plumas, San Benito, Sierra, Siskiyou, Tehama, Trinity, Tuolumne) into one unit, 'Small counties (19)'; the other 39 counties stay separate (40 units). No rows dropped; county-month rows only relabelled for steps 28-31. | Katie 2026-12-09: pool the smallest counties by a before-period rule so the grouping is known on 1 July 2022. | 3,132 | 3,132 | scripts/09_model_variables.R |
| 28 | Built the county-school-year table: one row per unit x school year (40 units x 6 school years = 240 rows), summing the county-month morning counts; teen_share_morning = 100 x teen / drivers over the school year. Every row has morning drivers (fewest 17). | Katie 2026-12-09: one row per county-school-year instead of per county-month, to reduce chance noise in small counts. | 0 | 240 | scripts/09_model_variables.R |
| 29 | Added baseline_share_year: the unit's before-period morning teen share pooled over the before-period school years other than the row's own (two years for before-period rows, all three for after-period rows). | Katie 2026-12-09: leave one year out, so a training row's baseline never contains its own outcome. | 240 | 240 | scripts/09_model_variables.R |
| 30 | Added size_group (the unit's group; the pooled unit is Under 1), bp_share_afternoon (the unit's before-period afternoon teen share pooled over all before-period school months) and bp_party_count (mean parties per crash over the unit's before-period school-month drivers, all hours and ages). | Katie 2026-12-09 (model_plan.md): the chosen predictors, rebuilt for the county-school-year unit. | 240 | 240 | scripts/09_model_variables.R |
| 31 | Added below_baseline_year: after-period rows 1 if the morning teen share is below baseline_share_year, else 0 (ties 0); missing on before-period rows. 77 yes, 43 no. | Katie 2026-12-09: yes-or-no target for model (b) on the county-school-year unit. | 240 | 240 | scripts/09_model_variables.R |

### Run of scripts/03_clean_data.R on 2026-12-09 15:16 PST (R 4.6.1)

Raw files unchanged (checksums match). Steps 1-15 and 20-22 count rows of the driver table; steps 16-17 and 19 count rows of the county-month table; step 18 counts rows of the county table (0 rows before = new table).

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|
| 1 | Read all 58 county files, keeping every column except the 12 privacy columns (121 -> 109 columns). Not read: OFFICER_ID, LATITUDE, LONGITUDE, POINT_X, POINT_Y, PRIMARY_RD, SECONDARY_RD, BEAT_NUMBER, REPORTING_DISTRICT, RACE, PARTY_SOBRIETY, PARTY_DRUG_PHYSICAL. | Decision 1B: CLAUDE.md privacy rule. | 2,684,376 | 2,684,376 | scripts/03_clean_data.R |
| 2 | Read every column as text; the text NA (Alameda only) set to blank. 2,547,034 cells changed from NA to blank in 39 columns (0 in the 13 analysis columns, as planned). | Decision 2A: types are set on purpose in step 11, and Alameda's NA means blank. | 2,684,376 | 2,684,376 | scripts/03_clean_data.R |
| 3 | Trimmed spaces at the start or end of values in all kept columns. 8,158,012 values trimmed: COLLISION_TIME 169,133 (as planned); other columns: PRIMARY_RAMP 2,565,931; SECONDARY_RAMP 2,548,725; OAF_VIOL_CAT 2,414,436; ROUTE_SUFFIX 186,951; CHP_VEHTYPE_AT_FAULT 130,093; POSTMILE_PREFIX 120,418; PCF_VIOL_CATEGORY 12,688; VEHICLE_MAKE 9,522; PCF_CODE_OF_VIOL 56; PED_ACTION 21; VICTIM_SAFETY_EQUIP_2 19; VICTIM_SAFETY_EQUIP_1 7; MOVE_PRE_ACC 6; VICTIM_EJECTED 6. | Decision 3A: a space carries no meaning. | 2,684,376 | 2,684,376 | scripts/03_clean_data.R |
| 4 | Kept one row per CASE_ID + PARTY_NUMBER, then only drivers (PARTY_TYPE 1). Removed 339,955 repeated rows of the same party (no party lost) and 244,571 non-driver parties. Victim columns on each driver row are those of the party's first row in the file. | Decision 4A: the proposal's definition of a driver; stops a driver counting once per victim. | 2,684,376 | 2,099,850 | scripts/03_clean_data.R |
| 5 | Parties with PARTY_TYPE '-' (not stated) treated as non-drivers. 1,014 parties; already removed within step 4's non-driver count, so 0 more rows here. | Decision 5A: the proposal defines a driver as PARTY_TYPE 1; report as a limitation. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 6 | PARTY_AGE 998 (unknown) set to missing; rows kept. 108,840 values set to missing. | Decision 6A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 7 | Ages under 15 or over 100 kept as recorded. 2,651 values left unchanged (0 changes). | Decision 7C (they fall in age group Other, outside the teen share). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 8 | COLLISION_TIME padded to 4 digits; unknown times (2500-2559) set to missing; rows kept. 144,265 values padded; 2,887 set to missing. | Decision 8A + 8C. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 9 | LIGHTING '-' (not stated) set to missing; rows kept. 5,766 values set to missing. | Decision 9A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 10 | Blank PARTY_COUNT left missing (no fill); rows kept. 2 values stay missing. | Decision 10A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 11 | Set types and codebook labels on the analysis columns (date, whole numbers, labelled factors, TRUE/FALSE, county in title case). 0 values failed to convert; the other 96 columns stay as text with their original names. | Decision 11A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 12 | Renamed the 13 analysis columns to short lowercase names. CASE_ID -> crash_id; PARTY_NUMBER -> party_id; COLLISION_DATE -> crash_date; COLLISION_TIME -> crash_time_hhmm; ACCIDENT_YEAR -> year; DAY_OF_WEEK -> weekday; COUNTY -> county; COLLISION_SEVERITY -> severity; PARTY_COUNT -> n_parties; LIGHTING -> lighting; PARTY_TYPE -> party_type; PARTY_AGE -> age; AT_FAULT -> at_fault | Decision 12A; each rename recorded in codebook.md. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 13 | Added school_month, school_year, period, law_on and month; rows kept. Before 598,894; After 482,447; Between 466,006; Not school month 552,503. | Decision 13A (proposal definitions). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 14 | Added age_group and teen; rows kept. 16-18 71,817; 25-64 1,410,150; Other 509,043 (includes the 2,651 implausible ages); Unknown 108,840. | Decision 14A (proposal definition). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 15 | Added hour (0-23) and window (Morning 6:00-8:59, Afternoon 15:00-18:59, Other; missing when time unknown); rows kept. 2,887 drivers with no hour. In scope, morning: Before 3,369 teens of 79,852; After 2,455 teens of 59,451. | Decision 15A (proposal windows). | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 16 | Built the county-month table: drivers aged 16-18 or 25-64, teen drivers and teen share for morning, afternoon and all day. New table, 3,132 rows (58 counties x 54 school months); 527 morning shares missing (no drivers). Driver table unchanged at 2,099,850 rows. | Decision 16A (planned step 4). | 0 | 3,132 | scripts/03_clean_data.R |
| 17 | Added baseline_share (average of the county's before-period morning shares for that calendar month) and below_baseline (1 = after-period morning share below it, ties 0). 1,055 labelled rows (681 yes, 374 no) in 55 counties; 246 after-period rows with a share but no baseline above 0 kept with the target missing. | Decision 17A + 17C. | 3,132 | 3,132 | scripts/03_clean_data.R |
| 18 | Built the county table: county_size = before-period school-month weekday crashes per weekday. 58 rows; divisor 555 weekdays. | Decision 18A (divisor corrected from 585 to 555). | 0 | 58 | scripts/03_clean_data.R |
| 19 | Exact counts kept in the processed tables (never posted); '<5' or grouping to be applied only in published output. 2,230 county-months have fewer than 5 morning teen drivers. | Decision 19A (CLAUDE.md privacy rule). | 3,132 | 3,132 | scripts/03_clean_data.R |
| 20 | Audit problems in the 96 non-analysis columns left as read (not fixed). They remain documented in documentation/data_audit.md. | Decision 20A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 21 | Final check: all counts reproduce. 2,099,850 drivers; 598,894 Before; 482,447 After; 58 counties; 2,605 county-months; 1,055 labelled (681 yes, 374 no). | Decision 21A. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |
| 22 | Dropped 14 raw columns whose values fall outside the codebook (driver table 118 -> 104 columns). PRIMARY_RAMP, SECONDARY_RAMP, OAF_VIOL_CAT, SIDE_OF_HWY, INTERSECTION, COUNT_PED_INJURED, COUNT_PED_KILLED, VICTIM_SAFETY_EQUIP_2, ROAD_SURFACE, VICTIM_EJECTED, VICTIM_SAFETY_EQUIP_1, CONTROL_DEVICE, PCF_CODE_OF_VIOL, MOVE_PRE_ACC | Approved by Katie 2026-12-08: none is used by the proposal, and they failed scripts/05_validate.R. | 2,099,850 | 2,099,850 | scripts/03_clean_data.R |

### Run of scripts/16_export_page_data.R on 2026-12-12 16:46 PST (R 4.3.3)

Data for the HTML report page, saved as output/interactive/page_data.json. No file in data/ is changed. Rows in = rows of the processed table summarised.

| Step | What was summarised, grouped or rounded | Rows in | Records out |
|---|---|---|---|
| P1 | fig05: drivers summed by period: teen drivers and drivers (2 records). | 139,303 | 2 |
| P2 | fig16 and fig05 band: drivers summed by school year x month (54 records); per period the min, quartiles, median, max, mean and SD of the 54 monthly shares (2 records), **rounded to 3 decimals**. | 139,303 | 56 |
| P3 | fig09: drivers counted by period x age group (4 records); school-month weekdays 555 Before, 556 After. | 139,303 | 4 |
| P4 | fig11: teen drivers and drivers summed by severity group (codes 1-2 vs 3-4) x period (4 records). | 139,303 | 4 |
| P5 | fig13 and explorer: rows with crash hour 5-10 summed by period x hour x severity group (24 records); the page adds cells for the chosen window and severity. Smallest teen count 17. | 220,264 | 24 |
| P6 | fig15: teen drivers and drivers summed by county x period; the 19 counties with fewer than 5 teen drivers in either period are **combined into one group** (privacy rule), leaving 40 records. | 139,303 | 40 |
| P7 | heatmap: Pearson correlations of 35 county-month variables (pairwise complete rows, as in scripts/06_explore.R), **rounded to 3 decimals**, with the number of county-months behind each pair; no county-month values. | 3,132 | 2,450 |
| P8 | Nothing sampled: every view is under the page's limit of about 5,000 data points. Counts exact; shares computed on the page. | | |

### Run of scripts/16_export_page_data.R on 2026-12-12 16:55 PST (R 4.3.3)

Data for the HTML report page, saved as output/interactive/page_data.json and written into the marked data block of docs/index.html (with the palette and the report's numbers). No file in data/ is changed. Rows in = rows of the processed table summarised.

| Step | What was summarised, grouped or rounded | Rows in | Records out |
|---|---|---|---|
| P1 | fig05: drivers summed by period: teen drivers and drivers (2 records). | 139,303 | 2 |
| P2 | fig16 and fig05 band: drivers summed by school year x month (54 records); per period the min, quartiles, median, max, mean and SD of the 54 monthly shares (2 records), **rounded to 3 decimals**. | 139,303 | 56 |
| P3 | fig09: drivers counted by period x age group (4 records); school-month weekdays 555 Before, 556 After. | 139,303 | 4 |
| P4 | fig11: teen drivers and drivers summed by severity group (codes 1-2 vs 3-4) x period (4 records). | 139,303 | 4 |
| P5 | fig13 and explorer: rows with crash hour 5-10 summed by period x hour x severity group (24 records); the page adds cells for the chosen window and severity. Smallest teen count 17. | 220,264 | 24 |
| P6 | fig15: teen drivers and drivers summed by county x period; the 19 counties with fewer than 5 teen drivers in either period are **combined into one group** (privacy rule), leaving 40 records. | 139,303 | 40 |
| P7 | heatmap: Pearson correlations of 35 county-month variables (pairwise complete rows, as in scripts/06_explore.R), **rounded to 3 decimals**, with the number of county-months behind each pair; no county-month values. | 3,132 | 2,450 |
| P8 | Nothing sampled: every view is under the page's limit of about 5,000 data points. Counts exact; shares computed on the page. | | |

### Run of scripts/16_export_page_data.R on 2026-12-12 17:01 PST (R 4.3.3)

Data for the HTML report page, saved as output/interactive/page_data.json and written into the marked data block of docs/index.html (with the palette and the report's numbers). No file in data/ is changed. Rows in = rows of the processed table summarised.

| Step | What was summarised, grouped or rounded | Rows in | Records out |
|---|---|---|---|
| P1 | fig05: drivers summed by period: teen drivers and drivers (2 records). | 139,303 | 2 |
| P2 | fig16 and fig05 band: drivers summed by school year x month (54 records); per period the min, quartiles, median, max, mean and SD of the 54 monthly shares (2 records), **rounded to 3 decimals**. | 139,303 | 56 |
| P3 | fig09: drivers counted by period x age group (4 records); school-month weekdays 555 Before, 556 After. | 139,303 | 4 |
| P4 | fig11: teen drivers and drivers summed by severity group (codes 1-2 vs 3-4) x period (4 records). | 139,303 | 4 |
| P5 | fig13 and explorer: rows with crash hour 5-10 summed by period x hour x severity group (24 records); the page adds cells for the chosen window and severity. Smallest teen count 17. | 220,264 | 24 |
| P6 | fig15: teen drivers and drivers summed by county x period; the 19 counties with fewer than 5 teen drivers in either period are **combined into one group** (privacy rule), leaving 40 records. | 139,303 | 40 |
| P7 | heatmap: Pearson correlations of 35 county-month variables (pairwise complete rows, as in scripts/06_explore.R), **rounded to 3 decimals**, with the number of county-months behind each pair; no county-month values. | 3,132 | 2,450 |
| P8 | Nothing sampled: every view is under the page's limit of about 5,000 data points. Counts exact; shares computed on the page. | | |

### Run of scripts/16_export_page_data.R on 2026-12-12 17:08 PST (R 4.3.3)

Data for the HTML report page, saved as output/interactive/page_data.json and written into the marked data block of docs/index.html (with the palette and the report's numbers). No file in data/ is changed. Rows in = rows of the processed table summarised.

| Step | What was summarised, grouped or rounded | Rows in | Records out |
|---|---|---|---|
| P1 | fig05: drivers summed by period: teen drivers and drivers (2 records). | 139,303 | 2 |
| P2 | fig16 and fig05 band: drivers summed by school year x month (54 records); per period the min, quartiles, median, max, mean and SD of the 54 monthly shares (2 records), **rounded to 3 decimals**. | 139,303 | 56 |
| P3 | fig09: drivers counted by period x age group (4 records); school-month weekdays 555 Before, 556 After. | 139,303 | 4 |
| P4 | fig11: teen drivers and drivers summed by severity group (codes 1-2 vs 3-4) x period (4 records). | 139,303 | 4 |
| P5 | fig13 and explorer: rows with crash hour 5-10 summed by period x hour x severity group (24 records); the page adds cells for the chosen window and severity. Smallest teen count 17. | 220,264 | 24 |
| P6 | fig15: teen drivers and drivers summed by county x period; the 19 counties with fewer than 5 teen drivers in either period are **combined into one group** (privacy rule), leaving 40 records. | 139,303 | 40 |
| P7 | heatmap: Pearson correlations of 35 county-month variables (pairwise complete rows, as in scripts/06_explore.R), **rounded to 3 decimals**, with the number of county-months behind each pair; no county-month values. | 3,132 | 2,450 |
| P9 | explorer: teen drivers and drivers summed by county x period, with each county's size group (from model_variables.rds); counties with fewer than 5 teen drivers in either period are **combined within their size group** (privacy rule): 16 in Under 1, 3 in 1-10. 41 records. | 139,303 | 41 |
| P8 | Nothing sampled: every view is under the page's limit of about 5,000 data points. Counts exact; shares computed on the page. | | |

### Run of scripts/16_export_page_data.R on 2026-12-12 17:23 PST (R 4.3.3)

Data for the HTML report page, saved as output/interactive/page_data.json and written into the marked data block of docs/index.html (with the palette and the report's numbers). No file in data/ is changed. Rows in = rows of the processed table summarised.

| Step | What was summarised, grouped or rounded | Rows in | Records out |
|---|---|---|---|
| P1 | fig05: drivers summed by period: teen drivers and drivers (2 records). | 139,303 | 2 |
| P2 | fig16 and fig05 band: drivers summed by school year x month (54 records); per period the min, quartiles, median, max, mean and SD of the 54 monthly shares (2 records), **rounded to 3 decimals**. | 139,303 | 56 |
| P3 | fig09: drivers counted by period x age group (4 records); school-month weekdays 555 Before, 556 After. | 139,303 | 4 |
| P4 | fig11: teen drivers and drivers summed by severity group (codes 1-2 vs 3-4) x period (4 records). | 139,303 | 4 |
| P5 | fig13: rows with crash hour 5-10 summed by period x hour x severity group (24 records); the page adds up the cells it shows. Smallest teen count 17. | 220,264 | 24 |
| P6 | fig15: teen drivers and drivers summed by county x period; the 19 counties with fewer than 5 teen drivers in either period are **combined into one group** (privacy rule), leaving 40 records. | 139,303 | 40 |
| P7 | heatmap: Pearson correlations of 35 county-month variables (pairwise complete rows, as in scripts/06_explore.R), **rounded to 3 decimals**, with the number of county-months behind each pair; no county-month values. | 3,132 | 2,450 |
| P9 | explorer: drivers summed by place x crash severity x crash hour (5-10) x period (1,620 records) and by place x severity x 3-hour morning window x period (1,080 records). Places: all of California, the 3 county size groups (size_group from model_variables.rds) and 41 counties or groups, with counties under 5 teen drivers in a period (6:00-8:59) **combined within their size group**. Every teen-driver count under 5 is **published as missing and shown as <5** (939 hour cells, 281 window cells). | 220,264 | 2,700 |
| P8 | Nothing sampled: every view is under the page's limit of about 5,000 data points. Counts exact; shares computed on the page. | | |

### Run of scripts/16_export_page_data.R on 2026-12-12 17:49 PST (R 4.3.3)

Data for the HTML report page, saved as output/interactive/page_data.json and written into the marked data block of docs/index.html (with the palette and the report's numbers). No file in data/ is changed. Rows in = rows of the processed table summarised.

| Step | What was summarised, grouped or rounded | Rows in | Records out |
|---|---|---|---|
| P1 | fig05: drivers summed by period: teen drivers and drivers (2 records). | 139,303 | 2 |
| P2 | fig16 and fig05 band: drivers summed by school year x month (54 records); per period the min, quartiles, median, max, mean and SD of the 54 monthly shares (2 records), **rounded to 3 decimals**. | 139,303 | 56 |
| P3 | fig09: drivers counted by period x age group (4 records); school-month weekdays 555 Before, 556 After. | 139,303 | 4 |
| P4 | fig11: teen drivers and drivers summed by severity group (codes 1-2 vs 3-4) x period (4 records). | 139,303 | 4 |
| P5 | fig13: rows with crash hour 5-10 summed by period x hour x severity group (24 records); the page adds up the cells it shows. Smallest teen count 17. | 220,264 | 24 |
| P6 | fig15: teen drivers and drivers summed by county x period; the 19 counties with fewer than 5 teen drivers in either period are **combined into one group** (privacy rule), leaving 40 records. | 139,303 | 40 |
| P7 | heatmap: Pearson correlations of 35 county-month variables (pairwise complete rows, as in scripts/06_explore.R), **rounded to 3 decimals**, with the number of county-months behind each pair; no county-month values. | 3,132 | 2,450 |
| P9 | explorer: drivers summed by place x crash severity x crash hour (5-10) x period (1,620 records) and by place x severity x 3-hour morning window x period (1,080 records). Places: all of California, the 3 county size groups (size_group from model_variables.rds) and 41 counties or groups, with counties under 5 teen drivers in a period (6:00-8:59) **combined within their size group**. Every teen-driver count under 5 is **published as missing and shown as <5** (939 hour cells, 281 window cells). | 220,264 | 2,700 |
| P8 | Nothing sampled: every view is under the page's limit of about 5,000 data points. Counts exact; shares computed on the page. | | |

### Run of scripts/16_export_page_data.R on 2026-12-12 17:53 PST (R 4.3.3)

Data for the HTML report page, saved as output/interactive/page_data.json and written into the marked data block of docs/index.html (with the palette and the report's numbers). No file in data/ is changed. Rows in = rows of the processed table summarised.

| Step | What was summarised, grouped or rounded | Rows in | Records out |
|---|---|---|---|
| P1 | fig05: drivers summed by period: teen drivers and drivers (2 records). | 139,303 | 2 |
| P2 | fig16 and fig05 band: drivers summed by school year x month (54 records); per period the min, quartiles, median, max, mean and SD of the 54 monthly shares (2 records), **rounded to 3 decimals**. | 139,303 | 56 |
| P3 | fig09: drivers counted by period x age group (4 records); school-month weekdays 555 Before, 556 After. | 139,303 | 4 |
| P4 | fig11: teen drivers and drivers summed by severity group (codes 1-2 vs 3-4) x period (4 records). | 139,303 | 4 |
| P5 | fig13: rows with crash hour 5-10 summed by period x hour x severity group (24 records); the page adds up the cells it shows. Smallest teen count 17. | 220,264 | 24 |
| P6 | fig15: teen drivers and drivers summed by county x period; the 19 counties with fewer than 5 teen drivers in either period are **combined into one group** (privacy rule), leaving 40 records. | 139,303 | 40 |
| P7 | heatmap: Pearson correlations of 35 county-month variables (pairwise complete rows, as in scripts/06_explore.R), **rounded to 3 decimals**, with the number of county-months behind each pair; no county-month values. | 3,132 | 2,450 |
| P9 | explorer: drivers summed by place x crash severity x crash hour (5-10) x period (1,620 records) and by place x severity x 3-hour morning window x period (1,080 records). Places: all of California, the 3 county size groups (size_group from model_variables.rds) and 41 counties or groups, with counties under 5 teen drivers in a period (6:00-8:59) **combined within their size group**. Every teen-driver count under 5 is **published as missing and shown as <5** (939 hour cells, 281 window cells). | 220,264 | 2,700 |
| P8 | Nothing sampled: every view is under the page's limit of about 5,000 data points. Counts exact; shares computed on the page. | | |

### Run of scripts/16_export_page_data.R on 2026-12-12 18:01 PST (R 4.3.3)

Data for the HTML report page, saved as output/interactive/page_data.json and written into the marked data block of docs/index.html (with the palette and the report's numbers). No file in data/ is changed. Rows in = rows of the processed table summarised.

| Step | What was summarised, grouped or rounded | Rows in | Records out |
|---|---|---|---|
| P1 | fig05: drivers summed by period: teen drivers and drivers (2 records). | 139,303 | 2 |
| P2 | fig16 and fig05 band: drivers summed by school year x month (54 records); per period the min, quartiles, median, max, mean and SD of the 54 monthly shares (2 records), **rounded to 3 decimals**. | 139,303 | 56 |
| P3 | fig09: drivers counted by period x age group (4 records); school-month weekdays 555 Before, 556 After. | 139,303 | 4 |
| P4 | fig11: teen drivers and drivers summed by severity group (codes 1-2 vs 3-4) x period (4 records). | 139,303 | 4 |
| P5 | fig13: rows with crash hour 5-10 summed by period x hour x severity group (24 records); the page adds up the cells it shows. Smallest teen count 17. | 220,264 | 24 |
| P6 | fig15: teen drivers and drivers summed by county x period; the 19 counties with fewer than 5 teen drivers in either period are **combined into one group** (privacy rule), leaving 40 records. | 139,303 | 40 |
| P7 | heatmap: Pearson correlations of 35 county-month variables (pairwise complete rows, as in scripts/06_explore.R), **rounded to 3 decimals**, with the number of county-months behind each pair; no county-month values. | 3,132 | 2,450 |
| P9 | explorer: drivers summed by place x crash severity x crash hour (5-10) x period (1,620 records) and by place x severity x 3-hour morning window x period (1,080 records). Places: all of California, the 3 county size groups (size_group from model_variables.rds) and 41 counties or groups, with counties under 5 teen drivers in a period (6:00-8:59) **combined within their size group**. Every teen-driver count under 5 is **published as missing and shown as <5** (939 hour cells, 281 window cells). | 220,264 | 2,700 |
| P10 | tables 4-7: no new summaries. Model estimates, standard errors and p-values (5 + 6 terms), the 3 case predictions and the 2 x 2 classification counts are copied from output/tables (the files behind the PDF's Tables 4-7); the page **rounds** them as the PDF does: estimates and standard errors to 4 decimals, p-values to 3 (below 0.001 shown as <0.001), case shares and q to 2, probabilities to 3. | 240 + 120 model rows | 16 |
| P8 | Nothing sampled: every view is under the page's limit of about 5,000 data points. Counts exact; shares computed on the page. | | |

### Run of scripts/16_export_page_data.R on 2026-12-12 18:07 PST (R 4.3.3)

Data for the HTML report page, saved as output/interactive/page_data.json and written into the marked data block of docs/index.html (with the palette and the report's numbers). No file in data/ is changed. Rows in = rows of the processed table summarised.

| Step | What was summarised, grouped or rounded | Rows in | Records out |
|---|---|---|---|
| P1 | fig05: drivers summed by period: teen drivers and drivers (2 records). | 139,303 | 2 |
| P2 | fig16 and fig05 band: drivers summed by school year x month (54 records); per period the min, quartiles, median, max, mean and SD of the 54 monthly shares (2 records), **rounded to 3 decimals**. | 139,303 | 56 |
| P3 | fig09: drivers counted by period x age group (4 records); school-month weekdays 555 Before, 556 After. | 139,303 | 4 |
| P4 | fig11: teen drivers and drivers summed by severity group (codes 1-2 vs 3-4) x period (4 records). | 139,303 | 4 |
| P5 | fig13: rows with crash hour 5-10 summed by period x hour x severity group (24 records); the page adds up the cells it shows. Smallest teen count 17. | 220,264 | 24 |
| P6 | fig15: teen drivers and drivers summed by county x period; the 19 counties with fewer than 5 teen drivers in either period are **combined into one group** (privacy rule), leaving 40 records. | 139,303 | 40 |
| P7 | heatmap: Pearson correlations of 35 county-month variables (pairwise complete rows, as in scripts/06_explore.R), **rounded to 3 decimals**, with the number of county-months behind each pair; no county-month values. | 3,132 | 2,450 |
| P9 | explorer: drivers summed by place x crash severity x crash hour (5-10) x period (1,620 records) and by place x severity x 3-hour morning window x period (1,080 records). Places: all of California, the 3 county size groups (size_group from model_variables.rds) and 41 counties or groups, with counties under 5 teen drivers in a period (6:00-8:59) **combined within their size group**. Every teen-driver count under 5 is **published as missing and shown as <5** (939 hour cells, 281 window cells). | 220,264 | 2,700 |
| P10 | tables 4-7: no new summaries. Model estimates, standard errors and p-values (5 + 6 terms), the 3 case predictions and the 2 x 2 classification counts are copied from output/tables (the files behind the PDF's Tables 4-7); the page **rounds** them as the PDF does: estimates and standard errors to 4 decimals, p-values to 3 (below 0.001 shown as <0.001), case shares and q to 2, probabilities to 3. | 240 + 120 model rows | 16 |
| P11 | model_a and model_b (Figures 8 and 9): predictions computed from the published model coefficients applied to model_county_year.rds (no new fit; checked against the R-squared and classification counts). Only unnamed pairs are published: predicted and actual morning teen share **rounded to 2 decimals** (240 pairs) and below baseline (0/1) with predicted probability **rounded to 3 decimals** (120 pairs), **sorted** so no pair can be matched to a county or year. | 240 + 120 | 360 |
| P8 | Nothing sampled: every view is under the page's limit of about 5,000 data points. Counts exact; shares computed on the page. | | |
