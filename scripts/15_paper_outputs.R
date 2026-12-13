# 15_paper_outputs.R
# Writes everything the LaTeX paper reads into paper-project/replication/output/:
#   numbers.tex      every number used in the text, as a named LaTeX command (\newcommand)
#   tab_*.tex        tables (LaTeX tabular / longtable), built from the output tables
#   fig_*.pdf        the figures, copied from output/figures
# Reads: data/processed/*.rds, output/tables/*.csv, output/check/*.rds (model fits),
#        documentation/codebook.md, documentation/wrangling_log.md.
# Also copies them to report/static/tables and report/static/figures for the static report.
# Changes nothing in data/ or output/. No number in the paper is typed by hand (Katie, 2026-12-11).
# Run from the project folder after scripts 03-13: Rscript scripts/15_paper_outputs.R

suppressPackageStartupMessages(library(data.table))
out <- "paper-project/replication/output"
dir.create(out, recursive = TRUE, showWarnings = FALSE)

# ---- helpers ----------------------------------------------------------------------------
tex_escape <- function(x) {
  x <- gsub("\\\\", "\\\\textbackslash{}", x)
  x <- gsub("([&%$#_{}])", "\\\\\\1", x)
  x <- gsub("~", "\\\\textasciitilde{}", x)
  x <- gsub("\\^", "\\\\textasciicircum{}", x)
  x <- gsub("−", "-", x)
  x <- gsub("->", "$\\rightarrow$", x, fixed = TRUE)
  x <- gsub("×", "$\\\\times$", x)
  x <- gsub("–", "--", x)
  x <- gsub("—", "---", x)
  x <- gsub("≥", "$\\\\geq$", x)
  x <- gsub("≤", "$\\\\leq$", x)
  x
}
# number -> text; negatives wrapped in \ensuremath so the minus sign is a true minus
fmt <- function(x, d = 0, comma = TRUE) {
  s <- formatC(abs(x), format = "f", digits = d, big.mark = if (comma) "," else "")
  if (x < 0 && as.numeric(formatC(abs(x), format = "f", digits = d)) != 0) s <- paste0("\\ensuremath{-", s, "}")
  s
}
macros <- list()
num <- function(name, value, note) {
  if (length(value) != 1 || is.na(value)) stop("number ", name, " has no single value")
  stopifnot(grepl("^[A-Za-z]+$", name), is.null(macros[[name]]))
  macros[[name]] <<- c(value = unname(value), note = note)
}
pct_change <- function(a, b) 100 * (b - a) / a
# Numbers that no other output table holds are also written to output/tables/report_values.csv,
# so every number in the report traces to a file in output/tables or to the wrangling log (Katie, 2026-12-12).
report_values <- list()
rv <- function(name, what, source, raw = NA) {
  v <- macros[[name]][["value"]]
  shown <- gsub("--", "-", gsub("~", " ", gsub("\\\\ensuremath\\{|\\}", "", v)))
  report_values[[name]] <<- data.table(name = name, value_in_report = shown,
                                       unrounded = if (is.na(raw)) "" else format(raw, digits = 8),
                                       what = what, comes_from = source)
  macros[[name]][["note"]] <<- paste0("output/tables/report_values.csv: ", name, " (", macros[[name]][["note"]], ")")
}
tables <- function(f) fread(file.path("output/tables", f))

# ---- study design (from the processed data) ---------------------------------------------
d <- readRDS("data/processed/drivers.rds")
setDT(d)
num("AgeTeenLow",  fmt(d[age_group == "16-18", min(age, na.rm = TRUE)]), "drivers.rds: youngest age in group 16-18")
num("AgeTeenHigh", fmt(d[age_group == "16-18", max(age, na.rm = TRUE)]), "drivers.rds: oldest age in group 16-18")
num("AgeAdultLow", fmt(d[age_group == "25-64", min(age, na.rm = TRUE)]), "drivers.rds: youngest age in group 25-64")
num("AgeAdultHigh", fmt(d[age_group == "25-64", max(age, na.rm = TRUE)]), "drivers.rds: oldest age in group 25-64")
mh <- d[window == "Morning", range(hour)]
num("WinStartHour", fmt(mh[1]), "drivers.rds: first hour of the morning window")
num("WinEndHour", fmt(mh[2] + 1), "drivers.rds: morning window ends at the end of this hour minus one minute")
num("WinLastHour", fmt(mh[2]), "drivers.rds: last hour in the morning window")
ah <- d[window == "Afternoon", range(hour)]
num("WinStartClock", sprintf("%d:00", mh[1]), "drivers.rds: start of the morning window (clock time)")
num("WinEndClock", sprintf("%d:59", mh[2]), "drivers.rds: end of the morning window (clock time, last minute)")
num("AftStartClock", sprintf("%d:00", ah[1] - 12), "drivers.rds: start of the afternoon window (12-hour clock)")
num("AftEndClock", sprintf("%d:59", ah[2] - 12), "drivers.rds: end of the afternoon window (12-hour clock, last minute)")
num("AftStartHour", fmt(ah[1] - 12), "drivers.rds: first afternoon-window hour (12-hour clock)")
num("AftEndHour", fmt(ah[2] + 1 - 12), "drivers.rds: afternoon window ends (12-hour clock)")
sy_b <- sort(unique(as.character(d[period == "Before", school_year])))
sy_a <- sort(unique(as.character(d[period == "After", school_year])))
num("SYBeforeFirst", sub("-", "--", sy_b[1]), "drivers.rds: first before-period school year")
num("SYBeforeLast", sub("-", "--", tail(sy_b, 1)), "drivers.rds: last before-period school year")
num("SYAfterFirst", sub("-", "--", sy_a[1]), "drivers.rds: first after-period school year")
num("SYAfterLast", sub("-", "--", tail(sy_a, 1)), "drivers.rds: last after-period school year")
num("NSYEach", fmt(length(sy_b)), "drivers.rds: school years per period")
num("NSY", fmt(length(sy_b) + length(sy_a)), "drivers.rds: school years in the study")
num("YearBeforeStart", substr(sy_b[1], 1, 4), "drivers.rds: calendar year the before period starts")
num("YearBeforeEnd", fmt(as.integer(substr(tail(sy_b, 1), 1, 4)) + 1, comma = FALSE), "drivers.rds: calendar year the before period ends")
num("YearAfterStart", substr(sy_a[1], 1, 4), "drivers.rds: calendar year the after period starts")
num("YearAfterEnd", fmt(as.integer(substr(tail(sy_a, 1), 1, 4)) + 1, comma = FALSE), "drivers.rds: calendar year the after period ends")
law_day <- d[law_on == TRUE, min(crash_date)]
num("LawDate", format(as.Date(law_day), "%B~%-d, %Y"), "drivers.rds: first date with law_on = TRUE (SB 328 in effect)")
rv("LawDate", "Date SB 328 took effect (first crash date coded as law in effect)", "data/processed/drivers.rds, column law_on; SB 328 (California Legislature, 2019)")
dec_last <- d[school_month == TRUE & month == 12, max(as.integer(format(crash_date, "%d")))]
num("BreakStartDay", fmt(dec_last + 1), "drivers.rds: first December day outside the school month")
rv("BreakStartDay", "First December day left out of the school months (winter break)", "data/processed/drivers.rds, column school_month (rule in scripts/03_clean_data.R)")
num("BreakEndDay", fmt(d[month == 12 & school_month == FALSE, max(as.integer(format(crash_date, "%d")))]), "drivers.rds: last December day outside the school month")
rv("BreakEndDay", "Last December day left out of the school months", "data/processed/drivers.rds, column school_month")
sy_w <- sort(unique(as.character(d[period == "Between", school_year])))
num("SYBetweenFirst", sub("-", "--", sy_w[1]), "drivers.rds: first left-out school year (period Between)")
rv("SYBetweenFirst", "First school year left out of the comparison (period Between)", "data/processed/drivers.rds, columns period and school_year")
num("SYBetweenLast", sub("-", "--", tail(sy_w, 1)), "drivers.rds: last left-out school year (period Between)")
rv("SYBetweenLast", "Last school year left out of the comparison (period Between)", "data/processed/drivers.rds, columns period and school_year")
num("LawStartTime", "8:30", "SB 328: earliest high school start (a.m.); policy constant, also in the figure captions")
rv("LawStartTime", "Earliest regular start time for high schools under SB 328 (a.m.)", "SB 328 (California Legislature, 2019): policy value, not data")
num("CILevel", "95", "proposal.md prescriptive statement: confidence level for the constraints; policy constant")
rv("CILevel", "Confidence level for the prescriptive constraints (%)", "documentation/proposal.md, prescriptive statement: a design choice, not data")
num("NCounties", fmt(uniqueN(d$county)), "drivers.rds: counties")

