# Does pk_fit_multiscale() recover the values a survey was simulated from? Each design is run
# live, 1,000 seeded surveys, on every check. The designs, the rule that makes one standard
# and what each must show were fixed in peek#11's plan (under planning/archive/) before these
# results existed, but for the parts of the rule chosen later, each on a grid measured by a rule
# written before that grid was run: its floor on site detection, first 0.8 (peek#49, peek#68,
# peek#92), the samples a site and the share of sites that must have them (peek#88), and its
# range of occupancy, first 0.3 to 0.7 (peek#86); tests/testthat/test-recovery-multiscale-designs.R
# has those rules' tests (which number of samples the floor is read on was chosen after both
# had been seen). The floor put one design, `long_weak`, outside the rule. The numbers
# the hard cases assert are from the first run of them (2026-11-18; `long_weak`'s from
# 2026-11-25), each several Monte Carlo standard errors inside what is asserted.
# research/recovery.md has the 2,000-replicate run.
#
# These take about five minutes. They are skipped on CRAN and run everywhere else, CI
# included.
run_design <- function(design) {
  peek:::recovery_run("multiscale", design, reps = 1000, seed = 20261115)
}
flag_share <- function(run, check) {
  out <- run$flags$share[run$flags$check == check]
  if (length(out)) out else 0
}
standard <- c("goby_like", "balanced", "theta_covariate", "stop_after_positive")
hard <- c("long_weak", "one_sample", "theta_high", "low_p")

test_that("the designs are the ones the plan fixed, each marked standard or hard", {
  d <- peek:::recovery_designs("multiscale")
  expect_setequal(names(d), c(standard, hard))
  # which is standard and which hard is the rule's verdict on each, read in the next test:
  # `long_weak` was standard until the rule's floor on site detection rose (peek#49)
  kind <- vapply(d, function(x) x$kind, "")
  expect_identical(sort(names(kind)[kind == "standard"]), sort(standard))
  expect_identical(sort(names(kind)[kind == "hard"]), sort(hard))
  # the numbers of each, as the plan wrote them
  facts <- lapply(d, function(x) x$facts)
  as_planned <- function(sites, samples, replicates, psi, theta, p) {
    list(sites = sites, samples = samples, replicates = replicates, psi = psi, theta = theta, p = p)
  }
  expect_identical(facts$goby_like, as_planned(39, c(1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18, 20, 23), 6, 0.5, 0.75, 0.75))
  expect_identical(facts$balanced, as_planned(40, 5, 3, 0.5, 0.6, 0.6))
  expect_identical(facts$long_weak, as_planned(60, 12, 3, 0.5, 0.15, 0.6))
  expect_identical(facts$stop_after_positive, as_planned(40, 5, 6, 0.5, 0.6, 0.4))
  expect_identical(facts$one_sample, as_planned(40, 1, 6, 0.5, 0.6, 0.6))
  expect_identical(facts$theta_high, as_planned(40, 5, 3, 0.5, 0.97, 0.6))
  expect_identical(facts$low_p, as_planned(40, 5, 3, 0.5, 0.6, 0.15))
  expect_identical(
    facts$theta_covariate,
    list(sites = 60, samples = 6, replicates = 3, missing = 0.1, psi = 0.5, theta_intercept = 0.3,
         theta_slope = 0.8, p = 0.6, x = c(-1, 0, 1))
  )
  # a design's facts are plain numbers, so a bundle read back from disk holds the same ones
  expect_false(any(vapply(unlist(facts, recursive = FALSE), is.function, logical(1))))
})

