test_that("estimates away from 0 and 1 pass, one row per parameter", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  d <- pk_diag_boundary(fit)
  expect_named(d, diag_cols)
  expect_identical(d$check, c("boundary", "boundary"))
  expect_identical(d$parameter, c("psi", "p"))
  expect_identical(d$pass, c(TRUE, TRUE))
  # the value is the distance to the nearer of 0 and 1
  expect_equal(d$value, pmin(fit$estimates$estimate, 1 - fit$estimates$estimate))
  expect_identical(d$limit, c(0.01, 0.01))
})

test_that("an estimate at either boundary fails, for that parameter only", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  fit$estimates$estimate[1] <- 0.9995
  expect_identical(pk_diag_boundary(fit)$pass, c(FALSE, TRUE))
  fit$estimates$estimate[1] <- 0.5
  fit$estimates$estimate[2] <- 0.0003
  expect_identical(pk_diag_boundary(fit)$pass, c(TRUE, FALSE))
})

test_that("the distance that counts as the boundary can be set", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  fit$estimates$estimate[1] <- 0.97
  expect_identical(pk_diag_boundary(fit)$pass, c(TRUE, TRUE))
  d <- pk_diag_boundary(fit, distance = 0.05)
  expect_identical(d$pass[1], FALSE)
  expect_identical(d$limit, c(0.05, 0.05))
  expect_error(pk_diag_boundary(fit, distance = 0.7), "distance")
  expect_error(pk_diag_boundary(fit, distance = -0.1), "distance")
})

test_that("a survey with a detection at every site puts psi on the boundary", {
  skip_if_not_installed("unmarked")
  # one detection in three visits at each of 30 sites: nothing in the data says any site is empty
  y <- matrix(0L, 30, 3)
  y[cbind(1:30, rep(1:3, 10))] <- 1L
  fit <- pk_fit_occupancy(y, nsim = 0)
  d <- pk_diag_boundary(fit)
  expect_identical(d$pass[d$parameter == "psi"], FALSE)
  expect_identical(d$pass[d$parameter == "p"], TRUE)
  expect_gt(fit$estimates$estimate[1], 0.99)
})

test_that("an estimate that is missing fails the check", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  fit$estimates$estimate[2] <- NA_real_
  expect_identical(pk_diag_boundary(fit)$pass, c(TRUE, FALSE))
})

test_that("only a fit is accepted", {
  expect_error(pk_diag_boundary(data.frame(estimate = 0.5)), "pk_fit_")
})

# Occupancy that rises steeply with elevation: a sound fit with sites fitted near 0 and 1.
fit_steep <- function(scale = 1, ...) {
  set.seed(27)
  elev <- stats::rnorm(150)
  y <- pk_sim_occupancy(150, 4, psi = stats::plogis(3 * elev), p = 0.5)
  pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = elev * scale), nsim = 0, ...)
}
# The smallest ratio of a fitted logit to its standard error among fitted values within
# `distance` of 0 or 1, worked out here from the coefficients and their covariance.
ratio_by_hand <- function(fit, parameter, distance = 0.01) {
  x <- unique(fit$designs[[parameter]]$x)
  co <- fit$coefficients[fit$coefficients$parameter == parameter, ]
  key <- paste0(parameter, ":", co$term)
  eta <- drop(x %*% co$estimate)
  se <- sqrt(diag(x %*% fit$vcov[key, key] %*% t(x)))
  near <- pmin(stats::plogis(eta), 1 - stats::plogis(eta)) < distance
  if (any(near)) min(abs(eta[near]) / se[near]) else NA_real_
}

