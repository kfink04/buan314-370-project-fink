# 16_export_page_data.R
# Data for the HTML report page (documentation/interactive_plan.md): builds, from the processed
# data, exactly the summary tables each view on the page needs and saves them together as one
# file, output/interactive/page_data.json. The page reads only this file.
#
# Views (Katie, 2026-12-12: Figure 7 dropped, as in the LaTeX report; model figures not on the page):
#   fig05      morning teen share, Before vs After          (static)
#   fig09      change in drivers per weekday, teens vs adults (static)
#   fig11      morning teen share by crash severity          (static)
#   fig13      teen share by hour, 5-10 a.m.                 (interactive)
#   explorer   place (state, size group or county) x crash severity x morning window, by hour and period
#              (Katie 2026-12-12, second version; interactive)
#   fig15      county shares, After vs Before                (interactive)
#   fig16      spread of the 54 monthly shares               (static; its Before mean and SD also draw fig05's band)
#   heatmap    correlation heat map of 35 county-month variables (interactive)
#
# Rules (CLAUDE.md):
#   - Only aggregates. No driver rows, no crash or party identifiers, no county-month values.
#   - Counties with fewer than 5 teen drivers in either period are grouped (fig15); every cell with
#     teen drivers is checked to hold at least 5 before the file is written.
#   - Labels come from documentation/codebook.md.
#   - Counts are exact. Only correlations and the box-plot statistics are rounded (3 decimals);
#     each summary and rounding is recorded in documentation/wrangling_log.md by this script.
# It then writes the same data, the project palette and the report's numbers (numbers.tex) into the
# marked blocks of docs/index.html, the hand-written HTML report, so the page follows the data.
# Changes no data in data/. Run from the project folder after scripts 03 and 09:
#   source("scripts/16_export_page_data.R")

suppressPackageStartupMessages({ library(data.table); library(jsonlite) })
dir.create("output/interactive", showWarnings = FALSE, recursive = TRUE)
out_file <- "output/interactive/page_data.json"

dr <- readRDS("data/processed/drivers.rds")
cm <- readRDS("data/processed/county_month.rds")
ct <- readRDS("data/processed/county.rds")

# ---- Codebook labels ------------------------------------------------------------------------
cb <- readLines("documentation/codebook.md", warn = FALSE)
lab_section <- function(from, to) {
  s <- grep(from, cb); e <- if (is.null(to)) length(cb) else grep(to, cb)
  r <- grep("^\\| [0-9]+ \\|", cb[s:e], value = TRUE); p <- strsplit(r, " | ", fixed = TRUE)
  setNames(trimws(vapply(p, `[`, "", 3)), trimws(vapply(p, `[`, "", 2)))
}
lab_dr <- lab_section("^## drivers.rds", "^## county_month.rds")
lab_cm <- lab_section("^## county_month.rds", "^## county.rds")
lab_ct <- lab_section("^## county.rds", "^## Check")
LL <- function(v, m) { x <- m[v]; if (is.na(x) || !nzchar(x)) v else unname(x) }
lab_mv <- lab_section("^## model_variables.rds", "^## model_county_year.rds")
unit_ct <- local({ s <- grep("^## county.rds", cb); e <- grep("^## model_variables.rds", cb)
  r <- grep("^\\| [0-9]+ \\|", cb[s:e], value = TRUE); p <- strsplit(r, " | ", fixed = TRUE)
  setNames(trimws(vapply(p, `[`, "", 5)), trimws(vapply(p, `[`, "", 2))) })
unit_cm <- local({ s <- grep("^## county_month.rds", cb); e <- grep("^## county.rds", cb)
  r <- grep("^\\| [0-9]+ \\|", cb[s:e], value = TRUE); p <- strsplit(r, " | ", fixed = TRUE)
  setNames(trimws(vapply(p, `[`, "", 5)), trimws(vapply(p, `[`, "", 2))) })

# ---- Rows every driver view starts from ---------------------------------------------------
in_scope <- dr[school_month == TRUE & period %in% c("Before", "After") & age_group %in% c("16-18", "25-64")]
in_scope[, period := as.character(period)][, age_group := as.character(age_group)]
morning  <- in_scope[window == "Morning"]                    # 6:00-8:59
hours    <- in_scope[hour %in% 5:10]                          # 5:00-10:59
sev_lab  <- c(fs = "Fatal or severe injury (codes 1-2)", other = "Other injury (codes 3-4)")
sev_of   <- function(s) fifelse(s %in% c("Fatal injury", "Suspected serious injury or severe injury"), sev_lab[["fs"]], sev_lab[["other"]])
per_ord  <- c("Before", "After")

