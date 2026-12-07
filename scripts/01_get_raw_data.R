# 01_get_raw_data.R
# Step 1: get the raw data and the data dictionary into data/raw, then record their
# provenance in documentation/data_provenance.md.
#
# Run from the project folder (THESIS):  Rscript scripts/01_get_raw_data.R
# or in RStudio, with THESIS as the working directory:  source("scripts/01_get_raw_data.R")
#
# - The data dictionary is a public web page, so it is downloaded by the script
#   (only if it is missing or has changed: an identical copy is never downloaded again).
# - The crash data cannot be downloaded by a script: TIMS needs a sign-in and a
#   point-and-click query. The manual steps are printed and recorded below. The
#   script stops until the 58 county files are in data/raw.
# - Raw files are only read, never edited. No passwords or keys are used or stored.
# - The course fields (version, license, coverage, known limits) live in
#   documentation/provenance_fields.md and are copied into the provenance file.

if (!requireNamespace("data.table", quietly = TRUE)) {
  stop("This script needs the R package data.table. Install it once with install.packages(\"data.table\").")
}
library(data.table)

raw_dir   <- "data/raw"
prov_file <- "documentation/data_provenance.md"
dir.create(raw_dir, showWarnings = FALSE, recursive = TRUE)
dir.create("documentation", showWarnings = FALSE)

landing_url <- "https://tims.berkeley.edu"
dict_url    <- "https://tims.berkeley.edu/help/crashdata/switrs-codebook.php"
dict_file   <- file.path(raw_dir, basename(dict_url))   # original name: switrs-codebook.php
data_pattern <- "_merged_crashes_parties_victims\\.csv$"
expected_files <- 58L

run_time <- format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z")
md5 <- function(f) unname(tools::md5sum(f))

# ---- 1. Data dictionary: download only if missing or changed ------------------
dict_status <- tryCatch({
  tmp <- tempfile(fileext = ".php")
  download.file(dict_url, tmp, mode = "wb", quiet = TRUE)
  if (file.exists(dict_file) && md5(dict_file) == md5(tmp)) {
    unlink(tmp)
    "already present with the same checksum; not downloaded again"
  } else if (file.exists(dict_file)) {
    unlink(tmp)
    stop("The codebook on the website has changed since it was saved in data/raw. ",
         "The saved raw copy was left untouched; decide whether to keep it before re-running.")
  } else {
    file.copy(tmp, dict_file); unlink(tmp)
    paste("downloaded", run_time)
  }
}, error = function(e) {
  if (file.exists(dict_file)) paste("website not reachable; existing copy kept (", conditionMessage(e), ")")
  else stop("Could not download the data dictionary: ", conditionMessage(e))
})
message("Data dictionary: ", dict_status)

# ---- 2. Crash data: manual download (cannot be scripted) ---------------------
manual_steps <- c(
  "1. Go to https://tims.berkeley.edu and click **Sign In** (create a free account first with **Create Account** if needed; accounts are approved instantly).",
  "2. Open **SWITRS Query & Map**.",
  "3. Date: 09/01/2016 to 05/31/2025. County: one county. City: All. State Route: blank.",
  "4. Under optional filters, choose **Day of Week** and select 1 - Monday, 2 - Tuesday, 3 - Wednesday, 4 - Thursday, 5 - Friday. Leave all other filters empty.",
  "5. Run the query, then click **Download** and save the **Crashes**, **Parties** and **Victims** CSV files (TIMS names them Crashes.csv, Parties.csv and Victims.csv; rename each county's set, e.g. alpine_Crashes.csv) into data/downloads.",
  "6. Repeat steps 3-5 for each of the 58 counties.",
  "7. Run `Rscript scripts/00_merge_tims_county.R` to merge them into data/raw/<county>_merged_crashes_parties_victims.csv.",
  "8. Run this script again."
)
data_files <- sort(list.files(raw_dir, pattern = data_pattern, full.names = TRUE))
if (length(data_files) != expected_files) {
  cat("\nThe crash data must be downloaded by hand: TIMS needs a sign-in and a point-and-click query.\n",
      "Found ", length(data_files), " of ", expected_files, " county files in ", raw_dir, ".\n\n",
      "If the 58 files are elsewhere (for example loose in the project folder), move them into data/raw.\n",
      "Otherwise download them:\n", paste(gsub("\\*\\*", "", manual_steps), collapse = "\n"), "\n", sep = "")
  stop("Stopped: county files not yet in data/raw. Nothing was written to the provenance file.")
}

