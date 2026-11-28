test_that("the Wald interval is taken on the logit scale and returned as a probability", {
  w <- peek:::wald_logit(eta = c(0, 2), se_eta = c(0.5, 1), level = 0.95)
  expect_named(w, c("estimate", "se", "lower", "upper"))
  z <- stats::qnorm(0.975)
  expect_equal(w$estimate, stats::plogis(c(0, 2)))
  expect_equal(w$lower, stats::plogis(c(0 - z * 0.5, 2 - z * 1)))
  expect_equal(w$upper, stats::plogis(c(0 + z * 0.5, 2 + z * 1)))
  # the standard error is moved to the probability scale by the delta method
  expect_equal(w$se, c(0.5, 1) * stats::plogis(c(0, 2)) * (1 - stats::plogis(c(0, 2))))
})

test_that("the interval's level sets its width", {
  w95 <- peek:::wald_logit(0.3, 0.4, level = 0.95)
  w80 <- peek:::wald_logit(0.3, 0.4, level = 0.80)
  expect_equal(w95$upper - w95$lower, diff(stats::plogis(0.3 + c(-1, 1) * 1.959964 * 0.4)), tolerance = 1e-6)
  expect_equal(w80$upper - w80$lower, diff(stats::plogis(0.3 + c(-1, 1) * 1.281552 * 0.4)), tolerance = 1e-6)
  expect_lt(w80$upper - w80$lower, w95$upper - w95$lower)
})

test_that("a standard error that is not finite gives an estimate with no interval", {
  w <- peek:::wald_logit(c(1, 1), c(NA, Inf), level = 0.95)
  expect_equal(w$estimate, stats::plogis(c(1, 1)))
  expect_true(all(is.na(w$lower)) && all(is.na(w$upper)))
})

test_that("predict() with no new data returns the estimates row", {
  skip_if_not_installed("unmarked")
  set.seed(21)
  fit <- pk_fit_occupancy(pk_sim_occupancy(80, 4, psi = 0.5, p = 0.5), nsim = 0)
  expect_equal(predict(fit), fit$estimates[1, c("estimate", "se", "lower", "upper")], ignore_attr = TRUE)
  expect_equal(predict(fit, parameter = "p"), fit$estimates[2, c("estimate", "se", "lower", "upper")],
               ignore_attr = TRUE)
})

test_that("predict() at new covariate values matches unmarked's prediction", {
  skip_if_not_installed("unmarked")
  set.seed(22)
  site <- data.frame(elev = stats::rnorm(200), habitat = factor(sample(c("a", "b"), 200, TRUE)))
  y <- pk_sim_occupancy(200, 5, psi = stats::plogis(-0.3 + 0.9 * site$elev), p = 0.45)
  fit <- pk_fit_occupancy(y, psi = ~ elev + habitat, site = site, nsim = 0)
  new <- data.frame(elev = c(-1, 0, 1, 1), habitat = factor(c("a", "a", "a", "b"), levels = c("a", "b")))
  out <- predict(fit, new)
  expect_named(out, c("elev", "habitat", "estimate", "se", "lower", "upper"))
  expect_identical(nrow(out), 4L)

  # an independent search, given the tolerance the fit hands unmarked on a design's form (peek#85)
  m <- unmarked::occu(~1 ~ elev + habitat, unmarked::unmarkedFrameOccu(y = y, siteCovs = site),
                      control = list(reltol = 1e-12, maxit = 1000))
  ref <- unmarked::predict(m, type = "state", newdata = new)
  expect_equal(out$estimate, ref$Predicted, tolerance = 1e-5)
  expect_equal(out$lower, ref$lower, tolerance = 1e-6)
  expect_equal(out$upper, ref$upper, tolerance = 1e-6)
  # a factor given as text is read against the levels the fit saw
  out_chr <- predict(fit, data.frame(elev = 1, habitat = "b"))
  expect_equal(out_chr$estimate, out$estimate[4])
})

test_that("predict() for p uses the visit covariates", {
  skip_if_not_installed("unmarked")
  set.seed(23)
  effort <- matrix(stats::runif(120 * 5, 1, 7), 120, 5)
  y <- pk_sim_occupancy(120, 5, psi = 0.6, p = stats::plogis(-2 + 0.4 * effort))
  fit <- pk_fit_occupancy(y, p = ~effort, visit = list(effort = effort), nsim = 0)
  out <- predict(fit, data.frame(effort = c(1, 7)), parameter = "p")
  b <- fit$coefficients$estimate[fit$coefficients$parameter == "p"]
  expect_equal(out$estimate, stats::plogis(b[1] + b[2] * c(1, 7)))
  expect_lt(out$estimate[1], out$estimate[2])
  # its interval comes from p's own block of the covariance, as unmarked's does
  m <- unmarked::occu(~effort ~ 1, unmarked::unmarkedFrameOccu(y = y, obsCovs = list(effort = effort)),
                      control = list(reltol = 1e-12, maxit = 1000))
  ref <- unmarked::predict(m, type = "det", newdata = data.frame(effort = c(1, 7)))
  expect_equal(out$lower, ref$lower, tolerance = 5e-5)
  expect_equal(out$upper, ref$upper, tolerance = 1e-5)
})

test_that("predict() refuses what it cannot predict from", {
  skip_if_not_installed("unmarked")
  set.seed(24)
  site <- data.frame(elev = stats::rnorm(60))
  fit <- pk_fit_occupancy(pk_sim_occupancy(60, 4, psi = 0.5, p = 0.5), psi = ~elev, site = site, nsim = 0)
  expect_error(predict(fit, data.frame(other = 1)), "elev")
  expect_error(predict(fit, data.frame(elev = NA_real_)), "missing")
  expect_error(predict(fit, data.frame(elev = 1), parameter = "theta"), "psi")
  expect_error(predict(fit, list(elev = 1)), "data frame")
})

