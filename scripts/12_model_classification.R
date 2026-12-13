# 12_model_classification.R
# Model (b): linear probability model (ordinary least squares on a 0/1 target), as Katie
# asked on 2026-12-09, on the county-school-year table (data/processed/model_county_year.rds):
# the 120 after-period rows (40 units: 39 counties + the 19 smallest pooled, 3 school years).
# Target: below = 1 if the unit's morning teen share in that after-period school year is below
# its before-period share (baseline_share_year), else 0 (ties 0). It is created here and
# checked against below_baseline_year in the processed file.
# Predictors (documentation/model_plan.md): baseline_share_year, size_group, bp_party_count,
# bp_share_afternoon. Month is not a predictor: one row per school year.
# CLAUDE.md: ordinary least squares, all rows, no split, no weights. Predicted probabilities are
# not trimmed, rounded or capped. A prediction of 0.5 or more counts as yes.
# Writes output/tables/model_b_estimates.csv, model_b_fit.csv, model_b_confusion.csv,
# model_b_equation.txt and output/figures/model_b_predicted_by_actual.(pdf|png).
# Run from the project folder: source("scripts/12_model_classification.R")

suppressPackageStartupMessages(library(data.table))
source("scripts/figure_style.R")
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)

cy <- readRDS("data/processed/model_county_year.rds")
d <- cy[period == "After"]
d[, below := as.integer(teen_share_morning < baseline_share_year)]      # 1 = below baseline (yes), 0 otherwise; ties 0
stopifnot(identical(d$below, d$below_baseline_year))
d[, size_group := factor(size_group, levels = c("Under 1", "1-10", "Over 10"))]   # "Under 1" (the pooled 19) is the reference
cat(sprintf("After-period rows: %d (%d units x 3 school years). Yes (below = 1): %d; no (below = 0): %d.\n",
            nrow(d), uniqueN(d$unit), sum(d$below == 1), sum(d$below == 0)))

vars <- c("below", "baseline_share_year", "size_group", "bp_party_count", "bp_share_afternoon")
cc <- complete.cases(d[, ..vars])
cat("Missing values by variable:\n"); print(rbindlist(lapply(vars, function(v) data.table(variable = v, missing = sum(is.na(d[[v]]))))))
cat(sprintf("Rows used: %d; left out for a missing value: %d.\n", sum(cc), sum(!cc)))

fit <- lm(below ~ baseline_share_year + size_group + bp_party_count + bp_share_afternoon, data = d)
co <- summary(fit)$coefficients
est <- data.table(term = rownames(co), estimate = co[, 1], std_error = co[, 2], t_value = co[, 3], p_value = co[, 4])
fwrite(est[, lapply(.SD, function(x) if (is.numeric(x)) signif(x, 6) else x)], "output/tables/model_b_estimates.csv")
cat("\nEstimates:\n"); print(est[, .(term, estimate = round(estimate, 4), std_error = round(std_error, 4), t_value = round(t_value, 2), p_value = signif(p_value, 3))])

b <- coef(fit)
tt <- function(nm) if (startsWith(nm, "size_group")) sprintf("[size_group = %s]", sub("size_group", "", nm)) else nm
eq <- c("Predicted probability that below = 1 =",
        sprintf("  %.4f", b[["(Intercept)"]]),
        vapply(names(b)[-1], function(nm) sprintf("  %s %.4f x %s", if (b[[nm]] < 0) "-" else "+", abs(b[[nm]]), tt(nm)), ""),
        "", "where [size_group = ...] is 1 when the row is in that category and 0 otherwise.",
        "Reference category (both indicators 0): size_group = Under 1 (the pooled 19 small counties).",
        "Predictions are not trimmed or capped, so they can fall below 0 or above 1.")
writeLines(eq, "output/tables/model_b_equation.txt"); cat("\n"); cat(eq, sep = "\n")


