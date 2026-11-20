# Show each new guard in vignettes/occupancy.Rmd red by hand: purl the article's code, apply one
# defect to the bundle just after it is read, run, and report the guard that stopped it.
src <- "/Users/airvine/Projects/repo/peek/vignettes/occupancy.Rmd"
code <- readLines(knitr::purl(src, output = tempfile(fileext = ".R"), quiet = TRUE))
at <- grep('^b <- readRDS\\(system.file\\("vignette-data", "recovery_occupancy.rds"', code)
stopifnot(length(at) == 1)
srow <- function(design, parameter) 'which(b$summary$design == "D" & b$summary$parameter == "P")' |>
  sub(pattern = "D", replacement = design) |> sub(pattern = "P", replacement = parameter)
defects <- list(
  none = "",
  opening_pair_apart = paste0("b$summary$mean[", srow("long_weak", "psi"), "] <- 0.5"),
  opening_closure_rate = 'b$flags$share[b$flags$design == "closure" & b$flags$check == "any"] <- 0.01',
  bar_example_truth = paste0("b$summary$truth[", srow("long_weak", "p"), "] <- 0.16"),
  states_far_pair = 'i <- which.max(abs(b$states$bias[b$states$kind == "standard"])); b$states$mean[b$states$kind == "standard"][i] <- b$states$truth[b$states$kind == "standard"][i]',
  states_calibration_sign = 'i <- which.max(abs(b$states$calibration[b$states$kind == "standard"])); b$states$calibration[b$states$kind == "standard"][i] <- -b$states$calibration[b$states$kind == "standard"][i]',
  hard_small_pair = paste0("b$summary$mean[", srow("small", "psi"), "] <- 0.46"),
  hard_closure_use = paste0("b$summary$truth[", srow("closure", "psi, against sites ever used"), "] <- 0.7"),
  figure_closure_means = paste0("b$summary$mean[", srow("closure", "psi, against sites ever used"), "] <- 0.75"),
  low_p_one_truth = "b$facts$low_p$psi <- c(0.5, 0.5)",
  passing_fits_on_target = paste0("b$summary$bias_rest[", srow("small", "psi"), "] <- 0"),
  farthest_printed = paste0("b$summary$mean[", srow("pcr_visits", "p"), "] <- 0.6905"),
  split_exception = 'b$flags$share[b$flags$design == "split" & b$flags$check == "any"] <- 0.9',
  these_surveys = 'i <- which(b$states$design == "falling_p_by_pass"); b$states$bias[i] <- 0.019; b$states$mean[i] <- b$states$truth[i] + 0.019',
  farthest_is_detection = paste0("b$summary$mean[", srow("long_weak", "p"), "] <- 0.159; b$summary$bias[", srow("long_weak", "p"), "] <- 0.009"),
  rare_misses_one = "b$facts$rare$visits <- 6",
  small_misses_two = "b$facts$small$psi <- 0.2",
  low_p_named_once = "b$facts$rare$p <- 0.1",
  same_survey = 'i <- which(b$states$design == "drops"); b$states$calibration[i] <- 0.019',
  coverage_too_high = 'i <- which(b$states$design == "pcr_visits"); b$states$coverage[i] <- 0.99',
  mostly_high = 'h <- b$summary$kind == "hard" & grepl("^psi", b$summary$parameter); b$summary$bias[h] <- -abs(b$summary$bias[h])'
)
for (nm in names(defects)) {
  run <- append(code, defects[[nm]], after = at)
  f <- tempfile(fileext = ".R")
  writeLines(run, f)
  grDevices::pdf(NULL)
  msg <- tryCatch({ source(f, local = new.env()); "PASSED" }, error = function(e) conditionMessage(e))
  grDevices::dev.off()
  cat(sprintf("%-24s %s\n", nm, gsub("\n", " ", substr(msg, 1, 150))))
}
