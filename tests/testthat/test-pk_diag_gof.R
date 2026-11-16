# The chi-square of MacKenzie and Bailey (2004), worked by hand for a survey small enough to
# write out: observed and expected counts of each detection history.
test_that("the chi-square matches a hand calculation, two visits and nothing missing", {
  y <- rbind(c(1L, 1L), c(1L, 0L), c(1L, 0L), c(0L, 1L), c(0L, 0L), c(0L, 0L), c(0L, 0L), c(0L, 0L))
  psi <- 0.6
  p <- 0.5
  # expected count of a history h at 8 sites: 8 * (psi * P(h | present) + (1 - psi) * [h = 00])
  e <- 8 * c(`11` = psi * p * p, `10` = psi * p * (1 - p), `01` = psi * (1 - p) * p,
             `00` = psi * (1 - p)^2 + (1 - psi))
  o <- c(`11` = 1, `10` = 2, `01` = 1, `00` = 4)
  by_hand <- sum((o - e)^2 / e)
  got <- peek:::occupancy_chisq(y, psi = rep(psi, 8), p = matrix(p, 8, 2))
  expect_equal(got, by_hand)
})

test_that("a history nobody showed still counts, by its expected number", {
  # no site has history 11, so its whole expected count is added
  y <- rbind(c(1L, 0L), c(0L, 1L), c(0L, 0L), c(0L, 0L))
  psi <- 0.5
  p <- 0.4
  e <- 4 * c(`10` = psi * p * (1 - p), `01` = psi * (1 - p) * p, `00` = psi * (1 - p)^2 + (1 - psi),
             `11` = psi * p * p)
  o <- c(`10` = 1, `01` = 1, `00` = 2, `11` = 0)
  expect_equal(peek:::occupancy_chisq(y, rep(psi, 4), matrix(p, 4, 2)), sum((o - e)^2 / e))
})

test_that("sites are compared within those visited on the same occasions", {
  # three sites visited twice, two sites visited on the first occasion only
  y <- rbind(c(1L, 0L), c(0L, 0L), c(0L, 0L), c(1L, NA), c(0L, NA))
  psi <- 0.5
  p <- 0.4
  e2 <- 3 * c(`10` = psi * p * (1 - p), `00` = psi * (1 - p)^2 + (1 - psi), `11` = psi * p * p,
              `01` = psi * (1 - p) * p)
  o2 <- c(`10` = 1, `00` = 2, `11` = 0, `01` = 0)
  e1 <- 2 * c(`1` = psi * p, `0` = psi * (1 - p) + (1 - psi))
  o1 <- c(`1` = 1, `0` = 1)
  by_hand <- sum((o2 - e2)^2 / e2) + sum((o1 - e1)^2 / e1)
  expect_equal(peek:::occupancy_chisq(y, rep(psi, 5), matrix(p, 5, 2)), by_hand)
})

test_that("probabilities that differ by site and visit are used site by site", {
  y <- rbind(c(1L, 0L), c(0L, 0L))
  psi <- c(0.9, 0.2)
  p <- rbind(c(0.7, 0.3), c(0.5, 0.5))
  p10 <- psi * p[, 1] * (1 - p[, 2])
  p00 <- psi * (1 - p[, 1]) * (1 - p[, 2]) + (1 - psi)
  e <- c(sum(p10), sum(p00))
  rest <- 2 - sum(e)
  by_hand <- sum((c(1, 1) - e)^2 / e) + rest
  expect_equal(peek:::occupancy_chisq(y, psi, p), by_hand)
})

test_that("the check returns one row, with the p-value and what it was made from", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  set.seed(51)
  d <- pk_diag_gof(fit, nsim = 19)
  expect_named(d, diag_cols)
  expect_identical(d$check, "gof")
  expect_identical(d$limit, 0.05)
  # with 19 simulated surveys the p-value is a whole number of twentieths
  expect_equal(d$value * 20, round(d$value * 20))
  expect_true(d$value >= 1 / 20 && d$value <= 1)
  expect_identical(d$pass, d$value >= 0.05)
  expect_match(d$note, "19 simulated surveys")
  expect_match(d$note, "chi-square")
  expect_match(d$note, "c-hat")
})