# "Standard" is a rule about the survey (peek:::recovery_rule_multiscale), measured here on a
# survey drawn from each design, from the truth the simulator attaches and the replicates the
# protocol planned: one that stops at a sample's first positive is read before it stops.
meets_rule <- function(design) {
  rule <- peek:::recovery_rule_multiscale
  set.seed(1)
  sim <- peek:::recovery_designs("multiscale")[[design]]$simulate()
  y <- if (is.list(sim)) sim$y else sim
  truth <- attr(y, "truth")
  planned <- if (is.list(sim) && !is.null(sim$planned)) sim$planned else !is.na(y)
  taken <- apply(planned, c(1, 2), any)
  missed <- 1 - truth$p
  missed[!planned] <- 1
  # the probability that a sample's replicates show DNA that is in it
  shows <- 1 - apply(missed, c(1, 2), prod)
  # and that a site's samples detect the species where it is
  detect_once <- 1 - apply(ifelse(taken, 1 - truth$theta * shows, 1), 1, prod)
  theta <- mean(truth$theta[taken])
  c(
    sites = dim(y)[1] >= rule[["sites"]],
    psi = mean(truth$psi) >= rule[["psi_low"]] && mean(truth$psi) <= rule[["psi_high"]],
    theta = theta >= rule[["theta_low"]] && theta <= rule[["theta_high"]],
    detected = mean(detect_once) >= rule[["detected"]],
    sample_detected = mean(shows[taken]) >= rule[["sample_detected"]],
    resampled = mean(rowSums(taken) >= rule[["samples"]]) >= rule[["resampled"]]
  )
}

test_that("every standard design meets the rule, and every hard one breaks it", {
  expect_identical(
    peek:::recovery_rule_multiscale,
    c(sites = 35, psi_low = 0.3, psi_high = 0.5, theta_low = 0.1, theta_high = 0.9, detected = 0.93,
      sample_detected = 0.8, samples = 3, resampled = 0.5)
  )
  for (design in standard) {
    expect_identical(unname(meets_rule(design)), rep(TRUE, 6), info = design)
  }
  breaks <- lapply(stats::setNames(hard, hard), function(design) names(which(!meets_rule(design))))
  # many samples with DNA in few of them, which together give a site a positive 84% of the
  # time, under the floor of 93% the rule has had since peek#92 (96% from peek#49); one sample a site; DNA in
  # nearly every sample; replicates that seldom show the DNA
  expect_identical(breaks$long_weak, "detected")
  expect_identical(breaks$one_sample, c("detected", "resampled"))
  expect_identical(breaks$theta_high, "theta")
  expect_identical(breaks$low_p, c("detected", "sample_detected"))
  # the protocol that stops is read on what it planned, and stops where it says
  d <- peek:::recovery_designs("multiscale")$stop_after_positive
  set.seed(1)
  sim <- d$simulate()
  expect_true(all(sim$planned))
  after <- apply(sim$y, c(1, 2), function(v) {
    first <- match(1L, v)
    is.na(first) && !anyNA(v) || !is.na(first) && all(is.na(v[-seq_len(first)])) && !anyNA(v[seq_len(first)])
  })
  expect_true(all(after))
  expect_gt(sum(is.na(sim$y)), 100)
})

