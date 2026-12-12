# 06_explore.R
# Exploration tables for the 12 sub-questions in documentation/eda_plan.md.
# Numbers only: no charts and no interpretation. Read-only on the processed data.
#
# Reads:  data/processed/drivers.rds, documentation/codebook.md (for variable labels)
# Writes: output/tables/sq01_*.csv ... sq12_*.csv  (one or more tables per sub-question)
#         output/check/morning_drivers_before_after.csv  (a small extract, no IDs, for
#         re-checking cells in a spreadsheet; it fits in Excel)
#
# Rules applied to every table:
# - every share, mean or median has the count behind it in the same row;
# - a column "Fewer than 30 rows" is "YES" when the group behind a row has < 30 rows;
# - headings use the codebook label of a variable where the codebook has one, and the
#   variable name where the label is still blank.
# Rows used, unless a table says otherwise (eda_plan.md): school-month weekdays in the
# Before or After period; the teen share uses drivers aged 16-18 or 25-64 in the
# Morning window (6:00-8:59).
#
# Run from the project folder: source("scripts/06_explore.R")

suppressPackageStartupMessages(library(data.table))
dir.create("output/tables", recursive = TRUE, showWarnings = FALSE)
dir.create("output/check", recursive = TRUE, showWarnings = FALSE)
dr <- readRDS("data/processed/drivers.rds")

# ---- labels from the codebook (driver table section) ----------------------------------
cb <- readLines("documentation/codebook.md", warn = FALSE)
s <- grep("^## drivers.rds", cb); e <- grep("^## county_month.rds", cb)
rows <- grep("^\\| [0-9]+ \\|", cb[s:e], value = TRUE)
parts <- strsplit(rows, " | ", fixed = TRUE)
lab_map <- setNames(trimws(vapply(parts, `[`, "", 3)), trimws(vapply(parts, `[`, "", 2)))
L <- function(v) { x <- lab_map[[v]]; if (is.null(x) || !nzchar(x)) v else x }

flag <- function(n) fifelse(n < 30, "YES", "")
pct  <- function(a, b) round(100 * a / b, 2)
save <- function(dt, file) { fwrite(dt, file.path("output/tables", file)); cat("\n==", file, "==\n"); print(dt, row.names = FALSE); invisible(dt) }

# Base rows
base <- dr[school_month == TRUE & period %in% c("Before", "After")]
base[, period := factor(as.character(period), levels = c("Before", "After"))]
scope <- base[age_group %in% c("16-18", "25-64")]
morn  <- scope[window == "Morning"]
cat(sprintf("Rows: school-month weekdays Before/After %s; aged 16-18 or 25-64 %s; of those in the Morning window %s.\n",
            format(nrow(base), big.mark = ","), format(nrow(scope), big.mark = ","), format(nrow(morn), big.mark = ",")))

# School-month weekdays in each period (for per-weekday rates)
days <- data.table(d = seq(as.IDate("2016-07-01"), as.IDate("2025-06-30"), by = 1))
days <- days[wday(d) %in% 2:6 & month(d) %in% c(9:12, 1:5) & !(month(d) == 12L & mday(d) >= 18L)]
days[, sy := fifelse(month(d) >= 7L, year(d), year(d) - 1L)]
n_days <- c(Before = days[sy %in% 2016:2018, .N], After = days[sy %in% 2022:2024, .N])

# ---- SQ1: drivers by age group ----------------------------------------------------------
t1 <- base[, .(Drivers = .N), by = .(g = age_group)][order(g)]
t1[, `% of drivers` := pct(Drivers, sum(Drivers))]
t1 <- rbind(t1, data.table(g = "Total", Drivers = sum(t1$Drivers), `% of drivers` = 100))
t1[, `Fewer than 30 rows` := flag(Drivers)]; setnames(t1, "g", L("age_group"))
save(t1, "sq01_age_group.csv")

# ---- SQ2: drivers by crash hour ----------------------------------------------------------
t2 <- base[, .(Drivers = .N), by = .(h = hour)][order(h)]
t2[, h := fifelse(is.na(h), "Unknown", as.character(h))]
t2[, `% of drivers` := pct(Drivers, sum(Drivers))]
t2[, `In 6:00-8:59` := fifelse(h %in% c("6", "7", "8"), "YES", "")]
t2 <- rbind(t2, data.table(h = "Total 6:00-8:59", Drivers = base[hour %in% 6:8, .N],
                           `% of drivers` = pct(base[hour %in% 6:8, .N], nrow(base)), `In 6:00-8:59` = "YES"),
            data.table(h = "Total, all hours", Drivers = nrow(base), `% of drivers` = 100, `In 6:00-8:59` = ""))
t2[, `Fewer than 30 rows` := flag(Drivers)]; setnames(t2, "h", L("hour"))
save(t2, "sq02_hour.csv")

