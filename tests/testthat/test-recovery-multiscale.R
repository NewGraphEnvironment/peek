# Does pk_fit_multiscale() recover the values a survey was simulated from? Each design is run
# live, 1,000 seeded surveys, on every check. The designs, the rule that makes one standard
# and what each must show were fixed in peek#11's plan (under planning/archive/) before these
# results existed, but for the parts of the rule chosen later, each on a grid measured by a rule
# written before that grid was run: its floor on site detection, first 0.8 (peek#49, peek#68,
# peek#92), the share of sites that must have three samples (peek#88), and its
# range of occupancy, first 0.3 to 0.7 (peek#86); tests/testthat/test-recovery-multiscale-designs.R
# has those rules' tests (which number of samples the floor is read on was chosen after both
# had been seen). The floor put one design, `long_weak`, outside the rule.
# research/recovery_multiscale.md has the 2,000-replicate run.
#
# This file has the designs' list, the rule and states tests and the standard designs' live
# runs; test-recovery-multiscale-hard.R has the hard designs and the goodness-of-fit runs, apart
# so that parallel test processes can take one each (peek#151). The live runner is
# run_multiscale() in helper-recovery.R.
#
# These take under two minutes (101 s run one file after another on an M4 Max, 2026-12-25).
# They are skipped on CRAN and run everywhere else, CI included.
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
  survey <- data.frame(
    sites = dim(y)[1], psi = mean(truth$psi), theta = theta, detected = mean(detect_once),
    sample_detected = mean(shows[taken]), resampled = mean(rowSums(taken) >= rule[["samples"]])
  )
  unlist(peek:::recovery_in_rule_multiscale(survey, rule = rule, parts = TRUE))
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
    r <- run_multiscale(design)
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
