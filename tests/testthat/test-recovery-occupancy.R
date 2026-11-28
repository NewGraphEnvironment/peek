# Does pk_fit_occupancy() recover the values a survey was simulated from? Each design is run
# live, 1,000 seeded surveys, on every check. The designs and what each must show were fixed in
# peek#3's plan (Phase 3, under planning/archive/) before these results existed; the numbers the
# hard cases assert are from the first run of them (2026-11-15), each several Monte Carlo
# standard errors inside what is asserted. research/recovery.md has the 2,000-replicate run.
#
# These take about three minutes. They are skipped on CRAN and run everywhere else, CI
# included.
run_design <- function(design) {
  peek:::recovery_run("occupancy", design, reps = 1000, seed = 20261115)
}
flag_share <- function(run, check) {
  out <- run$flags$share[run$flags$check == check]
  if (length(out)) out else 0
}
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

test_that("low detection and few visits: the boundary is flagged, and the two biases have opposite signs", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  r <- run_design("low_p")
  psi <- r$summary[r$summary$parameter == "psi", ]
  # measured: 28.5% of fits on the boundary, bias +0.125 over all fits and -0.026 among the rest
  expect_gte(flag_share(r, "boundary: psi"), 0.2)
  expect_gt(psi$bias, 0.05)
  expect_lt(psi$bias_rest, 0)
  expect_false(peek:::recovery_meets_bar(psi))
  expect_lt(psi$n_rest, 850)
  # a fit at the boundary has no interval, so it is a miss: measured 0.631 over all fits and
  # 0.882 among the rest (it was 0.9165 while an interval from nearly 0 to 1 was a hit)
  expect_lt(psi$coverage, 0.8)
  expect_gt(psi$coverage_rest, 0.8)
  expect_lt(abs((1 - psi$coverage) - flag_share(r, "boundary: psi")), 0.15)
  # a site with no detection is given too high a probability, measured +0.147 (standard error
  # 0.011) against 0.42, and the simulator's states say the same: +0.148. The sites of a fit at
  # the boundary have no interval, 0.285 of them, which is the share of fits flagged
  st <- r$states
  expect_gt(st$bias, 0.08)
  expect_gt(st$calibration, 0.08)
  expect_false(peek:::recovery_states_meet(st))
  expect_gte(st$blank, 0.2)
  expect_lt(abs(st$blank - flag_share(r, "boundary: psi")), 0.02)
  expect_lt(st$coverage, 0.8)
})

test_that("a small survey is biased high, and no check says so", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  r <- run_design("small")
  psi <- r$summary[r$summary$parameter == "psi", ]
  # measured: bias +0.043, 1.9% of fits flagged
  expect_gt(psi$bias, 0.02)
  expect_false(peek:::recovery_meets_bar(psi))
  expect_lt(flag_share(r, "any"), 0.1)
  # so is the probability at a site with no detection: measured +0.079 (standard error 0.007)
  expect_gt(r$states$bias, 0.04)
  expect_gt(r$states$calibration, 0.04)
  expect_false(peek:::recovery_states_meet(r$states))
})

test_that("a rare species is biased high, and no check says so", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  r <- run_design("rare")
  psi <- r$summary[r$summary$parameter == "psi", ]
  # measured: bias +0.027 with a Monte Carlo standard error of 0.004, 1.4% of fits flagged
  expect_gt(psi$bias, 0.01)
  expect_lt(flag_share(r, "any"), 0.1)
  # the probability at a site with no detection, 0.037 in truth: measured +0.029 (0.004)
  expect_gt(r$states$bias, 0.01)
  expect_gt(r$states$calibration, 0.01)
  expect_false(peek:::recovery_states_meet(r$states))
})

test_that("with closure broken, psi is neither occupancy at a visit nor the share of sites ever used", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  r <- run_design("closure")
  s <- r$summary
  at_visit <- s[s$parameter == "psi, against occupancy at a visit", ]
  ever <- s[s$parameter == "psi, against sites ever used", ]
  # measured: +0.274 against occupancy at a visit, with the interval covering it in 5% of fits
  expect_gt(at_visit$bias, 0.2)
  expect_lt(at_visit$coverage, 0.2)
  # measured: -0.067 against the share of sites ever used
  expect_lt(ever$bias, -0.03)
  expect_gt(ever$bias, -0.15)
  # and most fits come back with every check passed (measured: 11% flagged)
  expect_lt(flag_share(r, "any"), 0.3)
  # a site with no detection: the formula at the simulated psi and p, which is the truth of a
  # model that does not hold here, says 0.054, and the fit says 0.41 (measured +0.352, covered
  # in none of 1,000 surveys). Against whether the site was ever used, the state the simulator
  # can give, it is too low: 0.57 of those sites were used at some visit, measured -0.167
  # (standard error 0.008). Neither reading makes the number a statement about the site
  st <- r$states
  expect_gt(st$bias, 0.25)
  expect_lt(st$coverage, 0.05)
  expect_lt(st$calibration, -0.1)
  expect_gt(st$calibration, -0.25)
})

test_that("detection that falls by pass biases psi high when one p is fitted", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  # the same surveys fitted with a p for each pass are a standard design, held to the bar above
  r <- run_design("falling_p")
  one_p <- r$summary
  # measured: +0.058
  expect_gt(one_p$bias, 0.03)
  expect_false(peek:::recovery_meets_bar(one_p))
  # and gives a site with no detection too high a probability: measured +0.139 (standard error
  # 0.004) against 0.31, and +0.139 against the simulator's states; the interval is wide enough
  # to cover in 0.994 of a survey's sites all the same
  st <- r$states
  expect_gt(st$bias, 0.1)
  expect_gt(st$calibration, 0.1)
  expect_false(peek:::recovery_states_meet(st))
})

