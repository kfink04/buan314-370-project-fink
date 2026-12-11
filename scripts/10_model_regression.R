# 10_model_regression.R
# Model (a): ordinary least squares regression of the morning teen share on the predictors
# Katie chose (documentation/model_plan.md), on the county-school-year table with the 19
# smallest counties pooled (data/processed/model_county_year.rds; Katie 2026-12-09):
#   baseline_share_year (the unit's before-period share, own school year left out),
#   size_group, bp_share_afternoon. Month is not a predictor: one row per school year.
# CLAUDE.md: ordinary least squares, all rows, no split, no weights, no automatic variable
# choice, no transformations. Rows with a missing value are left out by lm() and counted below.
# Writes:
#   output/tables/model_a_estimates.csv   coefficient table
#   output/tables/model_a_fit.csv         R-squared, RMSE, rows used and left out
#   output/tables/model_a_equation.txt    fitted equation with the estimated numbers
#   output/figures/model_a_pred_vs_actual.(pdf|png), model_a_residuals.(pdf|png)
# Prints no unit-year values; the figures show unlabelled points only.
# Run from the project folder: source("scripts/10_model_regression.R")

suppressPackageStartupMessages(library(data.table))
source("scripts/figure_style.R")
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)

d <- readRDS("data/processed/model_county_year.rds")
d[, size_group := factor(size_group, levels = c("Under 1", "1-10", "Over 10"))]   # "Under 1" is the reference

# ---- Rows used and left out -----------------------------------------------------------
vars <- c("teen_share_morning", "baseline_share_year", "size_group", "bp_share_afternoon")
miss <- rbindlist(lapply(vars, function(v) data.table(variable = v, missing = sum(is.na(d[[v]])))))
only <- d[, .(predictor_only = sum(!is.na(teen_share_morning) & is.na(baseline_share_year)))]
cc <- complete.cases(d[, ..vars])
cat(sprintf("County-school-year rows in the processed data: %s (%d units)\n", fmt(nrow(d)), uniqueN(d$unit)))
cat("Missing values by variable:\n"); print(miss)
cat(sprintf("Rows used: %s. Rows left out: %s (target missing %s; target present but baseline_share_year missing %s).\n",
            fmt(sum(cc)), fmt(sum(!cc)), fmt(sum(is.na(d$teen_share_morning))), fmt(only$predictor_only)))
cat(sprintf("Rows used by period: Before %s, After %s.\n", fmt(d[cc & period == "Before", .N]), fmt(d[cc & period == "After", .N])))

# ---- Fit ----------------------------------------------------------------------------------
fit <- lm(teen_share_morning ~ baseline_share_year + size_group + bp_share_afternoon, data = d)
stopifnot(nobs(fit) == sum(cc))
co <- summary(fit)$coefficients
est <- data.table(term = rownames(co), estimate = co[, 1], std_error = co[, 2], t_value = co[, 3], p_value = co[, 4])
fwrite(est[, lapply(.SD, function(x) if (is.numeric(x)) signif(x, 6) else x)], "output/tables/model_a_estimates.csv")
cat("\nEstimates:\n"); print(est[, .(term, estimate = round(estimate, 4), std_error = round(std_error, 4), t_value = round(t_value, 2), p_value = signif(p_value, 3))])

res  <- residuals(fit); pred <- fitted(fit); act <- pred + res
r2   <- summary(fit)$r.squared
rmse <- sqrt(mean(res^2))
fitstats <- data.table(rows_in_data = nrow(d), rows_used = nobs(fit), rows_left_out = nrow(d) - nobs(fit),
                       left_out_target_missing = sum(is.na(d$teen_share_morning)),
                       left_out_baseline_share_year_missing = only$predictor_only,
                       r_squared = round(r2, 4), adj_r_squared = round(summary(fit)$adj.r.squared, 4),
                       rmse_percentage_points = round(rmse, 3))
fwrite(fitstats, "output/tables/model_a_fit.csv")
cat("\nFit:\n"); print(fitstats)

# ---- Fitted equation ---------------------------------------------------------------------
b <- coef(fit)
nice <- c("(Intercept)" = "", baseline_share_year = "baseline_share_year", bp_share_afternoon = "bp_share_afternoon")
term_txt <- function(nm) {
  if (nm %in% names(nice)) return(nice[[nm]])
  if (startsWith(nm, "size_group")) return(sprintf("[size_group = %s]", sub("size_group", "", nm)))
  if (startsWith(nm, "month_f")) return(sprintf("[month = %s]", sub("month_f", "", nm)))
  nm }
