# 13_model_cases.R
# Predictions from model (a) (pooled OLS, scripts/10_model_regression.R) and model (b) (linear
# probability model, scripts/12_model_classification.R) for three cases Katie's decision-maker
# would ask about (Katie, 2026-12-09). Large urban and mid-size cases use the typical (median)
# predictor values of size groups Over 10 and 1-10 among the 40 units. The small rural case uses
# the median values of the 8 smallest counties modelled separately (1 to under 2 before-period
# crashes per weekday; size group 1-10), because the Under 1 group is a single pooled unit and a
# case there would only return that unit's own record (Katie chose this on 2026-12-09).
# Predictions are not adjusted, trimmed or capped.
# Flags any predictor value outside the range seen in the rows each model was fitted on.
# Writes output/tables/model_cases.csv. The 19 smallest counties are pooled in the models and
# cannot be predicted separately.
# Run from the project folder after scripts 10 and 12: source("scripts/13_model_cases.R")

suppressPackageStartupMessages(library(data.table))
cy <- readRDS("data/processed/model_county_year.rds")
fa <- readRDS("output/check/model_a_fit.rds")$fit
fb <- readRDS("output/check/model_b_fit.rds")$fit

u <- unique(cy[period == "After", .(unit, size_group, baseline_share_year, bp_party_count, bp_share_afternoon)])
ct <- readRDS("data/processed/county.rds")[, .(unit = as.character(county), county_size)]
u <- merge(u, ct, by = "unit", all.x = TRUE)
med <- function(x) x[, .(units_behind_values = .N, baseline_share_year = median(baseline_share_year),
                         bp_share_afternoon = median(bp_share_afternoon), bp_party_count = median(bp_party_count))]
small <- u[size_group == "1-10" & county_size < 2]
stopifnot(nrow(small) == 8)
cases <- rbind(
  cbind(case = "Large urban county", size_group = "Over 10", med(u[size_group == "Over 10"]), units = paste(sort(u[size_group == "Over 10", unit]), collapse = "; ")),
  cbind(case = "Mid-size county", size_group = "1-10", med(u[size_group == "1-10"]), units = paste(sort(u[size_group == "1-10", unit]), collapse = "; ")),
  cbind(case = "Small rural county (typical of the 8 smallest counties modelled separately)", size_group = "1-10", med(small),
        units = paste(sort(small$unit), collapse = "; ")))
cases[, size_group := factor(size_group, levels = c("Under 1", "1-10", "Over 10"))]

# Ranges seen in the rows each model was fitted on
ra <- cy[, lapply(.SD, range), .SDcols = c("baseline_share_year", "bp_share_afternoon")]
rb <- cy[period == "After", lapply(.SD, range), .SDcols = c("baseline_share_year", "bp_share_afternoon", "bp_party_count")]
outside <- function(r, row) {
  v <- names(r)[vapply(names(r), function(nm) row[[nm]] < r[[nm]][1] || row[[nm]] > r[[nm]][2], TRUE)]
  if (length(v)) paste(v, collapse = ", ") else "none"
}
cases[, outside_range_model_a := vapply(seq_len(.N), function(i) outside(ra, cases[i]), "")]
cases[, outside_range_model_b := vapply(seq_len(.N), function(i) outside(rb, cases[i]), "")]
cases[, predicted_teen_share_morning_pct := predict(fa, newdata = cases)]
cases[, predicted_probability_below_baseline := predict(fb, newdata = cases)]

out <- cases[, .(case, size_group, units_behind_values, units, baseline_share_year, bp_share_afternoon, bp_party_count,
                 predicted_teen_share_morning_pct, predicted_probability_below_baseline, outside_range_model_a, outside_range_model_b)]
fwrite(out[, lapply(.SD, function(x) if (is.numeric(x)) signif(x, 6) else x)], "output/tables/model_cases.csv")
print(out)
cat("\nRanges in the fitted rows:\n model (a), 240 rows:\n"); print(ra); cat(" model (b), 120 rows:\n"); print(rb)
