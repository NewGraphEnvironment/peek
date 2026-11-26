# Show the article's new guards red: one wrong bundle at a time, in a copy of the scratch library.
lib <- commandArgs(TRUE)[1]; work <- commandArgs(TRUE)[2]
dir <- file.path(work, "peek", "vignette-data")
plant <- function(label, file, change) {
  path <- file.path(dir, file)
  keep <- readRDS(path)
  saveRDS(change(keep), path, version = 2)
  on.exit(saveRDS(keep, path, version = 2))
  out <- tryCatch({
    callr::r(function(lib) { .libPaths(c(lib, .libPaths())); rmarkdown::render("multiscale.Rmd", output_format = "bookdown::html_vignette2", output_file = "red.html", quiet = TRUE) },
             args = list(work), libpath = c(work, .libPaths()), stderr = "2>&1")
    "RENDERED: the guard did not fire"
  }, error = function(e) {
    m <- conditionMessage(e); l <- strsplit(m, "\n")[[1]]
    paste(c(grep("is not TRUE|are not all TRUE|Quitting from", l, value = TRUE), "")[1:2], collapse = " | ")
  })
  cat(sprintf("%-58s %s\n", label, substr(out, 1, 150)))
}
plant("the floor said to have qualified", "samples_multiscale.rds", function(b) { b$floor$choice$qualified <- TRUE; b })
plant("three samples a site reading 0.96, not 0.93", "samples_multiscale.rds", function(b) { b$floor$context$floor <- 0.96; b })
plant("the 35-site kind at the floor meeting the bars", "samples_multiscale.rds", function(b) { i <- b$floor$choice$cells$detection > 0.95 & b$floor$choice$cells$sites == 35; b$floor$choice$cells$meets[i] <- TRUE; b })
plant("long_weak's site state outside its rule", "recovery_multiscale.rds", function(b) { b$states$meets_rule[b$states$design == "long_weak" & b$states$state == "site"] <- FALSE; b })
plant("coverage flat as the pairs agree", "shared_multiscale.rds", function(b) { b$kinds$psi_coverage[b$kinds$carry == 0] <- 0.95; b })
plant("a fit that failed a check among the paired surveys", "shared_multiscale.rds", function(b) { b$kinds$flagged[3] <- 0.01; b })
plant("carried DNA leaving occupancy where it was", "shared_multiscale.rds", function(b) { b$kinds$psi_mean[b$kinds$carry > 0] <- 0.5; b })
plant("a design with occupancy off 0.5", "recovery_multiscale.rds", function(b) { b$facts$balanced$psi <- 0.4; b })
