# The estimator written out here, by the kernel sum and with R's own root-finder, so the tests
# do not read the package's series or its Newton steps. Ridout and Linkie (2009): a von Mises
# kernel at each detection; its concentration from Taylor's (2008) rule at the largest of the
# three concentrations the first three trigonometric moments give, times c.
kde_by_hand <- function(at, x, nu) {
  vapply(at, function(t) mean(exp(nu * cos(t - x))), numeric(1)) / (2 * pi * besselI(nu, 0))
}
kappa_by_hand <- function(x) {
  max(vapply(1:3, function(k) {
    r <- Mod(mean(exp(1i * k * x)))
    f <- function(kappa) besselI(kappa, k, TRUE) / besselI(kappa, 0, TRUE) - r
    if (f(1e-8) >= 0) return(0)
    stats::uniroot(f, c(1e-8, 400), tol = 1e-13)$root
  }, numeric(1)))
}
nu_by_hand <- function(x, c) {
  kappa <- kappa_by_hand(x)
  c * (3 * length(x) * kappa^2 * besselI(2 * kappa, 2) / (4 * sqrt(pi) * besselI(kappa, 0)^2))^(2 / 5)
}
delta1_by_hand <- function(a, b, c = 1.25, grid = 512) {
  t <- (seq_len(grid) - 1) * 2 * pi / grid
  sum(pmin(kde_by_hand(t, a, nu_by_hand(a, c)), kde_by_hand(t, b, nu_by_hand(b, c)))) * 2 * pi / grid
}
delta4_by_hand <- function(a, b, c = peek:::overlap_smooth[["delta4"]]) {
  nu_a <- nu_by_hand(a, c)
  nu_b <- nu_by_hand(b, c)
  at_a <- pmin(1, kde_by_hand(a, b, nu_b) / kde_by_hand(a, a, nu_a))
  at_b <- pmin(1, kde_by_hand(b, a, nu_a) / kde_by_hand(b, b, nu_b))
  (mean(at_a) + mean(at_b)) / 2
}

night <- list(mu = 0, kappa = 2)
dusk <- list(mu = 2 * pi * c(5, 19) / 24, kappa = c(3, 3), weight = c(0.5, 0.5))
survey <- function(n_a, n_b, seed, a = night, b = dusk) {
  set.seed(seed)
  pk_sim_overlap(n_a, n_b, a, b)
}

test_that("a fit is a pk_fit with one estimate, its bootstrap interval, and no likelihood", {
  y <- survey(80, 60, seed = 1)
  set.seed(2)
  fit <- pk_fit_overlap(y$a, y$b, nboot = 200)
  expect_s3_class(fit, c("pk_overlap", "pk_fit"), exact = TRUE)
  expect_identical(fit$model, "overlap")
  expect_identical(fit$backend[["package"]], "peek")
  expect_named(fit$estimates, c("parameter", "estimate", "se", "lower", "upper"))
  expect_identical(fit$estimates$parameter, "overlap")
  expect_identical(nrow(fit$estimates), 1L)
  expect_true(fit$estimates$estimate > 0 && fit$estimates$estimate < 1)
  expect_true(fit$estimates$lower < fit$estimates$estimate && fit$estimates$estimate < fit$estimates$upper)
  expect_identical(fit$n, c(detections_a = 80L, detections_b = 60L, resamples = 200L))
  expect_identical(fit$level, 0.95)
  expect_identical(fit$loglik, NA_real_)
  expect_identical(fit$aic, NA_real_)
  expect_null(fit$vcov)
  expect_identical(nrow(fit$coefficients), 0L)
  expect_identical(fit$designs, list())
  expect_identical(fit$states, list())
  expect_identical(fit$data, list(a = y$a, b = y$b))
  expect_error(predict(fit), "nothing to predict", fixed = TRUE)
  out <- capture.output(print(fit))
  expect_match(out[1], "<pk_fit> overlap", fixed = TRUE)
  expect_true(any(grepl("80 detections a, 60 detections b, 200 resamples", out, fixed = TRUE)))
})

