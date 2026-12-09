# Milestone 1 Proposal

Do later high school start times change teen drivers’ share of morning
crashes? Evidence from California’s SB 328

**Prepared by:** ______________________  
**Course:** Descriptive Analytics and Data Management (BUAN-314)  
**Date:** December 7, 2026  
**Word version:** `Milestone_1_Proposal.docx` (same content)

## 1. Problem statements

### Definitions (apply to all statements)

- School month and school year: weekdays from September 1 to May 31,
  excluding December 18–31.

- Before period: school years 2016–17 to 2018–19. After period: school
  years 2022–23 to 2024–25.

- Teen share: among drivers aged 16–18 or 25–64 in police-reported fatal
  and injury crashes in a given time window, the percentage aged 16–18.

- Driver: one row per CASE_ID + PARTY_NUMBER with PARTY_TYPE = 1 in the
  TIMS SWITRS data.

### Descriptive

For the California Legislature and legislatures in other states deciding
whether to keep, repeal, or adopt an 8:30 a.m. minimum high school start
time, did the teen share in 6–9 a.m. crashes (the percentage aged 16–18
among drivers aged 16–18 or 25–64 in police-reported fatal and injury
crashes) fall from the before period to the after period by more than
one standard deviation of the before-period monthly share? Each row is
one driver in one police-reported California fatal or injury crash on a
school-month weekday, and the answer gives lawmakers the change in
percentage points compared with the before-period monthly swing.

### Predictive (a): regression

As of July 1, 2022, using only before-period data, what would the teen
share in 6–9 a.m. crashes (in percent) have been in each California
county in each school year of the after period if SB 328 had not
passed? Each row is one county-school-year. The 19 counties with fewer
than one before-period crash per school-month weekday are pooled into one
unit, which gives 240 rows: 40 units over 6 school years. The gap between
actual and predicted shares gives the California Legislature and other
states’ legislatures, deciding whether to keep, repeal, or adopt an
8:30 a.m. minimum, the law’s estimated effect in percentage points.
*(Revised 2026-12-09: county-months replaced by county-school-years with
the smallest counties pooled; weighting removed to match CLAUDE.md’s
ordinary-least-squares rule.)*

### Predictive (b): classification

On December 7, 2026, when California’s 2027–28 legislative session
convenes, will a county’s teen share in 6–9 a.m. crashes (in percent) in
an after-period school year fall below that county’s before-period share
(yes/no)? The model predicts this from data that all come from the before
period of the same crash data: the county’s size group (crashes per
weekday), its before-period baseline share, its before-period afternoon
teen share, and its parties per crash. Each row is one county-school-year
from the after period, with the 19 smallest counties pooled as in (a).
That gives 120 rows: 40 units over 3 school years, 77 yes and 43 no. The
answer tells the California Legislature and other states’ legislatures,
deciding whether to keep, repeal, or adopt an 8:30 a.m. minimum, which
counties, by size and baseline share, are predicted to fall below their
baseline under the law. *(Revised 2026-12-09: county-months replaced by
county-school-years with the smallest counties pooled; month dropped as a
predictor; the test on unseen counties removed to match CLAUDE.md’s
“all rows, no split” rule.)*

### Prescriptive

Should the California Legislature keep or repeal its 8:30 a.m. minimum
high school start time, and should other states’ legislatures adopt one?
The objective is to minimize the statewide teen share in 6–9 a.m.
crashes (in percent) per school year. The constraints are that the teen
shares in 3–7 p.m. crashes and in all-day crashes must not rise from the
before period to the after period, where a rise counts only if its 95%
confidence interval excludes zero. Each row is one California
county-school year in the before or after period, with the law coded
from the crash date as on from July 1, 2022. The answer gives lawmakers
a keep, repeal, or adopt recommendation, the change in the statewide
morning teen share in percentage points with its 95% confidence
interval, and whether both constraints held.

### Limitations

- Zero-period classes and SB 328’s rural district exemption mean some
  students still drove at the old times, so estimates understate the
  law’s effect.

- The teen share measures teens’ part of morning crashes, not their risk
  per driver; changes in adult driving (for example, remote work
  after 2020) can move it.