# ---- row counts (Section 3) ---------------------------------------------------------------
wl <- readLines("documentation/wrangling_log.md")
blk03 <- max(grep("^### Run of scripts/03_clean_data.R", wl))
step_rows <- function(step, from) {
  i <- grep(sprintf("^\\| %d \\|", step), wl); i <- i[i > from][1]
  cells <- trimws(strsplit(wl[i], "\\|")[[1]])[-1]
  as.numeric(gsub(",", "", cells[4:5]))
}
num("NRawRows", fmt(step_rows(1, blk03)[1]), "wrangling_log.md step 1: rows in the 58 county files")
num("NDrivers", fmt(nrow(d)), "drivers.rds rows (wrangling log step 4)")
num("NRemovedRepeat", fmt(step_rows(1, blk03)[1] - nrow(d)), "rows removed in step 4 (repeated party rows and non-drivers)")
sc <- d[period %in% c("Before", "After")]
num("NScope", fmt(nrow(sc)), "drivers.rds: school-month weekdays in the before or after period")
num("NScopeBefore", fmt(sc[period == "Before", .N]), "drivers.rds: before-period school-month drivers")
num("NScopeAfter", fmt(sc[period == "After", .N]), "drivers.rds: after-period school-month drivers")
num("NBetween", fmt(d[period == "Between", .N]), "drivers.rds: school-month drivers in 2019-20 to 2021-22 (left out)")
num("NNotSchool", fmt(d[period == "Not school month", .N]), "drivers.rds: drivers outside school months")
ag <- sc[age_group %in% c("16-18", "25-64")]
num("NAgeScope", fmt(nrow(ag)), "drivers.rds: in-period drivers aged 16-18 or 25-64")
num("NUnknownAge", fmt(sc[age_group == "Unknown", .N]), "drivers.rds: in-period drivers with unknown age")
num("NOtherAge", fmt(sc[age_group == "Other", .N]), "drivers.rds: in-period drivers of other ages")
num("NUnknownTime", fmt(ag[is.na(window), .N]), "drivers.rds: in-scope-age drivers with unknown crash time")
rv("NUnknownTime", "Drivers aged 16-18 or 25-64 in the two periods with no crash time", "data/processed/drivers.rds, column window")
mo <- ag[window == "Morning"]
num("NMorning", fmt(nrow(mo)), "drivers.rds: morning drivers aged 16-18 or 25-64 (both periods)")
num("PctUnknownAge", fmt(100 * sc[age_group == "Unknown", .N] / nrow(sc), 2), "share of in-period drivers with unknown age (%)")

cleaning <- data.table(
  step = c(sprintf("Rows in the %d merged county files (one per crash, party and victim)", uniqueN(d$county)),
           "One row per driver: repeated party rows and non-drivers removed",
           sprintf("School-month weekdays in the before or after period (%s to %s and %s to %s)", sub("-", "--", sy_b[1]), sub("-", "--", tail(sy_b, 1)), sub("-", "--", sy_a[1]), sub("-", "--", tail(sy_a, 1))),
           "Drivers aged 16--18 or 25--64 (unknown and other ages left out of the share)",
           sprintf("Crash between %d:00 and %d:59 a.m. (unknown crash times left out)", mh[1], mh[2])),
  where = c("Step 1", "Step 4", "Step 13", "Step 14", "Step 15"),
  rows = c(step_rows(1, blk03)[1], nrow(d), nrow(sc), nrow(ag), nrow(mo)))
lines <- c("\\begin{tabular}{p{0.62\\textwidth}lr}", "\\toprule",
           "Drivers counted & Defined in log step & Rows \\\\", "\\midrule",
           sprintf("%s & %s & %s \\\\", cleaning$step, cleaning$where, sapply(cleaning$rows, fmt)),
           "\\bottomrule", "\\end{tabular}")
writeLines(lines, file.path(out, "tab_cleaning.tex"))
# the same rows as a table for the HTML report (scripts/16_export_page_data.R); "--" is LaTeX for an en dash
fwrite(data.table(drivers_counted = gsub("--", "\u2013", cleaning$step, fixed = TRUE), defined_in_log_step = cleaning$where, rows = as.integer(cleaning$rows)),
       "output/tables/cleaning_steps.csv")