test_that("a parameter with a covariate has a row for its fitted values, which passes when none is near 0 or 1", {
  skip_if_not_installed("unmarked")
  set.seed(24)
  elev <- stats::rnorm(80)
  fit <- pk_fit_occupancy(pk_sim_occupancy(80, 4, psi = 0.5, p = 0.5), psi = ~elev, site = data.frame(elev = elev),
                          nsim = 0)
  d <- pk_diag_boundary(fit)
  expect_named(d, diag_cols)
  expect_identical(d$check, c("boundary", "boundary", "boundary_fitted"))
  expect_identical(d$parameter, c("psi", "p", "psi"))
  expect_gt(min(fit$fitted$psi, 1 - fit$fitted$psi), 0.01)
  expect_true(is.na(d$value[3]))
  expect_equal(d$limit, c(0.01, 0.01, stats::qnorm(0.975)))
  expect_identical(d$pass, c(TRUE, TRUE, TRUE))
  # the fit carries the same rows
  carried <- fit$diagnostics[fit$diagnostics$check %in% c("boundary", "boundary_fitted"), ]
  expect_equal(carried, d, ignore_attr = TRUE)
})

test_that("the row's value is the smallest ratio of a fitted logit to its standard error near 0 or 1", {
  skip_if_not_installed("unmarked")
  fit <- fit_steep()
  d <- pk_diag_boundary(fit)
  expect_gt(mean(pmin(fit$fitted$psi, 1 - fit$fitted$psi) < 0.01), 0.05)
  expect_equal(d$value[3], ratio_by_hand(fit, "psi"))
  # a steep effect the data pin down: every such interval stays on its side of one half
  expect_gt(d$value[3], stats::qnorm(0.975))
  expect_identical(d$pass[3], TRUE)
  # a wider boundary reads more fitted values, so the smallest ratio can only fall
  wide <- pk_diag_boundary(fit, distance = 0.2)
  expect_equal(wide$value[3], ratio_by_hand(fit, "psi", 0.2))
  expect_lt(wide$value[3], d$value[3])
  expect_equal(wide$limit, c(0.2, 0.2, stats::qnorm(0.975)))
})

test_that("the row does not depend on the units of a covariate, and its limit is the fit's level", {
  skip_if_not_installed("unmarked")
  metres <- pk_diag_boundary(fit_steep())
  tens <- pk_diag_boundary(fit_steep(scale = 10))
  expect_false(is.na(metres$value[3]))
  # two fits of one model in different units stop a little apart: 9e-5 of the value where this
  # was written, and a change of units that mattered would move it by a factor of ten
  expect_equal(tens$value[3], metres$value[3], tolerance = 0.02)
  at_80 <- pk_diag_boundary(fit_steep(level = 0.8))
  expect_equal(at_80$limit[3], stats::qnorm(0.9))
  expect_equal(at_80$value[3], metres$value[3])
})

test_that("a fitted value near 0 or 1 fails when its interval crosses one half, or it has no standard error", {
  skip_if_not_installed("unmarked")
  fit <- fit_steep()
  ratio <- pk_diag_boundary(fit)$value[3]
  key <- c("psi:(Intercept)", "psi:elev")
  # the same estimates with standard errors large enough to bring the ratio just under the limit
  inflate <- (ratio / stats::qnorm(0.975))^2
  under <- fit
  under$vcov[key, key] <- fit$vcov[key, key] * inflate * 1.01
  expect_identical(pk_diag_boundary(under)$pass, c(TRUE, TRUE, FALSE))
  over <- fit
  over$vcov[key, key] <- fit$vcov[key, key] * inflate * 0.99
  expect_identical(pk_diag_boundary(over)$pass, c(TRUE, TRUE, TRUE))
  none <- fit
  none$vcov <- NULL
  d <- pk_diag_boundary(none)
  expect_identical(d$value[3], 0)
  expect_identical(d$pass[3], FALSE)
})

