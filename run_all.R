# run_all.R | CETP-MA | Renders every analysis step of this repository, in the order needed.
# Usage, in R (RStudio or the console), from any working directory:
#   source("<folder of this file>/run_all.R", encoding = "UTF-8")
# Needs R (4.5.2 was used), Quarto, and the packages listed below in the library of the R session that runs this file.
# Each step is a Quarto file in analysis/<step>/. It checks its input files and its results against the values hardcoded in its
# guards, and writes R_OUT/ (tables), FIGURES/ (figures, for the steps that draw) and an HTML report in its own folder.
# The console stays silent while each step renders. A failed step does not stop the others; the summary at the end lists each result.
local({
  here <- tryCatch({ of <- sys.frame(1)$ofile; if (is.character(of) && length(of) == 1L && nzchar(of)) dirname(normalizePath(of, winslash = "/", mustWork = TRUE)) else NA_character_ }, error = function(e) NA_character_)
  if (is.na(here) || !nzchar(here)) here <- tryCatch(dirname(normalizePath(rstudioapi::getSourceEditorContext()$path, winslash = "/", mustWork = TRUE)), error = function(e) NA_character_)
  if (is.na(here) || !nzchar(here)) here <- getwd()
  PROJECT_DIR <- normalizePath(here, winslash = "/", mustWork = TRUE)
  if (!file.exists(file.path(PROJECT_DIR, "CETP-MA.Rproj")) || !dir.exists(file.path(PROJECT_DIR, "analysis"))) stop("CETP-MA.Rproj and the folder analysis/ were not found in ", PROJECT_DIR, ": source this file from the repository folder")
  for (pk in c("quarto", "knitr", "rmarkdown", "digest", "metafor", "bayesmeta", "RTSA", "survival", "survRM2", "IPDfromKM", "png", "dplyr")) if (!requireNamespace(pk, quietly = TRUE)) stop("Package '", pk, "' is not installed in this R library.")
  old_root <- Sys.getenv("CETP_PROJECT_DIR", unset = NA)
  on.exit(if (is.na(old_root)) Sys.unsetenv("CETP_PROJECT_DIR") else Sys.setenv(CETP_PROJECT_DIR = old_root), add = TRUE)
  Sys.setenv(CETP_PROJECT_DIR = PROJECT_DIR, R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep))
  Sys.setenv(QUARTO_R = file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript"))
  quarto_bin <- quarto::quarto_path()
  if (is.null(quarto_bin) || !nzchar(quarto_bin)) stop("quarto binary not found by quarto::quarto_path(); install Quarto or set QUARTO_PATH")
  # Order: a step that reads files of another step comes after it.
  steps <- c("AT7_pairwise", "AT8_sensitivity_bayes", "AT9_trial_sequential", "AT4S_set_S5", "AT11_metaregression", "AT14_secondary_safety", "AT15_covariates",
             "AT16_reconstructed_data", "AT19_robustness", "AT20_added_outcomes", "AT18_s1_counts_central", "AT12_figures", "AT17_figures")
  for (st in steps) if (!file.exists(file.path(PROJECT_DIR, "analysis", st, paste0(st, ".qmd")))) stop(st, ".qmd not found in analysis/", st, ". Nothing was run.")
  .owd <- getwd(); on.exit(setwd(.owd), add = TRUE)
  result <- character(0)
  for (st in steps) {
    sdir <- file.path(PROJECT_DIR, "analysis", st); qmd <- paste0(st, ".qmd")
    log_dir <- file.path(sdir, "RENDER_LOGS"); dir.create(log_dir, showWarnings = FALSE)
    logfile <- file.path(log_dir, sprintf("%s_render_%s.log", st, format(Sys.time(), "%Y%m%d_%H%M%S")))
    setwd(sdir)
    cat("==== Rendering", qmd, "==== (console captured to RENDER_LOGS/", basename(logfile), ")\n")
    t0 <- Sys.time()
    parent_warnings <- character(0)
    out <- withCallingHandlers(system2(quarto_bin, c("render", qmd), stdout = TRUE, stderr = TRUE),
                               warning = function(w) { parent_warnings <<- c(parent_warnings, conditionMessage(w)); invokeRestart("muffleWarning") })
    status <- attr(out, "status"); if (is.null(status)) status <- 0L
    mins <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
    lines <- c(sprintf("# %s | quarto render %s | exit status %d | quarto binary %s", format(Sys.time(), "%Y-%m-%d %H:%M:%S"), qmd, status, quarto_bin), as.character(out),
               if (length(parent_warnings)) c("# warnings raised in the parent R session during the call:", paste("#  ", parent_warnings)) else "# no warning raised in the parent R session during the call")
    writeLines(lines, logfile, useBytes = TRUE); cat(lines, sep = "\n")
    result <- c(result, sprintf("%-30s %-8s %5.1f min%s", qmd, if (identical(status, 0L)) "rendered" else "FAILED", mins, if (identical(status, 0L)) "" else paste0("  (log: analysis/", st, "/RENDER_LOGS/", basename(logfile), ")")))
    cat("\n")
  }
  cat("==== Summary ====\n"); cat(result, sep = "\n")
  if (any(grepl("FAILED", result, fixed = TRUE))) stop("At least one step failed. Its log is in the RENDER_LOGS folder of that step; diagnostic files of the guards are in R_OUT or RENDER_LOGS.")
  cat("\nAll", length(steps), "steps rendered.\n")
})