# ---- descriptive results (Section 4) ------------------------------------------------------
f5 <- tables("fig05_share_before_after_data.csv")
sb <- f5[period == "Before", teen_share_pct]; sa <- f5[period == "After", teen_share_pct]
num("NTeenBefore", fmt(f5[period == "Before", teen_drivers]), "fig05 data: teen drivers, before")
num("NTeenAfter", fmt(f5[period == "After", teen_drivers]), "fig05 data: teen drivers, after")
num("NDrvBefore", fmt(f5[period == "Before", drivers]), "fig05 data: drivers 16-18 or 25-64, before")
num("NDrvAfter", fmt(f5[period == "After", drivers]), "fig05 data: drivers 16-18 or 25-64, after")
num("ShareBefore", fmt(sb, 2), "fig05 data: morning teen share before (%)")
num("ShareAfter", fmt(sa, 2), "fig05 data: morning teen share after (%)")
num("ShareChange", fmt(round(sa, 2) - round(sb, 2), 2), "fig05 data: after minus before (percentage points), from the rounded shares as in Figure 5")
s6 <- tables("sq06_change_vs_sd.csv")
sdv <- as.numeric(s6[grepl("^One standard deviation", Measure), Value])
num("SDMonthly", fmt(sdv, 3), "sq06: SD of the 27 before-period monthly shares (pp)")
num("ChangeInSD", fmt(as.numeric(s6[grepl("^Change divided", Measure), Value]), 2), "sq06: change / SD")
num("ChangeInSDAbs", fmt(abs(as.numeric(s6[grepl("^Change divided", Measure), Value])), 2), "sq06: change / SD, absolute value")
s4 <- tables("sq04_before_monthly_summary.csv")
num("NMonthsBefore", fmt(s4[1, `Months behind it`]), "sq04: before-period school months")
num("MeanMonthly", fmt(s4[grepl("^Mean", Statistic), Value], 2), "sq04: mean of before-period monthly shares (%)")
f16 <- tables("fig16_monthly_spread_data.csv")
mb <- f16[period == "Before"]; ma <- f16[period == "After"]
num("NMonthsAfter", fmt(nrow(ma)), "fig16 data: after-period school months")
num("BeforeMonthLow", fmt(min(mb$teen_share_pct), 2), "fig16 data: lowest before-period monthly share (%)")
num("BeforeMonthHigh", fmt(max(mb$teen_share_pct), 2), "fig16 data: highest before-period monthly share (%)")
num("AfterMonthLow", fmt(min(ma$teen_share_pct), 2), "fig16 data: lowest after-period monthly share (%)")
num("AfterMonthHigh", fmt(max(ma$teen_share_pct), 2), "fig16 data: highest after-period monthly share (%)")
num("SDMonthlyAfter", fmt(sd(ma$teen_share_pct), 3), "fig16 data: SD of after-period monthly shares (pp)")
num("MonthsBelowMean", fmt(sum(ma$teen_share_pct < mean(mb$teen_share_pct))), "fig16 data: after-period months below the before-period mean")
inband <- sum(abs(ma$teen_share_pct - mean(mb$teen_share_pct)) <= sd(mb$teen_share_pct))
num("MonthsInBand", fmt(inband), "fig16 data: after-period months within the before mean +/- 1 SD")
f9 <- tables("fig09_percent_change_data.csv")
t9 <- f9[age_group == "16-18"]; a9 <- f9[age_group == "25-64"]
num("NWeekdaysBefore", fmt(t9$weekdays_Before), "fig09 data: before-period school-month weekdays")
num("NWeekdaysAfter", fmt(t9$weekdays_After), "fig09 data: after-period school-month weekdays")
num("TeenPerDayBefore", fmt(t9$per_weekday_Before, 2), "fig09 data: teen drivers per weekday, before")
num("TeenPerDayAfter", fmt(t9$per_weekday_After, 2), "fig09 data: teen drivers per weekday, after")
num("TeenPctChange", fmt(t9$pct_change, 0), "fig09 data: % change in teen drivers per weekday")
num("TeenPctFall", fmt(abs(t9$pct_change), 0), "fig09 data: % fall in teen drivers per weekday (absolute value)")
num("AdultPctFall", fmt(abs(a9$pct_change), 0), "fig09 data: % fall in adult drivers per weekday (absolute value)")
num("AdultPerDayBefore", fmt(a9$per_weekday_Before, 1), "fig09 data: adult drivers per weekday, before")
num("AdultPerDayAfter", fmt(a9$per_weekday_After, 1), "fig09 data: adult drivers per weekday, after")
num("AdultPctChange", fmt(a9$pct_change, 0), "fig09 data: % change in adult drivers per weekday")
f13 <- tables("fig13_share_by_hour_data.csv")
pk_b <- f13[period == "Before"][which.max(teen_share_pct), hour]
pk_a <- f13[period == "After"][which.max(teen_share_pct), hour]
num("PeakHourBefore", fmt(pk_b), "fig13 data: hour with the highest teen share, before")
num("PeakHourAfter", fmt(pk_a), "fig13 data: hour with the highest teen share, after")
h <- function(p, hr, v, dg) fmt(f13[period == p & hour == hr][[v]], dg)
num("ShareSevenBefore", h("Before", pk_b, "teen_share_pct", 2), "fig13 data: teen share at the before-period peak hour, before")
num("ShareSevenAfter", h("After", pk_b, "teen_share_pct", 2), "fig13 data: teen share at the before-period peak hour, after")
num("ShareEightBefore", h("Before", pk_a, "teen_share_pct", 2), "fig13 data: teen share at the after-period peak hour, before")
num("ShareEightAfter", h("After", pk_a, "teen_share_pct", 2), "fig13 data: teen share at the after-period peak hour, after")
hc <- function(p, hr, v) fmt(f13[period == p & hour == hr][[v]])
num("TeenSevenBefore", hc("Before", pk_b, "teen_drivers"), "fig13 data: teen drivers at the before-period peak hour, before")
num("DrvSevenBefore", hc("Before", pk_b, "drivers"), "fig13 data: drivers at the before-period peak hour, before")
num("TeenSevenAfter", hc("After", pk_b, "teen_drivers"), "fig13 data: teen drivers at the before-period peak hour, after")
num("DrvSevenAfter", hc("After", pk_b, "drivers"), "fig13 data: drivers at the before-period peak hour, after")
num("TeenEightBefore", hc("Before", pk_a, "teen_drivers"), "fig13 data: teen drivers at the after-period peak hour, before")
num("DrvEightBefore", hc("Before", pk_a, "drivers"), "fig13 data: drivers at the after-period peak hour, before")
num("TeenEightAfter", hc("After", pk_a, "teen_drivers"), "fig13 data: teen drivers at the after-period peak hour, after")
num("DrvEightAfter", hc("After", pk_a, "drivers"), "fig13 data: drivers at the after-period peak hour, after")
num("DaySevenBefore", h("Before", pk_b, "teen_per_day", 2), "fig13 data: teen drivers per school day at the before peak hour, before")
num("DaySevenAfter", h("After", pk_b, "teen_per_day", 2), "fig13 data: same hour, after")
num("DayEightBefore", h("Before", pk_a, "teen_per_day", 2), "fig13 data: teen drivers per school day at the after peak hour, before")
num("DayEightAfter", h("After", pk_a, "teen_per_day", 2), "fig13 data: same hour, after")
f11 <- tables("fig11_severity_share_data.csv")
g11 <- function(s, p, v, dg) fmt(f11[sev_group == s & period == p][[v]], dg)
num("SevShareBefore", g11("Fatal or severe injury", "Before", "share", 2), "fig11 data: teen share, fatal or severe, before")
num("SevShareAfter", g11("Fatal or severe injury", "After", "share", 2), "fig11 data: teen share, fatal or severe, after")
num("SevTeenBefore", g11("Fatal or severe injury", "Before", "teen", 0), "fig11 data: teen drivers, fatal or severe, before")
num("SevTeenAfter", g11("Fatal or severe injury", "After", "teen", 0), "fig11 data: teen drivers, fatal or severe, after")
num("SevDrvBefore", g11("Fatal or severe injury", "Before", "drivers", 0), "fig11 data: drivers, fatal or severe, before")
num("SevDrvAfter", g11("Fatal or severe injury", "After", "drivers", 0), "fig11 data: drivers, fatal or severe, after")
num("OthShareBefore", g11("Other injury", "Before", "share", 2), "fig11 data: teen share, other injury, before")
num("OthShareAfter", g11("Other injury", "After", "share", 2), "fig11 data: teen share, other injury, after")
f15 <- tables("fig15_county_scatter_data.csv")
num("NUnitsFig", fmt(nrow(f15)), "fig15 data: counties or county groups")
num("NUnitsFell", fmt(sum(f15$share_After < f15$share_Before)), "fig15 data: units whose share fell")
la <- f15[which.max(drivers)]
num("LargestUnit", tex_escape(as.character(la$group)), "fig15 data: unit with the most drivers")
num("LargestBefore", fmt(la$share_Before, 2), "fig15 data: largest unit, share before (%)")
num("LargestAfter", fmt(la$share_After, 2), "fig15 data: largest unit, share after (%)")
s2 <- f15[order(-drivers)][2]
num("SecondUnit", tex_escape(as.character(s2$group)), "fig15 data: unit with the second most drivers")
num("SecondBefore", fmt(s2$share_Before, 2), "fig15 data: second-largest unit, share before (%)")
num("SecondAfter", fmt(s2$share_After, 2), "fig15 data: second-largest unit, share after (%)")
num("NPooledFig", fmt(as.numeric(gsub("[^0-9]", "", grep("grouped", f15$group, value = TRUE)[1]))), "fig15 data: counties in the grouped unit")

