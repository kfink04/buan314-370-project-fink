# Model plan: predictors and expected directions

Katie chose these predictors on 2026-12-09, before any model was fitted. The evidence behind each candidate is in `output/tables/predictor_candidates_*.csv`, which `scripts/06_explore.R` makes. Models are OLS only (CLAUDE.md).

## Revision, 2026-12-09: one row per county-school-year, small counties pooled

This revision replaces the rows and some of the predictors in the sections below. Katie decided it on 2026-12-09.

**Table.** Both models now use `data/processed/model_county_year.rds`, which `scripts/09_model_variables.R` builds in steps 27-31.
- The 19 counties in size group Under 1 are pooled into one unit, "Small counties (19)". The rule uses before-period data only.
- That leaves 40 units over 6 school years, so 240 rows.
- Each row's counts are summed over the school year's school months.

**Model (a).**
- Rows: all 240 (CLAUDE.md: all rows, no split, ordinary least squares, no weights).
- Target: `teen_share_morning` for the school year.
- Predictors:
  - `baseline_share_year`: the unit's before-period share, own school year left out.
  - `size_group`
  - `bp_share_afternoon`
- **Month is dropped**, because each row is a whole school year.

**Model (b).**
- Rows: the 120 after-period rows (40 units over 3 years; 77 yes, 43 no).
- Target: `below_baseline_year`.
- Predictors:
  - `baseline_share_year` (all three before-period years)
  - `size_group`
  - `bp_party_count`
  - `bp_share_afternoon`
- **Month is dropped.** The test on unseen counties is also removed, to match "no split".

The expected directions below still apply to the predictors that remain.

## (a) Regression: `teen_share_morning`

**Statement.** As of July 1, 2022, using only before-period data, what would the morning teen share have been in each county-month of the after period without SB 328?

**Rows.** *Superseded 2026-12-09 by the revision above:* originally, the model was trained on before-period county-months and predicted after-period county-months, 2,605 county-months weighted by morning drivers. It now uses all 240 county-school-years, unweighted, with no split (CLAUDE.md).

| Predictor | Type | Expected direction and why | Evidence (rows) |
|---|---|---|---|
| `baseline_share` (training rows: `baseline_share_loyo`) | numeric | **Positive.** Counties where teens made up more of the morning crashes in that calendar month before the law should keep a higher share afterwards, because a county's mix of teen and adult commuters changes slowly. | r = 0.03 with the leave-one-year-out baseline (1,263 before-period rows); r = 0.05 with the full baseline (1,259 after-period rows) |
| County size group (under 1 / 1–10 / over 10 before-period crashes per weekday) | categorical | **Small counties higher.** Rural counties have fewer adult commuters and more teens driving themselves to school, so teens make up a larger share of their morning crashes. | Means 7.40% under 1 vs 4.08% over 10; η² = 0.011 (2,605) |
| Month (Sep–May), *dropped 2026-12-09: rows are whole school years* | categorical | **Little effect expected.** Teen driving to school is similar across the school year. Any difference would come from holiday or exam weeks changing who drives, for example a higher share in December. | Means 5.19% (Jan) to 7.19% (Dec); η² = 0.002 (2,605) |
| `bp_share_afternoon` | numeric | **Weakly positive.** A county where teens are a large share of afternoon crashes probably has many teen drivers overall. That carries over to the morning only partly, because afternoon trips aren't tied to school start times. | r = 0.09 (2,605) |

**Left out:**
- `county`: 58 categories, and many small counties have only a few drivers each month.
- `county_size` as a number: the size group replaces it.
- `period_after`: it is always 0 in the training rows.
- Every same-month variable: none of them is known on July 1, 2022.

**Decision (Katie, 2026-12-09, replacing her earlier decision the same day to drop `baseline_share`): keep `baseline_share` and use a leave-one-year-out baseline.**

In the before-period training rows, the full baseline includes the row's own month, so it partly contains the target:

| Rows | Baseline used | r with the target | Rows |
|---|---|---|---|
| Before-period | Full baseline, which includes the row itself | 0.72 | 1,304 |
| Before-period | Leave-one-year-out baseline | 0.03 | 1,263 |
| 2018-19 only | Past-only baseline | 0.06 | 427 |
| After-period | Full baseline | 0.05 | 1,259 |

