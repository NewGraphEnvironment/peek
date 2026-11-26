lib <- commandArgs(TRUE)[1]; work <- commandArgs(TRUE)[2]
dir <- file.path(work, "peek", "vignette-data")
plant <- function(label, file, change) {
  path <- file.path(dir, file)
  keep <- readRDS(path)
  saveRDS(change(keep), path, version = 2)
  on.exit(saveRDS(keep, path, version = 2))
  out <- tryCatch({
    callr::r(function() rmarkdown::render("multiscale.Rmd", output_format = "bookdown::html_vignette2", output_file = "red.html", quiet = TRUE),
             libpath = c(work, .libPaths()), stderr = "2>&1")
    "RENDERED: the guard did not fire"
  }, error = function(e) {
    l <- strsplit(conditionMessage(e), "\n")[[1]]
    paste(c(grep("is not TRUE|are not all TRUE", l, value = TRUE), "")[1], collapse = "")
  })
  cat(sprintf("%-62s %s\n", label, substr(out, 1, 140)))
}
plant("as written (must render)", "shared_multiscale.rds", function(b) b)
plant("theta's coverage climbing to 0.99 as the pairs agree", "shared_multiscale.rds", function(b) { b$kinds$theta_coverage[5] <- 0.99; b })
plant("a kind below the floor nearest its line on coverage", "samples_multiscale.rds", function(b) { b$kinds$nearest[b$kinds$line == "grid"][1] <- "psi_coverage"; b })
plant("long_weak's occupancy nearer its bar than its site state", "recovery_multiscale.rds", function(b) { i <- b$summary$design == "long_weak" & b$summary$parameter == "psi"; b$summary$mcse[i] <- 0.02; b })
plant("a goodness-of-fit scenario with occupancy off 0.5", "recovery_multiscale.rds", function(b) { b$gof_scenarios$holds$psi <- 0.4; b })
plant("carried DNA leaving DNA in a sample under 60% throughout", "shared_multiscale.rds", function(b) { b$kinds$theta_mean[8] <- 0.59; b })
