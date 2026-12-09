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

title5 <- paste("The morning teen share went from 4.22% to 4.13%, -0.09 percentage points",
                "(3,369 of 79,852 drivers before vs 2,455 of 59,451 after)")
ylab5 <- sprintf("%s\n(%s)", cb_label("teen_share_morning"), cb_units("teen_share_morning"))
xlab5 <- cb_label("period")
draw5 <- function() {
  par(oma = c(3.6, 0.4, 4.4, 0.4), mar = c(6.2, 5.2, 0.6, 0.8))
  fig_frame(xlim = c(0.4, 2.6), ylim = c(0, 5.6), yat = 0:5, xlabels = FALSE)
  mtext(ylab5, side = 2, line = 2.0, las = 0, cex = 13 / 16, col = fig_neutral[["text"]])
  cols <- fig_col("period", f5$period)
  rect(1:2 - 0.32, 0, 1:2 + 0.32, f5$teen_share_pct, col = cols, border = NA)
  text(1:2, f5$teen_share_pct, sprintf("%.2f%%", f5$teen_share_pct), pos = 3, col = fig_neutral[["text"]])
  mtext(c("Before\n(2016-17 to 2018-19)", "After\n(2022-23 to 2024-25)"), side = 1, at = 1:2, line = 1.6,
        col = fig_neutral[["text"]], cex = 14 / 16)
  mtext(sprintf("%s teen drivers\nof %s drivers", format(f5$teen_drivers, big.mark = ","), format(f5$drivers, big.mark = ",")),
        side = 1, at = 1:2, line = 3.7, cex = 12 / 16, col = fig_neutral[["axis_text"]])
  mtext(xlab5, side = 1, line = 5.4, col = fig_neutral[["text"]], cex = 14 / 16)
  mtext(paste(strwrap(title5, width = 58), collapse = "\n"), side = 3, outer = TRUE, adj = 0, line = 0.6,
        cex = 15 / 16, col = fig_neutral[["text"]])
  mtext(paste(strwrap(sprintf("%s Rows: %s drivers aged 16-18 or 25-64 in crashes at 6:00-8:59 on school-month weekdays, Before or After period.",
                              source_note, format(nrow(m5), big.mark = ",")), width = 92), collapse = "\n"),
        side = 1, outer = TRUE, adj = 0, line = 1.4, cex = 10 / 16, col = fig_neutral[["axis_text"]])
}
files5 <- fig_save("fig05_share_before_after", draw5, width = 6.5, height = 5.8)
cat("Saved", paste(files5, collapse = " and "), "\n")