# ---- 3. Describe every raw file (read only) -----------------------------------
message("Reading ", length(data_files), " county files (read only)...")
info <- rbindlist(lapply(data_files, function(f) {
  hdr <- names(fread(f, nrows = 0))
  n   <- nrow(fread(f, select = 1L, colClasses = "character", showProgress = FALSE))
  data.table(file = basename(f), bytes = file.size(f), md5 = md5(f), rows = n, columns = length(hdr))
}))
same_cols <- uniqueN(info$columns) == 1
total_rows <- sum(info$rows)

# ---- 4. Write the provenance file ---------------------------------------------
fmt <- function(x) format(x, big.mark = ",", scientific = FALSE, trim = TRUE)
lines <- c(
  "# Data provenance",
  "",
  paste0("Written by `scripts/01_get_raw_data.R` on ", run_time, " (R ", getRversion(), ")."),
  "",
  "## Source",
  "",
  "- **Data:** Statewide Integrated Traffic Records System (SWITRS) crash data, accessed through the Transportation Injury Mapping System (TIMS).",
  "- **Publisher:** Safe Transportation Research and Education Center (SafeTREC), University of California, Berkeley, from crash reports compiled by the California Highway Patrol.",
  paste0("- **Landing page:** ", landing_url),
  "- **File address:** none. TIMS has no fixed file link: the Crashes, Parties and Victims CSVs are created by a query in the SWITRS Query & Map tool after a free sign-in.",
  paste0("- **Data dictionary:** ", dict_url),
  "- **Row count stated by the publisher:** not stated (the TIMS pages give no row or crash totals).",
  "",
  "## Manual download steps (the data cannot be downloaded by a script)",
  "",
  manual_steps,
  "",
  "For this project, Claude downloaded Crashes.csv, Parties.csv and Victims.csv for each of the 58 counties with these settings and merged each county's three files into one file in the chat \"Merging CSVs in R by case_id\". The downloaded data cover crashes from September 1, 2016 to May 31, 2025; Claude made the merged county files November 30 - December 2, 2026 (Pacific time). `scripts/00_merge_tims_county.R` reproduces the merge.",
  "",
  "## Data dictionary file",
  "",
  "| File | Bytes | MD5 checksum | Status this run |",
  "|---|---|---|---|",
  paste0("| ", basename(dict_file), " | ", fmt(file.size(dict_file)), " | `", md5(dict_file), "` | ", dict_status, " |"),
  "",
  "## Data files",
  "",
  paste0("- Files: ", nrow(info), " (one per county)"),
  paste0("- Total rows: ", fmt(total_rows), " (one row = one victim of one party in one crash)"),
  paste0("- Columns: ", if (same_cols) paste0(info$columns[1], " in every file") else "NOT the same in every file"),
  paste0("- Total size: ", fmt(sum(info$bytes)), " bytes"),
  "",
  "| File | Bytes | MD5 checksum | Rows | Columns |",
  "|---|---|---|---|---|",
  paste0("| ", info$file, " | ", fmt(info$bytes), " | `", info$md5, "` | ", fmt(info$rows), " | ", info$columns, " |")
)
# Course provenance fields (version, license, coverage, limits), kept by hand in a separate file
# so that re-running this script never overwrites them.
fields_file <- "documentation/provenance_fields.md"
if (file.exists(fields_file)) {
  lines <- c(lines, "", readLines(fields_file, warn = FALSE))
} else {
  lines <- c(lines, "", "## Course provenance fields", "", "Missing: create documentation/provenance_fields.md.")
}
writeLines(lines, prov_file)

cat("\nWrote", prov_file, "\n")
cat("Files:", nrow(info), " Total rows:", fmt(total_rows), "(publisher's stated count: not stated)",
    " Columns:", if (same_cols) info$columns[1] else "differ by file", "\n")
first <- data_files[1]
cat("\nFirst five rows of", basename(first), "(first 10 of", info$columns[1], "columns):\n")
print(fread(first, nrows = 5, colClasses = "character", select = 1:10))
