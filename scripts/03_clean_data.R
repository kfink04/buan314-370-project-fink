# 03_clean_data.R
# Cleaning script for the SB 328 project. It applies only the steps approved in
# documentation/cleaning_plan.md (decisions dated 2026-12-08), in the plan's order.
#
# Reads:  data/raw/<county>_merged_crashes_parties_victims.csv (58 files, never changed)
# Writes: data/processed/drivers.rds       one row per driver (2,099,850 expected)
#         data/processed/county_month.rds  one row per county x before/after school month (3,132)
#         data/processed/county.rds        one row per county (58)
#         and appends one row per step to documentation/wrangling_log.md
#
# Safety: every step checks its counts against the number the plan predicted and
# stops (writing nothing) if they differ. Outputs are written only after all
# steps and the final check (step 21) pass.
#
# Run from the project folder: source("scripts/03_clean_data.R")

suppressPackageStartupMessages(library(data.table))
set.seed(314)
t0 <- Sys.time()

raw_dir  <- "data/raw"
out_dir  <- "data/processed"
log_file <- "documentation/wrangling_log.md"
script   <- "scripts/03_clean_data.R"

files <- sort(list.files(raw_dir, pattern = "_merged_crashes_parties_victims\\.csv$", full.names = TRUE))
if (length(files) != 58) stop("Expected 58 county files in data/raw, found ", length(files))
md5_before <- tools::md5sum(files)

# ---- helpers ---------------------------------------------------------------
steps <- data.table(step = integer(), what = character(), why = character(),
                    rows_before = numeric(), rows_after = numeric(), detail = character())
log_step <- function(step, what, why, before, after, detail = "") {
  steps <<- rbind(steps, data.table(step = step, what = what, why = why,
                                    rows_before = before, rows_after = after, detail = detail))
  cat(sprintf("Step %2d | rows before %s | rows after %s | %s\n", step,
              format(before, big.mark = ","), format(after, big.mark = ","), what))
  if (nzchar(detail)) cat("        ", detail, "\n")
}
# Stop if a count differs from the plan's prediction (no silent changes)
expect <- function(step, label, actual, predicted) {
  if (!isTRUE(all.equal(as.numeric(actual), as.numeric(predicted)))) {
    stop(sprintf("STOPPED at step %d: %s is %s, but the plan predicted %s. Nothing was written.",
                 step, label, format(actual, big.mark = ","), format(predicted, big.mark = ",")), call. = FALSE)
  }
  invisible(TRUE)
}
fmt <- function(x) format(x, big.mark = ",", trim = TRUE)

# ---- Step 1: read every column except the 12 privacy columns (decision 1B) ----
privacy <- c("OFFICER_ID", "LATITUDE", "LONGITUDE", "POINT_X", "POINT_Y", "PRIMARY_RD", "SECONDARY_RD",
             "BEAT_NUMBER", "REPORTING_DISTRICT", "RACE", "PARTY_SOBRIETY", "PARTY_DRUG_PHYSICAL")
hdr  <- names(fread(files[1], nrows = 0))
keep <- setdiff(hdr, privacy)
expect(1, "columns kept", length(keep), 109)
analysis_cols <- c("CASE_ID", "PARTY_NUMBER", "COLLISION_DATE", "COLLISION_TIME", "ACCIDENT_YEAR",
                   "DAY_OF_WEEK", "COUNTY", "COLLISION_SEVERITY", "PARTY_COUNT", "LIGHTING",
                   "PARTY_TYPE", "PARTY_AGE", "AT_FAULT")
stopifnot(all(analysis_cols %in% keep))

