# 00_merge_tims_county.R
# Merges TIMS SWITRS Crashes, Parties and Victims downloads into one file per county:
#   data/raw/<county>_merged_crashes_parties_victims.csv
#
# Source: in the chat "Merging CSVs in R by case_id", Claude downloaded and merged each county's
# Crashes.csv, Parties.csv and Victims.csv itself to make the 58 files in data/raw. This script is the R
# version of that merge from the same chat ("merge_all_counties.R"); a round-trip test on Alpine, Sierra
# and Alameda reproduced the same rows, columns and values. Changes from that version, for this project:
#   - paths are relative to the project folder (data/downloads in, data/raw out);
#   - output files are named <county>_merged_crashes_parties_victims.csv to match data/raw;
#   - the extra statewide combined file is not written;
#   - it refuses to overwrite a file that already exists in data/raw.
# The join logic itself is unchanged.
#
# HOW TO USE
# 1. Put every downloaded TIMS CSV in data/downloads (not tracked by Git).
#    TIMS names every download Crashes.csv, Parties.csv and Victims.csv, so rename each county's set
#    as you save it (e.g. alpine_Crashes.csv); names just need to contain "Crashes", "Parties" or "Victims".
# 2. From the project folder run:  Rscript scripts/00_merge_tims_county.R
# 3. Then check the result:        Rscript scripts/00_check_raw_data.R

library(dplyr)
library(readr)
library(purrr)
library(stringr)

in_dir  <- "data/downloads"   # folder with all the downloaded CSVs
out_dir <- "data/raw"         # where the merged county files go
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# Read every file of one type and stack them; drop exact duplicate rows
# (in case two downloads overlap). Every column is read as text so IDs keep their exact form.
read_all <- function(pattern) {
  files <- list.files(in_dir, pattern = pattern, full.names = TRUE, ignore.case = TRUE)
  if (length(files) == 0) stop("No files matching '", pattern, "' in ", in_dir)
  message(length(files), " ", pattern, " file(s)")
  files %>%
    map(\(f) read_csv(f, col_types = cols(.default = "c"), progress = FALSE)) %>%
    bind_rows() %>%
    distinct()
}

crashes <- read_all("Crashes.*\\.csv$")
parties <- read_all("Parties.*\\.csv$")
victims <- read_all("Victims.*\\.csv$")

# Monday-Friday only (DAY_OF_WEEK: 1 = Monday ... 7 = Sunday)
crashes <- crashes %>% filter(DAY_OF_WEEK %in% c("1", "2", "3", "4", "5"))

# One row per victim; parties with no victims keep one row with blank victim columns.
party_victims <- parties %>%
  select(-any_of("ACCIDENT_YEAR")) %>%
  left_join(victims %>% select(-any_of(c("ACCIDENT_YEAR", "COUNTY", "CITY"))),
            by = c("CASE_ID", "PARTY_NUMBER"))

# inner_join keeps only weekday crashes (parties/victims from weekend crashes drop out)
merged <- crashes %>%
  inner_join(party_victims, by = "CASE_ID")

# One file per county, named e.g. alpine_merged_crashes_parties_victims.csv
merged %>%
  group_split(COUNTY) %>%
  walk(\(df) {
    name <- df$COUNTY[1] %>% str_to_lower() %>% str_replace_all("[^a-z]+", "_")
    path <- file.path(out_dir, paste0(name, "_merged_crashes_parties_victims.csv"))
    if (file.exists(path)) stop("Not overwriting existing file: ", path)
    write_csv(df, path, na = "")
  })

# Quick check: crashes and rows per county
merged %>%
  group_by(COUNTY) %>%
  summarise(crashes = n_distinct(CASE_ID), rows = n(), .groups = "drop") %>%
  print(n = 60)
