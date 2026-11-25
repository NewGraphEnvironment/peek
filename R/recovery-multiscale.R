# The surveys multi-scale occupancy is tested on (peek#11). The numbers and the rule were
# fixed in the plan, at its gate, before any recovery result of this code existed, but for
# one: the floor on site detection, first 0.8, was chosen later by a rule of its own
# (`recovery_floor_choose()`, below; peek#49).
#
# "Standard" is a rule, not a list, read on a survey's mean over its sites and on the
# replicates the protocol planned: at least 35 sites; psi from 0.3 to 0.7; theta from 0.1 to
# 0.9; a probability of at least 0.96 that the samples and replicates taken at a site detect
# the species where it is; a probability of at least 0.8 that a sample's replicates show DNA
# that is in it; and at least half the sites with two or more samples. That describes the
# eDNA surveys peeking fits. A hard case is outside the rule; it is held to what it is
# measured to do.
#
# The rule is `recovery_rule_multiscale`, below; the tests hold every design to it and the
# article prints it.
#
# Each design's numbers are written once, in its `facts`. The simulator, the truth the
# estimates are held against and the description are all built from them.
recovery_rule_multiscale <- c(
  sites = 35, psi_low = 0.3, psi_high = 0.7, theta_low = 0.1, theta_high = 0.9, detected = 0.96,
  sample_detected = 0.8, resampled = 0.5
)

# The floor on site detection, `detected`, is not a number written before any result as the
# rest of the rule is. Surveys measured at the floor first written, 0.8, missed what a standard
# design is held to (peek#49), so the floor is chosen by a rule, written with its grid at
# peek#68's gate before the grid was run: `data-raw/multiscale_samples.R` measures the grid,
# `recovery_floor_choose()` reads it, and tests/testthat/test-recovery-bundle.R holds
# `recovery_rule_multiscale[["detected"]]` to the answer. The answer was 0.96, by the
# fallback: with two samples a site no value of the grid qualifies (at 0.96 a survey of 35
# sites misses on the coverage of the sample state, with theta at 0.86, near its ceiling). On
# the context line, three samples a site, the same rule reads 0.93. research/recovery.md has
# the table.
#
# The grid: each site detection at each number of sites, with `samples` samples at every site
# and theta solved for the detection, the surveys' other values being the samples script's
# (3 replicates, psi 0.5, p 0.6). `context` is a second number of samples a site, measured at
# the same values and read by the same rule beside the first, which sets nothing.
recovery_floor_multiscale <- list(
  detection = c(0.84, 0.87, 0.90, 0.93, 0.96), sites = c(35, 40, 60), samples = 2, margin = 2,
  fallback = 0.96, context = 3
)

# The rule, read on the grid's table: one row for each site detection and number of sites,
# with `meets`, whether that kind of survey meets what a standard design is held to, and
# `margin`, how far the nearest number its verdict reads is from its line, in that number's
# Monte Carlo standard errors.
#
# A cell is inside where it meets with a margin of at least `margin`. The floor is the lowest
# site detection at which every cell at it and at every larger value is inside, at every
# number of sites. Where no value qualifies the floor is `fallback`, and `qualified` is FALSE:
# the owner is told. The answer carries the table with each cell's place.
recovery_floor_choose <- function(table, facts = recovery_floor_multiscale) {
  cols <- c("detection", "sites", "meets", "margin")
  if (!all(cols %in% names(table))) {
    chk::abort_chk("The table must have the columns ", paste(cols, collapse = ", "), ".")
  }
  cells <- table[order(table$detection, table$sites), cols]
  rownames(cells) <- NULL
  grid <- expand.grid(sites = sort(facts$sites), detection = sort(facts$detection))
  if (nrow(cells) != nrow(grid) || !all(cells$detection == grid$detection) || !all(cells$sites == grid$sites)) {
    chk::abort_chk("The table must have one row for each site detection and site count of the grid.")
  }
  if (anyNA(cells$meets) || anyNA(cells$margin)) chk::abort_chk("The table has a verdict or a margin missing.")
  cells$inside <- cells$meets & cells$margin >= facts$margin
  for (floor in sort(facts$detection)) {
    if (all(cells$inside[cells$detection >= floor])) return(list(floor = floor, qualified = TRUE, cells = cells))
  }
  list(floor = facts$fallback, qualified = FALSE, cells = cells)
}

