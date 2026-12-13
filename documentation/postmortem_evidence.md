# Postmortem evidence: counts from the record

Counted on 2026-12-13 from documentation/prompt_log.md (entries 1-244), documentation/wrangling_log.md and the commit history (92 commits, 2026-12-07 to 2026-12-13). Nothing here rates the work or explains it.

## How the counts were made

- **Prompts:** log entries assigned to the task. Each entry is counted once, under one task. An entry that bundles several prompts counts as one (entries 15, 126, 150, 155, 231). Six entry numbers are used twice in the log (57, 58, 107, 108, 109, 112); they are told apart here as 57a and 57b and so on, in the order they appear.
- **Asked again or corrected:** each place where Katie's words, quoted in the entry, repeat a request or say that a result was wrong, unwanted or not working. Requests to change something that do not say it was wrong ("make the titles more concise", "fix those things") are not counted. Reversals of a choice the log records as Katie's own are listed separately and not counted.
- **Checkpoints failed on the first try:** entries where Katie asked for a check against stated requirements (a checklist, checkpoint, rubric, validation or end-of-day check), or a script's built-in check ran, and at least one item failed the first time.
- **Errors caught by Katie:** entries where Katie raised a problem and the entry records that Claude's output was wrong, missing something or not working. Problems Claude found by itself are not counted.
- **Sent back to an earlier part:** entries where work on the task changed the files of an earlier task (another row of the table).
- **Dates:** the log has date headings only for 2026-12-07 and 2026-12-13. Each entry's date is the date of the first commit that added it to the log (Pacific time); entries 243 and 244 are not yet committed and are dated 2026-12-13. Entries 1-42 were first committed on 2026-12-07; the log's header says sessions from Nov 18 to Dec 3 were before the log existed.

## Table

| Task | Prompts | Asked again or corrected | Checkpoints failed on the first try | Errors of Claude's that Katie caught | Sent back to an earlier part |
|---|---|---|---|---|---|
| Brainstorming research questions | no record | no record | no record | no record | no record |
| Refining the problem statements | 6 | 0 | 1: 2 (2026-12-07) | 0 | 0 |
| Searching for data | no record | no record | no record | no record | no record |
| Checking data viability | 7 | 1: 9 (2026-12-07) | 1: 11 (2026-12-07) | 0 | 0 |
| Collecting data and recording provenance | 17 | 3: 28 (2026-12-07), 29 (2026-12-07), 34 (2026-12-07) | 1: 39 (2026-12-07) | 2: 28 (2026-12-07), 29 (2026-12-07) | 3: 28 (2026-12-07), 29 (2026-12-07), 33 (2026-12-07) |
| Cleaning and preprocessing | 10 | 0 | 2: 45 (2026-12-08), 47 (2026-12-08) | 0 | 1: 44 (2026-12-08) |
| Building the codebook | 3 | 0 | 1: 52 (2026-12-08) | 0 | 0 |
| Exploratory analysis | 13 | 1: 57b (2026-12-08) | 1: 60 (2026-12-08) | 0 | 1: 59 (2026-12-08) |
| Prototyping the visualizations | 49 | 6: 81 (2026-12-08), 150 (2026-12-09), 150 (2026-12-09), 151 (2026-12-09), 153 (2026-12-10), 154 (2026-12-10) | 3: 99 (2026-12-09), 156 (2026-12-10), 158 (2026-12-10) | 1: 104 (2026-12-09) | 1: 69 (2026-12-08) |
| The interactive HTML report | 21 | 2: 224 (2026-12-12), 242 (2026-12-13) | 2: 222 (2026-12-12), 237 (2026-12-13) | 1: 242 (2026-12-13) | 2: 228 (2026-12-12), 229 (2026-12-12) |
| Regression models | 43 | 4: 107b (2026-12-09), 108b (2026-12-09), 112b (2026-12-09), 124 (2026-12-09) | 5: 113 (2026-12-09), 126 (2026-12-09), 129 (2026-12-09), 145 (2026-12-09), 146 (2026-12-09) | 0 | 3: 115 (2026-12-09), 119 (2026-12-09), 129 (2026-12-09) |
| Version control and GitHub | 21 | 2: 14 (2026-12-07), 234 (2026-12-12) | 3: 25 (2026-12-07), 173 (2026-12-10), 232 (2026-12-12) | 1: 14 (2026-12-07) | 0 |
| The replication package | 4 | 0 | 2: 163 (2026-12-10), 164 (2026-12-10) | 0 | 0 |
| The static report in LaTeX | 54 | 10: 167 (2026-12-10), 168 (2026-12-10), 193 (2026-12-12), 200 (2026-12-12), 208 (2026-12-12), 209 (2026-12-12), 211 (2026-12-12), 235 (2026-12-13), 235 (2026-12-13), 236 (2026-12-13) | 2: 206 (2026-12-12), 210 (2026-12-12) | 2: 168 (2026-12-10), 198 (2026-12-12) | 6: 194 (2026-12-12), 196 (2026-12-12), 202 (2026-12-12), 206 (2026-12-12), 235 (2026-12-13), 236 (2026-12-13) |
| Preparing the presentation | no record | no record | no record | no record | no record |
| Not one of the 15 tasks | 2 | 0 | 0 | 0 | 0 |
| **Total** | **250** | **29** | **24** | **7** | **17** |

