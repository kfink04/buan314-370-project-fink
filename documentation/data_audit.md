# Data audit of the raw files

Made by `scripts/02_audit_raw_data.R` on 2026-12-07 16:05 PST (R 4.3.3). Read-only: nothing in `data/raw` was changed, dropped or saved; the checksums of all 59 raw files were the same before and after the run.

Files: 58 county files, 2,684,376 rows, 121 columns. One row is one victim of one party in one crash, or one party with no recorded victims (victim columns blank).

How to read this file:

- **stored_as** is the type R (data.table `fread`, default settings) gives the column. Where files disagree, each type and its number of files is shown.
- **kind** is what the column is meant to be, taken from the data dictionary (TIMS SWITRS codebook in `data/raw/switrs-codebook.php`).
- **% missing** counts empty cells and the text `NA` (used for blanks in the Alameda file only). It does not count codes that mean 'not stated', such as `-`, 998 or 9999; those appear in the most common values or the note.
- Spaces at the start or end of a value are removed in memory before counting, so 'X' and 'X ' count as one value here; problem list item 'Values with a space...' counts them.
- **distinct** counts different non-missing values. Counts of values are over rows of the files, so a crash column counts each crash once per victim row.
- Numeric summaries include the 'unknown' codes (e.g. age 998); the note repeats them without those codes.
- Example rows are given by **file** and **row**, the row number when the file is opened in a spreadsheet (the header is row 1). CASE_ID and PARTY_NUMBER are never shown, and coordinates, officer IDs, road names, beats and reporting districts are not printed, as set in CLAUDE.md.

## 1. Column profile

