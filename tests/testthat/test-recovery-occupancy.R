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
})

test_that("a rare species is biased high, and no check says so", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  r <- run_design("rare")
  psi <- r$summary[r$summary$parameter == "psi", ]
  # measured: bias +0.027 with a Monte Carlo standard error of 0.004, 1.4% of fits flagged
  expect_gt(psi$bias, 0.01)
  expect_lt(flag_share(r, "any"), 0.1)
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
})

test_that("detection that falls by pass biases psi high when one p is fitted", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  # the same surveys fitted with a p for each pass are a standard design, held to the bar above
  one_p <- run_design("falling_p")$summary
  # measured: +0.058
  expect_gt(one_p$bias, 0.03)
  expect_false(peek:::recovery_meets_bar(one_p))
})

test_that("a covariate that splits the sites: the fitted values flag it where the headline row often does not", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  r <- run_design("split")
  expect_identical(r$errors, 0L)
  # measured (2026-11-16): the fitted-value row flagged 1.000 of fits and the headline row 0.649
  expect_gte(flag_share(r, "boundary_fitted: psi"), 0.95)
  expect_lt(flag_share(r, "boundary: psi"), 0.8)
  expect_gt(flag_share(r, "boundary_fitted: psi"), flag_share(r, "boundary: psi") + 0.15)
  # detection, which the model does estimate, is recovered: measured +0.001, covered in 0.953
  p <- r$summary
  expect_identical(p$parameter, "p")
  expect_lte(abs(p$bias), 0.02)
  expect_gte(p$coverage, 0.90)
})

test_that("the goodness-of-fit check rejects rarely where the model holds, and has little power elsewhere", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  # the scenarios are the package's, the ones the logged run measures at full size
  scenarios <- peek:::recovery_gof_occupancy()
  expect_named(scenarios, c("holds", "differs", "differs_strongly", "closure"))
  rejected <- function(scenario) {
    set.seed(61)
    sum(vapply(1:40, function(i) {
      pk_fit_occupancy(peek:::recovery_gof_simulate(scenario), nsim = 39)$diagnostics$value[9] < 0.05
    }, logical(1)))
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
})