# Steps 1-5 run file by file (a crash never appears in two county files; the audit
# confirmed 0 shared CASE_IDs, and this script re-checks it), with counts added up.
n_raw <- 0; n_na_text <- setNames(numeric(length(keep)), keep); n_trim <- n_na_text
n_parties <- 0; n_drivers <- 0; n_dash_type <- 0
parts <- vector("list", length(files)); crash_list <- vector("list", length(files))
for (i in seq_along(files)) {
  # Step 1 (select) + Step 2: everything read as text, nothing converted
  d <- fread(files[i], select = keep, colClasses = "character", na.strings = NULL,
             strip.white = FALSE, showProgress = FALSE)
  n_raw <- n_raw + nrow(d)
  for (v in keep) {
    x <- d[[v]]
    # Step 2: the text "NA" (Alameda's way of writing a blank) becomes a blank
    is_na <- x == "NA"
    n_na_text[v] <- n_na_text[v] + sum(is_na)
    # Step 3: trim spaces at the start or end
    sp <- grepl("^\\s|\\s$", x)
    n_trim[v] <- n_trim[v] + sum(sp & !is_na)
    if (any(is_na) || any(sp)) { x[sp] <- trimws(x[sp]); x[is_na] <- ""; set(d, j = v, value = x) }
  }
  # Step 4: one row per CASE_ID + PARTY_NUMBER (the first row of each party in file order),
  # then drivers only (PARTY_TYPE 1). Step 5: PARTY_TYPE "-" is not a driver, so it leaves here.
  p <- d[!duplicated(d, by = c("CASE_ID", "PARTY_NUMBER"))]
  crash_list[[i]] <- p[!duplicated(CASE_ID), .(CASE_ID, COUNTY, COLLISION_DATE)]   # all crashes, for step 18
  n_parties   <- n_parties + nrow(p)
  n_dash_type <- n_dash_type + p[PARTY_TYPE == "-", .N]
  parts[[i]]  <- p[PARTY_TYPE == "1"]
  n_drivers   <- n_drivers + nrow(parts[[i]])
  rm(d, p); invisible(gc(verbose = FALSE))
}
dr <- rbindlist(parts); rm(parts); invisible(gc(verbose = FALSE))
crashes <- rbindlist(crash_list); rm(crash_list)
if (anyDuplicated(crashes$CASE_ID)) stop("A CASE_ID appears in two county files; per-file processing is not safe.")

expect(1, "raw rows", n_raw, 2684376)
log_step(1, "Read all 58 county files, keeping every column except the 12 privacy columns (121 -> 109 columns).",
         "Decision 1B: CLAUDE.md privacy rule.", n_raw, n_raw,
         "Not read: OFFICER_ID, LATITUDE, LONGITUDE, POINT_X, POINT_Y, PRIMARY_RD, SECONDARY_RD, BEAT_NUMBER, REPORTING_DISTRICT, RACE, PARTY_SOBRIETY, PARTY_DRUG_PHYSICAL.")

expect(2, "'NA' text cells in the 13 analysis columns", sum(n_na_text[analysis_cols]), 0)
na_cols <- n_na_text[n_na_text > 0]
log_step(2, "Read every column as text; the text NA (Alameda only) set to blank.",
         "Decision 2A: types are set on purpose in step 11, and Alameda's NA means blank.", n_raw, n_raw,
         sprintf("%s cells changed from NA to blank in %d columns (0 in the 13 analysis columns, as planned).",
                 fmt(sum(na_cols)), length(na_cols)))

expect(3, "COLLISION_TIME values trimmed", n_trim["COLLISION_TIME"], 169133)
tr <- sort(n_trim[n_trim > 0], decreasing = TRUE)
log_step(3, "Trimmed spaces at the start or end of values in all kept columns.",
         "Decision 3A: a space carries no meaning.", n_raw, n_raw,
         sprintf("%s values trimmed: COLLISION_TIME %s (as planned); other columns: %s.", fmt(sum(tr)),
                 fmt(n_trim["COLLISION_TIME"]),
                 paste(sprintf("%s %s", names(tr)[names(tr) != "COLLISION_TIME"], fmt(tr[names(tr) != "COLLISION_TIME"])), collapse = "; ")))

expect(4, "parties", n_parties, 2344421)
expect(4, "drivers", n_drivers, 2099850)
log_step(4, "Kept one row per CASE_ID + PARTY_NUMBER, then only drivers (PARTY_TYPE 1).",
         "Decision 4A: the proposal's definition of a driver; stops a driver counting once per victim.",
         n_raw, n_drivers,
         sprintf("Removed %s repeated rows of the same party (no party lost) and %s non-driver parties. Victim columns on each driver row are those of the party's first row in the file.",
                 fmt(n_raw - n_parties), fmt(n_parties - n_drivers)))

expect(5, "parties with PARTY_TYPE '-'", n_dash_type, 1014)
log_step(5, "Parties with PARTY_TYPE '-' (not stated) treated as non-drivers.",
         "Decision 5A: the proposal defines a driver as PARTY_TYPE 1; report as a limitation.",
         n_drivers, n_drivers, sprintf("%s parties; already removed within step 4's non-driver count, so 0 more rows here.", fmt(n_dash_type)))