| column | table | kind | stored_as | % missing | distinct | min | median | mean | max | most common values (count) | note |
|---|---|---|---|---|---|---|---|---|---|---|---|
| CASE_ID | crash | identifier | integer | 0.00 | 1,121,400 |  |  |  |  |  | Most common values not shown (identifier or privacy column). |
| ACCIDENT_YEAR | crash | numeric | integer | 0.00 |        10 | 2016 | 2020.0 | 2020.25 | 2025 |  |  |
| PROC_DATE | crash | date | IDate | 0.00 |     2,771 | 2016-09-01 | 2020-10-05 |  | 2026-09-14 |  |  |
| JURIS | crash | categorical (no code list) | character (1 files); integer (57 files) | 0.00 |       478 |  |  |  |  | 1942: 237,327; 1900: 101,454; 3711: 58,219; 3300: 44,438; 3801: 44,154 |  |
| COLLISION_DATE | crash | date | IDate | 0.00 |     2,282 | 2016-09-01 | 2020-07-24 |  | 2025-05-30 |  |  |
| COLLISION_TIME | crash | time (HHMM) | integer | 0.00 |     2,041 | 0 | 1449.0 | 1377.76 | 2500 | 1730: 15,356; 1600: 15,007; 1700: 14,922; 1800: 14,765; 1500: 14,189 | Stored as HHMM text; leading zeros present in some rows. Without 2500-2559 (unknown): median 1448, max 2359. |
| OFFICER_ID | crash | categorical (no code list) | character (46 files); integer (12 files) | 0.07 |    46,004 |  |  |  |  |  | Most common values not shown (identifier or privacy column). |
| REPORTING_DISTRICT | crash | categorical (no code list) | character (52 files); integer (2 files); logical (4 files) | 59.08 |    12,596 |  |  |  |  |  | Most common values not shown (identifier or privacy column). |
| DAY_OF_WEEK | crash | categorical (coded) | integer | 0.00 |         5 |  |  |  |  | 5: 596,476; 4: 537,461; 3: 529,697; 2: 523,562; 1: 497,180 |  |
| CHP_SHIFT | crash | categorical (coded) | integer | 0.00 |         5 |  |  |  |  | 5: 1,590,024; 2: 531,050; 1: 412,768; 3: 149,521; 4: 1,013 |  |
| POPULATION | crash | categorical (coded) | integer | 0.00 |         9 |  |  |  |  | 7: 764,685; 9: 546,678; 6: 541,084; 5: 476,839; 4: 226,491 |  |
| CNTY_CITY_LOC | crash | categorical (no code list) | integer | 0.00 |       537 |  |  |  |  | 1942: 323,603; 1900: 91,043; 3711: 91,006; 3404: 56,165; 4313: 53,419 |  |
| SPECIAL_COND | crash | categorical (coded) | integer | 0.00 |         2 |  |  |  |  | 0: 2,679,960; 1: 4,416 |  |
| BEAT_TYPE | crash | categorical (coded) | integer | 0.00 |         5 |  |  |  |  | 0: 1,590,024; 1: 794,713; 3: 183,088; 2: 114,024; 4: 2,527 |  |
| CHP_BEAT_TYPE | crash | categorical (coded) | character | 0.00 |         8 |  |  |  |  | 0: 1,590,024; 1: 395,561; 3: 307,163; 5: 183,088; 4: 110,040 |  |
| CITY_DIVISION_LAPD | crash | categorical (coded) | character (1 files); logical (57 files) | 92.94 |        18 |  |  |  |  | L: 17,499; M: 14,403; Q: 13,336; C: 12,532; J: 12,177 |  |
| CHP_BEAT_CLASS | crash | categorical (coded) | integer | 0.00 |         3 |  |  |  |  | 0: 1,590,024; 2: 918,635; 1: 175,717 |  |
| BEAT_NUMBER | crash | categorical (no code list) | character (50 files); integer (8 files) | 6.58 |    14,376 |  |  |  |  |  | Most common values not shown (identifier or privacy column). |
| PRIMARY_RD | crash | categorical (no code list) | character | 0.00 |   112,993 |  |  |  |  |  | Most common values not shown (identifier or privacy column). |
| SECONDARY_RD | crash | categorical (no code list) | character | 0.00 |   166,380 |  |  |  |  |  | Most common values not shown (identifier or privacy column). |
| DISTANCE | crash | numeric | numeric | 0.00 |     6,306 | -15840.00 | 69.0 | 590.73 | 9715200.00 |  |  |
| DIRECTION | crash | categorical (coded) | character | 34.04 |         4 |  |  |  |  | S: 481,627; N: 472,131; E: 410,468; W: 406,313 |  |
| INTERSECTION | crash | categorical (coded) | character | 0.00 |         3 |  |  |  |  | N: 1,786,783; Y: 879,893; -: 17,700 |  |
| WEATHER_1 | crash | categorical (coded) | character | 0.00 |         8 |  |  |  |  | A: 2,317,660; B: 269,142; C: 74,674; -: 9,592; E: 7,467 |  |
| WEATHER_2 | crash | categorical (coded) | character | 0.00 |         7 |  |  |  |  | -: 2,622,142; C: 45,077; G: 6,395; B: 6,154; E: 1,661 |  |
| STATE_HWY_IND | crash | categorical (coded) | character | 0.09 |         2 |  |  |  |  | N: 1,768,681; Y: 913,291 |  |
| CALTRANS_COUNTY | crash | categorical (no code list) | character | 86.28 |        58 |  |  |  |  | LA: 91,806; ORA: 30,789; SD: 29,619; SBD: 24,969; RIV: 20,404 |  |
| CALTRANS_DISTRICT | crash | categorical (coded) | integer (54 files); logical (4 files) | 96.52 |        12 |  |  |  |  | 7: 22,149; 4: 19,165; 12: 10,847; 8: 10,670; 11: 7,300 |  |
| STATE_ROUTE | crash | categorical (no code list) | integer | 70.18 |       243 |  |  |  |  | 5: 71,934; 101: 70,480; 10: 45,078; 405: 35,130; 99: 33,418 |  |
| ROUTE_SUFFIX | crash | categorical (coded) | character (54 files); logical (4 files) | 96.51 |         3 |  |  |  |  | -: 93,319; S: 196; U: 69 |  |
| POSTMILE_PREFIX | crash | categorical (coded) | character | 92.87 |        10 |  |  |  |  | R: 106,580; -: 74,287; M: 5,298; T: 2,494; L: 2,239 |  |
| POSTMILE | crash | numeric | numeric | 86.28 |    48,127 | 0.00 | 14.9 | 19.49 | 999.53 |  |  |
| LOCATION_TYPE | crash | categorical (coded) | character | 85.05 |         3 |  |  |  |  | H: 313,023; R: 60,238; I: 27,954 |  |
| RAMP_INTERSECTION | crash | categorical (coded) | character (53 files); integer (1 files); logical (4 files) | 96.52 |         7 |  |  |  |  | -: 38,176; 4: 25,253; 5: 24,190; 6: 3,725; 1: 1,372 |  |
| SIDE_OF_HWY | crash | categorical (coded) | character | 72.50 |         6 |  |  |  |  | R: 154,837; S: 145,618; N: 141,023; L: 120,091; E: 88,447 |  |
| TOW_AWAY | crash | categorical (coded) | character | 0.94 |         2 |  |  |  |  | Y: 1,605,242; N: 1,053,806 |  |
| COLLISION_SEVERITY | crash | categorical (coded) | integer | 0.00 |         4 |  |  |  |  | 4: 1,606,806; 3: 841,749; 2: 184,253; 1: 51,568 |  |
| NUMBER_KILLED | crash | numeric | integer | 0.00 |        10 | 0 | 0.0 | 0.02 | 13 |  |  |
| NUMBER_INJURED | crash | numeric | integer | 0.00 |        30 | 0 | 1.0 | 1.59 | 35 |  |  |
| PARTY_COUNT | crash | numeric | integer | 0.00 |        23 | 1 | 2.0 | 2.33 | 25 |  |  |
| PRIMARY_COLL_FACTOR | crash | categorical (coded) | character | 0.00 |         6 |  |  |  |  | A: 2,588,894; D: 46,652; C: 30,692; B: 11,029; -: 7,069 |  |
| PCF_CODE_OF_VIOL | crash | categorical (coded) | character | 0.00 |         9 |  |  |  |  | -: 2,684,120; I: 144; C: 27; B: 10; O: 6 |  |
| PCF_VIOL_CATEGORY | crash | categorical (coded) | character (47 files); integer (11 files) | 0.00 |        23 |  |  |  |  | 03: 908,865; 09: 449,509; 08: 337,365; 12: 259,793; 01: 156,711 |  |
| PCF_VIOLATION | crash | categorical (no code list) | integer | 3.78 |       748 |  |  |  |  | 22350: 908,428; 22107: 311,279; 21453: 224,419; 21801: 188,300; 23152: 142,547 |  |
| PCF_VIOL_SUBSECTION | crash | categorical (no code list) | character | 56.39 |        35 |  |  |  |  | A: 1,055,840; B: 44,662; C: 19,603; F: 15,175; 1: 14,921 |  |
| HIT_AND_RUN | crash | categorical (coded) | character | 0.00 |         3 |  |  |  |  | N: 2,366,748; F: 213,524; M: 104,104 |  |
| TYPE_OF_COLLISION | crash | categorical (coded) | character | 0.00 |         9 |  |  |  |  | C: 983,770; D: 761,943; B: 309,053; A: 173,876; E: 168,320 |  |
| MVIW | crash | categorical (coded) | character | 0.00 |        21 |  |  |  |  | C: 1,997,984; B: 172,699; I: 157,116; G: 116,717; E: 90,325 |  |
| PED_ACTION | crash | categorical (coded) | character | 0.00 |         8 |  |  |  |  | A: 2,498,178; B: 79,492; D: 45,105; E: 38,304; F: 14,870 |  |
| ROAD_SURFACE | crash | categorical (coded) | character | 0.00 |         7 |  |  |  |  | A: 2,484,001; B: 176,042; -: 16,103; C: 5,377; D: 2,737 |  |
| ROAD_COND_1 | crash | categorical (coded) | character | 0.00 |         9 |  |  |  |  | H: 2,593,843; D: 47,720; -: 15,291; G: 7,488; A: 7,479 |  |
| ROAD_COND_2 | crash | categorical (coded) | character | 0.00 |         8 |  |  |  |  | -: 2,672,196; E: 6,260; H: 4,501; D: 769; G: 351 |  |
| LIGHTING | crash | categorical (coded) | character | 0.00 |         6 |  |  |  |  | A: 1,848,319; C: 544,874; D: 174,222; B: 103,625; -: 8,228 |  |
| CONTROL_DEVICE | crash | categorical (coded) | character | 0.00 |         8 |  |  |  |  | D: 1,539,626; A: 1,115,983; -: 14,369; B: 12,220; C: 2,146 |  |
| CHP_ROAD_TYPE | crash | categorical (coded) | integer | 0.00 |         1 |  |  |  |  | 0: 2,684,376 |  |
| PEDESTRIAN_ACCIDENT | crash | categorical (coded) | character (57 files); logical (1 files) | 93.06 |         1 |  |  |  |  | Y: 186,198 |  |
| BICYCLE_ACCIDENT | crash | categorical (coded) | character | 95.16 |         1 |  |  |  |  | Y: 129,911 |  |
| MOTORCYCLE_ACCIDENT | crash | categorical (coded) | character | 94.36 |         1 |  |  |  |  | Y: 151,288 |  |
| TRUCK_ACCIDENT | crash | categorical (coded) | character | 94.90 |         1 |  |  |  |  | Y: 136,848 |  |
| NOT_PRIVATE_PROPERTY | crash | categorical (coded) | character | 0.00 |         1 |  |  |  |  | Y: 2,684,376 |  |
| ALCOHOL_INVOLVED | crash | categorical (coded) | character | 91.75 |         1 |  |  |  |  | Y: 221,358 |  |
| STWD_VEHTYPE_AT_FAULT | crash | categorical (coded) | character | 0.00 |        16 |  |  |  |  | A: 1,817,182; -: 309,532; D: 266,936; C: 70,141; L: 64,804 |  |
| CHP_VEHTYPE_AT_FAULT | crash | categorical (coded) | character | 4.29 |        87 |  |  |  |  | 01: 1,350,397; 07: 367,865; 22: 266,450; -: 135,829; 99: 89,301 |  |
| COUNT_SEVERE_INJ | crash | numeric | integer | 0.00 |        10 | 0 | 0.0 | 0.09 | 10 |  |  |
| COUNT_VISIBLE_INJ | crash | numeric | integer | 0.00 |        16 | 0 | 0.0 | 0.43 | 20 |  |  |
| COUNT_COMPLAINT_PAIN | crash | numeric | integer | 0.00 |        24 | 0 | 1.0 | 1.08 | 32 |  |  |
| COUNT_PED_KILLED | crash | numeric | integer | 0.00 |         5 | 0 | 0.0 | 0.01 | 4 |  |  |
| COUNT_PED_INJURED | crash | numeric | integer | 0.00 |         9 | 0 | 0.0 | 0.07 | 11 |  |  |
| COUNT_BICYCLIST_KILLED | crash | numeric | integer | 0.00 |         4 | 0 | 0.0 | 0.00 | 3 |  |  |
| COUNT_BICYCLIST_INJURED | crash | numeric | integer | 0.00 |         6 | 0 | 0.0 | 0.05 | 5 |  |  |
| COUNT_MC_KILLED | crash | numeric | integer | 0.00 |         4 | 0 | 0.0 | 0.00 | 3 |  |  |
| COUNT_MC_INJURED | crash | numeric | integer | 0.00 |         6 | 0 | 0.0 | 0.05 | 5 |  |  |
| PRIMARY_RAMP | crash | categorical (coded) | character | 0.00 |        14 |  |  |  |  | -: 2,682,358; SF: 275; NO: 257; SO: 237; NF: 221 |  |
| SECONDARY_RAMP | crash | categorical (coded) | character | 0.00 |        14 |  |  |  |  | -: 2,664,358; NF: 3,759; SF: 3,634; SO: 2,560; NO: 2,325 |  |
| LATITUDE | crash | numeric | numeric | 38.45 |   343,709 | 32.5 | 34.3 | 35.6 | 42.1 |  | Rounded to 0.1 degree for privacy. |
| LONGITUDE | crash | numeric | numeric | 38.45 |   375,507 | -124.5 | -118.5 | -119.4 | -114.1 |  | Rounded to 0.1 degree for privacy. |
| COUNTY | crash | categorical (no code list) | character | 0.00 |        58 |  |  |  |  | LOS ANGELES: 804,131; SAN DIEGO: 207,629; ORANGE: 205,471; SAN BERNARDINO: 163,220; RIVERSIDE: 158,779 |  |
| CITY | crash | categorical (no code list) | character | 0.00 |       481 |  |  |  |  | UNINCORPORATED: 546,678; LOS ANGELES: 323,603; SAN DIEGO: 91,006; SACRAMENTO: 56,165; SAN JOSE: 53,419 |  |
| POINT_X | crash | numeric | numeric | 4.04 |   548,745 | -124.4 | -118.4 | -119.3 | 0.0 |  | Rounded to 0.1 degree for privacy. |
| POINT_Y | crash | numeric | numeric | 4.04 |   603,050 | 0.0 | 34.2 | 35.4 | 43.6 |  | Rounded to 0.1 degree for privacy. |
| PARTY_NUMBER | party | identifier | integer | 0.00 |        25 |  |  |  |  |  | Most common values not shown (identifier or privacy column). |
| PARTY_TYPE | party | categorical (coded) | character (39 files); integer (19 files) | 0.00 |         7 |  |  |  |  | 1: 2,436,148; 2: 89,437; 3: 81,270; 4: 66,365; 5: 9,951 |  |
| AT_FAULT | party | categorical (coded) | character | 0.00 |         2 |  |  |  |  | N: 1,504,915; Y: 1,179,461 |  |
| PARTY_SEX | party | categorical (coded) | character | 0.00 |         4 |  |  |  |  | M: 1,475,052; F: 1,029,799; -: 178,555; X: 970 |  |
| PARTY_AGE | party | numeric | integer | 0.00 |       126 | 0 | 39.0 | 112.73 | 998 |  | Without unknown code(s) 998: min 0, median 37.0, mean 40.27, max 125. |
| PARTY_SOBRIETY | party | categorical (coded) | character | 0.00 |         7 |  |  |  |  | A: 2,230,221; G: 154,054; H: 115,141; B: 82,324; -: 65,088 |  |
| PARTY_DRUG_PHYSICAL | party | categorical (coded) | character | 0.22 |         6 |  |  |  |  | -: 2,370,454; G: 154,054; H: 115,141; E: 17,220; I: 17,001 |  |
| DIR_OF_TRAVEL | party | categorical (coded) | character | 0.00 |         5 |  |  |  |  | S: 700,269; N: 688,566; E: 627,754; W: 619,255; -: 48,532 |  |
| PARTY_SAFETY_EQUIP_1 | party | categorical (coded) | character | 0.00 |        24 |  |  |  |  | M: 1,384,107; L: 772,559; -: 357,722; P: 82,022; B: 42,754 |  |
| PARTY_SAFETY_EQUIP_2 | party | categorical (coded) | character | 0.00 |        24 |  |  |  |  | G: 2,052,265; -: 368,996; B: 73,880; W: 66,515; H: 33,773 |  |
| FINAN_RESPONS | party | categorical (coded) | character | 4.81 |         4 |  |  |  |  | Y: 2,062,182; N: 265,927; O: 226,787; E: 464 |  |
| SP_INFO_1 | party | categorical (coded) | character | 0.00 |         2 |  |  |  |  | -: 2,678,031; A: 6,345 |  |
| SP_INFO_2 | party | categorical (coded) | character | 0.00 |         8 |  |  |  |  | 3: 2,242,702; -: 333,215; 4: 43,793; 2: 17,938; 1: 16,549 |  |
| SP_INFO_3 | party | categorical (coded) | character | 0.00 |         2 |  |  |  |  | -: 2,656,584; E: 27,792 |  |
| OAF_VIOLATION_CODE | party | categorical (coded) | character | 5.96 |         5 |  |  |  |  | -: 2,524,411; B: 3; H: 2; O: 1; I: 1 |  |
| OAF_VIOL_CAT | party | categorical (coded) | character | 0.00 |        32 |  |  |  |  | -: 2,524,412; 25: 54,079; 31: 42,341; 27: 8,414; 33: 7,624 |  |
| OAF_VIOL_SECTION | party | categorical (no code list) | integer | 94.04 |       501 |  |  |  |  | 22350: 53,935; 22107: 40,536; 21453: 6,148; 12500: 4,253; 21658: 4,018 |  |
| OAF_VIOLATION_SUFFIX | party | categorical (no code list) | character | 98.12 |        26 |  |  |  |  | A: 39,698; B: 4,269; D: 1,663; 1: 1,637; C: 1,114 |  |
| OAF_1 | party | categorical (coded) | character | 0.00 |        13 |  |  |  |  | N: 2,198,387; A: 182,734; -: 119,538; F: 54,736; G: 49,301 |  |
| OAF_2 | party | categorical (coded) | character | 0.00 |        12 |  |  |  |  | -: 2,630,854; N: 32,612; F: 6,112; G: 3,092; M: 2,982 |  |
| PARTY_NUMBER_KILLED | party | numeric | integer | 0.00 |        10 | 0 | 0.0 | 0.01 | 13 |  |  |
| PARTY_NUMBER_INJURED | party | numeric | integer | 0.00 |        29 | 0 | 1.0 | 0.84 | 33 |  |  |
| MOVE_PRE_ACC | party | categorical (coded) | character | 0.00 |        22 |  |  |  |  | B: 1,354,241; A: 376,763; E: 248,506; H: 145,442; O: 76,544 |  |
| VEHICLE_YEAR | party | numeric | integer | 9.41 |       194 | 0 | 2012.0 | 2010.58 | 9999 |  | Without unknown code(s) 9999: min 0, median 2012.0, mean 2010.58, max 8744. |
| VEHICLE_MAKE | party | categorical (no code list) | character | 0.00 |     6,842 |  |  |  |  | -: 651,533; FORD: 247,516; TOYOTA: 189,416; HONDA: 155,032; TOYT: 126,302 |  |
| STWD_VEHICLE_TYPE | party | categorical (coded) | character | 0.00 |        16 |  |  |  |  | A: 1,942,420; D: 256,633; -: 139,765; N: 89,377; C: 80,372 |  |
| CHP_VEH_TYPE_TOWING | party | categorical (coded) | integer | 4.64 |        88 |  |  |  |  | 01: 1,406,629; 07: 424,282; 22: 256,416; 60: 87,572; 08: 85,087 |  |
| CHP_VEH_TYPE_TOWED | party | categorical (coded) | integer | 98.29 |        75 |  |  |  |  | 31: 17,896; 35: 8,946; 32: 4,759; 33: 2,336; 98: 2,019 |  |
| RACE | party | categorical (coded) | character | 10.22 |         5 |  |  |  |  | H: 1,010,737; W: 779,518; B: 245,675; O: 194,932; A: 179,239 |  |
| INATTENTION | party | categorical (coded) | character | 97.73 |        13 |  |  |  |  | -: 28,667; K: 17,143; A: 4,458; D: 2,205; G: 2,028 |  |
| SPECIAL_INFO_F | party | categorical (coded) | character | 0.00 |         2 |  |  |  |  | -: 2,683,803; F: 573 |  |
| SPECIAL_INFO_G | party | categorical (coded) | character | 0.00 |         2 |  |  |  |  | -: 2,682,722; G: 1,654 |  |
| VICTIM_NUMBER | victim | identifier | integer | 34.86 |        99 |  |  |  |  | 1: 1,408,678; 2: 240,250; 3: 65,878; 4: 21,790; 5: 6,658 |  |
| VICTIM_ROLE | victim | categorical (coded) | integer | 34.86 |         6 |  |  |  |  | 1: 1,049,283; 2: 541,593; 3: 88,178; 4: 64,318; 5: 5,214 |  |
| VICTIM_SEX | victim | categorical (coded) | character | 34.86 |         4 |  |  |  |  | M: 887,802; F: 828,135; -: 32,377; X: 319 |  |
| VICTIM_AGE | victim | numeric | integer | 34.86 |       127 | 0 | 34.0 | 53.92 | 999 |  | Without unknown code(s) 998/999: min 0, median 34.0, mean 37.08, max 125. |
| VICTIM_DEGREE_OF_INJURY | victim | categorical (coded) | integer | 34.86 |         8 |  |  |  |  | 7: 513,737; 4: 489,393; 6: 279,846; 0: 182,875; 3: 165,676 |  |
| VICTIM_SEATING_POSITION | victim | categorical (coded) | character (55 files); integer (3 files) | 34.86 |        14 |  |  |  |  | 1: 1,081,931; 3: 284,814; 6: 96,565; 9: 81,116; 4: 73,641 |  |
| VICTIM_SAFETY_EQUIP_1 | victim | categorical (coded) | character | 34.86 |        35 |  |  |  |  | M: 786,111; L: 599,663; P: 188,179; -: 125,252; G: 25,153 |  |
| VICTIM_SAFETY_EQUIP_2 | victim | categorical (coded) | character | 34.86 |        31 |  |  |  |  | G: 1,292,804; -: 153,128; W: 72,927; Q: 43,773; H: 37,871 |  |
| VICTIM_EJECTED | victim | categorical (coded) | character (57 files); integer (1 files) | 34.86 |        27 |  |  |  |  | 0: 1,529,827; 1: 91,355; 3: 60,473; -: 54,874; 2: 12,016 |  |