# ---- Codebook labels, labelled equation and one sentence per slope (Katie, 2026-12-09) ----------
cb <- readLines("documentation/codebook.md", warn = FALSE)
st <- grep("^## model_county_year", cb); en <- c(grep("^## ", cb), length(cb) + 1); en <- min(en[en > st]) - 1
rowsx <- grep("^\\| [0-9]+ \\|", cb[st:en], value = TRUE)
lab <- setNames(trimws(vapply(strsplit(rowsx, "|", fixed = TRUE), `[`, "", 4)), trimws(vapply(strsplit(rowsx, "|", fixed = TRUE), `[`, "", 3)))
unit_of <- c(baseline_share_year = "percentage point", bp_share_afternoon = "percentage point", bp_party_count = "party per crash")
term_lab <- function(nm) if (startsWith(nm, "size_group")) sprintf("[%s = %s]", lab[["size_group"]], sub("size_group", "", nm)) else lab[[nm]]
eq_lab <- c(sprintf("Predicted probability that %s = 1 =", lab[["below_baseline_year"]]), sprintf("  %.4f", b[["(Intercept)"]]),
            vapply(names(b)[-1], function(nm) sprintf("  %s %.4f x %s", if (b[[nm]] < 0) "-" else "+", abs(b[[nm]]), term_lab(nm)), ""),
            "", sprintf("[%s = ...] is 1 for a row in that group and 0 otherwise; reference group: Under 1 (the 19 smallest counties, pooled).", lab[["size_group"]]))
preds <- c("baseline_share_year", "size_group", "bp_party_count", "bp_share_afternoon")
slope <- function(nm) {
  v <- b[[nm]]; dir <- if (v < 0) "lower" else "higher"
  if (startsWith(nm, "size_group"))
    return(sprintf("- %s %s: a county-school-year in this group has a predicted probability of falling below baseline %.1f percentage points %s than one in the Under 1 group (the 19 smallest counties, pooled), holding the other predictors fixed.",
                   lab[["size_group"]], sub("size_group", "", nm), 100 * abs(v), dir))
  sprintf("- %s: each 1 %s higher goes with a predicted probability of falling below baseline %.1f percentage points %s (slope %.4f), holding the other predictors fixed.",
          lab[[nm]], unit_of[[nm]], 100 * abs(v), dir, v)
}
slopes <- c("Model (b): one sentence per slope, in percentage points of probability (association, not cause).", vapply(names(b)[-1], slope, ""))
rp <- range(d$bp_party_count)
slopes <- c(slopes, sprintf("Note: %s ranges only from %.2f to %.2f in these rows, so a 1-party difference is larger than any seen in the data; a 0.1 difference goes with %.1f percentage points.",
                            lab[["bp_party_count"]], rp[1], rp[2], 10 * abs(b[["bp_party_count"]])))
writeLines(c(eq_lab, "", slopes), "output/tables/model_b_equation_labelled.txt")
cat("\n"); cat(eq_lab, sep = "\n"); cat("\n"); cat(slopes, sep = "\n")

p <- fitted(fit); y <- d$below[cc]
pred_yes <- as.integer(p >= 0.5)
conf <- data.table(actual = c("yes (1)", "no (0)"),
                   predicted_yes = c(sum(pred_yes == 1 & y == 1), sum(pred_yes == 1 & y == 0)),
                   predicted_no  = c(sum(pred_yes == 0 & y == 1), sum(pred_yes == 0 & y == 0)))
fwrite(conf, "output/tables/model_b_confusion.csv")
acc <- mean(pred_yes == y); base <- max(mean(y), 1 - mean(y))
fitstats <- data.table(rows_used = nobs(fit), rows_left_out = sum(!cc), yes = sum(y), no = sum(1 - y),
                       r_squared = round(summary(fit)$r.squared, 4), adj_r_squared = round(summary(fit)$adj.r.squared, 4),
                       min_predicted = min(p), max_predicted = max(p),
                       n_below_0 = sum(p < 0), n_above_1 = sum(p > 1), share_outside_0_1 = mean(p < 0 | p > 1),
                       cutoff = 0.5, share_correct = acc, share_correct_always_majority = base,
                       majority_category = if (mean(y) >= 0.5) "yes (1)" else "no (0)",
                       share_yes = mean(y), mean_predicted = mean(p))
fwrite(fitstats, "output/tables/model_b_fit.csv")
cat("\nFit:\n"); print(t(fitstats))
cat("\nPredicted (cutoff 0.5) against actual:\n"); print(conf)

# ---- Figure: predicted probability for actual yes and actual no rows --------------------
pt <- function(q) q / fig_pointsize
set.seed(12); jit <- runif(length(p), -0.18, 0.18)
xg <- ifelse(y == 1, 2, 1)
cap <- sprintf("Source: TIMS (UC Berkeley SafeTREC), SWITRS crash data, processed file data/processed/model_county_year.rds. Rows: %d after-period county-school-years (39 counties and the 19 smallest pooled, 3 school years); %d actual yes, %d actual no. Linear probability model (ordinary least squares), all rows; predictions not trimmed or capped. Dashed line: cutoff 0.5; gray band: probabilities 0 to 1. Dots are spread sideways only so they do not overlap.",
               nobs(fit), sum(y), sum(1 - y))
