# 14_interactive_figures.R
# Interactive versions of the report's interactive views (documentation/interactive_plan.md),
# made in R with plotly (Katie, 2026-12-09). Each is saved as an HTML page in output/interactive/:
#   heatmap_interactive.html   correlation heat map: hover for both labels, r and rows; buttons sort by a target
#   fig07_interactive.html     monthly morning teen share: hover for month, share and counts
#   fig15_interactive.html     county scatter: hover for name, shares, counts and change; drag to zoom
#   fig13_explorer.html        explorer: two controls (morning window, crash severity) change the hourly
#                              chart and a summary table
# Reads the tables written by scripts/06_explore.R and scripts/08_figures.R, and data/processed/drivers.rds
# for the explorer. Only aggregates are used: statewide months, statewide hour x period x severity cells,
# and county shares by period with small counties grouped (Figure 15's table).
# Needs the R packages plotly, htmlwidgets and jsonlite (install once: install.packages(c("plotly", "jsonlite"))).
# Run from the project folder after scripts 06 and 08: source("scripts/14_interactive_figures.R")

suppressPackageStartupMessages({ library(data.table); library(plotly); library(htmlwidgets) })
source("scripts/figure_style.R")
dir.create("output/interactive", showWarnings = FALSE, recursive = TRUE)
col <- fig_colors$period
src <- "Source: TIMS (UC Berkeley SafeTREC), SWITRS crash data."
save_page <- function(w, file, title) {
  ff <- "Helvetica, Arial, sans-serif"   # Katie 2026-12-10: same font as the static figures
  w <- plotly::layout(w, font = list(family = ff), hoverlabel = list(font = list(family = ff)))
  w <- htmlwidgets::prependContent(w, htmltools::tags$style("body{font-family:Helvetica,Arial,sans-serif;color:#222}"))
  ok <- tryCatch({ htmlwidgets::saveWidget(w, file, selfcontained = TRUE, title = title); TRUE }, error = function(e) FALSE)
  if (!ok) htmlwidgets::saveWidget(w, file, selfcontained = FALSE, libdir = "lib", title = title)  # no pandoc: page + lib folder
  unlink(sub("\\.html$", "_files", file), recursive = TRUE)
  cat("Saved", file, "\n")
}
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)

# ---- 1. Correlation heat map: hover + sort by a target --------------------------------------
R <- fread("output/tables/correlation_matrix.csv"); N <- fread("output/tables/correlation_matrix_rows.csv")
labs <- R$Variable; Rm <- as.matrix(R[, -1]); Nm <- as.matrix(N[, -1]); dimnames(Rm) <- dimnames(Nm) <- list(labs, labs)
hover <- function(o) outer(o, o, function(i, j) sprintf("%s<br>%s<br>r = %s<br>%s county-months", labs[i], labs[j],
                                                       ifelse(is.na(Rm[cbind(i, j)]), "NA (not defined)", sprintf("%.2f", Rm[cbind(i, j)])), fmt(Nm[cbind(i, j)])))
