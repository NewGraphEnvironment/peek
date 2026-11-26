# What a multi-scale fit estimates where a survey's sites are not independent (peek#50): sites
# in pairs on one stream, an upper and a lower, whose states go together, or whose water
# carries DNA from the upper into the lower's samples.
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/multiscale_shared.R 2>&1 |
#     tee data-raw/logs/multiscale_shared/<yyyymmdd>_i<N>_multiscale_shared_pairs.txt
#
# `pk_fit_multiscale()` multiplies its likelihood over sites, so it takes one site's state to
# say nothing of another's. Two questions, each on surveys drawn here and fitted as the
# package fits any survey. How far does the coverage of an interval fall as the two sites of
# a pair come to share a state, and do the estimates themselves move? And what does DNA
# carried downstream do, where the states are independent?
#
# Every survey is `pairs` pairs of sites with the values below, on one of three designs, each
# inside the rule for a standard design, so dependence is the one thing varied within a design:
# `balanced`, the balanced recovery design at twice its sites (5 samples a site, theta 0.6),
# and, from peek#90, two named at peek#92's gate before their run, near the rule's edges:
# `fewer`, 3 samples a site and theta 0.65 (a site detection of 0.940), and `rarer`, 9 samples
# a site and theta 0.3 (0.949). The script stops unless each design's survey is inside the
# rule. A kind is a design and a line of the table:
#   design, samples, theta   the design, and its samples a site and theta
#   correlation   the correlation between the two states of a pair: the lower site takes the
#                 upper's state with this probability, and its own draw otherwise
#   carry         DNA carried from an upper site that holds the species into each sample at
#                 the lower site, as a share of theta: a second source beside the lower site's
#                 own, so a sample there holds DNA with probability
#                 1 - (1 - theta * z_lower) * (1 - carry * theta * z_upper)
# The two are varied one at a time, on each design. The kind with neither is the design's
# control: its sites are independent and the model holds, and the script stops unless every
# design's control meets what a standard design is held to, so a fault in the surveys every
# kind shares cannot read as an effect of dependence. A design whose control misses is taken
# out and the script run again without it, never replaced by one chosen after the result.
# The control cannot see a fault in the dependence itself, so each kind also
# reports what was drawn, and the script stops unless that is what the kind names:
#   pair_correlation   the correlation between the two states of a pair, over every pair drawn
#   held_*, drawn_*    the share of samples that held DNA, and the samples it is of, at each of
#                      the six classes of site the draw tells apart: an upper site with the
#                      species (theta) and without (none); and a lower site by its own state
#                      and the upper's, with the species alone (theta), with DNA carried in
#                      alone (carry * theta), with both (the two sources together) and with
#                      neither (none)
#   carried            `held_lower_carried` over theta: the share carried, as drawn (0 where
#                      no pair is such)
#
# Each kind is a recovery design built here and run by the package's own harness
# (`recovery_run()`), `reps` surveys from one seed. Samples and replicates are drawn by
# `pk_sim_multiscale()`, given each site's state as an occupancy of 0 or 1 and the probability
# that a sample there holds DNA; the truth it attaches is then set to the values the survey
# was drawn from. What each number is held against:
#   psi, theta, p        the values above and the design's. Under carried DNA that is the share of sites that
#                        hold the species, not the share where its DNA can be found, which is
#                        larger: the fit estimates the second and is held here to the first
#   the site state       at a site with no positive, the probability the model's formula gives
#                        at the values above (`site_bias`), and whether the site held the
#                        species (`site_calibration`)
#   the sample state     the same for a sample with no positive, against whether it held DNA,
#                        carried DNA included
# The columns, for each of psi, theta and p: `_mean`, `_bias`, `_mcse`, `_coverage`. Then
#   psi_sd, psi_se       the spread of the estimates of occupancy over surveys, and the mean
#                        standard error the fits report: an interval is too narrow by their ratio
#   flagged              the share of fits with a failed check
#   site_*, sample_*     the two states: bias, calibration and coverage, each with its error
#   false_presence       of the sites with a positive, the share that did not hold the
#                        species, over every survey. The harness takes a site with a positive
#                        as known to hold it and leaves it out of the states, so this is
#                        counted here
#   estimates_meet, states_meet, meets   `recovery_meets_bar()` on psi, theta and p,
#                        `recovery_states_meet()` on the states, and both with no fit in error
#   margin, nearest      how far the nearest number the verdict reads is from its line, in
#                        that number's Monte Carlo standard errors, and which number it is: as
#                        data-raw/multiscale_samples.R defines it, coverage included, since
#                        coverage is what dependence moves
#
# Writes inst/vignette-data/shared_multiscale.rds for the model's article: the table, the
# values every survey shares and the designs, the rule and the bar, the commit, date and machine, and a digest
# of the model's sources and of this script as it is running (`recovery_code_digest()`), which
# tests/testthat/test-recovery-bundle.R holds it to. Run it again after a change to either.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, so the commit
# it records is the code that ran. The kinds are run on parallel workers, each loading the same
# source tree; a kind's numbers depend on its seed and not on the worker.

