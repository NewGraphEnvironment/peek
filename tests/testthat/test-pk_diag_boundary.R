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

# A survey with a site covariate on occupancy and nothing unusual about it.
fit_elev <- function(seed = 24, scale = 1) {
  set.seed(seed)
  elev <- stats::rnorm(80)
  y <- pk_sim_occupancy(80, 4, psi = 0.5, p = 0.5)
  list(elev = elev, fit = pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = elev * scale), nsim = 0))
}

test_that("with covariates each slope has a row: its standard error in logits per standard deviation of its column", {
  skip_if_not_installed("unmarked")
  s <- fit_elev()
  d <- pk_diag_boundary(s$fit)
  expect_named(d, diag_cols)
  expect_identical(d$check, c("boundary", "boundary", "boundary_slope"))
  expect_identical(d$parameter, c("psi", "p", "psi:elev"))
  se <- s$fit$coefficients$se[s$fit$coefficients$term == "elev"]
  expect_equal(d$value[3], se * stats::sd(s$elev))
  # the limit is the boundary's distance on the logit scale, so there is one number
  expect_equal(d$limit, c(0.01, 0.01, stats::qlogis(0.99)))
  expect_identical(d$pass, c(TRUE, TRUE, TRUE))
  # the fit carries the same rows
  carried <- s$fit$diagnostics[s$fit$diagnostics$check %in% c("boundary", "boundary_slope"), ]
  expect_equal(carried, d, ignore_attr = TRUE)
})

test_that("a slope's row does not depend on the units of its covariate", {
  skip_if_not_installed("unmarked")
  metres <- pk_diag_boundary(fit_elev()$fit)
  tens <- pk_diag_boundary(fit_elev(scale = 10)$fit)
  expect_identical(tens$parameter[3], "psi:elev")
  expect_false(is.na(metres$value[3]))
  expect_equal(tens$value[3], metres$value[3], tolerance = 1e-3)
})

test_that("a slope fails above the limit, at it passes, and the distance moves the limit", {
  skip_if_not_installed("unmarked")
  s <- fit_elev()
  fit <- s$fit
  i <- which(fit$coefficients$term == "elev")
  limit <- stats::qlogis(0.99)
  fit$coefficients$se[i] <- 1.001 * limit / stats::sd(s$elev)
  expect_identical(pk_diag_boundary(fit)$pass, c(TRUE, TRUE, FALSE))
  fit$coefficients$se[i] <- 0.999 * limit / stats::sd(s$elev)
  expect_identical(pk_diag_boundary(fit)$pass, c(TRUE, TRUE, TRUE))
  # the same standard error against a wider boundary
  d <- pk_diag_boundary(fit, distance = 0.05)
  expect_equal(d$limit, c(0.05, 0.05, stats::qlogis(0.95)))
  expect_identical(d$pass[3], FALSE)
})

test_that("a slope with no standard error fails", {
  skip_if_not_installed("unmarked")
  fit <- fit_elev()$fit
  fit$coefficients$se[fit$coefficients$term == "elev"] <- NA_real_
  d <- pk_diag_boundary(fit)
  expect_true(is.na(d$value[3]))
  expect_identical(d$pass, c(TRUE, TRUE, FALSE))
})

test_that("a factor has a row for each column of its design, with an intercept or without", {
  skip_if_not_installed("unmarked")
  set.seed(41)
  pass <- matrix(as.character(rep(1:3, each = 150)), 150, 3)
  y <- pk_sim_occupancy(150, 3, psi = 0.7, p = c(0.6, 0.4, 0.2))
  d <- pk_diag_boundary(pk_fit_occupancy(y, p = ~pass, visit = list(pass = pass), nsim = 0))
  expect_identical(d$parameter, c("psi", "p", "p:pass2", "p:pass3"))
  expect_identical(d$pass, rep(TRUE, 4))
  d0 <- pk_diag_boundary(pk_fit_occupancy(y, p = ~ 0 + pass, visit = list(pass = pass), nsim = 0))
  expect_identical(d0$parameter, c("psi", "p", "p:pass1", "p:pass2", "p:pass3"))
  expect_identical(d0$pass, rep(TRUE, 5))
})

test_that("for detection, a covariate's standard deviation is over the visits that were made", {
  skip_if_not_installed("unmarked")
  set.seed(43)
  days <- matrix(sample(1:7, 400, TRUE), 100, 4)
  y <- pk_sim_occupancy(100, 4, psi = 0.6, p = stats::plogis(-1.5 + 0.3 * days), missing = 0.3)
  elsewhere <- days
  elsewhere[is.na(y)] <- 1000
  fit <- suppressWarnings(pk_fit_occupancy(y, p = ~days, visit = list(days = days), nsim = 0))
  other <- suppressWarnings(pk_fit_occupancy(y, p = ~days, visit = list(days = elsewhere), nsim = 0))
  d <- pk_diag_boundary(fit)
  expect_identical(d$parameter, c("psi", "p", "p:days"))
  se <- fit$coefficients$se[fit$coefficients$term == "days"]
  expect_equal(d$value[3], se * stats::sd(days[!is.na(y)]))
  # a value where no visit was made changes nothing: over every cell the row would fail
  expect_equal(pk_diag_boundary(other)$value[3], d$value[3])
  expect_gt(se * stats::sd(as.vector(elsewhere)), stats::qlogis(0.99))
  expect_identical(d$pass[3], TRUE)
})