test_that("each species' density is the mean of a von Mises kernel at each of its detections", {
  a <- c(0.3, 1.1, 5.9)
  b <- c(2.0, 2.4, 3.3, 4.1)
  fit <- suppressWarnings(pk_fit_overlap(a, b, nboot = 0))
  d <- fit$fitted$density
  expect_named(d, c("time", "a", "b"))
  expect_identical(d$time, (0:511) * 2 * pi / 512)
  nu <- fit$fitted$concentration
  expect_named(nu, c("a", "b"))
  expect_equal(d$a, kde_by_hand(d$time, a, nu[["a"]]), tolerance = 1e-10)
  expect_equal(d$b, kde_by_hand(d$time, b, nu[["b"]]), tolerance = 1e-10)
  # each is a density: nowhere below 0, and its area is 1
  expect_true(all(d$a > 0) && all(d$b > 0))
  expect_equal(sum(d$a) * 2 * pi / 512, 1, tolerance = 1e-10)
  expect_equal(sum(d$b) * 2 * pi / 512, 1, tolerance = 1e-10)
})

test_that("a density runs on through midnight", {
  # detections either side of midnight: as dense just before it as just after
  a <- c(0.2, 0.2, 2 * pi - 0.2, 2 * pi - 0.2, 0.5, 2 * pi - 0.5)
  fit <- pk_fit_overlap(a, c(3, 3.2, 3.4, 2.8), nboot = 0)
  d <- fit$fitted$density
  after <- d$a[2:256]
  before <- rev(d$a[258:512])
  expect_equal(after, before, tolerance = 1e-10)
  # and denser at midnight than at noon, where a density cut at midnight would have its two ends
  expect_gt(d$a[1], 100 * d$a[257])
  # and 2 pi is midnight, as 0 is
  same <- pk_fit_overlap(c(a, 2 * pi), c(3, 3.2, 3.4, 2.8), nboot = 0)
  zero <- pk_fit_overlap(c(a, 0), c(3, 3.2, 3.4, 2.8), nboot = 0)
  expect_identical(same$estimates, zero$estimates)
  expect_identical(same$data$a, c(a, 0))
})

test_that("the kernel's concentration is Taylor's rule at the largest of three moment concentrations, times c", {
  y <- survey(80, 30, seed = 3)
  large <- pk_fit_overlap(y$a, y$a[1:60], nboot = 0)
  small <- pk_fit_overlap(y$a, y$b, nboot = 0)
  c4 <- peek:::overlap_smooth[["delta4"]]
  # the paper's c for its estimator 1, and the smoothing run's for its estimator 4
  expect_identical(peek:::overlap_smooth, c(delta1 = 1.25, delta4 = 1.5))
  expect_equal(large$fitted$concentration[["a"]], nu_by_hand(y$a, c4), tolerance = 1e-8)
  expect_equal(small$fitted$concentration[["a"]], nu_by_hand(y$a, 1.25), tolerance = 1e-8)
  expect_equal(small$fitted$concentration[["b"]], nu_by_hand(y$b, 1.25), tolerance = 1e-8)
  # a two-peaked sample's first moment is short and its second long: the largest is taken
  two <- survey(10, 200, seed = 4)$b
  lengths <- vapply(1:3, function(k) Mod(mean(exp(1i * k * two))), numeric(1))
  expect_gt(lengths[2], lengths[1])
  kappas <- peek:::overlap_kappa(lengths, 1:3)
  expect_gt(max(kappas[2:3]), kappas[1])
  expect_equal(max(kappas), kappa_by_hand(two), tolerance = 1e-8)
})

