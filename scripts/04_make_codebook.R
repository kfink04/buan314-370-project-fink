# 04_make_codebook.R
# Writes documentation/codebook.md: one row per variable in the three processed files
# (data/processed/drivers.rds, county_month.rds, county.rds).
#
# - Definitions and labels are quoted from the publisher's data dictionary
#   (TIMS SWITRS codebook, saved as data/raw/switrs-codebook.php), with the table
#   and row they come from. Where the dictionary is silent the definition says so
#   ("Not described in the SWITRS codebook") and points to where the project
#   defines the variable; the label is Katie's (Katie, 2026-12-13: no cell reads UNDOCUMENTED).
# - Observed ranges, values and missing shares are computed from the processed
#   files, not copied from the dictionary.
# - The script also lists every variable whose observed values fall outside the
#   values or range stated for it.
# Read-only: it changes no data.
#
# Run from the project folder: source("scripts/04_make_codebook.R")

suppressPackageStartupMessages(library(data.table))
`%||%` <- function(a, b) if (is.null(a)) b else a
`%|%` <- function(a, b) { a <- unname(a); if (!length(a) || is.na(a[1])) b else a[1] }
out_file <- "documentation/codebook.md"
dict_file <- "data/raw/switrs-codebook.php"
proc <- list(drivers = readRDS("data/processed/drivers.rds"),
             county_month = readRDS("data/processed/county_month.rds"),
             county = readRDS("data/processed/county.rds"),
             model_variables = readRDS("data/processed/model_variables.rds"),
             model_county_year = readRDS("data/processed/model_county_year.rds"))
raw_hdr <- names(fread(list.files("data/raw", pattern = "_merged_crashes_parties_victims\\.csv$", full.names = TRUE)[1], nrows = 0))
raw_table <- setNames(c(rep("crash", 80), rep("party", 32), rep("victim", 9)), raw_hdr)