# School-month weekdays per period (same rule as scripts/08_figures.R)
days <- data.table(d = seq(as.IDate("2016-07-01"), as.IDate("2025-06-30"), by = 1))
days <- days[wday(d) %in% 2:6 & month(d) %in% c(9:12, 1:5) & !(month(d) == 12L & mday(d) >= 18L)]
days[, sy := fifelse(month(d) >= 7L, year(d), year(d) - 1L)]
school_days <- list(Before = days[sy %in% 2016:2018, .N], After = days[sy %in% 2022:2024, .N])

# ---- fig05: morning teen share by period (2 records) --------------------------------------
fig05 <- morning[, .(teen_drivers = sum(teen), drivers = .N), by = period][match(per_ord, period)]

# ---- fig16 (and fig05's band): 54 monthly shares + box statistics per period -----------------
monthly <- morning[, .(teen_drivers = sum(teen), drivers = .N), by = .(period, school_year, month)]
monthly[, sort_m := fifelse(month >= 9L, month - 8L, month + 4L)]
setorder(monthly, school_year, sort_m)[, sort_m := NULL]
monthly[, share := 100 * teen_drivers / drivers]
r3 <- function(x) round(x, 3)
box <- monthly[, .(months = .N, min = r3(min(share)), q1 = r3(quantile(share, 0.25)), median = r3(median(share)),
                   q3 = r3(quantile(share, 0.75)), max = r3(max(share)), mean = r3(mean(share)), sd = r3(sd(share))),
               by = period][match(per_ord, period)]
monthly[, share := NULL]

# ---- fig09: morning drivers by age group and period (4 records) ----------------------------
fig09 <- morning[, .(drivers = .N), by = .(period, age_group)][order(match(period, per_ord), age_group)]

# ---- fig11: morning teen share by severity group and period (4 records) --------------------
fig11 <- morning[, .(teen_drivers = sum(teen), drivers = .N), by = .(severity_group = sev_of(severity), period)]
fig11 <- fig11[order(severity_group, match(period, per_ord))]

# ---- fig13: hour x period x severity group (24 records) --------------------------
fig13 <- hours[, .(teen_drivers = sum(teen), drivers = .N), by = .(period, hour, severity_group = sev_of(severity))]
fig13 <- fig13[order(match(period, per_ord), hour, severity_group)]

# ---- fig15: county shares by period, small counties grouped (40 records) --------------------
c15 <- morning[, .(teen = sum(teen), n = .N), by = .(county = as.character(county), period)]
c15 <- dcast(c15, county ~ period, value.var = c("teen", "n"), fill = 0)
small <- c15[teen_Before < 5 | teen_After < 5, county]
grp <- sprintf("%d small counties combined", length(small))
c15[, county_or_group := fifelse(county %in% small, grp, county)]
fig15 <- c15[, .(teen_drivers_before = sum(teen_Before), drivers_before = sum(n_Before),
                 teen_drivers_after = sum(teen_After), drivers_after = sum(n_After)), by = county_or_group]
fig15 <- fig15[order(-(drivers_before + drivers_after))]

# ---- explorer: place x severity x hour x period, and place x severity x window x period --------
# Places: all of California, the three county size groups (size_group in model_variables.rds) and the
# counties. Counties with fewer than 5 teen drivers in either period (6:00-8:59) are combined within
# their size group, as for Figure 6. Severity: all injury crashes, fatal or severe (codes 1-2), other
# injury (codes 3-4). Any count of teen drivers under 5 is published as missing and shown as "<5"
# (CLAUDE.md privacy rule); window totals are summed here, before that suppression, so the page never
# has to add up hidden cells.
mv <- readRDS("data/processed/model_variables.rds")
sgrp <- unique(mv[, .(county = as.character(county), size_group = as.character(size_group))])
stopifnot(!anyDuplicated(sgrp$county), nrow(sgrp) == 58)
small_cty <- merge(c15[, .(county, small = teen_Before < 5 | teen_After < 5)], sgrp, by = "county")
small_cty[, n_small := sum(small), by = size_group]
small_cty[, unit := fifelse(small, sprintf("%d small counties combined (%s)", n_small, size_group), county)]
hx <- merge(hours[, .(county = as.character(county), period, hour, teen, sev = fifelse(severity %in% c("Fatal injury", "Suspected serious injury or severe injury"), "fs", "other"))],
            small_cty[, .(county, unit, size_group)], by = "county")