test_that("the same seed gives the same p-value", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  set.seed(52)
  a <- pk_diag_gof(fit, nsim = 19)
  set.seed(52)
  b <- pk_diag_gof(fit, nsim = 19)
  expect_identical(a, b)
})

test_that("a check that is not run is a row that says so", {
  skip_if_not_installed("unmarked")
  d <- pk_diag_gof(fit_plain(), nsim = 0)
  expect_identical(d$check, "gof")
  expect_true(is.na(d$pass))
  expect_true(is.na(d$value))
  expect_match(d$note, "not run")
})

test_that("the significance level can be set, and bad arguments are refused", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  set.seed(53)
  d <- pk_diag_gof(fit, nsim = 19, alpha = 0.2)
  expect_identical(d$limit, 0.2)
  expect_identical(d$pass, d$value >= 0.2)
  expect_error(pk_diag_gof(fit, nsim = -1), "nsim")
  expect_error(pk_diag_gof(fit, nsim = 2.5), "nsim")
  expect_error(pk_diag_gof(fit, alpha = 1.5), "alpha")
  expect_error(pk_diag_gof(list()), "pk_fit_")
})

test_that("a simulated survey has the data's own visits missing, and the check holds its level there", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  set.seed(57)
  y <- pk_sim_occupancy(100, 6, psi = 0.5, p = 0.35, missing = 0.25)
  fit <- pk_fit_occupancy(y, nsim = 0)
  sim <- peek:::gof_simulate(fit)
  expect_identical(is.na(sim), is.na(fit$data$y))
  expect_true(all(sim %in% c(0L, 1L, NA)))
  # Where the model holds, with a quarter of visits missing, the check rejects rarely: 0 to 2
  # of 20 surveys over six seeds. A simulated survey with no visit missing is compared in the
  # wrong groups, and all 20 are rejected. 39 simulated surveys each, so that a p-value can
  # fall below 0.05 at all: with 19 the smallest possible is exactly 0.05.
  n_sim <- 39
  expect_lt(1 / (n_sim + 1), 0.05)
  rejected <- sum(vapply(1:20, function(i) {
    survey <- pk_sim_occupancy(100, 6, psi = 0.5, p = 0.35, missing = 0.25)
    pk_fit_occupancy(survey, nsim = n_sim)$diagnostics$value[9] < 0.05
  }, logical(1)))
  expect_lte(rejected, 6)
})

test_that("data the model cannot have produced are rejected", {
  skip_if_not_installed("unmarked")
  # half the occupied sites are detected at every visit and half almost never: one p cannot fit both
  set.seed(54)
  strong <- peek:::recovery_gof_occupancy()$differs_strongly
  expect_identical(strong$p, c(0.95, 0.05))
  fit <- pk_fit_occupancy(peek:::recovery_gof_simulate(strong), nsim = 0)
  set.seed(55)
  d <- pk_diag_gof(fit, nsim = 99)
  expect_identical(d$pass, FALSE)
  expect_lte(d$value, 0.02)
})

test_that("every fit carries every check, run or not", {
  skip_if_not_installed("unmarked")
  checks <- c("optimiser", "hessian", "standard_errors", "boundary", "boundary", "sites_with_detection",
              "sites_revisited", "visits_without_detection", "gof")
  fit0 <- fit_plain(nsim = 0)
  expect_named(fit0$diagnostics, diag_cols)
  expect_identical(fit0$diagnostics$check, checks)
  expect_identical(sum(is.na(fit0$diagnostics$pass)), 1L)
  expect_true(all(fit0$diagnostics$pass[1:8]))

  set.seed(56)
  fit19 <- fit_plain(nsim = 19)
  expect_identical(fit19$diagnostics$check, checks)
  expect_false(anyNA(fit19$diagnostics$pass))
  expect_match(fit19$diagnostics$note[9], "19 simulated surveys")
  # the default runs it
  expect_identical(formals(pk_fit_occupancy)$nsim, 199)
})

test_that("printing a fit names the checks that failed and counts those not run", {
  skip_if_not_installed("unmarked")
  out <- utils::capture.output(print(pk_fit_occupancy(matrix(0L, 25, 4), nsim = 0)))
  expect_match(out, "failed", all = FALSE)
  expect_match(out, "sites_with_detection", all = FALSE)
  expect_match(out, "1 check not run", all = FALSE)
})
