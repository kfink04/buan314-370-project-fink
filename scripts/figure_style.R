# figure_style.R
# The project's figure style. Every figure script loads it first:
#     source("scripts/figure_style.R")
# It defines one fixed color per category, the neutral colors, the page and text
# sizes, and helpers that draw every figure the same way (base R graphics, so no
# extra packages are needed). scripts/07_figure_style_sample.R writes the same
# colors to output/style/ for the HTML report (palette.css, palette.json) and the
# LaTeX report (palette.tex), and draws a sample figure.
#
# Rules
# - A category keeps its color in every figure and in both reports.
# - Each figure colors by ONE variable. Some categories of different variables are
#   too close for readers with color-vision deficiency (e.g. Before vs 16-18, After vs
#   Other injury), so fig_palette() refuses to mix variables. Show a second variable
#   by grouping, panels or labels instead.
# - Every colored mark also gets a text label or legend: three colors (After, 25-64,
#   Fatal or severe injury) are below 3:1 contrast on white, so color is never the
#   only way to tell categories apart.
# Colors come from the dataviz skill's validated categorical palette; each variable's
# pair was checked for color-vision deficiency (see 07_figure_style_sample.R).

# ---- colors ----------------------------------------------------------------------
fig_colors <- list(
  period         = c("Before" = "#257de0",                 # blue
                     "After"  = "#f47230"),                # orange
  age_group      = c("16-18"  = "#6a4ce2",                 # violet
                     "25-64"  = "#00b894"),                # aqua
  severity_group = c("Fatal or severe injury" = "#ee7fac", # magenta
                     "Other injury"           = "#008a17") # green
)
# How each category is written in figures and reports (plain hyphens: the PNG device cannot draw an en dash)
fig_display <- c("Before" = "Before (2016-17 to 2018-19)", "After" = "After (2022-23 to 2024-25)",
                 "16-18" = "Aged 16-18", "25-64" = "Aged 25-64",
                 "Fatal or severe injury" = "Fatal or severe injury", "Other injury" = "Other injury")
fig_neutral <- c(background = "#ffffff", text = "#222222", axis_text = "#444444",
                 gridline = "#e6e6e6", reference_band = "#efefef", reference_line = "#8a8a8a")

# Color for one category of one variable; stops on anything unknown
fig_col <- function(variable, category) {
  if (!variable %in% names(fig_colors)) stop("No colors defined for variable '", variable, "'.")
  x <- fig_colors[[variable]][as.character(category)]
  if (anyNA(x)) stop("No color for category '", paste(category[is.na(x)], collapse = "', '"), "' of ", variable, ".")
  unname(x)
}
# All colors of the variable a figure is colored by (only one variable per figure)
fig_palette <- function(variable) {
  if (length(variable) != 1) stop("Color each figure by one variable only (see the rules at the top of figure_style.R).")
  fig_colors[[variable]]
}

# ---- sizes: 16:9 slide, text readable on a projector -----------------------------
fig_width  <- 10      # inches
fig_height <- 5.625   # inches (16:9)
fig_res    <- 200     # PNG pixels per inch
fig_pointsize <- 16   # base text size in points; axis text 14 pt, titles 20 pt

# Open, draw and save one figure as PDF (for LaTeX) and PNG (for slides).
# draw is a function with no arguments that draws the figure using the helpers below.
fig_save <- function(name, draw, width = fig_width, height = fig_height, dir = "output/figures") {
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  # cairo devices embed the fonts and draw Unicode characters such as the minus sign
  if (capabilities("cairo")) cairo_pdf(file.path(dir, paste0(name, ".pdf")), width = width, height = height, pointsize = fig_pointsize)
  else pdf(file.path(dir, paste0(name, ".pdf")), width = width, height = height, pointsize = fig_pointsize)
  fig_par(); draw(); dev.off()
  png(file.path(dir, paste0(name, ".png")), width = width * fig_res, height = height * fig_res,
      res = fig_res, pointsize = fig_pointsize, bg = fig_neutral[["background"]],
      type = if (capabilities("cairo")) "cairo" else getOption("bitmapType"))
  fig_par(); draw(); dev.off()
  invisible(file.path(dir, paste0(name, c(".pdf", ".png"))))
}

# Plot settings shared by all figures
fig_par <- function() {
  par(bg = fig_neutral[["background"]], family = "sans", fg = fig_neutral[["axis_text"]],
      col.axis = fig_neutral[["axis_text"]], col.lab = fig_neutral[["text"]], col.main = fig_neutral[["text"]],
      cex.axis = 14 / 16, cex.lab = 1, cex.main = 20 / 16, font.main = 1,
      mar = c(4, 5, 3.5, 1.5), mgp = c(2.6, 0.6, 0), las = 1, tcl = 0, bty = "n", xaxs = "r", yaxs = "r")
}
# Empty plot with light horizontal gridlines (and vertical ones if asked) and plain axes
fig_frame <- function(xlim, ylim, xlab = "", ylab = "", main = "", xgrid = FALSE, yat = NULL, xat = NULL, xlabels = TRUE, ylabels = TRUE) {
  plot(NA, xlim = xlim, ylim = ylim, xlab = xlab, ylab = ylab, main = "", axes = FALSE)
  if (nzchar(main)) title(main = main, adj = 0, line = 1.6)
  yat <- if (is.null(yat)) axTicks(2) else yat
  abline(h = yat, col = fig_neutral[["gridline"]], lwd = 1)
  if (xgrid) abline(v = if (is.null(xat)) axTicks(1) else xat, col = fig_neutral[["gridline"]], lwd = 1)
  axis(2, at = yat, labels = ylabels, lwd = 0)   # ylabels: TRUE = plain numbers, or a character vector (e.g. "4.5%")
  if (!identical(xlabels, FALSE)) axis(1, at = if (is.null(xat)) axTicks(1) else xat, labels = xlabels, lwd = 0)
}
# Legend in the project style: no box, display names, colored squares
fig_legend <- function(variable, categories = names(fig_colors[[variable]]), x = "topright", ...) {
  legend(x, legend = fig_display[categories], fill = fig_col(variable, categories), border = NA,
         bty = "n", text.col = fig_neutral[["text"]], ...)
}
# A short note under the figure (source, counts)
fig_note <- function(text) mtext(text, side = 1, line = 2.9, adj = 0, cex = 12 / 16, col = fig_neutral[["axis_text"]])