test_that("the concentration a moment gives is the root of the Bessel ratio, at every length", {
  r <- c(1e-6, 0.001, 0.01, 0.05, 0.2, 0.4, 0.6, 0.8, 0.9, 0.97)
  for (k in 1:3) {
    root <- vapply(r, function(x) {
      ratio <- function(kappa) besselI(kappa, k, TRUE) / besselI(kappa, 0, TRUE) - x
      stats::uniroot(ratio, c(1e-8, 499), tol = 1e-13)$root
    }, numeric(1))
    expect_equal(peek:::overlap_kappa(r, rep(k, length(r))), root, tolerance = 1e-8, info = k)
  }
  # a moment of no length is no concentration, and one that is only rounding is none either;
  # one as long as can be, or longer than the largest concentration gives, is the largest read
  expect_identical(peek:::overlap_kappa(c(0, 0, 0), 1:3), c(0, 0, 0))
  expect_identical(peek:::overlap_kappa(c(1e-15, 1e-15, 1e-15), 1:3), c(0, 0, 0))
  expect_identical(peek:::overlap_kappa(c(1, 1, 1), 1:3), rep(peek:::overlap_kappa_max, 3))
  expect_identical(peek:::overlap_kappa(0.9999, 3), peek:::overlap_kappa_max)
  expect_lt(peek:::overlap_kappa(0.99, 1), peek:::overlap_kappa_max)
})

test_that("with a scarce species the overlap is the area under the lower density", {
  y <- survey(49, 120, seed = 5)
  fit <- pk_fit_overlap(y$a, y$b, nboot = 0)
  expect_identical(fit$fitted$estimator, "delta1")
  expect_equal(fit$estimates$estimate, delta1_by_hand(y$a, y$b), tolerance = 1e-8)
  # it is the sum of the lower of the two densities the fit carries
  d <- fit$fitted$density
  expect_equal(fit$estimates$estimate, sum(pmin(d$a, d$b)) * 2 * pi / 512, tolerance = 1e-12)
})

test_that("with 50 or more of each it is read at the detections, each species' share of the other's density", {
  y <- survey(50, 120, seed = 5)
  fit <- pk_fit_overlap(y$a, y$b, nboot = 0)
  expect_identical(peek:::overlap_switch, 50)
  expect_identical(fit$fitted$estimator, "delta4")
  expect_equal(fit$estimates$estimate, delta4_by_hand(y$a, y$b), tolerance = 1e-8)
  # the count is of the scarcer species, whichever it is
  expect_identical(pk_fit_overlap(y$b, y$a, nboot = 0)$fitted$estimator, "delta4")
  expect_identical(pk_fit_overlap(y$b, y$a[-1], nboot = 0)$fitted$estimator, "delta1")
  expect_false(isTRUE(all.equal(delta4_by_hand(y$a, y$b), delta1_by_hand(y$a, y$b), tolerance = 1e-4)))
})

test_that("the overlap is the same whichever species is called a; read at the detections, wherever the day starts", {
  turn <- function(y, by) pk_fit_overlap((y$a + by) %% (2 * pi), (y$b + by) %% (2 * pi), nboot = 0)$estimates$estimate
  # read at the detections, it does not know where midnight is
  y <- survey(90, 105, seed = 6)
  one <- pk_fit_overlap(y$a, y$b, nboot = 0)$estimates$estimate
  expect_equal(pk_fit_overlap(y$b, y$a, nboot = 0)$estimates$estimate, one, tolerance = 1e-10)
  expect_equal(turn(y, 2.3), one, tolerance = 1e-10)
  # summed on 512 times of day, it is the same for a turn of whole steps of that grid. Any
  # other turn moves the grid against the detections and the estimate with it: on this survey,
  # by less than 1 part in 100,000 (research/recovery_overlap.md has how far it moves on others)
  y <- survey(30, 45, seed = 6)
  one <- pk_fit_overlap(y$a, y$b, nboot = 0)$estimates$estimate
  expect_equal(pk_fit_overlap(y$b, y$a, nboot = 0)$estimates$estimate, one, tolerance = 1e-10)
  expect_equal(turn(y, 100 * 2 * pi / 512), one, tolerance = 1e-10)
  expect_equal(turn(y, 2.3), one, tolerance = 1e-5)
  expect_false(isTRUE(all.equal(turn(y, 2.3), one, tolerance = 1e-10)))
})

