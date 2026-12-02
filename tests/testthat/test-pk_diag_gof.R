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

test_that("a model with one statistic still has one row, with the p-value it had before a second could be added", {
  skip_if_not_installed("unmarked")
  fit <- fit_plain()
  expect_identical(peek:::gof_checks(fit), "gof")
  set.seed(51)
  d <- pk_diag_gof(fit, nsim = 19)
  # measured on main before #109, at the same seed
  expect_identical(d$value, 0.95)
  expect_identical(d$note, "chi-square 21.9, c-hat 0.74, 19 simulated surveys")
})

test_that("a model with two statistics gets a row for each, from one set of simulated surveys", {
  set.seed(3)
  y <- pk_sim_removal(30, 3, n_fish = 40, p = 0.5)
  fit <- pk_fit_removal(y, nsim = 0)
  expect_identical(peek:::gof_checks(fit), c("gof", "gof_sites"))
  set.seed(4)
  d <- pk_diag_gof(fit, nsim = 49)
  expect_named(d, diag_cols)
  expect_identical(d$check, c("gof", "gof_sites"))
  expect_identical(d$limit, c(0.05, 0.05))
  expect_identical(d$pass, d$value >= 0.05)
  expect_match(d$note, "49 simulated surveys")
  # the pooled row is the one a removal fit had before the second was added, at the same seed
  expect_identical(d$value[1], 0.32)
  expect_identical(d$note[1], "chi-square 1.1, c-hat 1.10, 49 simulated surveys")
  # one bootstrap for both: as many draws as the pooled row alone took
  set.seed(4)
  invisible(pk_diag_gof(fit, nsim = 49))
  after_both <- get(".Random.seed", globalenv())
  set.seed(4)
  for (b in 1:49) invisible(peek:::gof_simulate(fit))
  expect_identical(get(".Random.seed", globalenv()), after_both)
  # each row's p-value is its own statistic's rank among the simulated surveys
  set.seed(4)
  stats <- vapply(1:49, function(b) {
    sim <- peek:::gof_simulate(fit)
    peek:::gof_statistic(fit, sim, peek:::gof_refit(fit, sim))
  }, numeric(2))
  observed <- peek:::gof_statistic(fit, fit$data$y, fit$fitted)
  expect_named(observed, c("gof", "gof_sites"))
  expect_equal(d$value, unname((1 + rowSums(stats >= observed)) / 50))
  # not run at nsim = 0: a row for each, each saying so
  d0 <- pk_diag_gof(fit, nsim = 0)
  expect_identical(d0$check, c("gof", "gof_sites"))
  expect_identical(d0$note, rep("not run (nsim = 0)", 2))
})

test_that("a reason given for one statistic leaves the other running, and a reason for the fit stops both", {
  # with two passes, where the catch fell, the pooled statistic is exact and the other is not
  set.seed(5)
  fit <- pk_fit_removal(pk_sim_removal(30, 2, n_fish = 40, p = 0.5), nsim = 0)
  why <- peek:::gof_skip(fit)
  expect_named(why, "gof")
  set.seed(6)
  before <- get(".Random.seed", globalenv())
  d <- pk_diag_gof(fit, nsim = 19)
  expect_identical(d$check, c("gof", "gof_sites"))
  expect_true(is.na(d$value[1]) && is.na(d$pass[1]))
  expect_identical(d$note[1], paste0("not run: ", why[["gof"]]))
  expect_false(is.na(d$value[2]))
  expect_match(d$note[2], "19 simulated surveys")
  expect_false(identical(get(".Random.seed", globalenv()), before))
  # a catch that did not fall: one reason, and neither row runs or draws a survey
  flat <- pk_fit_removal(matrix(c(5, 6, 7), 10, 3, byrow = TRUE), nsim = 0)
  expect_null(names(peek:::gof_skip(flat)))
  set.seed(7)
  before <- get(".Random.seed", globalenv())
  d <- pk_diag_gof(flat, nsim = 19)
  expect_identical(get(".Random.seed", globalenv()), before)
  expect_identical(d$check, c("gof", "gof_sites"))
  expect_true(all(is.na(d$value)))
  expect_match(d$note, "^not run: the catch did not fall")
})

test_that("a statistic that cannot be computed on a simulated survey loses that survey, and the other keeps it", {
  set.seed(5)
  fit <- pk_fit_removal(pk_sim_removal(30, 3, n_fish = 40, p = 0.5), nsim = 0)
  real <- peek:::gof_statistic
  calls <- 0
  testthat::local_mocked_bindings(gof_statistic = function(fit, y, fitted) {
    calls <<- calls + 1
    value <- real(fit, y, fitted)
    # the site by site statistic cannot be computed on every other simulated survey
    if (calls > 1 && calls %% 2 == 0) value[["gof_sites"]] <- NA_real_
    value
  })
  set.seed(8)
  d <- pk_diag_gof(fit, nsim = 20)
  expect_match(d$note[1], "20 simulated surveys$")
  expect_match(d$note[2], "10 simulated surveys (10 more could not be refitted)", fixed = TRUE)
})