# ---- SQ3: severity of morning in-scope drivers' crashes ----------------------------------
t3 <- morn[, .(Drivers = .N), by = .(s = severity)][order(s, decreasing = TRUE)]
t3[, `% of drivers` := pct(Drivers, sum(Drivers))]
t3[, s := as.character(s)]
t3 <- rbind(t3, data.table(s = "Total", Drivers = sum(t3$Drivers), `% of drivers` = 100))
t3[, `Fewer than 30 rows` := flag(Drivers)]; setnames(t3, "s", L("severity"))
save(t3, "sq03_severity.csv")

# ---- monthly statewide morning teen share (used by SQ4, SQ6, SQ7) ----------------------
mon <- morn[, .(teen_drivers = sum(teen), drivers = .N), by = .(period, school_year, month)]
mon[, ord := fifelse(month >= 9L, month - 8L, month + 4L)]
setorder(mon, school_year, ord)
mon[, share_exact := 100 * teen_drivers / drivers]   # unrounded, used for mean and SD
mon[, share := round(share_exact, 2)]
before_mean <- mean(mon[period == "Before", share_exact]); before_sd <- sd(mon[period == "Before", share_exact])
n_before_months <- mon[period == "Before", .N]

# ---- SQ4: before-period monthly shares and their spread ---------------------------------
t4a <- mon[period == "Before", .(sy = school_year, m = month, `Teen drivers (16-18)` = teen_drivers,
                                 `Drivers aged 16-18 or 25-64` = drivers, `Morning teen share (%)` = share,
                                 `Fewer than 30 rows` = flag(drivers))]
setnames(t4a, c("sy", "m"), c(L("school_year"), L("month")))
save(t4a, "sq04_before_monthly_shares.csv")
t4b <- data.table(Statistic = c("Mean of monthly shares (%)", "Standard deviation (percentage points)",
                                "Minimum (%)", "Median (%)", "Maximum (%)"),
                  Value = round(c(before_mean, before_sd, min(mon[period == "Before", share_exact]),
                                  median(mon[period == "Before", share_exact]), max(mon[period == "Before", share_exact])), 3),
                  `Months behind it` = n_before_months,
                  `Drivers behind it` = mon[period == "Before", sum(drivers)])
save(t4b, "sq04_before_monthly_summary.csv")

# ---- SQ5: morning teen share Before vs After -----------------------------------------------
t5 <- morn[, .(`Teen drivers (16-18)` = sum(teen), `Drivers aged 16-18 or 25-64` = .N), by = .(p = period)][order(p)]
t5[, `Morning teen share (%)` := pct(`Teen drivers (16-18)`, `Drivers aged 16-18 or 25-64`)]
t5[, p := as.character(p)]
t5 <- rbind(t5, data.table(p = "Change, After minus Before (percentage points)", `Teen drivers (16-18)` = NA,
                           `Drivers aged 16-18 or 25-64` = NA, `Morning teen share (%)` = round(diff(t5$`Morning teen share (%)`), 2)))
t5[, `Fewer than 30 rows` := fifelse(is.na(`Drivers aged 16-18 or 25-64`), "", flag(`Drivers aged 16-18 or 25-64`))]
setnames(t5, "p", L("period"))
save(t5, "sq05_share_before_after.csv")

# ---- SQ6: change compared with one SD ----------------------------------------------------------
chg <- 100 * (t5[[2]][2] / t5[[3]][2] - t5[[2]][1] / t5[[3]][1])   # unrounded change
t6 <- data.table(Measure = c("Change in morning teen share, After minus Before (percentage points)",
                             "One standard deviation of the before-period monthly share (percentage points)",
                             "Change divided by one standard deviation",
                             "Fall larger than one standard deviation?"),
                 Value = c(sprintf("%.3f", chg), sprintf("%.3f", before_sd), sprintf("%.2f", chg / before_sd),
                           if (-chg > before_sd) "Yes" else "No"),
                 `Counts behind it` = c(sprintf("%s Before and %s After drivers", format(t5[[3]][1], big.mark = ","), format(t5[[3]][2], big.mark = ",")),
                                        sprintf("%d before-period months (%s drivers)", n_before_months, format(t4b$`Drivers behind it`[1], big.mark = ",")),
                                        "as above", "as above"))
save(t6, "sq06_change_vs_sd.csv")

# ---- SQ7: all 54 monthly shares in date order -------------------------------------------
t7 <- mon[, .(p = period, sy = school_year, m = month, `Teen drivers (16-18)` = teen_drivers,
              `Drivers aged 16-18 or 25-64` = drivers, `Morning teen share (%)` = share,
              `Before-period mean (%)` = round(before_mean, 2), `Before-period SD (pp)` = round(before_sd, 3),
              `Fewer than 30 rows` = flag(drivers))]
