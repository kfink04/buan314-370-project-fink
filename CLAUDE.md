# Project rules

This is a course project in exploratory data analysis. I am the analyst and decision-maker. You write and run the code. I am not a programmer, so explain what you did in plain English.

## Project
- Question: did California's SB 328 (8:30 a.m. minimum high school start time, in effect July 1, 2022) change teen drivers' share of morning crashes?
- Decision-maker: the California Legislature and legislatures in other states, deciding whether to keep, repeal, or adopt an 8:30 a.m. minimum.
- The problem statements and data source scorecard are in Milestone_1_Proposal.docx. Follow its definitions exactly.

## Tools
- Language: R for all data work, analysis, models and figures. Do not switch languages. Use data.table to read the large CSV files.
- Visualizations are prototyped with any plotting library in R. The finished versions are saved by the numbered scripts, and those files are the ones used in the LaTeX report and in the slides. Quick trials go in the scratch folder.
- The HTML report shows the same visualizations, rebuilt in its own CSS and JavaScript. Do not paste image files into it.
- The static report is LaTeX, compiled in Overleaf.
- The interactive report is one hand-written HTML file with its CSS and JavaScript inside it. No page generators, no notebooks exported to HTML, no libraries loaded from the web.
- Use paths relative to the project folder. Set a seed wherever anything is random.

## Data
- Raw data: 58 county files in data/raw, named <county>_merged_crashes_parties_victims.csv. Claude downloaded Crashes.csv, Parties.csv and Victims.csv from https://tims.berkeley.edu for each county (09/01/2016 to 05/31/2025, Day of Week Monday to Friday, no other filters; TIMS has fatal and injury crashes only) and merged each county's three files into one file in the chat "Merging CSVs in R by case_id". scripts/00_merge_tims_county.R reproduces that merge.
- One raw row is one victim of one party in one crash. The unique key is CASE_ID + PARTY_NUMBER + VICTIM_NUMBER. A party with no victims has one row with the victim columns blank.
- Totals for checking: 2,684,376 rows and 121 columns across the 58 files.
- Data dictionary: TIMS SWITRS codebook, https://tims.berkeley.edu/help/crashdata/switrs-codebook.php. Codes to know: PARTY_TYPE 1 = driver; PARTY_AGE 998 = unknown; COLLISION_TIME 2500 to 2559 = unknown.
- Never change, rename or delete anything in data/raw.
- Every change to the data happens in a numbered script in scripts/, never by hand and never in a one-off command.
- Never drop rows, drop columns, fill in missing values or recode categories unless I have approved that specific step.
- Do not repost raw data: data/raw stays out of the repository (.gitignore). The repository holds download steps, code and aggregated outputs only.

## Definitions (from the proposal)
- Driver: one row per CASE_ID + PARTY_NUMBER with PARTY_TYPE = 1.
- School month and school year: weekdays from September 1 to May 31, excluding December 18 to 31.
- Before period: school years 2016-17 to 2018-19. After period: school years 2022-23 to 2024-25. The law is "on" for crash dates from July 1, 2022.
- Teen share: among drivers aged 16 to 18 or 25 to 64 in fatal and injury crashes in a time window, the percentage aged 16 to 18. Windows: 6:00 to 8:59 a.m. (morning), 3:00 to 6:59 p.m. (afternoon), and all day.
- Model rows (changed 2026-12-09): one row per county-school-year. The 19 counties with fewer than one before-period crash per school-month weekday (size group Under 1) are pooled into one unit, "Small counties (19)": 40 units x 6 school years = 240 rows (data/processed/model_county_year.rds).
- Numeric target (model a): the unit's morning teen share for the school year.
- Yes-or-no target (model b): an after-period county-school-year's morning teen share is below the unit's before-period share. Below = 1; ties = 0. 120 rows, 77 yes, 43 no. (Until 2026-12-09 this was defined on county-months against the same calendar month.)
- Baseline for a before-period row leaves out the row's own school year, so a predictor never contains its own outcome.
- County size: crashes per weekday in the before period only.

