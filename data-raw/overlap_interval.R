# Which bootstrap interval of the overlap covers the truth, on the standard designs, and the
# one the rule keeps (peek#13, decisions 10 and 20).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/overlap_interval.R 2>&1 |
#     tee data-raw/logs/overlap_interval/<yyyymmdd>_i<N>_overlap_interval_coverage.txt
#
# A bootstrap of the overlap gives three intervals (`overlap_intervals()`, R/pk_fit_overlap.R):
# the resamples' quantiles (percentile), those reflected about the estimate (basic), and those
# moved by the bootstrap's own bias (moved). The rule that chooses among them was written at
# the plan gate, before any was measured (`recovery_interval_choose()`, R/recovery-overlap.R):
# the one whose lowest coverage over the standard designs is highest, among those that cover
# at least the bar on every one, a tie going to the simplest.
#
# Every standard design is run (`recovery_interval_overlap`: 2,000 surveys each, from a seed
# that is neither the live tests' nor the logged run's), each survey fitted once by the
# design's own fit, at its 200 resamples, and all three intervals taken from that fit's
# resamples. One design is run again at the 999 resamples a fit draws by default, to see that
# the coverage measured at 200 is not a property of 200.
#
# It prints the coverage of each interval on each design, with its Monte Carlo standard error
# and mean width, then what the rule keeps and whether the package's `overlap_interval` is
# that.
#
# Writes research/recovery_interval.csv and inst/vignette-data/interval_overlap.rds for the
# article and the tests: the table, the check at 999 resamples, the choice, the facts of the
# run, the bar, the commit, date and machine, and a digest of the model's sources and of this
# script as it is running (`recovery_code_digest()`), which
# tests/testthat/test-recovery-bundle.R holds it to. Run it again after a change to either.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, so the commit
# it records is the code that ran.

this <- file.path("data-raw", "overlap_interval.R")
depends <- c("R", "DESCRIPTION", "NAMESPACE", "data", this)
dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
if (length(attr(dirty, "status")) || length(dirty)) {
  stop("commit the changes to ", paste(depends, collapse = ", "), " first: the run records the commit it was made at")
}
commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
if (length(attr(commit, "status")) || length(commit) != 1) stop("git rev-parse HEAD failed")
pkgload::load_all(quiet = TRUE, helpers = FALSE)
ns <- asNamespace("peek")
# (Rscript writes a space in the path as "~+~")
running <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)), fixed = TRUE)
if (length(running) != 1) stop("run this script with Rscript, so it can read its own code")
digest <- get("recovery_code_digest", ns)("overlap", script = running)
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
started <- stamp()
facts <- get("recovery_interval_overlap", ns)
bar <- get("recovery_bar", ns)
machine <- get("recovery_machine", ns)()
overlap_intervals <- get("overlap_intervals", ns)
designs <- get("recovery_designs", ns)("overlap")
standard <- names(designs)[vapply(designs, function(d) d$kind == "standard", logical(1))]

cat("overlap_interval\nstarted", started, "\ncommit", commit, "\ncode digest", digest,
    "\nreps", facts$reps, "seed", facts$seed, "\n")
cat(R.version.string, "\n")
for (k in names(machine)) cat(k, machine[[k]], "\n")
cat("bar: coverage >=", bar[["coverage"]], "on every standard design\n")

# One design: `reps` surveys, each fitted once, and each interval read from that fit's
# resamples at the fit's own level. A row for each interval.
run <- function(design, reps, resamples = NULL) {
  d <- designs[[design]]
  if (is.null(resamples)) resamples <- d$facts$resamples
  t0 <- Sys.time()
  hit <- vapply(seq_len(reps), function(r) {
    sim <- d$simulate()
    fit <- peek::pk_fit_overlap(sim$a, sim$b, nboot = resamples)
    truth <- attr(sim, "truth")$overlap
    iv <- overlap_intervals(fit$estimates$estimate, fit$fitted$resamples, fit$level)
    c(covered = iv[, "lower"] <= truth & truth <= iv[, "upper"], width = iv[, "upper"] - iv[, "lower"])
  }, numeric(6))
  kinds <- rownames(overlap_intervals(0.5, c(0.4, 0.5, 0.6), 0.95))
  coverage <- rowMeans(hit[1:3, , drop = FALSE])
  cat(sprintf("%s, %d resamples: %.0f s\n", design, resamples, as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  data.frame(
    design = design, resamples = resamples, interval = kinds, coverage = unname(coverage),
    mcse = unname(sqrt(coverage * (1 - coverage) / reps)), width = unname(rowMeans(hit[4:6, , drop = FALSE])),
    reps = reps
  )
}

set.seed(facts$seed)
table <- do.call(rbind, lapply(standard, run, reps = facts$reps))
check <- run(facts$check$design, facts$check$reps, facts$check$resamples)
rownames(table) <- rownames(check) <- NULL
stopifnot(nrow(table) == 3 * length(standard), !anyNA(table), !anyNA(check))

show <- function(x) {
  num <- vapply(x, is.double, logical(1))
  x[num] <- lapply(x[num], round, 4)
  print(x, row.names = FALSE)
}
cat("\ncoverage of each interval on each standard design\n")
show(table)
cat("\nand on", facts$check$design, "at", facts$check$resamples, "resamples\n")
show(check)

choice <- get("recovery_interval_choose", ns)(table)
if (is.null(choice)) {
  cat("\nNO CHOICE: no interval covers the bar on every standard design. The table goes to the owner.\n")
} else {
  cat(sprintf("\nCHOICE: the %s interval (lowest coverage %.4f, MCSE %.4f, %.1f MCSE above the bar)\n",
              choice$interval, choice$coverage, choice$mcse, (choice$coverage - bar[["coverage"]]) / choice$mcse))
  set <- get("overlap_interval", ns)
  cat("the package's interval is", set,
      if (identical(set, choice$interval)) "(the choice)" else "(NOT the choice)", "\n")
}

round_cols <- function(x, digits = 5) {
  num <- vapply(x, is.double, logical(1))
  x[num] <- lapply(x[num], round, digits)
  x
}
csv <- file.path("research", "recovery_interval.csv")
utils::write.csv(round_cols(rbind(table, check)), csv, row.names = FALSE, na = "")
cat("wrote", csv, "\n")
bundle <- list(
  table = table, check = check, choice = choice, facts = facts, bar = bar,
  built = list(commit = commit, date = started, reps = facts$reps, seed = facts$seed, r = R.version.string,
               machine = machine),
  digest = digest
)
bundle_path <- file.path("inst", "vignette-data", "interval_overlap.rds")
saveRDS(bundle, bundle_path, version = 2)
cat("wrote", bundle_path, "\nfinished", stamp(), "\n")