recovery_designs_multiscale <- function() {
  show <- function(x) paste(format(x, trim = TRUE), collapse = ", ")
  pick <- function(est, i = seq_len(nrow(est))) est[i, c("estimate", "lower", "upper")]
  three <- c("psi", "theta", "p")

  # one psi, one theta and one p, each held against the value it was simulated from
  plain <- function(kind, label, sites, samples, replicates, psi, theta, p) {
    facts <- list(sites = sites, samples = samples, replicates = replicates, psi = psi, theta = theta, p = p)
    list(
      kind = kind, facts = facts,
      description = paste0(
        label, ": ", sites, " sites, ", show(samples),
        if (length(samples) > 1) " samples in turn" else if (samples == 1) " sample" else " samples",
        ", ", replicates, " replicates, psi ", show(psi), ", theta ", show(theta), ", p ", show(p)
      ),
      simulate = function() {
        pk_sim_multiscale(sites, rep_len(samples, sites), replicates, psi = psi, theta = theta, p = p)
      },
      fit = function(sim) pk_fit_multiscale(sim, nsim = 0),
      targets = function(fit, sim) {
        cbind(data.frame(parameter = three, truth = c(psi, theta, p)), pick(fit$estimates))
      }
    )
  }

  covs <- list(sites = 60, samples = 6, replicates = 3, missing = 0.1, psi = 0.5, theta_intercept = 0.3,
               theta_slope = 0.8, p = 0.6, x = c(-1, 0, 1))
  stops <- list(sites = 40, samples = 5, replicates = 6, psi = 0.5, theta = 0.6, p = 0.4)

  designs <- list(
    goby_like = plain(
      "standard", "Samples that differ in number", 39, c(1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18, 20, 23), 6,
      0.5, 0.75, 0.75
    ),
    balanced = plain("standard", "A balanced survey", 40, 5, 3, 0.5, 0.6, 0.6),
    theta_covariate = list(
      kind = "standard", facts = covs,
      description = paste0(
        "A covariate on theta: ", covs$sites, " sites, ", covs$samples, " samples, ", covs$replicates,
        " replicates, ", show(covs$missing), " of replicates not run, psi ", show(covs$psi), ", logit theta = ",
        show(covs$theta_intercept), " + ", show(covs$theta_slope), " * x, x standard normal by sample, p ",
        show(covs$p)
      ),
      simulate = function() {
        x <- matrix(stats::rnorm(covs$sites * covs$samples), covs$sites, covs$samples)
        y <- pk_sim_multiscale(
          covs$sites, covs$samples, covs$replicates, psi = covs$psi,
          theta = stats::plogis(covs$theta_intercept + covs$theta_slope * x), p = covs$p, missing = covs$missing
        )
        list(y = y, sample = list(x = x))
      },
      fit = function(sim) pk_fit_multiscale(sim$y, theta = ~x, sample = sim$sample, nsim = 0),
      targets = function(fit, sim) {
        rbind(
          cbind(data.frame(parameter = "psi", truth = covs$psi), pick(fit$estimates, 1)),
          cbind(
            data.frame(
              parameter = paste("theta at x", covs$x),
              truth = stats::plogis(covs$theta_intercept + covs$theta_slope * covs$x)
            ),
            pick(stats::predict(fit, data.frame(x = covs$x), parameter = "theta"))
          ),
          cbind(data.frame(parameter = "p", truth = covs$p), pick(fit$estimates, 3))
        )
      }
    ),
    # outside the rule since its floor on site detection rose to 0.96 (peek#49): 0.84 here
    long_weak = plain("hard", "Many samples, DNA in few", 60, 12, 3, 0.5, 0.15, 0.6),
    stop_after_positive = list(
      kind = "standard", facts = stops,
      description = paste0(
        "Replicates stopped at a sample's first positive: ", stops$sites, " sites, ", stops$samples, " samples, ",
        stops$replicates, " replicates planned, psi ", show(stops$psi), ", theta ", show(stops$theta), ", p ",
        show(stops$p)
      ),
      simulate = function() {
        y <- pk_sim_multiscale(
          stops$sites, stops$samples, stops$replicates, psi = stops$psi, theta = stops$theta, p = stops$p
        )
        list(y = recovery_stop_multiscale(y), planned = !is.na(y))
      },
      fit = function(sim) pk_fit_multiscale(sim$y, nsim = 0),
      targets = function(fit, sim) {
        cbind(data.frame(parameter = three, truth = c(stops$psi, stops$theta, stops$p)), pick(fit$estimates))
      }
    ),
    one_sample = plain("hard", "One sample a site", 40, 1, 6, 0.5, 0.6, 0.6),
    theta_high = plain("hard", "DNA in nearly every sample", 40, 5, 3, 0.5, 0.97, 0.6),
    low_p = plain("hard", "Few replicates, low detection", 40, 5, 3, 0.5, 0.6, 0.15)
  )
  # With one sample a site only the product of psi and theta is estimated, so that design
  # holds the product too. It has no interval of its own.
  apart <- designs$one_sample$targets
  designs$one_sample$targets <- function(fit, sim) {
    f <- designs$one_sample$facts
    rbind(
      apart(fit, sim),
      data.frame(parameter = "psi x theta", truth = f$psi * f$theta, estimate = prod(fit$estimates$estimate[1:2]),
                 lower = NA_real_, upper = NA_real_)
    )
  }
  # every design holds both unseen states (peek#20): each fitted site and each sample taken
  for (k in names(designs)) designs[[k]]$states <- states_multiscale
  designs
}

