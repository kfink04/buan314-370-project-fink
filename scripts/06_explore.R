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