test_that("a species set against itself overlaps wholly, and two that never meet not at all", {
  y <- survey(60, 60, seed = 7)
  expect_equal(pk_fit_overlap(y$a, y$a, nboot = 0)$estimates$estimate, 1, tolerance = 1e-10)
  expect_equal(pk_fit_overlap(y$a[1:20], y$a[1:20], nboot = 0)$estimates$estimate, 1, tolerance = 1e-10)
  apart <- survey(60, 60, seed = 8, a = list(mu = 0, kappa = 200), b = list(mu = pi, kappa = 200))
  expect_lt(pk_fit_overlap(apart$a, apart$b, nboot = 0)$estimates$estimate, 1e-6)
  expect_lt(pk_fit_overlap(apart$a[1:20], apart$b[1:20], nboot = 0)$estimates$estimate, 1e-6)
})

test_that("detections all at one time, or spread evenly, are still estimated", {
  # one instant each: the sharpest kernel read, and no overlap
  fit <- pk_fit_overlap(rep(1, 10), rep(4, 10), nboot = 0)
  expect_identical(fit$estimates$estimate, 0)
  expect_true(all(is.finite(fit$fitted$density$a)))
  expect_equal(sum(fit$fitted$density$a) * 2 * pi / 512, 1, tolerance = 1e-8)
  # eight times evenly round the clock have no first, second or third moment: a flat density
  even <- (0:7) * 2 * pi / 8
  flat <- pk_fit_overlap(even, even + 0.1, nboot = 0)
  expect_equal(flat$fitted$concentration, c(a = 0, b = 0))
  expect_equal(flat$fitted$density$a, rep(1 / (2 * pi), 512), tolerance = 1e-12)
  expect_equal(flat$estimates$estimate, 1, tolerance = 1e-12)
})

test_that("a resample is the detections drawn again, carried as how often each was drawn", {
  y <- survey(70, 55, seed = 9)
  set.seed(10)
  i <- sample.int(70, 70, replace = TRUE)
  j <- sample.int(55, 55, replace = TRUE)
  basis <- peek:::overlap_basis(y$a, y$b, 3L)
  drawn <- peek:::overlap_estimate(basis, tabulate(i, 70) / 70, tabulate(j, 55) / 55, "delta4")
  expect_equal(drawn, delta4_by_hand(y$a[i], y$b[j]), tolerance = 1e-8)
  drawn1 <- peek:::overlap_estimate(basis, tabulate(i, 70) / 70, tabulate(j, 55) / 55, "delta1")
  expect_equal(drawn1, delta1_by_hand(y$a[i], y$b[j]), tolerance = 1e-8)
  # and the fit's resamples are those: the same seed, drawn here in the fit's order
  set.seed(11)
  fit <- pk_fit_overlap(y$a, y$b, nboot = 40)
  set.seed(11)
  by_hand <- vapply(1:40, function(r) {
    ia <- sample.int(70, 70, replace = TRUE)
    ib <- sample.int(55, 55, replace = TRUE)
    delta4_by_hand(y$a[ia], y$b[ib])
  }, numeric(1))
  expect_equal(fit$fitted$resamples, by_hand, tolerance = 1e-8)
})

