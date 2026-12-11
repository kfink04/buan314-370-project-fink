# 11_model_panel.R
# Model (a), panel version (Katie, 2026-12-09): ordinary least squares with unit fixed effects
# (one indicator per unit) on the 40 units of data/processed/model_county_year.rds: 39 counties
# and the 19 smallest pooled (Katie chose the pooled units over all 58 counties on 2026-12-09).
# Kept alongside the pooled model in scripts/10_model_regression.R.
# Predictors: baseline_share_year (the unit's before-period morning share, own school year left
# out), size_group, bp_share_afternoon, plus unit. size_group and bp_share_afternoon never change
# within a unit, so with unit indicators R cannot estimate them (NA).
# All rows, no split, no weights. Writes output/tables/model_a_panel_estimates.csv,
# model_a_panel_fit.csv, model_a_panel_equation.txt and two figures.
# Run from the project folder: source("scripts/11_model_panel.R")

suppressPackageStartupMessages(library(data.table))
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)

p <- readRDS("data/processed/model_county_year.rds")
p[, size_group := factor(size_group, levels = c("Under 1", "1-10", "Over 10"))]
p[, county := factor(unit)]                                       # unit as the panel identifier; reference: first alphabetically

vars <- c("teen_share_morning", "baseline_share_year", "size_group", "bp_share_afternoon", "county")
cc <- complete.cases(p[, ..vars])
miss <- rbindlist(lapply(vars, function(v) data.table(variable = v, missing = sum(is.na(p[[v]])))))
cat(sprintf("Unit-school-year rows: %s (%d units x 6 school years)\n", fmt(nrow(p)), uniqueN(p$unit)))
cat("Missing values by variable:\n"); print(miss)
cat(sprintf("Rows used: %s (Before %s, After %s); left out: %s (target missing %s; target present but baseline missing %s). Units in the fit: %d.\n",
            fmt(sum(cc)), fmt(p[cc & period == "Before", .N]), fmt(p[cc & period == "After", .N]), fmt(sum(!cc)),
            fmt(sum(is.na(p$teen_share_morning))), fmt(sum(!is.na(p$teen_share_morning) & is.na(p$baseline_share_year))),
            uniqueN(p[cc, county])))

fit <- lm(teen_share_morning ~ county + baseline_share_year + size_group + bp_share_afternoon, data = p)   # county first, so the county effects are estimated and the within-county-constant predictors are the ones R cannot estimate
b <- coef(fit)
dropped <- names(b)[is.na(b)]
cat("\nNot estimable (constant within unit, so absorbed by the unit indicators):", paste(dropped, collapse = ", "), "\n")
co <- summary(fit)$coefficients
est <- data.table(term = rownames(co), estimate = co[, 1], std_error = co[, 2], t_value = co[, 3], p_value = co[, 4])
est <- rbind(est, data.table(term = dropped, estimate = NA_real_, std_error = NA_real_, t_value = NA_real_, p_value = NA_real_))
fwrite(est[, lapply(.SD, function(x) if (is.numeric(x)) signif(x, 6) else x)], "output/tables/model_a_panel_estimates.csv")
cat("\nEstimates other than the unit indicators:\n")
print(est[!startsWith(term, "county"), .(term, estimate = round(estimate, 4), std_error = round(std_error, 4), t_value = round(t_value, 2), p_value = signif(p_value, 3))])
ce <- est[startsWith(term, "county")]
cat(sprintf("Unit indicators: %d estimated (reference unit: %s); range %.2f to %.2f.\n",
            nrow(ce), levels(droplevels(p[cc, county]))[1], min(ce$estimate, na.rm = TRUE), max(ce$estimate, na.rm = TRUE)))

res <- residuals(fit)
fitstats <- data.table(rows_in_data = nrow(p), rows_used = nobs(fit), rows_left_out = nrow(p) - nobs(fit),
                       units = uniqueN(p[cc, county]), r_squared = round(summary(fit)$r.squared, 4),
                       adj_r_squared = round(summary(fit)$adj.r.squared, 4), rmse_percentage_points = round(sqrt(mean(res^2)), 3),
                       not_estimable = paste(dropped, collapse = "; "))
fwrite(fitstats, "output/tables/model_a_panel_fit.csv")
cat("\nFit:\n"); print(fitstats)

ref <- levels(droplevels(p[cc, county]))[1]
eq <- c("Predicted teen_share_morning (percent) =",
        sprintf("  %.4f", b[["(Intercept)"]]),
        sprintf("  %s %.4f x baseline_share_year", if (b[["baseline_share_year"]] < 0) "-" else "+", abs(b[["baseline_share_year"]])),
        "  + [unit effect] (one number per unit, in model_a_panel_estimates.csv; 0 for the reference unit)",
        "",
        sprintf("Reference unit: %s. size_group and bp_share_afternoon are not in the equation: they never change within a unit, so the unit effects absorb them.", ref))