reps <- 10000L
seed <- 20261125L
pairs <- 40L
replicates <- 3L
psi <- 0.5
p <- 0.6
designs <- data.frame(design = c("balanced", "fewer", "rarer"), samples = c(5L, 3L, 9L), theta = c(0.6, 0.65, 0.3))
correlations <- c(0, 0.25, 0.5, 0.75, 1)
carries <- c(0.25, 0.5, 1)

this <- file.path("data-raw", "multiscale_shared.R")
depends <- c("R", "DESCRIPTION", "NAMESPACE", "data", this)
dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
if (length(attr(dirty, "status")) || length(dirty)) {
  stop("commit the changes to ", paste(depends, collapse = ", "), " first: the run records the commit it was made at")
}
commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
if (length(attr(commit, "status")) || length(commit) != 1) stop("git rev-parse HEAD failed")
pkgload::load_all(quiet = TRUE, helpers = FALSE)
ns <- asNamespace("peek")
# The digest of the code that is about to run, taken now: of the model's sources as just
# loaded, with this script, as it is running, in the place of the logged-run script. A copy
# that differs from the one in the tree gives a digest the tests will not accept.
# (Rscript writes a space in the path as "~+~")
running <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)), fixed = TRUE)
if (length(running) != 1) stop("run this script with Rscript, so it can read its own code")
digest <- get("recovery_code_digest", ns)("multiscale", script = running)
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
started <- stamp()
cat("multiscale_shared\nstarted", started, "\ncommit", commit, "\ncode digest", digest, "\n")
cat("reps", reps, "seed", seed, "\n")
cat(R.version.string, "\n")
machine <- get("recovery_machine", ns)()
for (k in names(machine)) cat(k, machine[[k]], "\n")
rule <- get("recovery_rule_multiscale", ns)
cat("rule:", paste(names(rule), rule, collapse = ", "), "\n")
bar <- get("recovery_bar", ns)
cat("bar:", paste(names(bar), bar, collapse = ", "), "\n")
# the survey each design's kinds vary is inside the rule for a standard design
shows <- 1 - (1 - p)^replicates
designs$site_detection <- 1 - (1 - designs$theta * shows)^designs$samples
designs$in_rule <- 2 * pairs >= rule[["sites"]] & psi >= rule[["psi_low"]] & psi <= rule[["psi_high"]] &
  designs$theta >= rule[["theta_low"]] & designs$theta <= rule[["theta_high"]] &
  designs$site_detection >= rule[["detected"]] & shows >= rule[["sample_detected"]] &
  as.numeric(designs$samples >= rule[["samples"]]) >= rule[["resampled"]]
cat("pairs", pairs, "replicates", replicates, "psi", psi, "p", p, "\n")
print(format(designs, digits = 4), row.names = FALSE)
cat("\n")
if (!all(designs$in_rule)) {
  stop("the survey of ", paste(designs$design[!designs$in_rule], collapse = ", "),
       " is outside the rule for a standard design")
}

kinds <- do.call(c, lapply(seq_len(nrow(designs)), function(i) {
  d <- list(design = designs$design[i], samples = designs$samples[i], theta = designs$theta[i])
  c(
    lapply(correlations, function(x) c(d, list(correlation = x, carry = 0))),
    lapply(carries, function(x) c(d, list(correlation = 0, carry = x)))
  )
}))

