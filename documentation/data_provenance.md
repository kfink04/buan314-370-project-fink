# Data provenance

Written by `scripts/01_get_raw_data.R` on 2026-12-07 15:15:06 PST (R 4.6.1).

## Source

- **Data:** Statewide Integrated Traffic Records System (SWITRS) crash data, accessed through the Transportation Injury Mapping System (TIMS).
- **Publisher:** Safe Transportation Research and Education Center (SafeTREC), University of California, Berkeley, from crash reports compiled by the California Highway Patrol.
- **Landing page:** https://tims.berkeley.edu
- **File address:** none. TIMS has no fixed file link: the Crashes, Parties and Victims CSVs are created by a query in the SWITRS Query & Map tool after a free sign-in.
- **Data dictionary:** https://tims.berkeley.edu/help/crashdata/switrs-codebook.php
- **Row count stated by the publisher:** not stated (the TIMS pages give no row or crash totals).

## Manual download steps (the data cannot be downloaded by a script)

1. Go to https://tims.berkeley.edu and click **Sign In** (create a free account first with **Create Account** if needed; accounts are approved instantly).
2. Open **SWITRS Query & Map**.
3. Date: 09/01/2016 to 05/31/2025. County: one county. City: All. State Route: blank.
4. Under optional filters, choose **Day of Week** and select 1 - Monday, 2 - Tuesday, 3 - Wednesday, 4 - Thursday, 5 - Friday. Leave all other filters empty.
5. Run the query, then click **Download** and save the **Crashes**, **Parties** and **Victims** CSV files (TIMS names them Crashes.csv, Parties.csv and Victims.csv; rename each county's set, e.g. alpine_Crashes.csv) into data/downloads.
6. Repeat steps 3-5 for each of the 58 counties.
7. Run `Rscript scripts/00_merge_tims_county.R` to merge them into data/raw/<county>_merged_crashes_parties_victims.csv.
8. Run this script again.

For this project, Claude downloaded Crashes.csv, Parties.csv and Victims.csv for each of the 58 counties with these settings and merged each county's three files into one file in the chat "Merging CSVs in R by case_id". The downloaded data cover crashes from September 1, 2016 to May 31, 2025; Claude made the merged county files November 30 - December 2, 2026 (Pacific time). `scripts/00_merge_tims_county.R` reproduces the merge.

## Data dictionary file

| File | Bytes | MD5 checksum | Status this run |
|---|---|---|---|
| switrs-codebook.php | 104,320 | `ba6f2062b5291078122f7b245a7b03d2` | downloaded 2026-12-07 15:15:06 PST |

## Data files

- Files: 58 (one per county)
- Total rows: 2,684,376 (one row = one victim of one party in one crash)
- Columns: 121 in every file
- Total size: 1,020,766,489 bytes

| File | Bytes | MD5 checksum | Rows | Columns |
|---|---|---|---|---|
| alameda_merged_crashes_parties_victims.csv | 48,570,253 | `adf9fd27f2b0c551c8d12646932b7cae` | 116,511 | 121 |
| alpine_merged_crashes_parties_victims.csv | 126,884 | `a0754b88734ae50691f686fef962330f` | 305 | 121 |
| amador_merged_crashes_parties_victims.csv | 862,452 | `da85400bddd6921005a1225905fe40de` | 2,189 | 121 |
| butte_merged_crashes_parties_victims.csv | 4,624,379 | `2c0cc02852b71bda807521b2dee0028a` | 12,304 | 121 |
| calaveras_merged_crashes_parties_victims.csv | 969,059 | `05e75aef74ae802244d9659e888e0ffa` | 2,439 | 121 |
| colusa_merged_crashes_parties_victims.csv | 540,747 | `1cc841792c7cdd6dd729b562c07a212c` | 1,402 | 121 |
| contra_costa_merged_crashes_parties_victims.csv | 21,968,451 | `56817692b96489f44a927bc99c835cbf` | 57,381 | 121 |
| del_norte_merged_crashes_parties_victims.csv | 607,206 | `bc478be0b1d4a1065824b139481afb0a` | 1,519 | 121 |
| el_dorado_merged_crashes_parties_victims.csv | 2,908,445 | `804798d3ca7408993a9981989edb3bdc` | 7,317 | 121 |
| fresno_merged_crashes_parties_victims.csv | 18,777,365 | `f8df561a61148a499df51beb73996d1f` | 48,600 | 121 |
| glenn_merged_crashes_parties_victims.csv | 578,711 | `a405c6905e5115328e990ad9f3b6b0e6` | 1,480 | 121 |
| humboldt_merged_crashes_parties_victims.csv | 2,844,896 | `187b5dc5540d28392e80669c0e181df7` | 7,392 | 121 |
| imperial_merged_crashes_parties_victims.csv | 2,864,473 | `ee10a6e1d45de075d068ebf8b662cea2` | 7,456 | 121 |
| inyo_merged_crashes_parties_victims.csv | 474,418 | `56568bd27630b4540fa53720095d75c0` | 1,208 | 121 |
| kern_merged_crashes_parties_victims.csv | 21,727,251 | `0fc74897f5edf0a20138254b3a7b5809` | 56,359 | 121 |
| kings_merged_crashes_parties_victims.csv | 3,377,334 | `284a06daa4a9f94609155e28549a8d45` | 8,812 | 121 |
| lake_merged_crashes_parties_victims.csv | 1,534,541 | `7163b770dca0c1a89a48eb59ec7b1908` | 3,991 | 121 |
| lassen_merged_crashes_parties_victims.csv | 478,308 | `14b76a56b82c62ca9469f4169a629ab5` | 1,218 | 121 |
| los_angeles_merged_crashes_parties_victims.csv | 303,992,191 | `230f2a288b813574b69e8812c5f8db2d` | 804,131 | 121 |
| madera_merged_crashes_parties_victims.csv | 3,921,705 | `fef58c5848c1a6d8cb4d215e1f96e0a5` | 10,211 | 121 |
| marin_merged_crashes_parties_victims.csv | 5,407,743 | `979c53a370f9edfcd6106dcd03983282` | 14,098 | 121 |
| mariposa_merged_crashes_parties_victims.csv | 316,052 | `4fca7391f568e69ab240c1aa01bfbf92` | 797 | 121 |
| mendocino_merged_crashes_parties_victims.csv | 1,706,262 | `a6d12856c901a3586318d201b8658296` | 4,420 | 121 |
| merced_merged_crashes_parties_victims.csv | 8,482,541 | `54fdcd229875b822d6a30b2601f32c24` | 22,696 | 121 |
| modoc_merged_crashes_parties_victims.csv | 172,042 | `3a583e4ef973642657c69fc73a2d1a93` | 431 | 121 |
| mono_merged_crashes_parties_victims.csv | 339,216 | `94db3ef8b13611e07f2b6e38cb009181` | 853 | 121 |
| monterey_merged_crashes_parties_victims.csv | 9,667,599 | `c5e53fbfae0c34205ce9c8cb760bf065` | 25,942 | 121 |
| napa_merged_crashes_parties_victims.csv | 3,552,949 | `4dab1d2e2f16766e03e06d1337afcd95` | 9,596 | 121 |
| nevada_merged_crashes_parties_victims.csv | 1,746,219 | `873cc17bbdeb320047c61a42354e7a94` | 4,468 | 121 |
| orange_merged_crashes_parties_victims.csv | 77,021,245 | `ffe4e0a98257732891bf7b65f74449c5` | 205,471 | 121 |
| placer_merged_crashes_parties_victims.csv | 8,656,997 | `0eddac27bc703dd3b657d8985f540d88` | 22,768 | 121 |
| plumas_merged_crashes_parties_victims.csv | 385,405 | `c4099813917b6fb304d5097e7b9d6c30` | 961 | 121 |
| riverside_merged_crashes_parties_victims.csv | 61,185,886 | `da330e89c73017f4acda4047af27817a` | 158,779 | 121 |
| sacramento_merged_crashes_parties_victims.csv | 48,683,530 | `e02d7b8485d89064bb95b87a9d4da97d` | 129,873 | 121 |
| san_benito_merged_crashes_parties_victims.csv | 1,574,049 | `3a5e6c36978dc5c432e549cdb1fae6fa` | 4,120 | 121 |
| san_bernardino_merged_crashes_parties_victims.csv | 62,304,680 | `a63f1d374ab29e9aee482612d998b1c5` | 163,220 | 121 |
| san_diego_merged_crashes_parties_victims.csv | 76,869,496 | `b40210e885c65a9e5b36e9890b1531d4` | 207,629 | 121 |
| san_francisco_merged_crashes_parties_victims.csv | 19,448,073 | `574548a15ddb191f238049cc7d23e0d2` | 53,359 | 121 |
| san_joaquin_merged_crashes_parties_victims.csv | 24,289,522 | `fffdfcf4adee267d93c34f0167eabb7f` | 62,908 | 121 |
| san_luis_obispo_merged_crashes_parties_victims.csv | 5,560,148 | `e17037bfc96f4178a31e995571679305` | 14,096 | 121 |
| san_mateo_merged_crashes_parties_victims.csv | 15,317,345 | `e6e703fedb70a34d375609f6237284e0` | 39,722 | 121 |
| santa_barbara_merged_crashes_parties_victims.csv | 10,559,662 | `d55aa187d579e9fbf653a80cda26949b` | 27,075 | 121 |
| santa_clara_merged_crashes_parties_victims.csv | 39,201,634 | `c5f87d12144d1d0148e14563a6cc87bf` | 104,118 | 121 |
| santa_cruz_merged_crashes_parties_victims.csv | 5,423,792 | `d4a6fe47c10b6940591f681a1bb7be59` | 14,230 | 121 |
| shasta_merged_crashes_parties_victims.csv | 3,661,764 | `3fedc2395b1102a3de879e4e147ea779` | 9,795 | 121 |
| sierra_merged_crashes_parties_victims.csv | 96,202 | `cc75370becfd3cc4507e687d209bf97f` | 237 | 121 |
| siskiyou_merged_crashes_parties_victims.csv | 873,951 | `66a59db96c53275ca7b64b6a35a62b94` | 2,225 | 121 |
| solano_merged_crashes_parties_victims.csv | 11,140,937 | `8c08b5fc9ddfaf2790e9f5f8970b8279` | 29,174 | 121 |
| sonoma_merged_crashes_parties_victims.csv | 10,873,084 | `7c11dc155e6c80cc7c38eaafe77b1f61` | 28,682 | 121 |
| stanislaus_merged_crashes_parties_victims.csv | 18,744,584 | `a7502783a461576ac1d39a14cf962a5b` | 49,428 | 121 |
| sutter_merged_crashes_parties_victims.csv | 2,865,860 | `5cb558f1869b8b7b4c6aff2721b604bb` | 7,874 | 121 |
| tehama_merged_crashes_parties_victims.csv | 1,322,992 | `5ea66a28280b73e0cb97b64c2253b672` | 3,414 | 121 |
| trinity_merged_crashes_parties_victims.csv | 357,214 | `63eee46e07425a076f0198784d981557` | 905 | 121 |
| tulare_merged_crashes_parties_victims.csv | 10,851,033 | `0e206cadbba653cc1d13aed317b7adc2` | 28,712 | 121 |
| tuolumne_merged_crashes_parties_victims.csv | 1,593,847 | `da2066d34832222ddddfaa6831f95896` | 4,027 | 121 |
| ventura_merged_crashes_parties_victims.csv | 21,467,184 | `343d6e104f0e5d2dc29250e4d79eebc2` | 56,929 | 121 |
| yolo_merged_crashes_parties_victims.csv | 5,319,801 | `b7c5b137c0e0bd67d571c7741c2b91ca` | 13,969 | 121 |
| yuba_merged_crashes_parties_victims.csv | 1,976,880 | `22e385f4f236a8a4bf1e106683863a15` | 5,150 | 121 |

## Course provenance fields

Each field points to the publisher's page that supports it. Quotes are kept short; other entries are paraphrased with the page given.

### Source and publisher
- **Data set:** Statewide Integrated Traffic Records System (SWITRS) crash data, accessed through the Transportation Injury Mapping System (TIMS).
- **Collected by:** the California Highway Patrol (CHP). The SWITRS Overview says: "SWITRS contains all crashes that were reported to CHP by local and governmental agencies." It also says SWITRS is collected and maintained by CHP. Source: https://tims.berkeley.edu/help/crashdata/switrs.php
- **Published by:** Safe Transportation Research and Education Center (SafeTREC), University of California, Berkeley, which geocodes SWITRS and distributes it through TIMS. Source: https://tims.berkeley.edu/about.php (History; Terms of use)

### Address and date
- **Landing page:** https://tims.berkeley.edu
- **Tool used:** SWITRS Query & Map, described at https://tims.berkeley.edu/help/tools/analysis/query-and-map.php as a step-by-step workflow to retrieve SWITRS crash data and apply filters.
- **File address:** none. The CSV files are created by a query in the tool after sign-in; there is no fixed file link.
- **Date and time downloaded:** Monday, November 30, 2026, Pacific time, starting with Alameda (requested at about 6:05 PM), the first of the 58 counties (Katie's record of the chat "Merging CSVs in R by case_id"). The merged files' own dates, in Pacific time, are Alameda 6:06 PM and Alpine 6:13 PM on November 30, and the other 56 counties between 1:21 PM and 2:28 PM on Wednesday, December 2, 2026. Each county's exact download time was not recorded.

### Version
- **What the publisher shows:** the Query & Map page displayed "2015 - 2026 Q2 is available (2025 - 2026 is provisional and subject to change.)" (text copied from the tool page by Katie on November 30, 2026).
- **How versions work:** TIMS updates its data every quarter (https://tims.berkeley.edu/help/general/faqs.php: "TIMS data is updated on a quarterly basis as crash reports are processed."). A year becomes final when SafeTREC processes it after CHP announces that year's SWITRS annual report; years before that are provisional (https://tims.berkeley.edu/help/crashdata/switrs.php, Final vs. provisional).
- **Extract date of the data downloaded:** probably the extract labelled "Crashes as of Sep 15, 2026 from CHP", the "Last Updated" line on the TIMS SWITRS Summary page (https://tims.berkeley.edu/tools/summary) in a copy saved in mid-October 2026. TIMS posts CHP's latest extract each quarter (https://tims.berkeley.edu/help/crashdata/switrs.php), so the next update was probably not out by November 30 to December 2. Not confirmed for the Query & Map download itself.
- **Which years were final or provisional at download:** 2016–2024 final; 2025 provisional. The SWITRS Overview (https://tims.berkeley.edu/help/crashdata/switrs.php, Final vs. provisional; version from late October 2026) says a year is final once SafeTREC processes it after CHP announces that year's report, and that CHP had not released the 2025 report, so 2025 and later are provisional. The 2025 data here are both partial-year (January–May) and incomplete.

### License and citation
- **Terms of use:** the About page says the terms are set out in its license agreement, that the data are provided as is, and that the data may not be used in connection with pending litigation. Source: https://tims.berkeley.edu/about.php (Terms of use; License Agreement)
- **Academic use and reposting:** Resolved by Katie from the TIMS pages. The About page asks anyone who publishes work, or uses TIMS datasets on a website or app, to acknowledge the source with the citation above (https://tims.berkeley.edu/about.php: "if you publish work or use the datasets obtained from TIMS on a website"). It also says "All material is copyrighted to UC Regents." and "The data on the site is provided AS IS." The FAQ says accounts are free and query results can be exported as CSV (https://tims.berkeley.edu/help/general/faqs.php). No TIMS page restricts academic use. This project cites TIMS on every output and posts no raw rows on GitHub, only scripts, documentation and results.
- **Citation requested by the publisher:** "Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center, University of California, Berkeley." Source: https://tims.berkeley.edu/about.php (Terms of use)
- **Suggested citation (publisher's form):** Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center, University of California, Berkeley.
- **Suggested citation for a course report (publisher's form plus access details; the additions are ours, not the publisher's):** Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center, University of California, Berkeley. SWITRS crash, party and victim data, California, September 1, 2016 – May 31, 2025. https://tims.berkeley.edu. Accessed November 30 – December 2, 2026.

### How obtained
- **Manual download:** a script could not be used, because TIMS needs a free sign-in and a point-and-click query (sign-in requirement: https://tims.berkeley.edu/help/general/faqs.php, Accounts). The exact clicks are listed in "Manual download steps" above.
- **Who downloaded and merged:** Claude downloaded Crashes.csv, Parties.csv and Victims.csv for each of the 58 counties with dates 09/01/2016 to 05/31/2025 and the Day of Week filter set to Monday to Friday, no other filters, and merged each county's three files in the chat "Merging CSVs in R by case_id" (Katie's account of the process; not on the publisher's pages).

### File facts
- See "Data dictionary file" and "Data files" above: name, size, MD5 checksum, rows and columns, written by `scripts/01_get_raw_data.R`. TIMS names the downloads Crashes.csv, Parties.csv and Victims.csv (Katie's account).

- **Can someone else get the same files?** Not byte for byte. The checksums in "Data files" above prove that a copy is identical to the files used in this project, so share them on request with the checksums for checking. A fresh TIMS download will not match them, for four reasons: TIMS replaces its data with CHP's latest extract each quarter (https://tims.berkeley.edu/help/general/faqs.php); provisional years such as 2025 gain crashes until CHP finalizes them (https://tims.berkeley.edu/help/crashdata/switrs.php); TIMS only keeps recent years, so 2016 may drop off (https://tims.berkeley.edu/about.php); and the merge's file formatting differs slightly (the Alameda file writes missing values as NA). A fresh download can still be checked against this project's totals with `scripts/00_check_raw_data.R`.
- **Row and column counts against the publisher's:** TIMS publishes no row, crash or column totals for a Query & Map download, so there is nothing to match. The counts here (2,684,376 rows, 121 columns, 1,121,400 crashes, 2,344,421 parties) come from the files themselves. Columns: 121 = 80 crash + 32 party + 9 victim columns after the merge keeps each shared column once.
- **Join check (predicted against actual rows):** the merge keeps one row per victim plus one row for each party with no victims, so the predicted row count is victims + parties without victims. Alpine: 268 victims + 37 parties without victims = 305 predicted, 305 actual; the merging chat also reported 188 crashes, 240 parties and 268 victims for Alpine. Alameda: 70,898 + 45,613 = 116,511 predicted, 116,511 actual (the chat reported 116,511 rows and 48,286 crashes). Statewide, every crash has exactly as many party rows as its own PARTY_COUNT field says, except one Los Angeles crash whose PARTY_COUNT is blank (it has 2 parties), so no party was lost or duplicated in the join.

### What it covers
- **One row in TIMS's tables:** the SWITRS Overview describes one line per crash in the CRASH table, one line per party in the PARTY table, and the VICTIM table as the persons associated with each party. Source: https://tims.berkeley.edu/help/crashdata/switrs.php (table structure)
- **One row in this project's files:** one victim of one party in one crash, after the merge (checked: CASE_ID + PARTY_NUMBER + VICTIM_NUMBER is unique).
- **Period:** crashes from September 1, 2016 to May 31, 2025, Monday to Friday (query settings).
- **Place:** California, all 58 counties. SWITRS is California's statewide crash records system (https://tims.berkeley.edu/help/tools/analysis/query-and-map.php, Overview).
- **Population:** fatal and injury crashes reported to CHP by local and governmental agencies. TIMS leaves out crashes with property damage only: per https://tims.berkeley.edu/help/Query_and_Map.php, "property damage only (PDO) crashes are not included".
- **How the publisher collected it:** crashes are reported to CHP by local and governmental agencies; SafeTREC takes CHP's extract each quarter and geocodes it (https://tims.berkeley.edu/help/crashdata/switrs.php; https://tims.berkeley.edu/help/general/faqs.php).

### Known limits
- **Property-damage-only crashes are missing** (https://tims.berkeley.edu/help/Query_and_Map.php; https://tims.berkeley.edu/help/crashdata/switrs-codebook.php, COLLISION_SEVERITY).
- **Provisional years are incomplete:** CHP data entry lags by 12 to 18 months, and the number of crashes in provisional years is expected to rise until CHP finalizes them (https://tims.berkeley.edu/help/crashdata/switrs.php). This affects January–May 2025 in this project.
- **Locations:** about 97% of crashes are geocoded by SafeTREC; when geocoding is not possible the POINT_X and POINT_Y fields stay blank, and officers' own GPS points are kept separately in LATITUDE and LONGITUDE (https://tims.berkeley.edu/help/crashdata/switrs.php).
- **Accuracy:** the About page warns that the information may contain mistakes, outdated or inconsistent information, that coordinates are not guaranteed, and that data and coordinates may be updated at any time (https://tims.berkeley.edu/about.php).
- **Repeated values:** in merged tables, crash and party details repeat once for each victim (https://tims.berkeley.edu/help/crashdata/switrs.php).
- **How long data stay available:** the About page limits access to recent years; the wording differs between copies (10 years of final data, or 11 years), so later downloads may not reach back to 2016 (https://tims.berkeley.edu/about.php).
- **Changes in definitions over time:** Resolved by Katie: the TIMS pages describe no changes in fields, coding or collection between 2016 and 2025, and do not mention CHP's move to its newer crash reporting system (CCRS). The project therefore treats the definitions as the same across the period, and lists this as a known limit: a change TIMS does not document could still affect the before-and-after comparison.
