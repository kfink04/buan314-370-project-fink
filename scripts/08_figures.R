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
  fig_frame(xlim = c(0.4, 2.6), ylim = ylim, yat = seq(3, 5.5, 0.5), xlabels = FALSE)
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