## 2. Problems found

Counts are over all 58 files. The unit says what is counted: rows, parties (one per CASE_ID + PARTY_NUMBER), drivers, crashes (one per CASE_ID), columns or files. Nothing has been fixed.

| # | category | problem | count | unit |
|---|---|---|---|---|
| 1 | Impossible or implausible values | Driver (PARTY_TYPE 1) younger than 15 (too young to hold even a learner's permit) |     2,558 | drivers |
| 2 | Impossible or implausible values | VEHICLE_YEAR before 1900 or more than one year after the crash year (9999 = not stated excluded) |       135 | parties |
| 3 | Impossible or implausible values | COLLISION_TIME is the unknown code 2500-2559 (documented, but these crashes cannot be put in a time window) |     2,067 | crashes |
| 4 | Impossible or implausible values | COUNT_PED_KILLED or COUNT_PED_INJURED above 1 (dictionary says 0 or 1 per crash) |     3,213 | crashes |
| 5 | Impossible or implausible values | PARTY_COUNT differs from the number of parties in the file for that crash |         1 | crashes |
| 6 | Impossible or implausible values | LATITUDE/LONGITUDE outside California (32.5 to 42.1 N, 124.5 to 114.1 W); values not shown for privacy |         1 | crashes |
| 7 | Impossible or implausible values | POINT_Y/POINT_X outside California (32.5 to 42.1 N, 124.5 to 114.1 W); values not shown for privacy |       120 | crashes |
| 8 | Impossible or implausible values | The officer's GPS point (LATITUDE/LONGITUDE) and SafeTREC's geocoded point (POINT_Y/POINT_X) for the same crash are more than 0.5 degree (about 35 miles) apart, so at least one is wrong; values not shown |     6,210 | crashes |
| 9 | Impossible or implausible values | DISTANCE from the intersection negative or over 52,800 feet (10 miles) |       254 | crashes |
| 10 | Categories written more than one way | Missing value written as the text NA (other files leave the cell blank); count is rows with at least one NA cell |   116,511 | rows |
| 11 | Categories written more than one way | CHP_VEHTYPE_AT_FAULT: 'not stated' or 'none' written both as - (135,829 rows) and as blank (115,217 rows) |   251,046 | rows |
| 12 | Categories written more than one way | INATTENTION: 'not stated' or 'none' written both as - (28,667 rows) and as blank (2,623,551 rows) | 2,652,218 | rows |
| 13 | Categories written more than one way | MOVE_PRE_ACC: 'not stated' or 'none' written both as - (67,719 rows) and as blank (6 rows) |    67,725 | rows |
| 14 | Categories written more than one way | OAF_VIOLATION_CODE: 'not stated' or 'none' written both as - (2,524,411 rows) and as blank (159,958 rows) | 2,684,369 | rows |
| 15 | Categories written more than one way | PARTY_DRUG_PHYSICAL: 'not stated' or 'none' written both as - (2,370,454 rows) and as blank (5,994 rows) | 2,376,448 | rows |
| 16 | Categories written more than one way | PCF_CODE_OF_VIOL: 'not stated' or 'none' written both as - (2,684,120 rows) and as blank (58 rows) | 2,684,178 | rows |
| 17 | Categories written more than one way | PCF_VIOL_SUBSECTION: 'not stated' or 'none' written both as - (6 rows) and as blank (1,513,708 rows) | 1,513,714 | rows |
| 18 | Categories written more than one way | PED_ACTION: 'not stated' or 'none' written both as - (3,580 rows) and as blank (21 rows) |     3,601 | rows |
| 19 | Categories written more than one way | POSTMILE_PREFIX: 'not stated' or 'none' written both as - (74,287 rows) and as blank (2,492,953 rows) | 2,567,240 | rows |
| 20 | Categories written more than one way | RAMP_INTERSECTION: 'not stated' or 'none' written both as - (38,176 rows) and as blank (2,590,946 rows) | 2,629,122 | rows |
| 21 | Categories written more than one way | ROUTE_SUFFIX: 'not stated' or 'none' written both as - (93,319 rows) and as blank (2,590,792 rows) | 2,684,111 | rows |
| 22 | Categories written more than one way | VEHICLE_MAKE: 'not stated' or 'none' written both as - (651,533 rows) and as blank (36 rows) |   651,569 | rows |
| 23 | Categories written more than one way | VICTIM_EJECTED: 'not stated' or 'none' written both as - (54,874 rows) and as blank (6 rows) |    54,880 | rows |
| 24 | Categories written more than one way | VICTIM_SAFETY_EQUIP_1: 'not stated' or 'none' written both as - (125,252 rows) and as blank (8 rows) |   125,260 | rows |
| 25 | Categories written more than one way | VICTIM_SAFETY_EQUIP_2: 'not stated' or 'none' written both as - (153,128 rows) and as blank (19 rows) |   153,147 | rows |
| 26 | Categories written more than one way | VICTIM_DEGREE_OF_INJURY uses the old codes 2/3/4; the dictionary says these mean the same as the new codes 5/6/7, which also appear |   685,867 | rows |
| 27 | Categories written more than one way | SP_INFO_2 (cell phone) uses the old letter codes B/C/D alongside the newer number codes 1-4 |    25,900 | parties |
| 28 | Categories written more than one way | INATTENTION uses P (cell phone, form before 7/03) alongside A/B (cell phone handheld/handsfree) |         3 | parties |
| 29 | Categories written more than one way | PCF_VIOL_SUBSECTION: placeholder values made only of punctuation besides - ('{': 1, '/': 2, '.': 4) |         7 | rows |
| 30 | Categories written more than one way | VEHICLE_MAKE: placeholder values made only of punctuation besides - ('.': 1, '/': 11, '???': 1, '????': 1, '________': 3) |        17 | rows |
| 31 | Categories written more than one way | VEHICLE_MAKE: 319 makes appear in two or more versions that differ only by spaces, punctuation or letter case (e.g. FORD, FORD/, FORD /) |    34,437 | rows |
| 32 | Categories written more than one way | VEHICLE_MAKE: the same make written as full names and abbreviations. TOYOTA: 51 spellings, e.g. TOYOTA (189,416), TOYT (126,302), TOYO (42,532), TOYOT (744); HONDA: 24 spellings, e.g. HONDA (155,032), HOND (103,584), HONDA / (68), HONDA MC (58); CHEVROLET: 34 spellings, e.g. CHEV (84,311), CHEVROLET (75,696), CHEVY (5,987), CHEVROLE (983); NISSAN: 23 spellings, e.g. NISSAN (85,196), NISS (62,519), NISSA (307), NISSAN / (25); DODGE: 21 spellings, e.g. DODGE (43,495), DODG (27,084), DODGE / (24), DODGE RAM (15); HYUNDAI: 17 spellings, e.g. HYUNDAI (31,056), HYUN (28,178), HYUND (198), HYUNDA (72); MERCEDES-BENZ: 21 spellings, e.g. MERCEDES-BENZ (22,787), MERZ (17,519), MERCEDES (573), MBZ (86); VOLKSWAGEN: 24 spellings, e.g. VOLKSWAGEN (17,280), VOLK (16,167), VOLKS (936), VW (929); LEXUS: 17 spellings, e.g. LEXUS (26,190), LEXS (15,969), LEXU (4,321), LEX (95); MAZDA: 12 spellings, e.g. MAZDA (17,625), MAZD (13,640), MAZD - MAZDA (9), MAZDA / (4); SUBARU: 14 spellings, e.g. SUBA (13,833), SUBARU (10,623), SUBAR (71), SUBA - SUBARU (5) |   569,192 | rows |
| 33 | Categories written more than one way | Values with a space at the start or end, or made only of spaces (so 'X' and 'X ' count as different values): PRIMARY_RAMP (2,565,931), SECONDARY_RAMP (2,548,725), OAF_VIOL_CAT (2,414,436), ROUTE_SUFFIX (186,951), COLLISION_TIME (169,133), CHP_VEHTYPE_AT_FAULT (130,093), POSTMILE_PREFIX (120,418), PCF_VIOL_CATEGORY (12,688), VEHICLE_MAKE (9,522), BEAT_NUMBER (3,170), REPORTING_DISTRICT (2,235), OFFICER_ID (104), PCF_CODE_OF_VIOL (56), PED_ACTION (21), VICTIM_SAFETY_EQUIP_2 (19), VICTIM_SAFETY_EQUIP_1 (7), VICTIM_EJECTED (6), MOVE_PRE_ACC (6) | 8,163,521 | cells |
| 34 | Columns stored as the wrong type | BEAT_NUMBER is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 8 of 58 files, which drops the zeros |     9,124 | rows |
| 35 | Columns stored as the wrong type | CASE_ID is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 1 of 58 files, which drops the zeros |         2 | rows |
| 36 | Columns stored as the wrong type | CHP_VEH_TYPE_TOWED is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 48 of 58 files, which drops the zeros |     1,138 | rows |
| 37 | Columns stored as the wrong type | CHP_VEH_TYPE_TOWING is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 58 of 58 files, which drops the zeros | 2,061,443 | rows |
| 38 | Columns stored as the wrong type | CNTY_CITY_LOC is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 9 of 58 files, which drops the zeros |   201,367 | rows |
| 39 | Columns stored as the wrong type | COLLISION_TIME is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 58 of 58 files, which drops the zeros |   506,744 | rows |
| 40 | Columns stored as the wrong type | JURIS is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 10 of 58 files, which drops the zeros |   102,303 | rows |
| 41 | Columns stored as the wrong type | OFFICER_ID is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 12 of 58 files, which drops the zeros |    22,617 | rows |
| 42 | Columns stored as the wrong type | PCF_VIOL_CATEGORY is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 11 of 58 files, which drops the zeros |     9,433 | rows |
| 43 | Columns stored as the wrong type | REPORTING_DISTRICT is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 1 of 58 files, which drops the zeros |       151 | rows |
| 44 | Columns stored as the wrong type | BEAT_NUMBER is read as a different type in different files: character (50 files); integer (8 files). Odd file(s): alpine, del_norte, lassen, mariposa, modoc |         8 | files |
| 45 | Columns stored as the wrong type | CALTRANS_DISTRICT is read as a different type in different files: integer (54 files); logical (4 files). Odd file(s): alpine, mariposa, modoc, trinity |         4 | files |
| 46 | Columns stored as the wrong type | CITY_DIVISION_LAPD is read as a different type in different files: character (1 files); logical (57 files). Odd file(s): los_angeles |         1 | files |
| 47 | Columns stored as the wrong type | JURIS is read as a different type in different files: character (1 files); integer (57 files). Odd file(s): sacramento |         1 | files |
| 48 | Columns stored as the wrong type | OFFICER_ID is read as a different type in different files: character (46 files); integer (12 files). Odd file(s): alpine, del_norte, el_dorado, inyo, lassen |        12 | files |
| 49 | Columns stored as the wrong type | PARTY_TYPE is read as a different type in different files: character (39 files); integer (19 files). Odd file(s): alpine, amador, calaveras, colusa, del_norte |        19 | files |
| 50 | Columns stored as the wrong type | PCF_VIOL_CATEGORY is read as a different type in different files: character (47 files); integer (11 files). Odd file(s): alpine, amador, glenn, inyo, lassen |        11 | files |
| 51 | Columns stored as the wrong type | PEDESTRIAN_ACCIDENT is read as a different type in different files: character (57 files); logical (1 files). Odd file(s): sierra |         1 | files |
| 52 | Columns stored as the wrong type | RAMP_INTERSECTION is read as a different type in different files: character (53 files); integer (1 files); logical (4 files). Odd file(s): alpine, mariposa, modoc, plumas, trinity |         5 | files |
| 53 | Columns stored as the wrong type | REPORTING_DISTRICT is read as a different type in different files: character (52 files); integer (2 files); logical (4 files). Odd file(s): alpine, colusa, mariposa, modoc, trinity |         6 | files |
| 54 | Columns stored as the wrong type | ROUTE_SUFFIX is read as a different type in different files: character (54 files); logical (4 files). Odd file(s): alpine, mariposa, modoc, trinity |         4 | files |
| 55 | Columns stored as the wrong type | VICTIM_EJECTED is read as a different type in different files: character (57 files); integer (1 files). Odd file(s): sierra |         1 | files |
| 56 | Columns stored as the wrong type | VICTIM_SEATING_POSITION is read as a different type in different files: character (55 files); integer (3 files). Odd file(s): alpine, sierra, trinity |         3 | files |
| 57 | Columns stored as the wrong type | Category codes that R reads as numbers (averages of these would be meaningless): DAY_OF_WEEK, CHP_SHIFT, POPULATION, SPECIAL_COND, BEAT_TYPE, CHP_BEAT_CLASS, COLLISION_SEVERITY, CHP_ROAD_TYPE, CHP_VEH_TYPE_TOWING, CHP_VEH_TYPE_TOWED, VICTIM_ROLE, VICTIM_DEGREE_OF_INJURY |        12 | columns |
| 58 | Columns stored as the wrong type | CASE_ID is an identifier but R reads it as a number (integer); 7- and 8-digit values |         1 | columns |
| 59 | Columns stored as the wrong type | COLLISION_DATE and PROC_DATE are written YYYY-MM-DD, while the dictionary says YYYYMMDD (R reads them as dates, which is fine) |         2 | columns |
| 60 | Columns stored as the wrong type | COLLISION_TIME is a clock time stored as an HHMM number, so 0759 becomes 759 and minutes cannot be added or subtracted directly |         1 | columns |
| 61 | Not explained by the data dictionary | CONTROL_DEVICE has values the dictionary does not list: H (24), E (6), G (2) |        32 | rows |
| 62 | Not explained by the data dictionary | INTERSECTION has values the dictionary does not list: - (17,700) |    17,700 | rows |
| 63 | Not explained by the data dictionary | MOVE_PRE_ACC has values the dictionary does not list: 0 (4), 4 (1) |         5 | rows |
| 64 | Not explained by the data dictionary | OAF_VIOL_CAT has values the dictionary does not list: - (2,524,412) | 2,524,412 | rows |
| 65 | Not explained by the data dictionary | PCF_CODE_OF_VIOL has values the dictionary does not list: 2 (4), D (2) |         6 | rows |
| 66 | Not explained by the data dictionary | PRIMARY_RAMP has values the dictionary does not list: - (2,682,358), TO (140), FR (126), CO (126), CN (53), TR (14) | 2,682,817 | rows |
| 67 | Not explained by the data dictionary | ROAD_SURFACE has values the dictionary does not list: H (114), Q (2) |       116 | rows |
| 68 | Not explained by the data dictionary | SECONDARY_RAMP has values the dictionary does not list: - (2,664,358), TO (261), FR (256), CN (110), CO (105), TR (42) | 2,665,132 | rows |
| 69 | Not explained by the data dictionary | SIDE_OF_HWY has values the dictionary does not list: R (154,837), L (120,091) |   274,928 | rows |
| 70 | Not explained by the data dictionary | VICTIM_EJECTED has values the dictionary does not list: 9 (16), n (15), o (13), g (10), y (5), 4 (3), O (3), . (2), p (2), w (1), 6 (1), N (1), b (1), ` (1), D (1), 8 (1), X (1), 5 (1), I (1), s (1), c (1), L (1) |        82 | rows |
| 71 | Not explained by the data dictionary | VICTIM_SAFETY_EQUIP_1 has values the dictionary does not list: 1 (17), 0 (15), 3 (10), Z (10), O (6), I (5), , (4), 2 (3), 6 (3), 4 (2), ; (2) |        77 | rows |
| 72 | Not explained by the data dictionary | VICTIM_SAFETY_EQUIP_2 has values the dictionary does not list: Z (97), 0 (45), 1 (7), O (7), 4 (1), I (1), + (1) |       159 | rows |
| 73 | Not explained by the data dictionary | Columns not in the dictionary under their own name: WEATHER_2 (the dictionary has WEATHER2) |         1 | columns |
| 74 | Not explained by the data dictionary | Columns the dictionary lists with an empty definition (UNDOCUMENTED): CITY, COUNTY |         2 | columns |
| 75 | Not explained by the data dictionary | Columns the dictionary explains only as 'Deprecated' (no longer maintained, no current meaning or values): POPULATION, CITY_DIVISION_LAPD, CALTRANS_COUNTY, CALTRANS_DISTRICT, STATE_ROUTE, ROUTE_SUFFIX, POSTMILE_PREFIX, POSTMILE, LOCATION_TYPE, RAMP_INTERSECTION, CHP_ROAD_TYPE |        11 | columns |
| 76 | Not explained by the data dictionary | LONGITUDE values are negative, but the dictionary says 'There is no minus sign' (values not shown for privacy) | 1,652,157 | rows |

Checks that found nothing (count 0):

- Duplicated identifiers: Same CASE_ID + PARTY_NUMBER + VICTIM_NUMBER on more than one row
- Duplicated identifiers: Row identical to another row in every column
- Duplicated identifiers: Party with both a no-victim row and victim rows, or with more than one no-victim row
- Duplicated identifiers: Same CASE_ID appears in more than one county file
- Impossible or implausible values: PARTY_AGE outside 0-125 and not the unknown code 998
- Impossible or implausible values: VICTIM_AGE outside 0-125 and not the codes 998 (not stated) or 999 (fatal fetus)
- Impossible or implausible values: COLLISION_TIME not a real clock time and not the unknown code 2500-2559
- Impossible or implausible values: NUMBER_KILLED and COLLISION_SEVERITY disagree (deaths but not fatal, or fatal with no deaths)
- Impossible or implausible values: COLLISION_SEVERITY 0 (no injury) although TIMS holds fatal and injury crashes only
- Impossible or implausible values: NUMBER_INJURED differs from COUNT_SEVERE_INJ + COUNT_VISIBLE_INJ + COUNT_COMPLAINT_PAIN
- Impossible or implausible values: NUMBER_KILLED differs from the sum of PARTY_NUMBER_KILLED over the crash's parties
- Impossible or implausible values: DAY_OF_WEEK does not match the weekday of COLLISION_DATE
- Impossible or implausible values: ACCIDENT_YEAR does not match the year of COLLISION_DATE
- Impossible or implausible values: PROC_DATE (last change to the case) earlier than COLLISION_DATE
- Dates outside the stated period: COLLISION_DATE missing, not a date, or outside 2016-09-01 to 2025-05-31
- Dates outside the stated period: COLLISION_DATE on a Saturday or Sunday (the download was Monday-Friday)

### Duplicated identifiers

No problems of this kind found.

### Impossible or implausible values

**1. Driver (PARTY_TYPE 1) younger than 15 (too young to hold even a learner's permit)** — 2,558 drivers.

Example rows:

| file | row | PARTY_TYPE | PARTY_AGE | STWD_VEHICLE_TYPE | PARTY_SEX |
|---|---|---|---|---|---|
| calaveras_merged_crashes_parties_victims.csv | 1176 | 1 | 2 | A | F |
| lake_merged_crashes_parties_victims.csv | 63 | 1 | 12 | - | M |
| mendocino_merged_crashes_parties_victims.csv | 87 | 1 | 14 | A | F |

**2. VEHICLE_YEAR before 1900 or more than one year after the crash year (9999 = not stated excluded)** — 135 parties.

Example rows:

| file | row | ACCIDENT_YEAR | VEHICLE_YEAR | STWD_VEHICLE_TYPE |
|---|---|---|---|---|
| contra_costa_merged_crashes_parties_victims.csv | 48339 | 2019 | 2200 | C |
| fresno_merged_crashes_parties_victims.csv | 46601 | 2023 | 2026 | A |
| merced_merged_crashes_parties_victims.csv | 20622 | 2023 | 2041 | D |

**3. COLLISION_TIME is the unknown code 2500-2559 (documented, but these crashes cannot be put in a time window)** — 2,067 crashes.

Example rows:

| file | row | COLLISION_DATE | COLLISION_TIME |
|---|---|---|---|
| plumas_merged_crashes_parties_victims.csv | 150 | 2017-07-06 | 2500 |
| santa_cruz_merged_crashes_parties_victims.csv | 319 | 2016-12-06 | 2500 |
| tuolumne_merged_crashes_parties_victims.csv | 600 | 2017-07-28 | 2500 |

**4. COUNT_PED_KILLED or COUNT_PED_INJURED above 1 (dictionary says 0 or 1 per crash)** — 3,213 crashes.

Example rows:

| file | row | COUNT_PED_KILLED | COUNT_PED_INJURED | PEDESTRIAN_ACCIDENT |
|---|---|---|---|---|
| contra_costa_merged_crashes_parties_victims.csv | 251 | 0 | 2 | Y |
| imperial_merged_crashes_parties_victims.csv | 57 | 0 | 2 | Y |
| inyo_merged_crashes_parties_victims.csv | 135 | 0 | 2 | Y |

**5. PARTY_COUNT differs from the number of parties in the file for that crash** — 1 crash.

Example rows:

| file | row | PARTY_COUNT | n_parties |
|---|---|---|---|
| los_angeles_merged_crashes_parties_victims.csv | 474564 | (blank) | 2 |

**6. LATITUDE/LONGITUDE outside California (32.5 to 42.1 N, 124.5 to 114.1 W); values not shown for privacy** — 1 crash.

Example rows:

| file | row | COUNTY |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 46899 | ALAMEDA |

The coordinates are hidden; open the file at the row shown to see them.

**7. POINT_Y/POINT_X outside California (32.5 to 42.1 N, 124.5 to 114.1 W); values not shown for privacy** — 120 crashes.

Example rows:

| file | row | COUNTY |
|---|---|---|
| modoc_merged_crashes_parties_victims.csv | 14 | MODOC |
| napa_merged_crashes_parties_victims.csv | 2669 | NAPA |
| san_benito_merged_crashes_parties_victims.csv | 1733 | SAN BENITO |

The coordinates are hidden; open the file at the row shown to see them.

**8. The officer's GPS point (LATITUDE/LONGITUDE) and SafeTREC's geocoded point (POINT_Y/POINT_X) for the same crash are more than 0.5 degree (about 35 miles) apart, so at least one is wrong; values not shown** — 6,210 crashes.

Example rows:

| file | row | COUNTY | CITY |
|---|---|---|---|
| marin_merged_crashes_parties_victims.csv | 96 | MARIN | SAN RAFAEL |
| nevada_merged_crashes_parties_victims.csv | 404 | NEVADA | UNINCORPORATED |
| sonoma_merged_crashes_parties_victims.csv | 3202 | SONOMA | ROHNERT PARK |

The coordinates are hidden; open the file at the row shown to see them.

**9. DISTANCE from the intersection negative or over 52,800 feet (10 miles)** — 254 crashes.

Example rows:

| file | row | DISTANCE | DIRECTION |
|---|---|---|---|
| riverside_merged_crashes_parties_victims.csv | 42399 | 79200.00 | N |
| sonoma_merged_crashes_parties_victims.csv | 12372 | 2640000.00 | S |
| trinity_merged_crashes_parties_victims.csv | 195 | 58080.00 | S |

### Categories written more than one way

**10. Missing value written as the text NA (other files leave the cell blank); count is rows with at least one NA cell** — 116,511 rows.

Example rows:

| file | row | DIRECTION | STATE_HWY_IND | VICTIM_NUMBER |
|---|---|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | NA (text) | Y | NA (text) |
| alameda_merged_crashes_parties_victims.csv | 3 | NA (text) | Y | 1 |
| alameda_merged_crashes_parties_victims.csv | 4 | NA (text) | N | NA (text) |

**11. CHP_VEHTYPE_AT_FAULT: 'not stated' or 'none' written both as - (135,829 rows) and as blank (115,217 rows)** — 251,046 rows.

Example rows:

| file | row | CHP_VEHTYPE_AT_FAULT |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 84 | - |
| amador_merged_crashes_parties_victims.csv | 39 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 85 | - |

**12. INATTENTION: 'not stated' or 'none' written both as - (28,667 rows) and as blank (2,623,551 rows)** — 2,652,218 rows.

Example rows:

| file | row | INATTENTION |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 110 | - |
| alpine_merged_crashes_parties_victims.csv | 2 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 815 | - |

**13. MOVE_PRE_ACC: 'not stated' or 'none' written both as - (67,719 rows) and as blank (6 rows)** — 67,725 rows.

Example rows:

| file | row | MOVE_PRE_ACC |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 106 | - |
| humboldt_merged_crashes_parties_victims.csv | 5317 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 192 | - |

**14. OAF_VIOLATION_CODE: 'not stated' or 'none' written both as - (2,524,411 rows) and as blank (159,958 rows)** — 2,684,369 rows.

Example rows:

| file | row | OAF_VIOLATION_CODE |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | - |
| alpine_merged_crashes_parties_victims.csv | 12 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 3 | - |

**15. PARTY_DRUG_PHYSICAL: 'not stated' or 'none' written both as - (2,370,454 rows) and as blank (5,994 rows)** — 2,376,448 rows.

Example rows:

| file | row | PARTY_DRUG_PHYSICAL |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | - |
| butte_merged_crashes_parties_victims.csv | 111 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 3 | - |

**16. PCF_CODE_OF_VIOL: 'not stated' or 'none' written both as - (2,684,120 rows) and as blank (58 rows)** — 2,684,178 rows.

Example rows:

| file | row | PCF_CODE_OF_VIOL |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | - |
| contra_costa_merged_crashes_parties_victims.csv | 34168 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 3 | - |

**17. PCF_VIOL_SUBSECTION: 'not stated' or 'none' written both as - (6 rows) and as blank (1,513,708 rows)** — 1,513,714 rows.

Example rows:

| file | row | PCF_VIOL_SUBSECTION |
|---|---|---|
| los_angeles_merged_crashes_parties_victims.csv | 525816 | - |
| alpine_merged_crashes_parties_victims.csv | 2 | (blank) |
| alpine_merged_crashes_parties_victims.csv | 3 | (blank) |

**18. PED_ACTION: 'not stated' or 'none' written both as - (3,580 rows) and as blank (21 rows)** — 3,601 rows.

Example rows:

| file | row | PED_ACTION |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 1200 | - |
| butte_merged_crashes_parties_victims.csv | 10123 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 1201 | - |

**19. POSTMILE_PREFIX: 'not stated' or 'none' written both as - (74,287 rows) and as blank (2,492,953 rows)** — 2,567,240 rows.

Example rows:

| file | row | POSTMILE_PREFIX |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | - |
| alpine_merged_crashes_parties_victims.csv | 2 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 3 | - |

**20. RAMP_INTERSECTION: 'not stated' or 'none' written both as - (38,176 rows) and as blank (2,590,946 rows)** — 2,629,122 rows.

Example rows:

| file | row | RAMP_INTERSECTION |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 6 | - |
| alpine_merged_crashes_parties_victims.csv | 2 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 7 | - |

**21. ROUTE_SUFFIX: 'not stated' or 'none' written both as - (93,319 rows) and as blank (2,590,792 rows)** — 2,684,111 rows.

Example rows:

| file | row | ROUTE_SUFFIX |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | - |
| alpine_merged_crashes_parties_victims.csv | 2 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 3 | - |

**22. VEHICLE_MAKE: 'not stated' or 'none' written both as - (651,533 rows) and as blank (36 rows)** — 651,569 rows.

Example rows:

| file | row | VEHICLE_MAKE |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 3 | - |
| del_norte_merged_crashes_parties_victims.csv | 1026 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 14 | - |

**23. VICTIM_EJECTED: 'not stated' or 'none' written both as - (54,874 rows) and as blank (6 rows)** — 54,880 rows.

Example rows:

| file | row | VICTIM_EJECTED |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 99 | - |
| alpine_merged_crashes_parties_victims.csv | 9 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 156 | - |

**24. VICTIM_SAFETY_EQUIP_1: 'not stated' or 'none' written both as - (125,252 rows) and as blank (8 rows)** — 125,260 rows.

Example rows:

| file | row | VICTIM_SAFETY_EQUIP_1 |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 3 | - |
| alpine_merged_crashes_parties_victims.csv | 9 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 5 | - |

**25. VICTIM_SAFETY_EQUIP_2: 'not stated' or 'none' written both as - (153,128 rows) and as blank (19 rows)** — 153,147 rows.

Example rows:

| file | row | VICTIM_SAFETY_EQUIP_2 |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 3 | - |
| alpine_merged_crashes_parties_victims.csv | 9 | (blank) |
| alameda_merged_crashes_parties_victims.csv | 5 | - |

**26. VICTIM_DEGREE_OF_INJURY uses the old codes 2/3/4; the dictionary says these mean the same as the new codes 5/6/7, which also appear** — 685,867 rows.

Example rows:

| file | row | ACCIDENT_YEAR | VICTIM_DEGREE_OF_INJURY |
|---|---|---|---|
| alpine_merged_crashes_parties_victims.csv | 2 | 2016 | 3 |
| fresno_merged_crashes_parties_victims.csv | 4 | 2017 | 3 |
| san_francisco_merged_crashes_parties_victims.csv | 30 | 2017 | 4 |

**27. SP_INFO_2 (cell phone) uses the old letter codes B/C/D alongside the newer number codes 1-4** — 25,900 parties.

Example rows:

| file | row | ACCIDENT_YEAR | SP_INFO_2 |
|---|---|---|---|
| humboldt_merged_crashes_parties_victims.csv | 6546 | 2021 | D |
| madera_merged_crashes_parties_victims.csv | 766 | 2019 | D |
| merced_merged_crashes_parties_victims.csv | 20326 | 2022 | D |

**28. INATTENTION uses P (cell phone, form before 7/03) alongside A/B (cell phone handheld/handsfree)** — 3 parties.

Example rows:

| file | row | ACCIDENT_YEAR | INATTENTION |
|---|---|---|---|
| los_angeles_merged_crashes_parties_victims.csv | 113292 | 2017 | P |
| los_angeles_merged_crashes_parties_victims.csv | 191313 | 2018 | P |
| los_angeles_merged_crashes_parties_victims.csv | 344140 | 2021 | P |

**29. PCF_VIOL_SUBSECTION: placeholder values made only of punctuation besides - ('{': 1, '/': 2, '.': 4)** — 7 rows.

Example rows:

| file | row | PCF_VIOL_SUBSECTION |
|---|---|---|
| santa_clara_merged_crashes_parties_victims.csv | 12637 | . |
| kern_merged_crashes_parties_victims.csv | 7859 | / |
| fresno_merged_crashes_parties_victims.csv | 40211 | { |

**30. VEHICLE_MAKE: placeholder values made only of punctuation besides - ('.': 1, '/': 11, '???': 1, '????': 1, '________': 3)** — 17 rows.

Example rows:

| file | row | VEHICLE_MAKE |
|---|---|---|
| los_angeles_merged_crashes_parties_victims.csv | 537149 | / |
| san_bernardino_merged_crashes_parties_victims.csv | 108176 | ________ |
| alameda_merged_crashes_parties_victims.csv | 112556 | . |

**31. VEHICLE_MAKE: 319 makes appear in two or more versions that differ only by spaces, punctuation or letter case (e.g. FORD, FORD/, FORD /)** — 34,437 rows.

Example rows:

| file | row | VEHICLE_MAKE |
|---|---|---|
| los_angeles_merged_crashes_parties_victims.csv | 535618 | FORD / |
| los_angeles_merged_crashes_parties_victims.csv | 547528 | FORD/ |
| kern_merged_crashes_parties_victims.csv | 41506 | FORD; |

**32. VEHICLE_MAKE: the same make written as full names and abbreviations. TOYOTA: 51 spellings, e.g. TOYOTA (189,416), TOYT (126,302), TOYO (42,532), TOYOT (744); HONDA: 24 spellings, e.g. HONDA (155,032), HOND (103,584), HONDA / (68), HONDA MC (58); CHEVROLET: 34 spellings, e.g. CHEV (84,311), CHEVROLET (75,696), CHEVY (5,987), CHEVROLE (983); NISSAN: 23 spellings, e.g. NISSAN (85,196), NISS (62,519), NISSA (307), NISSAN / (25); DODGE: 21 spellings, e.g. DODGE (43,495), DODG (27,084), DODGE / (24), DODGE RAM (15); HYUNDAI: 17 spellings, e.g. HYUNDAI (31,056), HYUN (28,178), HYUND (198), HYUNDA (72); MERCEDES-BENZ: 21 spellings, e.g. MERCEDES-BENZ (22,787), MERZ (17,519), MERCEDES (573), MBZ (86); VOLKSWAGEN: 24 spellings, e.g. VOLKSWAGEN (17,280), VOLK (16,167), VOLKS (936), VW (929); LEXUS: 17 spellings, e.g. LEXUS (26,190), LEXS (15,969), LEXU (4,321), LEX (95); MAZDA: 12 spellings, e.g. MAZDA (17,625), MAZD (13,640), MAZD - MAZDA (9), MAZDA / (4); SUBARU: 14 spellings, e.g. SUBA (13,833), SUBARU (10,623), SUBAR (71), SUBA - SUBARU (5)** — 569,192 rows.

Example rows:

| file | row | VEHICLE_MAKE |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 102 | TOYOTA |
| alameda_merged_crashes_parties_victims.csv | 16 | TOYT |
| alameda_merged_crashes_parties_victims.csv | 296 | TOYO |

**33. Values with a space at the start or end, or made only of spaces (so 'X' and 'X ' count as different values): PRIMARY_RAMP (2,565,931), SECONDARY_RAMP (2,548,725), OAF_VIOL_CAT (2,414,436), ROUTE_SUFFIX (186,951), COLLISION_TIME (169,133), CHP_VEHTYPE_AT_FAULT (130,093), POSTMILE_PREFIX (120,418), PCF_VIOL_CATEGORY (12,688), VEHICLE_MAKE (9,522), BEAT_NUMBER (3,170), REPORTING_DISTRICT (2,235), OFFICER_ID (104), PCF_CODE_OF_VIOL (56), PED_ACTION (21), VICTIM_SAFETY_EQUIP_2 (19), VICTIM_SAFETY_EQUIP_1 (7), VICTIM_EJECTED (6), MOVE_PRE_ACC (6)** — 8,163,521 cells.

Example rows:

| file | row | column | value |
|---|---|---|---|
| alpine_merged_crashes_parties_victims.csv | 210 | COLLISION_TIME | '805 ' |
| alpine_merged_crashes_parties_victims.csv | 205 | ROUTE_SUFFIX | ' ' |
| alpine_merged_crashes_parties_victims.csv | 205 | POSTMILE_PREFIX | ' ' |

### Dates outside the stated period

No problems of this kind found.

### Columns stored as the wrong type

**34. BEAT_NUMBER is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 8 of 58 files, which drops the zeros** — 9,124 rows.

Example rows:

| file | row | BEAT_NUMBER |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv | 2 | (hidden) |
| alpine_merged_crashes_parties_victims.csv | 3 | (hidden) |
| alpine_merged_crashes_parties_victims.csv | 4 | (hidden) |

**35. CASE_ID is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 1 of 58 files, which drops the zeros** — 2 rows.

Example rows:

| file | row | CASE_ID |
|---|---|---|
| san_diego_merged_crashes_parties_victims.csv | 189996 | (hidden) |
| san_diego_merged_crashes_parties_victims.csv | 189997 | (hidden) |

**36. CHP_VEH_TYPE_TOWED is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 48 of 58 files, which drops the zeros** — 1,138 rows.

Example rows:

| file | row | CHP_VEH_TYPE_TOWED |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 79 | 07 |
| alameda_merged_crashes_parties_victims.csv | 2240 | 01 |
| alameda_merged_crashes_parties_victims.csv | 4185 | 01 |

**37. CHP_VEH_TYPE_TOWING is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 58 of 58 files, which drops the zeros** — 2,061,443 rows.

Example rows:

| file | row | CHP_VEH_TYPE_TOWING |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | 01 |
| alameda_merged_crashes_parties_victims.csv | 6 | 01 |
| alameda_merged_crashes_parties_victims.csv | 7 | 01 |

**38. CNTY_CITY_LOC is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 9 of 58 files, which drops the zeros** — 201,367 rows.

Example rows:

| file | row | CNTY_CITY_LOC |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | 0112 |
| alameda_merged_crashes_parties_victims.csv | 3 | 0112 |
| alameda_merged_crashes_parties_victims.csv | 4 | 0109 |

**39. COLLISION_TIME is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 58 of 58 files, which drops the zeros** — 506,744 rows.

Example rows:

| file | row | COLLISION_TIME |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 4 | 0345 |
| alameda_merged_crashes_parties_victims.csv | 5 | 0345 |
| alameda_merged_crashes_parties_victims.csv | 30 | 0556 |

**40. JURIS is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 10 of 58 files, which drops the zeros** — 102,303 rows.

Example rows:

| file | row | JURIS |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | 0112 |
| alameda_merged_crashes_parties_victims.csv | 3 | 0112 |
| alameda_merged_crashes_parties_victims.csv | 4 | 0109 |

**41. OFFICER_ID is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 12 of 58 files, which drops the zeros** — 22,617 rows.

Example rows:

| file | row | OFFICER_ID |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv | 2 | (hidden) |
| alpine_merged_crashes_parties_victims.csv | 3 | (hidden) |
| alpine_merged_crashes_parties_victims.csv | 4 | (hidden) |

**42. PCF_VIOL_CATEGORY is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 11 of 58 files, which drops the zeros** — 9,433 rows.

Example rows:

| file | row | PCF_VIOL_CATEGORY |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv | 2 | 03 |
| alpine_merged_crashes_parties_victims.csv | 3 | 03 |
| alpine_merged_crashes_parties_victims.csv | 4 | 09 |

**43. REPORTING_DISTRICT is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in 1 of 58 files, which drops the zeros** — 151 rows.

Example rows:

| file | row | REPORTING_DISTRICT |
|---|---|---|
| colusa_merged_crashes_parties_victims.csv | 2 | (hidden) |
| colusa_merged_crashes_parties_victims.csv | 3 | (hidden) |
| colusa_merged_crashes_parties_victims.csv | 4 | (hidden) |

**44. BEAT_NUMBER is read as a different type in different files: character (50 files); integer (8 files). Odd file(s): alpine, del_norte, lassen, mariposa, modoc** — 8 files.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv |  | integer |
| del_norte_merged_crashes_parties_victims.csv |  | integer |
| lassen_merged_crashes_parties_victims.csv |  | integer |

**45. CALTRANS_DISTRICT is read as a different type in different files: integer (54 files); logical (4 files). Odd file(s): alpine, mariposa, modoc, trinity** — 4 files.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv |  | logical |
| mariposa_merged_crashes_parties_victims.csv |  | logical |
| modoc_merged_crashes_parties_victims.csv |  | logical |

**46. CITY_DIVISION_LAPD is read as a different type in different files: character (1 files); logical (57 files). Odd file(s): los_angeles** — 1 file.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| los_angeles_merged_crashes_parties_victims.csv |  | character |

**47. JURIS is read as a different type in different files: character (1 files); integer (57 files). Odd file(s): sacramento** — 1 file.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| sacramento_merged_crashes_parties_victims.csv |  | character |

**48. OFFICER_ID is read as a different type in different files: character (46 files); integer (12 files). Odd file(s): alpine, del_norte, el_dorado, inyo, lassen** — 12 files.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv |  | integer |
| del_norte_merged_crashes_parties_victims.csv |  | integer |
| el_dorado_merged_crashes_parties_victims.csv |  | integer |

**49. PARTY_TYPE is read as a different type in different files: character (39 files); integer (19 files). Odd file(s): alpine, amador, calaveras, colusa, del_norte** — 19 files.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv |  | integer |
| amador_merged_crashes_parties_victims.csv |  | integer |
| calaveras_merged_crashes_parties_victims.csv |  | integer |

**50. PCF_VIOL_CATEGORY is read as a different type in different files: character (47 files); integer (11 files). Odd file(s): alpine, amador, glenn, inyo, lassen** — 11 files.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv |  | integer |
| amador_merged_crashes_parties_victims.csv |  | integer |
| glenn_merged_crashes_parties_victims.csv |  | integer |

**51. PEDESTRIAN_ACCIDENT is read as a different type in different files: character (57 files); logical (1 files). Odd file(s): sierra** — 1 file.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| sierra_merged_crashes_parties_victims.csv |  | logical |

**52. RAMP_INTERSECTION is read as a different type in different files: character (53 files); integer (1 files); logical (4 files). Odd file(s): alpine, mariposa, modoc, plumas, trinity** — 5 files.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv |  | logical |
| mariposa_merged_crashes_parties_victims.csv |  | logical |
| modoc_merged_crashes_parties_victims.csv |  | logical |

**53. REPORTING_DISTRICT is read as a different type in different files: character (52 files); integer (2 files); logical (4 files). Odd file(s): alpine, colusa, mariposa, modoc, trinity** — 6 files.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv |  | logical |
| colusa_merged_crashes_parties_victims.csv |  | integer |
| mariposa_merged_crashes_parties_victims.csv |  | logical |

**54. ROUTE_SUFFIX is read as a different type in different files: character (54 files); logical (4 files). Odd file(s): alpine, mariposa, modoc, trinity** — 4 files.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv |  | logical |
| mariposa_merged_crashes_parties_victims.csv |  | logical |
| modoc_merged_crashes_parties_victims.csv |  | logical |

**55. VICTIM_EJECTED is read as a different type in different files: character (57 files); integer (1 files). Odd file(s): sierra** — 1 file.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| sierra_merged_crashes_parties_victims.csv |  | integer |

**56. VICTIM_SEATING_POSITION is read as a different type in different files: character (55 files); integer (3 files). Odd file(s): alpine, sierra, trinity** — 3 files.

This is a whole-file problem, so the examples name files rather than rows.

Example rows:

| file | row | stored_as |
|---|---|---|
| alpine_merged_crashes_parties_victims.csv |  | integer |
| sierra_merged_crashes_parties_victims.csv |  | integer |
| trinity_merged_crashes_parties_victims.csv |  | integer |

**57. Category codes that R reads as numbers (averages of these would be meaningless): DAY_OF_WEEK, CHP_SHIFT, POPULATION, SPECIAL_COND, BEAT_TYPE, CHP_BEAT_CLASS, COLLISION_SEVERITY, CHP_ROAD_TYPE, CHP_VEH_TYPE_TOWING, CHP_VEH_TYPE_TOWED, VICTIM_ROLE, VICTIM_DEGREE_OF_INJURY** — 12 columns.

Example rows:

| file | row | DAY_OF_WEEK |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 22 | 1 |
| alameda_merged_crashes_parties_victims.csv | 18 | 5 |
| alameda_merged_crashes_parties_victims.csv | 19 | 5 |

**58. CASE_ID is an identifier but R reads it as a number (integer); 7- and 8-digit values** — 1 column.

Example rows:

| file | row | CASE_ID |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | (hidden) |
| alameda_merged_crashes_parties_victims.csv | 3 | (hidden) |
| alameda_merged_crashes_parties_victims.csv | 4 | (hidden) |

**59. COLLISION_DATE and PROC_DATE are written YYYY-MM-DD, while the dictionary says YYYYMMDD (R reads them as dates, which is fine)** — 2 columns.

Example rows:

| file | row | COLLISION_DATE |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 1094 | 2016-10-21 |
| alameda_merged_crashes_parties_victims.csv | 4337 | 2016-09-30 |
| alameda_merged_crashes_parties_victims.csv | 1762 | 2017-07-28 |

**60. COLLISION_TIME is a clock time stored as an HHMM number, so 0759 becomes 759 and minutes cannot be added or subtracted directly** — 1 column.

Example rows:

| file | row | COLLISION_TIME |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 1605 | 0759 |
| alameda_merged_crashes_parties_victims.csv | 221 | 0800 |
| alameda_merged_crashes_parties_victims.csv | 2033 | 0745 |

### Not explained by the data dictionary

**61. CONTROL_DEVICE has values the dictionary does not list: H (24), E (6), G (2)** — 32 rows.

Example rows:

| file | row | CONTROL_DEVICE |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 106825 | H |
| los_angeles_merged_crashes_parties_victims.csv | 481574 | E |
| san_bernardino_merged_crashes_parties_victims.csv | 57581 | G |

**62. INTERSECTION has values the dictionary does not list: - (17,700)** — 17,700 rows.

Example rows:

| file | row | INTERSECTION |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 844 | - |
| alameda_merged_crashes_parties_victims.csv | 845 | - |
| alameda_merged_crashes_parties_victims.csv | 846 | - |

**63. MOVE_PRE_ACC has values the dictionary does not list: 0 (4), 4 (1)** — 5 rows.

Example rows:

| file | row | MOVE_PRE_ACC |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 62529 | 0 |
| sacramento_merged_crashes_parties_victims.csv | 86742 | 4 |
| madera_merged_crashes_parties_victims.csv | 8235 | 0 |

**64. OAF_VIOL_CAT has values the dictionary does not list: - (2,524,412)** — 2,524,412 rows.

Example rows:

| file | row | OAF_VIOL_CAT |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | - |
| alameda_merged_crashes_parties_victims.csv | 3 | - |
| alameda_merged_crashes_parties_victims.csv | 4 | - |

**65. PCF_CODE_OF_VIOL has values the dictionary does not list: 2 (4), D (2)** — 6 rows.

Example rows:

| file | row | PCF_CODE_OF_VIOL |
|---|---|---|
| kern_merged_crashes_parties_victims.csv | 51875 | 2 |
| los_angeles_merged_crashes_parties_victims.csv | 371785 | D |
| kern_merged_crashes_parties_victims.csv | 51876 | 2 |

**66. PRIMARY_RAMP has values the dictionary does not list: - (2,682,358), TO (140), FR (126), CO (126), CN (53), TR (14)** — 2,682,817 rows.

Example rows:

| file | row | PRIMARY_RAMP |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | - |
| alameda_merged_crashes_parties_victims.csv | 13789 | TO |
| alameda_merged_crashes_parties_victims.csv | 4656 | FR |

**67. ROAD_SURFACE has values the dictionary does not list: H (114), Q (2)** — 116 rows.

Example rows:

| file | row | ROAD_SURFACE |
|---|---|---|
| contra_costa_merged_crashes_parties_victims.csv | 38099 | H |
| los_angeles_merged_crashes_parties_victims.csv | 446665 | Q |
| contra_costa_merged_crashes_parties_victims.csv | 38100 | H |

**68. SECONDARY_RAMP has values the dictionary does not list: - (2,664,358), TO (261), FR (256), CN (110), CO (105), TR (42)** — 2,665,132 rows.

Example rows:

| file | row | SECONDARY_RAMP |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 2 | - |
| contra_costa_merged_crashes_parties_victims.csv | 15076 | TO |
| alameda_merged_crashes_parties_victims.csv | 29615 | FR |

**69. SIDE_OF_HWY has values the dictionary does not list: R (154,837), L (120,091)** — 274,928 rows.

Example rows:

| file | row | SIDE_OF_HWY |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 14 | R |
| alameda_merged_crashes_parties_victims.csv | 18 | L |
| alameda_merged_crashes_parties_victims.csv | 15 | R |

**70. VICTIM_EJECTED has values the dictionary does not list: 9 (16), n (15), o (13), g (10), y (5), 4 (3), O (3), . (2), p (2), w (1), 6 (1), N (1), b (1), ` (1), D (1), 8 (1), X (1), 5 (1), I (1), s (1), c (1), L (1)** — 82 rows.

Example rows:

| file | row | VICTIM_EJECTED |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 13911 | 9 |
| contra_costa_merged_crashes_parties_victims.csv | 48936 | n |
| los_angeles_merged_crashes_parties_victims.csv | 290532 | o |

**71. VICTIM_SAFETY_EQUIP_1 has values the dictionary does not list: 1 (17), 0 (15), 3 (10), Z (10), O (6), I (5), , (4), 2 (3), 6 (3), 4 (2), ; (2)** — 77 rows.

Example rows:

| file | row | VICTIM_SAFETY_EQUIP_1 |
|---|---|---|
| los_angeles_merged_crashes_parties_victims.csv | 298317 | 1 |
| alameda_merged_crashes_parties_victims.csv | 28206 | 0 |
| contra_costa_merged_crashes_parties_victims.csv | 54810 | 3 |

**72. VICTIM_SAFETY_EQUIP_2 has values the dictionary does not list: Z (97), 0 (45), 1 (7), O (7), 4 (1), I (1), + (1)** — 159 rows.

Example rows:

| file | row | VICTIM_SAFETY_EQUIP_2 |
|---|---|---|
| contra_costa_merged_crashes_parties_victims.csv | 36745 | Z |
| alameda_merged_crashes_parties_victims.csv | 81231 | 0 |
| alameda_merged_crashes_parties_victims.csv | 95923 | 1 |

**73. Columns not in the dictionary under their own name: WEATHER_2 (the dictionary has WEATHER2)** — 1 column.

Example rows:

| file | row | WEATHER_2 |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 304 | B |
| alameda_merged_crashes_parties_victims.csv | 105 | C |
| alameda_merged_crashes_parties_victims.csv | 1065 | F |

**74. Columns the dictionary lists with an empty definition (UNDOCUMENTED): CITY, COUNTY** — 2 columns.

Example rows:

| file | row | CITY |
|---|---|---|
| los_angeles_merged_crashes_parties_victims.csv | 2 | LOS ANGELES |
| alameda_merged_crashes_parties_victims.csv | 14 | UNINCORPORATED |
| san_diego_merged_crashes_parties_victims.csv | 9 | SAN DIEGO |

**75. Columns the dictionary explains only as 'Deprecated' (no longer maintained, no current meaning or values): POPULATION, CITY_DIVISION_LAPD, CALTRANS_COUNTY, CALTRANS_DISTRICT, STATE_ROUTE, ROUTE_SUFFIX, POSTMILE_PREFIX, POSTMILE, LOCATION_TYPE, RAMP_INTERSECTION, CHP_ROAD_TYPE** — 11 columns.

Example rows:

| file | row | POPULATION |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 32 | 4 |
| alameda_merged_crashes_parties_victims.csv | 4 | 7 |
| alameda_merged_crashes_parties_victims.csv | 14 | 9 |

**76. LONGITUDE values are negative, but the dictionary says 'There is no minus sign' (values not shown for privacy)** — 1,652,157 rows.

Example rows:

| file | row | LONGITUDE |
|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 11 | (hidden) |
| alameda_merged_crashes_parties_victims.csv | 12 | (hidden) |
| alameda_merged_crashes_parties_victims.csv | 13 | (hidden) |

The coordinates are hidden; open the file at the row shown to see them.