test_that("printing a fit shows what was fitted, the estimates and the diagnostics", {
  skip_if_not_installed("unmarked")
  set.seed(25)
  fit <- pk_fit_occupancy(pk_sim_occupancy(80, 4, psi = 0.5, p = 0.5), nsim = 0)
  out <- utils::capture.output(res <- withVisible(print(fit)))
  expect_false(res$visible)
  expect_identical(res$value, fit)
  expect_match(out, "occupancy", all = FALSE)
  expect_match(out, "unmarked", all = FALSE)
  expect_match(out, "80 sites", all = FALSE)
  expect_match(out, "psi", all = FALSE)
  expect_match(out, "Diagnostics", all = FALSE)
})

test_that("predict() with no new data returns the estimates row at a boundary too", {
  skip_if_not_installed("unmarked")
  y <- matrix(0L, 30, 3)
  y[cbind(1:30, rep(1:3, 10))] <- 1L
  fit <- pk_fit_occupancy(y, nsim = 0)
  cols <- c("estimate", "se", "lower", "upper")
  expect_equal(predict(fit), fit$estimates[1, cols], ignore_attr = TRUE)
  expect_true(all(is.na(predict(fit)[c("se", "lower", "upper")])))
  expect_true(all(is.na(predict(fit, level = 0.8)[c("se", "lower", "upper")])))
  # no rows asked for is no rows returned, flagged or not
  y_split <- matrix(rep(c(1L, 0L), each = 40), 80, 4)
  elev <- c(seq(0.1, 4, length.out = 40), seq(-4, -0.1, length.out = 40))
  split <- suppressWarnings(pk_fit_occupancy(y_split, psi = ~elev, site = data.frame(elev = elev), nsim = 0))
  expect_true("psi" %in% split$diagnostics$parameter[!is.na(split$diagnostics$pass) & !split$diagnostics$pass])
  none <- predict(split, data.frame(elev = numeric()))
  expect_named(none, c("elev", "estimate", "se", "lower", "upper"))
  expect_identical(nrow(none), 0L)
  expect_true(all(is.na(predict(split, data.frame(elev = c(-1, 1)))[c("se", "lower", "upper")])))
  expect_equal(predict(fit, parameter = "p"), fit$estimates[2, cols], ignore_attr = TRUE)
})

test_that("predict() judges a prediction stuck at 0 or 1 at the level it is asked for", {
  skip_if_not_installed("unmarked")
  set.seed(27)
  elev <- stats::rnorm(150)
  y <- pk_sim_occupancy(150, 4, psi = stats::plogis(3 * elev), p = 0.5)
  fit <- pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = elev), nsim = 0)
  # a sound fit: at 3 standard deviations occupancy is within 0.01 of 1, with a ratio near 5
  b <- fit$coefficients$estimate[1:2]
  x <- cbind(1, 3)
  ratio <- drop(x %*% b) / sqrt(drop(x %*% fit$vcov[1:2, 1:2] %*% t(x)))
  expect_gt(ratio, stats::qnorm(0.975))
  expect_false(anyNA(predict(fit, data.frame(elev = 3))))
  # asked for an interval wide enough to reach one half, it has none to give
  level <- 2 * stats::pnorm(ratio + 0.1) - 1
  expect_true(is.na(predict(fit, data.frame(elev = 3), level = level)$lower))
  expect_false(is.na(predict(fit, data.frame(elev = 0), level = level)$lower))
})

test_that("predict() takes its own level on a sound fit", {
  skip_if_not_installed("unmarked")
  set.seed(21)
  fit <- pk_fit_occupancy(pk_sim_occupancy(80, 4, psi = 0.5, p = 0.5), nsim = 0)
  wide <- predict(fit)
  narrow <- predict(fit, level = 0.8)
  expect_identical(narrow$estimate, wide$estimate)
  expect_gt(narrow$lower, wide$lower)
  expect_lt(narrow$upper, wide$upper)
})

test_that("a fit carries its unseen states as a named list of tables", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  expect_true("states" %in% names(fit))
  expect_type(fit$states, "list")
  expect_false(is.data.frame(fit$states))
  expect_true(length(fit$states) > 0 && !is.null(names(fit$states)) && all(nzchar(names(fit$states))))
  for (s in fit$states) {
    expect_s3_class(s, "data.frame")
    expect_true(all(c("estimate", "se", "lower", "upper") %in% names(s)))
  }
})

test_that("predict() on a fit with no design says there is nothing to predict", {
  expect_error(predict(fit_bare()), "nothing to predict", fixed = TRUE)
  expect_error(predict(fit_bare(), data.frame(x = 1)), "nothing to predict", fixed = TRUE)
  expect_error(predict(fit_bare(), parameter = "overlap"), "nothing to predict", fixed = TRUE)
})

test_that("printing a fit with no design, coefficient or likelihood shows its estimate and its checks", {
  fit <- fit_bare()
  fit$diagnostics <- rbind(pk_diag_convergence(fit), pk_diag_boundary(fit))
  out <- capture.output(print(fit))
  expect_match(out[1], "<pk_fit> bare", fixed = TRUE)
  expect_true(any(grepl("100 detections a, 80 detections b", out, fixed = TRUE)))
  expect_true(any(grepl("overlap", out, fixed = TRUE)))
  expect_true(any(grepl("3 checks not run", out, fixed = TRUE)))
  expect_true(any(grepl("not run: the estimator has no optimiser", out, fixed = TRUE)))
})