# correlation matrix (end of Section 4)
R <- as.matrix(fread("output/tables/correlation_matrix.csv"), rownames = 1)
tg <- c("Morning teen share", "Below baseline (yes/no target)")
nvar <- nrow(R) - 1
n02 <- vapply(tg, function(t) sum(abs(R[t, setdiff(rownames(R), t)]) >= 0.2, na.rm = TRUE), 0)
num("NCorrVars", fmt(nvar), "correlation_matrix.csv: variables other than the target")
num("NCorrMorning", fmt(n02[1]), "correlation_matrix.csv: |r| >= 0.2 with the morning teen share")
num("NCorrBelow", fmt(n02[2]), "correlation_matrix.csv: |r| >= 0.2 with below baseline")
num("CorrCut", "0.2", "threshold used in the heat map (scripts/06_explore.R)")
rv("CorrCut", "Correlation size from which the heat map prints values", "scripts/06_explore.R: a design choice, not data")
num("CorrMorningBelow", fmt(R[tg[1], tg[2]], 2), "correlation_matrix.csv: morning share vs below baseline")
num("CorrMorningBase", fmt(R[tg[1], "Before-period baseline morning teen share"], 2), "correlation_matrix.csv: morning share vs baseline")
cm <- function(t, v) fmt(R[t, v], 2)
num("CorrMorningAft", cm(tg[1], "Afternoon teen share"), "correlation_matrix.csv: morning share vs afternoon teen share")
num("CorrMorningSize", cm(tg[1], "County size"), "correlation_matrix.csv: morning share vs county size")
num("CorrBelowBase", cm(tg[2], "Before-period baseline morning teen share"), "correlation_matrix.csv: below baseline vs baseline")
num("CorrBelowParty", cm(tg[2], "Mean Party Count"), "correlation_matrix.csv: below baseline vs mean party count")
num("CorrBelowAft", cm(tg[2], "Afternoon teen share"), "correlation_matrix.csv: below baseline vs afternoon teen share")
num("CorrBelowSize", cm(tg[2], "County size"), "correlation_matrix.csv: below baseline vs county size")
num("CorrUnitSizeShare", fmt(cor(f15$drivers, f15$share_Before), 2), "fig15 data: correlation across counties or groups between drivers and before-period morning teen share")
num("NCountyMonths", fmt(nrow(readRDS("data/processed/county_month.rds"))), "county_month.rds rows")

# ---- models (Section 5) --------------------------------------------------------------------
mcy <- readRDS("data/processed/model_county_year.rds"); setDT(mcy)
num("NUnits", fmt(uniqueN(mcy$unit)), "model_county_year.rds: units")
num("NSingleCounties", fmt(sum(!grepl("^Small counties", unique(mcy$unit)))), "model_county_year.rds: units that are single counties")
num("NRowsA", fmt(nrow(mcy)), "model_county_year.rds: rows (model a)")
num("NSmallPooled", fmt(sum(table(readRDS("data/processed/county.rds")$county) > 0) - (uniqueN(mcy$unit) - 1)), "counties pooled into the small-county unit")
num("NRowsB", fmt(mcy[period == "After", .N]), "model_county_year.rds: after-period rows (model b)")
ea <- tables("model_a_estimates.csv"); fa <- tables("model_a_fit.csv")
co <- function(e, tm) { v <- e$estimate[e$term == tm]; stopifnot(length(v) == 1); v }
num("AInt", fmt(co(ea, "(Intercept)"), 4), "model_a_estimates: intercept")
num("ABase", fmt(co(ea, "baseline_share_year"), 4), "model_a_estimates: baseline slope")
num("AMid", fmt(co(ea, "size_group1-10"), 4), "model_a_estimates: size 1-10")
num("ALarge", fmt(co(ea, "size_groupOver 10"), 4), "model_a_estimates: size over 10")
num("AAft", fmt(co(ea, "bp_share_afternoon"), 4), "model_a_estimates: afternoon slope")
num("ABaseTwo", fmt(co(ea, "baseline_share_year"), 2), "model_a_estimates: baseline slope, 2 decimals")
num("AAftTwo", fmt(co(ea, "bp_share_afternoon"), 2), "model_a_estimates: afternoon slope, 2 decimals")
num("AMidTwo", fmt(co(ea, "size_group1-10"), 2), "model_a_estimates: size 1-10, 2 decimals")
num("ALargeTwo", fmt(co(ea, "size_groupOver 10"), 2), "model_a_estimates: size over 10, 2 decimals")
num("ARsq", fmt(fa$r_squared, 3), "model_a_fit: R-squared")
num("ARsqPct", fmt(100 * fa$r_squared, 0), "model_a_fit: R-squared as %")
num("AAdjRsq", fmt(fa$adj_r_squared, 3), "model_a_fit: adjusted R-squared")
num("ARmse", fmt(fa$rmse_percentage_points, 2), "model_a_fit: RMSE (pp)")
fa_obj <- readRDS("output/check/model_a_fit.rds")
res_a <- residuals(fa_obj$fit)
num("AWithinThree", fmt(100 * mean(abs(res_a) <= 3), 0), "model a residuals: % within 3 pp")
rv("AWithinThree", "Model (a) rows predicted within 3 percentage points (%)", "output/check/model_a_fit.rds, residuals", raw = 100 * mean(abs(res_a) <= 3))
num("AWithinCut", "3", "threshold for the residual summary (pp), as in the residual figure title")
rv("AWithinCut", "Band used for the model (a) residual summary (percentage points)", "a design choice, not data")
num("ALargestRes", fmt(res_a[which.max(abs(res_a))], 1), "model a residuals: largest (pp)")
pa <- tables("model_a_panel_fit.csv"); pe <- tables("model_a_panel_estimates.csv")
num("PRsq", fmt(pa$r_squared, 3), "model_a_panel_fit: R-squared")
num("PRsqPct", fmt(100 * pa$r_squared, 0), "model_a_panel_fit: R-squared as %")
num("PRmse", fmt(pa$rmse_percentage_points, 2), "model_a_panel_fit: RMSE (pp)")
num("PBase", fmt(co(pe, "baseline_share_year"), 4), "model_a_panel_estimates: baseline slope")
pf <- readRDS("output/check/model_a_panel_fit.rds")
num("PWithinThree", fmt(100 * mean(abs(residuals(pf$fit)) <= 3), 0), "panel residuals: % within 3 pp")
eb <- tables("model_b_estimates.csv"); fb <- tables("model_b_fit.csv")
num("BInt", fmt(co(eb, "(Intercept)"), 4), "model_b_estimates: intercept")
num("BBase", fmt(co(eb, "baseline_share_year"), 4), "model_b_estimates: baseline slope")
num("BMid", fmt(co(eb, "size_group1-10"), 4), "model_b_estimates: size 1-10")
num("BLarge", fmt(co(eb, "size_groupOver 10"), 4), "model_b_estimates: size over 10")
num("BParty", fmt(co(eb, "bp_party_count"), 4), "model_b_estimates: parties per crash")
num("BAft", fmt(co(eb, "bp_share_afternoon"), 4), "model_b_estimates: afternoon slope")
num("BBaseTwo", fmt(co(eb, "baseline_share_year"), 2), "model_b_estimates: baseline slope, 2 decimals")
num("BBasePts", fmt(100 * co(eb, "baseline_share_year"), 0), "model_b_estimates: baseline slope in percentage points of probability")
num("BRsq", fmt(fb$r_squared, 3), "model_b_fit: R-squared")
num("BYes", fmt(fb$yes), "model_b_fit: rows with target 1")
num("BNo", fmt(fb$no), "model_b_fit: rows with target 0")
num("BShareYes", fmt(100 * fb$share_yes, 0), "model_b_fit: share of rows with target 1 (%)")
num("BMinPred", fmt(fb$min_predicted, 3), "model_b_fit: lowest prediction")
num("BMaxPred", fmt(fb$max_predicted, 3), "model_b_fit: highest prediction")
num("BBelowZero", fmt(fb$n_below_0), "model_b_fit: predictions below 0")
num("BAboveOne", fmt(fb$n_above_1), "model_b_fit: predictions above 1")
num("BShareOutside", fmt(100 * fb$share_outside_0_1, 1), "model_b_fit: share of predictions outside 0-1 (%)")
num("BCutoff", fmt(fb$cutoff, 1), "model_b_fit: classification cut-off")
num("BCorrect", fmt(100 * fb$share_correct, 1), "model_b_fit: share classified correctly (%)")
num("BMajority", fmt(100 * fb$share_correct_always_majority, 1), "model_b_fit: share correct by always predicting the majority (%)")
fbo <- readRDS("output/check/model_b_fit.rds")
pb <- fitted(fbo$fit); yb <- model.response(model.frame(fbo$fit))
num("BMeanYes", fmt(mean(pb[yb == 1]), 2), "model b: mean prediction, rows with target 1")
rv("BMeanYes", "Model (b) mean prediction, rows with target 1", "output/check/model_b_fit.rds, fitted values", raw = mean(pb[yb == 1]))
num("BMeanNo", fmt(mean(pb[yb == 0]), 2), "model b: mean prediction, rows with target 0")
rv("BMeanNo", "Model (b) mean prediction, rows with target 0", "output/check/model_b_fit.rds, fitted values", raw = mean(pb[yb == 0]))
cf <- tables("model_b_confusion.csv")

