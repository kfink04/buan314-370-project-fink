# 02_audit_raw_data.R
# Read-only audit of the 58 raw county files in data/raw.
#
# What it does: profiles every column (type, share missing, distinct values,
# numeric summaries or most common values) and looks for problems: duplicated
# identifiers, impossible or implausible values, categories written more than
# one way, dates outside the stated period, columns stored as the wrong type,
# and columns or values the data dictionary does not explain.
#
# What it does NOT do: it changes nothing in data/raw, drops nothing and saves
# no data file. Its only output is documentation/data_audit.md.
#
# Privacy (CLAUDE.md): CASE_ID and PARTY_NUMBER are never printed. Example rows
# are pointed to by file name and spreadsheet row number instead. Officer IDs,
# road names, beats and reporting districts get no "most common values", and
# coordinates are never printed row by row (summaries rounded to 0.1 degree).
#
# Run from the project folder: source("scripts/02_audit_raw_data.R")

suppressPackageStartupMessages(library(data.table))
set.seed(314)

raw_dir  <- "data/raw"
out_file <- "documentation/data_audit.md"
period   <- as.IDate(c("2016-09-01", "2025-05-31"))   # stated download period
ca_box   <- list(lat = c(32.5, 42.1), lon = c(-124.5, -114.1))

files <- sort(list.files(raw_dir, pattern = "_merged_crashes_parties_victims\\.csv$",
                         full.names = TRUE))
if (length(files) != 58) stop("Expected 58 county files in data/raw, found ", length(files))
md5_before <- tools::md5sum(c(files, file.path(raw_dir, "switrs-codebook.php")))
county_of  <- function(f) sub("_merged_crashes_parties_victims\\.csv$", "", basename(f))

# ---------------------------------------------------------------------------
# 1. Data dictionary: variable names, descriptions and listed codes
# ---------------------------------------------------------------------------
html <- paste(readLines(file.path(raw_dir, "switrs-codebook.php"), warn = FALSE,
                        encoding = "UTF-8"), collapse = "\n")
html <- gsub("(?s)<!--.*?-->", "", html, perl = TRUE)
strip <- function(s) {
  s <- gsub("<[^>]+>", " ", s)
  s <- gsub("&amp;", "&", s, fixed = TRUE); s <- gsub("&quot;", "\"", s, fixed = TRUE)
  trimws(gsub("\\s+", " ", s))
}
grab <- function(s, pat) regmatches(s, gregexpr(pat, s, perl = TRUE))[[1]]
cb_rows <- grab(html, "(?s)<tr>.*?</tr>")
cb <- rbindlist(lapply(cb_rows, function(r) {
  td <- grab(r, "(?s)<td[^>]*>.*?</td>")
  if (length(td) < 4) return(NULL)
  li <- grab(td[4], "(?s)<li[^>]*>.*?</li>")
  vals <- if (length(li)) vapply(li, strip, "") else strip(td[4])
  data.table(var = strip(td[2]), desc = strip(td[3]), vals = list(unname(vals)))
}))
cb <- cb[!duplicated(var)]

parse_codes <- function(vals) {
  out <- character(0)
  for (v in vals) {
    lv <- tolower(v)
    if (v == "") next
    if (grepl("^- or blank", lv))   { out <- c(out, "-", ""); next }
    if (grepl("^00 or blank", lv))  { out <- c(out, "00", ""); next }
    if (grepl("^99 or dash", lv))   { out <- c(out, "99", "-"); next }
    if (grepl("^y or blank", lv))   { out <- c(out, "Y", ""); next }
    if (grepl("^blank", lv))        { out <- c(out, ""); next }
    m <- regmatches(v, regexec("^(\\S+) thru (\\S+) -", v))[[1]]
    if (length(m)) {
      out <- c(out, if (grepl("^[0-9]+$", m[2])) as.character(as.integer(m[2]):as.integer(m[3]))
                    else LETTERS[match(m[2], LETTERS):match(m[3], LETTERS)])
      next
    }
    m <- regmatches(v, regexec("^(\\S+) -( |$)", v))[[1]]
    if (length(m)) { out <- c(out, m[2]); next }
    m <- regmatches(v, regexec("^([A-Z]{2})-", v))[[1]]
    if (length(m)) { out <- c(out, m[2]); next }
  }
  unique(out)
}
cb[, codes := lapply(vals, parse_codes)]
# Codes whose label is empty in the dictionary (e.g. "19 -")
cb[, blank_label := lapply(vals, function(v) sub(" -$", "", v[grepl("^\\S+ -$", v)]))]

# Entries that say "same as ..." or "see ..." another variable
same_as <- c(WEATHER_2 = "WEATHER_1", ROAD_COND_2 = "ROAD_COND_1",
             PARTY_SAFETY_EQUIP_2 = "PARTY_SAFETY_EQUIP_1", OAF_2 = "OAF_1",
             CHP_VEH_TYPE_TOWED = "CHP_VEH_TYPE_TOWING",
             VICTIM_SAFETY_EQUIP_2 = "VICTIM_SAFETY_EQUIP_1", SECONDARY_RAMP = "PRIMARY_RAMP",
             STWD_VEHTYPE_AT_FAULT = "STWD_VEHICLE_TYPE",
             CHP_VEHTYPE_AT_FAULT = "CHP_VEH_TYPE_TOWING")
codes_for <- function(v) {
  src <- if (v %in% names(same_as)) same_as[[v]] else v
  x <- cb[var == src, codes]
  if (length(x)) x[[1]] else character(0)
}