ord0 <- seq_along(labs)
ordt <- function(t) { k <- which(labs == t); c(k, setdiff(order(-abs(Rm[k, ]), na.last = TRUE), k)) }
o1 <- ordt(labs[1]); o2 <- ordt(labs[2])
mk <- function(o) list(z = list(Rm[rev(o), o]), x = list(labs[o]), y = list(rev(labs[o])), text = list(hover(o)[rev(seq_along(o)), ]))
hm <- plot_ly(x = labs, y = rev(labs), z = Rm[rev(ord0), ord0], text = hover(ord0)[rev(ord0), ], type = "heatmap", hoverinfo = "text",
              colorscale = list(c(0, "#257de0"), c(0.5, "#efefef"), c(1, "#ec4647")), zmin = -1, zmax = 1,
              colorbar = list(title = "r")) |>
  layout(title = list(text = paste0("Few variables move with the two targets: only ", sum(abs(Rm[1, -1]) >= 0.2, na.rm = TRUE), " of ", ncol(Rm) - 1, " reach a correlation of 0.2 or more<br>with the morning teen share, and ", sum(abs(Rm[2, -2]) >= 0.2, na.rm = TRUE), " with below baseline<br><sup>Hover for values; sort with the buttons</sup>"), x = 0, font = list(size = 15)),
         xaxis = list(tickangle = -60, tickfont = list(size = 9), title = ""), yaxis = list(tickfont = list(size = 9), title = ""),
         margin = list(l = 230, b = 230, t = 150),   # Katie 2026-12-10: room for the caption
         updatemenus = list(list(type = "buttons", direction = "right", x = 0, y = 1.01, xanchor = "left", yanchor = "bottom", buttons = list(
           list(label = "Original order", method = "restyle", args = list(mk(ord0))),
           list(label = paste("Sort by", labs[1]), method = "restyle", args = list(mk(o1))),
           list(label = paste("Sort by", labs[2]), method = "restyle", args = list(mk(o2)))))),
         annotations = list(list(text = paste(src, "Processed file data/processed/county_month.rds; 3,132 county-months, each pair uses rows where both values are present."),
                                 xref = "paper", yref = "paper", x = 0, y = 0, yanchor = "top", yshift = -190, showarrow = FALSE, xanchor = "left", font = list(size = 10, color = "#555"))))
save_page(hm, "output/interactive/heatmap_interactive.html", "Correlation heat map")

# ---- 2. Figure 7: monthly morning teen share with hover ---------------------------------------
f7 <- fread("output/tables/fig07_monthly_shares_data.csv")
f7[, date := as.IDate(sprintf("%d-%02d-15", ifelse(month >= 9, as.integer(substr(school_year, 1, 4)), as.integer(substr(school_year, 1, 4)) + 1L), month))]
mb <- f7[period == "Before", mean(teen_share_pct)]; sb <- f7[period == "Before", sd(teen_share_pct)]
f7[, tip := sprintf("%s %s (school year %s)<br>Morning teen share %.2f%%<br>%s of %s drivers<br>%s the before-period mean",
                    month.abb[month], format(date, "%Y"), school_year, teen_share_pct, fmt(teen_drivers), fmt(drivers),
                    ifelse(teen_share_pct < mb, "Below", "At or above"))]
p7 <- plot_ly()
for (pp in c("Before", "After")) {
  x <- f7[period == pp][order(date)]
  p7 <- add_trace(p7, data = x, x = ~date, y = ~teen_share_pct, type = "scatter", mode = "lines+markers", name = pp,
                  line = list(color = col[[pp]], width = 1.5), marker = list(color = col[[pp]], size = 7), text = ~tip, hoverinfo = "text")
}
p7 <- layout(p7, title = list(text = paste0("Only ", sum(f7[period == "After", teen_share_pct] < mb), " of ", sum(f7$period == "After"), " after-law months fell below the before-law mean<br><sup>Hover for each month</sup>"), x = 0, font = list(size = 15)),
             yaxis = list(title = "Morning teen share (percent)", ticksuffix = "%"), xaxis = list(title = "School month (Sep 2016 – May 2025; 2019-20 to 2021-22 not in the study)"), margin = list(t = 80, b = 120),
             shapes = list(list(type = "rect", xref = "paper", x0 = 0, x1 = 1, y0 = mb - sb, y1 = mb + sb, fillcolor = "#efefef", line = list(width = 0), layer = "below"),
                           list(type = "line", xref = "paper", x0 = 0, x1 = 1, y0 = mb, y1 = mb, line = list(color = "#8a8a8a", dash = "dash")),
                           list(type = "line", x0 = as.IDate("2022-07-01"), x1 = as.IDate("2022-07-01"), yref = "paper", y0 = 0, y1 = 1, line = list(color = "#8a8a8a"))),
             annotations = list(list(x = as.IDate("2022-07-01"), y = 1, yref = "paper", text = "SB 328 in effect, July 1, 2022", showarrow = FALSE, xanchor = "left", font = list(size = 10)),
                                list(text = sprintf("%s Gray band: before-period mean %.2f%% plus or minus 1 SD (%.2f). Rows: %s drivers aged 16-18 or 25-64 in 6:00-8:59 crashes on school-month weekdays.",
                                                    src, mb, sb, fmt(sum(f7$drivers))), xref = "paper", yref = "paper", x = 0, y = -0.13, yanchor = "top", showarrow = FALSE, xanchor = "left", font = list(size = 10, color = "#555"))))