- Property-damage-only crashes are not in the data; January–May 2025
  data are provisional.

- Predictive (a) is a back-test from July 1, 2022; predictive (b)
  predicts for counties the model has not seen.

## 2. Data

| **Item**            | **Detail**                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               |
|---------------------|--------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Source**          | Transportation Injury Mapping System (TIMS), UC Berkeley SafeTREC; SWITRS crash data compiled by the California Highway Patrol from law-enforcement crash reports.                                                                                                                                                                                                                                                                                                                                                       |
| **How obtained**    | Downloaded from the TIMS SWITRS Query & Map tool by Claude, one county at a time for all 58 counties: Crashes.csv, Parties.csv and Victims.csv for each, with dates 09/01/2016–05/31/2025 and the Day of Week filter set to Monday–Friday (no other filters). Claude then merged each county’s three files into one county file in the chat “Merging CSVs in R by case_id”; scripts/00_merge_tims_county.R reproduces that merge. The downloaded data cover crashes from September 1, 2016 to May 31, 2025; Claude made the merged county files November 30 – December 2, 2026 (Pacific time). |
| **What one row is** | One victim of one party in one crash (CASE_ID + PARTY_NUMBER + VICTIM_NUMBER, 0 duplicates). A party with no victims appears once with victim fields blank. Drivers are counted at one row per CASE_ID + PARTY_NUMBER.                                                                                                                                                                                                                                                                                                   |
| **Period covered**  | September 1, 2016 – May 30, 2025; weekdays only; fatal and injury crashes only (COLLISION_SEVERITY 1–4). January–May 2025 provisional.                                                                                                                                                                                                                                                                                                                                                                                   |
| **Rows × columns**  | 2,684,376 rows × 121 columns in 58 county files (about 1 GB).                                                                                                                                                                                                                                                                                                                                                                                                                                                            |
| **Analysis tables** | 2,099,850 drivers; 2,605 county-months for predictive (a); 1,055 county-months for predictive (b) (681 yes, 374 no). *Revised 2026-12-09: both models now use data/processed/model_county_year.rds, 240 county-school-years with the 19 smallest counties pooled; (b) uses its 120 after-period rows (77 yes, 43 no). Section 3 below still reports the county-month figures from Milestone 1.* |
| **Variable mix**    | Numeric: teen share, baseline share, county size, PARTY_AGE, COLLISION_TIME. Categorical: COUNTY, month, PARTY_TYPE, LIGHTING. Two-category: yes-or-no target, after-law indicator, AT_FAULT.                                                                                                                                                                                                                                                                                                                            |
| **Data dictionary** | TIMS SWITRS codebook: https://tims.berkeley.edu/help/crashdata/switrs-codebook.php                                                                                                                                                                                                                                                                                                                                                                                                                                       |

## 3. Correlation with the two targets

County-month table (3,132 county-months; 2,605 with a teen share; 1,055
with a yes-or-no label). Each correlation uses only rows where both
variables are present. Identifier columns and documented code columns
(DAY_OF_WEEK, COLLISION_SEVERITY, CNTY_CITY_LOC) are excluded.
Correlations describe association only, not cause.

| **Target**                | **Strongest correlate**      | **r** | **Rows** | **Check**                                                   |
|---------------------------|------------------------------|-------|----------|-------------------------------------------------------------|
| Numeric: teen share (%)   | Before-period baseline share | 0.43  | 2,563    | 0.42 without Los Angeles; Spearman 0.30                     |
| Yes-or-no: below baseline | Before-period baseline share | 0.22  | 1,055    | Partly built in: the label is defined against this baseline |
| Yes-or-no: below baseline | PARTY_COUNT (average)        | −0.18 | 1,055    | −0.17 without Los Angeles; Spearman −0.17                   |

Result: the numeric target shows a moderate correlation and the
yes-or-no target a weak one (about 0.2). The two targets correlate at
−0.52 with each other (1,055 rows), as expected since the label is built
from the share. The full column of correlations for each target, from
the 53-variable matrix, is in the appendix.

## 4. Data source scorecard

**Tally:** 8 pass, 3 concern, 0 fail. **Recommendation:** Go.