pieces <- vapply(names(b)[-1], function(nm) sprintf("%s %.4f x %s", if (b[[nm]] < 0) "-" else "+", abs(b[[nm]]), term_txt(nm)), "")
eq <- c("Predicted teen_share_morning (percent) =",
        sprintf("  %.4f", b[["(Intercept)"]]),
        paste0("  ", pieces),
        "",
        "where [size_group = ...] is 1 when the row is in that category and 0 otherwise.",
        "Reference category (both indicators 0): size_group = Under 1 (the pooled 19 small counties).")
writeLines(eq, "output/tables/model_a_equation.txt")
cat("\n"); cat(eq, sep = "\n")


# ---- Codebook labels, labelled equation and one sentence per slope (Katie, 2026-12-09) ----------
cb <- readLines("documentation/codebook.md", warn = FALSE)
st <- grep("^## model_county_year", cb); en <- c(grep("^## ", cb), length(cb) + 1); en <- min(en[en > st]) - 1
rowsx <- grep("^\\| [0-9]+ \\|", cb[st:en], value = TRUE)
lab <- setNames(trimws(vapply(strsplit(rowsx, "|", fixed = TRUE), `[`, "", 4)), trimws(vapply(strsplit(rowsx, "|", fixed = TRUE), `[`, "", 3)))
unit_of <- c(baseline_share_year = "percentage point", bp_share_afternoon = "percentage point", bp_party_count = "party per crash")
term_lab <- function(nm) {
  if (startsWith(nm, "size_group")) return(sprintf("[%s = %s]", lab[["size_group"]], sub("size_group", "", nm)))
  lab[[nm]] }
eq_lab <- c(sprintf("Predicted %s (percent) =", lab[["teen_share_morning"]]), sprintf("  %.4f", b[["(Intercept)"]]),
            vapply(names(b)[-1], function(nm) sprintf("  %s %.4f x %s", if (b[[nm]] < 0) "-" else "+", abs(b[[nm]]), term_lab(nm)), ""),
            "", sprintf("[%s = ...] is 1 for a row in that group and 0 otherwise; reference group: Under 1 (the 19 smallest counties, pooled).", lab[["size_group"]]))
slope <- function(nm) {
  v <- b[[nm]]; dir <- if (v < 0) "lower" else "higher"
  if (startsWith(nm, "size_group"))
    return(sprintf("- %s %s: a county-school-year in this group has a predicted %s %.2f percentage points %s than one in the Under 1 group (the 19 smallest counties, pooled), holding the other predictors fixed.",
                   lab[["size_group"]], sub("size_group", "", nm), tolower(lab[["teen_share_morning"]]), abs(v), dir))
  sprintf("- %s: each 1 %s higher goes with a predicted %s %.2f percentage points %s, holding the other predictors fixed.",
          lab[[nm]], unit_of[[nm]], tolower(lab[["teen_share_morning"]]), abs(v), dir)
}
slopes <- c("Model (a): one sentence per slope (association, not cause).", vapply(names(b)[-1], slope, ""))
writeLines(c(eq_lab, "", slopes), "output/tables/model_a_equation_labelled.txt")
cat("\n"); cat(eq_lab, sep = "\n"); cat("\n"); cat(slopes, sep = "\n")

# ---- Figures -------------------------------------------------------------------------------
lab_y <- "Morning teen share (percent)"
cap <- sprintf("%s Rows: %s county-school-years (39 counties and the 19 smallest pooled, 6 school years; %s Before, %s After); %s left out for a missing value. Ordinary least squares, all rows, no split. R-squared %.3f; RMSE %.2f percentage points.",
               "Source: TIMS (UC Berkeley SafeTREC), SWITRS crash data, processed file data/processed/model_county_year.rds.",
               fmt(nobs(fit)), fmt(d[cc & period == "Before", .N]), fmt(d[cc & period == "After", .N]), fmt(nrow(d) - nobs(fit)), r2, rmse)
pt <- function(p) p / fig_pointsize
dot <- adjustcolor(fig_neutral[["axis_text"]], 0.5)

