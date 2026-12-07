# 00_check_raw_data.R
# Checks that the downloaded TIMS county files match the project's expected totals.
# Read-only: it never changes, renames, moves or saves any data file.
#
# Run from the project folder:   Rscript scripts/00_check_raw_data.R
# Optional folder argument:      Rscript scripts/00_check_raw_data.R data/raw

if (!requireNamespace("data.table", quietly = TRUE)) {
  stop("This script needs the R package data.table. Install it once with install.packages(\"data.table\").")
}
library(data.table)

args <- commandArgs(trailingOnly = TRUE)
raw_dir <- if (length(args) >= 1) args[1] else "data/raw"
if (!dir.exists(raw_dir)) stop("Folder not found: ", raw_dir, ". Put the 58 county files in data/raw.")

# Expected totals (from the Milestone 1 profile of the 58 files)
expected <- list(files = 58L, rows = 2684376L, cols = 121L,
                 first_date = as.IDate("2016-09-01"), last_date = as.IDate("2025-05-30"))

files <- sort(list.files(raw_dir, pattern = "_merged_crashes_parties_victims\\.csv$", full.names = TRUE))
cat("Folder:", raw_dir, "\nFiles found:", length(files), "\n\n")

headers <- lapply(files, function(f) names(fread(f, nrows = 0)))
key_cols <- c("CASE_ID", "PARTY_NUMBER", "VICTIM_NUMBER")
per_file <- rbindlist(lapply(files, function(f) {
  d <- fread(f, select = c(key_cols, "COLLISION_DATE", "COUNTY"), na.strings = c("", "NA"), showProgress = FALSE)
  data.table(file = basename(f), rows = nrow(d), counties = uniqueN(d$COUNTY),
             county = paste(unique(d$COUNTY), collapse = "/"),
             first = min(as.IDate(d$COLLISION_DATE)), last = max(as.IDate(d$COLLISION_DATE)),
             dup_keys = sum(duplicated(d, by = key_cols)))
}))

same_header <- length(unique(headers)) == 1
n_cols <- if (length(headers)) length(headers[[1]]) else 0L
checks <- data.table(
  check = c("Number of county files", "Same columns in every file", "Number of columns",
            "Total rows", "Each file holds one county", "Different county in every file",
            "Duplicate CASE_ID + PARTY_NUMBER + VICTIM_NUMBER", "Earliest COLLISION_DATE", "Latest COLLISION_DATE"),
  expected = c(expected$files, "yes", expected$cols, format(expected$rows, big.mark = ","), "yes", "yes",
               0, format(expected$first_date), format(expected$last_date)),
  found = c(length(files), if (same_header) "yes" else "no", n_cols, format(sum(per_file$rows), big.mark = ","),
            if (all(per_file$counties == 1)) "yes" else "no",
            if (uniqueN(per_file$county) == nrow(per_file)) "yes" else "no",
            sum(per_file$dup_keys), format(min(per_file$first)), format(max(per_file$last)))
)
checks[, result := fifelse(as.character(expected) == as.character(found), "PASS", "FAIL")]
print(checks, row.names = FALSE)

cat("\nRows per file (smallest and largest five):\n")
setorder(per_file, rows)
print(rbind(head(per_file, 5), tail(per_file, 5))[, .(file, rows)], row.names = FALSE)

cat(if (all(checks$result == "PASS")) "\nAll checks passed.\n" else "\nSome checks FAILED: compare the files with the download guide in README.md before going further.\n")
