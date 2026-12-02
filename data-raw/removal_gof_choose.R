# Which goodness-of-fit statistic that keeps sites apart a removal fit carries beside the pooled
# one (peek#105, chosen at peek#109's gate).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/removal_gof_choose.R 2>&1 |
#     tee data-raw/logs/removal_gof/<yyyymmdd>_i<N>_removal_gof_choose.txt
#
# The pooled statistic (`removal_chisq()`, R/pk_fit_removal.R) sums the catch on each pass over
# the sites, so capture that differs among sites still sums to a catch that falls as one p's
# would. Two candidates keep the sites apart, both written here and nowhere else until one is
# chosen:
#   chisq_sites  a chi-square of each site's catch on each pass against its own total shared
#                among the passes as the fit expects, summed over the sites
#   mean_pass    how far each site's mean pass of capture lies from the fitted one, each site
#                weighted by its catch and the spread of one fish's pass, summed over the sites
# Each is measured as the check measures it: on 1,000 surveys of each goodness-of-fit scenario
# (`recovery_gof_removal()`), each fitted and checked against 99 surveys simulated from its fit
# and refitted, all three statistics read on the same surveys. A scenario's share rejected is
# of the surveys the check runs on: those whose catch fell (`gof_skip.pk_removal()`). The pooled
# statistic is not run at two passes, where the fit matches the pooled catch.
#
# The rule that chooses, `recovery_gof_choose_removal()` in R/recovery-removal.R, was written
# at peek#109's gate before this script was first run: eligible where the share rejected where the
# model holds is at most 0.05 and 2 Monte Carlo errors, at three and at two passes; then the
# candidates whose share rejected where p differs among sites at three passes is within 2 errors
# of the highest stay in (the error of the difference, taken as if the two were measured on
# different surveys), and the same is read at two passes among those; a tie left goes to
# chisq_sites. A probe of 100 surveys a scenario at the gate had both candidates rejecting every
# survey where p differs among sites, so the expected answer was chisq_sites, by the last step.
#
# Prints each statistic's share rejected on each scenario with its Monte Carlo error, then the
# rule's answer, and whether the package's site by site statistic (`removal_chisq_sites()`) is
# the candidate chosen, read on one survey. Its first run (peek#109, 2026-12-02, on the Apple M1
# Max) chose chisq_sites, by the last step; the statistic was then written into
# R/pk_fit_removal.R.
#
# Writes inst/vignette-data/gof_removal.rds for the model's article and the tests: the table, the
# rule's facts and answer, the survey the package's statistic is read on with each candidate's
# value there, the run's numbers, the commit, date and machine, and a digest of the model's
# sources and of this script as it is running (`recovery_code_digest()`), which
# tests/testthat/test-recovery-bundle.R holds it to. Run it again after a change to either.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, so the commit
# it records is the code that ran.

this <- file.path("data-raw", "removal_gof_choose.R")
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
digest <- get("recovery_code_digest", ns)("removal", script = running)
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
started <- stamp()
surveys <- 1000L
nsim <- 99L
alpha <- 0.05
seed <- 20261202L
scenarios <- get("recovery_gof_removal", ns)()
simulate_scenario <- get("recovery_gof_sim_removal", ns)
removal_core <- get("removal_core", ns)
removal_chisq <- get("removal_chisq", ns)
removal_mean_pass <- get("removal_mean_pass", ns)
choose <- get("recovery_gof_choose_removal", ns)
facts <- get("recovery_gof_rule_removal", ns)
machine <- get("recovery_machine", ns)()

cat("removal_gof_choose\nstarted", started, "\ncommit", commit, "\ncode digest", digest,
    "\nsurveys", surveys, "nsim", nsim, "seed", seed, "\n")
cat(R.version.string, "\n")
for (k in names(machine)) cat(k, machine[[k]], "\n")

# the candidates, and the pooled statistic beside them; each takes a survey and the fitted
# probability that a fish is caught on each pass
chisq_sites <- function(y, pi) {
  expected <- outer(rowSums(y), pi / sum(pi))
  sum(((y - expected)^2 / expected)[expected > 0])
}
mean_pass <- function(y, pi) {
  share <- pi / sum(pi)
  passes <- seq_len(ncol(y))
  centre <- sum(share * passes)
  spread <- sum(share * (passes - centre)^2)
  total <- rowSums(y)
  caught <- total > 0
  site_mean <- as.vector(y %*% passes)[caught] / total[caught]
  sum(total[caught] * (site_mean - centre)^2) / spread
}
statistics <- list(pooled = removal_chisq, chisq_sites = chisq_sites, mean_pass = mean_pass)
stopifnot(identical(setdiff(names(statistics), "pooled"), facts$candidates))
read_all <- function(y, pi) vapply(statistics, function(f) f(y, pi), numeric(1))