test_that("a covariate that splits the sites: the fitted values flag it where the headline row often does not", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  r <- run_design("split")
  expect_identical(r$errors, 0L)
  # measured (2026-11-16): the fitted-value row flagged 1.000 of fits and the headline row 0.649;
  # since the fit searches the design's form to a tighter tolerance (#85), which climbs farther
  # along the split before it stops, the headline row flags 0.766 of 2,000 (2026-11-28), and its
  # limit, 0.8 until then, is 0.85
  expect_gte(flag_share(r, "boundary_fitted: psi"), 0.95)
  expect_lt(flag_share(r, "boundary: psi"), 0.85)
  expect_gt(flag_share(r, "boundary_fitted: psi"), flag_share(r, "boundary: psi") + 0.15)
  # detection, which the model does estimate, is recovered: measured +0.001, covered in 0.953
  # (2026-11-16), and +0.000, covered in 0.951 (2026-11-28, 2,000 surveys)
  p <- r$summary
  expect_identical(p$parameter, "p")
  expect_lte(abs(p$bias), 0.02)
  expect_gte(p$coverage, 0.90)
  # a site with no detection is on the empty side almost surely, and is given almost exactly 0:
  # the value is right (measured 0.0000 either way) and nearly every one has no interval
  # (0.985 on 2026-11-16, 0.995 on 2026-11-28), since the occupancy behind it is where the search stopped. Coverage is not
  # asserted: an interval on the logit scale cannot hold a truth of exactly 0
  st <- r$states
  expect_lte(abs(st$bias), 0.002)
  expect_lte(abs(st$calibration), 0.002)
  expect_gte(st$blank, 0.95)
})

test_that("the goodness-of-fit check rejects rarely where the model holds, and has little power elsewhere", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  # the scenarios are the package's, the ones the logged run measures at full size
  scenarios <- peek:::recovery_gof_occupancy()
  expect_named(scenarios, c("holds", "differs", "differs_strongly", "closure", "stops"))
  p_values <- function(scenario) {
    set.seed(61)
    vapply(1:40, function(i) {
      pk_fit_occupancy(peek:::recovery_gof_simulate(scenario), nsim = 39)$diagnostics$value[9]
    }, numeric(1))
  }
  rejected <- function(scenario) {
    p <- p_values(scenario)
    # the check ran on every survey of a scenario whose visits do not stop
    expect_false(anyNA(p))
    sum(p < 0.05)
  }
  # measured, of 40 surveys each: 0 where the model holds, 15 where detection differs among
  # sites, 4 where closure is broken
  holds <- rejected(scenarios$holds)
  differs <- rejected(scenarios$differs)
  closure <- rejected(scenarios$closure)
  expect_lte(holds, 5)
  expect_gte(differs, 8)
  expect_gt(differs, holds)
  # broken closure passes the check more often than not
  expect_lt(closure, 20)
  # Visits that stop at a site's first detection, with the model true (peek#21). The check
  # gives a simulated survey the data's missing visits, which such a protocol did not fix in
  # advance, so it is not run: no sound survey is told it fails. Run, it rejected 12 of 12
  # (research/recovery.md).
  expect_identical(vapply(scenarios, function(s) s$stop, logical(1)),
                   c(holds = FALSE, differs = FALSE, differs_strongly = FALSE, closure = FALSE, stops = TRUE))
  expect_identical(scenarios$stops$turnover, 0)
  expect_length(scenarios$stops$p, 1)
  stops <- p_values(scenarios$stops)
  expect_identical(sum(is.na(stops)), 40L)
})

test_that("the stopping rule is applied to a scenario that names it, and to no other survey", {
  scenarios <- peek:::recovery_gof_occupancy()
  set.seed(62)
  y <- peek:::recovery_gof_simulate(scenarios$stops)
  expect_identical(dim(y), as.integer(c(scenarios$stops$sites, scenarios$stops$visits)))
  first <- apply(y, 1, function(r) which(r == 1)[1])
  after <- col(y) > first
  after[is.na(after)] <- FALSE
  # every cell after a first detection is a visit not made, and no other cell is
  expect_identical(is.na(y), after)
  expect_gt(sum(after), 0)
  # the truth stays whole: the species was there at the visits that were skipped
  truth <- attr(y, "truth")
  expect_identical(dim(truth$z), dim(y))
  expect_false(anyNA(truth$z))
  # no scenario whose visits do not stop, and no recovery design, shows the pattern: 200
  # surveys of each
  set.seed(63)
  for (k in setdiff(names(scenarios), "stops")) {
    shown <- vapply(1:200, function(i) peek:::occupancy_stopped(peek:::recovery_gof_simulate(scenarios[[k]])), NA)
    expect_identical(sum(shown), 0L, info = k)
  }
  designs <- peek:::recovery_designs("occupancy")
  for (k in names(designs)) {
    shown <- vapply(1:200, function(i) {
      sim <- designs[[k]]$simulate()
      peek:::occupancy_stopped(if (is.list(sim)) sim$y else sim)
    }, NA)
    expect_identical(sum(shown), 0L, info = k)
  }
})