test_that("the standard error is the resamples' spread, and the interval their quantiles moved by their bias", {
  y <- survey(80, 80, seed = 12)
  set.seed(13)
  fit <- pk_fit_overlap(y$a, y$b, nboot = 300)
  bt <- fit$fitted$resamples
  est <- fit$estimates$estimate
  expect_length(bt, 300)
  expect_identical(fit$estimates$se, stats::sd(bt))
  # the resamples sit below the estimate, and the interval is moved up by that much
  off <- mean(bt) - est
  expect_lt(off, 0)
  expect_equal(fit$estimates$lower, unname(stats::quantile(bt, 0.025)) - off, tolerance = 1e-12)
  expect_equal(fit$estimates$upper, unname(stats::quantile(bt, 0.975)) - off, tolerance = 1e-12)
  expect_gt(fit$estimates$lower, unname(stats::quantile(bt, 0.025)))
  expect_true(fit$estimates$lower < est && est < fit$estimates$upper)
  # its width is the quantiles' own
  width <- unname(diff(stats::quantile(bt, c(0.025, 0.975))))
  expect_equal(fit$estimates$upper - fit$estimates$lower, width, tolerance = 1e-12)
  set.seed(13)
  narrow <- pk_fit_overlap(y$a, y$b, level = 0.8, nboot = 300)
  expect_identical(narrow$fitted$resamples, bt)
  expect_equal(narrow$estimates$lower, unname(stats::quantile(bt, 0.1)) - off, tolerance = 1e-12)
  expect_equal(narrow$estimates$upper, unname(stats::quantile(bt, 0.9)) - off, tolerance = 1e-12)
  expect_identical(narrow$estimates$estimate, est)
  expect_identical(narrow$level, 0.8)
})

test_that("the three intervals a bootstrap gives are each as defined, and the fit reports the one chosen", {
  bt <- c(0.40, 0.44, 0.47, 0.50, 0.52, 0.53, 0.55, 0.58, 0.61, 0.70)
  est <- 0.56
  iv <- peek:::overlap_intervals(est, bt, level = 0.8)
  expect_identical(dimnames(iv), list(c("percentile", "basic", "moved"), c("lower", "upper")))
  q <- unname(stats::quantile(bt, c(0.1, 0.9)))
  expect_equal(unname(iv["percentile", ]), q, tolerance = 1e-12)
  # reflected about the estimate: its lower end is as far below as the upper quantile is above
  expect_equal(unname(iv["basic", ]), c(2 * est - q[2], 2 * est - q[1]), tolerance = 1e-12)
  # moved by the resamples' mean less the estimate, which here is below it
  expect_equal(unname(iv["moved", ]), q - (mean(bt) - est), tolerance = 1e-12)
  expect_gt(iv["moved", "lower"], iv["percentile", "lower"])
  # the last two are held inside 0 and 1; the first is the quantiles whatever they are
  out <- peek:::overlap_intervals(0.99, c(0.80, 0.85, 0.9, 0.95, 0.97), level = 0.8)
  expect_identical(out[["basic", "upper"]], 1)
  expect_identical(out[["moved", "upper"]], 1)
  low <- peek:::overlap_intervals(0.01, c(0.03, 0.05, 0.1, 0.15, 0.2), level = 0.8)
  expect_identical(low[["basic", "lower"]], 0)
  expect_identical(low[["moved", "lower"]], 0)
  # the fit's is the one the rule chose
  expect_identical(peek:::overlap_interval, "moved")
  y <- survey(80, 80, seed = 28)
  set.seed(29)
  fit <- pk_fit_overlap(y$a, y$b, level = 0.9, nboot = 100)
  mine <- peek:::overlap_intervals(fit$estimates$estimate, fit$fitted$resamples, 0.9)["moved", ]
  expect_identical(c(fit$estimates$lower, fit$estimates$upper), unname(mine))
})

test_that("the estimate and every resample of it stay inside 0 and 1", {
  # two species that never meet, a few detections each: the series a density is summed from
  # is right to about 1e-12, and an overlap of nothing came out that far below 0 before it was held
  set.seed(30)
  none <- pk_fit_overlap(c(1, 1.001, 1.002), c(4, 4.001), nboot = 100)
  expect_identical(none$estimates$estimate, 0)
  expect_true(all(none$fitted$resamples >= 0))
  expect_identical(pk_fit_overlap(c(1, 1.001), c(4, 4.001), nboot = 0)$estimates$estimate, 0)
  # and one instant against the same instant came out as far above 1
  set.seed(31)
  whole <- pk_fit_overlap(rep(1, 60), rep(1, 60), nboot = 100)
  expect_identical(whole$estimates$estimate, 1)
  expect_true(all(whole$fitted$resamples <= 1))
  expect_equal(whole$estimates$lower, 1, tolerance = 1e-12)
  expect_identical(whole$estimates$upper, 1)
})