draw <- function() {
  par(omi = c(1.15, 0.1, 0.85, 0.1), mai = c(0.9, 1.1, 0.1, 0.2))
  yr <- range(pretty(range(c(0, 1, p))))
  plot(NA, xlim = c(0.4, 2.6), ylim = yr, xlab = "", ylab = "", axes = FALSE)
  abline(h = pretty(yr), col = fig_neutral[["gridline"]], lwd = 1)
  rect(0.4, 0, 2.6, 1, col = adjustcolor(fig_neutral[["reference_band"]], 0.6), border = NA)
  axis(2, at = pretty(yr), lwd = 0)
  abline(h = 0.5, col = fig_neutral[["reference_line"]], lwd = 1.5, lty = 2)
  text(2.6, 0.5, "cutoff 0.5", adj = c(1, -0.4), cex = pt(9), col = fig_neutral[["axis_text"]])
  for (g in 1:2) {
    k <- xg == g
    points(g + jit[k], p[k], pch = 16, col = adjustcolor(fig_neutral[["axis_text"]], 0.55), cex = 0.9)
    segments(g - 0.25, mean(p[k]), g + 0.25, mean(p[k]), col = fig_neutral[["text"]], lwd = 3)
    text(g + 0.27, mean(p[k]), sprintf("mean %.2f", mean(p[k])), adj = c(0, 0.5), cex = pt(9), col = fig_neutral[["text"]])
  }
  mtext(sprintf(c("Actual no (0)\n%d rows", "Actual yes (1)\n%d rows"), c(sum(y == 0), sum(y == 1))), side = 1, at = 1:2, line = 0.4, padj = 1,
        cex = pt(11), col = fig_neutral[["text"]])
  mtext("Below baseline, actual (yes/no target)", side = 1, line = 3.2, cex = pt(12), col = fig_neutral[["text"]])
  mtext("Predicted probability of below baseline", side = 2, line = 2.8, las = 0, cex = pt(12), col = fig_neutral[["text"]])
  # Katie 2026-12-12: same title as the interactive page
  mtext(paste(strwrap(sprintf("Heavy overlap between groups leaves the model at %.1f%% accuracy\u2014barely beating the %.1f%% baseline of always guessing \u201cbelow\u201d", 100 * mean((p >= 0.5) == (y == 1)), 100 * max(mean(y), 1 - mean(y))), 68), collapse = "\n"),
        side = 3, outer = TRUE, adj = 0, line = 0.6, padj = 0, cex = pt(14), col = fig_neutral[["text"]])
  mtext(paste(strwrap(cap, 100), collapse = "\n"), side = 1, outer = TRUE, adj = 0, line = 0.3, padj = 1, cex = pt(10), col = fig_neutral[["axis_text"]])
}
fig_save("model_b_predicted_by_actual", draw, width = 6.5, height = 6.7)
saveRDS(list(fit = fit, data = d, used = cc), "output/check/model_b_fit.rds")   # for checks; not published (ignored by Git)
cat("\nSaved tables and figure.\n")

# Fit and known limits, added to the labelled equation file (committed; the CSV tables are not)
cat(c("", sprintf("Fit: R-squared %.3f; %d rows used (%d yes, %d no).", summary(fit)$r.squared, nobs(fit), sum(y), sum(1 - y)),
      sprintf("At a cutoff of 0.5: actual yes predicted yes %d, actual yes predicted no %d, actual no predicted yes %d, actual no predicted no %d. Share correct %.1f%%; always guessing the more common category (%s) %.1f%%.",
              conf$predicted_yes[1], conf$predicted_no[1], conf$predicted_yes[2], conf$predicted_no[2], 100 * acc, fitstats$majority_category, 100 * base),
      sprintf("Known limits: %d rows left out for missing values. Predicted probabilities from %.3f to %.3f; %d below 0 and %d above 1 (%.1f%% of rows), not trimmed or capped.",
              sum(!cc), min(p), max(p), sum(p < 0), sum(p > 1), 100 * mean(p < 0 | p > 1))),
    file = "output/tables/model_b_equation_labelled.txt", sep = "\n", append = TRUE)