# cases
cs <- tables("model_cases.csv")
for (k in seq_len(nrow(cs))) {
  nm <- c("Large", "Mid", "Rural")[k]
  num(paste0("Case", nm, "PredA"), fmt(cs$predicted_teen_share_morning_pct[k], 2), sprintf("model_cases.csv row %d: model (a) prediction (%%)", k))
  num(paste0("Case", nm, "PredB"), fmt(cs$predicted_probability_below_baseline[k], 3), sprintf("model_cases.csv row %d: model (b) probability", k))
  num(paste0("Case", nm, "Base"), fmt(cs$baseline_share_year[k], 2), sprintf("model_cases.csv row %d: baseline share (%%)", k))
  num(paste0("Case", nm, "Aft"), fmt(cs$bp_share_afternoon[k], 2), sprintf("model_cases.csv row %d: afternoon share (%%)", k))
  num(paste0("Case", nm, "Units"), fmt(cs$units_behind_values[k]), sprintf("model_cases.csv row %d: units behind the values", k))
}

# ---- tables for Section 5 ---------------------------------------------------------------------
lab <- c("(Intercept)" = "Intercept", baseline_share_year = "Baseline share, own year left out ($b_{it}$)",
         "size_group1-10" = "Size group 1--10 ($M_i$)", "size_groupOver 10" = "Size group over 10 ($L_i$)",
         bp_party_count = "Before-period parties per crash ($q_i$)", bp_share_afternoon = "Before-period afternoon teen share ($a_i$)")
pfmt <- function(p) if (p < 0.001) "$<0.001$" else fmt(p, 3)
est_table <- function(e, coefs, file) {
  e <- e[term %in% names(lab)]
  body <- sprintf("%s & $%s$ & %s & %s & %s \\\\", lab[e$term], coefs[seq_len(nrow(e))],
                  sapply(e$estimate, fmt, d = 4), sapply(e$std_error, fmt, d = 4), sapply(e$p_value, pfmt))
  writeLines(c("\\begin{tabular}{llrrr}", "\\toprule", "Term & Coefficient & Estimate & Std.\\ error & $p$-value \\\\",
               "\\midrule", body, "\\bottomrule", "\\end{tabular}"), file.path(out, file))
}
est_table(ea, c("\\beta_0", "\\beta_1", "\\beta_2", "\\beta_3", "\\beta_4"), "tab_model_a.tex")
# The paper reports the pooled regression; the panel version is summarised in a paragraph (Katie, 2026-12-12).
pe_th <- pe[term == "baseline_share_year"]
num("PBaseTwo", fmt(pe_th$estimate, 2), "model_a_panel_estimates: baseline slope theta, 2 decimals")
num("PBaseAbsTwo", fmt(abs(pe_th$estimate), 2), "model_a_panel_estimates: baseline slope theta, absolute value, 2 decimals")
num("PPBase", if (pe_th$p_value < 0.001) "<0.001" else fmt(pe_th$p_value, 3), "model_a_panel_estimates: p-value of theta")
eb_o <- eb[match(c("(Intercept)", "baseline_share_year", "size_group1-10", "size_groupOver 10", "bp_party_count", "bp_share_afternoon"), term)]
est_table(eb_o, c("\\gamma_0", "\\gamma_1", "\\gamma_2", "\\gamma_3", "\\gamma_4", "\\gamma_5"), "tab_model_b.tex")
writeLines(c("\\begin{tabular}{lrrr}", "\\toprule", " & Predicted yes & Predicted no & Total \\\\", "\\midrule",
             sprintf("Actual yes ($d_{it}=1$) & %s & %s & %s \\\\", fmt(cf[actual == "yes (1)", predicted_yes]), fmt(cf[actual == "yes (1)", predicted_no]), fmt(cf[actual == "yes (1)", predicted_yes + predicted_no])),
             sprintf("Actual no ($d_{it}=0$) & %s & %s & %s \\\\", fmt(cf[actual == "no (0)", predicted_yes]), fmt(cf[actual == "no (0)", predicted_no]), fmt(cf[actual == "no (0)", predicted_yes + predicted_no])),
             "\\midrule", sprintf("Total & %s & %s & %s \\\\", fmt(sum(cf$predicted_yes)), fmt(sum(cf$predicted_no)), fmt(sum(cf$predicted_yes + cf$predicted_no))),
             "\\bottomrule", "\\end{tabular}"), file.path(out, "tab_confusion.tex"))
