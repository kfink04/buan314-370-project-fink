## Course provenance fields

Each field points to the publisher's page that supports it. Quotes are kept short; other entries are paraphrased with the page given. **UNVERIFIED** means no support was found on the publisher's pages: fill it in yourself.

### Source and publisher
- **Data set:** Statewide Integrated Traffic Records System (SWITRS) crash data, accessed through the Transportation Injury Mapping System (TIMS).
- **Collected by:** the California Highway Patrol (CHP). The SWITRS Overview says: "SWITRS contains all crashes that were reported to CHP by local and governmental agencies." It also says SWITRS is collected and maintained by CHP. Source: https://tims.berkeley.edu/help/crashdata/switrs.php
- **Published by:** Safe Transportation Research and Education Center (SafeTREC), University of California, Berkeley, which geocodes SWITRS and distributes it through TIMS. Source: https://tims.berkeley.edu/about.php (History; Terms of use)

### Address and date
- **Landing page:** https://tims.berkeley.edu
- **Tool used:** SWITRS Query & Map, described at https://tims.berkeley.edu/help/tools/analysis/query-and-map.php as a step-by-step workflow to retrieve SWITRS crash data and apply filters.
- **File address:** none. The CSV files are created by a query in the tool after sign-in; there is no fixed file link.
- **Date and time downloaded:** UNVERIFIED. Not recorded. The merged county files are dated December 1–2, 2026 (file system dates), which is when they were created, not necessarily when TIMS was queried.

### Version
- **What the publisher shows:** the Query & Map page displayed "2015 - 2026 Q2 is available (2025 - 2026 is provisional and subject to change.)" (text copied from the tool page by Katie on November 30, 2026).
- **How versions work:** TIMS updates its data every quarter (https://tims.berkeley.edu/help/general/faqs.php: "TIMS data is updated on a quarterly basis as crash reports are processed."). A year becomes final when SafeTREC processes it after CHP announces that year's SWITRS annual report; years before that are provisional (https://tims.berkeley.edu/help/crashdata/switrs.php, Final vs. provisional).
- **Extract date of the data downloaded:** UNVERIFIED. The TIMS SWITRS Summary tool shows a "Crashes as of" date, but no date was recorded for the Query & Map extract used here.
- **Which years were final or provisional at download:** UNVERIFIED. The SWITRS Overview currently says 2025 and later are provisional; an older copy of the same page said 2024 and later.

### License and citation
- **Terms of use:** the About page says the terms are set out in its license agreement, that the data are provided as is, and that the data may not be used in connection with pending litigation. Source: https://tims.berkeley.edu/about.php (Terms of use; License Agreement)
- **Academic use and reposting:** UNVERIFIED. The terms found do not mention academic use or reposting. (Email to tims_info@berkeley.edu planned.)
- **Citation requested by the publisher:** "Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center, University of California, Berkeley." Source: https://tims.berkeley.edu/about.php (Terms of use)
- **Suggested citation (publisher's form):** Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center, University of California, Berkeley.
- **Suggested citation for a course report (publisher's form plus access details; the additions are ours, not the publisher's):** Transportation Injury Mapping System (TIMS), Safe Transportation Research and Education Center, University of California, Berkeley. SWITRS crash, party and victim data, California, September 1, 2016 – May 31, 2025. https://tims.berkeley.edu. Accessed [date: UNVERIFIED].

### How obtained
- **Manual download:** a script could not be used, because TIMS needs a free sign-in and a point-and-click query (sign-in requirement: https://tims.berkeley.edu/help/general/faqs.php, Accounts). The exact clicks are listed in "Manual download steps" above.
- **Who downloaded and merged:** Claude downloaded Crashes.csv, Parties.csv and Victims.csv for each of the 58 counties with dates 09/01/2016 to 05/31/2025 and the Day of Week filter set to Monday to Friday, no other filters, and merged each county's three files in the chat "Merging CSVs in R by case_id" (Katie's account of the process; not on the publisher's pages).

### File facts
- See "Data dictionary file" and "Data files" above: name, size, MD5 checksum, rows and columns, written by `scripts/01_get_raw_data.R`. TIMS names the downloads Crashes.csv, Parties.csv and Victims.csv (Katie's account).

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
- **Changes in definitions over time:** UNVERIFIED. No changes to SWITRS field definitions between 2016 and 2025 were found on the TIMS pages.
