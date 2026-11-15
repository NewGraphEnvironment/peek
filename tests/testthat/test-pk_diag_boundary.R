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