N <- nrow(dr)

# ---- Step 6: unknown age (998) -> missing --------------------------------
age_num <- suppressWarnings(as.integer(dr$PARTY_AGE))
if (any(is.na(age_num))) stop("STOPPED at step 6: some PARTY_AGE values are not whole numbers.")
n998 <- sum(age_num == 998L)
expect(6, "drivers with age 998", n998, 108840)
age_num[age_num == 998L] <- NA_integer_
log_step(6, "PARTY_AGE 998 (unknown) set to missing; rows kept.", "Decision 6A.", N, N,
         sprintf("%s values set to missing.", fmt(n998)))

# ---- Step 7: implausible ages kept as recorded ---------------------------
n_impl <- sum(age_num < 15L | age_num > 100L, na.rm = TRUE)
expect(7, "drivers under 15 or over 100", n_impl, 2651)
log_step(7, "Ages under 15 or over 100 kept as recorded.", "Decision 7C (they fall in age group Other, outside the teen share).",
         N, N, sprintf("%s values left unchanged (0 changes).", fmt(n_impl)))

# ---- Step 8: pad short times; unknown time (2500-2559) -> missing ---------
tm <- dr$COLLISION_TIME
if (any(!grepl("^[0-9]{1,4}$", tm))) stop("STOPPED at step 8: some COLLISION_TIME values are not 1-4 digits.")
n_short <- sum(nchar(tm) < 4)
expect(8, "times with fewer than 4 digits", n_short, 144265)
tm <- formatC(as.integer(tm), width = 4, flag = "0")
t_int <- as.integer(tm)
n_unk <- sum(t_int >= 2500L & t_int <= 2559L)
expect(8, "unknown times (2500-2559)", n_unk, 2887)
tm[t_int >= 2500L & t_int <= 2559L] <- NA_character_
bad_clock <- sum(!is.na(tm) & (as.integer(substr(tm, 1, 2)) > 23 | as.integer(substr(tm, 3, 4)) > 59))
expect(8, "other impossible clock times", bad_clock, 0)
set(dr, j = "COLLISION_TIME", value = tm)
log_step(8, "COLLISION_TIME padded to 4 digits; unknown times (2500-2559) set to missing; rows kept.",
         "Decision 8A + 8C.", N, N, sprintf("%s values padded; %s set to missing.", fmt(n_short), fmt(n_unk)))

# ---- Step 9: lighting not stated -> missing ------------------------------
n_light <- dr[LIGHTING == "-", .N]
expect(9, "LIGHTING '-'", n_light, 5766)
dr[LIGHTING == "-", LIGHTING := NA_character_]
log_step(9, "LIGHTING '-' (not stated) set to missing; rows kept.", "Decision 9A.", N, N,
         sprintf("%s values set to missing.", fmt(n_light)))

# ---- Step 10: blank PARTY_COUNT left missing -----------------------------
n_pc <- dr[PARTY_COUNT == "", .N]
expect(10, "blank PARTY_COUNT", n_pc, 2)
log_step(10, "Blank PARTY_COUNT left missing (no fill); rows kept.", "Decision 10A.", N, N,
         sprintf("%s values stay missing.", fmt(n_pc)))

# ---- Step 11: types and codebook labels for the 13 analysis columns -------
title_case <- function(x) gsub("\\b([a-z])", "\\U\\1", tolower(x), perl = TRUE)
dr[, COLLISION_DATE := as.IDate(COLLISION_DATE)]
dr[, ACCIDENT_YEAR := as.integer(ACCIDENT_YEAR)]
set(dr, j = "PARTY_AGE", value = age_num)
dr[, PARTY_COUNT := as.integer(fifelse(PARTY_COUNT == "", NA_character_, PARTY_COUNT))]
# Labels quoted from the TIMS SWITRS codebook (data/raw/switrs-codebook.php)
sev_lab <- c("1" = "Fatal injury", "2" = "Suspected serious injury or severe injury",
             "3" = "Suspected minor injury or visible injury", "4" = "Possible injury or complaint of pain")
light_lab <- c(A = "Daylight", B = "Dusk - Dawn", C = "Dark - Street Lights", D = "Dark - No Street Lights",
               E = "Dark - Street Lights Not Functioning")
