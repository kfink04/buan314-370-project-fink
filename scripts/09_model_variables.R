# 09_model_variables.R
# Adds the four model predictors Katie chose on 2026-12-09 (documentation/model_plan.md)
# that are not yet in data/processed. It writes them to a new file,
# data/processed/model_variables.rds, with one row per county x school year x month
# (the same keys and rows as county_month.rds). It changes no existing processed file.
# It appends one wrangling-log row per step (steps 23-31) to documentation/wrangling_log.md.
# Steps 27-31 also write data/processed/model_county_year.rds (one row per county-school-year,
# 19 smallest counties pooled), added by Katie on 2026-12-09.
#
#   23 baseline_share_loyo  Mean of the county's before-period morning teen shares for the
#                           same calendar month, leaving out the row's own school year.
#                           For after-period rows this equals baseline_share. Decision:
#                           leave one year out (Katie, 2026-12-09).
#   24 size_group           county_size cut at 1 and 10 before-period crashes per weekday:
#                           "Under 1", "1-10", "Over 10".
#   25 bp_share_afternoon   Mean of the county's before-period afternoon teen shares over all
#                           before-period school months (months with no afternoon drivers left out).
#   26 bp_party_count       Mean over the county's before-period school months of the monthly mean
#                           parties per crash (n_parties) among school-month drivers, all hours and ages.
#
# Run from the project folder: source("scripts/09_model_variables.R")

suppressPackageStartupMessages(library(data.table))
script <- "scripts/09_model_variables.R"
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)

cm <- readRDS("data/processed/county_month.rds")
ct <- readRDS("data/processed/county.rds")
dr <- readRDS("data/processed/drivers.rds")
N  <- nrow(cm)
stopifnot(N == 3132)

mv <- cm[, .(county = as.character(county), school_year, month, period = as.character(period),
             teen_share_morning, teen_share_afternoon, baseline_share)]
steps <- list()
log_step <- function(step, what, why, before, after) steps[[length(steps) + 1]] <<- data.table(step, what, why, before, after)

# ---- 23. Leave-one-year-out baseline ---------------------------------------------------------
bef <- mv[period == "Before" & !is.na(teen_share_morning), .(county, month, school_year, s = teen_share_morning)]
mv[, baseline_share_loyo := {
  b <- bef[county == .BY$county & month == .BY$month]
  vapply(school_year, function(y) { v <- b[school_year != y, s]; if (length(v)) mean(v) else NA_real_ }, 0)
}, by = .(county, month)]
same_after <- mv[period == "After", isTRUE(all.equal(baseline_share_loyo, baseline_share))]
stopifnot(same_after)                                       # after rows: identical to baseline_share
n_tr <- mv[period == "Before" & !is.na(teen_share_morning) & !is.na(baseline_share_loyo), .N]
stopifnot(n_tr == 1263)                                     # as in the read-only check of 2026-12-09
log_step(23, sprintf("Added baseline_share_loyo: mean of the county's before-period morning teen shares for the same calendar month, leaving out the row's own school year. Equal to baseline_share on every after-period row. %s before-period rows with a share have it (of %s).",
                     fmt(n_tr), fmt(mv[period == "Before" & !is.na(teen_share_morning), .N])),
         "Katie 2026-12-09 (model_plan.md): the full baseline contains a before-period row's own outcome; leave one year out.", N, N)

# ---- 24. County size group ---------------------------------------------------------------------
mv[ct[, .(county = as.character(county), county_size)], county_size := i.county_size, on = "county"]
mv[, size_group := cut(county_size, c(-Inf, 1, 10, Inf), labels = c("Under 1", "1-10", "Over 10"), right = FALSE)]
tab24 <- mv[, .(counties = uniqueN(county)), by = size_group][order(size_group)]
stopifnot(!anyNA(mv$size_group))
log_step(24, sprintf("Added size_group from county_size (before-period crashes per school-month weekday): Under 1, 1-10, Over 10 (1 and 10 go to the higher group). Counties: %s.",
                     paste(sprintf("%s %d", tab24$size_group, tab24$counties), collapse = "; ")),
         "Katie 2026-12-09 (model_plan.md): predictor for both models.", N, N)