| Criterion | Score | Evidence | Resolution (for concerns) |
|---|---|---|---|
| **Access** | **Pass** | Downloaded from TIMS by Claude, county by county, for all 58 counties (Crashes.csv, Parties.csv and Victims.csv for each). TIMS accounts are free and approved instantly; no payment or permission step.<br>Risk: TIMS keeps only the last 10 years of final SWITRS data, so 2016–17 may drop off future downloads. Download dates recorded. | — |
| **License** | **Concern** | TIMS terms point to a license agreement that only asks for credit when work or datasets from TIMS are published. Academic use, commercial use and reposting are not addressed. | Email SafeTREC (tims_info@berkeley.edu) to confirm academic use and save the reply.<br>Do not repost raw files: the repository carries download steps and a loading script (Part 4).<br>Credit TIMS, SafeTREC, UC Berkeley as requested. |
| **Relevance** | **Pass** | Everything is in the crash files; no outside data needed.<br>Outcome and numeric target: teen share (percentage aged 16–18 among drivers aged 16–18 or 25–64) in 6–9 a.m. fatal and injury crashes, from PARTY_TYPE, PARTY_AGE, COLLISION_TIME, COLLISION_DATE, COUNTY.<br>Yes-or-no target: county-month teen share below its before-period same-month baseline (681 yes, 374 no).<br>Drivers: before-period baseline share, county size (crashes per weekday, before period), month, law indicator (from date). | — |
| **Granularity** | **Concern** | One row = one victim of one party in one crash (CASE_ID + PARTY_NUMBER + VICTIM_NUMBER: 0 duplicates). The statement’s unit is one driver in one crash; CASE_ID + PARTY_NUMBER repeats on 339,955 rows because parties with several victims appear several times. Finer than the unit, not a national total. | Keep one row per CASE_ID + PARTY_NUMBER before counting drivers, and state this step in the methods. This is a filter, not a merge. |
| **Size** | **Pass** | 2,684,376 rows × 121 columns in 58 county files (about 1 GB). 2,099,850 drivers; 2,605 county-months for predictive (a) across 58 counties; 1,055 county-months for predictive (b) across 55 counties. Loads in R on a laptop with data.table. | — |
| **Variable mix** | **Pass** | Numeric: teen share, baseline share, county size, PARTY_AGE, COLLISION_TIME.<br>Categorical: COUNTY, month, PARTY_TYPE, LIGHTING.<br>Two-category: the yes-or-no target, the after-law indicator, AT_FAULT. | — |
| **Correlation** | **Pass** | Numeric target vs. before-period baseline share: r = 0.43 (2,563 rows); 0.42 without Los Angeles; Spearman 0.30. A predictor known at the prediction moment.<br>Yes-or-no target vs. baseline share: r = 0.22 (1,055 rows). Part of this link is built in, because the label is defined against that baseline. Strongest other predictor: PARTY_COUNT, r = −0.18 (Spearman −0.17; −0.17 without Los Angeles).<br>Accepted as meeting “about 0.2”; the built-in link is noted in the write-up. | — |
| **Documentation** | **Pass** | TIMS SWITRS codebook defines the fields used (e.g., PARTY_NUMBER: “A number that together with the case_id uniquely identifies a party in a crash.”). COUNTY and CITY have blank definitions; CNTY_CITY_LOC is documented. | — |
| **Provenance** | **Pass** | Collected by law enforcement agencies, compiled in SWITRS by the California Highway Patrol, geocoded and distributed by UC Berkeley SafeTREC through TIMS. Claude merged each county’s Crashes, Parties and Victims files into one county file in the chat “Merging CSVs in R by case_id”; scripts/00_merge_tims_county.R reproduces that merge. | — |
| **Privacy and ethics** | **Concern** | No names or contact details. OFFICER_ID identifies the reporting officer; coordinates and street names (LATITUDE, LONGITUDE, POINT_X, POINT_Y, PRIMARY_RD, SECONDARY_RD) can locate a crash; victim age, sex, seating and injury add detail. The statements publish only county-month and statewide shares. Data obtained through TIMS’s own account system. | Drop at load: OFFICER_ID, LATITUDE, LONGITUDE, POINT_X, POINT_Y, PRIMARY_RD, SECONDARY_RD, BEAT_NUMBER, REPORTING_DISTRICT; also RACE, PARTY_SOBRIETY and PARTY_DRUG_PHYSICAL, which no statement uses.<br>Use CASE_ID and PARTY_NUMBER only in memory to build one row per driver; never show them in outputs.<br>Publish only aggregates (statewide, school-year or pooled-period results, model results); no individual crashes, crash-point maps or single county-month tables.<br>Show any figure based on fewer than 5 drivers aged 16–18 as “<5” (2,230 of 2,605 county-months fall under 5), or group small counties together.<br>Keep raw files private on my laptop, excluded from the repository.<br>Make no attempt to identify any driver, victim or officer. |
| **Room to grow** | **Pass** | The lever (SB 328 minimum start time) comes from the data itself: the law is coded on for crash dates from July 1, 2022, with no join. Missing and named: district bell times and rural-exemption status. | — |