writeLines(eq, "output/tables/model_a_panel_equation.txt")
cat("\n"); cat(eq, sep = "\n")
saveRDS(list(fit = fit, data = p, used = cc), "output/check/model_a_panel_fit.rds")   # for checks; not published (ignored by Git)

# ---- Figures (same design as scripts/10_model_regression.R) -------------------------------
source("scripts/figure_style.R")
pred <- fitted(fit); act <- pred + res; r2 <- summary(fit)$r.squared; rmse <- sqrt(mean(res^2))
pt <- function(q) q / fig_pointsize
dot <- adjustcolor(fig_neutral[["axis_text"]], 0.5)
cap <- sprintf("Source: TIMS (UC Berkeley SafeTREC), SWITRS crash data, processed file data/processed/model_county_year.rds. Rows: %s county-school-years (39 counties and the 19 smallest pooled, 6 school years; %s Before, %s After); %d left out. Ordinary least squares with fixed effects for the 40 units (reference %s), all rows, no split. R-squared %.3f; RMSE %.2f percentage points.",
               fmt(nobs(fit)), fmt(p[cc & period == "Before", .N]), fmt(p[cc & period == "After", .N]), sum(!cc), levels(p$county)[1], r2, rmse)
draw_pa <- function() {
  par(omi = c(1.05, 0.1, 1.05, 0.1), mai = c(0.75, 1.1, 0.1, 0.2), pty = "s")
  lim <- range(pretty(range(c(0, pred, act)))); tk <- pretty(lim)
  plot(NA, xlim = lim, ylim = lim, xlab = "", ylab = "", axes = FALSE)
  abline(h = tk, v = tk, col = fig_neutral[["gridline"]], lwd = 1)
  axis(1, at = tk, labels = paste0(tk, "%"), lwd = 0); axis(2, at = tk, labels = paste0(tk, "%"), lwd = 0)
  points(pred, act, pch = 16, col = dot, cex = 0.9)
  abline(0, 1, col = fig_neutral[["reference_line"]], lwd = 1.5, lty = 2)
  text(lim[2] - 0.04 * diff(lim), lim[2] - 0.08 * diff(lim), "Predicted = actual", adj = c(1, 1), cex = pt(9), col = fig_neutral[["axis_text"]], srt = 45)
  mtext("Predicted morning teen share (percent)", side = 1, line = 2.3, cex = pt(12), col = fig_neutral[["text"]])
  mtext("Actual morning teen share (percent)", side = 2, line = 2.8, las = 0, cex = pt(12), col = fig_neutral[["text"]])
  mtext(paste(strwrap(sprintf("Model (a) with a separate level for each place: predictions are typically off by %.1f percentage points, and the model explains %.0f%% of the variation", rmse, 100 * r2), 60), collapse = "\n"),
        side = 3, outer = TRUE, adj = 0, line = 0.6, padj = 0, cex = pt(14), col = fig_neutral[["text"]])
  mtext(paste(strwrap(cap, 110), collapse = "\n"), side = 1, outer = TRUE, adj = 0, line = 0.3, padj = 1, cex = pt(8), col = fig_neutral[["axis_text"]])
}
draw_res <- function() {
  par(omi = c(1.05, 0.1, 1.05, 0.1), mai = c(0.75, 1.1, 0.1, 0.2))
  xr <- range(pretty(range(pred))); yr <- range(pretty(range(res)))
  plot(NA, xlim = xr, ylim = yr, xlab = "", ylab = "", axes = FALSE)
  abline(h = pretty(yr), v = pretty(xr), col = fig_neutral[["gridline"]], lwd = 1)
  axis(1, at = pretty(xr), labels = paste0(pretty(xr), "%"), lwd = 0)
  axis(2, at = pretty(yr), labels = sub("-", "−", pretty(yr), fixed = TRUE), lwd = 0)
  abline(h = 0, col = fig_neutral[["reference_line"]], lwd = 1.5, lty = 2)
  points(pred, res, pch = 16, col = dot, cex = 0.9)
  mtext("Predicted morning teen share (percent)", side = 1, line = 2.3, cex = pt(12), col = fig_neutral[["text"]])
  mtext("Prediction error, actual − predicted\n(percentage points)", side = 2, line = 2.6, las = 0, cex = pt(12), col = fig_neutral[["text"]])
  mtext(paste(strwrap(sprintf("Model (a) with unit effects: %.0f%% of errors fall within 3 percentage points, and none is larger than %.1f", 100 * mean(abs(res) <= 3), max(abs(res))), 60), collapse = "\n"),
        side = 3, outer = TRUE, adj = 0, line = 0.6, padj = 0, cex = pt(14), col = fig_neutral[["text"]])
  mtext(paste(strwrap(cap, 110), collapse = "\n"), side = 1, outer = TRUE, adj = 0, line = 0.3, padj = 1, cex = pt(8), col = fig_neutral[["axis_text"]])
}
fig_save("model_a_panel_pred_vs_actual", draw_pa, width = 6.5, height = 7.7)
fig_save("model_a_panel_residuals", draw_res, width = 6.5, height = 6.2)
cat("Saved figures.\n")