# ---- 1. Parse the dictionary: section, item name, variable, description, values ----
html <- paste(readLines(dict_file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
html <- gsub("(?s)<!--.*?-->", "", html, perl = TRUE)
strip <- function(s) { s <- gsub("<[^>]+>", " ", s); s <- gsub("&amp;", "&", s, fixed = TRUE)
  s <- gsub("&quot;", "\"", s, fixed = TRUE); trimws(gsub("\\s+", " ", s)) }
grab <- function(s, pat) regmatches(s, gregexpr(pat, s, perl = TRUE))[[1]]
# The page has one table per section, in this order; a 4th table (injury-code mapping) is not a section
th <- gregexpr("<thead>", html, fixed = TRUE)[[1]]
sec_pos <- c(Crash = th[1], Party = th[2], Victim = th[3], Other = th[4])
tr_pos <- gregexpr("(?s)<tr>.*?</tr>", html, perl = TRUE)[[1]]
tr_txt <- regmatches(html, list(tr_pos))[[1]]
dict <- rbindlist(lapply(seq_along(tr_txt), function(i) {
  td <- grab(tr_txt[i], "(?s)<td[^>]*>.*?</td>")
  if (length(td) < 4) return(NULL)
  li <- grab(td[4], "(?s)<li[^>]*>.*?</li>")
  vals <- if (length(li)) vapply(li, strip, "") else strip(td[4])
  sec <- names(sec_pos)[max(which(sec_pos < tr_pos[i]))]
  if (sec == "Other") return(NULL)
  data.table(section = paste(sec, "Table"), item = strip(td[1]), var = strip(td[2]),
             desc = strip(td[3]), vals = list(unname(vals[vals != ""])))
}))
dict <- dict[!duplicated(paste(section, var))]
find_dict <- function(v, table) {
  sec <- c(crash = "Crash Table", party = "Party Table", victim = "Victim Table")[[table]]
  x <- dict[var == v & section == sec]; if (!nrow(x)) x <- dict[var == v]
  if (!nrow(x) && v == "WEATHER_2") x <- dict[var == "WEATHER2"]
  if (nrow(x)) x[1] else NULL
}
parse_codes <- function(vals) {
  out <- character(0)
  for (v in vals) { lv <- tolower(v)
    if (grepl("^- or blank", lv)) { out <- c(out, "-", ""); next }
    if (grepl("^00 or blank", lv)) { out <- c(out, "00", ""); next }
    if (grepl("^99 or dash", lv)) { out <- c(out, "99", "-"); next }
    if (grepl("^y or blank", lv)) { out <- c(out, "Y", ""); next }
    if (grepl("^blank", lv)) { out <- c(out, ""); next }
    m <- regmatches(v, regexec("^(\\S+) thru (\\S+) -", v))[[1]]
    if (length(m)) { out <- c(out, if (grepl("^[0-9]+$", m[2])) as.character(as.integer(m[2]):as.integer(m[3]))
                                   else LETTERS[match(m[2], LETTERS):match(m[3], LETTERS)]); next }
    m <- regmatches(v, regexec("^(\\S+) -( |$)", v))[[1]]; if (length(m)) { out <- c(out, m[2]); next }
    m <- regmatches(v, regexec("^([A-Z]{2})-", v))[[1]]; if (length(m)) { out <- c(out, m[2]); next } }
  unique(out)
}
same_as <- c(WEATHER_2 = "WEATHER_1", ROAD_COND_2 = "ROAD_COND_1", PARTY_SAFETY_EQUIP_2 = "PARTY_SAFETY_EQUIP_1",
             OAF_2 = "OAF_1", CHP_VEH_TYPE_TOWED = "CHP_VEH_TYPE_TOWING", VICTIM_SAFETY_EQUIP_2 = "VICTIM_SAFETY_EQUIP_1",
             SECONDARY_RAMP = "PRIMARY_RAMP", STWD_VEHTYPE_AT_FAULT = "STWD_VEHICLE_TYPE", CHP_VEHTYPE_AT_FAULT = "CHP_VEH_TYPE_TOWING")

# ---- 2. Variables taken from a raw column ---------------------------------------
renamed <- c(crash_id = "CASE_ID", party_id = "PARTY_NUMBER", crash_date = "COLLISION_DATE",
             crash_time_hhmm = "COLLISION_TIME", year = "ACCIDENT_YEAR", weekday = "DAY_OF_WEEK", county = "COUNTY",
             severity = "COLLISION_SEVERITY", n_parties = "PARTY_COUNT", lighting = "LIGHTING", party_type = "PARTY_TYPE",
             age = "PARTY_AGE", at_fault = "AT_FAULT")
# Transformations of the renamed analysis columns (cleaning plan / wrangling log step numbers)
renamed_tf <- c(
  crash_id = "Renamed (step 12). Kept as text.",
  party_id = "Renamed (step 12). Kept as text.",
  crash_date = "Converted to a date (step 11); renamed (step 12).",
  crash_time_hhmm = "Spaces trimmed (step 3); padded to 4 digits, e.g. 805 -> 0805; codes 2500-2559 (unknown) set to missing (step 8); renamed (step 12).",
  year = "Converted to a whole number (step 11); renamed (step 12).",
  weekday = "Codes replaced by the dictionary's labels as a factor (step 11); renamed (step 12).",
  county = "Converted to title case, e.g. LOS ANGELES -> Los Angeles, as a factor (step 11); renamed (step 12).",
  severity = "Codes replaced by the dictionary's labels as an ordered factor, Fatal highest (step 11); renamed (step 12).",
  n_parties = "Converted to a whole number; blank left missing (steps 10-11); renamed (step 12).",
  lighting = "'-' (not stated) set to missing (step 9); codes replaced by the dictionary's labels as a factor (step 11); renamed (step 12).",
  party_type = "Only PARTY_TYPE 1 kept (step 4); stored as the factor 'Driver' (step 11); renamed (step 12).",
  age = "998 (unknown) set to missing (step 6); ages under 15 and over 100 kept as recorded (step 7); whole number (step 11); renamed (step 12).",
  at_fault = "Y -> TRUE, N -> FALSE (step 11); renamed (step 12).")
units_raw <- c(crash_date = "date", crash_time_hhmm = "24-hour clock time, HHMM", year = "calendar year",
               age = "years", n_parties = "parties", DISTANCE = "feet (per dictionary)",
               NUMBER_KILLED = "victims", NUMBER_INJURED = "victims", PARTY_NUMBER_KILLED = "victims",
               PARTY_NUMBER_INJURED = "victims", VEHICLE_YEAR = "model year", VICTIM_AGE = "years",
               PROC_DATE = "date (stored as text YYYY-MM-DD)")
units_raw[grep("^COUNT_", raw_hdr, value = TRUE)] <- "victims"
# Stated numeric ranges, read from the dictionary's Values column (quoted in the table)
num_range <- list(NUMBER_KILLED = c(0, Inf), NUMBER_INJURED = c(0, Inf), n_parties = c(1, Inf),
                  PARTY_NUMBER_KILLED = c(0, Inf), PARTY_NUMBER_INJURED = c(0, Inf), age = c(0, 125),
                  party_id = c(1, 999), VICTIM_AGE = c(0, 125, 998, 999))
for (v in grep("^COUNT_", raw_hdr, value = TRUE)) num_range[[v]] <- c(0, Inf)
num_range$COUNT_PED_KILLED <- c(0, 1); num_range$COUNT_PED_INJURED <- c(0, 1)
raw_notes <- c(
  crash_id = "Internal key; never shown in outputs (CLAUDE.md).", party_id = "Internal key; never shown in outputs (CLAUDE.md).",
  age = "Includes 2,558 drivers under 15 and 93 over 100, kept as recorded (decision 7C); they fall in age_group Other.",
  county = "Dictionary gives no description for COUNTY.", CITY = "Dictionary gives no description for CITY.",
  WEATHER_2 = "Listed in the dictionary as WEATHER2.",
  VICTIM_SEATING_POSITION = "The dictionary's description ('The severity of the injury to the victim') does not match the name or the values; possibly a copying error in the dictionary.",
  LONGITUDE = "Not in the processed data (privacy).",
  COUNT_PED_KILLED = "Dictionary says 0 or 1 per crash, but crashes with more pedestrians exist (audit problem 4).",
  COUNT_PED_INJURED = "Dictionary says 0 or 1 per crash, but crashes with more pedestrians exist (audit problem 4).")

# ---- 3. Project variables (not in the dictionary) ----------------------------------
proj <- rbindlist(list(
  list("drivers", "month", "1-12", "month", "crash_date", "Calendar month of crash_date (step 13).", "Calendar month of the crash."),
  list("drivers", "school_month", "TRUE/FALSE", "", "crash_date", "TRUE for Sept 1 - May 31 excluding Dec 18-31 (step 13).", "Proposal definition of a school month."),
  list("drivers", "school_year", "YYYY-YY", "school year", "crash_date", "Year starting July 1, e.g. 2016-17 (step 13).", ""),
  list("drivers", "period", "Before, Between, After, Not school month", "", "crash_date", "Before = school months of 2016-17 to 2018-19; Between = 2019-20 to 2021-22; After = 2022-23 to 2024-25; otherwise Not school month (step 13).", "Proposal definitions of the before and after periods."),
  list("drivers", "law_on", "TRUE/FALSE", "", "crash_date", "TRUE for crash dates on or after 2022-07-01 (step 13).", "SB 328 in effect from July 1, 2022."),
  list("drivers", "age_group", "16-18, 25-64, Other, Unknown", "", "PARTY_AGE", "16-18 and 25-64 from age; Other = any other recorded age; Unknown = age missing (step 14).", "Other includes the implausible ages kept by decision 7C."),
  list("drivers", "teen", "TRUE/FALSE, missing", "", "PARTY_AGE", "TRUE for 16-18, FALSE for 25-64, missing otherwise (step 14).", "The teen share is the mean of teen."),
  list("drivers", "hour", "0-23", "hour of day", "COLLISION_TIME", "First two digits of crash_time_hhmm; missing when time is unknown (step 15).", ""),
  list("drivers", "window", "Morning, Afternoon, Other", "", "COLLISION_TIME", "Morning 6:00-8:59, Afternoon 15:00-18:59, else Other; missing when time is unknown (step 15).", "Proposal windows."),
  list("county_month", "county", "58 counties", "", "COUNTY", "Key (step 16).", "One row per county x school year x month."),
  list("county_month", "period", "Before, After", "", "COLLISION_DATE", "Key (step 16).", ""),
  list("county_month", "school_year", "2016-17 to 2018-19, 2022-23 to 2024-25", "school year", "COLLISION_DATE", "Key (step 16).", ""),
  list("county_month", "month", "9-12, 1-5", "month", "COLLISION_DATE", "Key (step 16).", ""),
  list("county_month", "n_drivers_morning", ">= 0", "drivers", "PARTY_TYPE, PARTY_AGE, COLLISION_TIME, COLLISION_DATE, COUNTY", "Count of drivers aged 16-18 or 25-64 in Morning crashes; 0 when none (step 16).", ""),
  list("county_month", "n_teen_morning", ">= 0", "drivers", "same as above", "Count of those aged 16-18 (step 16).", "Publish only as '<5' when below 5 (step 19)."),
  list("county_month", "teen_share_morning", "0-100", "percent", "same as above", "100 x n_teen_morning / n_drivers_morning; missing when n_drivers_morning is 0 (step 16).", "Proposal's numeric target."),
  list("county_month", "n_drivers_afternoon", ">= 0", "drivers", "same as above", "As n_drivers_morning, Afternoon window (step 16).", ""),
  list("county_month", "n_teen_afternoon", ">= 0", "drivers", "same as above", "As n_teen_morning, Afternoon window (step 16).", "Publish only as '<5' when below 5."),
  list("county_month", "teen_share_afternoon", "0-100", "percent", "same as above", "As teen_share_morning, Afternoon window (step 16).", ""),
  list("county_month", "n_drivers_all_day", ">= 0", "drivers", "same as above", "As n_drivers_morning, all hours including unknown time (step 16).", ""),
  list("county_month", "n_teen_all_day", ">= 0", "drivers", "same as above", "As n_teen_morning, all hours (step 16).", "Publish only as '<5' when below 5."),
  list("county_month", "teen_share_all_day", "0-100", "percent", "same as above", "As teen_share_morning, all hours (step 16).", ""),
  list("county_month", "baseline_share", "0-100", "percent", "teen_share_morning", "Average of the county's Before-period teen_share_morning for that calendar month, months with no drivers left out (step 17).", "Missing where the county has no Before-period share that month."),
  list("county_month", "below_baseline", "0, 1", "", "teen_share_morning, baseline_share", "After rows: 1 if teen_share_morning < baseline_share, else 0 (ties 0); missing if either is missing or baseline_share is 0 (step 17).", "Proposal's yes-or-no target."),
  list("county", "county", "58 counties", "", "COUNTY", "Key (step 18).", ""),
  list("county", "n_crashes_before", ">= 0", "crashes", "CASE_ID, COUNTY, COLLISION_DATE", "Distinct crashes (all crashes, with or without a driver) on Before-period school-month weekdays (step 18).", ""),
  list("county", "county_size", ">= 0", "crashes per weekday", "CASE_ID, COUNTY, COLLISION_DATE", "n_crashes_before / 555 Before-period school-month weekdays (step 18).", "Divisor corrected from 585 to 555 on 2026-12-08."),
  list("model_variables", "county", "58 counties", "", "COUNTY", "Key (step 23).", "One row per county x school year x month; same rows as county_month.rds."),
  list("model_variables", "school_year", "2016-17 to 2018-19, 2022-23 to 2024-25", "school year", "COLLISION_DATE", "Key (step 23).", ""),
  list("model_variables", "month", "9-12, 1-5", "month", "COLLISION_DATE", "Key (step 23).", ""),
  list("model_variables", "baseline_share_loyo", "0-100", "percent", "teen_share_morning", "Mean of the county's before-period teen_share_morning for the same calendar month, leaving out the row's own school year; equal to baseline_share on after-period rows (step 23).", "Model (a) predictor; decision of 2026-12-09 (leave one year out)."),
  list("model_variables", "size_group", "Under 1, 1-10, Over 10", "", "county_size", "county_size cut at 1 and 10 before-period crashes per weekday; 1 and 10 go to the higher group (step 24).", "Predictor for both models."),
  list("model_variables", "bp_share_afternoon", "0-100", "percent", "teen_share_afternoon", "Mean of the county's before-period teen_share_afternoon over its before-period school months, months with no afternoon drivers left out (step 25).", "Predictor for both models."),
  list("model_variables", "bp_party_count", ">= 1", "parties per crash", "PARTY_COUNT (n_parties)", "Mean over the county's before-period school months of the monthly mean n_parties among school-month drivers, all hours and ages (step 26).", "Model (b) predictor."),
  list("model_county_year", "unit", "39 counties + Small counties (19)", "", "COUNTY", "County name, or 'Small counties (19)' for the 19 counties in size_group Under 1 pooled (steps 27-28).", "Key. Pooling rule uses before-period data only."),
  list("model_county_year", "period", "Before, After", "", "COLLISION_DATE", "Key (step 28).", ""),
  list("model_county_year", "school_year", "2016-17 to 2018-19, 2022-23 to 2024-25", "school year", "COLLISION_DATE", "Key (step 28).", ""),
  list("model_county_year", "n_teen_morning", ">= 0", "drivers", "county_month.rds", "Sum over the school year's school months of n_teen_morning (step 28).", "Publish only as '<5' when below 5."),
  list("model_county_year", "n_drivers_morning", ">= 0", "drivers", "county_month.rds", "Sum of n_drivers_morning (step 28).", ""),
  list("model_county_year", "n_teen_afternoon", ">= 0", "drivers", "county_month.rds", "Sum of n_teen_afternoon (step 28).", "Publish only as '<5' when below 5."),
  list("model_county_year", "n_drivers_afternoon", ">= 0", "drivers", "county_month.rds", "Sum of n_drivers_afternoon (step 28).", ""),
  list("model_county_year", "teen_share_morning", "0-100", "percent", "county_month.rds", "100 x n_teen_morning / n_drivers_morning for the school year (step 28).", "Numeric target, model (a)."),
  list("model_county_year", "baseline_share_year", "0-100", "percent", "teen_share_morning", "The unit's before-period morning teen share pooled over the before-period school years other than the row's own (step 29).", "Predictor; leave one year out."),
  list("model_county_year", "size_group", "Under 1, 1-10, Over 10", "", "county_size", "The unit's size_group; the pooled unit is Under 1 (step 30).", "Predictor."),
  list("model_county_year", "bp_share_afternoon", "0-100", "percent", "county_month.rds", "The unit's before-period afternoon teen share pooled over all before-period school months (step 30).", "Predictor."),
  list("model_county_year", "bp_party_count", ">= 1", "parties per crash", "PARTY_COUNT (n_parties)", "Mean n_parties over the unit's before-period school-month drivers, all hours and ages (step 30).", "Predictor, model (b)."),
  list("model_county_year", "below_baseline_year", "0, 1", "", "teen_share_morning, baseline_share_year", "After-period rows: 1 if teen_share_morning < baseline_share_year, else 0 (ties 0); missing on before-period rows (step 31).", "Yes-or-no target, model (b).")))
setnames(proj, c("file", "name", "allowed", "units", "from", "transform", "notes"))
proj_codes <- list(period = c("Before", "Between", "After", "Not school month"), age_group = c("16-18", "25-64", "Other", "Unknown"),
                   window = c("Morning", "Afternoon", "Other"), month = as.character(1:12), hour = as.character(0:23),
                   below_baseline = c("0", "1"), below_baseline_year = c("0", "1"), size_group = c("Under 1", "1-10", "Over 10"), school_month = c("TRUE", "FALSE"), law_on = c("TRUE", "FALSE"), teen = c("TRUE", "FALSE"))
proj_range <- list(teen_share_morning = c(0, 100), teen_share_afternoon = c(0, 100), teen_share_all_day = c(0, 100),
                   baseline_share = c(0, 100), n_drivers_morning = c(0, Inf), n_teen_morning = c(0, Inf),
                   n_drivers_afternoon = c(0, Inf), n_teen_afternoon = c(0, Inf), n_drivers_all_day = c(0, Inf),
                   n_teen_all_day = c(0, Inf), n_crashes_before = c(0, Inf), county_size = c(0, Inf),
                   baseline_share_loyo = c(0, 100), baseline_share_year = c(0, 100), bp_share_afternoon = c(0, 100), bp_party_count = c(1, Inf))

# ---- Labels Katie wrote where the dictionary is silent (approved 2026-12-08) ----------
katie_labels <- c(
  "drivers:county" = "County", "drivers:CITY" = "City", "drivers:month" = "Crash month",
  "drivers:school_month" = "On a school-month day", "drivers:school_year" = "School year",
  "drivers:period" = "Study period", "drivers:law_on" = "SB 328 in effect", "drivers:age_group" = "Driver age group",
  "drivers:teen" = "Teen driver (16-18)", "drivers:hour" = "Crash hour", "drivers:window" = "Time-of-day window",
  "county_month:county" = "County", "county_month:period" = "Study period", "county_month:school_year" = "School year",
  "county_month:month" = "Month", "county_month:n_drivers_morning" = "Morning drivers aged 16-18 or 25-64",
  "county_month:n_teen_morning" = "Morning teen drivers", "county_month:teen_share_morning" = "Morning teen share",
  "county_month:n_drivers_afternoon" = "Afternoon drivers aged 16-18 or 25-64",
  "county_month:n_teen_afternoon" = "Afternoon teen drivers", "county_month:teen_share_afternoon" = "Afternoon teen share",
  "county_month:n_drivers_all_day" = "All-day drivers aged 16-18 or 25-64", "county_month:n_teen_all_day" = "All-day teen drivers",
  "county_month:teen_share_all_day" = "All-day teen share",
  "county_month:baseline_share" = "Before-period baseline morning teen share",
  "county_month:below_baseline" = "Below baseline (yes/no target)",
  "county:county" = "County", "county:n_crashes_before" = "Before-period crashes", "county:county_size" = "County size",
  # model_variables and model_county_year labels: proposed by Claude, approved by Katie 2026-12-09
  "model_variables:county" = "County", "model_variables:school_year" = "School year", "model_variables:month" = "Month",
  "model_variables:baseline_share_loyo" = "Baseline share, own year left out", "model_variables:size_group" = "County size group",
  "model_variables:bp_share_afternoon" = "Before-period afternoon teen share", "model_variables:bp_party_count" = "Before-period parties per crash",
  "model_county_year:unit" = "County or pooled small counties", "model_county_year:period" = "Study period", "model_county_year:school_year" = "School year",
  "model_county_year:n_teen_morning" = "Morning teen drivers", "model_county_year:n_drivers_morning" = "Morning drivers aged 16-18 or 25-64",
  "model_county_year:n_teen_afternoon" = "Afternoon teen drivers", "model_county_year:n_drivers_afternoon" = "Afternoon drivers aged 16-18 or 25-64",
  "model_county_year:teen_share_morning" = "Morning teen share", "model_county_year:baseline_share_year" = "Baseline share, own year left out",
  "model_county_year:size_group" = "County size group", "model_county_year:bp_share_afternoon" = "Before-period afternoon teen share",
  "model_county_year:bp_party_count" = "Before-period parties per crash", "model_county_year:below_baseline_year" = "Below baseline (yes/no target)")
katie_label <- function(f, nm) { x <- katie_labels[paste0(f, ":", nm)]; if (is.na(x)) "" else unname(x) }

# ---- 4. Build one row per column ------------------------------------------------------
esc <- function(x) gsub("|", "\\|", gsub("\n", " ", x), fixed = TRUE)
fmtn <- function(x) trimws(formatC(x, format = "fg", digits = 6, big.mark = ","))
typ <- function(x) switch(class(x)[1], IDate = "date", Date = "date", ordered = "ordered factor", factor = "factor",
                          integer = "whole number", numeric = "number", logical = "TRUE/FALSE", character = "text", class(x)[1])
is_miss <- function(x) if (is.character(x)) is.na(x) | x == "" else is.na(x)
observed <- function(x, name) {
  if (name %in% c("crash_id", "party_id")) return("Not shown (identifier).")
  y <- x[!is_miss(x)]
  if (!length(y)) return("All missing.")
  if (inherits(y, "Date") || is.numeric(y)) return(sprintf("%s to %s", if (inherits(y, "Date")) as.character(min(y)) else fmtn(min(y)),
                                                            if (inherits(y, "Date")) as.character(max(y)) else fmtn(max(y))))
  tb <- sort(table(as.character(y)), decreasing = TRUE)
  if (length(tb) <= 12) return(paste(sprintf("%s (%s)", names(tb), format(as.integer(tb), big.mark = ",", trim = TRUE)), collapse = "; "))
  sprintf("%s distinct; most common: %s", format(length(tb), big.mark = ","),
          paste(sprintf("%s (%s)", names(tb)[1:5], format(as.integer(tb[1:5]), big.mark = ",", trim = TRUE)), collapse = "; "))
}
outside <- function(x, codes = NULL, rng = NULL) {
  y <- x[!is_miss(x)]
  if (!is.null(codes)) { bad <- as.character(y)[!as.character(y) %in% codes]; return(bad) }
  if (!is.null(rng)) { n <- suppressWarnings(as.numeric(as.character(y)))
    ok <- !is.na(n) & ((n >= rng[1] & n <= rng[2]) | n %in% rng[-(1:2)])
    return(as.character(y)[!ok]) }
  character(0)
}
label_codes <- function(vals) if (!length(vals)) "Not stated in the dictionary" else
  if (length(vals) <= 12) paste(vals, collapse = "; ") else paste0(paste(head(vals, 12), collapse = "; "), "; ... (", length(vals), " entries in the dictionary)")

rows <- list(); oor <- list(); rules <- list()
for (f in names(proc)) {
  dt <- proc[[f]]
  for (nm in names(dt)) {
    x <- dt[[nm]]; pm <- 100 * mean(is_miss(x))
    pj <- proj[file == f & name == nm]
    raw <- if (nm %in% names(renamed)) renamed[[nm]] else if (nm %in% raw_hdr) nm else NA_character_
    if (f == "drivers" && !is.na(raw)) {
      tbl <- raw_table[[raw]]; d <- find_dict(raw, tbl)
      undoc <- is.null(d) || d$desc == ""
      label <- if (undoc) katie_label(f, nm) else d$item
      defn <- if (undoc) "Not described in the SWITRS codebook (its entry has no description); label is Katie's, approved 2026-12-08." else
        sprintf("\"%s\" (SWITRS codebook, %s, row %s)", d$desc, d$section, d$var)
      stated <- if (is.null(d)) "Not stated in the dictionary" else label_codes(d$vals[[1]])
      codes <- NULL; rng <- num_range[[nm]] %||% num_range[[raw]]
      if (is.null(rng) && !is.null(d)) {
        src <- if (raw %in% names(same_as)) find_dict(same_as[[raw]], tbl) else d
        cl <- if (!is.null(src)) parse_codes(src$vals[[1]]) else character(0)
        if (length(cl) >= 2) codes <- cl
        if (raw %in% names(same_as)) stated <- sprintf("Same as %s: %s", same_as[[raw]], label_codes(src$vals[[1]]))
      }
      # Analysis columns: compare against labels after recoding
      # Recoded columns: allowed values are the dictionary's labels (text after "code - ")
      dict_labels <- function() sub("^\\S+ - ", "", d$vals[[1]])
      if (nm %in% c("severity", "weekday", "lighting")) codes <- dict_labels()
      if (nm == "at_fault") codes <- c("TRUE", "FALSE")
      if (nm == "party_type") codes <- "Driver"
      if (nm == "county") codes <- NULL
      if (nm == "crash_time_hhmm") { codes <- NULL; rng <- NULL
        tt <- x[!is.na(x)]; bad <- tt[!(as.integer(substr(tt, 1, 2)) <= 23 & as.integer(substr(tt, 3, 4)) <= 59)]
      } else bad <- outside(x, codes, rng)
      if (nm == "age") stated <- "0 to 125+ (998=UNKNOWN); 998 set to missing in cleaning"
      tf <- if (nm %in% names(renamed)) renamed_tf[[nm]] else
        paste0("Unchanged apart from steps 2-4: read as text, spaces trimmed, Alameda's 'NA' text set to blank; one row per driver",
               switch(tbl, crash = " (same value on every row of a crash).", party = " (the driver's own value).",
                      victim = "; value taken from the party's first row in the raw file, so it describes one victim only."))
      unit <- units_raw[nm] %|% units_raw[raw] %|% (if (!is.null(codes)) "code" else "")
      nt <- raw_notes[nm] %|% raw_notes[raw] %|% ""
      row <- data.table(file = f, name = nm, label = label, type = typ(x), units = unit, stated = stated,
                        observed = observed(x, nm), pct_missing = pm, from = sprintf("%s (%s table)", raw, tbl),
                        transform = tf, definition = defn, notes = nt)
    } else if (nrow(pj)) {
      codes <- proj_codes[[nm]]; rng <- proj_range[[nm]]
      if (nm %in% c("county")) codes <- NULL
      if (nm == "month" && f %in% c("county_month", "model_variables")) codes <- as.character(c(9:12, 1:5))
      if (nm == "period" && f %in% c("county_month", "model_county_year")) codes <- c("Before", "After")
      bad <- outside(x, codes, rng)
      row <- data.table(file = f, name = nm, label = katie_label(f, nm), type = typ(x), units = pj$units, stated = pj$allowed,
                        observed = observed(x, nm), pct_missing = pm, from = pj$from, transform = pj$transform,
                        definition = "Project variable, not in the SWITRS codebook; defined in documentation/proposal.md and documentation/cleaning_plan.md (rule under 'How it was transformed').",
                        notes = pj$notes)
    } else stop("No metadata for ", f, "$", nm)
    if (length(bad)) {
      tb <- sort(table(bad), decreasing = TRUE)
      oor[[length(oor) + 1]] <- data.table(file = f, name = nm, n = length(bad), stated = row$stated,
                                           values = paste(sprintf("%s (%s)", names(tb)[1:min(8, length(tb))],
                                                                  format(as.integer(tb[1:min(8, length(tb))]), big.mark = ",", trim = TRUE)), collapse = "; "))
      row[, notes := paste0(notes, if (nzchar(notes)) " " else "", sprintf("%s values outside the stated values or range.", format(length(bad), big.mark = ",")))]
    }
    rows[[length(rows) + 1]] <- row
    rules[[length(rows)]] <- data.table(file = f, variable = nm,
      kind = if (!is.null(codes)) "values" else if (!is.null(rng)) "range" else if (nm == "county") "count" else "none",
      min = if (!is.null(rng)) rng[1] else NA_real_, max = if (!is.null(rng)) rng[2] else NA_real_,
      extra = if (!is.null(rng) && length(rng) > 2) paste(rng[-(1:2)], collapse = ";") else "",
      allowed = if (!is.null(codes)) paste(codes, collapse = "|") else if (nm == "county") "58" else "")
  }
}
cb <- rbindlist(rows); oor <- rbindlist(oor)

# ---- 5. Write the markdown ------------------------------------------------------------
n_cols <- vapply(proc, ncol, 1L)
tab <- function(d) c("| # | Variable | Label | Type | Units | Allowed values or range (stated) | Observed in processed file | % missing | From raw column(s) | How it was transformed | Definition and where | Notes |",
                     "|---|---|---|---|---|---|---|---|---|---|---|---|",
                     sprintf("| %d | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s | %s |", seq_len(nrow(d)), d$name, esc(d$label), d$type,
                             esc(d$units), esc(d$stated), esc(d$observed), formatC(d$pct_missing, format = "f", digits = 2),
                             esc(d$from), esc(d$transform), esc(d$definition), esc(d$notes)))
desc <- c(drivers = "one row per driver (CASE_ID + PARTY_NUMBER with PARTY_TYPE 1)",
          county_month = "one row per county x Before/After school year x school month",
          county = "one row per county",
          model_variables = "one row per county x Before/After school year x school month (model predictors, scripts/09_model_variables.R)",
          model_county_year = "one row per county (19 smallest pooled) x Before/After school year (both models, scripts/09_model_variables.R)")
out <- c("# Codebook",
  "",
  sprintf("Made by `scripts/04_make_codebook.R` on %s from the processed files in `data/processed` (made by `scripts/03_clean_data.R`) and the publisher's data dictionary, the TIMS SWITRS codebook (https://tims.berkeley.edu/help/crashdata/switrs-codebook.php, saved as `data/raw/switrs-codebook.php`).", format(Sys.Date())),
  "",
  "How to read it:",
  "",
  "- **Label** is the dictionary's \"Item Name\". Where the dictionary is silent (raw columns with no description and project variables the dictionary does not define), the label is Katie's, approved 2026-12-08.",
  "- **Definition and where** quotes the dictionary's description and names the table (Crash, Party or Victim Table) and the row. Where the dictionary has no description, the cell says so and points to where the project defines the variable.",
  "- **Allowed values or range (stated)** is what the dictionary (or, for project variables, the proposal) says the values can be. For long code lists, only the first 12 entries are shown.",
  "- **Observed** and **% missing** are computed from the processed file. Missing means empty (NA, or blank text). Codes that mean 'not stated', such as `-`, count as values, not as missing.",
  "- Step numbers refer to `documentation/cleaning_plan.md` and `documentation/wrangling_log.md`.",
  "- Values are counts of rows in each file; in the driver file, a crash column counts each crash once per driver.",
  "")
for (f in names(proc)) {
  d <- cb[file == f]
  out <- c(out, sprintf("## %s.rds: %s", f, desc[[f]]), "",
           sprintf("%s rows x %d columns; %d codebook rows.", format(nrow(proc[[f]]), big.mark = ","), ncol(proc[[f]]), nrow(d)), "",
           tab(d), "")
}
out <- c(out, "## Variables coded 0 and 1", "",
  "These enter correlations as numbers: R counts TRUE as 1 and FALSE as 0. Missing stays missing.", "",
  "| File | Variable | Coded 1 | Coded 0 | Missing |", "|---|---|---|---|---|",
  "| county_month | below_baseline | After-period county-month whose morning teen share is below the county's before-period baseline for the same calendar month | After-period county-month whose share is equal to or above the baseline (ties = 0) | Before-period rows; after-period rows with no morning share, or a baseline that is missing or 0 |",
  "| model_county_year | below_baseline_year | After-period county-school-year whose morning teen share is below the unit's before-period share (baseline_share_year); the target of model (b), re-created in scripts/12_model_classification.R as `below` and checked equal | After-period county-school-year whose share is equal to or above that share (ties = 0) | Before-period rows (no target there) |",
  "| drivers | at_fault | TRUE: party at fault (AT_FAULT = Y) | FALSE: not at fault (AT_FAULT = N) | none |",
  "| drivers | teen | TRUE: driver aged 16-18 | FALSE: driver aged 25-64 | all other ages and unknown age |",
  "| drivers | law_on | TRUE: crash on or after 2022-07-01 | FALSE: crash before 2022-07-01 | none |",
  "| drivers | school_month | TRUE: Sept 1 - May 31, excluding Dec 18-31 | FALSE: any other date | none |",
  "| (exploration only) | period_after | period = After | period = Before | none; made from `period` by scripts/06_explore.R for the correlation matrix, not stored in a processed file |",
  "")
out <- c(out, "## Check", "",
  sprintf("- Codebook rows: drivers %d, county_month %d, county %d, model_variables %d, model_county_year %d; total %d.", sum(cb$file == "drivers"), sum(cb$file == "county_month"),
          sum(cb$file == "county"), sum(cb$file == "model_variables"), sum(cb$file == "model_county_year"), nrow(cb)),
  sprintf("- Columns in the processed files: drivers %d, county_month %d, county %d, model_variables %d, model_county_year %d; total %d. %s", n_cols[["drivers"]], n_cols[["county_month"]],
          n_cols[["county"]], n_cols[["model_variables"]], n_cols[["model_county_year"]], sum(n_cols), if (nrow(cb) == sum(n_cols) && all(cb[, .N, by = file]$N == n_cols)) "They match." else "THEY DO NOT MATCH."),
  "", "## Variables with observed values outside the stated values or range", "",
  if (nrow(oor)) c("| File | Variable | Values outside | Stated | Examples (count) |", "|---|---|---|---|---|",
                   sprintf("| %s | %s | %s | %s | %s |", oor$file, oor$name, format(oor$n, big.mark = ","), esc(oor$stated), esc(oor$values)))
  else "None.", "",
  "Variables with no stated values or range in the dictionary (free text, IDs, deprecated columns without values) cannot be checked and are not listed here.")
writeLines(out, out_file)
# Machine-readable copy of the stated values and ranges, used by scripts/05_validate.R
fwrite(rbindlist(rules), "documentation/codebook_rules.csv")
stopifnot(nrow(cb) == sum(n_cols))
cat(sprintf("Wrote %s: %d rows for %d columns. %d variables have values outside the stated values or range.\n",
            out_file, nrow(cb), sum(n_cols), nrow(oor)))
