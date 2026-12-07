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