save_page(p7, "output/interactive/fig07_interactive.html", "Figure 7: monthly morning teen share")

# ---- 3. Figure 15: county scatter with hover and zoom -------------------------------------------
f15 <- fread("output/tables/fig15_county_scatter_data.csv")
stopifnot(min(f15$teen_Before, f15$teen_After) >= 5)                                   # privacy: no cell under 5
f15[, tip := sprintf("<b>%s</b><br>Before %.2f%% (%s of %s)<br>After %.2f%% (%s of %s)<br>Change %+.2f points",
                     group, share_Before, fmt(teen_Before), fmt(drivers_Before), share_After, fmt(teen_After), fmt(drivers_After), change_pp)]
lim <- c(0, ceiling(max(f15$share_Before, f15$share_After)) + 1)
p15 <- plot_ly(f15, x = ~share_Before, y = ~share_After, type = "scatter", mode = "markers", text = ~tip, hoverinfo = "text",
               # Katie 2026-12-10: dot diameter 8-55 px, area growing with drivers (as in the static Figure 15);
               # set directly because plotly's size mapping drew them at only about 3-7 px
               marker = list(size = 8 + 47 * sqrt(f15$drivers / max(f15$drivers)), sizemode = "diameter",
                             color = "rgba(85,85,85,0.75)", line = list(color = "white", width = 1)),
               showlegend = FALSE) |>
  add_lines(x = lim, y = lim, inherit = FALSE, line = list(color = "#8a8a8a", dash = "dash"), hoverinfo = "none", showlegend = FALSE) |>
  layout(title = list(text = paste0(sum(f15$change_pp < 0), " of ", nrow(f15), " counties or county groups fell,<br>but the largest sat close to no change (Los Angeles ", sprintf("%.2f%% to %.2f%%", f15[group == "Los Angeles", share_Before], f15[group == "Los Angeles", share_After]), ")<br><sup>Hover for a county; drag to zoom, double-click to reset</sup>"), x = 0, font = list(size = 15)),
         xaxis = list(title = "Before-period morning teen share (percent)", range = lim, ticksuffix = "%"),
         yaxis = list(title = "After-period morning teen share (percent)", range = lim, ticksuffix = "%", scaleanchor = "x"), margin = list(t = 110, b = 150),   # Katie 2026-12-10: room for the caption
         annotations = list(list(text = paste0(src, " Rows: ", fmt(sum(f15$drivers)), " drivers aged 16-18 or 25-64 in 6:00-8:59 crashes on school-month weekdays,<br>in ", nrow(f15), " counties or county groups. Dashed line: no change; below it the share fell. Dot size: drivers aged 16-18 or 25-64, both periods.<br>Counties with fewer than 5 teen drivers in a period are grouped."),
                                 xref = "paper", yref = "paper", x = 0, y = 0, yanchor = "top", yshift = -60, align = "left", showarrow = FALSE, xanchor = "left", font = list(size = 10, color = "#555"))))
save_page(p15, "output/interactive/fig15_interactive.html", "Figure 15: county shares")

