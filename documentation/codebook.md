# Codebook

Source dictionary: TIMS SWITRS codebook, https://tims.berkeley.edu/help/crashdata/switrs-codebook.php
Definitions below are quoted from that page. UNDOCUMENTED means the codebook gives no definition.

## Raw variables used by the problem statements

| Variable | Table | Definition (quoted) | Values / notes |
|---|---|---|---|
| CASE_ID | Crash | "The unique identifier of the crash case (barcode beginning 2002; 19 digit code prior to 2002)." | Used only to build driver rows and join; never shown in outputs. |
| PARTY_NUMBER | Party | "A number that together with the case_id uniquely identifies a party in a crash." | "1 to 999" |
| VICTIM_NUMBER | Victim | "The unique identifier of the victim." | Blank for parties with no victims. |
| COLLISION_DATE | Crash | "The date when the crash occurred (YYYYMMDD)." | Stored as YYYY-MM-DD in the files. |
| COLLISION_TIME | Crash | "The time when the crash occurred in 24 hour military time. Unknown time is coded as 2500-2559." | "Data may appear with no leading zero(s)." |
| DAY_OF_WEEK | Crash | "The code for the day of the week when the crash occurred." | 1 Monday ... 7 Sunday; files hold 1-5 only. |
| COUNTY | Crash | UNDOCUMENTED (description blank in the codebook) | 58 values. |
| CNTY_CITY_LOC | Crash | "The city or unincorporated county where the crash occurred." | "Data may appear with no leading zero." |
| PARTY_TYPE | Party | "Involved party type." | "1 - Driver (including Hit and Run)", 2 Pedestrian, 3 Parked Vehicle, 4 Bicyclist, 5 Other, 6 Operator, "-" Not Stated |
| PARTY_AGE | Party | "The age of the party at the time of the crash." | "0 to 125+ (998=UNKNOWN)" |
| COLLISION_SEVERITY | Crash | "The worst injury suffered by any victim in the crash." | Files hold codes 1-4 only (no property-damage-only crashes, which TIMS does not include). |
| ACCIDENT_YEAR | Crash | "The year when the crash occurred." | 2016-2025. |
| PARTY_COUNT | Crash | "Number of parties involved in the crash. Note: a vehicle counts as one party regardless of the number of occupants." | "1 to N for each crash" |
| LIGHTING | Crash | "Lighting conditions at the crash location and the time of the crash." | A Daylight, B Dusk - Dawn, C Dark - Street Lights, D Dark - No Street Lights, E Dark - Street Lights Not Functioning, "-" Not Stated |
| AT_FAULT | Party | "Indicates whether the party was at fault in the crash." | Y Yes, N No |

## Processed data (made by scripts/03_clean_data.R, 2026-12-08)

Files in data/processed (not posted): `drivers.rds` (2,099,850 rows x 118 columns), `county_month.rds` (3,132 x 15), `county.rds` (58 x 3). Step numbers refer to documentation/cleaning_plan.md and the wrangling log.

### Renamed variables (driver table, step 12)

| New name | Original | Type and values after cleaning |
|---|---|---|
| crash_id | CASE_ID | Text. Internal key; never shown in outputs. |
| party_id | PARTY_NUMBER | Text. Internal key; never shown in outputs. |
| crash_date | COLLISION_DATE | Date. 2016-09-01 to 2025-05-30, weekdays only. |
| crash_time_hhmm | COLLISION_TIME | Text, 4 digits "HHMM" (short values padded, step 8). Missing for the 2,887 drivers coded 2500-2559 (unknown). |
| year | ACCIDENT_YEAR | Whole number. |
| weekday | DAY_OF_WEEK | Factor with codebook labels Monday-Friday (Saturday and Sunday levels kept but unused). |
| county | COUNTY | Factor, 58 counties in title case, e.g. "Los Angeles". UNDOCUMENTED in the codebook. |
| severity | COLLISION_SEVERITY | Ordered factor with codebook labels: Fatal injury > Suspected serious injury or severe injury > Suspected minor injury or visible injury > Possible injury or complaint of pain. |
| n_parties | PARTY_COUNT | Whole number. Missing for 2 drivers (one crash; step 10, not filled). |
| lighting | LIGHTING | Factor with codebook labels. Missing for 5,766 drivers coded "-" (not stated; step 9). |
| party_type | PARTY_TYPE | Factor, "Driver" for every row (only PARTY_TYPE 1 kept, step 4). |
| age | PARTY_AGE | Whole number. Missing for 108,840 drivers coded 998 (unknown; step 6). Ages under 15 (2,558) and over 100 (93) kept as recorded (step 7). |
| at_fault | AT_FAULT | TRUE (Y) / FALSE (N). |