test_that("a reason for a statistic the model does not have is refused", {
  set.seed(5)
  fit <- pk_fit_removal(pk_sim_removal(30, 3, n_fish = 40, p = 0.5), nsim = 0)
  testthat::local_mocked_bindings(gof_skip = function(fit) c(gof_other = "no such statistic"))
  expect_error(pk_diag_gof(fit, nsim = 9), "gof_other")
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
  p_values <- vapply(1:20, function(i) {
    survey <- pk_sim_occupancy(100, 6, psi = 0.5, p = 0.35, missing = 0.25)
    pk_fit_occupancy(survey, nsim = n_sim)$diagnostics$value[9]
  }, numeric(1))
  # visits missing at random are not a stopping rule: the check ran on every survey
  expect_false(anyNA(p_values))
  expect_lte(sum(p_values < 0.05), 6)
})

# The check gives a simulated survey the data's missing visits, so it takes them as fixed
# before the survey. A protocol that stops visiting a site at its first detection breaks that
# (peek#21): the pattern it leaves is that no site was visited after its first detection, and
# some site had an occasion left.
test_that("a stopping rule is read from the history: no visit after any site's first detection", {
  h <- function(...) rbind(...)
  stopped <- peek:::occupancy_stopped
  # each site stops at its first detection; a site with none is visited throughout
  expect_true(stopped(h(c(1L, NA, NA), c(0L, 1L, NA), c(0L, 0L, 1L), c(0L, 0L, 0L))))
  # and still with other visits missing: before a detection, and at a site with none
  expect_true(stopped(h(c(1L, NA, NA), c(NA, 1L, NA), c(0L, NA, 0L))))
  # one site was visited after its first detection
  expect_false(stopped(h(c(1L, NA, NA), c(1L, 0L, NA), c(0L, 0L, 0L))))
  # visited again after a gap, with a second detection
  expect_false(stopped(h(c(1L, NA, 1L), c(0L, 1L, NA))))
  # nothing missing
  expect_false(stopped(h(c(1L, 0L, 1L), c(0L, 0L, 0L))))
  # visits missing only where nothing had been detected
  expect_false(stopped(h(c(0L, NA, NA), c(0L, 0L, 1L), c(0L, 0L, 0L))))
  # no detection at all
  expect_false(stopped(h(c(0L, NA, 0L), c(0L, 0L, NA))))
  # every first detection on the last occasion: no occasion was left to skip
  expect_false(stopped(h(c(0L, 0L, 1L), c(0L, NA, 1L), c(0L, 0L, 0L))))
  # one visit a site
  expect_false(stopped(matrix(c(1L, 0L, 1L), 3, 1)))
  # the smallest history that shows it: one site is enough
  expect_true(stopped(h(c(1L, NA), c(0L, 0L))))
  # a site with no visit at all changes nothing, either way
  expect_true(stopped(h(c(1L, NA), c(NA, NA), c(0L, 0L))))
  expect_false(stopped(h(c(1L, 0L), c(NA, NA), c(0L, 0L))))
})

test_that("where visits stopped at a detection the check is not run, and its row says why", {
  skip_if_not_installed("unmarked")
  stops <- peek:::recovery_gof_occupancy()$stops
  set.seed(58)
  y <- peek:::recovery_gof_simulate(stops)
  expect_true(peek:::occupancy_stopped(y))
  fit <- pk_fit_occupancy(y, nsim = 0)
  expect_match(fit$diagnostics$note[9], "not run (nsim = 0)", fixed = TRUE)

  set.seed(59)
  before <- get(".Random.seed", globalenv())
  d <- pk_diag_gof(fit, nsim = 19)
  # no survey was simulated: the generator is where it was
  expect_identical(get(".Random.seed", globalenv()), before)
  expect_named(d, diag_cols)
  expect_identical(d$check, "gof")
  expect_true(is.na(d$value))
  expect_true(is.na(d$pass))
  expect_identical(d$limit, 0.05)
  expect_match(d$note, "^not run: ")
  expect_match(d$note, "after its first detection", fixed = TRUE)
  expect_match(d$note, "fixed in advance", fixed = TRUE)
  expect_identical(pk_diag_gof(fit, nsim = 19, alpha = 0.2)$limit, 0.2)

  # the same row comes back with the fit, and printing it shows the reason
  checked <- pk_fit_occupancy(y, nsim = 19)
  expect_identical(as.list(checked$diagnostics[9, ]), as.list(d))
  expect_identical(sum(is.na(checked$diagnostics$pass)), 1L)
  out <- utils::capture.output(print(checked))
  expect_match(out, "gof: not run: ", all = FALSE, fixed = TRUE)
  expect_match(out, "1 check not run", all = FALSE, fixed = TRUE)
})

test_that("a fit of any other class has one check, and it applies", {
  expect_null(peek:::gof_skip(structure(list(), class = "pk_fit")))
  expect_identical(peek:::gof_checks(structure(list(), class = "pk_fit")), "gof")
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