# ---- 4. Explorer (built on Figure 13): morning window x crash severity -----------------------
dr <- readRDS("data/processed/drivers.rds")
m <- dr[school_month == TRUE & period %in% c("Before", "After") & age_group %in% c("16-18", "25-64") & hour %in% 5:10]
m[, sev := fifelse(severity %in% c("Fatal injury", "Suspected serious injury or severe injury"), "fs", "other")]
cells <- m[, .(teen = sum(teen), n = .N), by = .(period = as.character(period), hour, sev)]
stopifnot(nrow(cells) == 24, min(cells$teen) >= 5)                                      # privacy: no cell under 5
days <- data.table(d = seq(as.IDate("2016-07-01"), as.IDate("2025-06-30"), by = 1))
days <- days[wday(d) %in% 2:6 & month(d) %in% c(9:12, 1:5) & !(month(d) == 12L & mday(d) >= 18L)]
days[, sy := fifelse(month(d) >= 7L, year(d), year(d) - 1L)]
ndays <- list(Before = days[sy %in% 2016:2018, .N], After = days[sy %in% 2022:2024, .N])
stopifnot(ndays$Before == 555)
# start view: all injury crashes, window 6:00-8:59
start_share <- cells[hour %in% 6:8, .(s = 100 * sum(teen) / sum(n)), by = period][, setNames(s, period)]
start <- cells[, .(teen = sum(teen), n = sum(n)), by = .(period, hour)][, share := 100 * teen / n]
p13 <- plot_ly()
for (pp in c("Before", "After")) {
  x <- start[period == pp][order(hour)]
  p13 <- add_trace(p13, x = x$hour, y = x$share, type = "scatter", mode = "lines+markers", name = pp,
                   line = list(color = col[[pp]], width = 2.5), marker = list(color = col[[pp]], size = 8),
                   hovertemplate = paste0(pp, " %{x} a.m.<br>Teen share %{y:.2f}%<extra></extra>"))
}
p13 <- layout(p13, title = list(text = paste0("At 6:00-8:59 a.m. in all injury crashes the morning teen share went from ", sprintf("%.2f%% to %.2f%%", start_share[["Before"]], start_share[["After"]]), ";<br>choose another window or severity to see whether that holds"), x = 0, font = list(size = 15)),
              xaxis = list(title = "Crash hour (each point covers the whole hour, e.g. 7 a.m. = 7:00-7:59)", tickvals = 5:10, ticktext = paste0(5:10, " a.m.")),   # Katie 2026-12-10: match static Figure 13
              yaxis = list(title = "Morning teen share (percent)", ticksuffix = "%", rangemode = "tozero"),
              shapes = list(list(type = "rect", x0 = 5.5, x1 = 8.5, yref = "paper", y0 = 0, y1 = 1, fillcolor = "#efefef", line = list(width = 0), layer = "below")),
              margin = list(t = 100))