## Privacy (planned steps, each needs my approval before it runs)
- Do not read OFFICER_ID, LATITUDE, LONGITUDE, POINT_X, POINT_Y, PRIMARY_RD, SECONDARY_RD, BEAT_NUMBER, REPORTING_DISTRICT, RACE, PARTY_SOBRIETY or PARTY_DRUG_PHYSICAL into the analysis.
- Use CASE_ID and PARTY_NUMBER only to build driver rows and join; never show them in outputs.
- Publish only aggregates. Any figure based on fewer than 5 drivers aged 16 to 18 is shown as "<5", or small counties are grouped. No crash-point maps, no individual crashes, no single county-month tables.
- Never try to identify any driver, victim or officer.

## Documentation (do this without being asked)
- After any step that changes rows or columns, add a row to documentation/wrangling_log.md: step number, what changed, why, rows before, rows after, script name.
- Whenever a variable is created, renamed or recoded, update documentation/codebook.md.
- After each prompt, add an entry to documentation/prompt_log.md: date, my prompt as I wrote it, a one-line summary of what you did, the files you changed.
- Take variable definitions from the source's data dictionary. If the dictionary has no description, say so ("Not described in the SWITRS codebook") and point to where the project defines the variable; do not guess a definition. (COUNTY and CITY have blank definitions in the SWITRS codebook; changed from "UNDOCUMENTED" at Katie's request, 2026-12-13.)

## Models
- Models are ordinary linear regressions only, fitted on all rows of the processed data. That includes the classification problem, which uses a linear probability model. Do not use any other kind of model. Do not split the data or choose variables automatically.

## Results
- Report numbers and where you saved them. Give the count behind every average and percentage.
- Do not interpret findings or write conclusions for me unless I ask.
- Correlations and model results describe association, not cause.

## Git and safety
- Ask before installing software, deleting any file, or creating anything on GitHub.
- No passwords, keys or personal information in any file.
- When a step is finished and checked, commit with a message that says what changed and why, then push. Never rewrite history.

## Paper project (paper-project/): standing rules (Katie, 2026-12-10)
These rules apply to every step of work on the paper, together with all the rules above.

The paper
- Title: Later Bells, Later Crashes: Teen Drivers' Share of Morning Crashes Before and After
  California's SB 328. Author: Katie Fink. Length: about 10-14 pages.
- Readers: Katie's BUAN-314 instructor; intended policy audience: the California Legislature and
  other states' legislatures.

LaTeX
1. The paper is LaTeX, written to compile with pdfLaTeX on Overleaf.
2. Use only packages found in a standard LaTeX installation.
3. One main file, main.tex, at the top level, pulls in one file per section from sections/, following
   Katie's report outline (2026-12-11, replacing the earlier order): title page; executive summary
   (at most 250 words); 1 business problem; 2 data; 3 preparing the data; 4 exploratory analysis;
   5 predictive models; 6 findings and recommendations; 7 limitations; 8 next steps; references;
   appendices A codebook, B wrangling log, C AI-use statement, D literature review.
   Every number in the text comes from replication/output/numbers.tex, written by
   scripts/15_paper_outputs.R; no number is typed by hand.
4. Citations are author and year (natbib), drawn only from references.bib. Every entry in
   references.bib has a DOI or a web address.
5. All mathematics is typeset in math mode, with numbered display equations, in a math font that
   matches the text font (Latin Modern text with Latin Modern math).
6. Figures and tables are read from replication/output and are never typed by hand.

Files
7. The finished folder is exactly this, with nothing else added:
   paper-project/
   |-- main.tex           the paper; it must sit at the top level
   |-- references.bib     every source cited, each with a DOI or web address
   |-- sections/          one file per section of the paper
   |-- replication/
   |   |-- README.md      how to rerun everything, with a table of the scripts
   |   |-- code/          numbered scripts and one master script
   |   |-- data/          raw and processed data, or a script that downloads them
   |   `-- output/        the figures and tables; the paper reads them from here
   `-- README.md          what this project is; how to compile it and replicate it
   Project-wide files (these rules, Git ignore rules) live in the THESIS folder, not in paper-project/.
8. Ask before deleting or overwriting any of Katie's files.
