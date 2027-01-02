# Does pk_fit_occupancy() recover the values a survey was simulated from? Each design is run
# live, 1,000 seeded surveys, on every check. The designs and what each must show were fixed in
# peek#3's plan (Phase 3, under planning/archive/) before these results existed.
# research/recovery_occupancy.md has the 2,000-replicate run.
#
# This file has the designs' list, the rule and states tests and the standard designs' live
# runs; test-recovery-occupancy-hard.R has the hard designs and the goodness-of-fit runs, apart
# so that parallel test processes can take one each (peek#151). The live runner is
# run_occupancy() in helper-recovery.R.
#
# These take about two minutes (131 s run one file after another on an M4 Max, 2026-12-25).
# They are skipped on CRAN and run everywhere else, CI included.
standard <- c("camera_weeks", "pcr_visits", "drops", "long_weak", "covariates", "falling_p_by_pass")
hard <- c("low_p", "small", "rare", "closure", "falling_p", "split")

test_that("the designs are the ones the plan fixed, each marked standard or hard", {
  d <- peek:::recovery_designs("occupancy")
  expect_setequal(names(d), c(standard, hard))
  kind <- vapply(d, function(x) x$kind, "")
  expect_identical(sort(names(kind)[kind == "standard"]), sort(standard))
  expect_identical(sort(names(kind)[kind == "hard"]), sort(hard))
})

# "Standard" is a rule about the survey (peek:::recovery_rule_occupancy): enough sites, psi
# inside a range, and a high enough probability that the visits made detect the species at a
# site that holds it. Measured here on a survey drawn from each design, from the truth the
# simulator attaches.
meets_rule <- function(design) {
  rule <- peek:::recovery_rule_occupancy
  set.seed(1)
  sim <- peek:::recovery_designs("occupancy")[[design]]$simulate()
  y <- if (is.list(sim)) sim$y else sim
  truth <- attr(y, "truth")
  miss <- 1 - truth$p
  miss[is.na(y)] <- 1
  detect_once <- 1 - apply(miss, 1, prod)
  c(
    sites = nrow(y) >= rule[["sites"]],
    psi = mean(truth$psi) >= rule[["psi_low"]] && mean(truth$psi) <= rule[["psi_high"]],
    detected = mean(detect_once) >= rule[["detected"]]
  )
}

test_that("every standard design meets the rule, and every hard one breaks it or an assumption", {
  skip_if_not_installed("unmarked")
  expect_identical(peek:::recovery_rule_occupancy, c(sites = 60, psi_low = 0.3, psi_high = 0.7, detected = 0.8))
  for (design in standard) {
    expect_identical(unname(meets_rule(design)), c(TRUE, TRUE, TRUE), info = design)
  }
  # these three meet the rule and break an assumption instead: closure, one p for every visit,
  # and occupancy that changes smoothly with a covariate
  breaks_assumption <- c("closure", "falling_p", "split")
  for (design in setdiff(hard, breaks_assumption)) {
    expect_false(all(meets_rule(design)), info = design)
  }
  for (design in breaks_assumption) {
    expect_true(all(meets_rule(design)), info = design)
  }
  d <- peek:::recovery_designs("occupancy")
  set.seed(1)
  expect_gt(attr(d$closure$simulate(), "truth")$turnover, 0)
  p_by_visit <- attr(d$falling_p$simulate(), "truth")$p[1, ]
  expect_gt(length(unique(p_by_visit)), 1)
  expect_identical(nrow(d$falling_p$fit(d$falling_p$simulate())$coefficients), 2L)
  split <- d$split$simulate()
  psi <- attr(split$y, "truth")$psi
  expect_true(all(psi %in% c(0, 1)))
  expect_identical(psi, as.numeric(split$site$elev > 0))
})