test_that("the interval's ends are held at 0 and at 1 in a fit", {
  # two species that almost never meet: the resamples cannot go below 0, so here they sit above
  # the estimate, and the move would carry the lower end below 0
  apart <- survey(60, 60, seed = 1, a = list(mu = 0, kappa = 6), b = list(mu = pi, kappa = 6))
  set.seed(101)
  low <- pk_fit_overlap(apart$a, apart$b, nboot = 100)
  drawn <- low$fitted$resamples
  expect_gt(mean(drawn), low$estimates$estimate)
  expect_lt(unname(stats::quantile(drawn, 0.025)) - (mean(drawn) - low$estimates$estimate), 0)
  expect_identical(low$estimates$lower, 0)
  # one species against itself: the estimate is 1, and the upper end is held there
  y <- survey(60, 60, seed = 26)
  set.seed(27)
  high <- pk_fit_overlap(y$a, y$a, nboot = 100)
  bt <- high$fitted$resamples
  expect_gt(unname(stats::quantile(bt, 0.975)) - (mean(bt) - 1), 1)
  expect_identical(high$estimates$upper, 1)
  expect_lt(high$estimates$lower, 1)
})

test_that("the same seed gives the same interval, and the estimate needs no seed", {
  y <- survey(60, 90, seed = 14)
  set.seed(15)
  first <- pk_fit_overlap(y$a, y$b, nboot = 100)
  set.seed(15)
  second <- pk_fit_overlap(y$a, y$b, nboot = 100)
  expect_identical(first$estimates, second$estimates)
  set.seed(16)
  third <- pk_fit_overlap(y$a, y$b, nboot = 100)
  expect_identical(third$estimates$estimate, first$estimates$estimate)
  expect_false(identical(third$estimates$lower, first$estimates$lower))
})

test_that("with no resamples the estimate comes back alone", {
  y <- survey(60, 90, seed = 17)
  fit <- pk_fit_overlap(y$a, y$b, nboot = 0)
  none <- data.frame(se = NA_real_, lower = NA_real_, upper = NA_real_)
  expect_identical(fit$estimates[c("se", "lower", "upper")], none)
  expect_identical(fit$fitted$resamples, numeric())
  expect_identical(fit$n[["resamples"]], 0L)
  set.seed(18)
  expect_identical(pk_fit_overlap(y$a, y$b, nboot = 100)$estimates$estimate, fit$estimates$estimate)
})

test_that("the checks say what was counted and what could not be run", {
  y <- survey(120, 49, seed = 19)
  fit <- pk_fit_overlap(y$a, y$b, nboot = 0)
  d <- fit$diagnostics
  expect_named(d, diag_cols)
  expect_identical(d$check, c("optimiser", "hessian", "standard_errors", "detections_a", "detections_b", "gof"))
  # no search, so nothing converged or failed to, and nothing sits where a search stopped
  expect_identical(d$pass[1:3], rep(NA, 3))
  expect_true(all(grepl("^not run: the estimate is computed from the data", d$note[1:3])))
  expect_false("boundary" %in% d$check)
  # the detections of each species, against the count the estimator changes at
  expect_identical(d$value[4:5], c(120, 49))
  expect_identical(d$limit[4:5], c(50, 50))
  expect_identical(d$pass[4:5], c(TRUE, FALSE))
  expect_identical(d$note[4], "")
  expect_match(d$note[5], "fewer than 50 detections", fixed = TRUE)
  expect_identical(pk_diag_sample(fit), d[4:5, ], ignore_attr = TRUE)
  # no model, so no survey to simulate: the row says that, not that none was asked for
  expect_identical(d$pass[6], NA)
  expect_match(d$note[6], "not run: the estimate has no model of the detections behind it", fixed = TRUE)
  enough <- pk_fit_overlap(y$a, y$a[1:50], nboot = 0)$diagnostics
  expect_identical(enough$pass[4:5], c(TRUE, TRUE))
  # each species is counted for itself: the scarce one as species a
  scarce_a <- pk_fit_overlap(y$b, y$a, nboot = 0)$diagnostics
  expect_identical(scarce_a$value[4:5], c(49, 120))
  expect_identical(scarce_a$pass[4:5], c(FALSE, TRUE))
  expect_match(scarce_a$note[4], "fewer than 50 detections", fixed = TRUE)
  expect_identical(scarce_a$note[5], "")
})