size_lab <- c("Under 1" = "Size group: under 1 crash per weekday", "1-10" = "Size group: 1 to 10 crashes per weekday", "Over 10" = "Size group: over 10 crashes per weekday")
places <- rbind(data.table(id = "CA", label = "All of California", kind = "state", size_group = "", counties = 58L),
                data.table(id = names(size_lab), label = unname(size_lab), kind = "size", size_group = names(size_lab),
                           counties = as.integer(sgrp[, .N, by = size_group][match(names(size_lab), size_group), N])),
                small_cty[, .(label = unit[1], kind = "county", counties = .N), by = .(id = unit, size_group)][order(match(size_group, names(size_lab)), id)])
place_rows <- function(id, kind) if (kind == "state") hx else if (kind == "size") hx[size_group == id] else hx[unit == id]
sev_of_ex <- function(d, sv) if (sv == "all") d else d[sev == sv]
ex_hour <- rbindlist(lapply(seq_len(nrow(places)), function(k) rbindlist(lapply(c("all", "fs", "other"), function(sv) {
  d <- sev_of_ex(place_rows(places$id[k], places$kind[k]), sv)
  CJ(period = per_ord, hour = 5:10)[d[, .(teen = sum(teen), drivers = .N), by = .(period, hour)], on = .(period, hour), `:=`(teen = i.teen, drivers = i.drivers)][
    , `:=`(place = places$id[k], severity = sv)]
}))))
ex_hour[is.na(drivers), `:=`(teen = 0L, drivers = 0L)]
ex_win <- rbindlist(lapply(5:8, function(w0) ex_hour[hour %in% w0:(w0 + 2), .(window_start = w0, teen = sum(teen), drivers = sum(drivers)), by = .(place, severity, period)]))
n_suppressed <- c(hour = ex_hour[teen < 5, .N], window = ex_win[teen < 5, .N])
ex_hour[teen < 5, teen := NA_integer_]; ex_win[teen < 5, teen := NA_integer_]      # published as "<5"
stopifnot(ex_hour[, all(is.na(teen) | teen >= 5)], ex_win[, all(is.na(teen) | teen >= 5)],
          ex_win[place == "CA" & severity == "all" & window_start == 6, sum(drivers)] == nrow(morning))
explorer <- list(places = places[, .(id, label, kind, size_group, counties)],
                 hours = as.list(ex_hour[, .(place, severity, period, hour, teen_drivers = teen, drivers)]),        # stored by column, to keep the page small
                 windows = as.list(ex_win[, .(place, severity, period, window_start, teen_drivers = teen, drivers)]))

# ---- table1: key variables (written by scripts/15_paper_outputs.R from documentation/codebook.md) --
table1 <- fread("output/tables/key_variables.csv")
stopifnot(nrow(table1) == 15, identical(names(table1), c("variable", "row", "meaning", "units_or_values")))

# ---- table2: drivers behind the morning teen share (written by scripts/15_paper_outputs.R) ----
table2 <- fread("output/tables/cleaning_steps.csv", encoding = "UTF-8")
stopifnot(nrow(table2) == 5, identical(names(table2), c("drivers_counted", "defined_in_log_step", "rows")),
          table2$rows[5] == nrow(morning), table2$rows[4] == nrow(in_scope))

# ---- tables 4 to 7: the model tables, from the same output/tables files the PDF's tables use ----
# (scripts/15_paper_outputs.R formats them for LaTeX; the page formats them the same way: estimates
# and standard errors to 4 decimals, p-values to 3 or "<0.001", case values to 2 or 3 decimals)
term_lab <- data.table(term = c("(Intercept)", "baseline_share_year", "size_group1-10", "size_groupOver 10", "bp_party_count", "bp_share_afternoon"),
                       label = c("Intercept", "Baseline share, own year left out", "Size group 1-10", "Size group over 10",
                                 "Before-period parties per crash", "Before-period afternoon teen share"),
                       symbol = c("", "b|it", "M|i", "L|i", "q|i", "a|i"))
est_rows <- function(file, letter) {
  e <- fread(file.path("output/tables", file))
  e <- term_lab[e, on = "term"][!is.na(label)]; e <- e[order(match(term, term_lab$term))]
  e[, coefficient := paste0(letter, "|", seq_len(.N) - 1L)]
  e[, .(label, symbol, coefficient, estimate, std_error, p_value)]
}
fit_a <- fread("output/tables/model_a_fit.csv"); fit_b <- fread("output/tables/model_b_fit.csv")
cases <- fread("output/tables/model_cases.csv")
conf <- fread("output/tables/model_b_confusion.csv")
model_tables <- list(
  table4 = list(rows = est_rows("model_a_estimates.csv", "\u03b2"), n = fit_a$rows_used),
  table6 = list(rows = est_rows("model_b_estimates.csv", "\u03b3"), n = fit_b$rows_used),
  table5 = list(rows = cases[, .(case = sub(" \\(.*", "", case), size_group, units = units_behind_values, b = baseline_share_year,
                                 a = bp_share_afternoon, q = bp_party_count, y_hat = predicted_teen_share_morning_pct,
                                 pi_hat = predicted_probability_below_baseline)]),
  table7 = list(rows = conf[, .(actual = fifelse(actual == "yes (1)", "yes", "no"), predicted_yes, predicted_no)], cutoff = fit_b$cutoff))