### Recommendation: go

No criterion fails. The three concerns are about handling the data (the
license email, keeping one row per driver, dropping identifying
columns), and none needs new data. The statements use a teen share built
entirely from the crash files, so no population, licensed-driver or
rural/urban files are needed. The weakest point is the yes-or-no
target’s correlation, which is about 0.2 and partly built into how the
label is defined.

### Source quotes for license and provenance

**License —** https://tims.berkeley.edu/about.php

- “The terms of use of this site are outlined in the license agreement
  below.”

- “We also request that if you publish work or use the datasets obtained
  from TIMS on a website” credit “Transportation Injury Mapping System
  (TIMS), Safe Transportation Research and Education Center, University
  of California, Berkeley.”

**Provenance**

- https://tims.berkeley.edu/help/general/faqs.php: “TIMS primarily uses
  crash data from the Statewide Integrated Traffic Records System
  (SWITRS)”

- https://tims.berkeley.edu/about.php: “Further grants from OTS allowed
  SafeTREC to develop a geocoding methodology and apply it to SWITRS
  data statewide.”

## Appendix: correlations with each target

Columns of the 53-variable county-month correlation matrix for the two
targets. Variables are county-month averages of the crash, party or
victim column, shares of two-category columns (0/1), or the derived
measures listed first. Several columns are codes whose meaning the
codebook does not define (for example CHP_SHIFT, POPULATION, BEAT_TYPE);
their averages should not be interpreted. “n/a”: the after-law indicator
does not vary within post-law rows.

