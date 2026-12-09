# 05_validate.R
# Validation of the processed data. It only checks: it reads files and changes nothing.
#
# Tests
#   1. The identifier of each processed file is unique.
#   2. The row count of each file equals the expected N (from the cleaning plan's step 21
#      and the wrangling log): drivers 2,099,850; county_month 3,132; county 58.
#   3. Every numeric variable lies inside its codebook range.
#   4. Every categorical variable takes only its codebook values.
#   5. The row accounting in the wrangling log adds up and matches the files.
#
# The codebook's stated values and ranges are read from documentation/codebook_rules.csv,
# the machine-readable copy written with documentation/codebook.md by scripts/04_make_codebook.R.
# Variables whose codebook entry states no values or range (free text, IDs, deprecated
# columns) cannot be tested and are listed as "not tested".
#
# All tests run; then, if any failed, the script stops with a message naming each failure.
# Run from the project folder: source("scripts/05_validate.R")

suppressPackageStartupMessages(library(data.table))
proc <- list(drivers = readRDS("data/processed/drivers.rds"),
             county_month = readRDS("data/processed/county_month.rds"),
             county = readRDS("data/processed/county.rds"),
             model_variables = readRDS("data/processed/model_variables.rds"),
             model_county_year = readRDS("data/processed/model_county_year.rds"))
rules <- fread("documentation/codebook_rules.csv", colClasses = "character", na.strings = NULL)
N_expected <- c(drivers = 2099850, county_month = 3132, county = 58, model_variables = 3132, model_county_year = 240)
keys <- list(drivers = c("crash_id", "party_id"), county_month = c("county", "school_year", "month"), county = "county",
             model_variables = c("county", "school_year", "month"), model_county_year = c("unit", "school_year"))

results <- data.table(test = character(), result = character(), detail = character())
add <- function(test, ok, detail = "") results <<- rbind(results, data.table(test = test, result = if (ok) "PASS" else "FAIL", detail = detail))
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)
present <- function(x) if (is.character(x)) !is.na(x) & x != "" else !is.na(x)   # missing values are not tested
show_bad <- function(v) { tb <- sort(table(v), decreasing = TRUE); k <- min(5, length(tb))
  paste(sprintf("%s (%s)", names(tb)[1:k], fmt(as.integer(tb[1:k]))), collapse = "; ") }

# ---- 1-2. Identifier and row counts ---------------------------------------------------
for (f in names(proc)) {
  d <- proc[[f]]
  ndup <- sum(duplicated(d, by = keys[[f]]))
  add(sprintf("%s: identifier (%s) unique", f, paste(keys[[f]], collapse = " + ")), ndup == 0,
      if (ndup == 0) "0 duplicates" else sprintf("%s duplicated rows", fmt(ndup)))
  add(sprintf("%s: row count = %s", f, fmt(N_expected[[f]])), nrow(d) == N_expected[[f]], sprintf("%s rows", fmt(nrow(d))))
}

# ---- 3-4. Codebook ranges and values ---------------------------------------------------
for (i in seq_len(nrow(rules))) {
  r <- rules[i]; x <- proc[[r$file]][[r$variable]]
  if (is.null(x)) { add(sprintf("%s$%s: in codebook", r$file, r$variable), FALSE, "column not found in the processed file"); next }
  y <- x[present(x)]
  if (r$kind == "range") {
    lo <- as.numeric(r$min); hi <- as.numeric(r$max)
    extra <- if (nzchar(r$extra)) as.numeric(strsplit(r$extra, ";")[[1]]) else numeric(0)
    n <- suppressWarnings(as.numeric(as.character(y)))
    bad <- as.character(y)[is.na(n) | !((n >= lo & n <= hi) | n %in% extra)]
    rng <- sprintf("%s to %s%s", r$min, if (is.infinite(hi)) "no upper limit" else r$max,
                   if (length(extra)) paste0(" or ", paste(extra, collapse = "/")) else "")
    add(sprintf("%s$%s: numeric, inside codebook range (%s)", r$file, r$variable, rng), length(bad) == 0,
        if (!length(bad)) sprintf("%s values checked", fmt(length(y))) else sprintf("%s values outside: %s", fmt(length(bad)), show_bad(bad)))
  } else if (r$kind == "values") {
    allowed <- strsplit(r$allowed, "|", fixed = TRUE)[[1]]
    bad <- as.character(y)[!as.character(y) %in% allowed]
    add(sprintf("%s$%s: categorical, only codebook values", r$file, r$variable), length(bad) == 0,
        if (!length(bad)) sprintf("%s values checked", fmt(length(y))) else sprintf("%s values outside: %s", fmt(length(bad)), show_bad(bad)))
  } else if (r$kind == "count") {
    k <- uniqueN(y)
    add(sprintf("%s$%s: categorical, %s distinct counties as stated", r$file, r$variable, r$allowed), k == as.integer(r$allowed),
        sprintf("%d distinct", k))
  }
}
not_tested <- rules[kind == "none", paste(file, variable, sep = "$")]