# One kind of survey, on a worker.
run_kind <- function(kind, shared) {
  ns <- asNamespace("peek")
  n_site <- 2L * shared$pairs
  lower <- rep(c(FALSE, TRUE), shared$pairs)
  kept <- new.env()
  kept$psi <- numeric()
  kept$se <- numeric()
  kept$positive <- 0
  kept$false <- 0
  # what was drawn: sums over pairs of the upper state, the lower and their product; and, for
  # each of the six classes of site the draw tells apart, its samples and those that held DNA
  kept$drawn <- c(pairs = 0, upper = 0, lower = 0, both = 0)
  classes <- c("upper_with", "upper_without", "lower_own", "lower_carried", "lower_both", "lower_neither")
  kept$samples <- stats::setNames(numeric(6), classes)
  kept$holding <- stats::setNames(numeric(6), classes)
  kept$covered <- NULL
  states_of <- get("states_multiscale", ns)
  states_survey <- get("states_survey", ns)
  design <- list(
    kind = "hard", facts = c(kind, shared[c("pairs", "replicates", "psi", "p")]),
    description = "",
    simulate = function() {
      # the upper site of each pair, then the lower: the upper's state with probability
      # `correlation`, and a draw of its own otherwise, so each site holds the species with
      # probability psi and the two states have that correlation
      upper <- stats::rbinom(shared$pairs, 1L, shared$psi)
      copied <- stats::runif(shared$pairs) < kind$correlation
      own <- stats::rbinom(shared$pairs, 1L, shared$psi)
      z <- as.vector(rbind(upper, ifelse(copied, upper, own)))
      # the probability that a sample holds DNA: the site's own, and at a lower site what the
      # upper carries down, a second source
      above <- rep(upper, each = 2L) * lower
      holds <- 1 - (1 - kind$theta * z) * (1 - kind$carry * kind$theta * above)
      y <- peek::pk_sim_multiscale(
        n_site, kind$samples, shared$replicates, psi = as.numeric(holds > 0), theta = holds, p = shared$p
      )
      # the truth, as the values the survey was drawn from: occupancy and theta as the model
      # has them, and whether each site held the species
      truth <- attr(y, "truth")
      stopifnot(identical(truth$z, as.integer(holds > 0)))
      truth$psi <- rep(shared$psi, n_site)
      truth$theta <- matrix(kind$theta, n_site, kind$samples)
      truth$z <- as.integer(z)
      attr(y, "truth") <- truth
      z_upper <- z[!lower]
      z_lower <- z[lower]
      kept$drawn <- kept$drawn + c(shared$pairs, sum(z_upper), sum(z_lower), sum(z_upper * z_lower))
      # the sites of each class, by the states drawn, and the samples there that held DNA
      sites <- list(
        upper_with = which(!lower)[z_upper == 1L], upper_without = which(!lower)[z_upper == 0L],
        lower_own = which(lower)[z_lower == 1L & z_upper == 0L],
        lower_carried = which(lower)[z_lower == 0L & z_upper == 1L],
        lower_both = which(lower)[z_lower == 1L & z_upper == 1L],
        lower_neither = which(lower)[z_lower == 0L & z_upper == 0L]
      )
      stopifnot(identical(names(sites), classes), sum(lengths(sites)) == n_site)
      kept$samples <- kept$samples + lengths(sites) * kind$samples
      kept$holding <- kept$holding + vapply(sites, function(i) sum(truth$a[i, ]), numeric(1))
      y
    },
    fit = function(sim) peek::pk_fit_multiscale(sim, nsim = 0),
    targets = function(fit, sim) {
      est <- fit$estimates
      kept$psi <- c(kept$psi, est$estimate[est$parameter == "psi"])
      kept$se <- c(kept$se, est$se[est$parameter == "psi"])
      # of the sites with a positive, those that did not hold the species
      positive <- rowSums(sim, na.rm = TRUE) > 0
      kept$positive <- kept$positive + sum(positive)
      kept$false <- kept$false + sum(positive & attr(sim, "truth")$z == 0L)
      cbind(
        data.frame(parameter = c("psi", "theta", "p"), truth = c(shared$psi, kind$theta, shared$p)),
        est[c("estimate", "lower", "upper")]
      )
    },
    # each survey's share of units covered, by state, kept as the harness takes it: the
    # coverage of a state is their mean, and its Monte Carlo error is theirs
    states = function(fit, sim) {
      units <- states_of(fit, sim)
      kept$covered <- rbind(kept$covered, states_survey(units)[c("state", "covered")])
      units
    }
  )
  run <- get("recovery_run", ns)("multiscale", design, reps = shared$reps, seed = shared$seed)
  s <- run$summary
  st <- run$states
  by_name <- function(k) s[s$parameter == k, ]
  state <- function(k) st[st$state == k, ]
  state_cover <- function(k) kept$covered$covered[kept$covered$state == k]
  cover_mcse <- function(x) stats::sd(x) / sqrt(length(x))
  stopifnot(
    length(kept$psi) == by_name("psi")$n, nrow(st) == 2,
    isTRUE(all.equal(mean(state_cover("site")), state("site")$coverage)),
    isTRUE(all.equal(mean(state_cover("sample")), state("sample")$coverage))
  )
  out <- data.frame(
    design = kind$design, samples = kind$samples, theta = kind$theta,
    correlation = kind$correlation, carry = kind$carry, n = by_name("psi")$n, errors = run$errors,
    psi_mean = by_name("psi")$mean, psi_bias = by_name("psi")$bias, psi_mcse = by_name("psi")$mcse,
    psi_coverage = by_name("psi")$coverage, psi_sd = stats::sd(kept$psi), psi_se = mean(kept$se, na.rm = TRUE),
    theta_mean = by_name("theta")$mean, theta_bias = by_name("theta")$bias, theta_mcse = by_name("theta")$mcse,
    theta_coverage = by_name("theta")$coverage,
    p_mean = by_name("p")$mean, p_bias = by_name("p")$bias, p_mcse = by_name("p")$mcse,
    p_coverage = by_name("p")$coverage,
    flagged = run$flags$share[run$flags$check == "any"],
    site_truth = state("site")$truth, site_mean = state("site")$mean, site_bias = state("site")$bias,
    site_mcse = state("site")$mcse, site_calibration = state("site")$calibration,
    site_calibration_mcse = state("site")$calibration_mcse, site_coverage = state("site")$coverage,
    site_coverage_mcse = cover_mcse(state_cover("site")),
    sample_bias = state("sample")$bias, sample_mcse = state("sample")$mcse,
    sample_calibration = state("sample")$calibration, sample_calibration_mcse = state("sample")$calibration_mcse,
    sample_coverage = state("sample")$coverage, sample_coverage_mcse = cover_mcse(state_cover("sample")),
    false_presence = kept$false / kept$positive,
    pair_correlation = {
      m <- kept$drawn / kept$drawn[["pairs"]]
      (m[["both"]] - m[["upper"]] * m[["lower"]]) /
        sqrt(m[["upper"]] * (1 - m[["upper"]]) * m[["lower"]] * (1 - m[["lower"]]))
    },
    drawn_pairs = kept$drawn[["pairs"]],
    estimates_meet = all(get("recovery_meets_bar", ns)(s)), states_meet = all(get("recovery_states_meet", ns)(st))
  )
  # How far each number the verdict reads is from its line, in its own Monte Carlo errors. A
  # coverage of an estimate is a share of fits, so its error is a share's.
  line <- shared$bar[["bias"]]
  least <- shared$bar[["coverage"]]
  share_mcse <- function(x) sqrt(x * (1 - x) / shared$reps)
  distances <- c(
    psi_bias = (line - abs(out$psi_bias)) / out$psi_mcse,
    theta_bias = (line - abs(out$theta_bias)) / out$theta_mcse,
    p_bias = (line - abs(out$p_bias)) / out$p_mcse,
    psi_coverage = (out$psi_coverage - least) / share_mcse(out$psi_coverage),
    theta_coverage = (out$theta_coverage - least) / share_mcse(out$theta_coverage),
    p_coverage = (out$p_coverage - least) / share_mcse(out$p_coverage),
    site_bias = (line - abs(out$site_bias)) / out$site_mcse,
    site_calibration = (line - abs(out$site_calibration)) / out$site_calibration_mcse,
    site_coverage = (out$site_coverage - least) / out$site_coverage_mcse,
    sample_bias = (line - abs(out$sample_bias)) / out$sample_mcse,
    sample_calibration = (line - abs(out$sample_calibration)) / out$sample_calibration_mcse,
    sample_coverage = (out$sample_coverage - least) / out$sample_coverage_mcse
  )
  out$margin <- min(distances)
  out$nearest <- names(distances)[which.min(distances)]
  out$meets <- out$estimates_meet && out$states_meet && out$errors == 0
  # what was drawn, class by class: a class no site fell in has a share of 0
  held <- ifelse(kept$samples > 0, kept$holding / pmax(kept$samples, 1), 0)
  out[paste0("held_", classes)] <- as.list(held)
  out[paste0("drawn_", classes)] <- as.list(kept$samples)
  out$carried <- out$held_lower_carried / kind$theta
  out
}