test_that("an overlap of 1 keeps its interval: no search stopped there", {
  y <- survey(60, 60, seed = 20)
  set.seed(21)
  fit <- pk_fit_overlap(y$a, y$a, nboot = 100)
  expect_equal(fit$estimates$estimate, 1, tolerance = 1e-10)
  expect_false(anyNA(fit$estimates[c("se", "lower", "upper")]))
  expect_lt(fit$estimates$lower, 1)
})

test_that("times that are not times of day in radians are refused", {
  ok <- c(0.5, 1.5, 3, 4.5, 6)
  fit <- function(a = ok, b = ok, ...) pk_fit_overlap(a, b, nboot = 0, ...)
  expect_error(fit(a = c(ok, 7)), "`a` has a time outside 0 to 2 * pi", fixed = TRUE)
  expect_error(fit(b = c(ok, -0.1)), "`b` has a time outside 0 to 2 * pi", fixed = TRUE)
  # hours of the day, or degrees, are outside it
  expect_error(fit(a = c(0, 6, 12, 18, 23)), "2 * pi * hour / 24", fixed = TRUE)
  expect_error(fit(a = c(ok, NA)), "`a` has a detection time that is missing", fixed = TRUE)
  expect_error(fit(b = c(ok, Inf)), "`b` has a detection time that is missing", fixed = TRUE)
  expect_error(fit(a = 3), "`a` must hold at least two", fixed = TRUE)
  expect_error(fit(b = numeric()), "`b` must hold at least two", fixed = TRUE)
  expect_error(fit(a = as.character(ok)), "`a` must be a numeric vector", fixed = TRUE)
  expect_error(fit(a = matrix(ok, 1)), "`a` must be a numeric vector", fixed = TRUE)
  expect_error(fit(a = list(ok)), "`a` must be a numeric vector", fixed = TRUE)
  # shares of a day pass for radians before 03:49, so they are warned of, not refused
  expect_warning(fit(a = c(0.1, 0.4, 0.6, 0.9)), "Every time in `a` is below 1", fixed = TRUE)
  expect_warning(fit(b = c(0.1, 0.4, 0.6, 0.9)), "Every time in `b` is below 1", fixed = TRUE)
  expect_no_warning(fit(a = c(0.1, 0.4, 0.6, 1)))
})

test_that("a level or a number of resamples that gives no interval is refused", {
  ok <- c(0.5, 1.5, 3, 4.5, 6)
  expect_error(pk_fit_overlap(ok, ok, level = 1), "`level`", fixed = TRUE)
  expect_error(pk_fit_overlap(ok, ok, level = 0), "`level`", fixed = TRUE)
  expect_error(pk_fit_overlap(ok, ok, nboot = -1), "`nboot`", fixed = TRUE)
  expect_error(pk_fit_overlap(ok, ok, nboot = 2.5), "`nboot`", fixed = TRUE)
  # an end of the interval is a quantile of the resamples: 39 hold less than one in a 2.5% tail
  expect_error(pk_fit_overlap(ok, ok, nboot = 39), "at least 40", fixed = TRUE)
  expect_error(pk_fit_overlap(ok, ok, level = 0.99, nboot = 199), "at least 200", fixed = TRUE)
  set.seed(1)
  expect_no_error(pk_fit_overlap(ok, ok, nboot = 40))
  expect_no_error(pk_fit_overlap(ok, ok, level = 0.8, nboot = 10))
})

