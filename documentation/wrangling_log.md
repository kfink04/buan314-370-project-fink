# Wrangling log

One row per step that changes rows or columns. Every step runs in a numbered script in `scripts/`.

| Step | What changed | Why | Rows before | Rows after | Script |
|---|---|---|---|---|---|

No data-changing steps yet (as of 2026-12-07). The raw files in this folder have not been changed, renamed or deleted.

Exploratory work so far (profiling the 58 county files, building county-month tables and correlation checks for the Milestone 1 proposal) was read-only and done in memory; nothing was saved as processed data.

Baseline for checking future steps: 58 raw files, 2,684,376 rows, 121 columns (one row = one victim of one party in one crash).

Planned steps (each needs approval before it runs; see CLAUDE.md):
1. Read raw files without OFFICER_ID, LATITUDE, LONGITUDE, POINT_X, POINT_Y, PRIMARY_RD, SECONDARY_RD, BEAT_NUMBER, REPORTING_DISTRICT, RACE, PARTY_SOBRIETY, PARTY_DRUG_PHYSICAL (privacy).
2. Keep one row per CASE_ID + PARTY_NUMBER (driver/party level).
3. Keep drivers (PARTY_TYPE = 1) aged 16-18 or 25-64, on school-month weekdays (Sept 1 - May 31, excluding Dec 18-31) in the before and after periods.
4. Build county-month and county-school-year tables.