setnames(t7, c("p", "sy", "m"), c(L("period"), L("school_year"), L("month")))
save(t7, "sq07_monthly_shares_all.csv")

# ---- SQ8: by school year --------------------------------------------------------------------
t8 <- morn[, .(p = period[1], `Teen drivers (16-18)` = sum(teen), `Drivers aged 16-18 or 25-64` = .N), by = .(sy = school_year)][order(sy)]
t8[, `Morning teen share (%)` := pct(`Teen drivers (16-18)`, `Drivers aged 16-18 or 25-64`)]
t8[, `Fewer than 30 rows` := flag(`Drivers aged 16-18 or 25-64`)]
setnames(t8, c("sy", "p"), c(L("school_year"), L("period")))
save(t8, "sq08_school_year.csv")

# ---- SQ9: teen and adult morning drivers per school-month weekday ------------------------
t9 <- morn[, .(`Teen drivers (16-18)` = sum(teen), `Drivers aged 25-64` = sum(!teen)), by = .(p = period)][order(p)]
t9[, `School-month weekdays` := n_days[as.character(p)]]
t9[, `Teen drivers per weekday` := round(`Teen drivers (16-18)` / `School-month weekdays`, 3)]
t9[, `Drivers 25-64 per weekday` := round(`Drivers aged 25-64` / `School-month weekdays`, 3)]
t9[, p := as.character(p)]
t9 <- rbind(t9, data.table(p = "Change, After minus Before", `Teen drivers (16-18)` = diff(t9$`Teen drivers (16-18)`),
                           `Drivers aged 25-64` = diff(t9$`Drivers aged 25-64`), `School-month weekdays` = diff(t9$`School-month weekdays`),
                           `Teen drivers per weekday` = round(diff(t9$`Teen drivers per weekday`), 3),
                           `Drivers 25-64 per weekday` = round(diff(t9$`Drivers 25-64 per weekday`), 3)))
t9[, `Fewer than 30 rows` := fifelse(p %in% c("Before", "After"), flag(pmin(`Teen drivers (16-18)`, `Drivers aged 25-64`)), "")]
setnames(t9, "p", L("period"))
save(t9, "sq09_teen_and_adult_counts.csv")

# ---- SQ10: by calendar month and period -------------------------------------------------
t10 <- morn[, .(teen = sum(teen), n = .N), by = .(month, period)]
t10 <- dcast(t10, month ~ period, value.var = c("teen", "n"))
t10[, ord := fifelse(month >= 9L, month - 8L, month + 4L)]; setorder(t10, ord)
t10 <- t10[, .(m = month, `Before: teen drivers` = teen_Before, `Before: drivers aged 16-18 or 25-64` = n_Before,
               `Before: morning teen share (%)` = pct(teen_Before, n_Before),
               `After: teen drivers` = teen_After, `After: drivers aged 16-18 or 25-64` = n_After,
               `After: morning teen share (%)` = pct(teen_After, n_After),
               `Change (percentage points)` = round(pct(teen_After, n_After) - pct(teen_Before, n_Before), 2),
               `Fewer than 30 rows` = flag(pmin(n_Before, n_After)))]
setnames(t10, "m", L("month"))
save(t10, "sq10_month_by_period.csv")

# ---- SQ11: severity group and period ----------------------------------------------------
morn[, sev_group := fifelse(severity %in% c("Fatal injury", "Suspected serious injury or severe injury"),
                            "Fatal or severe injury", "Other injury (visible or complaint of pain)")]
t11 <- morn[, .(`Teen drivers (16-18)` = sum(teen), `Drivers aged 16-18 or 25-64` = .N), by = .(g = sev_group, p = period)][order(g, p)]
t11[, `Morning teen share (%)` := pct(`Teen drivers (16-18)`, `Drivers aged 16-18 or 25-64`)]
t11[, `Fewer than 30 rows` := flag(`Drivers aged 16-18 or 25-64`)]
t11[, p := as.character(p)]
setnames(t11, c("g", "p"), c(paste0(L("severity"), " (grouped)"), L("period")))
save(t11, "sq11_severity_by_period.csv")

