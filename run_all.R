# run_all.R
# Master script: reproduces the whole project, from the raw county files to the figures,
# models and interactive pages.
#
# How to run (see README.md, "How to run everything"):
#   1. Open the project in RStudio by double-clicking sb328_teen_crashes.Rproj
#      (this sets the working directory to the project folder).
#   2. In the RStudio Console type:  source("run_all.R")
#
# What it does
#   - Installs any missing R packages (from CRAN, once).
#   - Checks that the 58 county files are in data/raw. If they are not, but TIMS downloads
#     are in data/downloads, it merges them first (scripts/00_merge_tims_county.R).
#   - Runs every numbered script in a fresh R session (Rscript), one after another, and
#     prints each step as it finishes, with its run time. A step that fails stops the run
#     and names its log file.
#   - Saves each step's full output to output/logs/<script>.log, the list of files the run
#     wrote to output/logs/files_written.txt, and the R and package versions to
#     output/logs/session_info.txt.
#
# Order. The scripts run in number order with one exception: 09_model_variables.R runs right
# after 03_clean_data.R, because 04_make_codebook.R and 05_validate.R also document and check
# the two model files that 09 writes. 09 needs only the files written by 03.
#
# Notes
#   - Nothing in data/raw is changed (01 only adds the data dictionary there if it is missing).
#   - 03, 09 and 16 add a new block to documentation/wrangling_log.md on every run; that is the
#     project's log of every data change (16 records what it summarised, grouped and rounded
#     for the HTML page's data file), so a re-run is recorded too.
#   - 01 downloads the TIMS data dictionary if it is missing, which needs an internet connection.

run_start <- Sys.time()

if (!file.exists("scripts/03_clean_data.R")) {
  stop("Run this from the project folder: open sb328_teen_crashes.Rproj in RStudio, ",
       "or use Session > Set Working Directory > To Project Directory, then source(\"run_all.R\") again.")
}

fmt_time <- function(sec) {
  sec <- round(as.numeric(sec))
  if (sec < 60) sprintf("%ds", sec) else sprintf("%dm %02ds", sec %/% 60, sec %% 60)
}
say <- function(...) { cat(..., "\n", sep = ""); flush.console() }

say("SB 328 project: full run started ", format(run_start, "%Y-%m-%d %H:%M"))
say(R.version.string)

# ---- 1. R packages ----------------------------------------------------------------------
cran <- "https://cloud.r-project.org"
install_if_missing <- function(pkgs) {
  miss <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
  if (length(miss)) {
    say("Installing R packages (once): ", paste(miss, collapse = ", "))
    install.packages(miss, repos = cran)
  }
  still <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
  if (length(still)) stop("Could not install: ", paste(still, collapse = ", "),
                          ". Install them with install.packages() and run again.")
}
install_if_missing(c("data.table", "plotly", "htmlwidgets", "htmltools", "jsonlite"))

# ---- 2. Raw data -------------------------------------------------------------------------
raw_pattern <- "_merged_crashes_parties_victims\\.csv$"
n_raw <- length(list.files("data/raw", pattern = raw_pattern))
n_dl  <- length(list.files("data/downloads", pattern = "(Crashes|Parties|Victims).*\\.csv$"))
steps <- c("00_check_raw_data.R", "01_get_raw_data.R", "02_audit_raw_data.R", "03_clean_data.R",
           "09_model_variables.R", "04_make_codebook.R", "05_validate.R", "06_explore.R",
           "07_figure_style_sample.R", "08_figures.R", "10_model_regression.R", "11_model_panel.R",
           "12_model_classification.R", "13_model_cases.R", "14_interactive_figures.R",
           "15_paper_outputs.R", "16_export_page_data.R")
if (n_raw < 58) {
  if (n_dl > 0) {
    say("Found ", n_raw, " of 58 county files in data/raw and ", n_dl,
        " TIMS downloads in data/downloads: merging them first.")
    install_if_missing(c("dplyr", "purrr", "readr", "stringr"))
    steps <- c("00_merge_tims_county.R", steps)
  } else {
    stop("Found ", n_raw, " of 58 county files in data/raw. Download the data first: see ",
         "README.md, \"Data: source, license and how to get it\".")
  }
}
missing_scripts <- steps[!file.exists(file.path("scripts", steps))]
if (length(missing_scripts)) stop("Missing scripts: ", paste(missing_scripts, collapse = ", "))

# ---- 3. Run every script in a fresh R session --------------------------------------------
dir.create("output/logs", recursive = TRUE, showWarnings = FALSE)
watch <- c("data", "documentation", "output")
snapshot <- function() {
  f <- list.files(watch, recursive = TRUE, full.names = TRUE, all.files = FALSE)
  setNames(file.mtime(f), f)
}
before <- snapshot()
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
timing <- data.frame(step = integer(), script = character(), seconds = numeric())

say("")
for (i in seq_along(steps)) {
  s <- steps[i]
  log_file <- file.path("output/logs", sub("\\.R$", ".log", s))
  t0 <- Sys.time()
  status <- suppressWarnings(system2(rscript, c("--no-save", "--no-restore", shQuote(file.path("scripts", s))),
                                     stdout = log_file, stderr = log_file))
  sec <- difftime(Sys.time(), t0, units = "secs")
  if (!identical(as.integer(status), 0L)) {
    say(sprintf("[%2d/%d] %-27s FAILED after %s", i, length(steps), s, fmt_time(sec)))
    say("        The last lines of ", log_file, ":")
    say(paste("        ", tail(readLines(log_file, warn = FALSE), 15), collapse = "\n"))
    stop("Run stopped at ", s, ". Full output: ", log_file)
  }
  timing[nrow(timing) + 1, ] <- list(i, s, round(as.numeric(sec), 1))
  say(sprintf("[%2d/%d] %-27s done   %7s", i, length(steps), s, fmt_time(sec)))
}

# ---- 4. What the run wrote ---------------------------------------------------------------
after <- snapshot()
new_or_changed <- names(after)[!(names(after) %in% names(before)) |
                                 (after > before[names(after)]) %in% TRUE]
new_or_changed <- sort(setdiff(new_or_changed, "output/logs/files_written.txt"))
writeLines(new_or_changed, "output/logs/files_written.txt")
write.csv(timing, "output/logs/step_times.csv", row.names = FALSE)
writeLines(capture.output(sessionInfo()), "output/logs/session_info.txt")

total <- difftime(Sys.time(), run_start, units = "secs")
say("")
say("All ", length(steps), " steps finished in ", fmt_time(total), ".")
say(length(new_or_changed), " files written or updated; the list is in output/logs/files_written.txt.")
say("Results: output/figures (static figures), output/interactive (HTML pages), output/tables.")