# ---- 25. Before-period afternoon teen share, county average -----------------------------------
bpa <- mv[period == "Before", .(bp_share_afternoon = mean(teen_share_afternoon, na.rm = TRUE)), by = county]
bpa[is.nan(bp_share_afternoon), bp_share_afternoon := NA_real_]
mv[bpa, bp_share_afternoon := i.bp_share_afternoon, on = "county"]
log_step(25, sprintf("Added bp_share_afternoon: the county's mean before-period afternoon teen share over its before-period school months (months with no afternoon drivers left out). %d counties have it; %d have none.",
                     bpa[!is.na(bp_share_afternoon), .N], bpa[is.na(bp_share_afternoon), .N]),
         "Katie 2026-12-09 (model_plan.md): predictor for both models, known before the outcome.", N, N)

# ---- 26. Before-period parties per crash, county average --------------------------------------
pc <- dr[school_month == TRUE & period == "Before", .(m = mean(n_parties, na.rm = TRUE)),
         by = .(county = as.character(county), school_year, month)]
bpp <- pc[, .(bp_party_count = mean(m, na.rm = TRUE)), by = county]
mv[bpp, bp_party_count := i.bp_party_count, on = "county"]
log_step(26, sprintf("Added bp_party_count: mean over the county's before-period school months of the monthly mean parties per crash (school-month drivers, all hours and ages). %d counties have it; %d have none.",
                     mv[!is.na(bp_party_count), uniqueN(county)], mv[is.na(bp_party_count), uniqueN(county)]),
         "Katie 2026-12-09 (model_plan.md): predictor for model (b), known before the outcome.", N, N)

# ---- Write ----------------------------------------------------------------------------------
out <- mv[, .(county = factor(county, levels = levels(cm$county)), school_year, month,
              baseline_share_loyo, size_group, bp_share_afternoon, bp_party_count)]
stopifnot(nrow(out) == N, !anyDuplicated(out, by = c("county", "school_year", "month")))
saveRDS(out, "data/processed/model_variables.rds")
cat(sprintf("Saved data/processed/model_variables.rds: %s rows, %d columns.\n", fmt(nrow(out)), ncol(out)))

# =====================================================================================
# Steps 27-31 (Katie, 2026-12-09): county-school-year table for both models, with the 19
# counties in size_group "Under 1" pooled into one unit (grouping uses before-period data only).
# Writes data/processed/model_county_year.rds. Counts come from county_month.rds, so the
# rows are the same school-month weekdays and morning window (6:00-8:59), drivers 16-18 / 25-64.
# =====================================================================================
small <- sort(unique(mv[size_group == "Under 1", county]))
stopifnot(length(small) == 19)
pool_name <- "Small counties (19)"
cmu <- copy(cm)[, county := as.character(county)][, unit := fifelse(county %in% small, pool_name, county)]
n_units <- uniqueN(cmu$unit)
log_step(27, sprintf("Pooled the %d counties with size_group Under 1 (%s) into one unit, '%s'; the other %d counties stay separate (%d units). No rows dropped; county-month rows only relabelled for steps 28-31.",
                     length(small), paste(small, collapse = ", "), pool_name, n_units - 1, n_units),
         "Katie 2026-12-09: pool the smallest counties by a before-period rule so the grouping is known on 1 July 2022.", N, N)

cy <- cmu[, .(n_teen_morning = sum(n_teen_morning), n_drivers_morning = sum(n_drivers_morning),
              n_teen_afternoon = sum(n_teen_afternoon), n_drivers_afternoon = sum(n_drivers_afternoon)),
          by = .(unit, period = as.character(period), school_year)]
cy[, teen_share_morning := fifelse(n_drivers_morning > 0, 100 * n_teen_morning / n_drivers_morning, NA_real_)]
stopifnot(nrow(cy) == n_units * 6, sum(cy$n_drivers_morning) == sum(cm$n_drivers_morning))
NY <- nrow(cy)
log_step(28, sprintf("Built the county-school-year table: one row per unit x school year (%d units x 6 school years = %s rows), summing the county-month morning counts; teen_share_morning = 100 x teen / drivers over the school year. Every row has morning drivers (fewest %s).",
                     n_units, fmt(NY), fmt(min(cy$n_drivers_morning))),
         "Katie 2026-12-09: one row per county-school-year instead of per county-month, to reduce chance noise in small counts.", 0, NY)

