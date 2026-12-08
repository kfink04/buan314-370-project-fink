# Wrangling log

One row per step that changes rows or columns. Every step runs in a numbered script in `scripts/`.

Baseline: 58 raw files in data/raw, 2,684,376 rows, 121 columns (one row = one victim of one party in one crash). The raw files are never changed, renamed or deleted.

Before 2026-12-08, all work (profiling, the audit in data_audit.md, the proposal's correlation checks) was read-only and in memory; nothing was saved as processed data.

The steps below follow the decisions in documentation/cleaning_plan.md (step numbers match the plan). Outputs are in data/processed (not posted): drivers.rds, county_month.rds, county.rds.


### Run of scripts/03_clean_data.R on 2026-12-08 14:32 PST (R 4.3.3)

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