case_names <- c("Large urban county", "Mid-size county", "Small rural county")
writeLines(c("\\begin{tabular}{lrrrrrr}", "\\toprule",
             "Case & Units & $b$ (\\%) & $a$ (\\%) & $q$ & $\\hat{y}$ (\\%) & $\\hat{\\pi}$ \\\\", "\\midrule",
             sprintf("%s & %s & %s & %s & %s & %s & %s \\\\", case_names, sapply(cs$units_behind_values, fmt),
                     sapply(cs$baseline_share_year, fmt, d = 2), sapply(cs$bp_share_afternoon, fmt, d = 2),
                     sapply(cs$bp_party_count, fmt, d = 2), sapply(cs$predicted_teen_share_morning_pct, fmt, d = 2),
                     sapply(cs$predicted_probability_below_baseline, fmt, d = 3)),
             "\\bottomrule", "\\end{tabular}"), file.path(out, "tab_cases.tex"))
num("CaseRuralNote", sub("modelled", "modeled", tex_escape(sub(".*\\((.*)\\).*", "\\1", cs$case[3]))), "model_cases.csv: how the rural case was formed")

# fitted equations, sign-aware, using the paper's symbols
term_sym <- function(sym, v, first = FALSE) {
  s <- formatC(abs(v), format = "f", digits = 4)
  sign <- if (v < 0) "-" else if (first) "" else "+"
  paste0(sign, " ", s, if (nzchar(sym)) paste0("\\,", sym) else "")
}
num("AFitRHS", paste(term_sym("", co(ea, "(Intercept)"), TRUE), term_sym("b_{it}", co(ea, "baseline_share_year")),
                     term_sym("M_i", co(ea, "size_group1-10")), term_sym("L_i", co(ea, "size_groupOver 10")),
                     term_sym("a_i", co(ea, "bp_share_afternoon"))), "model_a_estimates: fitted right-hand side")
num("BFitRHS", paste(term_sym("", co(eb, "(Intercept)"), TRUE), term_sym("b_{it}", co(eb, "baseline_share_year")),
                     term_sym("M_i", co(eb, "size_group1-10")), term_sym("L_i", co(eb, "size_groupOver 10")),
                     term_sym("q_i", co(eb, "bp_party_count")), term_sym("a_i", co(eb, "bp_share_afternoon"))), "model_b_estimates: fitted right-hand side")

# ---- key variables table (Section 2) and codebook appendix (A) ------------------------------
cb <- readLines("documentation/codebook.md")
cb_rows <- function(section) {
  s <- grep(sprintf("^## %s", section), cb); e <- grep("^## ", cb); e <- min(e[e > s])
  rows <- grep("^\\| [0-9]+ \\|", cb[s:e], value = TRUE)
  rbindlist(lapply(rows, function(r) { c <- trimws(strsplit(r, "\\|")[[1]])[-1]
    data.table(variable = c[2], label = c[3], type = c[4], units = c[5], values = c[6]) }))
}
cb_all <- rbind(cbind(file = "drivers", cb_rows("drivers.rds")), cbind(file = "county\\_month", cb_rows("county_month.rds")),
                cbind(file = "county", cb_rows("county.rds")), cbind(file = "model\\_variables", cb_rows("model_variables.rds")),
                cbind(file = "model\\_county\\_year", cb_rows("model_county_year.rds")))
key <- list(c("drivers", "county"), c("drivers", "period"), c("drivers", "school_year"), c("drivers", "school_month"),
            c("drivers", "age_group"), c("drivers", "teen"), c("drivers", "hour"), c("drivers", "window"), c("drivers", "severity"),
            c("model\\_county\\_year", "teen_share_morning"), c("model\\_county\\_year", "baseline_share_year"),
            c("model\\_county\\_year", "size_group"), c("model\\_county\\_year", "bp_share_afternoon"),
            c("model\\_county\\_year", "bp_party_count"), c("model\\_county\\_year", "below_baseline_year"))
kt <- rbindlist(lapply(key, function(k) cb_all[file == k[1] & variable == k[2]][1]))
stopifnot(!anyNA(kt$variable))
kt[, file := ifelse(file == "drivers", "Driver", "County-school-year")]
writeLines(c("\\begin{tabular}{llp{0.27\\textwidth}p{0.22\\textwidth}}", "\\toprule", "Variable & Row & Meaning & Units or values \\\\", "\\midrule",
             sprintf("\\texttt{%s} & %s & %s & %s \\\\", tex_escape(kt$variable), kt$file, tex_escape(kt$label), tex_escape(ifelse(kt$variable == "county", sprintf("%d county names", uniqueN(d$county)), ifelse(kt$variable == "severity", sprintf("%d levels, %s to %s", nlevels(d$severity), levels(d$severity)[1], tolower(tail(levels(d$severity), 1))), ifelse(nzchar(kt$units) & kt$units != "code", kt$units, kt$values))))),
             "\\bottomrule", "\\end{tabular}"), file.path(out, "tab_key_variables.tex"))
# the same rows as a table for the HTML report (scripts/16_export_page_data.R)
fwrite(data.table(variable = kt$variable, row = kt$file, meaning = kt$label,
                  units_or_values = ifelse(kt$variable == "county", sprintf("%d county names", uniqueN(d$county)), ifelse(kt$variable == "severity", sprintf("%d levels, %s to %s", nlevels(d$severity), levels(d$severity)[1], tolower(tail(levels(d$severity), 1))), ifelse(nzchar(kt$units) & kt$units != "code", kt$units, kt$values)))),
       "output/tables/key_variables.csv")
num("NCodebookVars", fmt(nrow(cb_all)), "codebook.md: variables documented")
rv("NCodebookVars", "Variables documented in the codebook", "documentation/codebook.md")
an <- cb_all[file != "drivers"]
num("NCodebookShown", fmt(nrow(an) + nrow(kt[file == "Driver"])), "variables shown in Appendix A")
rv("NCodebookShown", "Variables listed in Appendix A", "documentation/codebook.md")
app_a <- rbind(cb_all[file == "drivers" & variable %in% sapply(key, `[`, 2)], an)
hdr <- c("\\toprule", "File & Variable & Label & Type & Units \\\\", "\\midrule")
writeLines(c("\\begin{longtable}{>{\\raggedright\\arraybackslash}p{0.13\\textwidth}>{\\raggedright\\arraybackslash}p{0.21\\textwidth}>{\\raggedright\\arraybackslash}p{0.29\\textwidth}>{\\raggedright\\arraybackslash}p{0.1\\textwidth}>{\\raggedright\\arraybackslash}p{0.12\\textwidth}}",
             "\\caption{Codebook of the variables used in the analysis, from documentation/codebook.md.}\\label{tab:codebook}\\\\",
             hdr, "\\endfirsthead", hdr, "\\endhead",
             sprintf("%s & \\texttt{%s} & %s & %s & %s \\\\", gsub("\\_", "\\_\\allowbreak{}", app_a$file, fixed = TRUE), gsub("\\_", "\\_\\allowbreak{}", tex_escape(app_a$variable), fixed = TRUE), tex_escape(app_a$label),
                     gsub("/", "/\\allowbreak{}", tex_escape(app_a$type), fixed = TRUE), tex_escape(app_a$units)),
             "\\bottomrule", "\\end{longtable}"), file.path(out, "tab_codebook.tex"))