test_that("a design's states give each site and each sample its own truth and state, by the row and column of y", {
  states <- peek:::recovery_designs("multiscale")$balanced$states
  set.seed(71)
  y <- pk_sim_multiscale(40, 4, 3, psi = c(rep(0.2, 20), rep(0.8, 20)), theta = 0.5, p = 0.4, missing = 0.1)
  # drop a sample at some sites, and every sample at two of them: those two are in no fit
  y[5:10, 4, ] <- NA
  y[c(3, 30), , ] <- NA
  truth <- attr(y, "truth")
  fit <- suppressWarnings(pk_fit_multiscale(y, nsim = 0))
  s <- states(fit, y)
  expect_named(s, c("state", "detected", "truth", "estimate", "lower", "upper", "occupied"))
  kept <- setdiff(1:40, c(3, 30))
  site <- s[s$state == "site", ]
  sample <- s[s$state == "sample", ]
  expect_identical(nrow(site), 38L)
  expect_identical(nrow(sample), nrow(fit$states$sample))
  expect_identical(site$estimate, fit$states$site$estimate)
  expect_identical(sample$estimate, fit$states$sample$estimate)
  expect_identical(site$occupied, (truth$z == 1L)[kept])
  at <- cbind(fit$states$sample$site, fit$states$sample$sample)
  expect_identical(sample$occupied, truth$a[at] == 1L)
  # the formulas at the simulated values, one site and one sample at a time
  for (i in kept) {
    empty <- 1
    for (t in 1:4) {
      run <- !is.na(y[i, t, ])
      if (!any(run)) next
      row <- which(at[, 1] == i & at[, 2] == t)
      if (any(y[i, t, run] == 1)) {
        expect_identical(sample$truth[row], 1)
        expect_true(sample$occupied[row])
        next
      }
      q <- 0.6^sum(run)
      empty <- empty * (0.5 * q + 0.5)
      given_site <- 0.5 * q / (0.5 * q + 0.5)
      if (any(y[i, , ] == 1, na.rm = TRUE)) expect_equal(sample$truth[row], given_site, tolerance = 1e-12)
    }
    if (!any(y[i, , ] == 1, na.rm = TRUE)) {
      at_site <- truth$psi[i] * empty / (truth$psi[i] * empty + 1 - truth$psi[i])
      expect_equal(site$truth[site$detected == FALSE & fit$states$site$site == i], at_site, tolerance = 1e-12)
      rows <- which(at[, 1] == i)
      runs <- vapply(rows, function(r) sum(!is.na(y[i, at[r, 2], ])), numeric(1))
      expect_equal(sample$truth[rows], at_site * 0.5 * 0.6^runs / (0.5 * 0.6^runs + 0.5), tolerance = 1e-12)
    } else {
      expect_identical(site$truth[fit$states$site$site == i], 1)
    }
  }
  # a list with the survey in `y`, as the designs with covariates return, is read the same
  expect_identical(states(fit, list(y = y)), s)
})

for (design in standard) {
  test_that(paste0("multi-scale occupancy meets the bar on a standard design: ", design), {
    skip_on_cran()
    r <- run_design(design)
    s <- r$summary
    expect_identical(r$errors, 0L)
    expect_identical(s$n, rep(1000L, nrow(s)))
    # the bar: mean estimate within 0.02 of the truth, 95% interval covering it in 90% of fits
    expect_true(all(abs(s$bias) <= 0.02), info = paste(s$parameter, round(s$bias, 4), collapse = "; "))
    expect_true(all(s$coverage >= 0.90), info = paste(s$parameter, round(s$coverage, 3), collapse = "; "))
    expect_identical(peek:::recovery_meets_bar(s), rep(TRUE, nrow(s)))
    # and the checks do not cry wolf where the model holds
    expect_lte(flag_share(r, "any"), 0.05)
    # goodness of fit is not run on these fits (nsim = 0): it is logged as not run, and every
    # other check ran on every fit
    gof <- r$flags[r$flags$check == "gof", ]
    expect_true(is.na(gof$share))
    expect_identical(gof$ran, 0L)
    expect_identical(unique(r$flags$ran[r$flags$check != "gof"]), 1000L)
    # both unseen states, held to the rule peek#20 fixed: the probability within 0.02 of what
    # it should be, its interval covering that in 90% of a survey's units, and within 0.02 of
    # the share the simulator had in the state
    st <- r$states
    expect_identical(st$state, c("site", "sample"))
    # every survey had a site with no positive and a sample with none, so none is left out
    expect_identical(st$n, c(1000L, 1000L))
    shown <- paste(
      design, st$state, round(st$bias, 4), round(st$coverage, 3), round(st$calibration, 4), collapse = "; "
    )
    expect_true(all(abs(st$bias) <= 0.02), info = shown)
    expect_true(all(st$coverage >= 0.90), info = shown)
    expect_true(all(abs(st$calibration) <= 0.02), info = shown)
    expect_identical(peek:::recovery_states_meet(st), c(TRUE, TRUE))
    # and almost no unit loses its interval where the model holds
    expect_true(all(st$blank <= 0.01))
  })
}