# ---------------------------------------------------------------------------
# 2. What each column is meant to be
# ---------------------------------------------------------------------------
hdr <- names(fread(files[1], nrows = 0))
if (length(hdr) != 121) stop("Expected 121 columns")
table_of <- setNames(c(rep("crash", 80), rep("party", 32), rep("victim", 9)), hdr)
kind <- setNames(rep("categorical (coded)", length(hdr)), hdr)
kind[c("CASE_ID", "PARTY_NUMBER", "VICTIM_NUMBER")] <- "identifier"
kind[c("PROC_DATE", "COLLISION_DATE")] <- "date"
kind["COLLISION_TIME"] <- "time (HHMM)"
num_cols <- c("ACCIDENT_YEAR", "DISTANCE", "POSTMILE", "NUMBER_KILLED", "NUMBER_INJURED",
              "PARTY_COUNT", grep("^COUNT_", hdr, value = TRUE), "LATITUDE", "LONGITUDE",
              "POINT_X", "POINT_Y", "PARTY_AGE", "PARTY_NUMBER_KILLED",
              "PARTY_NUMBER_INJURED", "VEHICLE_YEAR", "VICTIM_AGE")
kind[num_cols] <- "numeric"
free_cols <- c("OFFICER_ID", "REPORTING_DISTRICT", "BEAT_NUMBER", "PRIMARY_RD", "SECONDARY_RD",
               "JURIS", "CNTY_CITY_LOC", "STATE_ROUTE", "PCF_VIOLATION", "PCF_VIOL_SUBSECTION",
               "OAF_VIOL_SECTION", "OAF_VIOLATION_SUFFIX", "VEHICLE_MAKE", "COUNTY", "CITY",
               "CALTRANS_COUNTY")
kind[free_cols] <- "categorical (no code list)"
no_top     <- c("CASE_ID", "PARTY_NUMBER", "OFFICER_ID", "PRIMARY_RD", "SECONDARY_RD",
                "BEAT_NUMBER", "REPORTING_DISTRICT")
coord_cols <- c("LATITUDE", "LONGITUDE", "POINT_X", "POINT_Y")
# Columns whose values are never printed in example rows
hide <- c("CASE_ID", "PARTY_NUMBER", "OFFICER_ID", "REPORTING_DISTRICT", "BEAT_NUMBER", "PRIMARY_RD",
          "SECONDARY_RD", coord_cols)
unknown_code <- list(PARTY_AGE = 998, VICTIM_AGE = c(998, 999), VEHICLE_YEAR = 9999)

# ---------------------------------------------------------------------------
# 3. Helpers for collecting problems and example rows
# ---------------------------------------------------------------------------
num  <- function(x) suppressWarnings(as.numeric(x))
miss <- function(x) x == "" | x == "NA"
probs <- list()
reg <- function(key, cat, what, unit, dt, idx, cols) {
  if (is.null(probs[[key]])) probs[[key]] <<- list(cat = cat, what = what, unit = unit, n = 0, ex = list())
  idx[is.na(idx)] <- FALSE
  probs[[key]]$n <<- probs[[key]]$n + sum(idx)
  if (any(idx)) {
    e <- dt[which(idx)[seq_len(min(3, sum(idx)))], c("file", "row", cols), with = FALSE]
    probs[[key]]$ex[[length(probs[[key]]$ex) + 1]] <<- e
  }
}
counts   <- vector("list", length(hdr)); names(counts) <- hdr
types    <- list()
case_ids <- list()
lead0    <- list()
spaces   <- list()