# The share of samples the draw gives DNA at each class of site, for a kind.
shares_expected <- function(carry, theta) {
  c(upper_with = theta, upper_without = 0, lower_own = theta, lower_carried = carry * theta,
    lower_both = 1 - (1 - theta) * (1 - carry * theta), lower_neither = 0)
}

shared <- list(pairs = pairs, replicates = replicates, psi = psi, p = p, reps = reps, seed = seed, bar = bar)
workers <- parallel::makeCluster(min(length(kinds), max(1L, parallel::detectCores() - 2L)))
out <- tryCatch({
  root <- getwd()
  parallel::clusterCall(workers, function(root) {
    setwd(root)
    pkgload::load_all(quiet = TRUE, helpers = FALSE)
    NULL
  }, root)
  do.call(rbind, parallel::parLapply(workers, kinds, run_kind, shared = shared))
}, finally = parallel::stopCluster(workers))

options(width = 200)
print(format(out, digits = 3), row.names = FALSE)
control <- out$correlation == 0 & out$carry == 0
stopifnot(
  nrow(out) == length(kinds), !anyNA(out), all(out$n == reps), all(out$errors == 0), all(is.finite(out$margin)),
  # a kind meets exactly where no number is outside its line: one on its line meets, as the
  # bar reads it, with a margin of 0 (a coverage of 9,000 fits of 10,000 is such a number)
  identical(out$meets, out$margin >= 0),
  !anyDuplicated(out[c("design", "correlation", "carry")]),
  identical(as.vector(table(factor(out$design[control], levels = designs$design))), rep(1L, nrow(designs))),
  # with no carried DNA every site with a positive held the species
  all(out$false_presence[out$carry == 0] == 0)
)
# What was drawn is what each kind names, within six of its Monte Carlo standard errors. The
# correlation of two 0/1 states that each hold with probability one half has a standard error
# of sqrt((1 - rho^2) / pairs). The share of samples holding DNA at each class of site has a
# share's, over the samples of that class; a class with no site, and a share that must be 0,
# are held exactly.
stopifnot(psi == 0.5)
classes <- names(shares_expected(0, 0.5))
drawn_off <- do.call(rbind, lapply(seq_len(nrow(out)), function(i) {
  expected <- shares_expected(out$carry[i], out$theta[i])
  n <- unlist(out[i, paste0("drawn_", classes)])
  got <- unlist(out[i, paste0("held_", classes)])
  allowed <- ifelse(n > 0, pmax(1e-9, 6 * sqrt(expected * (1 - expected) / pmax(n, 1))), 1e-9)
  data.frame(
    design = out$design[i], correlation = out$correlation[i], carry = out$carry[i],
    what = c("correlation", classes),
    drawn = c(out$pair_correlation[i], got),
    named = c(out$correlation[i], ifelse(n > 0, expected, 0)),
    allowed = c(max(1e-9, 6 * sqrt((1 - out$correlation[i]^2) / out$drawn_pairs[i])), allowed)
  )
}))
drawn_off$off <- abs(drawn_off$drawn - drawn_off$named)
if (any(drawn_off$off > drawn_off$allowed)) {
  print(drawn_off[drawn_off$off > drawn_off$allowed, ], row.names = FALSE)
  stop("a kind's surveys were not drawn with the correlation or the shares of samples holding DNA it names")
}
if (!all(out$meets[control])) {
  stop("the control of ", paste(out$design[control][!out$meets[control]], collapse = ", "),
       ", pairs with independent states and no carried DNA, misses what a standard design is held to: ",
       "take that design out and run the script again without it")
}
bundle <- list(
  kinds = out,
  facts = list(
    pairs = pairs, replicates = replicates, psi = psi, p = p, correlations = correlations, carries = carries,
    designs = designs[c("design", "samples", "theta")]
  ),
  rule = rule, bar = bar,
  built = list(commit = commit, date = started, reps = reps, seed = seed, r = R.version.string, machine = machine),
  digest = digest
)
bundle_path <- file.path("inst", "vignette-data", "shared_multiscale.rds")
saveRDS(bundle, bundle_path, version = 2)
cat("\nwrote", bundle_path, "\nfinished", stamp(), "\n")