test_that("many samples with DNA in few: outside the rule on site detection, and the site state runs a little high", {
  skip_on_cran()
  # A standard design until the rule's floor on site detection rose from 0.8 (peek#49; 0.93 since peek#92):
  # its twelve samples give a site that holds the species a positive 84% of the time. Measured
  # on these 1,000 surveys: psi +0.007 (standard error 0.003), theta +0.001, p -0.001, coverage
  # 0.954 or more, and no fit with a failed check.
  r <- run_design("long_weak")
  expect_identical(r$errors, 0L)
  s <- r$summary
  expect_identical(peek:::recovery_meets_bar(s), rep(TRUE, 3))
  expect_lt(abs(s$bias[s$parameter == "psi"]), 0.015)
  expect_lte(flag_share(r, "any"), 0.01)
  # The site state is what sits near its line: a site with no positive is given 0.155 where the
  # true values give 0.140, +0.015 (standard error 0.002) against the rule's 0.02, and holds
  # the species 0.016 less often than it is given. Asserted as running high, and under 0.03.
  site <- r$states[r$states$state == "site", ]
  expect_gt(site$bias, 0.005)
  expect_lt(site$bias, 0.03)
  expect_gt(site$calibration, 0.005)
  expect_lt(site$calibration, 0.03)
  expect_gte(site$coverage, 0.93)
  # and the sample state is sound: +0.0004, coverage 0.959
  sample <- r$states[r$states$state == "sample", ]
  expect_true(peek:::recovery_states_meet(sample))
  expect_identical(r$states$blank, c(0, 0))
})

test_that("one sample a site: only the product of psi and theta is estimated, and the fit says so", {
  skip_on_cran()
  r <- run_design("one_sample")
  expect_identical(r$errors, 0L)
  # the sample check fails in every fit, whatever the estimates are
  expect_identical(flag_share(r, "sites_resampled"), 1)
  expect_identical(flag_share(r, "any"), 1)
  # and the fit itself shows it: the likelihood is flat along psi * theta, measured 0.996 of
  # fits failing the Hessian check and 0.850 with a standard error that could not be computed
  expect_gte(flag_share(r, "hessian"), 0.95)
  expect_gte(flag_share(r, "standard_errors"), 0.7)
  s <- r$summary
  row <- function(k) s[s$parameter == k, ]
  # the product is recovered, measured +0.000 (standard error 0.002); the start of zeros treats
  # psi and theta alike and ends with the two equal, and a tie with the other start keeps it,
  # so neither is its own truth: +0.044, -0.056
  expect_lt(abs(row("psi x theta")$bias), 0.01)
  expect_gt(row("psi")$bias, 0.03)
  expect_lt(row("theta")$bias, -0.04)
  expect_equal(row("psi")$mean, row("theta")$mean, tolerance = 1e-3)
  expect_lt(row("psi")$coverage, 0.3)
  # p is told apart by the replicates, and is sound
  expect_true(peek:::recovery_meets_bar(row("p")))
  # a site with no positive has no interval in the fits with no covariance
  site <- r$states[r$states$state == "site", ]
  expect_gte(site$blank, 0.7)
  expect_false(peek:::recovery_states_meet(site))
})