# ---- wrangling log appendix (B) ---------------------------------------------------------------
blk09 <- max(grep("^### Run of scripts/09_model_variables.R", wl))
log_rows <- function(from, steps) rbindlist(lapply(steps, function(s) {
  i <- grep(sprintf("^\\| %d \\|", s), wl); i <- i[i > from][1]
  c <- trimws(strsplit(wl[i], "\\|")[[1]])[-1]
  data.table(step = c[1], what = c[2], before = c[4], after = c[5]) }))
lr <- rbind(log_rows(blk03, 1:22), log_rows(blk09, 23:31))
hdr <- c("\\toprule", "Step & What changed & Rows before & Rows after \\\\", "\\midrule")
writeLines(c("\\begin{longtable}{rp{0.62\\textwidth}rr}",
             "\\caption{Wrangling log: every change made to the data, in order, from documentation/wrangling\\_log.md.}\\label{tab:wrangling}\\\\",
             hdr, "\\endfirsthead", hdr, "\\endhead",
             sprintf("%s & %s & %s & %s \\\\", lr$step, gsub("labelled", "labeled", tex_escape(gsub("`", "", lr$what))), lr$before, lr$after),  # American spelling, as in the report (Katie, 2026-12-12)
             "\\bottomrule", "\\end{longtable}"), file.path(out, "tab_wrangling.tex"))
num("NLogSteps", fmt(nrow(lr)), "wrangling_log.md: steps shown in Appendix B")

# ---- further numbers quoted in the text ---------------------------------------------------------
pv <- function(e, tm) { v <- e$p_value[e$term == tm]; stopifnot(length(v) == 1); if (v < 0.001) "<0.001" else fmt(v, 3) }
num("APBase", pv(ea, "baseline_share_year"), "model_a_estimates: p-value, baseline")
num("APMid", pv(ea, "size_group1-10"), "model_a_estimates: p-value, size 1-10")
num("APLarge", pv(ea, "size_groupOver 10"), "model_a_estimates: p-value, size over 10")
num("APAft", pv(ea, "bp_share_afternoon"), "model_a_estimates: p-value, afternoon")
num("BPBase", pv(eb, "baseline_share_year"), "model_b_estimates: p-value, baseline")
num("BPMid", pv(eb, "size_group1-10"), "model_b_estimates: p-value, size 1-10")
num("BPLarge", pv(eb, "size_groupOver 10"), "model_b_estimates: p-value, size over 10")
num("BPParty", pv(eb, "bp_party_count"), "model_b_estimates: p-value, parties per crash")
num("BPAft", pv(eb, "bp_share_afternoon"), "model_b_estimates: p-value, afternoon")
num("BMidPts", fmt(100 * co(eb, "size_group1-10"), 1), "model_b_estimates: size 1-10 in percentage points of probability")
num("BLargePts", fmt(100 * co(eb, "size_groupOver 10"), 1), "model_b_estimates: size over 10 in percentage points of probability")
num("BPartyTenth", fmt(10 * co(eb, "bp_party_count"), 1), "model_b_estimates: party slope x 0.1, in percentage points of probability")
num("BAftPts", fmt(100 * co(eb, "bp_share_afternoon"), 1), "model_b_estimates: afternoon slope in percentage points of probability")
num("AMidAbs", fmt(abs(co(ea, "size_group1-10")), 2), "model_a_estimates: size 1-10, absolute value, 2 decimals")
num("ALargeAbs", fmt(abs(co(ea, "size_groupOver 10")), 2), "model_a_estimates: size over 10, absolute value, 2 decimals")
num("BMidAbs", fmt(abs(100 * co(eb, "size_group1-10")), 1), "model_b_estimates: size 1-10 in percentage points of probability, absolute value")
num("BPartyTenthAbs", fmt(abs(10 * co(eb, "bp_party_count")), 1), "model_b_estimates: party slope x 0.1 in percentage points, absolute value")
num("BAftAbs", fmt(abs(100 * co(eb, "bp_share_afternoon")), 1), "model_b_estimates: afternoon slope in percentage points, absolute value")
num("BAdjRsq", fmt(fb$adj_r_squared, 3), "model_b_fit: adjusted R-squared")
mb_rows <- mcy[period == "After"]
num("PartyLow", fmt(min(mb_rows$bp_party_count), 2), "model_county_year.rds after rows: lowest parties per crash")
rv("PartyLow", "Lowest before-period parties per crash, after-period rows", "data/processed/model_county_year.rds, column bp_party_count", raw = min(mb_rows$bp_party_count))
num("PartyHigh", fmt(max(mb_rows$bp_party_count), 2), "model_county_year.rds after rows: highest parties per crash")
rv("PartyHigh", "Highest before-period parties per crash, after-period rows", "data/processed/model_county_year.rds, column bp_party_count", raw = max(mb_rows$bp_party_count))
num("BPredYes", fmt(sum(cf$predicted_yes)), "model_b_confusion: rows predicted yes")
num("BPredNo", fmt(sum(cf$predicted_no)), "model_b_confusion: rows predicted no")
num("BTruePos", fmt(cf[actual == "yes (1)", predicted_yes]), "model_b_confusion: actual yes, predicted yes")
num("BFalseNeg", fmt(cf[actual == "yes (1)", predicted_no]), "model_b_confusion: actual yes, predicted no")
num("BFalsePos", fmt(cf[actual == "no (0)", predicted_yes]), "model_b_confusion: actual no, predicted yes")
num("BTrueNeg", fmt(cf[actual == "no (0)", predicted_no]), "model_b_confusion: actual no, predicted no")
num("BYesCaught", fmt(100 * cf[actual == "yes (1)", predicted_yes] / fb$yes, 0), "model_b_confusion: % of actual yes predicted yes")
num("BNoCaught", fmt(100 * cf[actual == "no (0)", predicted_no] / fb$no, 0), "model_b_confusion: % of actual no predicted no")
pa_est <- tables("model_a_panel_estimates.csv")
num("PInt", fmt(co(pa_est, "(Intercept)"), 4), "model_a_panel_estimates: intercept (reference unit)")
num("PRefUnit", tex_escape(setdiff(sort(unique(as.character(mcy$unit))), sub("^county", "", grep("^county", pa_est$term, value = TRUE)))[1]), "model_a_panel: reference unit (no unit-effect row)")
num("PAdjRsq", fmt(pa$adj_r_squared, 3), "model_a_panel_fit: adjusted R-squared")
num("NUnitEffects", fmt(sum(grepl("^county", pa_est$term))), "model_a_panel_estimates: unit effects estimated")
fa_pred <- fitted(fa_obj$fit)
num("AMinPred", fmt(min(fa_pred), 2), "model a: lowest prediction (%)")
rv("AMinPred", "Lowest model (a) prediction (%)", "output/check/model_a_fit.rds, fitted values", raw = min(fa_pred))
num("AMaxPred", fmt(max(fa_pred), 2), "model a: highest prediction (%)")
rv("AMaxPred", "Highest model (a) prediction (%)", "output/check/model_a_fit.rds, fitted values", raw = max(fa_pred))
num("YMin", fmt(min(mcy$teen_share_morning), 2), "model_county_year.rds: lowest morning teen share (%)")
num("YMax", fmt(max(mcy$teen_share_morning), 2), "model_county_year.rds: highest morning teen share (%)")
num("BaseMin", fmt(min(mcy$baseline_share_year), 2), "model_county_year.rds: lowest baseline (%)")
num("BaseMax", fmt(max(mcy$baseline_share_year), 2), "model_county_year.rds: highest baseline (%)")
num("CaseGap", fmt(cs$predicted_teen_share_morning_pct[3] - cs$predicted_teen_share_morning_pct[1], 2), "model_cases: small rural minus large urban prediction (pp)")
cnty <- readRDS("data/processed/county.rds"); setDT(cnty)
num("SizeCutLow", "1", "size_group cut point (crashes per weekday), scripts/09 step 24")
num("SizeCutHigh", "10", "size_group cut point (crashes per weekday), scripts/09 step 24")
num("NSizeUnder", fmt(cnty[county_size < 1, .N]), "county.rds: counties under 1 crash per weekday")
num("NSizeMid", fmt(cnty[county_size >= 1 & county_size < 10, .N]), "county.rds: counties 1-10")
num("NSizeOver", fmt(cnty[county_size >= 10, .N]), "county.rds: counties over 10")
num("DateFirst", format(min(d$crash_date), "%B~%-d, %Y"), "drivers.rds: first crash date")
rv("DateFirst", "First crash date in the data", "data/processed/drivers.rds, column crash_date")
num("DateLast", format(max(d$crash_date), "%B~%-d, %Y"), "drivers.rds: last crash date")
rv("DateLast", "Last crash date in the data", "data/processed/drivers.rds, column crash_date")
logtxt <- function(step, from) { i <- grep(sprintf("^\\| %d \\|", step), wl); i <- i[i > from][1]; trimws(strsplit(wl[i], "\\|")[[1]])[3] }
grab <- function(txt, re) { m <- regmatches(txt, regexpr(re, txt, perl = TRUE)); stopifnot(length(m) == 1); as.numeric(gsub("[^0-9]", "", sub(re, "\\1", m, perl = TRUE))) }
t1 <- logtxt(1, blk03); t4 <- logtxt(4, blk03); t6 <- logtxt(6, blk03); t7 <- logtxt(7, blk03); t8 <- logtxt(8, blk03); t22 <- logtxt(22, blk03)
num("NRawCols", fmt(grab(t1, "\\(([0-9]+) -> [0-9]+ columns\\)")), "wrangling_log step 1: columns in the county files")
num("NPrivacyCols", fmt(grab(t1, "except the ([0-9]+) privacy")), "wrangling_log step 1: privacy columns not read")
num("NRepeatRows", fmt(grab(t4, "Removed ([0-9,]+) repeated")), "wrangling_log step 4: repeated party rows removed")
num("NNonDrivers", fmt(grab(t4, "and ([0-9,]+) non-driver")), "wrangling_log step 4: non-driver parties removed")
num("NAgeMissing", fmt(grab(t6, "([0-9,]+) values set to missing")), "wrangling_log step 6: PARTY_AGE 998 set to missing")
num("NOddAge", fmt(grab(t7, "([0-9,]+) values left unchanged")), "wrangling_log step 7: implausible ages kept")
num("NTimeMissing", fmt(grab(t8, "([0-9,]+) set to missing")), "wrangling_log step 8: unknown crash times")
num("NDroppedCols", fmt(grab(t22, "Dropped ([0-9]+) raw columns")), "wrangling_log step 22: columns dropped")
num("NFinalCols", fmt(grab(t22, "-> ([0-9]+) columns")), "wrangling_log step 22: columns in the driver table")
num("NCountyMonthsAll", fmt(nrow(readRDS("data/processed/county_month.rds"))), "county_month.rds rows (58 counties x 54 school months)")
num("NSchoolMonths", fmt(uniqueN(d[school_month == TRUE, .(school_year, month)])), "drivers.rds: school months, all nine school years")