| **Variable (county-month average or share)**                         | **r with numeric target** | **Rows** | **r with yes-or-no target** | **Rows** |
|----------------------------------------------------------------------|---------------------------|----------|-----------------------------|----------|
| Before-period baseline teen share (same county, same calendar month) | 0.43                      | 2,563    | 0.22                        | 1,055    |
| County size: crashes per weekday, before period                      | −0.07                     | 2,605    | −0.11                       | 1,055    |
| Drivers aged 16–18 or 25–64 in morning crashes                       | −0.07                     | 2,605    | −0.11                       | 1,055    |
| All crashes per school-month weekday                                 | −0.07                     | 2,605    | −0.12                       | 1,055    |
| After-law indicator (0/1)                                            | −0.06                     | 2,605    | n/a                         | 1,055    |
| Month of the school year                                             | 0.03                      | 2,605    | −0.02                       | 1,055    |
| ACCIDENT_YEAR                                                        | −0.06                     | 2,605    | −0.01                       | 1,055    |
| COLLISION_TIME                                                       | −0.03                     | 2,605    | −0.05                       | 1,055    |
| CHP_SHIFT                                                            | −0.12                     | 2,605    | −0.16                       | 1,055    |
| POPULATION                                                           | 0.09                      | 2,605    | 0.16                        | 1,055    |
| SPECIAL_COND                                                         | 0.02                      | 2,605    | 0.02                        | 1,055    |
| BEAT_TYPE                                                            | 0.13                      | 2,605    | 0.16                        | 1,055    |
| CHP_BEAT_CLASS                                                       | 0.12                      | 2,605    | 0.14                        | 1,055    |
| DISTANCE                                                             | 0.03                      | 2,605    | 0.11                        | 1,055    |
| CALTRANS_DISTRICT                                                    | −0.05                     | 1,881    | −0.06                       | 755      |
| STATE_ROUTE                                                          | −0.06                     | 2,600    | −0.13                       | 1,055    |
| POSTMILE                                                             | 0.03                      | 2,338    | 0.05                        | 1,055    |
| NUMBER_KILLED                                                        | 0.03                      | 2,605    | 0.06                        | 1,055    |
| NUMBER_INJURED                                                       | 0.01                      | 2,605    | 0.01                        | 1,055    |
| PARTY_COUNT                                                          | −0.12                     | 2,605    | −0.18                       | 1,055    |
| PCF_VIOLATION                                                        | 0.00                      | 2,605    | 0.07                        | 1,055    |
| COUNT_SEVERE_INJ                                                     | 0.03                      | 2,605    | 0.13                        | 1,055    |
| COUNT_VISIBLE_INJ                                                    | 0.04                      | 2,605    | 0.08                        | 1,055    |
| COUNT_COMPLAINT_PAIN                                                 | −0.04                     | 2,605    | −0.12                       | 1,055    |
| COUNT_PED_KILLED                                                     | −0.02                     | 2,605    | −0.01                       | 1,055    |
| COUNT_PED_INJURED                                                    | −0.09                     | 2,605    | −0.05                       | 1,055    |
| COUNT_BICYCLIST_KILLED                                               | −0.02                     | 2,605    | 0.01                        | 1,055    |
| COUNT_BICYCLIST_INJURED                                              | −0.06                     | 2,605    | −0.11                       | 1,055    |
| COUNT_MC_KILLED                                                      | 0.03                      | 2,605    | 0.04                        | 1,055    |
| COUNT_MC_INJURED                                                     | 0.00                      | 2,605    | 0.08                        | 1,055    |
| LATITUDE                                                             | 0.08                      | 2,605    | 0.08                        | 1,055    |
| LONGITUDE                                                            | −0.02                     | 2,605    | 0.02                        | 1,055    |
| POINT_X                                                              | −0.02                     | 2,605    | 0.02                        | 1,055    |
| POINT_Y                                                              | 0.08                      | 2,605    | 0.08                        | 1,055    |
| PARTY_AGE                                                            | −0.06                     | 2,605    | 0.10                        | 1,055    |
| OAF_VIOL_SECTION                                                     | 0.04                      | 2,476    | 0.02                        | 1,035    |
| PARTY_NUMBER_KILLED                                                  | 0.04                      | 2,605    | 0.07                        | 1,055    |
| PARTY_NUMBER_INJURED                                                 | 0.10                      | 2,605    | 0.15                        | 1,055    |
| VEHICLE_YEAR                                                         | −0.11                     | 2,605    | −0.05                       | 1,055    |
| CHP_VEH_TYPE_TOWING                                                  | −0.05                     | 2,605    | 0.06                        | 1,055    |
| CHP_VEH_TYPE_TOWED                                                   | −0.04                     | 2,164    | −0.01                       | 922      |
| VICTIM_ROLE (victims)                                                | −0.09                     | 2,605    | −0.08                       | 1,055    |
| VICTIM_AGE (victims)                                                 | −0.03                     | 2,605    | 0.03                        | 1,055    |
| VICTIM_DEGREE_OF_INJURY (victims)                                    | 0.00                      | 2,605    | 0.02                        | 1,055    |
| Share STATE_HWY_IND = Y                                              | 0.03                      | 2,605    | 0.13                        | 1,055    |
| Share TOW_AWAY = Y                                                   | 0.12                      | 2,605    | 0.14                        | 1,055    |
| Share AT_FAULT = Y                                                   | 0.11                      | 2,605    | 0.17                        | 1,055    |
| Share SP_INFO_1 = A                                                  | −0.02                     | 2,605    | 0.03                        | 1,055    |
| Share SP_INFO_3 = E                                                  | −0.01                     | 2,605    | −0.04                       | 1,055    |
| Share SPECIAL_INFO = F                                               | −0.02                     | 2,605    | 0.03                        | 1,055    |
| Share SPECIAL_INFO = G                                               | 0.02                      | 2,605    | 0.00                        | 1,055    |