stopifnot(nrow(model_tables$table4$rows) == 5, nrow(model_tables$table6$rows) == 6, nrow(model_tables$table5$rows) == 3, nrow(model_tables$table7$rows) == 2)

# ---- Figures 8 and 9: predicted against actual, from the model estimates (no new model fit) ----
# Predictions are computed from the coefficients in output/tables/model_a_estimates.csv and
# model_b_estimates.csv applied to data/processed/model_county_year.rds, then checked against the
# R-squared and classification counts in the fit files. Only unnamed pairs go to the page: no county,
# year or size group, rounded to 2 decimals (shares) or 3 (probabilities) and sorted, so no row can
# be matched to a county (Katie chose static figures with unnamed dots, 2026-12-12).
mcy <- readRDS("data/processed/model_county_year.rds")
xb <- function(e, d) {
  b <- setNames(e$estimate, e$term)
  b[["(Intercept)"]] + b[["baseline_share_year"]] * d$baseline_share_year + b[["size_group1-10"]] * (d$size_group == "1-10") +
    b[["size_groupOver 10"]] * (d$size_group == "Over 10") + b[["bp_share_afternoon"]] * d$bp_share_afternoon +
    (if ("bp_party_count" %in% names(b)) b[["bp_party_count"]] * d$bp_party_count else 0)
}
ma <- mcy[!is.na(teen_share_morning) & !is.na(baseline_share_year)]
ma_pred <- xb(fread("output/tables/model_a_estimates.csv"), ma)
r2a <- 1 - sum((ma$teen_share_morning - ma_pred)^2) / sum((ma$teen_share_morning - mean(ma$teen_share_morning))^2)
stopifnot(nrow(ma) == fit_a$rows_used, abs(r2a - fit_a$r_squared) < 0.001)
mb <- mcy[period == "After"]
mb_pred <- xb(fread("output/tables/model_b_estimates.csv"), mb)
mb_y <- as.integer(mb$teen_share_morning < mb$baseline_share_year)
stopifnot(nrow(mb) == fit_b$rows_used, sum(mb_y) == fit_b$yes,
          sum(mb_y == 1 & mb_pred >= 0.5) == conf[actual == "yes (1)", predicted_yes], sum(mb_y == 0 & mb_pred < 0.5) == conf[actual == "no (0)", predicted_no])
fig_model_a <- data.table(predicted = round(ma_pred, 2), actual = round(ma$teen_share_morning, 2))[order(predicted, actual)]
fig_model_b <- data.table(below = mb_y, predicted = round(mb_pred, 3))[order(below, predicted)]
model_fig <- list(points = fig_model_a, rmse = fit_a$rmse_percentage_points, r_squared = fit_a$r_squared,
                  before = mcy[period == "Before", .N], after = mcy[period == "After", .N])
model_fig_b <- list(points = fig_model_b, cutoff = fit_b$cutoff, above_1 = fit_b$n_above_1)   # counted before rounding