dow_lab <- c("1" = "Monday", "2" = "Tuesday", "3" = "Wednesday", "4" = "Thursday", "5" = "Friday",
             "6" = "Saturday", "7" = "Sunday")
stopifnot(all(dr$COLLISION_SEVERITY %in% names(sev_lab)), all(dr$LIGHTING %in% c(names(light_lab), NA)),
          all(dr$DAY_OF_WEEK %in% names(dow_lab)), all(dr$AT_FAULT %in% c("Y", "N")), all(dr$PARTY_TYPE == "1"))
dr[, COLLISION_SEVERITY := factor(sev_lab[COLLISION_SEVERITY], levels = sev_lab, ordered = TRUE)]
dr[, LIGHTING := factor(light_lab[LIGHTING], levels = light_lab)]
dr[, DAY_OF_WEEK := factor(dow_lab[DAY_OF_WEEK], levels = dow_lab)]
dr[, AT_FAULT := AT_FAULT == "Y"]
dr[, PARTY_TYPE := factor(rep("Driver", .N))]
dr[, COUNTY := factor(title_case(COUNTY))]
new_na <- c(date = sum(is.na(dr$COLLISION_DATE)), year = sum(is.na(dr$ACCIDENT_YEAR)),
            severity = sum(is.na(dr$COLLISION_SEVERITY)), weekday = sum(is.na(dr$DAY_OF_WEEK)))
expect(11, "values that failed to convert", sum(new_na), 0)
expect(11, "counties", nlevels(dr$COUNTY), 58)
log_step(11, "Set types and codebook labels on the analysis columns (date, whole numbers, labelled factors, TRUE/FALSE, county in title case).",
         "Decision 11A.", N, N, "0 values failed to convert; the other 96 columns stay as text with their original names.")

# ---- Step 12: rename the 13 analysis columns ------------------------------
ren <- c(CASE_ID = "crash_id", PARTY_NUMBER = "party_id", COLLISION_DATE = "crash_date",
         COLLISION_TIME = "crash_time_hhmm", ACCIDENT_YEAR = "year", DAY_OF_WEEK = "weekday",
         COUNTY = "county", COLLISION_SEVERITY = "severity", PARTY_COUNT = "n_parties",
         LIGHTING = "lighting", PARTY_TYPE = "party_type", PARTY_AGE = "age", AT_FAULT = "at_fault")
setnames(dr, names(ren), ren)
log_step(12, "Renamed the 13 analysis columns to short lowercase names.", "Decision 12A; each rename recorded in codebook.md.",
         N, N, paste(sprintf("%s -> %s", names(ren), ren), collapse = "; "))

# ---- Step 13: school-calendar variables ------------------------------------
dr[, month := month(crash_date)]
dr[, school_month := month %in% c(9:12, 1:5) & !(month == 12L & mday(crash_date) >= 18L)]
sy <- fifelse(dr$month >= 7L, year(dr$crash_date), year(dr$crash_date) - 1L)
dr[, school_year := sprintf("%d-%02d", sy, (sy + 1L) %% 100L)]
dr[, period := factor(fifelse(!school_month, "Not school month",
                       fifelse(sy %in% 2016:2018, "Before", fifelse(sy %in% 2022:2024, "After", "Between"))),
                      levels = c("Before", "Between", "After", "Not school month"))]
dr[, law_on := crash_date >= as.IDate("2022-07-01")]
pc <- dr[, .N, by = period]; g <- function(k) pc[period == k, N]
expect(13, "Before drivers", g("Before"), 598894); expect(13, "After drivers", g("After"), 482447)
expect(13, "Between drivers", g("Between"), 466006); expect(13, "Not-school-month drivers", g("Not school month"), 552503)
log_step(13, "Added school_month, school_year, period, law_on and month; rows kept.", "Decision 13A (proposal definitions).",
         N, N, sprintf("Before %s; After %s; Between %s; Not school month %s.", fmt(g("Before")), fmt(g("After")),
                       fmt(g("Between")), fmt(g("Not school month"))))

# ---- Step 14: age groups ----------------------------------------------------
dr[, age_group := factor(fifelse(is.na(age), "Unknown", fifelse(age >= 16L & age <= 18L, "16-18",
                          fifelse(age >= 25L & age <= 64L, "25-64", "Other"))),
                         levels = c("16-18", "25-64", "Other", "Unknown"))]
