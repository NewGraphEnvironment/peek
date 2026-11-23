# How close the richness estimate comes at each number of units, and the range of sizes a
# standard design is held to that follows from it (peek#14, decision 19).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/richness_range.R 2>&1 |
#     tee data-raw/logs/richness_range/<yyyymmdd>_i<N>_richness_range_floor.txt
#
# iNEXT's Chao2 estimate, with an interval from the species observed to iNEXT's upper end, is
# measured on four spreads of detection among species at eight numbers of units, 2,000 surveys
# a spread and size from one seed (`recovery_range_richness`, R/recovery-richness.R). The camera
# spread chooses; the other three are run and reported. The spreads, the sizes and the rule
# (`recovery_range_choose()`) were shown to the owner and written before this script was first
# run.
#
# It prints a row for each spread and size, then what the rule chooses and whether the
# package's `recovery_rule_richness` is that.
#
# Two things are measured beside the fit's own numbers, and choose nothing. Each cell also has
# `cover_inext`, how often iNEXT's own interval for richness holds the truth: the fit keeps
# its upper end and starts at the species observed, where iNEXT's starts above them wherever
# its estimate adds species. And a
# second, smaller run (`facts$theirs`), drawn after the first from a seed of its own, measures
# the interval iNEXT gives for the sample coverage, which the fit does not report: how often
# it holds each survey's own coverage, and the coverage such surveys are expected to have.
#
# Writes research/recovery_range.csv (the rows), research/recovery_range_theirs.csv (the
# second run's) and inst/vignette-data/range_richness.rds for
# the article and the tests: the rows, the choice, the facts of the run, the bar, the commit,
# date and machine, iNEXT's version, and a digest of the model's sources and of this script as
# it is running (`recovery_code_digest()`), which tests/testthat/test-recovery-bundle.R holds
# it to. Run it again after a change to either.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, so the commit
# it records is the code that ran. A fit that raises an error stops it: no cell is read with a
# survey left out.

this <- file.path("data-raw", "richness_range.R")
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
digest <- get("recovery_code_digest", ns)("richness", script = running)
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
started <- stamp()
facts <- get("recovery_range_richness", ns)
bar <- get("recovery_bar", ns)
count <- get("recovery_bar_count", ns)
machine <- get("recovery_machine", ns)()
richness_survey <- get("richness_survey", ns)
richness_expected <- get("richness_expected", ns)
inext <- as.character(utils::packageVersion("iNEXT"))

cat("richness_range\nstarted", started, "\ncommit", commit, "\ncode digest", digest,
    "\nreps", facts$reps, "seed", facts$seed, "\n")
cat(R.version.string, "\niNEXT", inext, "\n")
for (k in names(machine)) cat(k, machine[[k]], "\n")
cat("a size is inside where, each with 2 Monte Carlo standard errors to spare: richness's mean is within",
    count, "of the truth as a share of it; its interval holds the truth in at least", bar[["coverage"]],
    "of surveys; the coverage estimate's mean is within", bar[["bias"]], "of the surveys' own\n")
cat("the spread that chooses:", facts$chooses, "\n")

# The checks of a fit that can fail, in the order their shares are kept: a fit that has no
# row for one of them stops the run below, where a share with no number is refused.
checks <- c("coverage", "seen_twice")