# ---------------------------------------------------------------------------
# 4. Read each county file and check it
# ---------------------------------------------------------------------------
for (f in files) {
  cty <- county_of(f)
  message("Auditing ", cty)
  # How R/data.table would store each column if read with default settings
  types[[cty]] <- vapply(fread(f, showProgress = FALSE), function(x) class(x)[1], "")
  d <- fread(f, colClasses = "character", na.strings = NULL, strip.white = FALSE, showProgress = FALSE)
  d[, `:=`(file = basename(f), row = .I + 1L)]          # row = spreadsheet row (header is row 1)

  # -- Spaces at the start or end of a value (a default read strips them silently) --
  for (v in hdr) {
    x <- d[[v]]; sp <- x != "" & grepl("^\\s|\\s$", x)
    if (any(sp)) spaces[[v]] <- rbind(spaces[[v]], data.table(n = sum(sp),
                                      ex = list(d[which(sp)[1:min(3, sum(sp))], c("file", "row", v), with = FALSE])))
    if (any(sp)) set(d, j = v, value = trimws(x))      # in memory only: the rest of the audit compares trimmed values
  }


  for (v in hdr) {
    tb <- d[, .N, by = c(v)]; setnames(tb, 1, "value")
    counts[[v]] <- rbind(counts[[v]], tb)
  }
  case_ids[[cty]] <- unique(d$CASE_ID)

  # -- Identifiers and structure --
  reg("D1", "Duplicated identifiers", "Same CASE_ID + PARTY_NUMBER + VICTIM_NUMBER on more than one row",
      "rows", d, duplicated(d, by = c("CASE_ID", "PARTY_NUMBER", "VICTIM_NUMBER")), "VICTIM_NUMBER")
  reg("D2", "Duplicated identifiers", "Row identical to another row in every column",
      "rows", d, duplicated(d, by = hdr), "VICTIM_NUMBER")
  pv <- d[, .(nblank = sum(miss(VICTIM_NUMBER)), nvic = sum(!miss(VICTIM_NUMBER)), r = row[1]),
          by = .(CASE_ID, PARTY_NUMBER)]
  pv[, file := basename(f)]; setnames(pv, "r", "row")
  reg("D3", "Duplicated identifiers", "Party with both a no-victim row and victim rows, or with more than one no-victim row",
      "parties", pv, (pv$nblank > 0 & pv$nvic > 0) | pv$nblank > 1, c("nblank", "nvic"))

  cr <- d[!duplicated(CASE_ID)]
  pt <- d[!duplicated(d, by = c("CASE_ID", "PARTY_NUMBER"))]
  np <- pt[, .N, by = CASE_ID]; cr[np, n_parties := i.N, on = "CASE_ID"]
  kp <- pt[, .(k = sum(num(PARTY_NUMBER_KILLED), na.rm = TRUE)), by = CASE_ID]
  cr[kp, party_killed_sum := i.k, on = "CASE_ID"]

  # -- Impossible or implausible values --
  a <- num(pt$PARTY_AGE)
  reg("I1", "Impossible or implausible values", "PARTY_AGE outside 0-125 and not the unknown code 998",
      "parties", pt, !is.na(a) & !(a %in% 0:125) & a != 998, c("PARTY_TYPE", "PARTY_AGE"))
  reg("I2", "Impossible or implausible values", "Driver (PARTY_TYPE 1) younger than 15 (too young to hold even a learner's permit)",
      "drivers", pt, pt$PARTY_TYPE == "1" & !is.na(a) & a < 15,
      c("PARTY_TYPE", "PARTY_AGE", "STWD_VEHICLE_TYPE", "PARTY_SEX"))
  va <- num(d$VICTIM_AGE)
  reg("I3", "Impossible or implausible values", "VICTIM_AGE outside 0-125 and not the codes 998 (not stated) or 999 (fatal fetus)",
      "rows", d, !is.na(va) & !(va %in% 0:125) & !(va %in% c(998, 999)), c("VICTIM_ROLE", "VICTIM_AGE"))
  vy <- num(pt$VEHICLE_YEAR)
  reg("I4", "Impossible or implausible values", "VEHICLE_YEAR before 1900 or more than one year after the crash year (9999 = not stated excluded)",
      "parties", pt, !is.na(vy) & vy != 9999 & (vy < 1900 | vy > num(pt$ACCIDENT_YEAR) + 1),
      c("ACCIDENT_YEAR", "VEHICLE_YEAR", "STWD_VEHICLE_TYPE"))
  t  <- num(cr$COLLISION_TIME); hh <- t %/% 100; mm <- t %% 100
  reg("I5", "Impossible or implausible values", "COLLISION_TIME not a real clock time and not the unknown code 2500-2559",
      "crashes", cr, !is.na(t) & !(hh <= 23 & mm <= 59) & !(t >= 2500 & t <= 2559) | miss(cr$COLLISION_TIME),
      c("COLLISION_TIME"))
  reg("I6", "Impossible or implausible values", "COLLISION_TIME is the unknown code 2500-2559 (documented, but these crashes cannot be put in a time window)",
      "crashes", cr, !is.na(t) & t >= 2500 & t <= 2559, c("COLLISION_DATE", "COLLISION_TIME"))
  k <- num(cr$NUMBER_KILLED); s <- cr$COLLISION_SEVERITY
  reg("I7", "Impossible or implausible values", "NUMBER_KILLED and COLLISION_SEVERITY disagree (deaths but not fatal, or fatal with no deaths)",
      "crashes", cr, (k > 0 & s != "1") | (s == "1" & k == 0), c("COLLISION_SEVERITY", "NUMBER_KILLED"))
  reg("I8", "Impossible or implausible values", "COLLISION_SEVERITY 0 (no injury) although TIMS holds fatal and injury crashes only",
      "crashes", cr, s == "0", c("COLLISION_SEVERITY", "NUMBER_KILLED", "NUMBER_INJURED"))
  inj <- num(cr$COUNT_SEVERE_INJ) + num(cr$COUNT_VISIBLE_INJ) + num(cr$COUNT_COMPLAINT_PAIN)
  reg("I9", "Impossible or implausible values", "NUMBER_INJURED differs from COUNT_SEVERE_INJ + COUNT_VISIBLE_INJ + COUNT_COMPLAINT_PAIN",
      "crashes", cr, num(cr$NUMBER_INJURED) != inj,
      c("NUMBER_INJURED", "COUNT_SEVERE_INJ", "COUNT_VISIBLE_INJ", "COUNT_COMPLAINT_PAIN"))
  reg("I10", "Impossible or implausible values", "COUNT_PED_KILLED or COUNT_PED_INJURED above 1 (dictionary says 0 or 1 per crash)",
      "crashes", cr, num(cr$COUNT_PED_KILLED) > 1 | num(cr$COUNT_PED_INJURED) > 1,
      c("COUNT_PED_KILLED", "COUNT_PED_INJURED", "PEDESTRIAN_ACCIDENT"))
  reg("I11", "Impossible or implausible values", "PARTY_COUNT differs from the number of parties in the file for that crash",
      "crashes", cr, is.na(num(cr$PARTY_COUNT)) | num(cr$PARTY_COUNT) != cr$n_parties, c("PARTY_COUNT", "n_parties"))
  reg("I12", "Impossible or implausible values", "NUMBER_KILLED differs from the sum of PARTY_NUMBER_KILLED over the crash's parties",
      "crashes", cr, k != cr$party_killed_sum, c("NUMBER_KILLED", "party_killed_sum"))
  cd <- as.IDate(cr$COLLISION_DATE, optional = TRUE)
  dow <- as.character((as.integer(format(cd, "%u"))))
  reg("I13", "Impossible or implausible values", "DAY_OF_WEEK does not match the weekday of COLLISION_DATE",
      "crashes", cr, !is.na(cd) & dow != cr$DAY_OF_WEEK, c("COLLISION_DATE", "DAY_OF_WEEK"))
  reg("I14", "Impossible or implausible values", "ACCIDENT_YEAR does not match the year of COLLISION_DATE",
      "crashes", cr, !is.na(cd) & format(cd, "%Y") != cr$ACCIDENT_YEAR, c("COLLISION_DATE", "ACCIDENT_YEAR"))
  pd <- as.IDate(cr$PROC_DATE, optional = TRUE)
  reg("I15", "Impossible or implausible values", "PROC_DATE (last change to the case) earlier than COLLISION_DATE",
      "crashes", cr, !is.na(pd) & !is.na(cd) & pd < cd, c("COLLISION_DATE", "PROC_DATE"))
  for (pr in list(c("LATITUDE", "LONGITUDE", "I16"), c("POINT_Y", "POINT_X", "I17"))) {
    la <- num(cr[[pr[1]]]); lo <- num(cr[[pr[2]]])
    reg(pr[3], "Impossible or implausible values",
        sprintf("%s/%s outside California (32.5 to 42.1 N, 124.5 to 114.1 W); values not shown for privacy", pr[1], pr[2]),
        "crashes", cr, !is.na(la) & !is.na(lo) & (la < ca_box$lat[1] | la > ca_box$lat[2] |
                                                  lo < ca_box$lon[1] | lo > ca_box$lon[2]), "COUNTY")
  }
  gap <- pmax(abs(num(cr$LATITUDE) - num(cr$POINT_Y)), abs(num(cr$LONGITUDE) - num(cr$POINT_X)))
  reg("I18", "Impossible or implausible values",
      "The officer's GPS point (LATITUDE/LONGITUDE) and SafeTREC's geocoded point (POINT_Y/POINT_X) for the same crash are more than 0.5 degree (about 35 miles) apart, so at least one is wrong; values not shown",
      "crashes", cr, !is.na(gap) & gap > 0.5, c("COUNTY", "CITY"))
  dist <- num(cr$DISTANCE)
  reg("I20", "Impossible or implausible values", "DISTANCE from the intersection negative or over 52,800 feet (10 miles)",
      "crashes", cr, !is.na(dist) & (dist < 0 | dist > 52800), c("DISTANCE", "DIRECTION"))

  # -- Categories written more than one way --
  na_txt <- d[, Reduce(`+`, lapply(.SD, function(x) x == "NA")), .SDcols = hdr]
  reg("S1", "Categories written more than one way", "Missing value written as the text NA (other files leave the cell blank); count is rows with at least one NA cell",
      "rows", d, na_txt > 0, c("DIRECTION", "STATE_HWY_IND", "VICTIM_NUMBER"))
  dg <- d$VICTIM_DEGREE_OF_INJURY
  reg("S3", "Categories written more than one way", "VICTIM_DEGREE_OF_INJURY uses the old codes 2/3/4; the dictionary says these mean the same as the new codes 5/6/7, which also appear",
      "rows", d, dg %in% c("2", "3", "4"), c("ACCIDENT_YEAR", "VICTIM_DEGREE_OF_INJURY"))
  reg("S4", "Categories written more than one way", "SP_INFO_2 (cell phone) uses the old letter codes B/C/D alongside the newer number codes 1-4",
      "parties", pt, pt$SP_INFO_2 %in% c("B", "C", "D"), c("ACCIDENT_YEAR", "SP_INFO_2"))
  reg("S5", "Categories written more than one way", "INATTENTION uses P (cell phone, form before 7/03) alongside A/B (cell phone handheld/handsfree)",
      "parties", pt, pt$INATTENTION == "P", c("ACCIDENT_YEAR", "INATTENTION"))

  # -- Dates --
  reg("T1", "Dates outside the stated period", "COLLISION_DATE missing, not a date, or outside 2016-09-01 to 2025-05-31",
      "crashes", cr, is.na(cd) | cd < period[1] | cd > period[2], c("COLLISION_DATE"))
  reg("T2", "Dates outside the stated period", "COLLISION_DATE on a Saturday or Sunday (the download was Monday-Friday)",
      "crashes", cr, !is.na(cd) & as.integer(format(cd, "%u")) >= 6, c("COLLISION_DATE", "DAY_OF_WEEK"))

  # -- Leading zeros that a numeric read would remove --
  for (v in hdr) {
    x <- d[[v]]
    lz <- grepl("^0[0-9]+$", x)
    if (any(lz)) lead0[[v]] <- rbind(lead0[[v]], data.table(county = cty, n = sum(lz),
                                    ex = list(d[which(lz)[1:min(3, sum(lz))], c("file", "row", v), with = FALSE])))
  }
  rm(d, cr, pt, pv); invisible(gc())
}