dr[, teen := fifelse(age_group == "16-18", TRUE, fifelse(age_group == "25-64", FALSE, NA))]
ag <- dr[, .N, by = age_group]; a <- function(k) ag[age_group == k, N]
expect(14, "16-18 drivers", a("16-18"), 71817); expect(14, "25-64 drivers", a("25-64"), 1410150)
expect(14, "Unknown-age drivers", a("Unknown"), 108840); expect(14, "Other drivers", a("Other"), 509043)
log_step(14, "Added age_group and teen; rows kept.", "Decision 14A (proposal definition).", N, N,
         sprintf("16-18 %s; 25-64 %s; Other %s (includes the %s implausible ages); Unknown %s.",
                 fmt(a("16-18")), fmt(a("25-64")), fmt(a("Other")), fmt(n_impl), fmt(a("Unknown"))))

# ---- Step 15: hour and time window -------------------------------------------
dr[, hour := as.integer(substr(crash_time_hhmm, 1, 2))]
dr[, window := factor(fifelse(hour >= 6L & hour <= 8L, "Morning", fifelse(hour >= 15L & hour <= 18L, "Afternoon", "Other")),
                      levels = c("Morning", "Afternoon", "Other"))]
sc <- dr[period %in% c("Before", "After") & !is.na(teen)]
w <- dcast(sc[, .N, by = .(window, teen, period)], window + teen ~ period, value.var = "N")
mt <- function(win, tn, per) w[window %in% win & teen == tn, get(per)]
expect(15, "missing hour", sum(is.na(dr$hour)), 2887)
expect(15, "Before morning teens", mt("Morning", TRUE, "Before"), 3369); expect(15, "After morning teens", mt("Morning", TRUE, "After"), 2455)
expect(15, "Before morning adults", mt("Morning", FALSE, "Before"), 76483); expect(15, "After morning adults", mt("Morning", FALSE, "After"), 56996)
expect(15, "Before afternoon drivers", sum(w[window == "Afternoon", Before]), 138937)
expect(15, "After afternoon drivers", sum(w[window == "Afternoon", After]), 107881)
log_step(15, "Added hour (0-23) and window (Morning 6:00-8:59, Afternoon 15:00-18:59, Other; missing when time unknown); rows kept.",
         "Decision 15A (proposal windows).", N, N,
         sprintf("%s drivers with no hour. In scope, morning: Before %s teens of %s; After %s teens of %s.",
                 fmt(sum(is.na(dr$hour))), fmt(mt("Morning", TRUE, "Before")),
                 fmt(mt("Morning", TRUE, "Before") + mt("Morning", FALSE, "Before")),
                 fmt(mt("Morning", TRUE, "After")), fmt(mt("Morning", TRUE, "After") + mt("Morning", FALSE, "After"))))

# ---- Step 16: county-month table ----------------------------------------------
grid <- CJ(county = levels(dr$county), school_year = c("2016-17", "2017-18", "2018-19", "2022-23", "2023-24", "2024-25"),
           month = c(9:12, 1:5))
grid[, period := factor(fifelse(school_year < "2020", "Before", "After"), levels = c("Before", "After"))]
cnt <- function(sub, nm) {
  x <- sub[, .(n = .N, t = sum(teen)), by = .(county = as.character(county), school_year, month)]
  setnames(x, c("n", "t"), paste0(c("n_drivers_", "n_teen_"), nm)); x
}
cm <- copy(grid)
for (nm in c("morning", "afternoon", "all_day")) {
  sub <- switch(nm, morning = sc[window == "Morning"], afternoon = sc[window == "Afternoon"], all_day = sc)
  cm <- merge(cm, cnt(sub, nm), by = c("county", "school_year", "month"), all.x = TRUE)
  for (v in paste0(c("n_drivers_", "n_teen_"), nm)) set(cm, i = which(is.na(cm[[v]])), j = v, value = 0L)
  set(cm, j = paste0("teen_share_", nm), value = fifelse(cm[[paste0("n_drivers_", nm)]] > 0,
                                                         100 * cm[[paste0("n_teen_", nm)]] / cm[[paste0("n_drivers_", nm)]], NA_real_))
}
cm[, county := factor(county, levels = levels(dr$county))]
setorder(cm, county, school_year, month)
expect(16, "county-month rows", nrow(cm), 3132)
expect(16, "county-months with a morning share", sum(!is.na(cm$teen_share_morning)), 2605)
log_step(16, "Built the county-month table: drivers aged 16-18 or 25-64, teen drivers and teen share for morning, afternoon and all day.",
         "Decision 16A (planned step 4).", 0, nrow(cm),
         sprintf("New table, %s rows (58 counties x 54 school months); %s morning shares missing (no drivers). Driver table unchanged at %s rows.",
                 fmt(nrow(cm)), fmt(sum(is.na(cm$teen_share_morning))), fmt(N)))