# One cell: every survey of one spread at one number of units, one visit a site.
cell <- function(spread, size) {
  shares <- facts$spreads[[spread]]
  truth <- length(shares)
  fits <- t(vapply(seq_len(facts$reps), function(r) {
    y <- richness_survey(shares, n_site = size)
    fit <- peek::pk_fit_richness(y)
    est <- fit$estimates
    failed <- !fit$diagnostics$pass[match(checks, fit$diagnostics$check)]
    # iNEXT's own lower end for richness, on the same survey: its upper end is the fit's
    theirs <- suppressWarnings(
      iNEXT::ChaoRichness(c(ncol(y), unname(fit$fitted$incidences)), datatype = "incidence_freq")
    )
    stopifnot(isTRUE(all.equal(theirs[[5]], est$upper[1])) || (is.na(est$upper[1]) && !is.finite(theirs[[5]])))
    c(
      observed = fit$n[["species"]], estimate = est$estimate[1], lower = est$lower[1], upper = est$upper[1],
      coverage = est$estimate[2], own = attr(y, "truth")$coverage, lower_inext = theirs[[4]], failed
    )
  }, numeric(7 + length(checks))))
  covered <- !is.na(fits[, "lower"]) & !is.na(fits[, "upper"]) & fits[, "lower"] <= truth & truth <= fits[, "upper"]
  covered_inext <- is.finite(fits[, "lower_inext"]) & !is.na(fits[, "upper"]) & fits[, "lower_inext"] <= truth &
    truth <= fits[, "upper"]
  error <- fits[, "estimate"] - truth
  gap <- fits[, "coverage"] - fits[, "own"]
  expected <- richness_expected(shares, n_site = size)
  data.frame(
    spread = spread, size = size, species = truth,
    expected_observed = expected$observed, expected_coverage = expected$coverage,
    observed = mean(fits[, "observed"]), mean = mean(fits[, "estimate"]), bias = mean(error),
    off = abs(mean(error)) / truth, off_mcse = stats::sd(error) / sqrt(facts$reps) / truth,
    cover = mean(covered), cover_mcse = sqrt(mean(covered) * (1 - mean(covered)) / facts$reps),
    cover_inext = mean(covered_inext),
    upper_below = mean(!is.na(fits[, "upper"]) & fits[, "upper"] < truth), no_interval = mean(is.na(fits[, "upper"])),
    coverage_own = mean(fits[, "own"]), coverage_mean = mean(fits[, "coverage"]),
    gap = abs(mean(gap)), gap_mcse = stats::sd(gap) / sqrt(facts$reps),
    flag_coverage = mean(fits[, 8]), flag_seen_twice = mean(fits[, 9])
  )
}