draw_pa <- function() {
  par(omi = c(0.95, 0.1, 1.05, 0.1), mai = c(0.75, 1.1, 0.1, 0.2), pty = "s")
  lim <- range(pretty(range(c(pred, act))))
  plot(NA, xlim = lim, ylim = lim, xlab = "", ylab = "", axes = FALSE)
  tk <- pretty(lim)
  abline(h = tk, v = tk, col = fig_neutral[["gridline"]], lwd = 1)
  axis(1, at = tk, labels = paste0(tk, "%"), lwd = 0)
  axis(2, at = tk, labels = paste0(tk, "%"), lwd = 0)
  points(pred, act, pch = 16, col = dot, cex = 0.9)
  abline(0, 1, col = fig_neutral[["reference_line"]], lwd = 1.5, lty = 2)
  text(lim[2] - 0.04 * diff(lim), lim[2] - 0.08 * diff(lim), "Predicted = actual", adj = c(1, 1), cex = pt(9), col = fig_neutral[["axis_text"]], srt = 45)
  mtext(paste0("Predicted ", tolower(lab_y)), side = 1, line = 2.3, cex = pt(12), col = fig_neutral[["text"]])
  mtext(paste0("Actual ", tolower(lab_y)), side = 2, line = 2.8, las = 0, cex = pt(12), col = fig_neutral[["text"]])
  mtext(paste(strwrap(sprintf("Model (a): predictions are typically off by %.1f percentage points, and the predictors explain %.0f%% of the variation across %s county-school-years", rmse, 100 * r2, fmt(nobs(fit))), 60), collapse = "\n"),
        side = 3, outer = TRUE, adj = 0, line = 0.6, padj = 0, cex = pt(14), col = fig_neutral[["text"]])
  mtext(paste(strwrap(cap, 110), collapse = "\n"), side = 1, outer = TRUE, adj = 0, line = 0.3, padj = 1, cex = pt(8), col = fig_neutral[["axis_text"]])
}
draw_res <- function() {
  par(omi = c(0.95, 0.1, 1.05, 0.1), mai = c(0.75, 1.1, 0.1, 0.2))
  xr <- range(pretty(range(pred))); yr <- range(pretty(range(res)))
  plot(NA, xlim = xr, ylim = yr, xlab = "", ylab = "", axes = FALSE)
  abline(h = pretty(yr), v = pretty(xr), col = fig_neutral[["gridline"]], lwd = 1)
  axis(1, at = pretty(xr), labels = paste0(pretty(xr), "%"), lwd = 0)
  axis(2, at = pretty(yr), labels = sub("-", "−", pretty(yr), fixed = TRUE), lwd = 0)
  abline(h = 0, col = fig_neutral[["reference_line"]], lwd = 1.5, lty = 2)
  points(pred, res, pch = 16, col = dot, cex = 0.9)
  mtext(paste0("Predicted ", tolower(lab_y)), side = 1, line = 2.3, cex = pt(12), col = fig_neutral[["text"]])
  mtext("Prediction error, actual − predicted\n(percentage points)", side = 2, line = 2.6, las = 0, cex = pt(12), col = fig_neutral[["text"]])
  mtext(paste(strwrap(sprintf("Model (a): errors show no trend across predicted values; %.0f%% fall within 3 percentage points, the largest is %+.1f", 100 * mean(abs(res) <= 3), res[which.max(abs(res))]), 60), collapse = "\n"),
        side = 3, outer = TRUE, adj = 0, line = 0.6, padj = 0, cex = pt(14), col = fig_neutral[["text"]])
  mtext(paste(strwrap(cap, 110), collapse = "\n"), side = 1, outer = TRUE, adj = 0, line = 0.3, padj = 1, cex = pt(8), col = fig_neutral[["axis_text"]])
}
fig_save("model_a_pred_vs_actual", draw_pa, width = 6.5, height = 7.5)
fig_save("model_a_residuals", draw_res, width = 6.5, height = 5.9)
saveRDS(list(fit = fit, data = d, used = cc), "output/check/model_a_fit.rds")   # for checks; not published (ignored by Git)
cat("\nSaved tables and figures.\n")

# Fit and known limits, added to the labelled equation file (committed; the CSV tables are not)
cat(c("", sprintf("Fit: R-squared %.3f; root mean squared error %.2f percentage points; %d rows used.", r2, rmse, nobs(fit)),
      sprintf("Known limits: %d rows left out for missing values (%d with no morning teen share, %d with no baseline). Predictions can fall outside 0-100%%: %d below 0, %d above 100.",
              nrow(d) - nobs(fit), sum(is.na(d$teen_share_morning)), only$predictor_only, sum(pred < 0), sum(pred > 100))),
    file = "output/tables/model_a_equation_labelled.txt", sep = "\n", append = TRUE)