test_that("a design's states give each fitted site its own truth and its own state, by the row of y", {
  skip_if_not_installed("unmarked")
  states <- peek:::recovery_designs("occupancy")$camera_weeks$states
  set.seed(71)
  y <- pk_sim_occupancy(60, 4, psi = c(rep(0.2, 30), rep(0.8, 30)), p = 0.3)
  # drop a visit at some sites, and every visit at two of them: those two are in no fit
  y[5:10, 4] <- NA
  y[c(3, 40), ] <- NA
  truth <- attr(y, "truth")
  fit <- suppressWarnings(pk_fit_occupancy(y, nsim = 0))
  s <- states(fit, y)
  expect_named(s, c("state", "detected", "truth", "estimate", "lower", "upper", "occupied"))
  kept <- setdiff(1:60, c(3, 40))
  expect_identical(nrow(s), 58L)
  expect_identical(s$estimate, fit$states$site$estimate)
  expect_identical(s$occupied, (truth$z[, 1] == 1L)[kept])
  # the formula at the simulated values, over the visits each site was given
  visits <- rowSums(!is.na(y))[kept]
  psi <- truth$psi[kept]
  by_hand <- psi * 0.7^visits / (psi * 0.7^visits + 1 - psi)
  expect_equal(s$truth[!s$detected], by_hand[!s$detected], tolerance = 1e-12)
  expect_true(all(s$truth[s$detected] == 1))
  expect_true(all(s$occupied[s$detected]))
  # the two halves of the survey and the sites with three visits all differ
  expect_gt(length(unique(round(s$truth[!s$detected], 10))), 2)
  # a list with the history in `y`, as the designs with covariates return, is read the same
  expect_identical(states(fit, list(y = y)), s)
  # where closure is broken, a site's state is whether it was ever used
  ever <- peek:::recovery_designs("occupancy")$closure$states
  y2 <- y
  truth2 <- truth
  truth2$z[1, ] <- c(0L, 1L, 0L, 0L)
  attr(y2, "truth") <- truth2
  expect_identical(ever(fit, y2)$occupied[1], TRUE)
  expect_identical(states(fit, y2)$occupied[1], FALSE)
})

for (design in standard) {
  test_that(paste0("occupancy meets the bar on a standard design: ", design), {
    skip_on_cran()
    skip_if_not_installed("unmarked")
    r <- run_occupancy(design)
    s <- r$summary
    expect_identical(r$errors, 0L)
    expect_identical(s$n, rep(1000L, nrow(s)))
    # the bar: mean estimate within 0.02 of the truth, 95% interval covering it in 90% of fits
    expect_true(all(abs(s$bias) <= 0.02), info = paste(s$parameter, round(s$bias, 4), collapse = "; "))
    expect_true(all(s$coverage >= 0.90), info = paste(s$parameter, round(s$coverage, 3), collapse = "; "))
    expect_identical(peek:::recovery_meets_bar(s), rep(TRUE, nrow(s)))
    # and the checks do not cry wolf where the model holds
    expect_lte(flag_share(r, "any"), 0.05)
    # goodness of fit is not run on these fits (nsim = 0): it is logged as not run, not as a
    # check that ran and never failed, and every other check ran on every fit
    gof <- r$flags[r$flags$check == "gof", ]
    expect_true(is.na(gof$share))
    expect_identical(gof$ran, 0L)
    expect_identical(unique(r$flags$ran[r$flags$check != "gof"]), 1000L)
    # the state of a site with no detection (peek#20), held to the rule fixed in its plan: the
    # probability within 0.02 of what it should be, its interval covering that in 90% of a
    # survey's sites, and within 0.02 of the share the simulator had occupied
    st <- r$states
    expect_identical(st$state, "site")
    # every survey had a site with no detection, so none is left out
    expect_identical(st$n, 1000L)
    shown <- paste(design, round(st$bias, 4), round(st$coverage, 3), round(st$calibration, 4))
    expect_lte(abs(st$bias), 0.02, label = shown)
    expect_gte(st$coverage, 0.90, label = shown)
    expect_lte(abs(st$calibration), 0.02, label = shown)
    expect_true(peek:::recovery_states_meet(st))
    # and almost no site loses its interval where the model holds
    expect_lte(st$blank, 0.01)
  })
}
