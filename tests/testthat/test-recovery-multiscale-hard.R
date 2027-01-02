# Where pk_fit_multiscale() does not recover the truth: the hard designs' live runs, 1,000
# seeded surveys each, and the goodness-of-fit scenarios. The standard designs, the designs' list
# and the rule that makes one standard are in test-recovery-multiscale.R, and the live runner is
# run_multiscale() in helper-recovery.R. The numbers the hard cases assert are from the first run
# of them (2026-11-18; `long_weak`'s from 2026-11-25), each several Monte Carlo standard errors
# inside what is asserted. research/recovery_multiscale.md has the 2,000-replicate run.
#
# These take about five minutes (272 s run one file after another on an M4 Max, 2026-12-25).
# They are skipped on CRAN and run everywhere else, CI included.

test_that("many samples with DNA in few: outside the rule on site detection, and the site state runs a little high", {
  skip_on_cran()
  # A standard design until the rule's floor on site detection rose from 0.8 (peek#49; 0.93 since peek#92):
  # its twelve samples give a site that holds the species a positive 84% of the time. Measured
  # on these 1,000 surveys: psi +0.007 (standard error 0.003), theta +0.001, p -0.001, coverage
  # 0.954 or more, and no fit with a failed check.
  r <- run_multiscale("long_weak")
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
  r <- run_multiscale("one_sample")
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
  r <- run_multiscale("theta_high")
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
  r <- run_multiscale("low_p")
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