The fix:
- **Training rows (before period):** each row uses `baseline_share_loyo`, the average of the other two before-period years for the same county and calendar month. That keeps 1,263 of 1,304 training rows.
- **Prediction rows (after period):** these keep the full three-year `baseline_share`.

Model (a) therefore uses `baseline_share`, county size group, month and `bp_share_afternoon`.

**Note for the write-up.** Measured fairly, no predictor known on July 1, 2022 reaches r = 0.2 with the numeric target. The proposal's r = 0.43 (2,563 rows) came almost entirely from the overlap.

## (b) Classification: `below_baseline` (1 = below the county's before-period baseline for that calendar month)

**Statement.** On December 7, 2026, will a county's morning teen share in an after-period school month fall below its before-period average for that calendar month?

**Rows.** *Superseded 2026-12-09 by the revision above:* originally 1,055 after-period county-months (681 yes, 374 no) in 55 counties, tested on unseen counties. It now uses 120 after-period county-school-years (77 yes, 43 no), all rows, no split.

| Predictor | Type | Expected direction and why | Evidence (rows) |
|---|---|---|---|
| `baseline_share` | numeric | **Positive.** A county with a high baseline has more room to fall, and an unusually high before-period average tends to be followed by lower months (regression to the mean). Part of this link is built in, because the label is defined against this baseline. | Mean 9.68 if yes vs 5.29 if no; r = 0.22 (1,055) |
| County size group | categorical | **Small counties more often "yes".** With only a few morning drivers, a small county's monthly share is often 0% (no teen at all), and any month at 0% counts as below a positive baseline. | 87.4% yes under 1 vs 56.4% over 10 (1,055; smallest group 95) |
| Month, *dropped 2026-12-09* | categorical | **Little effect expected.** Nothing in the law treats months differently. Any gap would reflect which months had unusual before-period baselines. | 58.5% yes (Dec) to 70.4% (Apr) (1,055; smallest month 106) |
| `bp_party_count` | numeric | **Negative.** Counties whose crashes involve more parties have more multi-vehicle commuter crashes on busy roads. Their shares rest on more drivers and swing less, so they fall below baseline less often. | Mean 2.17 if yes vs 2.26 if no; r = −0.22 (1,055) |
| `bp_share_afternoon` | numeric | **Weakly positive.** Counties with many teen drivers have more teen crashes that a later start time could move out of the morning window. | Mean 6.79 if yes vs 6.30 if no; r = 0.11 (1,055) |

**Left out:**
- `county`: one indicator per county would leave too few rows per indicator. The original reason, testing on unseen counties, no longer applies.
- `school_year`: future years won't match its levels.
- Same-month variables such as `n_parties` and `n_teen_morning`: they would leak the outcome month.

**Overlap check.** No two chosen predictors correlate above 0.8. The highest pair, `bp_party_count` with size, is about 0.37.

## New variables these predictors need

These are not yet in `data/processed`:
- County size group
- `bp_share_afternoon`
- `bp_party_count`
- `baseline_share_loyo` (model (a) training rows only)

Each is a before-period county average or a cut of `county_size`, and so far each is computed only inside `scripts/06_explore.R`. Before fitting, each must be added by a numbered script, with a wrangling-log row and a codebook entry, as CLAUDE.md requires.

## Check: is every predictor known at the moment of prediction?

Checked on 2026-12-09 at Katie's request. The rule: a value known only after the outcome is not a predictor.

| Model | Predictor | Where its value comes from | Known at the moment? | Contains the outcome? |
|---|---|---|---|---|
| (a), predicted 1 July 2022 | `baseline_share`, full three-year version, in before-period training rows | The row's own month plus two other years | Known on 1 July 2022, but **it contains the row's own outcome**. This is the 0.72 problem. | **Yes**, so it is not used |
| (a) | `baseline_share_loyo` (training rows) | The other two before-period years only | ✅ All before-period data were known on 1 July 2022 | ✅ No |
| (a) | `baseline_share` (after-period prediction rows) | Before-period years only | ✅ | ✅ No: the outcome is an after-period month |
| (a) | County size group | Before-period crashes per weekday | ✅ | No. Minor: for a training row it counts that month's crashes among about 27 months. That is a crash count, not the teen share. |
| (a) | Month | Calendar | ✅ | No |
| (a) | `bp_share_afternoon` | Before-period average afternoon teen share for the county | ✅ | No. Minor: for a training row it includes that month's afternoon share (1 of about 27 months). The same-month afternoon share correlates 0.00 with the morning share (2,511 rows). |
| (b), predicted 7 Dec 2026 | `baseline_share` | Before-period years only | ✅ | No, though the label is defined against it, so part of the link is built in. This is already noted above. |
| (b) | County size group, month, `bp_party_count`, `bp_share_afternoon` | Before period or calendar | ✅ | No: every outcome is an after-period month |