test_that("DNA in nearly every sample: theta is at a boundary in a third of fits, which then report no interval", {
  skip_on_cran()
  r <- run_design("theta_high")
  theta <- r$summary[r$summary$parameter == "theta", ]
  # measured: 0.326 of fits with theta flagged at the boundary, and no other parameter flagged
  expect_gte(flag_share(r, "boundary: theta"), 0.25)
  expect_lte(flag_share(r, "boundary: theta"), 0.4)
  expect_identical(flag_share(r, "boundary: psi"), 0)
  expect_identical(flag_share(r, "boundary: p"), 0)
  # a fit at the boundary has no interval, so it is a miss: coverage 0.605 over all fits and
  # 0.898 among the rest, with a bias of -0.002 and -0.016
  expect_lt(theta$coverage, 0.75)
  expect_lt(abs((1 - theta$coverage) - flag_share(r, "boundary: theta")), 0.1)
  expect_gt(theta$coverage_rest, 0.85)
  expect_lt(abs(theta$bias), 0.01)
  expect_lt(theta$bias_rest, 0)
  # psi and p are sound: measured +0.001 and +0.000, coverage 0.962 and 0.955
  rest <- r$summary[r$summary$parameter != "theta", ]
  expect_identical(peek:::recovery_meets_bar(rest), c(TRUE, TRUE))
  # every state that is estimated loses its interval in the fits flagged, and in no others
  expect_lt(max(abs(r$states$blank - flag_share(r, "boundary: theta"))), 0.02)
  expect_identical(peek:::recovery_states_meet(r$states), c(FALSE, FALSE))
})

test_that("few replicates with low detection: psi and the states run high, and theta is often at a boundary", {
  skip_on_cran()
  r <- run_design("low_p")
  s <- r$summary
  psi <- s[s$parameter == "psi", ]
  theta <- s[s$parameter == "theta", ]
  # measured: psi +0.038 (standard error 0.005) over all fits and +0.035 among the rest
  expect_gt(psi$bias, 0.02)
  expect_gt(psi$bias_rest, 0.015)
  expect_false(peek:::recovery_meets_bar(psi))
  # theta: +0.055 over all fits and -0.028 among the rest, with 0.202 of fits at its boundary
  expect_gte(flag_share(r, "boundary: theta"), 0.15)
  expect_gt(theta$bias, 0.03)
  expect_lt(theta$bias_rest, 0)
  expect_lt(theta$coverage, 0.85)
  # both states are given too high a probability: +0.066 and +0.047, and the simulator's
  # states say the same
  expect_true(all(r$states$bias > 0.02))
  expect_true(all(r$states$calibration > 0.02))
  expect_identical(peek:::recovery_states_meet(r$states), c(FALSE, FALSE))
  expect_true(all(r$states$blank >= 0.15))
})

test_that("goodness of fit sees replicates too alike, not theta that differs, and is not run where they stop", {
  skip_on_cran()
  # the scenarios are the package's, the ones the logged run measures at full size
  scenarios <- peek:::recovery_gof_multiscale()
  expect_named(scenarios, c("holds", "p_differs", "theta_differs", "stops"))
  expect_false(any(vapply(unlist(scenarios, recursive = FALSE), is.function, logical(1))))
  rejected <- function(scenario) {
    set.seed(61)
    sum(vapply(1:40, function(i) {
      d <- pk_fit_multiscale(peek:::recovery_gof_sim_multiscale(scenario), nsim = 39)$diagnostics
      d$value[d$check == "gof"] < 0.05
    }, logical(1)))
  }
  # measured, of 40 surveys each: 0 where the model holds, 40 where p differs among samples,
  # and 2 where theta differs among sites
  expect_lte(rejected(scenarios$holds), 5)
  expect_gte(rejected(scenarios$p_differs), 30)
  # theta that differs among sites is not seen: with equal samples and replicates the fitted
  # number of samples with a positive is the observed number, whatever theta does
  expect_lte(rejected(scenarios$theta_differs), 8)
  # Under a stopping rule a simulated survey keeps the data's replicates not run and not the
  # rule that left them out, so the check would reject a sound survey: 40 of 40 before it said
  # so (peek#21). It is not run on any, and the row says why.
  set.seed(61)
  rows <- lapply(1:40, function(i) {
    d <- pk_fit_multiscale(peek:::recovery_gof_sim_multiscale(scenarios$stops), nsim = 39)$diagnostics
    d[d$check == "gof", ]
  })
  expect_true(all(vapply(rows, function(d) is.na(d$value) && is.na(d$pass), logical(1))))
  notes <- vapply(rows, `[[`, "", "note")
  expect_true(all(grepl("^not run: no sample had a replicate run after its first positive", notes)))
})

