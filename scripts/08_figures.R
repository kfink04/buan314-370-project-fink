# 08_figures.R
# Finished figures for the report and slides, one section per chosen sub-question,
# numbered to match documentation/eda_plan.md. Draws from data/processed only and
# loads the project style (scripts/figure_style.R).
# Writes output/figures/figNN_*.png and .pdf, and the table behind each figure to
# output/tables/figNN_*_data.csv.
#
# Run from the project folder: source("scripts/08_figures.R")

suppressPackageStartupMessages(library(data.table))
source("scripts/figure_style.R")
dr <- readRDS("data/processed/drivers.rds")

# Codebook labels and units (label column 3, units column 5 of each table in codebook.md);
# a blank label falls back to the variable name.
cb <- readLines("documentation/codebook.md", warn = FALSE)
cb_rows <- grep("^\\| [0-9]+ \\|", cb, value = TRUE)
cb_p <- strsplit(cb_rows, " | ", fixed = TRUE)
cb_tab <- data.table(name = trimws(vapply(cb_p, `[`, "", 2)), label = trimws(vapply(cb_p, `[`, "", 3)),
                     units = trimws(vapply(cb_p, `[`, "", 5)))
cb_tab <- cb_tab[!duplicated(name)]
cb_label <- function(v) { x <- cb_tab[name == v, label]; if (!length(x) || !nzchar(x)) v else x }
cb_units <- function(v) { x <- cb_tab[name == v, units]; if (!length(x)) "" else x }
source_note <- "Source: TIMS (UC Berkeley SafeTREC), SWITRS crash data, processed file data/processed/drivers.rds."

# =====================================================================================
# Figure 5 (SQ5): morning teen share, Before vs After
# Rows: school-month weekdays, period Before or After, drivers aged 16-18 or 25-64,
# crash time 6:00-8:59 (window = Morning).
# =====================================================================================
m5 <- dr[school_month == TRUE & period %in% c("Before", "After") & age_group %in% c("16-18", "25-64") & window == "Morning"]
f5 <- m5[, .(teen_drivers = sum(teen), drivers = .N), by = .(period = as.character(period))]
f5 <- f5[match(c("Before", "After"), period)]
f5[, teen_share_pct := 100 * teen_drivers / drivers]
fwrite(f5, "output/tables/fig05_share_before_after_data.csv")
cat("\nFigure 5 data (", format(nrow(m5), big.mark = ","), " rows):\n", sep = ""); print(f5)

# Before-period monthly shares: the yardstick (mean +/- 1 SD of the 27 monthly shares)
mon5 <- m5[period == "Before", .(share = 100 * mean(teen)), by = .(school_year, month)]
band5 <- c(mean = mean(mon5$share), sd = sd(mon5$share), months = nrow(mon5))
cat(sprintf("Before-period monthly shares: mean %.3f%%, SD %.3f pp, %d months; band %.3f%% to %.3f%%\n",
            band5[["mean"]], band5[["sd"]], band5[["months"]], band5[["mean"]] - band5[["sd"]], band5[["mean"]] + band5[["sd"]]))

title5 <- paste("The morning teen share went from 4.22% to 4.13%, \u22120.09 percentage points",
                "(3,369 of 79,852 drivers before vs 2,455 of 59,451 after)")
subtitle5 <- paste("Share of drivers aged 16-18 among drivers aged 16-18 or 25-64 in crashes",
                   "at 6:00-8:59 a.m. on school-month weekdays")