**Excluded because they are known only after the outcome:**
- every same-month variable: `teen_share_all_day`, `teen_share_afternoon`, `n_parties`, `n_teen_morning`, `n_drivers_morning`
- `below_baseline` as a predictor for (a)

**Two points for the write-up.**
1. The leave-one-year-out baseline for a 2016-17 training row uses 2017-18 and 2018-19, which are later years. That is allowed, because the prediction moment is 1 July 2022 and all three years were known then. A stricter reading, in which each row may use only earlier years, would mean training on 2018-19 alone with a past-only baseline (427 rows, r = 0.06).
2. Statement (b) is made on 7 December 2026, after its outcome months (2022-23 to 2024-25) have already happened. Its predictors are all from before the outcomes, so none leaks. But it is a test on counties the model has not seen, not a forecast of future months.

## Model (b): decisions after fitting (Katie, 2026-12-09)

- **Predictors kept as chosen:** `baseline_share_year`, size group, `bp_party_count` and `bp_share_afternoon`.
  - A read-only comparison on the same 120 rows found two versions that did slightly better:
    - adding school year: R-squared 0.205 against 0.186
    - dropping party count and afternoon share: adjusted R-squared 0.157 against 0.151
  - Katie kept the original set.
- **No panel (unit fixed effects) version for (b).** None of the four predictors changes within a unit over the three after-period years. With unit indicators, every predictor term would be NA, and each prediction would just be that unit's own share of yes years.

## Expected against estimated directions (checked 2026-12-09, after fitting)

The expected directions were written before fitting, in the sections above. The estimates come from `output/tables/model_a_estimates.csv` and `model_b_estimates.csv`.

| Model | Predictor | Expected | Estimate (p-value) | Same direction? |
|---|---|---|---|---|
| (a) pooled | Baseline share, own year left out | positive | +0.3589 (<0.001) | yes |
| (a) pooled | Size group 1-10, against Under 1 | lower than small counties | −0.2392 (0.82) | yes |
| (a) pooled | Size group Over 10, against Under 1 | lower than small counties | −0.6645 (0.54) | yes |
| (a) pooled | Before-period afternoon teen share | weakly positive | +0.3637 (0.002) | yes |
| (a) panel | Baseline share, own year left out | positive | −2.1114 (<0.001) | **no** |
| (b) | Baseline share, own year left out | positive | +0.0986 (0.002) | yes |
| (b) | Size group 1-10, against Under 1 | small counties more often yes, so this lower | −0.1994 (0.49) | yes |
| (b) | Size group Over 10, against Under 1 | small counties more often yes, so this lower | +0.1210 (0.71) | **no** |
| (b) | Before-period parties per crash | negative | −0.1586 (0.69) | yes |
| (b) | Before-period afternoon teen share | weakly positive | −0.0273 (0.38) | **no** |

**Why three estimates came out the other way**

- **(a) panel, baseline share (−2.11).** The sign comes from how the variable is built. Within one unit, a before-period year's baseline is the average of the other two years. So when the year's own share is high, its baseline is automatically low, and the reverse. With unit fixed effects, the model compares each unit only with itself, so it picks up that mirror effect instead of the expected positive link. The pooled model, which compares units with each other, gives the expected +0.36.
- **(b) size group Over 10 (+0.12).** The expectation assumed small counties often show a 0% share in a month, which counts as below baseline. Pooling the 19 smallest counties and using whole school years removed most of those 0% values. The reference group "Under 1" is now a single unit with 3 rows, all yes. The estimate is also far from distinguishable from zero (p = 0.71). So the sign rests on that one pooled unit's record and is not reliable in either direction.
- **(b) before-period afternoon teen share (−0.03).** The estimate is close to zero and not distinguishable from it (p = 0.38). The variable moves with the baseline, since both are high where teens drive more. Holding the baseline fixed leaves this predictor little to add, so its sign can flip from chance.