# ---- heatmap: correlations of 35 county-month variables (same as scripts/06_explore.R) ---------
X <- copy(cm)[, county := as.character(county)]
X[ct[, .(county = as.character(county), county_size, n_crashes_before)], `:=`(county_size = i.county_size, n_crashes_before = i.n_crashes_before), on = "county"]
X[, period_after := as.integer(period == "After")]
X[, month_of_school_year := fifelse(month >= 9L, month - 8L, month + 4L)]
num_txt <- function(x, drop = numeric(0)) { n <- suppressWarnings(as.numeric(x)); n[n %in% drop] <- NA; n }
base <- dr[school_month == TRUE & period %in% c("Before", "After")]
agg <- base[, .(
  year = mean(year), age = mean(age, na.rm = TRUE), hour = mean(hour, na.rm = TRUE),
  n_parties = mean(n_parties, na.rm = TRUE),
  NUMBER_KILLED = mean(num_txt(NUMBER_KILLED)), NUMBER_INJURED = mean(num_txt(NUMBER_INJURED)),
  COUNT_SEVERE_INJ = mean(num_txt(COUNT_SEVERE_INJ)), COUNT_VISIBLE_INJ = mean(num_txt(COUNT_VISIBLE_INJ)),
  COUNT_COMPLAINT_PAIN = mean(num_txt(COUNT_COMPLAINT_PAIN)),
  COUNT_BICYCLIST_KILLED = mean(num_txt(COUNT_BICYCLIST_KILLED)), COUNT_BICYCLIST_INJURED = mean(num_txt(COUNT_BICYCLIST_INJURED)),
  COUNT_MC_KILLED = mean(num_txt(COUNT_MC_KILLED)), COUNT_MC_INJURED = mean(num_txt(COUNT_MC_INJURED)),
  PARTY_NUMBER_KILLED = mean(num_txt(PARTY_NUMBER_KILLED)), PARTY_NUMBER_INJURED = mean(num_txt(PARTY_NUMBER_INJURED)),
  VEHICLE_YEAR = mean(num_txt(VEHICLE_YEAR, 9999), na.rm = TRUE),
  VICTIM_AGE = mean(num_txt(VICTIM_AGE, c(998, 999)), na.rm = TRUE),
  DISTANCE = mean(num_txt(DISTANCE), na.rm = TRUE), POSTMILE = mean(num_txt(POSTMILE), na.rm = TRUE),
  at_fault = mean(at_fault)), by = .(county = as.character(county), school_year, month)]
X <- merge(X, agg, by = c("county", "school_year", "month"), all.x = TRUE)
vars <- c("teen_share_morning", "below_baseline", "baseline_share", "period_after", "month_of_school_year",
          "n_drivers_morning", "n_teen_morning", "n_drivers_afternoon", "n_teen_afternoon", "teen_share_afternoon",
          "n_drivers_all_day", "n_teen_all_day", "teen_share_all_day", "county_size", "n_crashes_before",
          "year", "age", "hour", "n_parties", "NUMBER_KILLED", "NUMBER_INJURED", "COUNT_SEVERE_INJ", "COUNT_VISIBLE_INJ",
          "COUNT_COMPLAINT_PAIN", "COUNT_BICYCLIST_KILLED", "COUNT_BICYCLIST_INJURED", "COUNT_MC_KILLED", "COUNT_MC_INJURED",
          "PARTY_NUMBER_KILLED", "PARTY_NUMBER_INJURED", "VEHICLE_YEAR", "VICTIM_AGE", "DISTANCE", "POSTMILE", "at_fault")
drv_mean <- vars[which(vars == "year"):which(vars == "POSTMILE")]
lab_of <- function(v) {
  if (v == "period_after") return(paste0(LL("period", lab_cm), " (After = 1)"))
  if (v == "month_of_school_year") return(paste0(LL("month", lab_cm), " of school year (Sep = 1)"))
  if (v == "at_fault") return(paste0("Share ", LL("at_fault", lab_dr), " = 1"))
  if (v %in% drv_mean) return(paste0("Mean ", LL(v, lab_dr)))
  if (v %in% names(lab_ct)) return(LL(v, lab_ct))
  LL(v, lab_cm)
}
M  <- as.matrix(X[, ..vars])
Rm <- suppressWarnings(cor(M, use = "pairwise.complete.obs"))
Nm <- crossprod(!is.na(M))
heat <- list(variables = unname(vapply(vars, lab_of, "")),
             r = unname(lapply(seq_len(nrow(Rm)), function(i) round(Rm[i, ], 3))),   # NA -> null in JSON
             n = unname(lapply(seq_len(nrow(Nm)), function(i) as.integer(Nm[i, ]))))

# ---- Privacy checks before writing ----------------------------------------------------------
stopifnot(min(fig05$teen_drivers, fig11$teen_drivers, fig13$teen_drivers,
              fig15$teen_drivers_before, fig15$teen_drivers_after) >= 5,
          nrow(fig05) == 2, nrow(monthly) == 54, nrow(fig09) == 4, nrow(fig11) == 4, nrow(fig13) == 24, nrow(fig15) == 40,
          length(heat$variables) == 35,
          sum(fig05$drivers) == nrow(morning), sum(fig13$drivers) == nrow(hours))