bf <- cy[period == "Before"]
cy[, baseline_share_year := {
  u <- .BY$unit
  vapply(school_year, function(y) { x <- bf[unit == u & school_year != y]; 100 * sum(x$n_teen_morning) / sum(x$n_drivers_morning) }, 0)
}, by = unit]
log_step(29, "Added baseline_share_year: the unit's before-period morning teen share pooled over the before-period school years other than the row's own (two years for before-period rows, all three for after-period rows).",
         "Katie 2026-12-09: leave one year out, so a training row's baseline never contains its own outcome.", NY, NY)

ug <- unique(mv[, .(county, size_group)])[, unit := fifelse(county %in% small, pool_name, county)]
ug <- unique(ug[, .(unit, size_group)]); stopifnot(!anyDuplicated(ug$unit))
cy[ug, size_group := i.size_group, on = "unit"]
bpa <- cmu[period == "Before", .(bp_share_afternoon = 100 * sum(n_teen_afternoon) / sum(n_drivers_afternoon)), by = unit]
cy[bpa, bp_share_afternoon := i.bp_share_afternoon, on = "unit"]
dru <- dr[school_month == TRUE & period == "Before", .(county = as.character(county), n_parties)][, unit := fifelse(county %in% small, pool_name, county)]
bpp <- dru[, .(bp_party_count = mean(n_parties, na.rm = TRUE)), by = unit]
cy[bpp, bp_party_count := i.bp_party_count, on = "unit"]
stopifnot(!anyNA(cy[, .(size_group, bp_share_afternoon, bp_party_count)]))
log_step(30, "Added size_group (the unit's group; the pooled unit is Under 1), bp_share_afternoon (the unit's before-period afternoon teen share pooled over all before-period school months) and bp_party_count (mean parties per crash over the unit's before-period school-month drivers, all hours and ages).",
         "Katie 2026-12-09 (model_plan.md): the chosen predictors, rebuilt for the county-school-year unit.", NY, NY)

cy[, below_baseline_year := fifelse(period == "After", as.integer(teen_share_morning < baseline_share_year), NA_integer_)]
yes <- cy[period == "After", sum(below_baseline_year)]; no <- cy[period == "After", sum(below_baseline_year == 0)]
log_step(31, sprintf("Added below_baseline_year: after-period rows 1 if the morning teen share is below baseline_share_year, else 0 (ties 0); missing on before-period rows. %d yes, %d no.", yes, no),
         "Katie 2026-12-09: yes-or-no target for model (b) on the county-school-year unit.", NY, NY)

cy[, period := factor(period, levels = c("Before", "After"))]
setcolorder(cy, c("unit", "period", "school_year"))
setorder(cy, unit, school_year)
saveRDS(cy, "data/processed/model_county_year.rds")
cat(sprintf("Saved data/processed/model_county_year.rds: %s rows, %d columns.\n", fmt(nrow(cy)), ncol(cy)))

st <- rbindlist(steps)
print(st)
lines <- c("", sprintf("### Run of %s on %s (R %s.%s)", script, format(Sys.time(), "%Y-%m-%d %H:%M %Z"), R.version$major, R.version$minor), "",
           "Steps 23-27 count rows of the new file data/processed/model_variables.rds (keys county, school_year, month; same 3,132 rows as county_month.rds). Steps 28-31 count rows of the new file data/processed/model_county_year.rds (0 rows before = new table). No existing processed file changed; no rows dropped.", "",
           "| Step | What changed | Why | Rows before | Rows after | Script |", "|---|---|---|---|---|---|",
           sprintf("| %d | %s | %s | %s | %s | %s |", st$step, st$what, st$why, fmt(st$before), fmt(st$after), script))
cat(lines, file = "documentation/wrangling_log.md", sep = "\n", append = TRUE)