# ---- SQ12: by county (counties with fewer than 5 teen drivers in either period grouped) ----
cc <- morn[, .(teen = sum(teen), n = .N), by = .(county = as.character(county), period)]
cc <- dcast(cc, county ~ period, value.var = c("teen", "n"), fill = 0)
small <- cc[teen_Before < 5 | teen_After < 5, county]
cc[, grp := fifelse(county %in% small, sprintf("Other counties, grouped (%d counties with fewer than 5 teen drivers in a period)", length(small)), county)]
t12 <- cc[, .(teen_Before = sum(teen_Before), n_Before = sum(n_Before), teen_After = sum(teen_After), n_After = sum(n_After)), by = grp]
t12 <- t12[, .(g = grp, `Before: teen drivers` = teen_Before, `Before: drivers aged 16-18 or 25-64` = n_Before,
               `Before: morning teen share (%)` = pct(teen_Before, n_Before),
               `After: teen drivers` = teen_After, `After: drivers aged 16-18 or 25-64` = n_After,
               `After: morning teen share (%)` = pct(teen_After, n_After),
               `Change (percentage points)` = round(pct(teen_After, n_After) - pct(teen_Before, n_Before), 2),
               `Fewer than 30 rows` = flag(pmin(n_Before, n_After)))]
setorder(t12, `Change (percentage points)`)
setnames(t12, "g", L("county"))
save(t12, "sq12_county_by_period.csv")
stopifnot(min(t12$`Before: teen drivers`, t12$`After: teen drivers`) >= 5)   # privacy rule (CLAUDE.md)

# ---- extract for spreadsheet checks (no IDs; stays on Katie's computer, *.csv is not posted) ----
fwrite(morn[, .(period, school_year, month, county, age, age_group, teen, hour, severity)],
       "output/check/morning_drivers_before_after.csv")
cat(sprintf("\nWrote 13 tables to output/tables and a %s-row check extract to output/check.\n", format(nrow(morn), big.mark = ",")))

# =====================================================================================
# Correlation matrix (added 2026-12-08)
# Unit: one row per county-month (county_month.rds, 3,132 rows), because the two targets
# (teen_share_morning, below_baseline) are county-month variables. Driver-level numeric
# variables enter as county-month means over all drivers on that county-month's
# school-month weekdays; driver-level TRUE/FALSE variables enter as the share coded 1.
# Pearson correlations, each pair using the county-months where both are present.
# Association only.
# =====================================================================================
dir.create("output/figures", recursive = TRUE, showWarnings = FALSE)
cm <- readRDS("data/processed/county_month.rds")
ct <- readRDS("data/processed/county.rds")

# labels for county_month and county variables too
lab_section <- function(from, to) {
  s <- grep(from, cb); e <- if (is.null(to)) length(cb) else grep(to, cb)
  r <- grep("^\\| [0-9]+ \\|", cb[s:e], value = TRUE); p <- strsplit(r, " | ", fixed = TRUE)
  setNames(trimws(vapply(p, `[`, "", 3)), trimws(vapply(p, `[`, "", 2)))
}
lab_cm <- lab_section("^## county_month.rds", "^## county.rds")
lab_ct <- lab_section("^## county.rds", "^## Check")
LL <- function(v, m) { x <- m[v]; if (is.na(x) || !nzchar(x)) v else unname(x) }

X <- copy(cm)[, county := as.character(county)]
X[ct[, .(county = as.character(county), county_size, n_crashes_before)], `:=`(county_size = i.county_size, n_crashes_before = i.n_crashes_before), on = "county"]
X[, period_after := as.integer(period == "After")]                       # 0/1: After = 1, Before = 0
X[, month_of_school_year := fifelse(month >= 9L, month - 8L, month + 4L)]  # Sep = 1 ... May = 9

num_txt <- function(x, drop = numeric(0)) { n <- suppressWarnings(as.numeric(x)); n[n %in% drop] <- NA; n }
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
  if (v == "at_fault") return(paste0("Share ", L("at_fault"), " = 1"))
  if (v %in% drv_mean) return(paste0("Mean ", L(v)))
  if (v %in% names(lab_ct)) return(LL(v, lab_ct))
  LL(v, lab_cm)
}
labs <- vapply(vars, lab_of, "")
M  <- as.matrix(X[, ..vars])
R  <- cor(M, use = "pairwise.complete.obs")
Nn <- crossprod(!is.na(M))
dimnames(R) <- dimnames(Nn) <- list(labs, labs)
out_R <- data.table(Variable = labs, round(R, 3)); fwrite(out_R, "output/tables/correlation_matrix.csv")
fwrite(data.table(Variable = labs, Nn), "output/tables/correlation_matrix_rows.csv")
cat(sprintf("\nCorrelation matrix: %d variables; %s county-month rows; rows per pair %s to %s (each pair uses rows where both are present).\n",
            length(vars), format(nrow(X), big.mark = ","), format(min(Nn), big.mark = ","), format(max(Nn), big.mark = ",")))

# Pairs with |r| >= 0.2, strongest first
ut <- which(upper.tri(R), arr.ind = TRUE)
pairs <- data.table(`Variable 1` = labs[ut[, 1]], `Variable 2` = labs[ut[, 2]], r = round(R[ut], 3), Rows = Nn[ut])
pairs <- pairs[abs(r) >= 0.2][order(-abs(r))]
save(pairs, "correlation_pairs_abs_0.2.csv")