# Cross-file: the same CASE_ID in two county files
ids <- rbindlist(lapply(names(case_ids), function(c) data.table(CASE_ID = case_ids[[c]], county = c)))
dup_ids <- ids[CASE_ID %in% ids[duplicated(CASE_ID), CASE_ID]]
probs$D4 <- list(cat = "Duplicated identifiers", what = "Same CASE_ID appears in more than one county file",
                 unit = "crashes", n = uniqueN(dup_ids$CASE_ID), ex = list())
if (nrow(dup_ids)) {
  ex <- dup_ids[, .(files = paste(county, collapse = " and ")), by = CASE_ID][1:min(3, .N), .(files)]
  probs$D4$ex <- list(ex)
}

# ---------------------------------------------------------------------------
# 5. Column profile
# ---------------------------------------------------------------------------
N <- sum(counts$CASE_ID$N)
fmt  <- function(x, d = 2) ifelse(is.na(x), "", formatC(x, format = "f", digits = d))
show <- function(v) { v[v == ""] <- "(blank)"; gsub("|", "\\|", v, fixed = TRUE) }
wmedian <- function(x, w) { o <- order(x); x <- x[o]; cw <- cumsum(w[o]); tot <- sum(w)
  (x[which(cw >= tot / 2)[1]] + x[which(cw >= tot / 2 + 0.5)[1]]) / 2 }