# one survey checked as pk_diag_gof() checks it: NULL where the check does not run, else each
# statistic's p-value from the same simulated surveys
check <- function(y) {
  if (!sum(y) || removal_mean_pass(y) >= (ncol(y) + 1) / 2) return(NULL)
  fitted <- removal_core(y, 0.95)$fitted
  observed <- read_all(y, fitted$pi)
  simulated <- vapply(seq_len(nsim), function(b) {
    sim <- unclass(peek::pk_sim_removal(nrow(y), ncol(y), n_fish = round(fitted$N), p = fitted$p))
    attr(sim, "truth") <- NULL
    read_all(sim, removal_core(sim, 0.95)$fitted$pi)
  }, numeric(length(statistics)))
  p <- (1 + rowSums(simulated >= observed)) / (nsim + 1)
  # the pooled statistic is not run at two passes, where it is rounding error
  if (ncol(y) == 2) p[["pooled"]] <- NA_real_
  p
}

set.seed(seed)
rows <- do.call(rbind, lapply(names(scenarios), function(k) {
  t0 <- Sys.time()
  s <- scenarios[[k]]
  ran <- Filter(Negate(is.null), lapply(seq_len(surveys), function(i) {
    y <- simulate_scenario(s)
    check(matrix(as.numeric(y), nrow(y), dimnames = dimnames(y)))
  }))
  p <- do.call(rbind, ran)
  out <- data.frame(
    scenario = k, statistic = names(statistics), ran = length(ran),
    rejected = colMeans(p < alpha), row.names = NULL
  )
  out$mcse <- sqrt(out$rejected * (1 - out$rejected) / out$ran)
  cat(sprintf("\n%s: %s, checked on %d of %d surveys, %.0f s\n", k, s$what, length(ran), surveys,
              as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  for (i in seq_len(nrow(out))) {
    if (is.na(out$rejected[i])) {
      cat(sprintf("   %-12s not run\n", out$statistic[i]))
    } else {
      cat(sprintf("   %-12s rejected at %.2f in %.3f (MCSE %.4f)\n", out$statistic[i], alpha, out$rejected[i],
                  out$mcse[i]))
    }
  }
  out
}))

ran <- unique(rows$ran[rows$scenario %in% c("holds", "holds_two", "p_differs", "differs_two")])
if (length(ran) != 1) {
  stop("the scenarios the rule reads were checked on different numbers of surveys: ", paste(ran, collapse = ", "))
}
read <- rows[rows$statistic != "pooled", ]
answer <- choose(data.frame(candidate = read$statistic, scenario = read$scenario, rejected = read$rejected), ran)
cat(sprintf("\nthe rule: eligible where the model holds at %.4f or under, at three and at two passes\n",
            answer$level_line))
cat("eligible:", paste(names(answer$eligible), answer$eligible, collapse = ", "), "\n")
cat("chosen:", if (answer$qualified) answer$choice else "none, so no second row", "(decided at:", answer$step, ")\n")

# the package's site by site statistic, read on one survey beside each candidate: the test holds
# it to the one chosen
set.seed(seed)
probe_y <- simulate_scenario(scenarios$p_differs)
probe_y <- matrix(as.numeric(probe_y), nrow(probe_y))
probe_pi <- removal_core(probe_y, 0.95)$fitted$pi
probe <- list(y = probe_y, pi = probe_pi, values = read_all(probe_y, probe_pi))
package <- get("removal_chisq_sites", ns)(probe_y, probe_pi)
if (answer$qualified) {
  same <- isTRUE(all.equal(package, probe$values[[answer$choice]]))
  cat("the package's site by site statistic is", if (same) "the choice" else "NOT the choice", "\n")
}

bundle <- list(
  rows = rows, choice = answer, rule = facts, probe = probe,
  built = list(commit = commit, date = started, surveys = surveys, nsim = nsim, seed = seed, r = R.version.string,
               machine = machine),
  digest = digest
)
bundle_path <- file.path("inst", "vignette-data", "gof_removal.rds")
saveRDS(bundle, bundle_path, version = 2)
cat("wrote", bundle_path, "\nfinished", stamp(), "\n")
