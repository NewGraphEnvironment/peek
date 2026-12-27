# What the richness estimate gives where sites are visited again, with each visit counted as a
# unit and with each site's visits pooled into one (peek#59).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/richness_units.R 2>&1 |
#     tee data-raw/logs/richness_units/<yyyymmdd>_i<N>_richness_units_pooled.txt
#
# The estimate takes units as independent, and visits to one site are not: a species absent from
# the site is missed on every one. `pk_history_matrix()` makes each site one unit. The two
# designs of the recovery run that visit sites again, `repeat_visits` and `repeat_few`
# (recovery_designs_richness(), R/recovery-richness.R), are simulated 2,000 times each from one
# seed, written here before the script was first run, and every survey is fitted both ways, so
# the two forms are compared on the same surveys.
#
# The visits are pooled by arithmetic on the simulated matrix, not by `pk_history_matrix()`: that
# function is on no fit's path, so the digest below does not hold it. A test in
# tests/testthat/test-pk_history_matrix.R holds its matrix of a simulated survey to the same sum.
#
# Each survey's own sample coverage is of the unit it is fitted in: the share of a unit's
# expected detections that belongs to species the survey detected. A visit detects a species with
# probability psi * p, and a site visited v times with psi * (1 - (1 - p)^v).
#
# It stops where the two forms of a survey observe different species, which pooling cannot do.
# It prints its visits-as-units means beside those of the recovery run's bundle, whose surveys
# were drawn from another seed, and does not stop on them: the driver runs the two scripts side
# by side, so that bundle can be of older code. tests/testthat/test-recovery-bundle.R holds the
# two together.
#
# Writes inst/vignette-data/units_richness.rds for the article and the tests: the rows, the facts
# of the run, the commit, date and machine, iNEXT's version, and a digest of the model's sources
# and of this script as it is running (`recovery_code_digest()`). Run it again after a change to
# either.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, so the commit it
# records is the code that ran. A fit that raises an error stops it.

this <- file.path("data-raw", "richness_units.R")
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
machine <- get("recovery_machine", ns)()
inext <- as.character(utils::packageVersion("iNEXT"))
designs <- get("recovery_designs_richness", ns)()[c("repeat_visits", "repeat_few")]
facts <- list(designs = lapply(designs, function(d) d$facts), reps = 2000L, seed = 20261226L)

options(width = 130)
cat("richness_units\nstarted", started, "\ncommit", commit, "\ncode digest", digest,
    "\nreps", facts$reps, "seed", facts$seed, "\n")
cat(R.version.string, "\niNEXT", inext, "\n")
for (k in names(machine)) cat(k, machine[[k]], "\n")

# the checks of a fit that can fail, in the order their shares are kept
checks <- c("coverage", "seen_twice")
flags <- paste0("flag_", checks)

# One survey fitted in one form: `y` is species x units, `expected` what a unit is expected to
# detect of each species.
fit_form <- function(y, expected) {
  fit <- peek::pk_fit_richness(y)
  est <- fit$estimates
  found <- rowSums(y) > 0
  c(
    observed = fit$n[["species"]], estimate = est$estimate[1], lower = est$lower[1], upper = est$upper[1],
    coverage = est$estimate[2], own = sum(expected[found]) / sum(expected),
    failed = !fit$diagnostics$pass[match(checks, fit$diagnostics$check)]
  )
}