# A protocol that stops running a sample's replicates at its first positive: the replicates
# after it are not run. What is skipped depends only on what earlier replicates showed, so
# the likelihood of what was run is the model's own.
recovery_stop_multiscale <- function(y) {
  y[multiscale_after_positive(y)] <- NA_integer_
  y
}

# A design's `states`: one row per fitted site and one per sample taken. `truth` is the
# probability of the state given the survey, at the values it was simulated from: the
# formulas of `multiscale_states()`, written again here from the simulator's `psi`, `theta`
# and `p`, so the two are held against each other. `occupied` is the state the simulator
# drew: whether the site held the species, and whether the sample held its DNA. Units are
# matched by the row and column of `y`, as the fit names them.
states_multiscale <- function(fit, sim) {
  y <- if (is.list(sim)) sim$y else sim
  truth <- attr(y, "truth")
  run <- !is.na(y)
  missed <- 1 - truth$p
  missed[!run] <- 1
  # the probability that a sample's replicates are all empty when it holds the DNA
  empty <- apply(missed, c(1, 2), prod)
  positive <- apply(y, c(1, 2), function(v) any(v == 1, na.rm = TRUE))
  taken <- apply(run, c(1, 2), any)
  no_positive <- truth$theta * empty + 1 - truth$theta
  # a sample sure to hold the DNA and sure to show it cannot come back empty: no truth
  in_sample <- ifelse(positive, 1, ifelse(no_positive > 0, truth$theta * empty / no_positive, NA_real_))
  held <- truth$psi * apply(ifelse(positive | !taken, 1, no_positive), 1, prod)
  at_site <- ifelse(held + 1 - truth$psi > 0, held / (held + 1 - truth$psi), NA_real_)
  at_site[rowSums(positive) > 0] <- 1
  s <- fit$states$site
  a <- fit$states$sample
  cell <- cbind(a$site, a$sample)
  rbind(
    data.frame(
      state = "site", detected = s$detected, truth = at_site[s$site], estimate = s$estimate, lower = s$lower,
      upper = s$upper, occupied = truth$z[s$site] == 1L
    ),
    data.frame(
      state = "sample", detected = a$detected, truth = (at_site * in_sample)[cell], estimate = a$estimate,
      lower = a$lower, upper = a$upper, occupied = truth$a[cell] == 1L
    )
  )
}

# The surveys the goodness-of-fit check is measured on, each written once: the logged run and
# the tests both simulate from these. A `theta` with two values puts the sites in two equal
# groups; a `p` with two values gives them to the samples in turn, across sites and samples,
# so a site has samples of both kinds. `stop` runs a sample's replicates only to its first
# positive (peek#21): the model holds there, and the check, which takes the replicates not run
# as fixed in advance, does not apply. `stops` is last, so the scenarios before it draw the
# surveys they always drew.
recovery_gof_multiscale <- function() {
  base <- list(sites = 40, samples = 5, replicates = 6, psi = 0.5, theta = 0.6, p = 0.4, stop = FALSE)
  with <- function(what, ...) utils::modifyList(c(list(what = what), base), list(...))
  list(
    holds = with("model holds"),
    p_differs = with("p differs among samples", p = c(0.9, 0.2)),
    theta_differs = with("theta differs among sites", theta = c(0.9, 0.2)),
    stops = with("model holds, replicates stopped at a sample's first positive", stop = TRUE)
  )
}

recovery_gof_sim_multiscale <- function(scenario) {
  shape <- c(scenario$sites, scenario$samples, scenario$replicates)
  theta <- rep(scenario$theta, each = scenario$sites / length(scenario$theta))
  kind <- (row(matrix(0, shape[1], shape[2])) + col(matrix(0, shape[1], shape[2]))) %% length(scenario$p) + 1
  y <- pk_sim_multiscale(
    shape[1], shape[2], shape[3], psi = scenario$psi, theta = theta, p = array(scenario$p[kind], shape)
  )
  if (scenario$stop) recovery_stop_multiscale(y) else y
}