set.seed(facts$seed)
rows <- do.call(rbind, lapply(names(facts$spreads), function(spread) {
  t0 <- Sys.time()
  out <- do.call(rbind, lapply(facts$sizes, function(size) cell(spread, size)))
  cat(sprintf("%s: %.0f s\n", spread, as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  out
}))
rownames(rows) <- NULL
stopifnot(nrow(rows) == length(facts$spreads) * length(facts$sizes), !anyNA(rows))
rows$inside <- get("recovery_range_inside", ns)(rows)

cat("\neach spread and size: richness as a share of the truth, its interval, and the coverage estimate\n")
shown <- rows[c("spread", "size", "species", "observed", "mean", "off", "off_mcse", "cover", "cover_mcse",
                "cover_inext", "gap", "gap_mcse", "inside")]
num <- vapply(shown, is.double, logical(1))
shown[num] <- lapply(shown[num], round, 4)
print(shown, row.names = FALSE)
cat("\nthe share of surveys each check of the fit failed\n")
flags <- rows[c("spread", "size", "flag_coverage", "flag_seen_twice", "upper_below", "no_interval")]
num <- vapply(flags, is.double, logical(1))
flags[num] <- lapply(flags[num], round, 4)
print(flags, row.names = FALSE)

choice <- get("recovery_range_choose", ns)(rows)
if (is.null(choice)) {
  cat("\nNO CHOICE: the largest size is not inside for", facts$chooses, ". The table goes to the owner.\n")
} else {
  cat(sprintf(
    "\nCHOICE: from %s to %s units, inside by %.1f Monte Carlo errors on richness's mean, %.1f on its interval, %s\n",
    format(choice$floor), format(choice$ceiling), choice$margin[["richness"]], choice$margin[["interval"]],
    sprintf("%.1f on coverage", choice$margin[["coverage"]])
  ))
  below <- choice$scores[choice$scores$size < choice$floor, ]
  if (nrow(below)) {
    last <- below[nrow(below), ]
    cat(sprintf(
      "the size below, %s units: richness %.4f of the truth off (error %.4f), interval %.4f (error %.4f), inside: %s\n",
      format(last$size), last$off, last$off_mcse, last$cover, last$cover_mcse, last$inside
    ))
  } else {
    cat("no smaller size was run\n")
  }
  rule <- get0("recovery_rule_richness", ns)
  if (is.null(rule)) {
    cat("the package has no rule for a standard design yet\n")
  } else {
    same <- identical(as.numeric(rule[["units_low"]]), as.numeric(choice$floor)) &&
      identical(as.numeric(rule[["units_high"]]), as.numeric(choice$ceiling))
    cat("the rule's units run from", rule[["units_low"]], "to", rule[["units_high"]],
        if (same) "(the choice)" else "(NOT the choice)", "\n")
  }
}

# iNEXT's interval for the sample coverage, which a fit does not report: the estimate plus and
# minus a normal quantile times the spread of the estimate over bootstrap surveys. Held here
# against each survey's own coverage and against the coverage such surveys are expected to
# have, on the spread that chooses. Drawn after the range's surveys, from its own seed.
theirs <- facts$theirs
set.seed(theirs$seed)
shares <- facts$spreads[[facts$chooses]]
their_rows <- do.call(rbind, lapply(theirs$sizes, function(size) {
  expected <- richness_expected(shares, n_site = size)$coverage
  held <- t(vapply(seq_len(theirs$reps), function(r) {
    y <- richness_survey(shares, n_site = size)
    seen <- rowSums(y)
    curve <- suppressWarnings(iNEXT::iNEXT(
      as.numeric(c(size, seen[seen > 0])), q = 0, datatype = "incidence_freq", size = size, se = TRUE,
      nboot = theirs$resamples
    ))$iNextEst$size_based
    at <- curve[curve$Method == "Observed", ]
    own <- attr(y, "truth")$coverage
    c(own = at$SC.LCL <= own && own <= at$SC.UCL, expected = at$SC.LCL <= expected && expected <= at$SC.UCL,
      width = at$SC.UCL - at$SC.LCL)
  }, numeric(3)))
  stopifnot(!anyNA(held))
  error <- function(x) sqrt(mean(x) * (1 - mean(x)) / theirs$reps)
  data.frame(
    spread = facts$chooses, size = size, reps = theirs$reps, resamples = theirs$resamples,
    expected_coverage = expected, holds_own = mean(held[, "own"]), holds_own_mcse = error(held[, "own"]),
    holds_expected = mean(held[, "expected"]), holds_expected_mcse = error(held[, "expected"]),
    width = mean(held[, "width"])
  )
}))
cat("\niNEXT's interval for the sample coverage, on", theirs$reps, "surveys a size at", theirs$resamples,
    "resamples: how often it holds\n")
shown <- their_rows
num <- vapply(shown, is.double, logical(1))
shown[num] <- lapply(shown[num], round, 4)
print(shown, row.names = FALSE)

round_cols <- function(x, digits = 5) {
  num <- vapply(x, is.double, logical(1))
  x[num] <- lapply(x[num], round, digits)
  x
}
csv <- file.path("research", "recovery_range.csv")
utils::write.csv(round_cols(rows), csv, row.names = FALSE, na = "")
cat("wrote", csv, "\n")
csv <- file.path("research", "recovery_range_theirs.csv")
utils::write.csv(round_cols(their_rows), csv, row.names = FALSE, na = "")
cat("wrote", csv, "\n")
bundle <- list(
  cells = rows, theirs = their_rows, choice = choice, facts = facts, bar = bar, bar_count = count,
  built = list(commit = commit, date = started, reps = facts$reps, seed = facts$seed, r = R.version.string,
               inext = inext, machine = machine),
  digest = digest
)
bundle_path <- file.path("inst", "vignette-data", "range_richness.rds")
saveRDS(bundle, bundle_path, version = 2)
cat("wrote", bundle_path, "\nfinished", stamp(), "\n")