# The rows of one design: each visit a unit, then each site.
design_rows <- function(name) {
  d <- facts$designs[[name]]
  site <- rep(seq_len(d$sites), each = d$visits)
  runs <- vapply(seq_len(facts$reps), function(r) {
    y <- designs[[name]]$simulate()
    truth <- attr(y, "truth")
    pooled <- t(rowsum(t(y), site) > 0) * 1L
    if (!identical(which(rowSums(y) > 0), which(rowSums(pooled) > 0))) {
      stop(name, ": survey ", r, " observed other species once its visits were pooled")
    }
    # the visit form's own coverage is the simulator's, or a unit here is not a unit there
    out <- cbind(
      visit = fit_form(y, truth$psi * truth$p),
      site = fit_form(pooled, truth$psi * (1 - (1 - truth$p)^d$visits))
    )
    stopifnot(isTRUE(all.equal(out[["own", "visit"]], truth$coverage)), identical(truth$richness, designs_species(d)))
    out
  }, matrix(0, 6 + length(checks), 2))
  dimnames(runs)[[1]] <- c("observed", "estimate", "lower", "upper", "coverage", "own", flags)
  truth <- designs_species(d)
  miss <- abs(runs["estimate", , ] - truth)
  do.call(rbind, lapply(c("visit", "site"), function(form) {
    x <- t(runs[, form, ])
    error <- x[, "estimate"] - truth
    gap <- x[, "coverage"] - x[, "own"]
    none <- is.na(x[, "lower"]) | is.na(x[, "upper"])
    held <- !none & x[, "lower"] <= truth & truth <= x[, "upper"]
    data.frame(
      design = name, form = form, sites = d$sites, visits = d$visits,
      units = if (form == "visit") d$sites * d$visits else d$sites, species = truth,
      observed = mean(x[, "observed"]), mean = mean(x[, "estimate"]), bias = mean(error),
      mcse = stats::sd(error) / sqrt(facts$reps), sd = stats::sd(error), rmse = sqrt(mean(error^2)),
      # the share of surveys where this form's estimate is the closer of the two; ties are neither
      closer = mean(miss[form, ] < miss[setdiff(rownames(miss), form), ]),
      cover = mean(held), cover_mcse = sqrt(mean(held) * (1 - mean(held)) / facts$reps),
      width = stats::median((x[, "upper"] - x[, "lower"])[!none]), no_interval = mean(none),
      coverage_mean = mean(x[, "coverage"]), coverage_own = mean(x[, "own"]), gap = mean(gap),
      gap_mcse = stats::sd(gap) / sqrt(facts$reps),
      flagged = mean(rowSums(x[, flags]) > 0), flag_coverage = mean(x[, "flag_coverage"]),
      flag_seen_twice = mean(x[, "flag_seen_twice"])
    )
  }))
}
designs_species <- function(d) length(get("recovery_spread_richness", ns)[[d$spread]])

set.seed(facts$seed)
rows <- do.call(rbind, lapply(names(facts$designs), function(name) {
  t0 <- Sys.time()
  out <- design_rows(name)
  cat(sprintf("%s: %.0f s\n", name, as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  out
}))
rownames(rows) <- NULL
stopifnot(nrow(rows) == 2 * length(facts$designs), !anyNA(rows))

show <- function(cols) {
  x <- rows[cols]
  num <- vapply(x, is.double, logical(1))
  x[num] <- lapply(x[num], round, 4)
  print(x, row.names = FALSE)
}
cat("\neach design with a visit as the unit and with a site: richness over the surveys\n")
show(c("design", "form", "units", "species", "observed", "mean", "bias", "mcse", "sd", "rmse", "closer"))
cat("\nits interval, and the share of fits a check failed on\n")
show(c("design", "form", "cover", "cover_mcse", "width", "no_interval", "flagged", "flag_coverage", "flag_seen_twice"))
cat("\nthe coverage estimate against each survey's own coverage\n")
show(c("design", "form", "coverage_mean", "coverage_own", "gap", "gap_mcse"))

# beside the recovery run, on other surveys of the same designs
logged <- file.path("inst", "vignette-data", "recovery_richness.rds")
if (file.exists(logged)) {
  s <- readRDS(logged)$summary
  s <- s[s$parameter == "richness", ]
  s <- s[match(names(facts$designs), s$design), ]
  v <- rows[rows$form == "visit", ]
  cat("\na visit as the unit, here and in the recovery run's bundle\n")
  print(data.frame(design = v$design, mean = round(v$mean, 3), logged = round(s$mean, 3),
                   apart_in_errors = round((v$mean - s$mean) / sqrt(v$mcse^2 + s$mcse^2), 2)), row.names = FALSE)
}

bundle <- list(
  cells = rows, facts = facts,
  built = list(commit = commit, date = started, reps = facts$reps, seed = facts$seed, r = R.version.string,
               inext = inext, machine = machine),
  digest = digest
)
bundle_path <- file.path("inst", "vignette-data", "units_richness.rds")
saveRDS(bundle, bundle_path, version = 2)
cat("\nwrote", bundle_path, "\nfinished", stamp(), "\n")