# Heat map: blue (negative) - light gray (0) - red (positive), value printed in each cell
pal <- colorRampPalette(c("#257de0", "#efefef", "#ec4647"))(201)
k <- length(vars)
# Katie 2026-12-09 (review problem 4): finding title, data source and true rows per pair.
offd <- Nn; diag(offd) <- NA
tg <- labs[match(c("teen_share_morning", "below_baseline"), vars)]
n02 <- vapply(tg, function(t) sum(abs(R[t, setdiff(labs, t)]) >= 0.2, na.rm = TRUE), 0)
title_hm <- sprintf("Few variables move with the two targets: only %d of %d reach a correlation of 0.2 or more with the morning teen share, and %d with below baseline",
                    n02[1], k_all <- length(vars) - 1, n02[2])
# Katie 2026-12-09: static version must be legible at report size (landscape, 9 x 6.5 in).
# Values printed only where |r| >= 0.2 (off the diagonal); labels larger; exact values in the HTML version.
# Katie 2026-12-12: the caption no longer mentions the HTML version (the static report has none).
source("scripts/figure_style.R")
pt <- function(p) p / fig_pointsize                                   # cex for a size in points
mfmt <- function(x) sub("^(-?)0\\.", "\\1.", sprintf("%.2f", x))       # -0.52 -> -.52
draw_hm <- function() {
  par(omi = c(0.75, 0.05, 0.55, 0.05), mai = c(0.05, 2.35, 0.25, 0.55), xpd = FALSE)
  image(1:k, 1:k, t(R[k:1, ]), col = pal, zlim = c(-1, 1), axes = FALSE, xlab = "", ylab = "")
  abline(h = 0.5:(k + 0.5), v = 0.5:(k + 0.5), col = "white", lwd = 0.6)
  txt <- t(R[k:1, ]); show <- !is.na(txt) & abs(txt) >= 0.2 & row(txt) + col(txt) != k + 1   # skip the diagonal
  xx <- rep(1:k, k)[show]; yy <- rep(1:k, each = k)[show]
  text(xx, yy, sub("-", "\u2212", mfmt(txt[show])), cex = pt(5.5), col = ifelse(abs(txt[show]) > 0.7, "white", "#222222"))
  text(rep(1:k, k)[is.na(txt)], rep(1:k, each = k)[is.na(txt)], "NA", cex = pt(5), col = "#555555")
  # columns are numbered; the numbers match the numbered row labels (keeps the cells wide enough for printed values)
  axis(3, at = 1:k, labels = 1:k, las = 1, cex.axis = pt(6), tick = FALSE, line = -0.9, col.axis = "#222222")
  axis(2, at = 1:k, labels = rev(sprintf("%s  %2d", labs, 1:k)), las = 1, cex.axis = pt(6.5), tick = FALSE, line = -0.6, col.axis = "#222222")
  usr <- par("usr"); kx <- usr[2] + 0.6; ys <- seq(usr[3] + 4, usr[4] - 4, length.out = 202)
  par(xpd = NA)
  rect(kx, ys[-202], kx + 0.9, ys[-1], col = pal, border = NA)
  text(kx + 1.2, c(ys[1], mean(ys), ys[202]), c("\u22121", "0", "+1"), adj = 0, cex = pt(7), col = "#222222")
  text(kx + 0.45, ys[202] + 1.3, "r", cex = pt(8), col = "#222222")
  mtext(paste(strwrap(title_hm, width = 110), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 0.6, padj = 0,
        cex = pt(10.5), col = "#222222")
  mtext(paste(strwrap(sprintf("Source: TIMS (UC Berkeley SafeTREC), SWITRS crash data, processed file data/processed/county_month.rds. Pearson correlations between %d county-month variables. Rows: %s county-months; each pair uses only the rows where both values are present, from %s to %s rows (at most %s for pairs with below baseline, which is labelled for %s county-months only). Column numbers match the numbered rows. Values printed only where the correlation is 0.2 or more in size; NA: correlation not defined because one variable does not vary in the rows shared.",
                              length(vars), format(nrow(X), big.mark = ","), format(min(offd, na.rm = TRUE), big.mark = ","),
                              format(max(offd, na.rm = TRUE), big.mark = ","), format(Nn[tg[2], tg[2]], big.mark = ","), format(Nn[tg[2], tg[2]], big.mark = ",")), width = 190), collapse = "\n"),
        side = 1, outer = TRUE, adj = 0, line = 0.2, padj = 1, cex = pt(7), col = "#555555")
}
fig_save("correlation_heatmap", draw_hm, width = 9, height = 6.5)   # landscape: a sideways page in the LaTeX report, a full slide

# Full version kept alongside (Katie 2026-12-09): every value printed, all 35 names on both axes,
# same title and source caption. Too small to read in the PDF report; kept for reference.
png("output/figures/correlation_heatmap_full.png", width = 2600, height = 2560, res = 150)
par(oma = c(4.5, 1.5, 4.5, 1), mar = c(1, 22, 22, 6), family = "sans")
image(1:k, 1:k, t(R[k:1, ]), col = pal, zlim = c(-1, 1), axes = FALSE, xlab = "", ylab = "")
abline(h = 0.5:(k + 0.5), v = 0.5:(k + 0.5), col = "white", lwd = 1)
txt <- t(R[k:1, ]); vv <- formatC(txt, format = "f", digits = 2)
text(rep(1:k, k), rep(1:k, each = k), vv, cex = 0.55, col = ifelse(abs(txt) > 0.7, "white", "#222222"))
axis(3, at = 1:k, labels = labs, las = 2, cex.axis = 0.7, tick = FALSE, line = -0.5)
axis(2, at = 1:k, labels = rev(labs), las = 1, cex.axis = 0.7, tick = FALSE, line = -0.5)
usr <- par("usr"); kx <- usr[2] + 0.6; ys <- seq(usr[3] + 2, usr[4] - 2, length.out = 202)
par(xpd = TRUE)
rect(kx, ys[-202], kx + 0.8, ys[-1], col = pal, border = NA)
text(kx + 1.0, c(ys[1], mean(ys), ys[202]), c("-1", "0", "+1"), adj = 0, cex = 0.8)
text(kx + 0.4, ys[202] + 1, "r", cex = 0.9)
mtext(title_hm, side = 3, outer = TRUE, adj = 0, line = 1.2, cex = 1.35, col = "#222222")
mtext(paste(strwrap(sprintf("Source: TIMS (UC Berkeley SafeTREC), SWITRS crash data, processed file data/processed/county_month.rds. Pearson correlations between %d county-month variables. Rows: %s county-months; each pair uses only the rows where both values are present, from %s to %s rows (at most %s for pairs with below baseline, which is labelled for %s county-months only). NA: correlation not defined because one variable does not vary in the rows shared.",
                            length(vars), format(nrow(X), big.mark = ","), format(min(offd, na.rm = TRUE), big.mark = ","),
                            format(max(offd, na.rm = TRUE), big.mark = ","), format(Nn[tg[2], tg[2]], big.mark = ","), format(Nn[tg[2], tg[2]], big.mark = ",")), width = 190), collapse = "\n"),
      side = 1, outer = TRUE, adj = 0, line = 0.3, padj = 1, cex = 0.85, col = "#555555")
invisible(dev.off())
cat("Saved output/figures/correlation_heatmap_full.png\n")
cat("Saved output/figures/correlation_heatmap.png\n")
saveRDS(list(R = R, N = Nn, vars = vars, labs = labs), "output/check/correlation_objects.rds")

# ---- Compare with the Prompt 2.3 matrix (proposal appendix) ---------------------------------
# The 2.3 matrix was computed in memory before cleaning and only its two target columns were
# kept (documentation/proposal.md, "Appendix: correlations with each target", values to 2 decimals).
# So only correlations with the two targets can be compared.
app <- readLines("documentation/proposal.md", warn = FALSE)
app <- app[grep("^## Appendix", app):length(app)]
app <- grep("^\\| [^*-]", app, value = TRUE)
ap <- rbindlist(lapply(strsplit(app, "|", fixed = TRUE), function(p) {
  p <- trimws(p); data.table(old = p[2], r_num = suppressWarnings(as.numeric(sub("−", "-", p[3]))),
                             r_yn = suppressWarnings(as.numeric(sub("−", "-", p[5]))))
}))
map <- c("Before-period baseline teen share (same county, same calendar month)" = "baseline_share",
         "County size: crashes per weekday, before period" = "county_size",
         "Drivers aged 16–18 or 25–64 in morning crashes" = "n_drivers_morning",
         "After-law indicator (0/1)" = "period_after", "Month of the school year" = "month_of_school_year",
         "ACCIDENT_YEAR" = "year", "COLLISION_TIME" = "hour", "NUMBER_KILLED" = "NUMBER_KILLED",
         "NUMBER_INJURED" = "NUMBER_INJURED", "PARTY_COUNT" = "n_parties", "COUNT_SEVERE_INJ" = "COUNT_SEVERE_INJ",
         "COUNT_VISIBLE_INJ" = "COUNT_VISIBLE_INJ", "COUNT_COMPLAINT_PAIN" = "COUNT_COMPLAINT_PAIN",
         "COUNT_BICYCLIST_KILLED" = "COUNT_BICYCLIST_KILLED", "COUNT_BICYCLIST_INJURED" = "COUNT_BICYCLIST_INJURED",
         "COUNT_MC_KILLED" = "COUNT_MC_KILLED", "COUNT_MC_INJURED" = "COUNT_MC_INJURED", "PARTY_AGE" = "age",
         "PARTY_NUMBER_KILLED" = "PARTY_NUMBER_KILLED", "PARTY_NUMBER_INJURED" = "PARTY_NUMBER_INJURED",
         "VEHICLE_YEAR" = "VEHICLE_YEAR", "VICTIM_AGE (victims)" = "VICTIM_AGE", "DISTANCE" = "DISTANCE",
         "POSTMILE" = "POSTMILE", "Share AT_FAULT = Y" = "at_fault")
ap[, new := map[old]]
Rv <- R; dimnames(Rv) <- list(vars, vars)
cmp <- ap[!is.na(new), .(`2.3 variable` = old, `Now` = labs[match(new, vars)],
                         `r with numeric target, 2.3` = r_num, `r with numeric target, now` = round(Rv[new, "teen_share_morning"], 2),
                         `r with yes-or-no target, 2.3` = r_yn, `r with yes-or-no target, now` = round(Rv[new, "below_baseline"], 2))]
cmp[, `Change, numeric` := round(`r with numeric target, now` - `r with numeric target, 2.3`, 2)]
cmp[, `Change, yes-or-no` := round(`r with yes-or-no target, now` - `r with yes-or-no target, 2.3`, 2)]
cmp[, `Changed by more than 0.05` := fifelse(abs(`Change, numeric`) > 0.05 | (!is.na(`Change, yes-or-no`) & abs(`Change, yes-or-no`) > 0.05), "YES", "")]
save(cmp, "correlation_vs_prompt_2_3.csv")
gone <- ap[is.na(new), .(`2.3 variable` = old)]
save(gone, "correlation_vs_prompt_2_3_not_comparable.csv")

# =====================================================================================
# Predictor candidates for the two predictive statements (Katie 2026-12-09). Read-only:
# fits nothing. Evidence = Pearson r (numeric), eta-squared and spread of group means
# (categorical), or yes-vs-no group means (for the yes-or-no target); each with its rows.
# Known at the moment = built from before-period data or the calendar only.
# =====================================================================================
P <- copy(X)
# Before-period county averages (known on July 1, 2022): same idea as baseline_share, by county only
bp <- P[period == "Before", .(bp_share_afternoon = mean(teen_share_afternoon, na.rm = TRUE),
                              bp_share_all_day   = mean(teen_share_all_day, na.rm = TRUE),
                              bp_party_count     = mean(n_parties, na.rm = TRUE),
                              bp_at_fault        = mean(at_fault, na.rm = TRUE)), by = county]
P <- merge(P, bp, by = "county", all.x = TRUE)
P[, month_f := factor(month.abb[month], levels = month.abb[c(9:12, 1:5)])]
P[, size_group := cut(county_size, c(-Inf, 1, 10, Inf), labels = c("Under 1 crash/weekday", "1-10", "Over 10"))]
rnum <- function(y, x) { ok <- !is.na(x) & !is.na(y); list(n = sum(ok), r = round(cor(x[ok], y[ok]), 2)) }
eta  <- function(y, g) { ok <- !is.na(y) & !is.na(g); y <- y[ok]; g <- droplevels(as.factor(g[ok]))
  m <- tapply(y, g, mean); nn <- tapply(y, g, length)
  list(n = length(y), eta2 = round(sum(nn * (m - mean(y))^2) / sum((y - mean(y))^2), 3),
       lo = names(m)[which.min(m)], lo_v = round(min(m), 2), hi = names(m)[which.max(m)], hi_v = round(max(m), 2),
       groups = length(m), min_n = min(nn)) }

# ---- (a) numeric target: teen_share_morning (2,605 county-months) ----
A <- P[!is.na(teen_share_morning)]
na_ <- function(v, type, known, version, note) {
  if (type == "numeric") { e <- rnum(A$teen_share_morning, A[[v]]); data.table(candidate = v, type = type, evidence = sprintf("r = %.2f", e$r), rows = e$n,
      known_at_July_1_2022 = known, version_of_target = version, note = note) }
  else { e <- eta(A$teen_share_morning, A[[v]]); data.table(candidate = v, type = sprintf("categorical (%d groups)", e$groups),
      evidence = sprintf("eta2 = %.3f; group means %.2f%% (%s) to %.2f%% (%s); smallest group %d rows", e$eta2, e$lo_v, e$lo, e$hi_v, e$hi, e$min_n),
      rows = e$n, known_at_July_1_2022 = known, version_of_target = version, note = note) } }
cand_a <- rbindlist(list(
  na_("baseline_share", "numeric", "yes", "no", "Before-period average for the county and calendar month"),
  na_("county", "cat", "yes", "no", "58 counties"),
  na_("month_f", "cat", "yes", "no", "Calendar month (school months Sep-May)"),
  na_("size_group", "cat", "yes", "no", "county_size cut at 1 and 10 before-period crashes per weekday"),
  na_("county_size", "numeric", "yes", "no", "Before-period crashes per school-month weekday"),
  na_("bp_share_afternoon", "numeric", "yes", "no", "County's before-period average afternoon teen share"),
  na_("bp_share_all_day", "numeric", "yes", "partly", "County's before-period average all-day teen share; includes the morning drivers behind the baseline"),
  na_("period_after", "numeric", "yes", "no", "The law itself (After = 1). In a model trained on before-period rows it is constant 0, so it cannot be a predictor there; it is the lever being estimated"),
  na_("teen_share_all_day", "numeric", "NO (same month)", "YES", "Same month's all-day share contains the morning teen drivers"),
  na_("teen_share_afternoon", "numeric", "NO (same month)", "no", "Same month's afternoon share")))
save(cand_a, "predictor_candidates_numeric_target.csv")

# ---- (b) yes-or-no target: below_baseline (1,055 after-period county-months; 1 = below) ----
B <- P[!is.na(below_baseline)]
nb_ <- function(v, type, known, version, note) {
  if (type == "numeric") { ok <- !is.na(B[[v]]); y <- B$below_baseline[ok]; x <- B[[v]][ok]
    data.table(candidate = v, type = type,
      evidence = sprintf("mean %.2f if yes vs %.2f if no (r = %.2f)", mean(x[y == 1]), mean(x[y == 0]), cor(x, y)),
      rows = sprintf("%d (%d yes, %d no)", length(y), sum(y == 1), sum(y == 0)),
      known_at_Dec_7_2026_without_the_outcome_month = known, version_of_target = version, note = note) }
  else { e <- eta(100 * B$below_baseline, B[[v]])
    data.table(candidate = v, type = sprintf("categorical (%d groups)", e$groups),
      evidence = sprintf("%% yes from %.1f%% (%s) to %.1f%% (%s); smallest group %d rows", e$lo_v, e$lo, e$hi_v, e$hi, e$min_n),
      rows = sprintf("%d (%d yes, %d no)", e$n, sum(B$below_baseline == 1), sum(B$below_baseline == 0)),
      known_at_Dec_7_2026_without_the_outcome_month = known, version_of_target = version, note = note) } }
cand_b <- rbindlist(list(
  nb_("baseline_share", "numeric", "yes", "partly", "The label is defined against this baseline, so part of the link is built in"),
  nb_("county_size", "numeric", "yes", "no", "Before-period crashes per school-month weekday (CLAUDE.md: county size for (b))"),
  nb_("size_group", "cat", "yes", "no", "county_size cut at 1 and 10 crashes per weekday"),
  nb_("month_f", "cat", "yes", "no", "Calendar month"),
  nb_("school_year", "cat", "yes", "no", "2022-23, 2023-24, 2024-25"),
  nb_("bp_share_afternoon", "numeric", "yes", "no", "County's before-period average afternoon teen share"),
  nb_("bp_party_count", "numeric", "yes", "no", "County's before-period average parties per crash"),
  nb_("county", "cat", "yes", "no", "The model is tested on counties it has not seen, so county cannot be used for new counties"),
  nb_("n_parties", "numeric", "NO (same month)", "no", "Same month's average parties per crash (the proposal's PARTY_COUNT)"),
  nb_("n_teen_morning", "numeric", "NO (same month)", "YES", "Same month's morning teen drivers: the numerator of the share the label is built from")))
save(cand_b, "predictor_candidates_yes_no_target.csv")

# ---- pairs of candidates correlated above 0.8 ----
numc <- unique(c("baseline_share", "county_size", "bp_share_afternoon", "bp_share_all_day", "period_after", "teen_share_all_day",
                 "teen_share_afternoon", "bp_party_count", "n_parties", "n_teen_morning"))
Rc <- cor(as.matrix(P[, ..numc]), use = "pairwise.complete.obs"); Nc <- crossprod(!is.na(as.matrix(P[, ..numc])))
ut <- which(upper.tri(Rc) & abs(Rc) > 0.8, arr.ind = TRUE)
hi_pairs <- data.table(a = numc[ut[, 1]], b = numc[ut[, 2]], r = round(Rc[ut], 2), rows = Nc[ut])
cat("\nCandidate pairs with |r| > 0.8:\n"); print(hi_pairs)
cat("Largest |r| among candidates:", round(max(abs(Rc[upper.tri(Rc)]), na.rm = TRUE), 2), "\n")
print(round(Rc, 2))
save(hi_pairs, "predictor_candidates_pairs_above_0.8.csv")
