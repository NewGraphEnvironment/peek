tight <- list(reltol = 1e-12, maxit = 1000)

# A penalty on the form's coefficients is free of a covariate's units (owner, 2026-11-28, #70):
# data-raw/recovery_run-penalised.R stands unmarked::occuPEN() in for occu() inside the fit, as
# this does, so its penalty acts on the form's columns, which a rescaling or a shift of a
# covariate leaves where they were (a shift, where the design has an intercept), whether it is a
# site's covariate or a visit's. occuPEN() on the columns as written is the control: there the
# same change of units moves the fit (by 1.4e-3 to 0.19 over eight seeds, where the form's moved
# by at most 2.5e-8, the search's own noise).
test_that("a penalty on the form's coefficients does not depend on a covariate's units", {
  skip_if_not_installed("unmarked")
  calls <- 0L
  # occu()'s own argument names, so the package's call reaches it unchanged
  penalised <- function(formula, data,
                        knownOcc = numeric(0), # nolint: object_name_linter.
                        starts, method = "BFGS", se = TRUE, ...) {
    calls <<- calls + 1L
    a <- c(list(formula = formula, data = data, knownOcc = knownOcc, method = method, lambda = 0.16,
                pen.type = "Bayes"), list(...))
    if (!missing(starts)) a$starts <- starts
    m <- do.call(unmarked::occuPEN, a)
    m@opt$hessian <- stats::optimHess(m@opt$par, m@nllFun)
    m
  }
  set.seed(2)
  celsius <- stats::rnorm(60, 12, 4)
  days <- matrix(sample(1:7, 60 * 4, TRUE), 60)
  y <- pk_sim_occupancy(60, 4, psi = stats::plogis(0.3 + 0.15 * (celsius - 12)), p = 0.3)
  # visits not made, so detection's form is built over the visits made only
  y[sample(length(y), 30)] <- NA
  fit_in <- function(temp, effort = days, penalty = TRUE) {
    fit <- function() {
      pk_fit_occupancy(y, psi = ~temp, p = ~effort, site = data.frame(temp = temp), visit = list(effort = effort),
                       nsim = 0)
    }
    if (penalty) with_mocked_bindings(fit(), occu = penalised, .package = "unmarked") else fit()
  }
  celsius_fit <- fit_in(celsius)
  expect_identical(calls, 2L) # both starts reached occuPEN()
  # the penalty was applied: it moves the fit away from maximum likelihood
  expect_gt(max(abs(celsius_fit$fitted$psi - fit_in(celsius, penalty = FALSE)$fitted$psi)), 1e-3)
  changed <- list(
    tenths = list(celsius * 10, days), fahrenheit = list(celsius * 9 / 5 + 32, days),
    hours = list(celsius, days * 24)
  )
  for (units in changed) {
    other <- fit_in(units[[1]], units[[2]])
    expect_equal(other$fitted$psi, celsius_fit$fitted$psi, tolerance = 1e-6)
    expect_equal(other$fitted$p, celsius_fit$fitted$p, tolerance = 1e-6)
    expect_equal(other$loglik, celsius_fit$loglik, tolerance = 1e-6)
  }
  # the control: occuPEN() on the columns as written, where a change of units moves the fit
  raw <- function(temp) {
    umf <- unmarked::unmarkedFrameOccu(y = y, siteCovs = data.frame(temp = temp), obsCovs = list(days = days))
    m <- unmarked::occuPEN(~days ~ temp, umf, lambda = 0.16, pen.type = "Bayes", control = tight)
    unmarked::predict(m, type = "state")$Predicted
  }
  expect_gt(max(abs(raw(celsius) - raw(celsius * 10))), 1e-4)
  expect_gt(max(abs(raw(celsius) - raw(celsius * 9 / 5 + 32))), 1e-4)
})
