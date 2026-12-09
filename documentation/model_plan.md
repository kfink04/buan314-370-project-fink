# Model plan: predictors and expected directions

Katie chose these predictors on 2026-12-09, before any model was fitted. The evidence behind each candidate is in `output/tables/predictor_candidates_*.csv`, which `scripts/06_explore.R` makes. Models are OLS only (CLAUDE.md).

## (a) Regression: `teen_share_morning`

**Statement.** As of July 1, 2022, using only before-period data, what would the morning teen share have been in each county-month of the after period without SB 328?

**Rows.** Trained on before-period county-months and predicted for after-period county-months: 2,605 county-months in all, weighted by morning drivers.

| Predictor | Type | Expected direction and why | Evidence (rows) |
|---|---|---|---|
| `baseline_share` | numeric | **Positive.** Counties where teens made up more of the morning crashes in that calendar month before the law should keep a higher share afterwards, because a county's mix of teen and adult commuters changes slowly. | r = 0.43 (2,563) |
| County size group (under 1 / 1–10 / over 10 before-period crashes per weekday) | categorical | **Small counties higher.** Rural counties have fewer adult commuters and more teens driving themselves to school, so teens make up a larger share of their morning crashes. | Means 7.40% under 1 vs 4.08% over 10; η² = 0.011 (2,605) |
| Month (Sep–May) | categorical | **Little effect expected.** Teen driving to school is similar across the school year. Any difference would come from holiday or exam weeks changing who drives, for example a higher share in December. | Means 5.19% (Jan) to 7.19% (Dec); η² = 0.002 (2,605) |
| `bp_share_afternoon` | numeric | **Weakly positive.** A county where teens are a large share of afternoon crashes probably has many teen drivers overall. That carries over to the morning only partly, because afternoon trips aren't tied to school start times. | r = 0.09 (2,605) |

**Left out:**
- `county`: `baseline_share` already captures each county's level.
- `county_size` as a number: the size group replaces it.
- `period_after`: it is always 0 in the training rows.
- Every same-month variable: none of them is known on July 1, 2022.

**Open decision, not yet approved.** For before-period rows, `baseline_share` includes the row's own month, so in training the predictor partly contains the target. One proposed fix is to compute each training row's baseline from the other two before-period years only. That would be a new cleaning step and needs Katie's approval and a wrangling-log row.

## (b) Classification: `below_baseline` (1 = below the county's before-period baseline for that calendar month)

**Statement.** On December 7, 2026, will a county's morning teen share in an after-period school month fall below its before-period average for that calendar month?

**Rows.** 1,055 after-period county-months (681 yes, 374 no) in 55 counties. The model is tested on counties it was not trained on.

| Predictor | Type | Expected direction and why | Evidence (rows) |
|---|---|---|---|
| `baseline_share` | numeric | **Positive.** A county with a high baseline has more room to fall, and an unusually high before-period average tends to be followed by lower months (regression to the mean). Part of this link is built in, because the label is defined against this baseline. | Mean 9.68 if yes vs 5.29 if no; r = 0.22 (1,055) |
| County size group | categorical | **Small counties more often "yes".** With only a few morning drivers, a small county's monthly share is often 0% (no teen at all), and any month at 0% counts as below a positive baseline. | 87.4% yes under 1 vs 56.4% over 10 (1,055; smallest group 95) |
| Month | categorical | **Little effect expected.** Nothing in the law treats months differently. Any gap would reflect which months had unusual before-period baselines. | 58.5% yes (Dec) to 70.4% (Apr) (1,055; smallest month 106) |
| `bp_party_count` | numeric | **Negative.** Counties whose crashes involve more parties have more multi-vehicle commuter crashes on busy roads. Their shares rest on more drivers and swing less, so they fall below baseline less often. | Mean 2.17 if yes vs 2.26 if no; r = −0.22 (1,055) |
| `bp_share_afternoon` | numeric | **Weakly positive.** Counties with many teen drivers have more teen crashes that a later start time could move out of the morning window. | Mean 6.79 if yes vs 6.30 if no; r = 0.11 (1,055) |

**Left out:**
- `county`: the model is tested on counties it hasn't seen.
- `school_year`: future years won't match its levels.
- Same-month variables such as `n_parties` and `n_teen_morning`: they would leak the outcome month.

**Overlap check.** No two chosen predictors correlate above 0.8. The highest pair, `bp_party_count` with size, is about 0.37.

## New variables these predictors need

These are not yet in `data/processed`:
- County size group
- `bp_share_afternoon`
- `bp_party_count`

Each is a before-period county average or a cut of `county_size`, and so far each is computed only inside `scripts/06_explore.R`. Before fitting, each must be added by a numbered script, with a wrangling-log row and a codebook entry, as CLAUDE.md requires.