ylab5 <- sprintf("%s\n(%s)", cb_label("teen_share_morning"), cb_units("teen_share_morning"))
xlab5 <- cb_label("period")
draw5 <- function() {
  par(oma = c(4.2, 0.4, 5.6, 0.4), mar = c(7.1, 5.2, 0.6, 0.8))
  ylim <- c(3, 5.5)
  fig_frame(xlim = c(0.4, 2.6), ylim = ylim, yat = seq(3, 5.5, 0.5), xlabels = FALSE, ylabels = sprintf("%.1f%%", seq(3, 5.5, 0.5)))   # Katie 2026-12-10: % on percent ticks
  lo <- band5[["mean"]] - band5[["sd"]]; hi <- band5[["mean"]] + band5[["sd"]]
  rect(0.4, lo, 2.6, hi, col = fig_neutral[["reference_band"]], border = NA)
  abline(h = seq(3, 5.5, 0.5), col = fig_neutral[["gridline"]], lwd = 1)
  segments(0.4, band5[["mean"]], 2.6, band5[["mean"]], col = fig_neutral[["reference_line"]], lty = 2)
  text(2.6, hi, sprintf("Before-period monthly mean \u00b1 1 SD\n(%.2f%% \u00b1 %.3f pp, %d months)",
                        band5[["mean"]], band5[["sd"]], band5[["months"]]),
       adj = c(1, -0.25), cex = 11 / 16, col = fig_neutral[["axis_text"]])
  segments(1, f5$teen_share_pct[1], 2, f5$teen_share_pct[2], col = fig_neutral[["reference_line"]], lwd = 1.5)
  points(1:2, f5$teen_share_pct, pch = 21, cex = 2.6, lwd = 2, col = "white", bg = fig_col("period", f5$period))
  text(1:2, f5$teen_share_pct, sprintf("%.2f%%", f5$teen_share_pct), pos = 1, offset = 1.1, col = fig_neutral[["text"]])
  mtext(ylab5, side = 2, line = 2.6, las = 0, cex = 13 / 16, col = fig_neutral[["text"]])
  mtext(c("Before\n(2016-17 to 2018-19)", "After\n(2022-23 to 2024-25)"), side = 1, at = 1:2, line = 1.6,
        col = fig_neutral[["text"]], cex = 14 / 16)
  mtext(sprintf("%s drivers aged 16-18\nof %s drivers\naged 16-18 or 25-64", format(f5$teen_drivers, big.mark = ","),
                format(f5$drivers, big.mark = ",")), side = 1, at = 1:2, line = 3.8, cex = 11 / 16, col = fig_neutral[["axis_text"]])
  mtext(xlab5, side = 1, line = 5.9, col = fig_neutral[["text"]], cex = 14 / 16)
  mtext(paste(strwrap(title5, width = 58), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 2.0,
        cex = 15 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(subtitle5, width = 80), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 0.1,
        cex = 11 / 16, col = fig_neutral[["axis_text"]])
  mtext(paste(strwrap(sprintf("%s Rows: %s drivers aged 16-18 or 25-64 in crashes at 6:00-8:59 on school-month weekdays, Before or After period. Band: mean \u00b1 1 standard deviation of the 27 before-period monthly shares.",
                              source_note, format(nrow(m5), big.mark = ",")), width = 92), collapse = "\n"),
        side = 1, outer = TRUE, adj = 0, line = 0.2, padj = 1, cex = 10 / 16, col = fig_neutral[["axis_text"]])
}
files5 <- fig_save("fig05_share_before_after", draw5, width = 6.5, height = 6.6)
cat("Saved", paste(files5, collapse = " and "), "\n")

# =====================================================================================
# Figure 7 (SQ7): monthly morning teen share, all 54 Before and After school months
# Same rows as Figure 5. One point per school month (Sep-May), in date order; the
# school years 2019-20 to 2021-22 are not in the study and are left as a gap.
# =====================================================================================
f7 <- m5[, .(teen_drivers = sum(teen), drivers = .N), by = .(period = as.character(period), school_year, month)]
f7[, month_order := fifelse(month >= 9L, month - 8L, month + 4L)]            # Sep = 1 ... May = 9
setorder(f7, school_year, month_order)
f7[, teen_share_pct := 100 * teen_drivers / drivers]
# x position: 9 months per school year; a gap of 4 positions between the periods
f7[, x := (match(school_year, sort(unique(school_year))) - 1L) * 9L + month_order + fifelse(period == "After", 6L, 0L)]
band7 <- f7[period == "Before", c(mean = mean(teen_share_pct), sd = sd(teen_share_pct))]
n_below7 <- f7[period == "After", sum(teen_share_pct < band7[["mean"]])]
fwrite(f7[, .(period, school_year, month, teen_drivers, drivers, teen_share_pct)], "output/tables/fig07_monthly_shares_data.csv")
cat("\nFigure 7 data (", format(nrow(m5), big.mark = ","), " rows; ", nrow(f7), " months):\n", sep = ""); print(f7[, .(period, school_year, month, teen_drivers, drivers, teen_share_pct = round(teen_share_pct, 2))], nrows = 60)
cat(sprintf("Before-period mean %.3f%%, SD %.3f pp; after-period months below the mean: %d of %d\n",
            band7[["mean"]], band7[["sd"]], n_below7, f7[period == "After", .N]))

title7 <- paste("15 of the 27 after-period months fell below the before-period mean of 4.19%—a slim majority",
                "rather than a clear, consistent drop across most months")
subtitle7 <- "Share of drivers aged 16-18 among drivers aged 16-18 or 25-64 in 6:00-8:59 a.m. crashes, by school month"
ylab7 <- sprintf("%s\n(%s)", cb_label("teen_share_morning"), cb_units("teen_share_morning"))
xlab7 <- sprintf("%s and month (S = September, J = January)", cb_label("school_year"))
f7[, below := teen_share_pct < band7[["mean"]]]
n_below_by <- f7[, .(n_below = sum(below), n = .N), by = period]
size7 <- function(n) 0.55 + 0.75 * (sqrt(n) - sqrt(1000)) / (sqrt(4000) - sqrt(1000))   # dot size from drivers in the month
draw7 <- function() {
  par(oma = c(3.6, 0.4, 5.0, 0.4), mar = c(4.2, 5.2, 0.6, 0.6))
  xr <- range(f7$x) + c(-1, 1); yr <- c(2.3, 6.3)
  fig_frame(xlim = xr, ylim = yr, yat = seq(3, 5.5, 0.5), xlabels = FALSE, ylabels = sprintf("%.1f%%", seq(3, 5.5, 0.5)))   # Katie 2026-12-10: % on percent ticks
  lo <- band7[["mean"]] - band7[["sd"]]; hi <- band7[["mean"]] + band7[["sd"]]
  rect(xr[1], lo, xr[2], hi, col = fig_neutral[["reference_band"]], border = NA)
  abline(h = seq(3, 5.5, 0.5), col = fig_neutral[["gridline"]], lwd = 1)
  segments(xr[1], band7[["mean"]], xr[2], band7[["mean"]], col = fig_neutral[["reference_line"]], lty = 2)
  gap <- c(f7[period == "Before", max(x)], f7[period == "After", min(x)])
  rect(gap[1] + 0.5, yr[1], gap[2] - 0.5, yr[2], col = "white", border = NA)
  abline(v = gap[2] - 0.5, col = fig_neutral[["reference_line"]], lwd = 1)
  text(gap[2] - 0.3, 2.45, "SB 328 in effect July 1, 2022", adj = c(0, 0.5), cex = 10 / 16, col = fig_neutral[["axis_text"]])
  # band and mean labels on the band itself (right edge, outside the data area of the last month)
  par(xpd = TRUE)
  text(mean(gap), c(hi, band7[["mean"]], lo), c("+1 SD", sprintf("mean\n%.2f%%", band7[["mean"]]), "\u22121 SD"),
       adj = c(0.5, 0.5), cex = 8 / 16, col = fig_neutral[["axis_text"]])
  par(xpd = FALSE)
  for (p in c("Before", "After")) {
    d <- f7[period == p]; cl <- fig_col("period", p)
    for (sy in unique(d$school_year)) { s <- d[school_year == sy]; lines(s$x, s$teen_share_pct, col = adjustcolor(cl, 0.45), lwd = 1) }
    points(d$x, d$teen_share_pct, pch = 21, cex = size7(d$drivers), lwd = 1.5,
           col = cl, bg = ifelse(d$below, cl, "white"))
    nb <- n_below_by[period == p]
    text(d[, mean(range(x))], yr[2] - 0.15, p, col = fig_neutral[["text"]], font = 2, cex = 13 / 16)
    text(d[, mean(range(x))], yr[2] - 0.45, sprintf("%d of %d months below the mean", nb$n_below, nb$n),
         col = fig_neutral[["text"]], cex = 9 / 16)
  }
  # month initials under every point, school years under them
  lab_m <- c("S", "", "", "", "J", "", "", "", "")[f7$month_order]
  axis(1, at = f7$x, labels = FALSE, tcl = -0.15, lwd = 0, lwd.ticks = 1, col.ticks = fig_neutral[["gridline"]])
  mtext(lab_m, side = 1, at = f7$x, line = 0.1, cex = 10 / 16, col = fig_neutral[["axis_text"]])
  sy_x <- f7[month_order == 1L, .(x, school_year)]
  mtext(sy_x$school_year, side = 1, at = sy_x$x + 4, line = 1.1, cex = 10 / 16, col = fig_neutral[["axis_text"]])
  mtext(ylab7, side = 2, line = 2.6, las = 0, cex = 13 / 16, col = fig_neutral[["text"]])
  mtext(xlab7, side = 1, line = 2.5, col = fig_neutral[["text"]], cex = 12 / 16)
  # key: filled vs hollow, and size
  usr <- par("usr"); ky <- c(3.05, 2.78)
  points(rep(xr[1] + 1, 2), ky, pch = 21, cex = 1, lwd = 1.5, col = fig_neutral[["axis_text"]],
         bg = c(fig_neutral[["axis_text"]], "white"))
  text(rep(xr[1] + 2.2, 2), ky, c("below the before-period mean", "at or above it"), adj = 0, cex = 9 / 16, col = fig_neutral[["text"]])
  points(rep(gap[2] + 1.5, 2), ky, pch = 21, cex = size7(c(1251, 3910)), lwd = 1.5,
         col = fig_neutral[["axis_text"]], bg = "white")
  text(rep(gap[2] + 2.9, 2), ky, c("1,251 drivers in the month", "3,910 drivers in the month"), adj = 0, cex = 9 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(title7, width = 60), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 1.9,
        cex = 15 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(subtitle7, width = 92), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 0.1, cex = 10 / 16, col = fig_neutral[["axis_text"]])
  mtext(paste(strwrap(sprintf("%s Rows: %s drivers aged 16-18 or 25-64, in 54 monthly points. Gray band: before-period mean \u00b1 1 SD (%.2f%% \u00b1 %.3f pp). Dot size: drivers in the month. Gap: 2019-20 to 2021-22, not in the study.",
                              source_note, format(nrow(m5), big.mark = ","), band7[["mean"]], band7[["sd"]]), width = 95), collapse = "\n"),
        side = 1, outer = TRUE, adj = 0, line = 0.2, padj = 1, cex = 10 / 16, col = fig_neutral[["axis_text"]])
}
files7 <- fig_save("fig07_monthly_shares", draw7, width = 6.5, height = 6)
cat("Saved", paste(files7, collapse = " and "), "\n")

# =====================================================================================
# Figure 13 (SQ13): teen share by hour, 5-10 a.m., Before vs After
# Rows: school-month weekdays, Before or After, drivers aged 16-18 or 25-64, crash hour 5-10
# (hour 5 = 5:00-5:59 ... hour 10 = 10:00-10:59).
# =====================================================================================
m13 <- dr[school_month == TRUE & period %in% c("Before", "After") & age_group %in% c("16-18", "25-64") & hour %in% 5:10]
f13 <- m13[, .(teen_drivers = sum(teen), drivers = .N), by = .(period = as.character(period), hour)]
setorder(f13, hour); f13[, teen_share_pct := 100 * teen_drivers / drivers]
fwrite(f13[order(period != "Before", hour)], "output/tables/fig13_share_by_hour_data.csv")
cat("\nFigure 13 data (", format(nrow(m13), big.mark = ","), " rows):\n", sep = "")
print(dcast(f13, hour ~ period, value.var = c("teen_drivers", "drivers", "teen_share_pct"))[, .(hour,
      teen_drivers_Before, drivers_Before, share_Before = round(teen_share_pct_Before, 2),
      teen_drivers_After, drivers_After, share_After = round(teen_share_pct_After, 2))])

# School-month weekdays in each period, for teen drivers per school day (bottom panel)
days13 <- data.table(d = seq(as.IDate("2016-07-01"), as.IDate("2025-06-30"), by = 1))
days13 <- days13[wday(d) %in% 2:6 & month(d) %in% c(9:12, 1:5) & !(month(d) == 12L & mday(d) >= 18L)]
days13[, sy := fifelse(month(d) >= 7L, year(d), year(d) - 1L)]
n_days13 <- c(Before = days13[sy %in% 2016:2018, .N], After = days13[sy %in% 2022:2024, .N])
f13[, school_days := n_days13[period]][, teen_per_day := teen_drivers / school_days]
fwrite(f13[order(period != "Before", hour)], "output/tables/fig13_share_by_hour_data.csv")
cat("Teen drivers per school-month weekday (", n_days13[["Before"]], " Before days, ", n_days13[["After"]], " After days):\n", sep = "")
print(dcast(f13, hour ~ period, value.var = "teen_per_day")[, .(hour, Before = round(Before, 2), After = round(After, 2))])

title13 <- "The teen share's morning peak moved from 7 a.m. (5.60% before, 3.93% after) to 8 a.m. (3.69% before, 5.33% after)"
subtitle13 <- "Share of drivers aged 16-18 among drivers aged 16-18 or 25-64 in crashes in each hour, school-month weekdays. Under SB 328 high schools start no earlier than 8:30 a.m."
ylab13 <- "Teen share of drivers\n(percent)"
ylab13b <- "Teen drivers (16-18)\nper school day"
xlab13 <- sprintf("%s (each point covers the whole hour, e.g. 7 a.m. = 7:00-7:59)", cb_label("hour"))
draw13 <- function() {
  par(oma = c(4.4, 0.4, 5.0, 0.4))
  layout(matrix(1:2, ncol = 1), heights = c(3, 2.6))
  xr <- c(4.6, 10.4)
  # --- top panel: share ---
  par(mar = c(0.8, 5.2, 0.6, 1.0))
  yr <- c(0, 7)
  fig_frame(xlim = xr, ylim = yr, yat = 0:6, xlabels = FALSE, ylabels = paste0(0:6, "%"))   # Katie 2026-12-10: % on percent ticks
  rect(5.5, yr[1], 8.5, yr[2], col = fig_neutral[["reference_band"]], border = NA)        # study window 6:00-8:59
  abline(h = 0:6, col = fig_neutral[["gridline"]], lwd = 1)
  text(7, 0.15, "Study window 6:00-8:59", adj = c(0.5, 0), cex = 10 / 16, col = fig_neutral[["axis_text"]])
  for (p in c("Before", "After")) {
    d <- f13[period == p]; cl <- fig_col("period", p)
    lines(d$hour, d$teen_share_pct, col = cl, lwd = 2.5)
    points(d$hour, d$teen_share_pct, pch = 21, bg = cl, col = "white", cex = 1.4, lwd = 1.5)
  }
  for (h in 7:8) for (p in c("Before", "After")) {
    v <- f13[period == p & hour == h, teen_share_pct]
    up <- v == max(f13[hour == h, teen_share_pct])
    text(h, v, sprintf("%.2f%%", v), pos = if (up) 3 else 1, offset = 0.7, cex = 11 / 16, col = fig_neutral[["text"]])
  }
  text(7, f13[period == "Before" & hour == 7, teen_share_pct], "Before", pos = 2, offset = 0.9, font = 2, cex = 13 / 16, col = fig_neutral[["text"]])
  text(9, f13[period == "After" & hour == 9, teen_share_pct], "After", pos = 3, offset = 0.8, font = 2, cex = 13 / 16, col = fig_neutral[["text"]])
  mtext(ylab13, side = 2, line = 2.6, las = 0, cex = 13 / 16, col = fig_neutral[["text"]])
  # --- bottom panel: teen drivers per school day ---
  par(mar = c(3.6, 5.2, 1.6, 1.0))
  yr2 <- c(0, 4.3)
  fig_frame(xlim = xr, ylim = yr2, yat = 0:4, xlabels = FALSE)
  rect(5.5, yr2[1], 8.5, yr2[2], col = fig_neutral[["reference_band"]], border = NA)
  abline(h = 0:4, col = fig_neutral[["gridline"]], lwd = 1)
  for (p in c("Before", "After")) {
    d <- f13[period == p]; cl <- fig_col("period", p)
    lines(d$hour, d$teen_per_day, col = cl, lwd = 2.5)
    points(d$hour, d$teen_per_day, pch = 21, bg = cl, col = "white", cex = 1.4, lwd = 1.5)
  }
  for (h in 7:8) for (p in c("Before", "After")) {
    v <- f13[period == p & hour == h, teen_per_day]
    up <- v == max(f13[hour == h, teen_per_day])
    text(h, v, sprintf("%.2f", v), pos = if (up) 3 else 1, offset = 0.6, cex = 10 / 16, col = fig_neutral[["text"]])
  }
  mtext(ylab13b, side = 2, line = 2.6, las = 0, cex = 12 / 16, col = fig_neutral[["text"]])
  mtext(sprintf("%d a.m.", 5:10), side = 1, at = 5:10, line = 0.3, cex = 12 / 16, col = fig_neutral[["axis_text"]])
  mtext(xlab13, side = 1, line = 1.9, cex = 11 / 16, col = fig_neutral[["text"]])
  # --- title, subtitle, caption ---
  mtext(paste(strwrap(title13, width = 60), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 2.1,
        cex = 15 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(subtitle13, width = 92), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 0.1,
        cex = 10 / 16, col = fig_neutral[["axis_text"]])
  mtext(paste(strwrap(sprintf("%s Rows: %s drivers aged 16-18 or 25-64 in crashes from 5:00 to 10:59 a.m. on school-month weekdays, Before (2016-17 to 2018-19, %d school days) or After (2022-23 to 2024-25, %d school days); 7,583 to 32,077 drivers per point in the top panel. Both peaks (7 a.m. before, 8 a.m. after) fall inside the 6:00-8:59 study window.",
                              source_note, format(nrow(m13), big.mark = ","), n_days13[["Before"]], n_days13[["After"]]), width = 95), collapse = "\n"),
        side = 1, outer = TRUE, adj = 0, line = 0.4, padj = 1, cex = 10 / 16, col = fig_neutral[["axis_text"]])
}
files13 <- fig_save("fig13_share_by_hour", draw13, width = 6.5, height = 8)
cat("Saved", paste(files13, collapse = " and "), "\n")

# =====================================================================================
# Figure 15 (SQ15): each county's after-period morning teen share against its
# before-period share. Same rows as Figure 5. Counties with fewer than 5 teen drivers
# in either period are grouped (CLAUDE.md privacy rule), as in SQ12.
# =====================================================================================
c15 <- m5[, .(teen = sum(teen), n = .N), by = .(county = as.character(county), period = as.character(period))]
c15 <- dcast(c15, county ~ period, value.var = c("teen", "n"), fill = 0)
small15 <- c15[teen_Before < 5 | teen_After < 5, county]
grp_name <- sprintf("Other counties (%d grouped)", length(small15))
c15[, group := fifelse(county %in% small15, grp_name, county)]
f15 <- c15[, .(teen_Before = sum(teen_Before), drivers_Before = sum(n_Before),
               teen_After = sum(teen_After), drivers_After = sum(n_After)), by = group]
f15[, `:=`(share_Before = 100 * teen_Before / drivers_Before, share_After = 100 * teen_After / drivers_After,
           drivers = drivers_Before + drivers_After)]
f15[, change_pp := share_After - share_Before]
setorder(f15, -drivers)
stopifnot(min(f15$teen_Before, f15$teen_After) >= 5)
fwrite(f15, "output/tables/fig15_county_scatter_data.csv")
cat("\nFigure 15 data (", format(nrow(m5), big.mark = ","), " rows; ", nrow(f15), " counties or groups; ",
    sum(f15$change_pp < 0), " fell, ", sum(f15$change_pp > 0), " rose):\n", sep = "")
print(f15[, .(group, teen_Before, drivers_Before, share_Before = round(share_Before, 2),
              teen_After, drivers_After, share_After = round(share_After, 2), change_pp = round(change_pp, 2))], nrows = 50)

title15 <- "26 of 40 counties or county groups fell, but the largest sat close to no change (Los Angeles 2.82% to 2.99%, San Diego 3.94% to 3.81%)"
subtitle15 <- "Share of drivers aged 16-18 among drivers aged 16-18 or 25-64 in crashes at 6:00-8:59 a.m. on school-month weekdays, by county"
xlab15 <- sprintf("%s, Before 2016-17 to 2018-19 (%s)", cb_label("teen_share_morning"), cb_units("teen_share_morning"))
ylab15 <- sprintf("%s, After 2022-23 to 2024-25\n(%s)", cb_label("teen_share_morning"), cb_units("teen_share_morning"))
size15 <- function(n) 0.6 + 3.4 * sqrt(n / max(f15$drivers))                              # dot area grows with drivers
faint15 <- f15$drivers < 1000 & f15$group != grp_name                             # Katie 2026-12-08: fade groups under 1,000 drivers
grp_label15 <- sprintf("%d small counties\ncombined", length(small15))
lab15 <- unique(c("Los Angeles", "San Diego", f15[order(change_pp)][c(1:2, .N - 1, .N), group]))  # the two in the title and the most extreme four
draw15 <- function() {
  par(oma = c(6.4, 0.4, 5.6, 0.4), mar = c(3.4, 5.2, 0.6, 1.0), pty = "s")   # square plot area: true 45-degree line
  lim <- c(0, 14)
  fig_frame(xlim = lim, ylim = lim, yat = seq(0, 14, 2), xat = seq(0, 14, 2), xgrid = TRUE, xlabels = FALSE, ylabels = paste0(seq(0, 14, 2), "%"))   # Katie 2026-12-10: % on percent ticks
  axis(1, at = seq(0, 14, 2), labels = paste0(seq(0, 14, 2), "%"), lwd = 0, line = -0.6, gap.axis = -1)   # show every label
  polygon(c(0, 14, 14), c(0, 0, 14), col = adjustcolor(fig_neutral[["reference_band"]], 0.9), border = NA)   # below the line = fell
  abline(h = seq(0, 14, 2), v = seq(0, 14, 2), col = fig_neutral[["gridline"]], lwd = 1)
  abline(0, 1, col = fig_neutral[["reference_line"]], lty = 2, lwd = 1.5)
  text(13.0, 12.6, "No change", srt = 45, cex = 10 / 16, col = fig_neutral[["axis_text"]], adj = c(0.5, 1.3))
  text(0.4, 13.4, "Above the line: rose", adj = 0, cex = 11 / 16, col = fig_neutral[["axis_text"]])
  text(13.6, 1.0, "Below the line (shaded): fell", adj = 1, cex = 11 / 16, col = fig_neutral[["axis_text"]])
  o <- order(-f15$drivers)
  o <- o[f15$group[o] != grp_name]
  fa <- faint15[o]
  points(f15$share_Before[o], f15$share_After[o], pch = 21, cex = size15(f15$drivers[o]), lwd = 1,
         bg = ifelse(fa, adjustcolor(fig_neutral[["axis_text"]], 0.30), adjustcolor(fig_neutral[["axis_text"]], 0.70)),
         col = ifelse(fa, adjustcolor(fig_neutral[["axis_text"]], 0.75), adjustcolor(fig_neutral[["axis_text"]], 1)))
  g <- f15[group == grp_name]                                           # grouped counties: hollow diamond
  points(g$share_Before, g$share_After, pch = 23, cex = size15(g$drivers) * 1.1, lwd = 1.6,
         bg = "white", col = fig_neutral[["text"]])
  # labels: each label sits a fixed short distance from its dot, joined by a thin leader line,
  # and gives the change in percentage points (Katie 2026-12-08: keep labels, make them neater)
  chg <- function(g) { v <- f15[group == g, change_pp]; sub("-", "\u2212", sprintf("%+.2f", v)) }
  lab_at <- list(                                   # group, text x, text y, adj
    list("Los Angeles", 3.7, 1.7, 0), list("San Diego", 6.3, 2.4, 0),
    list(grp_name, 9.0, 4.25, 0), list("Shasta", 10.8, 6.35, 0.5, 0),
    list("Marin", 4.7, 7.98, 1), list("Tuolumne", 10.0, 13.1, 1))
  for (l in lab_at) {
    g <- l[[1]]; if (!g %in% lab15) next
    d <- f15[group == g]
    txt <- sprintf("%s (%s)", if (g == grp_name) grp_label15 else g, chg(g))
    dx <- l[[2]] - d$share_Before; dy <- l[[3]] - d$share_After; r <- sqrt(dx^2 + dy^2)
    r0 <- 0.12 + 0.11 * size15(d$drivers)                                   # start the leader at the dot's edge
    segments(d$share_Before + dx * r0 / r, d$share_After + dy * r0 / r,
             l[[2]] - dx * 0.12 / r, l[[3]] - dy * 0.12 / r, col = fig_neutral[["axis_text"]], lwd = 0.8)
    text(l[[2]], l[[3]], txt, adj = c(l[[4]], if (length(l) > 4) l[[5]] else if (l[[4]] == 0.5) 1 else 0.5), cex = 9 / 16, col = fig_neutral[["text"]], xpd = NA)
  }
  # size key
  ks <- c(500, 5000, 40000); kx <- c(1.0, 2.4, 4.4); ky <- 11.0
  kf <- ks < 1000
  points(kx, rep(ky, 3), pch = 21, cex = size15(ks), bg = ifelse(kf, adjustcolor(fig_neutral[["axis_text"]], 0.30), adjustcolor(fig_neutral[["axis_text"]], 0.70)),
         col = ifelse(kf, adjustcolor(fig_neutral[["axis_text"]], 0.75), adjustcolor(fig_neutral[["axis_text"]], 1)))
  text(kx[1] - 0.6, ky - 1.9, "Fainter dots: under 1,000 drivers", adj = 0, cex = 9 / 16, col = fig_neutral[["text"]])
  text(kx, rep(ky - 1.1, 3), format(ks, big.mark = ","), cex = 9 / 16, col = fig_neutral[["text"]])
  text(kx[1] - 0.6, ky + 1.5, "Dot size: drivers aged 16-18 or 25-64, both periods", adj = 0, cex = 9 / 16, col = fig_neutral[["text"]])
  mtext(ylab15, side = 2, line = 2.4, las = 0, cex = 12 / 16, col = fig_neutral[["text"]])
  mtext(xlab15, side = 1, line = 1.6, cex = 12 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(title15, width = 60), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 2.1,
        cex = 15 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(subtitle15, width = 92), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 0.1,
        cex = 10 / 16, col = fig_neutral[["axis_text"]])
  mtext(paste(strwrap(sprintf("%s Rows: %s drivers aged 16-18 or 25-64 in 6:00-8:59 crashes on school-month weekdays, Before or After, in %d counties or groups. %d counties with fewer than 5 teen drivers in a period are combined into one dot (hollow diamond). Fainter dots: counties with under 1,000 drivers. Labelled: the two counties in the title and the two largest falls and rises; the number in brackets is the change in percentage points.",
                              source_note, format(nrow(m5), big.mark = ","), nrow(f15), length(small15)), width = 95), collapse = "\n"),
        side = 1, outer = TRUE, adj = 0, line = 0.4, padj = 1, cex = 10 / 16, col = fig_neutral[["axis_text"]])
}
files15 <- fig_save("fig15_county_scatter", draw15, width = 6.5, height = 8.3)
cat("Saved", paste(files15, collapse = " and "), "\n")

# =====================================================================================
# Figure 9 (SQ9): percent change in morning drivers per school-month weekday, Before to
# After, for drivers aged 16-18 and 25-64. Same rows as Figure 5. Percent change puts the
# two groups (about 6 and 138 per day) on one axis without a second y-axis.
# =====================================================================================
f9 <- m5[, .(drivers = .N), by = .(age_group = as.character(age_group), period = as.character(period))]
f9 <- dcast(f9, age_group ~ period, value.var = "drivers")
setnames(f9, c("Before", "After"), c("drivers_Before", "drivers_After"))
f9[, `:=`(weekdays_Before = n_days13[["Before"]], weekdays_After = n_days13[["After"]])]
f9[, `:=`(per_weekday_Before = drivers_Before / weekdays_Before, per_weekday_After = drivers_After / weekdays_After)]
f9[, pct_change := 100 * (per_weekday_After - per_weekday_Before) / per_weekday_Before]
setorder(f9, age_group)
stopifnot(sum(f9$drivers_Before + f9$drivers_After) == nrow(m5))
fwrite(f9, "output/tables/fig09_percent_change_data.csv")
cat("\nFigure 9 data (", format(nrow(m5), big.mark = ","), " rows):\n", sep = "")
print(f9[, .(age_group, drivers_Before, weekdays_Before, per_weekday_Before = round(per_weekday_Before, 2),
             drivers_After, weekdays_After, per_weekday_After = round(per_weekday_After, 2), pct_change = round(pct_change, 1))])

# Katie 2026-12-12: same title as the interactive page (shorter; the per-weekday counts are in the figure)
title9 <- sprintf("Teen drivers fell by %.0f%% (from %.2f to %.2f per weekday), while adults aged 25-64 also dropped by %.0f%%",
                  -f9[age_group == "16-18", pct_change], f9[age_group == "16-18", per_weekday_Before], f9[age_group == "16-18", per_weekday_After], -f9[age_group == "25-64", pct_change])
# Katie 2026-12-12: the subtitle no longer says "(Figure 5)", which clashed with the figure numbers in the reports.
sh9 <- m5[, .(share = 100 * mean(age_group == "16-18")), by = period]   # morning teen share, as in Figure 5
subtitle9 <- sprintf("Drivers in crashes at 6:00-8:59 a.m. per school-month weekday (%d Before weekdays, 2016-17 to 2018-19; %d After weekdays, 2022-23 to 2024-25). Both groups fell by similar amounts, so the morning teen share moved only from %.2f%% to %.2f%%.",
                     n_days13[["Before"]], n_days13[["After"]], sh9[period == "Before", share], sh9[period == "After", share])
xlab9 <- cb_label("age_group")
ylab9 <- "Change in drivers in morning crashes\nper weekday, Before to After (percent)"
mn <- function(x) sub("-", "−", x, fixed = TRUE)
draw9 <- function() {
  par(oma = c(3.6, 0.4, 6.6, 0.4), mar = c(3.4, 5.6, 0.6, 1.0))
  yr <- c(-40, 0)
  plot(NA, xlim = c(0.4, 2.6), ylim = yr, xlab = "", ylab = "", axes = FALSE)   # fig_frame would print unformatted y labels
  abline(h = seq(-40, 0, 10), col = fig_neutral[["gridline"]], lwd = 1)
  axis(2, at = seq(-40, 0, 10), labels = mn(paste0(seq(-40, 0, 10), "%")), lwd = 0)
  for (i in seq_len(nrow(f9))) {
    r <- f9[i]
    rect(i - 0.3, r$pct_change, i + 0.3, 0, col = fig_col("age_group", r$age_group), border = NA)
    text(i, r$pct_change - 1.2, mn(sprintf("%.1f%%", r$pct_change)), adj = c(0.5, 1), cex = 13 / 16, font = 2, col = fig_neutral[["text"]])
    text(i, r$pct_change - 4.6, sprintf("%s → %s per weekday\n(%s → %s drivers)",
                                        formatC(r$per_weekday_Before, format = "f", digits = ifelse(r$per_weekday_Before < 10, 2, 1)),
                                        formatC(r$per_weekday_After, format = "f", digits = ifelse(r$per_weekday_After < 10, 2, 1)),
                                        format(r$drivers_Before, big.mark = ","), format(r$drivers_After, big.mark = ",")),
         adj = c(0.5, 1), cex = 10 / 16, col = fig_neutral[["text"]])
  }
  abline(h = 0, col = fig_neutral[["reference_line"]], lwd = 1.2)
  axis(1, at = 1:2, labels = sprintf("Drivers aged %s", f9$age_group), lwd = 0, line = -0.4, cex.axis = 13 / 16)
  mtext(xlab9, side = 1, line = 2.0, cex = 12 / 16, col = fig_neutral[["text"]])
  mtext(ylab9, side = 2, line = 2.9, las = 0, cex = 12 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(title9, width = 62), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 3.2,
        cex = 15 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(subtitle9, width = 92), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 0.1,
        cex = 10 / 16, col = fig_neutral[["axis_text"]])
  mtext(paste(strwrap(sprintf("%s Rows: %s drivers aged 16-18 or 25-64 in 6:00-8:59 crashes on school-month weekdays, Before or After. Percent change = (After per weekday - Before per weekday) / Before per weekday.",
                              source_note, format(nrow(m5), big.mark = ",")), width = 95), collapse = "\n"),
        side = 1, outer = TRUE, adj = 0, line = 0.4, padj = 1, cex = 10 / 16, col = fig_neutral[["axis_text"]])
}
files9 <- fig_save("fig09_percent_change", draw9, width = 6.5, height = 6.6)
cat("Saved", paste(files9, collapse = " and "), "\n")

# =====================================================================================
# Figure 11 (SQ11): morning teen share by severity group and period. Same rows as
# Figure 5. Severity grouped as in SQ11: Fatal or severe injury = codes 1-2,
# Other injury = codes 3-4. Colored by period only (one colored variable per figure).
# =====================================================================================
sev11 <- c("Fatal or severe injury", "Other injury")
m11 <- copy(m5)[, sev_group := factor(fifelse(severity %in% c("Fatal injury", "Suspected serious injury or severe injury"),
                                               sev11[1], sev11[2]), levels = sev11)]
f11 <- m11[, .(teen = sum(age_group == "16-18"), drivers = .N), by = .(sev_group, period = as.character(period))]
f11[, period := factor(period, levels = c("Before", "After"))][, share := 100 * teen / drivers]
setorder(f11, sev_group, period)
stopifnot(sum(f11$drivers) == nrow(m5), min(f11$teen) >= 5)
fwrite(f11, "output/tables/fig11_severity_share_data.csv")
cat("\nFigure 11 data (", format(nrow(m5), big.mark = ","), " rows):\n", sep = "")
print(f11[, .(sev_group, period, teen, drivers, share = round(share, 2))])

# Katie 2026-12-13: same shorter title as the interactive page (the driver counts are in the figure)
title11 <- "In fatal or severe-injury crashes the morning teen share rose from 3.48% to 4.25%, while in other injury crashes it fell from 4.25% to 4.12%"
subtitle11 <- "Share of drivers aged 16-18 among drivers aged 16-18 or 25-64 in crashes at 6:00-8:59 a.m. on school-month weekdays, by crash severity"
xlab11 <- cb_label("period")
ylab11 <- sprintf("%s (%s)", cb_label("teen_share_morning"), cb_units("teen_share_morning"))
all11 <- m11[, .(teen = sum(age_group == "16-18"), drivers = .N), by = .(period = as.character(period))][, share := 100 * teen / drivers]
size11 <- function(n) 1.2 + 3.0 * sqrt(n / max(f11$drivers))        # dot area grows with drivers
xp11 <- c(Before = 0.85, After = 2.0)
# Slope chart (Katie 2026-12-08): one line per severity group, Before on the left and After
# on the right; colored by severity group; dot size = drivers; dashed gray line = all drivers.
draw11 <- function() {
  par(oma = c(4.4, 0.4, 6.8, 0.4), mar = c(3.4, 5.2, 0.6, 1.0))
  yr <- c(3.2, 4.6)
  plot(NA, xlim = c(-0.3, 3.2), ylim = yr, xlab = "", ylab = "", axes = FALSE)
  yat <- seq(3.2, 4.6, 0.2)
  abline(h = yat, col = fig_neutral[["gridline"]], lwd = 1)
  axis(2, at = yat, labels = sprintf("%.1f%%", yat), lwd = 0)
  mtext(sprintf("%s\n%s", names(xp11), c("2016-17 to 2018-19", "2022-23 to 2024-25")), side = 1, at = xp11, line = 0.2, padj = 1,
        cex = 11 / 16, col = fig_neutral[["axis_text"]])
  # all drivers, for reference
  lines(xp11, all11[match(names(xp11), period), share], col = fig_neutral[["reference_line"]], lwd = 1.5, lty = 2)
  for (g in sev11) {
    r <- f11[sev_group == g][match(names(xp11), as.character(period))]
    cl <- fig_col("severity_group", g)
    lines(xp11, r$share, col = cl, lwd = 3)
    points(xp11, r$share, pch = 21, bg = cl, col = "white", lwd = 1.5, cex = size11(r$drivers))
    lab <- sprintf("%.2f%%\n%s of %s drivers", r$share, format(r$teen, big.mark = ","), format(r$drivers, big.mark = ","))
    other <- f11[sev_group != g][match(names(xp11), as.character(period)), share]
    dy <- ifelse(abs(r$share - other) < 0.2, ifelse(r$share >= other, 0.07, -0.07), 0)   # pull apart labels of nearby points
    off <- 0.06 + 0.04 * size11(r$drivers)                                  # clear the dot
    text(xp11[["Before"]] - off[1], r$share[1] + dy[1], lab[1], adj = c(1, 0.5), cex = 9 / 16, col = fig_neutral[["text"]])
    text(xp11[["After"]] + off[2], r$share[2] + dy[2], lab[2], adj = c(0, 0.5), cex = 9 / 16, col = fig_neutral[["text"]], xpd = NA)
  }
  # group names at the right, in text color beside a colored line key
  ga <- f11[period == "After"][match(sev11, as.character(sev_group)), share]
  ky <- c(3.56, 3.45)
  for (k in 1:2) {
    segments(1.25, ky[k], 1.42, ky[k], col = fig_col("severity_group", sev11[k]), lwd = 3)
    text(1.47, ky[k], c("Fatal or severe injury (codes 1-2)", "Other injury (codes 3-4)")[k], adj = c(0, 0.5), cex = 9 / 16, col = fig_neutral[["text"]])
  }
  segments(1.25, 3.34, 1.42, 3.34, col = fig_neutral[["reference_line"]], lwd = 1.5, lty = 2)
  text(1.47, 3.34, sprintf("All drivers (%.2f%% to %.2f%%)", all11[period == "Before", share], all11[period == "After", share]),
       adj = c(0, 0.5), cex = 9 / 16, col = fig_neutral[["text"]])
  mtext(xlab11, side = 1, line = 2.4, cex = 12 / 16, col = fig_neutral[["text"]])
  mtext(ylab11, side = 2, line = 3.2, las = 0, cex = 12 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(title11, width = 64), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 2.3,
        cex = 15 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(subtitle11, width = 92), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 0.1,
        cex = 10 / 16, col = fig_neutral[["axis_text"]])
  mtext(paste(strwrap(sprintf("%s Rows: %s drivers aged 16-18 or 25-64 in 6:00-8:59 crashes on school-month weekdays, Before or After (%s in fatal or severe-injury crashes). Severity codes from the Crash Severity variable. Dot size: drivers in the group and period. The vertical axis starts at 3.2%%, not zero.",
                              source_note, format(nrow(m5), big.mark = ","), format(sum(f11[sev_group == sev11[1], drivers]), big.mark = ",")), width = 95), collapse = "\n"),
        side = 1, outer = TRUE, adj = 0, line = 0.4, padj = 1, cex = 10 / 16, col = fig_neutral[["axis_text"]])
}
files11 <- fig_save("fig11_severity_share", draw11, width = 6.5, height = 7.0)
cat("Saved", paste(files11, collapse = " and "), "\n")

# =====================================================================================
# Figure 16 (SQ16): spread of the 54 monthly morning teen shares, Before against After.
# Same monthly table as Figure 7 (f7). Box plot with every month drawn as a dot.
# =====================================================================================
f16 <- f7[, .(period, school_year, month, teen_drivers, drivers, teen_share_pct)]
s16 <- f16[, .(months = .N, teen_drivers = sum(teen_drivers), drivers = sum(drivers),
               min = min(teen_share_pct), q1 = quantile(teen_share_pct, 0.25), median = median(teen_share_pct),
               q3 = quantile(teen_share_pct, 0.75), max = max(teen_share_pct),
               mean = mean(teen_share_pct), sd = sd(teen_share_pct)), by = period]
s16 <- s16[match(c("Before", "After"), period)]
stopifnot(sum(s16$drivers) == nrow(m5), all(s16$months == 27))
in16 <- f16[period == "After", sum(teen_share_pct >= s16[period == "Before", min] & teen_share_pct <= s16[period == "Before", max])]
fwrite(f16, "output/tables/fig16_monthly_spread_data.csv")
cat("\nFigure 16 data (", format(nrow(m5), big.mark = ","), " rows in 54 months):\n", sep = "")
print(s16[, lapply(.SD, function(v) if (is.numeric(v) && !is.integer(v)) round(v, 3) else v)])
cat("After months inside the Before min-max range:", in16, "of 27\n")

# Katie 2026-12-12: same title as the interactive page (replaces the 2026-12-08 min-max title)
title16 <- sprintf("Monthly teen shares showed nearly identical spread before and after the law (SD %.3f vs. %.3f)",
                   s16[period == "Before", sd], s16[period == "After", sd])
band16 <- s16[period == "Before", c(lo = mean - sd, hi = mean + sd)]
nin16 <- f16[, .(n = sum(teen_share_pct >= band16[["lo"]] & teen_share_pct <= band16[["hi"]])), by = period]
size16 <- function(n) 1.6 * size7(n)                                  # dot size from drivers in the month, as in Figure 7
subtitle16 <- sprintf("Share of drivers aged 16-18 among drivers aged 16-18 or 25-64 in crashes at 6:00-8:59 a.m. on school-month weekdays, one dot per school month. Gray band: Before mean \u00b1 1 standard deviation (%.2f%% to %.2f%%); %d of 27 Before and %d of 27 After months fall inside it. %d of 27 After months fall inside the full Before range.",
                      band16[["lo"]], band16[["hi"]], nin16[period == "Before", n], nin16[period == "After", n], in16)
xlab16 <- cb_label("period")
ylab16 <- sprintf("%s (%s)", cb_label("teen_share_morning"), cb_units("teen_share_morning"))
xp16 <- c(Before = 1, After = 2)
set.seed(16); jit16 <- runif(nrow(f16), -0.16, 0.16)                 # fixed horizontal jitter so dots do not stack
draw16 <- function() {
  par(oma = c(5.4, 0.4, 7.4, 0.4), mar = c(4.8, 5.2, 0.6, 1.0))
  yr <- c(3.0, 5.5)
  plot(NA, xlim = c(0.3, 2.5), ylim = yr, xlab = "", ylab = "", axes = FALSE)
  yat <- seq(3.0, 5.5, 0.5)
  rect(0.3, band16[["lo"]], 2.5, band16[["hi"]], col = fig_neutral[["reference_band"]], border = NA)   # Before mean +- 1 SD
  abline(h = yat, col = fig_neutral[["gridline"]], lwd = 1)
  axis(2, at = yat, labels = sprintf("%.1f%%", yat), lwd = 0)
  text(0.32, band16[["hi"]] + 0.04, "Before mean \u00b1 1 SD", adj = c(0, 0), cex = 9 / 16, col = fig_neutral[["axis_text"]])
  for (p in names(xp16)) {
    v <- f16[period == p, teen_share_pct]; cl <- fig_col("period", p); x <- xp16[[p]]
    b <- boxplot.stats(v)$stats                                          # whiskers: 1.5 x IQR (Tukey)
    rect(x - 0.25, b[2], x + 0.25, b[4], col = adjustcolor(cl, 0.15), border = cl, lwd = 1.5)
    segments(x, b[1], x, b[2], col = cl, lwd = 1.5); segments(x, b[4], x, b[5], col = cl, lwd = 1.5)
    segments(x - 0.08, b[c(1, 5)], x + 0.08, b[c(1, 5)], col = cl, lwd = 1.5)
    points(x + jit16[f16$period == p], v, pch = 21, bg = cl, col = "white", lwd = 1, cex = size16(f16[period == p, drivers]))
    segments(x - 0.25, b[3], x + 0.25, b[3], col = "white", lwd = 5)            # median drawn on top of the dots
    segments(x - 0.25, b[3], x + 0.25, b[3], col = cl, lwd = 3)
    r <- s16[period == p]
    text(x - 0.3, r$median, sprintf("median %.2f%%", r$median), adj = c(1, 0.5), cex = 9 / 16, col = fig_neutral[["text"]])
    mtext(sprintf("%s\n%d months\n%s of %s drivers\nstandard deviation %.3f points", fig_display[[p]], r$months,
                  format(r$teen_drivers, big.mark = ","), format(r$drivers, big.mark = ","), r$sd),
          side = 1, at = x, line = 0.2, padj = 1, cex = 10 / 16, col = fig_neutral[["text"]])
  }
  mtext(xlab16, side = 1, line = 3.9, cex = 12 / 16, col = fig_neutral[["text"]])
  mtext(ylab16, side = 2, line = 3.2, las = 0, cex = 12 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(title16, width = 62), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 3.8,
        cex = 15 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(subtitle16, width = 92), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 0.1,
        cex = 10 / 16, col = fig_neutral[["axis_text"]])
  mtext(paste(strwrap(sprintf("%s Rows: %s drivers aged 16-18 or 25-64 in 6:00-8:59 crashes on school-month weekdays, grouped into 54 school months (27 Before, 27 After). Box: middle half of the months, thick line = median; whiskers reach the furthest month within 1.5 box-lengths. Dot size: drivers in the month (1,251 to 3,910). Dots are spread sideways only so they do not overlap.",
                              source_note, format(nrow(m5), big.mark = ",")), width = 95), collapse = "\n"),
        side = 1, outer = TRUE, adj = 0, line = 0.4, padj = 1, cex = 10 / 16, col = fig_neutral[["axis_text"]])
}
files16 <- fig_save("fig16_monthly_spread", draw16, width = 6.5, height = 7.6)
cat("Saved", paste(files16, collapse = " and "), "\n")
