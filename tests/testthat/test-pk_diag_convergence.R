test_that("a fit that converged passes all three checks", {
  skip_if_not_installed("unmarked")
  d <- pk_diag_convergence(fit_plain())
  expect_named(d, diag_cols)
  expect_identical(d$check, c("optimiser", "hessian", "standard_errors"))
  expect_identical(d$pass, c(TRUE, TRUE, TRUE))
  expect_identical(d$value[1], 0)
  expect_gt(d$value[2], d$limit[2])
  expect_identical(d$value[3], 0)
})

test_that("an optimiser that did not converge fails the first check, and says what it reported", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  fit$convergence$code <- 1L
  fit$convergence$warnings <- "iteration limit reached"
  d <- pk_diag_convergence(fit)
  expect_identical(d$pass, c(FALSE, TRUE, TRUE))
  expect_identical(d$value[1], 1)
  expect_match(d$note[1], "iteration limit reached")
})

test_that("a Hessian that is not positive definite fails the second check", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  fit$convergence$hessian <- matrix(c(1, 0, 0, -1), 2)
  expect_identical(pk_diag_convergence(fit)$pass, c(TRUE, FALSE, TRUE))
  fit$convergence$hessian <- matrix(c(1, 0, 0, 1e-9), 2)
  expect_identical(pk_diag_convergence(fit)$pass, c(TRUE, FALSE, TRUE))
  fit$convergence$hessian <- matrix(NA_real_, 2, 2)
  d <- pk_diag_convergence(fit)
  expect_identical(d$pass, c(TRUE, FALSE, TRUE))
  expect_true(is.na(d$value[2]))
  fit$convergence$hessian <- NULL
  expect_identical(pk_diag_convergence(fit)$pass, c(TRUE, FALSE, TRUE))
})

test_that("a standard error that is not finite fails the third check, and is counted", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  fit$coefficients$se[2] <- NA_real_
  d <- pk_diag_convergence(fit)
  expect_identical(d$pass, c(TRUE, TRUE, FALSE))
  expect_identical(d$value[3], 1)
})

test_that("a survey where every visit detected the species comes back flagged, not as an error", {
  skip_if_not_installed("unmarked")
  fit <- pk_fit_occupancy(matrix(1L, 20, 4), nsim = 0)
  d <- pk_diag_convergence(fit)
  expect_false(all(d$pass))
  expect_true(any(!fit$diagnostics$pass, na.rm = TRUE))
})

test_that("only a fit is accepted", {
  expect_error(pk_diag_convergence(list(model = "occupancy")), "pk_fit_")
  expect_error(pk_diag_convergence(matrix(0, 2, 2)), "pk_fit_")
})

test_that("a fit with no optimiser has the three rows, not run, each saying why", {
  d <- pk_diag_convergence(fit_bare())
  expect_named(d, diag_cols)
  expect_identical(d$check, c("optimiser", "hessian", "standard_errors"))
  expect_identical(d$pass, rep(NA, 3))
  expect_identical(d$value, rep(NA_real_, 3))
  expect_identical(d$limit, c(0, 1e-6, 0))
  expect_identical(d$note, rep("not run: the estimator has no optimiser", 3))
  # the reason is the fit's own, and a fit with an optimiser is read as before
  other <- fit_bare()
  other$convergence$none <- "nothing was searched"
  expect_identical(pk_diag_convergence(other)$note, rep("not run: nothing was searched", 3))
  searched <- fit_bare()
  searched$convergence <- list(code = 0L, hessian = matrix(2, 1, 1), warnings = character())
  expect_identical(pk_diag_convergence(searched)$pass, c(TRUE, TRUE, TRUE))
})

test_that("a check a fit cannot run is not run, says why, and keeps the search's warnings (#95)", {
  # removal searches with stats::optimize(), which returns no convergence code
  y <- matrix(c(30, 15, 8), 10, 3, byrow = TRUE)
  for (fit in list(pk_fit_removal(y, nsim = 0), pk_fit_removal(matrix(c(20, 25, 30), 50, 3, byrow = TRUE), nsim = 0))) {
    d <- pk_diag_convergence(fit)
    expect_identical(d$check, c("optimiser", "hessian", "standard_errors"))
    expect_true(is.na(d$pass[1]) && is.na(d$value[1]))
    expect_identical(d$limit[1], 0)
    expect_identical(d$note[1], "not run: stats::optimize() returns no convergence code")
    # the other two rows read the fit as before
    expect_false(anyNA(d$pass[2:3]))
  }
  # a warning the search raised follows the reason
  fit <- pk_fit_removal(y, nsim = 0)
  fit$convergence$warnings <- "the search said something"
  expect_identical(pk_diag_convergence(fit)$note[1],
                   "not run: stats::optimize() returns no convergence code; the search said something")
  # a fit with neither a code nor a reason still fails the row
  fit$convergence$not_run <- NULL
  d <- pk_diag_convergence(fit)
  expect_false(d$pass[1])
  expect_true(is.na(d$value[1]))
  # overlap's three rows are as they were
  expect_identical(pk_diag_convergence(fit_bare())$note, rep("not run: the estimator has no optimiser", 3))
})