stype <- function(v) { tt <- vapply(types, function(z) z[[v]], ""); u <- table(tt)
  if (length(u) == 1) return(names(u))
  paste(sprintf("%s (%d files)", names(u), as.integer(u)), collapse = "; ") }

profile <- rbindlist(lapply(hdr, function(v) {
  tb <- counts[[v]][, .(N = sum(N)), by = value][order(-N)]
  mis <- tb[value %in% c("", "NA"), sum(N)]
  r <- data.table(column = v, table = table_of[[v]], kind = kind[[v]], stored_as = stype(v),
                  pct_missing = 100 * mis / N, distinct = tb[!value %in% c("", "NA"), .N],
                  min = "", median = "", mean = "", max = "", top = "", note = "")
  ok <- tb[!value %in% c("", "NA")]
  if (kind[[v]] %in% c("numeric", "time (HHMM)")) {
    x <- num(ok$value); w <- ok$N; good <- !is.na(x)
    dg <- if (v %in% coord_cols) 1 else if (all(x[good] == round(x[good]))) 0 else 2
    r[, `:=`(min = fmt(min(x[good]), dg), median = fmt(wmedian(x[good], w[good]), if (v %in% coord_cols) 1 else 1),
             mean = fmt(weighted.mean(x[good], w[good]), if (v %in% coord_cols) 1 else 2), max = fmt(max(x[good]), dg))]
    nonnum <- ok[!good]
    if (nrow(nonnum)) r[, note := paste0("Not numbers: ", paste(sprintf("%s (%s)", show(nonnum$value), format(nonnum$N, big.mark = ",")), collapse = ", "), ". ")]
    if (v %in% names(unknown_code)) {
      keep <- good & !(x %in% unknown_code[[v]])
      r[, note := paste0(note, sprintf("Without unknown code(s) %s: min %s, median %s, mean %s, max %s.",
        paste(unknown_code[[v]], collapse = "/"), fmt(min(x[keep]), 0), fmt(wmedian(x[keep], w[keep]), 1),
        fmt(weighted.mean(x[keep], w[keep]), 2), fmt(max(x[keep]), 0)))]
    }
    if (v == "COLLISION_TIME") {
      keep <- good & x < 2400
      r[, note := paste0(note, sprintf("Stored as HHMM text; leading zeros present in some rows. Without 2500-2559 (unknown): median %s, max %s.",
                                       fmt(wmedian(x[keep], w[keep]), 0), fmt(max(x[keep]), 0)))]
    }
    if (v %in% coord_cols) r[, note := paste0(note, "Rounded to 0.1 degree for privacy.")]
  } else if (kind[[v]] == "date") {
    x <- as.IDate(ok$value, optional = TRUE); good <- !is.na(x)
    r[, `:=`(min = as.character(min(x[good])), median = as.character(as.IDate(wmedian(as.integer(x[good]), ok$N[good]))),
             max = as.character(max(x[good])))]
    if (any(!good)) r[, note := sprintf("%d values are not dates.", sum(ok$N[!good]))]
  }
  if (!(v %in% no_top) && !(kind[[v]] %in% c("numeric", "date"))) {
    tt5 <- head(tb[!value %in% c("", "NA")], 5)
    r[, top := paste(sprintf("%s: %s", show(tt5$value), format(tt5$N, big.mark = ",", trim = TRUE)), collapse = "; ")]
  } else if (v %in% no_top) r[, note := paste0(note, "Most common values not shown (identifier or privacy column).")]
  r
}))

# ---------------------------------------------------------------------------
# 6. Column-level problems: types, codes the dictionary does not list
# ---------------------------------------------------------------------------
col_ex <- function(v, values, k = 3) {
  # find example rows holding the given values in column v, one value at a time first
  # find example rows holding given values in column v (first file that has them)
  cols <- list()
  get_col <- function(f) { if (is.null(cols[[f]])) cols[[f]] <<- fread(f, select = v, colClasses = "character",
                                                                     na.strings = NULL, strip.white = FALSE, showProgress = FALSE)[[1]]
                           cols[[f]] <<- trimws(cols[[f]]); cols[[f]] }
  out <- data.table(file = character(0), row = integer(0), value = character(0))
  for (val in head(unique(values), k)) for (f in files) {
    w <- which(get_col(f) == val)
    if (length(w)) { out <- rbind(out, data.table(file = basename(f), row = w[1] + 1L, value = val)); break }
  }
  for (f in files) {
    if (nrow(out) >= k) break
    w <- which(get_col(f) %in% values)
    w <- setdiff(w + 1L, out[file == basename(f), row]) - 1L
    if (length(w)) out <- rbind(out, data.table(file = basename(f), row = head(w, k - nrow(out)) + 1L,
                                                value = get_col(f)[head(w, k - nrow(out))]))
  }
  setnames(out, "value", v); out
}
add <- function(key, cat, what, unit, n, ex) probs[[key]] <<- list(cat = cat, what = what, unit = unit, n = n, ex = list(ex))