test_that("a coefficient that is not a finite number fails the row and stops nothing", {
  skip_if_not_installed("unmarked")
  set.seed(24)
  elev <- stats::rnorm(80)
  fit <- pk_fit_occupancy(pk_sim_occupancy(80, 4, psi = 0.5, p = 0.5), psi = ~elev, site = data.frame(elev = elev),
                          nsim = 0)
  expect_identical(pk_diag_boundary(fit)$pass[3], TRUE)
  i <- which(fit$coefficients$term == "elev")
  for (lost in c(NA_real_, NaN, Inf, -Inf)) {
    broken <- fit
    broken$coefficients$estimate[i] <- lost
    d <- pk_diag_boundary(broken)
    expect_identical(d$value[3], 0)
    expect_identical(d$pass[3], FALSE)
  }
})

test_that("a factor has one row, the same however it is coded", {
  skip_if_not_installed("unmarked")
  set.seed(41)
  pass <- matrix(as.character(rep(1:3, each = 150)), 150, 3)
  y <- pk_sim_occupancy(150, 3, psi = 0.7, p = c(0.6, 0.4, 0.2))
  d <- pk_diag_boundary(pk_fit_occupancy(y, p = ~pass, visit = list(pass = pass), nsim = 0))
  expect_identical(d$check, c("boundary", "boundary", "boundary_fitted"))
  expect_identical(d$parameter, c("psi", "p", "p"))
  expect_identical(d$pass, rep(TRUE, 3))
  # the species seen on the first pass wherever it is: that level's detection runs to 1
  set.seed(42)
  y <- pk_sim_occupancy(150, 3, psi = 0.7, p = c(1, 0.4, 0.2))
  rows <- function(p) {
    pk_diag_boundary(suppressWarnings(pk_fit_occupancy(y, p = p, visit = list(pass = pass), nsim = 0)))
  }
  with_intercept <- rows(~pass)
  without <- rows(~ 0 + pass)
  for (d in list(with_intercept, without)) {
    expect_identical(d$parameter, c("psi", "p", "p"))
    # the fitted row sees it in either coding. The headline row reads detection at the mean of
    # the design, which on a separation is wherever the search stopped: on the design's form,
    # searched to a tighter tolerance (peek#85), it lands 0.012 from 1 with an intercept and
    # 0.0097 without, either side of the limit, so its verdict is not held here.
    expect_identical(d$pass[c(1, 3)], c(TRUE, FALSE))
    expect_lt(d$value[3], 1)
  }
})

test_that("for detection, a covariate's value at a visit not made is never read", {
  skip_if_not_installed("unmarked")
  set.seed(43)
  days <- matrix(sample(1:7, 400, TRUE), 100, 4)
  y <- pk_sim_occupancy(100, 4, psi = 0.6, p = stats::plogis(-1.5 + 0.3 * days), missing = 0.3)
  elsewhere <- days
  elsewhere[is.na(y)] <- 1000
  fit <- suppressWarnings(pk_fit_occupancy(y, p = ~days, visit = list(days = days), nsim = 0))
  other <- suppressWarnings(pk_fit_occupancy(y, p = ~days, visit = list(days = elsewhere), nsim = 0))
  d <- pk_diag_boundary(fit)
  expect_identical(d$parameter, c("psi", "p", "p"))
  # 1,000 days would be a detection of 1 by this fit's slope, were the row read
  b <- fit$coefficients$estimate[fit$coefficients$parameter == "p"]
  expect_gt(stats::plogis(b[1] + b[2] * 1000), 0.99)
  expect_equal(pk_diag_boundary(other), d)
  expect_true(is.na(d$value[3]))
  expect_identical(d$pass[3], TRUE)
})

test_that("a fit with no parameter that has a design has no boundary row, and stops nothing", {
  d <- pk_diag_boundary(fit_bare())
  expect_named(d, diag_cols)
  expect_identical(nrow(d), 0L)
  # an estimate at 1 with no design is not a probability a search stopped at
  at_one <- fit_bare()
  at_one$estimates$estimate <- 1
  expect_identical(nrow(pk_diag_boundary(at_one)), 0L)
})