# ---- Step 17: baseline share and yes-or-no target ----------------------------
base <- cm[period == "Before" & !is.na(teen_share_morning), .(baseline_share = mean(teen_share_morning)), by = .(county, month)]
cm <- merge(cm, base, by = c("county", "month"), all.x = TRUE)
cm[, below_baseline := fifelse(period == "After" & !is.na(teen_share_morning) & !is.na(baseline_share) & baseline_share > 0,
                               as.integer(teen_share_morning < baseline_share), NA_integer_)]
setcolorder(cm, c("county", "period", "school_year", "month")); setorder(cm, county, school_year, month)
lab <- cm[!is.na(below_baseline)]
aft_share <- cm[period == "After" & !is.na(teen_share_morning)]
expect(17, "labelled rows", nrow(lab), 1055); expect(17, "yes (1)", sum(lab$below_baseline), 681)
expect(17, "no (0)", sum(lab$below_baseline == 0L), 374)
expect(17, "after county-months with a share but no baseline above 0", aft_share[is.na(below_baseline), .N], 246)
expect(17, "counties with a label", uniqueN(lab$county), 55)
log_step(17, "Added baseline_share (average of the county's before-period morning shares for that calendar month) and below_baseline (1 = after-period morning share below it, ties 0).",
         "Decision 17A + 17C.", nrow(cm), nrow(cm),
         sprintf("%s labelled rows (%s yes, %s no) in %d counties; %s after-period rows with a share but no baseline above 0 kept with the target missing.",
                 fmt(nrow(lab)), fmt(sum(lab$below_baseline)), fmt(sum(lab$below_baseline == 0L)),
                 uniqueN(lab$county), fmt(aft_share[is.na(below_baseline), .N])))

# ---- Step 18: county size -----------------------------------------------------
days <- data.table(d = seq(as.IDate("2016-07-01"), as.IDate("2019-06-30"), by = 1))
days <- days[wday(d) %in% 2:6 & month(d) %in% c(9:12, 1:5) & !(month(d) == 12L & mday(d) >= 18L)]
# The plan first said 585 (3 x 195), which wrongly counted Dec 18-31; corrected to 555 by Katie on 2026-12-08.
expect(18, "before-period school-month weekdays (the plan's divisor)", nrow(days), 555)
crashes[, d := as.IDate(COLLISION_DATE)]
cs <- crashes[d %in% days$d, .(n_crashes_before = .N), by = .(county = title_case(COUNTY))]
county_tab <- data.table(county = factor(levels(dr$county), levels = levels(dr$county)))
county_tab <- merge(county_tab, cs, by = "county", all.x = TRUE)
county_tab[, county_size := n_crashes_before / nrow(days)]
expect(18, "county rows", nrow(county_tab), 58)
log_step(18, "Built the county table: county_size = before-period school-month weekday crashes per weekday.",
         "Decision 18A (divisor corrected from 585 to 555).", 0, nrow(county_tab),
         sprintf("58 rows; divisor %d weekdays.", nrow(days)))

# ---- Step 19: small counts kept exact (privacy applied only to published output)
n_small <- cm[!is.na(teen_share_morning) & n_teen_morning < 5, .N]
expect(19, "county-months with fewer than 5 morning teen drivers", n_small, 2230)
log_step(19, "Exact counts kept in the processed tables (never posted); '<5' or grouping to be applied only in published output.",
         "Decision 19A (CLAUDE.md privacy rule).", nrow(cm), nrow(cm), sprintf("%s county-months have fewer than 5 morning teen drivers.", fmt(n_small)))

# ---- Step 20: audit problems in other columns left as read ---------------------
log_step(20, "Audit problems in the 96 non-analysis columns left as read (not fixed).", "Decision 20A.", N, N,
         "They remain documented in documentation/data_audit.md.")