# ---- 5. Row accounting in the wrangling log -------------------------------------------
wl <- readLines("documentation/wrangling_log.md", warn = FALSE)
start <- max(grep("^### Run of scripts/03_clean_data.R", wl))
heads <- grep("^### Run of ", wl); stop_at <- c(heads[heads > start], length(wl) + 1)[1] - 1   # this run's block only
tab <- grep("^\\| [0-9]+ \\|", wl[start:stop_at], value = TRUE)
num <- function(s) as.numeric(gsub(",", "", trimws(s)))
lg <- rbindlist(lapply(strsplit(tab, " | ", fixed = TRUE), function(p)
  data.table(step = as.integer(sub("^\\| ", "", p[1])), before = num(p[length(p) - 2]), after = num(p[length(p) - 1]))))
drv_steps <- lg[step %in% c(1:15, 20:22)]
chain_ok <- all(drv_steps$before[-1] == drv_steps$after[-nrow(drv_steps)])
raw <- lg[step == 1, before]; removed <- sum(drv_steps$before - drv_steps$after)
# 22 steps: the 21 in the cleaning plan plus step 22 (drop of 14 failing columns, approved 2026-12-08)
add("wrangling log: 22 steps recorded in the latest run", nrow(lg) == 22 && identical(lg$step, 1:22), sprintf("%d step rows", nrow(lg)))
add("wrangling log: driver steps chain (each step's rows before = previous step's rows after)", chain_ok,
    if (chain_ok) "1-15, 20-22 chain" else "a step's rows before differs from the previous rows after")
add("wrangling log: raw rows - rows removed = drivers.rds rows", raw - removed == nrow(proc$drivers),
    sprintf("%s - %s = %s; file has %s", fmt(raw), fmt(removed), fmt(raw - removed), fmt(nrow(proc$drivers))))
add("wrangling log: raw rows = 2,684,376 (the 58 raw files)", raw == 2684376, sprintf("%s", fmt(raw)))
add("wrangling log: county-month rows (steps 16, 17, 19) = county_month.rds rows",
    all(lg[step %in% c(16, 17, 19), after] == nrow(proc$county_month)),
    sprintf("log %s; file %s", paste(fmt(lg[step %in% c(16, 17, 19), after]), collapse = "/"), fmt(nrow(proc$county_month))))
add("wrangling log: county rows (step 18) = county.rds rows", lg[step == 18, after] == nrow(proc$county),
    sprintf("log %s; file %s", fmt(lg[step == 18, after]), fmt(nrow(proc$county))))

# Steps 23-31 (scripts/09_model_variables.R): new files, no rows dropped
start9 <- grep("^### Run of scripts/09_model_variables.R", wl)
if (length(start9)) {
  start9 <- max(start9); stop9 <- c(heads[heads > start9], length(wl) + 1)[1] - 1
  t9 <- grep("^\\| [0-9]+ \\|", wl[start9:stop9], value = TRUE)
  l9 <- rbindlist(lapply(strsplit(t9, " | ", fixed = TRUE), function(p)
    data.table(step = as.integer(sub("^\\| ", "", p[1])), before = num(p[length(p) - 2]), after = num(p[length(p) - 1]))))
  NM <- nrow(proc$model_variables); NY <- nrow(proc$model_county_year)
  ok9 <- identical(l9$step, 23:31) && all(l9[step <= 27, before == NM & after == NM]) &&
         l9[step == 28, before == 0 & after == NY] && all(l9[step >= 29, before == NY & after == NY])
  add("wrangling log: steps 23-31 recorded; 23-27 keep model_variables.rds rows, 28 builds model_county_year.rds, 29-31 keep its rows",
      ok9, sprintf("steps %s; model_variables %s, model_county_year %s", paste(l9$step, collapse = ","), NM, NY))
} else add("wrangling log: steps 23-31 recorded", FALSE, "no run of scripts/09_model_variables.R in the log")

# ---- Report ----------------------------------------------------------------------------
results[, n := .I]
cat("\nValidation results\n")
for (k in seq_len(nrow(results))) cat(sprintf("%3d. [%s] %s -- %s\n", k, results$result[k], results$test[k], results$detail[k]))
cat(sprintf("\n%d tests: %d PASS, %d FAIL. Not tested (no codebook values or range): %d variables.\n",
            nrow(results), sum(results$result == "PASS"), sum(results$result == "FAIL"), length(not_tested)))
if (any(results$result == "FAIL")) {
  fails <- results[result == "FAIL"]
  stop(sprintf("VALIDATION FAILED: %d of %d tests failed:\n%s", nrow(fails), nrow(results),
               paste(sprintf("  - %s (%s)", fails$test, fails$detail), collapse = "\n")), call. = FALSE)
}
cat("All tests passed.\n")