test_that("replicates stopped after a batch with a positive are not read as a stopping rule, and the check fails", {
  skip_on_cran()
  # What the skip does not read (peek#38): a laboratory that runs three replicates and runs
  # three more only where none of the first was positive. Which replicates are not run depends
  # on what was seen, as under a rule that stops at the first positive, but a positive sample
  # has replicates run after its first positive, so the pattern does not show. The check is
  # run, and rejects surveys the model was drawn from.
  holds <- peek:::recovery_gof_multiscale()$holds
  expect_identical(holds$replicates, 6)
  set.seed(61)
  out <- vapply(1:20, function(i) {
    y <- peek:::recovery_gof_sim_multiscale(holds)
    found <- apply(y[, , 1:3], c(1, 2), sum) > 0
    y[, , 4:6][rep(found, 3)] <- NA_integer_
    d <- pk_fit_multiscale(y, nsim = 39)$diagnostics
    c(stopped = peek:::multiscale_stopped(y), rejected = d$value[d$check == "gof"] < 0.05)
  }, numeric(2))
  expect_false(anyNA(out))
  expect_identical(sum(out["stopped", ]), 0)
  # measured: 20 of 20
  expect_gte(sum(out["rejected", ]), 16)
})

test_that("only the design and the scenario that stop at a positive show the pattern of a stopping rule", {
  # the check is not run where the pattern shows (peek#21), so a design or a scenario with no
  # such rule must not show it: its check would be lost
  stopped <- function(simulate, ...) {
    vapply(1:50, function(i) {
      sim <- simulate(...)
      peek:::multiscale_stopped(if (is.array(sim)) sim else sim$y)
    }, logical(1))
  }
  designs <- peek:::recovery_designs("multiscale")
  set.seed(63)
  for (k in names(designs)) {
    shown <- stopped(designs[[k]]$simulate)
    if (k == "stop_after_positive") expect_true(all(shown), info = k) else expect_false(any(shown), info = k)
  }
  scenarios <- peek:::recovery_gof_multiscale()
  for (k in names(scenarios)) {
    shown <- stopped(peek:::recovery_gof_sim_multiscale, scenarios[[k]])
    if (scenarios[[k]]$stop) expect_true(all(shown), info = k) else expect_false(any(shown), info = k)
  }
  expect_identical(names(scenarios)[vapply(scenarios, function(s) s$stop, logical(1))], "stops")
})

test_that("a scenario's survey is the one its numbers describe", {
  scenarios <- peek:::recovery_gof_multiscale()
  set.seed(62)
  y <- peek:::recovery_gof_sim_multiscale(scenarios$p_differs)
  truth <- attr(y, "truth")
  expect_identical(dim(y), c(40L, 5L, 6L))
  # the two values of p in turn across sites and samples, so half the samples have each
  expect_identical(as.vector(table(truth$p[, , 1])), c(100L, 100L))
  expect_identical(sort(unique(as.vector(truth$p))), c(0.2, 0.9))
  expect_identical(length(unique(truth$p[1, , 1])), 2L)
  expect_true(all(apply(truth$p, c(1, 2), function(v) length(unique(v)) == 1)))
  truth <- attr(peek:::recovery_gof_sim_multiscale(scenarios$theta_differs), "truth")
  expect_identical(truth$theta[, 1], rep(c(0.9, 0.2), each = 20))
  expect_identical(unique(as.vector(truth$p)), 0.4)
  expect_false(anyNA(peek:::recovery_gof_sim_multiscale(scenarios$holds)))
  stopped <- peek:::recovery_gof_sim_multiscale(scenarios$stops)
  expect_true(anyNA(stopped))
  expect_true(all(apply(stopped, c(1, 2), sum, na.rm = TRUE) <= 1))
})