The other 96 columns keep their original names and are text, with spaces trimmed and Alameda's "NA" text set to blank (steps 2-3); their audit problems are not fixed (step 20). **The 9 victim columns (VICTIM_NUMBER to VICTIM_EJECTED) on the driver table hold the values of the party's first row in the raw file only, so for a driver whose party had several victims they describe one of those victims, not all of them** (decision 1B, confirmed by Katie 2026-12-08).

### Derived variables: driver table

| Variable | Definition | Step |
|---|---|---|
| month | Calendar month of crash_date (1-12). | 13 |
| school_month | TRUE for Sept 1 - May 31 excluding Dec 18-31 (proposal definition). | 13 |
| school_year | "YYYY-YY"; a school year starts July 1 (e.g. "2016-17"). | 13 |
| period | Before (school months of 2016-17 to 2018-19), Between (2019-20 to 2021-22), After (2022-23 to 2024-25), Not school month. | 13 |
| law_on | TRUE for crash dates on or after 2022-07-01 (SB 328 in effect). | 13 |
| age_group | 16-18, 25-64, Other (any other recorded age, including under 15 and over 100), Unknown (age missing). | 14 |
| teen | TRUE for 16-18, FALSE for 25-64, missing otherwise. | 14 |
| hour | Hour of crash_time_hhmm (0-23); missing when time is unknown. | 15 |
| window | Morning (6:00-8:59), Afternoon (15:00-18:59), Other; missing when time is unknown. | 15 |

### County-month table (county_month.rds): one row per county x before/after school month (58 x 54 = 3,132)

| Variable | Definition | Step |
|---|---|---|
| county, period, school_year, month | Keys: county, Before/After, school year, calendar month (Sept-May). | 16 |
| n_drivers_morning, n_teen_morning | Drivers aged 16-18 or 25-64 in morning crashes; those aged 16-18. 0 when none. | 16 |
| teen_share_morning | 100 x n_teen_morning / n_drivers_morning; missing when n_drivers_morning is 0 (527 rows). | 16 |
| n_drivers_afternoon, n_teen_afternoon, teen_share_afternoon | Same for the afternoon window. | 16 |
| n_drivers_all_day, n_teen_all_day, teen_share_all_day | Same for all hours (includes drivers with unknown time). | 16 |
| baseline_share | Average of the county's before-period teen_share_morning values for that calendar month (months with no drivers left out). Missing if the county has no before-period share that month. | 17 |
| below_baseline | After-period rows only: 1 if teen_share_morning < baseline_share, 0 otherwise (ties 0); missing where the share is missing or baseline_share is missing or 0. 1,055 rows labelled (681 yes, 374 no) in 55 counties. | 17 |

Counts here are exact and the file is never posted. Published output must show any figure based on fewer than 5 teen drivers as "<5" or group counties (step 19; 2,230 county-months have fewer than 5 morning teen drivers).

### County table (county.rds)

| Variable | Definition | Step |
|---|---|---|
| county | 58 counties. | 18 |
| n_crashes_before | Distinct crashes (all crashes, not only those with a driver) on before-period school-month weekdays. | 18 |
| county_size | n_crashes_before / 555, the number of before-period school-month weekdays (3 school years x 185). The plan first said 585, which wrongly included Dec 18-31; corrected 2026-12-08. | 18 |