p13 <- htmlwidgets::prependContent(p13, htmltools::HTML(
  '<div style="margin:6px 0 10px 0;font-size:14px">
     <label>Morning window: <select id="win">
       <option value="5">5:00-7:59</option><option value="6" selected>6:00-8:59 (project definition)</option>
       <option value="7">7:00-9:59</option><option value="8">8:00-10:59</option></select></label>
     &nbsp;&nbsp;
     <label>Crash severity: <select id="sev">
       <option value="all" selected>All injury crashes</option><option value="fs">Fatal or severe injury (codes 1-2)</option>
       <option value="other">Other injury (codes 3-4)</option></select></label>
   </div>'))
p13 <- htmlwidgets::appendContent(p13, htmltools::HTML(paste0(
  '<div id="summary" style="font-size:14px;margin-top:8px"></div>',
  '<p style="font-size:11px;color:#555">', src, ' Rows: ', fmt(nrow(m)), ' drivers aged 16-18 or 25-64 in crashes at 5:00-10:59 on school-month weekdays, Before (2016-17 to 2018-19, ',
  ndays$Before, ' school days) or After (2022-23 to 2024-25, ', ndays$After, ' school days). Statewide totals only. Association, not cause.</p>')))
js <- sprintf('function(el, x) {
  var cells = %s, days = %s;
  function pick(sev) {
    var out = {Before:{}, After:{}};
    cells.forEach(function(c){ if (sev === "all" || c.sev === sev) {
      var o = out[c.period][c.hour] || {teen:0, n:0}; o.teen += c.teen; o.n += c.n; out[c.period][c.hour] = o; } });
    return out; }
  function f(x, d) { return x.toFixed(d).replace(/\\B(?=(\\d{3})+(?!\\d))/g, ","); }
  function update() {
    var w = +document.getElementById("win").value, sev = document.getElementById("sev").value, t = pick(sev);
    var hours = [5,6,7,8,9,10], ys = ["Before","After"].map(function(p){ return hours.map(function(h){ return 100 * t[p][h].teen / t[p][h].n; }); });
    Plotly.restyle(el, {y: ys}, [0, 1]);
    Plotly.relayout(el, {"shapes[0].x0": w - 0.5, "shapes[0].x1": w + 2.5});
    var s = {};
    ["Before","After"].forEach(function(p){ var a = {teen:0, n:0};
      for (var h = w; h <= w + 2; h++) { a.teen += t[p][h].teen; a.n += t[p][h].n; }
      a.share = 100 * a.teen / a.n; a.perday = a.teen / days[p]; s[p] = a; });
    var ch = s.After.share - s.Before.share;
    document.getElementById("summary").innerHTML =
      "<table style=\\"border-collapse:collapse\\"><tr style=\\"border-bottom:1px solid #ccc\\"><th style=\\"text-align:left;padding:3px 10px\\"></th><th style=\\"padding:3px 10px\\">Before</th><th style=\\"padding:3px 10px\\">After</th></tr>" +
      "<tr><td style=\\"padding:3px 10px\\">Teen drivers / all drivers</td><td style=\\"padding:3px 10px\\">" + f(s.Before.teen,0) + " / " + f(s.Before.n,0) + "</td><td style=\\"padding:3px 10px\\">" + f(s.After.teen,0) + " / " + f(s.After.n,0) + "</td></tr>" +
      "<tr><td style=\\"padding:3px 10px\\">Morning teen share</td><td style=\\"padding:3px 10px\\">" + s.Before.share.toFixed(2) + "%%</td><td style=\\"padding:3px 10px\\">" + s.After.share.toFixed(2) + "%%</td></tr>" +
      "<tr><td style=\\"padding:3px 10px\\">Teen drivers per school day</td><td style=\\"padding:3px 10px\\">" + s.Before.perday.toFixed(2) + "</td><td style=\\"padding:3px 10px\\">" + s.After.perday.toFixed(2) + "</td></tr>" +
      "<tr style=\\"border-top:1px solid #ccc\\"><td style=\\"padding:3px 10px\\"><b>Change in share</b></td><td colspan=\\"2\\" style=\\"padding:3px 10px\\"><b>" + (ch >= 0 ? "+" : "\\u2212") + Math.abs(ch).toFixed(2) + " percentage points</b></td></tr></table>";
  }
  document.getElementById("win").addEventListener("change", update);
  document.getElementById("sev").addEventListener("change", update);
  update();
}', jsonlite::toJSON(cells), jsonlite::toJSON(ndays, auto_unbox = TRUE))
p13 <- htmlwidgets::onRender(p13, js)
save_page(p13, "output/interactive/fig13_explorer.html", "Explorer: morning window and crash severity")
cat(sprintf("Explorer start values (all injury crashes, 6:00-8:59): Before %.2f%%, After %.2f%%.\n",
            cells[hour %in% 6:8 & period == "Before", 100 * sum(teen) / sum(n)], cells[hour %in% 6:8 & period == "After", 100 * sum(teen) / sum(n)]))