# ---- Step 21: final check --------------------------------------------------------
expect(21, "drivers", nrow(dr), 2099850)
expect(21, "Before drivers", dr[period == "Before", .N], 598894); expect(21, "After drivers", dr[period == "After", .N], 482447)
expect(21, "counties", nlevels(dr$county), 58)
expect(21, "county-months with morning drivers", sum(!is.na(cm$teen_share_morning)), 2605)
expect(21, "labelled rows", sum(!is.na(cm$below_baseline)), 1055); expect(21, "yes", sum(cm$below_baseline, na.rm = TRUE), 681)
expect(21, "driver keys unique", anyDuplicated(dr, by = c("crash_id", "party_id")), 0)
log_step(21, "Final check: all counts reproduce.", "Decision 21A.", N, N, "2,099,850 drivers; 598,894 Before; 482,447 After; 58 counties; 2,605 county-months; 1,055 labelled (681 yes, 374 no).")

# ---- Step 22: drop the 14 raw columns that fail the codebook (approved by Katie 2026-12-08) ----
fail_cols <- c("PRIMARY_RAMP", "SECONDARY_RAMP", "OAF_VIOL_CAT", "SIDE_OF_HWY", "INTERSECTION",
               "COUNT_PED_INJURED", "COUNT_PED_KILLED", "VICTIM_SAFETY_EQUIP_2", "ROAD_SURFACE", "VICTIM_EJECTED",
               "VICTIM_SAFETY_EQUIP_1", "CONTROL_DEVICE", "PCF_CODE_OF_VIOL", "MOVE_PRE_ACC")
expect(22, "columns to drop found in the driver table", sum(fail_cols %in% names(dr)), 14)
ncol_before <- ncol(dr)
dr[, (fail_cols) := NULL]
expect(22, "driver-table columns after the drop", ncol(dr), ncol_before - 14)
log_step(22, sprintf("Dropped 14 raw columns whose values fall outside the codebook (driver table %d -> %d columns).", ncol_before, ncol(dr)),
         "Approved by Katie 2026-12-08: none is used by the proposal, and they failed scripts/05_validate.R.", N, N,
         paste(fail_cols, collapse = ", "))

# ---- Write outputs ------------------------------------------------------------------
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
saveRDS(dr, file.path(out_dir, "drivers.rds"))
saveRDS(cm, file.path(out_dir, "county_month.rds"))
saveRDS(county_tab, file.path(out_dir, "county.rds"))

# Accounting: raw rows minus rows removed at each step equals processed rows
removed <- steps[step <= 15 | step %in% c(20, 21, 22), .(step, removed = rows_before - rows_after)]
cat("\nAccounting (driver table):\n")
cat(sprintf("  Raw rows                      %s\n", fmt(n_raw)))
for (k in seq_len(nrow(removed))) if (removed$removed[k] != 0 || removed$step[k] == 4)
  cat(sprintf("  minus step %-2d                 %s\n", removed$step[k], fmt(removed$removed[k])))
cat(sprintf("  = rows in drivers.rds         %s  (%s)\n", fmt(nrow(dr)),
            if (n_raw - sum(removed$removed) == nrow(dr)) "matches" else "DOES NOT MATCH"))

# Wrangling log: one row per step
lines <- c("", sprintf("### Run of %s on %s (R %s.%s)", script, format(Sys.time(), "%Y-%m-%d %H:%M %Z"),
                               R.version$major, R.version$minor), "",
           "Raw files unchanged (checksums match). Steps 1-15 and 20-22 count rows of the driver table; steps 16-17 and 19 count rows of the county-month table; step 18 counts rows of the county table (0 rows before = new table).", "",
           "| Step | What changed | Why | Rows before | Rows after | Script |", "|---|---|---|---|---|---|",
           sprintf("| %d | %s %s | %s | %s | %s | %s |", steps$step, steps$what, gsub("|", "/", steps$detail, fixed = TRUE), steps$why,
                   fmt(steps$rows_before), fmt(steps$rows_after), script))
cat(lines, file = log_file, sep = "\n", append = TRUE)

stopifnot(identical(unname(md5_before), unname(tools::md5sum(files))))
cat(sprintf("\nDone in %.1f minutes. Wrote %s, %s and %s.\n", as.numeric(difftime(Sys.time(), t0, units = "mins")),
            file.path(out_dir, "drivers.rds"), file.path(out_dir, "county_month.rds"), file.path(out_dir, "county.rds")))