Brainstorming research questions, searching for data and preparing the presentation have no entries in the prompt log, and no commit is about them (commit c05a2a9, 2026-12-09, and entry 103 mention slides only as a place the heat map will appear); the log's header places the topic interview and the data search in the sessions before the log (Nov 18 - Dec 3, 2026), whose results are in Milestone_1_Proposal.docx.

## Entries behind each task's prompt count

| Task | Entries (date) |
|---|---|
| Brainstorming research questions | no record |
| Refining the problem statements | 1 (2026-12-07), 2 (2026-12-07), 3 (2026-12-07), 4 (2026-12-07), 53 (2026-12-08), 55 (2026-12-08) |
| Searching for data | no record |
| Checking data viability | 5 (2026-12-07), 6 (2026-12-07), 7 (2026-12-07), 8 (2026-12-07), 9 (2026-12-07), 10 (2026-12-07), 11 (2026-12-07) |
| Collecting data and recording provenance | 19 (2026-12-07), 20 (2026-12-07), 21 (2026-12-07), 22 (2026-12-07), 26 (2026-12-07), 27 (2026-12-07), 28 (2026-12-07), 29 (2026-12-07), 31 (2026-12-07), 32 (2026-12-07), 33 (2026-12-07), 34 (2026-12-07), 35 (2026-12-07), 36 (2026-12-07), 38 (2026-12-07), 39 (2026-12-07), 40 (2026-12-07) |
| Cleaning and preprocessing | 41 (2026-12-07), 42 (2026-12-07), 43 (2026-12-08), 44 (2026-12-08), 45 (2026-12-08), 47 (2026-12-08), 48 (2026-12-08), 49 (2026-12-08), 50 (2026-12-08), 51 (2026-12-08) |
| Building the codebook | 46 (2026-12-08), 52 (2026-12-08), 128 (2026-12-09) |
| Exploratory analysis | 54 (2026-12-08), 56 (2026-12-08), 57a (2026-12-08), 58a (2026-12-08), 57b (2026-12-08), 58b (2026-12-08), 59 (2026-12-08), 60 (2026-12-08), 61 (2026-12-08), 62 (2026-12-08), 63 (2026-12-08), 70 (2026-12-08), 136 (2026-12-09) |
| Prototyping the visualizations | 64 (2026-12-08), 65 (2026-12-08), 66 (2026-12-08), 67 (2026-12-08), 68 (2026-12-08), 69 (2026-12-08), 71 (2026-12-08), 72 (2026-12-08), 73 (2026-12-08), 74 (2026-12-08), 75 (2026-12-08), 76 (2026-12-08), 77 (2026-12-08), 78 (2026-12-08), 79 (2026-12-08), 80 (2026-12-08), 81 (2026-12-08), 82 (2026-12-08), 83 (2026-12-08), 84 (2026-12-08), 85 (2026-12-08), 86 (2026-12-08), 87 (2026-12-08), 88 (2026-12-08), 89 (2026-12-08), 90 (2026-12-08), 91 (2026-12-08), 92 (2026-12-08), 93 (2026-12-08), 95 (2026-12-09), 99 (2026-12-09), 100 (2026-12-09), 101 (2026-12-09), 102 (2026-12-09), 103 (2026-12-09), 104 (2026-12-09), 105 (2026-12-09), 106 (2026-12-09), 149 (2026-12-09), 150 (2026-12-09), 151 (2026-12-09), 153 (2026-12-10), 154 (2026-12-10), 155 (2026-12-10), 156 (2026-12-10), 157 (2026-12-10), 158 (2026-12-10), 159 (2026-12-10), 160 (2026-12-10) |
| The interactive HTML report | 96 (2026-12-09), 97 (2026-12-09), 98 (2026-12-09), 218 (2026-12-12), 219 (2026-12-12), 220 (2026-12-12), 221 (2026-12-12), 222 (2026-12-12), 223 (2026-12-12), 224 (2026-12-12), 225 (2026-12-12), 226 (2026-12-12), 227 (2026-12-12), 228 (2026-12-12), 229 (2026-12-12), 230 (2026-12-12), 233 (2026-12-12), 237 (2026-12-13), 242 (2026-12-13), 243 (2026-12-13), 244 (2026-12-13) |
| Regression models | 107a (2026-12-09), 108a (2026-12-09), 109a (2026-12-09), 107b (2026-12-09), 108b (2026-12-09), 109b (2026-12-09), 110 (2026-12-09), 111 (2026-12-09), 112a (2026-12-09), 112b (2026-12-09), 113 (2026-12-09), 114 (2026-12-09), 115 (2026-12-09), 116 (2026-12-09), 117 (2026-12-09), 118 (2026-12-09), 119 (2026-12-09), 120 (2026-12-09), 121 (2026-12-09), 122 (2026-12-09), 123 (2026-12-09), 124 (2026-12-09), 125 (2026-12-09), 126 (2026-12-09), 129 (2026-12-09), 130 (2026-12-09), 131 (2026-12-09), 132 (2026-12-09), 133 (2026-12-09), 134 (2026-12-09), 135 (2026-12-09), 137 (2026-12-09), 138 (2026-12-09), 139 (2026-12-09), 140 (2026-12-09), 141 (2026-12-09), 142 (2026-12-09), 143 (2026-12-09), 144 (2026-12-09), 145 (2026-12-09), 146 (2026-12-09), 147 (2026-12-09), 148 (2026-12-09) |
| Version control and GitHub | 13 (2026-12-07), 14 (2026-12-07), 15 (2026-12-07), 16 (2026-12-07), 17 (2026-12-07), 18 (2026-12-07), 23 (2026-12-07), 24 (2026-12-07), 25 (2026-12-07), 30 (2026-12-07), 37 (2026-12-07), 94 (2026-12-08), 127 (2026-12-09), 152 (2026-12-09), 173 (2026-12-10), 184 (2026-12-11), 185 (2026-12-11), 212 (2026-12-12), 232 (2026-12-12), 234 (2026-12-12), 238 (2026-12-13) |
| The replication package | 161 (2026-12-10), 162 (2026-12-10), 163 (2026-12-10), 164 (2026-12-10) |
| The static report in LaTeX | 165 (2026-12-10), 166 (2026-12-10), 167 (2026-12-10), 168 (2026-12-10), 169 (2026-12-10), 170 (2026-12-10), 171 (2026-12-10), 172 (2026-12-10), 174 (2026-12-11), 175 (2026-12-11), 176 (2026-12-11), 177 (2026-12-11), 178 (2026-12-11), 179 (2026-12-11), 180 (2026-12-11), 181 (2026-12-11), 182 (2026-12-11), 183 (2026-12-11), 186 (2026-12-12), 187 (2026-12-12), 188 (2026-12-12), 189 (2026-12-12), 190 (2026-12-12), 191 (2026-12-12), 192 (2026-12-12), 193 (2026-12-12), 194 (2026-12-12), 195 (2026-12-12), 196 (2026-12-12), 197 (2026-12-12), 198 (2026-12-12), 199 (2026-12-12), 200 (2026-12-12), 201 (2026-12-12), 202 (2026-12-12), 203 (2026-12-12), 204 (2026-12-12), 205 (2026-12-12), 206 (2026-12-12), 207 (2026-12-12), 208 (2026-12-12), 209 (2026-12-12), 210 (2026-12-12), 211 (2026-12-12), 213 (2026-12-12), 214 (2026-12-12), 215 (2026-12-12), 216 (2026-12-12), 217 (2026-12-12), 235 (2026-12-13), 236 (2026-12-13), 239 (2026-12-13), 240 (2026-12-13), 241 (2026-12-13) |
| Preparing the presentation | no record |
| Not one of the 15 tasks | 12 (2026-12-07), 231 (2026-12-12) |