# ---- figures ------------------------------------------------------------------------------------
# fig07_monthly_shares left out of the paper: redundant with fig16 (Katie, 2026-12-12)
# model_a_panel_pred_vs_actual left out: the panel version is summarised in words only (Katie, 2026-12-12)
figs <- c("fig05_share_before_after", "fig09_percent_change", "fig11_severity_share",
          "fig13_share_by_hour", "fig15_county_scatter", "fig16_monthly_spread", "correlation_heatmap",
          "model_a_pred_vs_actual", "model_b_predicted_by_actual")
for (f in figs) file.copy(file.path("output/figures", paste0(f, ".pdf")), file.path(out, paste0("fig_", f, ".pdf")), overwrite = TRUE)

# ---- report_values.csv ----------------------------------------------------------------------
fwrite(rbindlist(report_values), "output/tables/report_values.csv")

# ---- numbers.tex ------------------------------------------------------------------------------
lines <- c("% numbers.tex -- written by scripts/15_paper_outputs.R; do not edit by hand.",
           "% Every number in the paper's text comes from one of these commands. Source of each in the comment.",
           unlist(lapply(names(macros), function(n) c(sprintf("%% %s", macros[[n]][["note"]]),
                                                      sprintf("\\newcommand{\\%s}{%s}", n, macros[[n]][["value"]])))))
writeLines(lines, file.path(out, "numbers.tex"))
cat(sprintf("Wrote %d numbers, %d tables and %d figures to %s\n", length(macros),
            length(list.files(out, "^tab_")), length(list.files(out, "^fig_")), out))

# ---- static report (report/static, Katie 2026-12-12) ------------------------------------------
# The static LaTeX report uses the same generated numbers, tables and figures as the paper:
# tables and numbers.tex go to report/static/tables, figure PDFs to report/static/figures.
static <- "report/static"
dir.create(file.path(static, "tables"), recursive = TRUE, showWarnings = FALSE)
dir.create(file.path(static, "figures"), recursive = TRUE, showWarnings = FALSE)
old <- c(list.files(file.path(static, "tables"), "\\.tex$", full.names = TRUE),
         list.files(file.path(static, "figures"), "\\.pdf$", full.names = TRUE))
if (length(old)) invisible(file.remove(old))
invisible(file.copy(c(file.path(out, "numbers.tex"), list.files(out, "^tab_.*\\.tex$", full.names = TRUE)),
          file.path(static, "tables"), overwrite = TRUE))
invisible(file.copy(list.files(out, "^fig_.*\\.pdf$", full.names = TRUE), file.path(static, "figures"), overwrite = TRUE))
cat(sprintf("Copied %d tables and %d figures to %s\n", length(list.files(file.path(static, "tables"), "^tab_")),
            length(list.files(file.path(static, "figures"))), static))