# ---- Labels: codebook label for every field and category used on the page -------------------
labels <- list(
  period = LL("period", lab_dr), school_year = LL("school_year", lab_dr), month = LL("month", lab_dr),
  hour = LL("hour", lab_dr), age_group = LL("age_group", lab_dr), county_or_group = LL("county", lab_dr),
  severity_group = LL("severity", lab_dr),
  teen_drivers = paste0("Drivers: ", LL("teen", lab_dr)),
  drivers = paste0("Drivers: ", LL("age_group", lab_dr), " 16-18 or 25-64"),
  teen_drivers_before = paste0("Drivers: ", LL("teen", lab_dr), ", Before"), drivers_before = "Drivers aged 16-18 or 25-64, Before",
  teen_drivers_after  = paste0("Drivers: ", LL("teen", lab_dr), ", After"),  drivers_after  = "Drivers aged 16-18 or 25-64, After",
  teen_share = "Teen share (percent): 100 x teen drivers / drivers, computed on the page",
  school_days = "School-month weekdays in the period",
  teen_share_morning = LL("teen_share_morning", lab_cm), teen_share_morning_units = unit_cm[["teen_share_morning"]],
  share_change = "Change", share_change_units = "percentage points",
  period_display = list(Before = "Before 2016-17 to 2018-19", After = "After 2022-23 to 2024-25"),
  size_group = LL("size_group", lab_mv), size_group_units = unit_ct[["county_size"]],
  severity_codes = list(`Fatal or severe injury (codes 1-2)` = "1 - Fatal injury; 2 - Suspected serious injury or severe injury",
                        `Other injury (codes 3-4)` = "3 - Suspected minor injury or visible injury; 4 - Possible injury or complaint of pain"))

page <- list(
  about = list(
    title = "Later Bells, Later Crashes: data for the HTML report",
    source = "TIMS (UC Berkeley SafeTREC), SWITRS crash data; processed files data/processed/drivers.rds, county_month.rds and county.rds.",
    made_by = "scripts/16_export_page_data.R", made_on = format(Sys.time(), "%Y-%m-%d %H:%M %Z"),
    rows = "School-month weekdays, period Before (2016-17 to 2018-19) or After (2022-23 to 2024-25), drivers aged 16-18 or 25-64. Morning = 6:00-8:59.",
    privacy = "Aggregates only: no driver, crash or party identifiers and no county-month values. Counties with fewer than 5 teen drivers in a period are combined; every teen count here is 5 or more.",
    rounding = "Counts are exact. Correlations (heatmap$r) and the monthly box statistics (fig16_box) are rounded to 3 decimals. Shares are computed on the page from the counts.",
    association = "Association, not cause."),
  labels = labels,
  school_days = school_days,
  fig05 = fig05, fig09 = fig09, fig11 = fig11, fig13 = fig13, fig15 = fig15,
  fig16_monthly = monthly, fig16_box = box,
  explorer = explorer,
  table1 = table1,
  table2 = table2,
  model_a = model_fig, model_b = model_fig_b,
  table4 = model_tables$table4, table5 = model_tables$table5, table6 = model_tables$table6, table7 = model_tables$table7,
  heatmap = heat)
writeLines(toJSON(page, dataframe = "rows", na = "null", digits = NA, auto_unbox = TRUE, pretty = FALSE), out_file)

# ---- Report ---------------------------------------------------------------------------------
recs <- c(fig05 = nrow(fig05), fig09 = nrow(fig09), fig11 = nrow(fig11), fig13 = nrow(fig13),
          fig15 = nrow(fig15), `explorer places` = nrow(explorer$places), `explorer hours` = length(explorer$hours$place), `explorer windows` = length(explorer$windows$place), fig16_monthly = nrow(monthly), fig16_box = nrow(box), table1 = nrow(table1), table2 = nrow(table2), model_a = nrow(fig_model_a), model_b = nrow(fig_model_b), table4 = 5L, table5 = 3L, table6 = 6L, table7 = 2L,
          `heatmap (r + n cells)` = 2L * length(heat$variables)^2)
cat(sprintf("Saved %s (%s bytes)\n", out_file, format(file.size(out_file), big.mark = ",")))
print(data.table(view = names(recs), records = recs), row.names = FALSE)