## Asked again or corrected: the words in each entry

| Task | Entry (date) | Katie's words, as logged |
|---|---|---|
| Checking data viability | 9 (2026-12-07) | "no just put the resolution for concern don't write a whole other section" |
| Collecting data and recording provenance | 28 (2026-12-07) | "claude produced each county file in teh chat make sure this is consistnet throughout any documentation in the git hub" |
| Collecting data and recording provenance | 29 (2026-12-07) | "9/1/2016 through 5/31/2025 is the dates that were dowlaoded" |
| Collecting data and recording provenance | 34 (2026-12-07) | "is documentation/data_provenance.md in the github" (same question as entry 31) |
| Exploratory analysis | 57b (2026-12-08) | the same sub-question 5 prompt as entry 57a, given again with "because fewer teens would be getting into accidents" added |
| Prototyping the visualizations | 81 (2026-12-08) | "it looks bad with the random counties labeled how can you fix that" |
| Prototyping the visualizations | 150 (2026-12-09) | "i don't see any plots appear in r-studio after i ran that code" |
| Prototyping the visualizations | 150 (2026-12-09) | "i still can't see any of the visualization" |
| Prototyping the visualizations | 151 (2026-12-09) | "figure 15 it is really hard to see the dots because they are so faint please fix that" |
| Prototyping the visualizations | 153 (2026-12-10) | "what is in my folder is still hard to read and the dots are miniscule" |
| Prototyping the visualizations | 154 (2026-12-10) | "those are way too big the first version is what i want" |
| The interactive HTML report | 224 (2026-12-12) | "Delete what you had for the explorer and replace it with this" |
| The interactive HTML report | 242 (2026-12-13) | "when i click pdf report local copy it give me a 404 error" |
| Regression models | 107b (2026-12-09) | the same "tell me what these blanks are for my project" prompt as entry 107a |
| Regression models | 108b (2026-12-09) | the same predictor-candidates prompt as entry 108a, with "up to 10" in place of "up to six" |
| Regression models | 112b (2026-12-09) | "leave one year out actaully" (entry 112a had read "don't use it" as dropping baseline_share) |
| Regression models | 124 (2026-12-09) | "the panneled graph also looks funky" |
| Version control and GitHub | 14 (2026-12-07) | "reached that error page" |
| Version control and GitHub | 234 (2026-12-12) | the end-of-day prompt of entry 232, given again ("asked again after Figures 8 and 9") |
| The static report in LaTeX | 167 (2026-12-10) | the same paper-layout prompt as entry 166 |
| The static report in LaTeX | 168 (2026-12-10) | "keep the exact tree that i gave you don't make changes" |
| The static report in LaTeX | 193 (2026-12-12) | "The figures need to follow the section of text that they are being talked about they don't currently" |
| The static report in LaTeX | 200 (2026-12-12) | "is there anyway to fix the spacing on page 5 -10 with the graphs it leaves so much empty space" |
| The static report in LaTeX | 208 (2026-12-12) | "can you still make them shorter still including everything that needs to be included" (after entry 207) |
| The static report in LaTeX | 209 (2026-12-12) | "use this instead:" with Katie's own statements in place of the drafted ones |
| The static report in LaTeX | 211 (2026-12-12) | "is there any way you can eliminate some of the blank space on anywhere on the report?" (blank space raised again after entry 200) |
| The static report in LaTeX | 235 (2026-12-13) | "the changes weren't made in overleaf after i hit recompile" |
| The static report in LaTeX | 235 (2026-12-13) | "that is not working is there another way i can do it" |
| The static report in LaTeX | 236 (2026-12-13) | "it still didn't change in overleaf" |

