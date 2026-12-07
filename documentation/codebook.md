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
| COLLISION_SEVERITY | Crash | Definition to be copied from the codebook. | Files hold codes 1-4 only (no property-damage-only crashes, which TIMS does not include). |

## Derived variables

None created yet. Planned variables (defined in Milestone_1_Proposal.docx and CLAUDE.md), to be added here when a script creates them:
- teen_share_morning: among drivers aged 16-18 or 25-64 in 6:00-8:59 a.m. fatal and injury crashes, the percentage aged 16-18 (county-month).
- teen_share_afternoon, teen_share_allday: the same for 3:00-6:59 p.m. and all hours.
- baseline_share: a county's before-period average morning teen share for the same calendar month.
- below_baseline (0/1): after-period county-month share below baseline_share; only where baseline_share > 0; ties = 0.
- after_law (0/1): 1 for crash dates on or after 2022-07-01.
- county_size_before: county crashes per weekday in the before period.