# Leading zeros lost when read as numbers (only files where R reads the column as a number)
for (v in names(lead0)) {
  tt <- vapply(types, function(z) z[[v]], "")
  l0 <- lead0[[v]][tt[county] %in% c("integer", "numeric", "integer64")]
  if (!nrow(l0)) next
  add(paste0("W1_", v), "Columns stored as the wrong type",
      sprintf("%s is written with leading zeros (e.g. 01 or 0745) but R reads it as a number in %d of 58 files, which drops the zeros", v, nrow(l0)),
      "rows", sum(l0$n), rbindlist(l0$ex)[1:min(3, sum(l0$n))])
}
# Columns whose type differs between files
for (v in hdr) {
  st <- stype(v)
  if (grepl(";", st)) {
    tt <- vapply(types, function(z) z[[v]], ""); odd <- names(which(tt != names(which.max(table(tt)))))
    add(paste0("W2_", v), "Columns stored as the wrong type",
        sprintf("%s is read as a different type in different files: %s. Odd file(s): %s", v, st, paste(head(odd, 5), collapse = ", ")),
        "files", length(odd), data.table(file = paste0(head(odd, 3), "_merged_crashes_parties_victims.csv"),
                                         row = NA_integer_, stored_as = tt[head(odd, 3)]))
  }
}
# Coded categories that R reads as numbers
coded_num <- hdr[kind[hdr] == "categorical (coded)" & grepl("^(integer|numeric|logical)$", sapply(hdr, stype))]
add("W3", "Columns stored as the wrong type",
    paste0("Category codes that R reads as numbers (averages of these would be meaningless): ", paste(coded_num, collapse = ", ")),
    "columns", length(coded_num), col_ex("DAY_OF_WEEK", c("1", "5")))
add("W4", "Columns stored as the wrong type", "CASE_ID is an identifier but R reads it as a number (integer); 7- and 8-digit values",
    "columns", 1, data.table(file = basename(files[1]), row = 2:4, CASE_ID = "(not shown)"))
add("W5", "Columns stored as the wrong type", "COLLISION_DATE and PROC_DATE are written YYYY-MM-DD, while the dictionary says YYYYMMDD (R reads them as dates, which is fine)",
    "columns", 2, col_ex("COLLISION_DATE", counts$COLLISION_DATE[order(-N)][1:3, value]))
add("W6", "Columns stored as the wrong type", "COLLISION_TIME is a clock time stored as an HHMM number, so 0759 becomes 759 and minutes cannot be added or subtracted directly",
    "columns", 1, col_ex("COLLISION_TIME", c("0759", "0800", "0745")))
num_as_text <- hdr[kind[hdr] == "numeric" & !grepl("^(integer|numeric)$", sapply(hdr, stype))]
if (length(num_as_text)) add("W7", "Columns stored as the wrong type",
    paste0("Numeric columns read as something else in at least one file: ", paste(num_as_text, collapse = ", ")),
    "columns", length(num_as_text), data.table(file = "", row = NA_integer_))

# Values in coded columns that the dictionary does not list
undoc <- list(); lz_variant <- list()
for (v in hdr[kind[hdr] == "categorical (coded)"]) {
  cl <- codes_for(v); if (length(cl) < 2) next
  tb <- counts[[v]][, .(N = sum(N)), by = value][!value %in% c("", "NA")]
  bad <- tb[!value %in% cl]
  if (!nrow(bad)) next
  stripped <- sub("^0+(?=[0-9])", "", bad$value, perl = TRUE)
  is_lz <- stripped %in% sub("^0+(?=[0-9])", "", cl, perl = TRUE)
  if (any(is_lz)) lz_variant[[v]] <- bad[is_lz]
  if (any(!is_lz)) undoc[[v]] <- bad[!is_lz]
}
for (v in names(lz_variant)) {
  b <- lz_variant[[v]]
  add(paste0("S7_", v), "Categories written more than one way",
      sprintf("%s: code written without its leading zero (%s) while the dictionary writes it with one", v,
              paste(sprintf("%s: %s", b$value, format(b$N, big.mark = ",", trim = TRUE)), collapse = "; ")),
      "rows", sum(b$N), col_ex(v, b$value))
}
# 'Not stated' written as both - and blank in the same column
n_novictim <- counts$VICTIM_NUMBER[value %in% c("", "NA"), sum(N)]
for (v in hdr[kind[hdr] != "identifier"]) {
  tb <- counts[[v]][, .(N = sum(N)), by = value]
  nd <- tb[value == "-", sum(N)]; nb <- tb[value %in% c("", "NA"), sum(N)]
  # victim columns are blank by design on the rows of parties with no victims
  if (table_of[[v]] == "victim") nb <- nb - n_novictim
  if (nd > 0 && nb > 0) add(paste0("S2_", v), "Categories written more than one way",
      sprintf("%s: 'not stated' or 'none' written both as - (%s rows) and as blank (%s rows)", v,
              format(nd, big.mark = ","), format(nb, big.mark = ",")), "rows", nd + nb, col_ex(v, c("-", "")))
}
# Free-text columns: missing written as punctuation only (e.g. "/", ".", "____")
for (v in c("VEHICLE_MAKE", "PCF_VIOL_SUBSECTION", "OAF_VIOLATION_SUFFIX", "CITY", "COUNTY", "CALTRANS_COUNTY")) {
  tb <- counts[[v]][, .(N = sum(N)), by = value][grepl("^[[:punct:] ]+$", value) & value != "-"]
  if (nrow(tb)) add(paste0("S8_", v), "Categories written more than one way",
      sprintf("%s: placeholder values made only of punctuation besides - (%s)", v,
              paste(sprintf("'%s': %s", tb$value, format(tb$N, big.mark = ",", trim = TRUE)), collapse = ", ")),
      "rows", sum(tb$N), col_ex(v, tb[order(-N), value]))
}
# Values with spaces at the start or end, or made only of spaces
if (length(spaces)) {
  sp <- rbindlist(lapply(names(spaces), function(v) data.table(column = v, n = sum(spaces[[v]]$n))))[order(-n)]
  ex <- rbindlist(lapply(names(spaces), function(v) { e <- spaces[[v]]$ex[[1]][1]; data.table(file = e$file, row = e$row,
                         column = v, value = sprintf("'%s'", e[[v]])) }))
  add("S11", "Categories written more than one way",
      paste0("Values with a space at the start or end, or made only of spaces (so 'X' and 'X ' count as different values): ",
             paste(sprintf("%s (%s)", sp$column, format(sp$n, big.mark = ",", trim = TRUE)), collapse = ", ")),
      "cells", sum(sp$n), ex[!column %in% hide][1:min(3, .N)])
}
# VEHICLE_MAKE: the same make written several ways
mk <- counts$VEHICLE_MAKE[, .(N = sum(N)), by = value]
mk[, key := gsub("[^A-Z0-9]", "", toupper(value))]
pv <- mk[key != "", .(n = .N, N = sum(N)), by = key][n > 1]
add("S9", "Categories written more than one way",
    sprintf("VEHICLE_MAKE: %d makes appear in two or more versions that differ only by spaces, punctuation or letter case (e.g. FORD, FORD/, FORD /)",
            nrow(pv)), "rows", mk[key %in% pv$key & value != key, sum(N)], col_ex("VEHICLE_MAKE", c("FORD /", "FORD/", "FORD;")))