# ---- Wrangling log: what was summarised, grouped and rounded ---------------------------------
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)
log_rows <- c(
  sprintf("| P1 | fig05: drivers summed by period: teen drivers and drivers (2 records). | %s | 2 |", fmt(nrow(morning))),
  sprintf("| P2 | fig16 and fig05 band: drivers summed by school year x month (54 records); per period the min, quartiles, median, max, mean and SD of the 54 monthly shares (2 records), **rounded to 3 decimals**. | %s | 56 |", fmt(nrow(morning))),
  sprintf("| P3 | fig09: drivers counted by period x age group (4 records); school-month weekdays %d Before, %d After. | %s | 4 |", school_days$Before, school_days$After, fmt(nrow(morning))),
  sprintf("| P4 | fig11: teen drivers and drivers summed by severity group (codes 1-2 vs 3-4) x period (4 records). | %s | 4 |", fmt(nrow(morning))),
  sprintf("| P5 | fig13: rows with crash hour 5-10 summed by period x hour x severity group (24 records); the page adds up the cells it shows. Smallest teen count %d. | %s | 24 |", min(fig13$teen_drivers), fmt(nrow(hours))),
  sprintf("| P6 | fig15: teen drivers and drivers summed by county x period; the %d counties with fewer than 5 teen drivers in either period are **combined into one group** (privacy rule), leaving 40 records. | %s | 40 |", length(small), fmt(nrow(morning))),
  sprintf("| P7 | heatmap: Pearson correlations of 35 county-month variables (pairwise complete rows, as in scripts/06_explore.R), **rounded to 3 decimals**, with the number of county-months behind each pair; no county-month values. | %s | 2,450 |", fmt(nrow(cm))),
  sprintf("| P9 | explorer: drivers summed by place x crash severity x crash hour (5-10) x period (%s records) and by place x severity x 3-hour morning window x period (%s records). Places: all of California, the 3 county size groups (size_group from model_variables.rds) and %d counties or groups, with counties under 5 teen drivers in a period (6:00-8:59) **combined within their size group**. Every teen-driver count under 5 is **published as missing and shown as <5** (%s hour cells, %s window cells). | %s | %s |", fmt(length(explorer$hours$place)), fmt(length(explorer$windows$place)), places[kind == "county", .N], fmt(n_suppressed[["hour"]]), fmt(n_suppressed[["window"]]), fmt(nrow(hours)), fmt(length(explorer$hours$place) + length(explorer$windows$place))),
  sprintf("| P10 | tables 4-7: no new summaries. Model estimates, standard errors and p-values (%d + %d terms), the 3 case predictions and the 2 x 2 classification counts are copied from output/tables (the files behind the PDF's Tables 4-7); the page **rounds** them as the PDF does: estimates and standard errors to 4 decimals, p-values to 3 (below 0.001 shown as <0.001), case shares and q to 2, probabilities to 3. | %d + %d model rows | %d |", nrow(model_tables$table4$rows), nrow(model_tables$table6$rows), model_tables$table4$n, model_tables$table6$n, nrow(model_tables$table4$rows) + nrow(model_tables$table6$rows) + 3L + 2L),
  sprintf("| P11 | model_a and model_b (Figures 8 and 9): predictions computed from the published model coefficients applied to model_county_year.rds (no new fit; checked against the R-squared and classification counts). Only unnamed pairs are published: predicted and actual morning teen share **rounded to 2 decimals** (%d pairs) and below baseline (0/1) with predicted probability **rounded to 3 decimals** (%d pairs), **sorted** so no pair can be matched to a county or year. | %d + %d | %d |", nrow(fig_model_a), nrow(fig_model_b), nrow(ma), nrow(mb), nrow(fig_model_a) + nrow(fig_model_b)),
  "| P8 | Nothing sampled: every view is under the page's limit of about 5,000 data points. Counts exact; shares computed on the page. | | |")
blk <- c("", sprintf("### Run of scripts/16_export_page_data.R on %s (R %s.%s)", format(Sys.time(), "%Y-%m-%d %H:%M %Z"), R.version$major, R.version$minor), "",
         sprintf("Data for the HTML report page, saved as %s and written into the marked data block of docs/index.html (with the palette and the report's numbers). No file in data/ is changed. Rows in = rows of the processed table summarised.", out_file), "",
         "| Step | What was summarised, grouped or rounded | Rows in | Records out |", "|---|---|---|---|", log_rows)
cat(blk, file = "documentation/wrangling_log.md", sep = "\n", append = TRUE)
cat("Added the page-data block to documentation/wrangling_log.md\n")