Not counted (the log records the earlier choice as Katie's own):

| Task | Entry (date) | Katie's words, as logged, and the earlier choice |
|---|---|---|
| Cleaning and preprocessing | 44 (2026-12-08) | "it should follow the proposal and claude.md" - the plan in entry 42 followed the statement Katie gave in entry 42 |
| Prototyping the visualizations | 85 (2026-12-08) | "actually keep driver age group axis label" - entry 84 records dropping it as Katie's choice |
| Prototyping the visualizations | 92 (2026-12-08) | "i prefer the first title revert it back to that" - entry 91 records the new title as Katie's choice |
| The static report in LaTeX | 177 (2026-12-11) | "if you are sure it is only in there once keep it in" - entry 176 removed Foss et al. at Katie's request |
| The static report in LaTeX | 180 (2026-12-11) | "you can add volunatily back in" - entry 178 dropped it at Katie's request |
| The static report in LaTeX | 196 (2026-12-12) | "I changed my mind about what regression equation to use" - entry 194 records "Panel only" as Katie's answer |

## Checkpoints failed on the first try

| Task | Entry (date) | What failed, as logged |
|---|---|---|
| Refining the problem statements | 2 (2026-12-07) | checklist for the statements: four wording gaps listed |
| Checking data viability | 11 (2026-12-07) | Milestone 1 checklist: correlation columns for the share-based targets had to be built and the proposal saved |
| Collecting data and recording provenance | 39 (2026-12-07) | provenance checklist: fields added; two items still UNVERIFIED |
| Cleaning and preprocessing | 45 (2026-12-08) | cleaning script stopped at step 18: 555 school-month weekdays, not the 585 the plan stated |
| Cleaning and preprocessing | 47 (2026-12-08) | validation script: 107 PASS, 14 FAIL |
| Building the codebook | 52 (2026-12-08) | cleaning checkpoint: 29 codebook labels blank |
| Exploratory analysis | 60 (2026-12-08) | EDA checkpoint: "What I found" column blank; findings for figures not yet picked |
| Prototyping the visualizations | 99 (2026-12-09) | prototype checkpoint: heat map had no critical review; no takeaway sentences written |
| Prototyping the visualizations | 156 (2026-12-10) | "The title states the finding": nine titles named variables only |
| Prototyping the visualizations | 158 (2026-12-10) | figure standards: 10 problems listed |
| The interactive HTML report | 222 (2026-12-12) | page check: Figures 1-5 and 7-9 still placeholders; phone-width problems listed |
| The interactive HTML report | 237 (2026-12-13) | page check: phone-width problems listed (Figure 6 tap, hidden dots, 28 px buttons, 1 px at 320 px, tables scroll, small Figure 7 text, tooltip covers table) |
| Regression models | 113 (2026-12-09) | moment-of-prediction check: the full baseline in before-period training rows violates it |
| Regression models | 126 (2026-12-09) | "does this latest graph meet all of the requirement": no finding title, 8 pt caption, not in the HTML plan |
| Regression models | 129 (2026-12-09) | "is everything update throughout": CLAUDE.md, model_plan.md, interactive_plan.md and README.md still described the county-month models |
| Regression models | 145 (2026-12-09) | model checklist: two items missing (labelled equations; one sentence per slope) |
| Regression models | 146 (2026-12-09) | model checkpoint: interpretation existed only in the chat, not saved |
| Version control and GitHub | 25 (2026-12-07) | repository checkpoints: proposal.md, data folders, folder-layout section and two prompt-log entries missing |
| Version control and GitHub | 173 (2026-12-10) | end-of-day check: prompt-log entries 165-166 numbered twice |
| Version control and GitHub | 232 (2026-12-12) | end-of-day check: short prompts of 2026-12-12 not logged (entry 231 added) |
| The replication package | 163 (2026-12-10) | fresh-clone run: data step and CRAN restore failed; run_all.R stopped at 0 of 58 county files |
| The replication package | 164 (2026-12-10) | reproducibility checkpoint: six README problems |
| The static report in LaTeX | 206 (2026-12-12) | course rubric: problem statements, alternative explanations, counts, predictor links and README gaps |
| The static report in LaTeX | 210 (2026-12-12) | number audit: 28 numbers (21 values) with no source in output/tables or the log |

## Errors of Claude's that Katie caught, with the log entry quoted

| Task | Entry (date) | Log entry (quoted) |
|---|---|---|
| Collecting data and recording provenance | 28 (2026-12-07) | Prompt: "claude produced each county file in teh chat make sure this is consistnet throughout any documentation in the git hub ..." Done: "Made every document say the same thing: Claude downloaded Crashes.csv, Parties.csv and Victims.csv for each county ..." |
| Collecting data and recording provenance | 29 (2026-12-07) | Prompt: "9/1/2016 through 5/31/2025 is the dates that were dowlaoded" Done: "Replaced \"exact download dates were not recorded\" with \"the downloaded data cover crashes from September 1, 2016 to May 31, 2025 ...\" everywhere it appeared." |
| Prototyping the visualizations | 104 (2026-12-09) | Prompt: "make sure i still have both version of the heat map" Done: "The full version had been overwritten by the legible one (the original survives only in Git history, commit 10ca1c3)." |
| The interactive HTML report | 242 (2026-12-13) | Prompt: "when i click pdf report local copy it give me a 404 error" Done: "Explained the cause (the link pointed to ../report/, outside docs/, which GitHub Pages does not publish) ..." |
| Version control and GitHub | 14 (2026-12-07) | Prompt: "reached that error page" Done: "Found the workspace cannot sign in or push to GitHub; switched to GitHub Desktop." |
| The static report in LaTeX | 168 (2026-12-10) | Prompt: "keep the exact tree that i gave you don't make changes" Done: "Made paper-project/ match Katie's tree exactly. ... removed paper-project/CLAUDE.md, paper-project/.gitignore and the empty subfolders ..." |
| The static report in LaTeX | 198 (2026-12-12) | Prompt: "for the limitations section didn't i have more limitations listed at some stage of the project" Done: "Listed the limitations from documentation/proposal.md and the cleaning and scorecard notes, and which are not in section 7 ... Katie did not add them." |

## Times the task sent Claude back to an earlier part

| Task | Entry (date) | Earlier part | What changed, as logged |
|---|---|---|---|
| Collecting data and recording provenance | 28 (2026-12-07) | T2 (proposal) | Milestone_1_Proposal.docx and proposal.md changed |
| Collecting data and recording provenance | 29 (2026-12-07) | T2 (proposal) | dates changed in the proposal |
| Collecting data and recording provenance | 33 (2026-12-07) | T2 (proposal) | download dates changed in both versions of the proposal |
| Cleaning and preprocessing | 44 (2026-12-08) | T2 (problem statements) | cleaning plan rewritten for the proposal's SB 328 statement |
| Exploratory analysis | 59 (2026-12-08) | T7 (codebook) | codebook script writes a "Variables coded 0 and 1" section |
| Prototyping the visualizations | 69 (2026-12-08) | T7 (codebook) | 29 codebook labels filled in and codebook rebuilt |
| Regression models | 115 (2026-12-09) | T6, T7 (cleaning, codebook) | new script 09 and wrangling-log steps 23-26; codebook and validator updated |
| Regression models | 119 (2026-12-09) | T2, T6, T7 (statements, cleaning, codebook) | rows changed to county-school-years; steps 27-31; proposal statements (a) and (b) revised; codebook and validator updated |
| Regression models | 129 (2026-12-09) | T2, T12 (CLAUDE.md, README) | CLAUDE.md definitions, model_plan.md, interactive_plan.md and README.md updated |
| The static report in LaTeX | 194 (2026-12-12) | T11 (models) | report switched to the panel model; script 15 numbers and tables changed |
| The static report in LaTeX | 196 (2026-12-12) | T11 (models) | report switched back to the pooled model; script 15 changed again |
| The static report in LaTeX | 202 (2026-12-12) | T9 (figures) | scripts 06 and 08 changed and re-run |
| The static report in LaTeX | 206 (2026-12-12) | T2, T8, T11, T13 (statements, exploration, predictors, README) | statements restored from proposal.md; alternative explanations and counts added; predictors tied to the correlation matrix; README steps |
| The interactive HTML report | 228 (2026-12-12) | T14 (report outputs) | script 15 writes key_variables.csv |
| The interactive HTML report | 229 (2026-12-12) | T14 (report outputs) | script 15 writes cleaning_steps.csv |
| The static report in LaTeX | 235 (2026-12-13) | T9, T11 (figures) | titles of Figures 2, 3, 8 and 9 changed in scripts 08, 10 and 12 |
| The static report in LaTeX | 236 (2026-12-13) | T9 (figures) | title of Figure 5 changed in script 08 |

## What the wrangling log and commit history add

- Wrangling log: two runs are marked superseded (scripts/03_clean_data.R, 2026-12-08 14:32, superseded by the 14:55 run that added step 22; scripts/09_model_variables.R, 2026-12-09 13:32, superseded by the 13:51 run that added steps 27-31). Steps 18 in all three runs of script 03 read "Decision 18A (divisor corrected from 585 to 555)". These match entries 45, 51 and 119 above.
- Commit history: 92 commits. Commits that redo or undo an earlier commit's figure: 10ca1c3 "Redraw Figure 5 as a dot plot" (2026-12-08), 2a10cd6 "Redraw Figure 7 so readers can check the 15-of-27 claim" (2026-12-08), a09a589 "Shorten the Model (b) and interactive Figure 7 titles" (2026-12-10), 451a8dc "Remove the monthly shares chart (fig07) from the paper" (2026-12-12). Report-wording commits on 2026-12-12 (2b99ac8 to b57857e, 1b3bcad) put Katie's wording in place of drafted text.
- No record: the prompt log and commits do not record time spent, and do not record prompts given in the chat that were never logged (for example, the 2026-12-13 message "still getting a 404 error" after commit 753c815 has no entry).