fam <- c(TOYOTA = "^TOY", HONDA = "^HOND", CHEVROLET = "^CHEV", NISSAN = "^NISS", DODGE = "^DODG",
         HYUNDAI = "^HYUN", "MERCEDES-BENZ" = "^MERCE|^MERCB|^MERZ|^MBZ", VOLKSWAGEN = "^VOLK|^VW$", LEXUS = "^LEX",
         MAZDA = "^MAZD", SUBARU = "^SUBA")
fm <- rbindlist(lapply(names(fam), function(f) { x <- mk[grepl(fam[[f]], key)]
  data.table(make = f, spellings = nrow(x), rows = sum(x$N), rows_not_full_name = x[value != f, sum(N)],
             top = paste(head(sprintf("%s (%s)", x[order(-N), value], format(x[order(-N), N], big.mark = ",", trim = TRUE)), 4), collapse = ", ")) }))
add("S10", "Categories written more than one way",
    paste0("VEHICLE_MAKE: the same make written as full names and abbreviations. ",
           paste(sprintf("%s: %d spellings, e.g. %s", fm$make, fm$spellings, fm$top), collapse = "; ")),
    "rows", sum(fm$rows_not_full_name), col_ex("VEHICLE_MAKE", c("TOYOTA", "TOYT", "TOYO")))

for (v in names(undoc)) {
  b <- undoc[[v]][order(-N)]
  add(paste0("U1_", v), "Not explained by the data dictionary",
      sprintf("%s has values the dictionary does not list: %s", v,
              paste(sprintf("%s (%s)", show(b$value), format(b$N, big.mark = ",", trim = TRUE)), collapse = ", ")),
      "rows", sum(b$N), col_ex(v, b$value))
}
# Codes listed with an empty label, that occur in the data
for (v in cb$var) {
  bl <- cb[var == v, blank_label][[1]]
  if (!length(bl) || !(v %in% hdr)) next
  for (vv in c(v, names(same_as)[same_as == v])) {
    tb <- counts[[vv]][, .(N = sum(N)), by = value][value %in% bl]
    if (nrow(tb)) add(paste0("U2_", vv), "Not explained by the data dictionary",
                      sprintf("%s uses code(s) %s, which the dictionary lists with no meaning", vv, paste(tb$value, collapse = ", ")),
                      "rows", sum(tb$N), col_ex(vv, tb$value))
  }
}
# Column-level dictionary gaps
not_in_cb <- setdiff(hdr, cb$var)
blank_def <- cb[var %in% hdr & desc == "", var]
deprec    <- cb[var %in% hdr & grepl("^Deprecated", desc), var]
no_vals   <- cb[var %in% hdr & desc != "" & vapply(vals, function(z) all(z == ""), TRUE) & var %in% hdr[kind[hdr] == "identifier"], var]
add("U3", "Not explained by the data dictionary",
    paste0("Columns not in the dictionary under their own name: ", paste(not_in_cb, collapse = ", "),
           if ("WEATHER_2" %in% not_in_cb) " (the dictionary has WEATHER2)" else ""),
    "columns", length(not_in_cb), col_ex(not_in_cb[1], c("B", "C", "F")))
add("U4", "Not explained by the data dictionary",
    paste0("Columns the dictionary lists with an empty definition (UNDOCUMENTED): ", paste(blank_def, collapse = ", ")),
    "columns", length(blank_def), col_ex("CITY", head(counts$CITY[order(-N), value], 3)))
add("U5", "Not explained by the data dictionary",
    paste0("Columns the dictionary explains only as 'Deprecated' (no longer maintained, no current meaning or values): ", paste(deprec, collapse = ", ")),
    "columns", length(deprec), col_ex("POPULATION", c("4", "7", "9")))
add("U6", "Not explained by the data dictionary",
    "LONGITUDE values are negative, but the dictionary says 'There is no minus sign' (values not shown for privacy)",
    "rows", counts$LONGITUDE[grepl("^-", value), sum(N)],
    { x <- fread(files[1], select = "LONGITUDE", colClasses = "character", na.strings = NULL, strip.white = FALSE)[[1]]
      data.table(file = basename(files[1]), row = head(which(grepl("^-", x)), 3) + 1L, LONGITUDE = "(hidden)") })