# ---- Write the data into the HTML report (docs/index.html) -----------------------------------
# The page is written by hand; this step only rewrites its three marked blocks, so the page
# follows the data on every run:
#   PALETTE  the project colors from output/style/palette.css
#   NUMBERS  each <span data-n="Name"> gets the value of \Name from report/static/tables/numbers.tex,
#            the same numbers as the PDF report
#   DATA     the page data above, inside <script id="page-data" type="application/json">
page_file <- "docs/index.html"
if (file.exists(page_file)) {
  html <- paste(readLines(page_file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  put_block <- function(html, start, end, content) {
    i <- regexpr(start, html, fixed = TRUE); j <- regexpr(end, html, fixed = TRUE)
    if (i < 0 || j < 0 || j < i) stop("Marker ", start, " or ", end, " missing in ", page_file)
    a <- i + attr(i, "match.length") - 1
    paste0(substr(html, 1, a), "\n", content, "\n", substr(html, j, nchar(html)))
  }
  # palette
  pal <- readLines("output/style/palette.css", warn = FALSE)
  pal <- pal[!grepl("^/\\*", pal)]
  html <- put_block(html, "/* PALETTE:START (written by scripts/16_export_page_data.R from output/style/palette.css; do not edit) */",
                    "/* PALETTE:END */", paste(pal, collapse = "\n"))
  # numbers: LaTeX value -> HTML text
  nt <- readLines("report/static/tables/numbers.tex", warn = FALSE, encoding = "UTF-8")
  nt <- regmatches(nt, regexec("^\\\\newcommand\\{\\\\([A-Za-z]+)\\}\\{(.*)\\}\\s*(%.*)?$", nt))
  nt <- Filter(length, nt)
  num_val <- setNames(vapply(nt, `[`, "", 3), vapply(nt, `[`, "", 2))
  minus <- "−"
  to_html <- function(v) {
    v <- trimws(v)
    math <- grepl("\\\\ensuremath|_\\{|_[A-Za-z]|\\\\,", v)
    v <- gsub("\\\\ensuremath\\{(.*)\\}", "\\1", v)
    v <- gsub("--", "–", v, fixed = TRUE)
    v <- gsub("~", " ", v, fixed = TRUE)
    v <- gsub("\\,", " ", v, fixed = TRUE)
    v <- gsub("&", "&amp;", v, fixed = TRUE); v <- gsub("<", "&lt; ", v, fixed = TRUE); v <- gsub(">", "&gt; ", v, fixed = TRUE)
    v <- gsub("&lt;  ", "&lt; ", v, fixed = TRUE); v <- gsub("&gt;  ", "&gt; ", v, fixed = TRUE)
    if (math) {
      v <- gsub("-", minus, v, fixed = TRUE)
      v <- gsub("([A-Za-z])_\\{([A-Za-z]+)\\}", "<i>\\1</i><sub>\\2</sub>", v)
      v <- gsub("([A-Za-z])_([A-Za-z])", "<i>\\1</i><sub>\\2</sub>", v)
    }
    if (grepl("\\\\", v)) stop("Cannot show this LaTeX in the page: ", v)
    v
  }
  used <- unique(regmatches(html, gregexpr('data-n="[A-Za-z]+"', html))[[1]])
  used <- sub('data-n="([A-Za-z]+)"', "\\1", used)
  missing <- setdiff(used, names(num_val))
  if (length(missing)) stop("Not in numbers.tex: ", paste(missing, collapse = ", "))
  for (nm in used) {
    pat <- sprintf('(<span data-n="%s">).*?(</span>)', nm)
    html <- gsub(pat, paste0("\\1", gsub("\\\\", "\\\\\\\\", to_html(num_val[[nm]])), "\\2"), html, perl = TRUE)
  }
  # data (escape "</" so the JSON cannot close the script element)
  js <- gsub("</", "<\\/", toJSON(page, dataframe = "rows", na = "null", digits = NA, auto_unbox = TRUE), fixed = TRUE)
  html <- put_block(html, "<!-- DATA:START (written by scripts/16_export_page_data.R; do not edit) -->", "<!-- DATA:END -->",
                    paste0('<script id="page-data" type="application/json">', js, "</script>"))
  con <- file(page_file, open = "w", encoding = "UTF-8"); writeLines(html, con, useBytes = TRUE); close(con)
  cat(sprintf("Wrote the palette, %d numbers and the page data into %s (%s bytes)\n", length(used), page_file,
              format(file.size(page_file), big.mark = ",")))
} else cat("No", page_file, "yet: the page data were written only to", out_file, "\n")

# ---- Copy of the PDF report for the page's "PDF report (local copy)" link ----------------------
# GitHub Pages publishes only the docs/ folder, so the page links to a copy of the report PDF kept
# next to it (Katie, 2026-12-13). The copy is refreshed from report/ on every run.
if (file.exists("report/Later_Bells_Later_Crashes.pdf")) {
  invisible(file.copy("report/Later_Bells_Later_Crashes.pdf", "docs/Later_Bells_Later_Crashes.pdf", overwrite = TRUE))
  cat("Copied report/Later_Bells_Later_Crashes.pdf to docs/ for the page's local PDF link\n")
}