# The two packages peek's estimator was written against. Where they differ from it, the
# difference is theirs to state: both find the concentration with a looser root-finder (their
# bandwidths agree with ours to about 1 part in 100,000), and overlap reads estimator 4 off a
# grid of 128 by interpolation once the detections number more than 140, which moves it in the
# fourth decimal for smooth patterns and the third for sharp peaks.
test_that("the density and the bandwidth are activity's", {
  skip_if_not_installed("activity")
  y <- survey(90, 70, seed = 22)
  fit <- pk_fit_overlap(y$a, y$b, nboot = 0)
  c4 <- peek:::overlap_smooth[["delta4"]]
  expect_equal(fit$fitted$concentration[["a"]] / c4, activity::bwcalc(y$a, K = 3), tolerance = 1e-4)
  expect_equal(fit$fitted$concentration[["b"]] / c4, activity::bwcalc(y$b, K = 3), tolerance = 1e-4)
  d <- fit$fitted$density
  theirs <- activity::dvmkern(d$time, y$a, bw = fit$fitted$concentration[["a"]])
  expect_equal(d$a, theirs, tolerance = 1e-10)
  # and its fitted model's own density, at its own bandwidth, is that kernel sum
  model <- activity::fitact(y$a, sample = "none", show = FALSE)
  expect_equal(model@pdf[, "y"], kde_by_hand(model@pdf[, "x"], y$a, model@bw), tolerance = 1e-10)
})

test_that("the density, the bandwidth and both estimators are overlap's", {
  skip_if_not_installed("overlap")
  y <- survey(70, 60, seed = 23)
  fit <- pk_fit_overlap(y$a, y$b, nboot = 0)
  c4 <- peek:::overlap_smooth[["delta4"]]
  expect_identical(fit$fitted$estimator, "delta4")
  expect_equal(fit$fitted$concentration[["a"]] / c4, overlap::getBandWidth(y$a, kmax = 3), tolerance = 1e-4)
  d <- fit$fitted$density
  expect_equal(d$b, overlap::densityFit(y$b, d$time, fit$fitted$concentration[["b"]]), tolerance = 1e-10)
  # estimator 4, on 130 detections, where overlap reads the density at each: its `adjust` is 1 / c
  theirs <- overlap::overlapEst(y$a, y$b, adjust = 1 / c4, type = "Dhat4")
  expect_equal(fit$estimates$estimate, unname(theirs), tolerance = 1e-6)
  # past 140 detections overlap reads estimator 4 off 128 times of day: the same to the third decimal
  many <- survey(400, 400, seed = 32)
  ours <- pk_fit_overlap(many$a, many$b, nboot = 0)$estimates$estimate
  on_grid <- unname(overlap::overlapEst(many$a, many$b, adjust = 1 / c4, type = "Dhat4"))
  expect_lt(abs(ours - on_grid), 5e-4)
  expect_gt(abs(ours - on_grid), 1e-6)
  # and to the second for peaks its grid is coarse for: two an hour apart, of concentration 30
  hour <- 2 * pi / 24
  peaked <- survey(400, 400, seed = 33, a = list(mu = 0, kappa = 30), b = list(mu = hour, kappa = 30))
  ours <- pk_fit_overlap(peaked$a, peaked$b, nboot = 0)$estimates$estimate
  on_grid <- unname(overlap::overlapEst(peaked$a, peaked$b, adjust = 1 / c4, type = "Dhat4"))
  expect_lt(abs(ours - on_grid), 5e-3)
  expect_gt(abs(ours - on_grid), 5e-4)
  # estimator 1, on its grid made as fine as ours: 513 points from 0 to 2 pi are our 512 and midnight twice
  few <- pk_fit_overlap(y$a[1:40], y$b[1:30], nboot = 0)
  expect_identical(few$fitted$estimator, "delta1")
  theirs1 <- overlap::overlapEst(y$a[1:40], y$b[1:30], type = "Dhat1", n.grid = 513)
  expect_equal(few$estimates$estimate, unname(theirs1), tolerance = 1e-6)
})