# ---------------------------------------------------------------------------
# 7. Write documentation/data_audit.md
# ---------------------------------------------------------------------------
md_table <- function(dt) {
  dt <- copy(dt); for (j in names(dt)) set(dt, j = j, value = gsub("|", "\\|", ifelse(is.na(dt[[j]]), "", as.character(dt[[j]])), fixed = TRUE))
  c(paste0("| ", paste(names(dt), collapse = " | "), " |"),
    paste0("|", paste(rep("---", ncol(dt)), collapse = "|"), "|"),
    apply(dt, 1, function(r) paste0("| ", paste(r, collapse = " | "), " |")))
}
pick_ex <- function(exl) {
  if (!length(exl)) return(NULL)
  e <- rbindlist(exl, fill = TRUE)
  for (j in setdiff(names(e), c("file", "row"))) set(e, j = j, value = ifelse(is.na(e[[j]]) | e[[j]] %in% c("", "NA"),
                                                                       ifelse(e[[j]] %in% "NA", "NA (text)", "(blank)"), as.character(e[[j]])))
  for (j in intersect(names(e), hide)) set(e, j = j, value = "(hidden)")
  if (nrow(e) <= 3) return(e)
  first <- e[!duplicated(file)]
  if (nrow(first) >= 3) return(first[sort(sample(.N, 3))])
  rbind(first, e[duplicated(file)][seq_len(3 - nrow(first))])
}
cat_order <- c("Duplicated identifiers", "Impossible or implausible values", "Categories written more than one way",
               "Dates outside the stated period", "Columns stored as the wrong type", "Not explained by the data dictionary")
summ <- rbindlist(lapply(names(probs), function(k) data.table(id = k, category = probs[[k]]$cat,
                         problem = probs[[k]]$what, count = probs[[k]]$n, unit = probs[[k]]$unit)))
summ[, category := factor(category, cat_order)]
summ[, `:=`(letter = substr(id, 1, 1), num = as.integer(sub("^[A-Z]([0-9]+).*", "\\1", id)))]
setorder(summ, category, num, id)
clean <- summ[count == 0]; summ <- summ[count > 0]
summ[, no := seq_len(.N)]

out <- c("# Data audit of the raw files",
  "",
  sprintf("Made by `scripts/02_audit_raw_data.R` on %s (R %s). Read-only: nothing in `data/raw` was changed, dropped or saved; the checksums of all 59 raw files were the same before and after the run.",
          format(Sys.time(), "%Y-%m-%d %H:%M %Z"), paste(R.version$major, R.version$minor, sep = ".")),
  "",
  sprintf("Files: %d county files, %s rows, %d columns. One row is one victim of one party in one crash, or one party with no recorded victims (victim columns blank).",
          length(files), format(N, big.mark = ","), length(hdr)),
  "",
  "How to read this file:",
  "",
  "- **stored_as** is the type R (data.table `fread`, default settings) gives the column. Where files disagree, each type and its number of files is shown.",
  "- **kind** is what the column is meant to be, taken from the data dictionary (TIMS SWITRS codebook in `data/raw/switrs-codebook.php`).",
  "- **% missing** counts empty cells and the text `NA` (used for blanks in the Alameda file only). It does not count codes that mean 'not stated', such as `-`, 998 or 9999; those appear in the most common values or the note.",
  "- Spaces at the start or end of a value are removed in memory before counting, so 'X' and 'X ' count as one value here; problem list item 'Values with a space...' counts them.",
  "- **distinct** counts different non-missing values. Counts of values are over rows of the files, so a crash column counts each crash once per victim row.",
  "- Numeric summaries include the 'unknown' codes (e.g. age 998); the note repeats them without those codes.",
  "- Example rows are given by **file** and **row**, the row number when the file is opened in a spreadsheet (the header is row 1). CASE_ID and PARTY_NUMBER are never shown, and coordinates, officer IDs, road names, beats and reporting districts are not printed, as set in CLAUDE.md.",
  "",
  "## 1. Column profile", "",
  md_table(profile[, .(column, table, kind, stored_as, `% missing` = fmt(pct_missing, 2), distinct = format(distinct, big.mark = ","),
                       min, median, mean, max, `most common values (count)` = top, note)]),
  "",
  "## 2. Problems found", "",
  "Counts are over all 58 files. The unit says what is counted: rows, parties (one per CASE_ID + PARTY_NUMBER), drivers, crashes (one per CASE_ID), columns or files. Nothing has been fixed.",
  "",
  md_table(summ[, .(`#` = no, category, problem, count = format(count, big.mark = ","), unit)]),
  "",
  "Checks that found nothing (count 0):", "",
  paste0("- ", clean$category, ": ", clean$problem),
  "")
for (cc in cat_order) {
  out <- c(out, paste0("### ", cc), "")
  ks <- summ[category == cc, id]
  if (!length(ks)) out <- c(out, "No problems of this kind found.", "")
  for (k in ks) {
    p <- probs[[k]]; no <- summ[id == k, no]
    out <- c(out, sprintf("**%d. %s** — %s %s.", no, p$what, format(p$n, big.mark = ","),
                          if (p$n == 1) c(rows = "row", crashes = "crash", parties = "party", drivers = "driver", columns = "column", files = "file", cells = "cell")[[p$unit]] else p$unit), "")
    if (grepl("^W2", k)) out <- c(out, "This is a whole-file problem, so the examples name files rather than rows.", "")
    e <- pick_ex(p$ex)
    out <- c(out, if (is.null(e) || !nrow(e)) "No example rows: none found." else c("Example rows:", "", md_table(e)), "")
    if (k %in% c("I16", "I17", "I18", "U6")) out <- c(out, "The coordinates are hidden; open the file at the row shown to see them.", "")
  }
}
writeLines(out, out_file)

md5_after <- tools::md5sum(c(files, file.path(raw_dir, "switrs-codebook.php")))
if (!identical(unname(md5_before), unname(md5_after))) stop("A raw file changed during the audit!")
message(sprintf("Done. Wrote %s: %d columns profiled, %d problems listed. Raw files unchanged (checksums match).",
                out_file, nrow(profile), nrow(summ)))
