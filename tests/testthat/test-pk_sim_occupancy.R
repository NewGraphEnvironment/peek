test_that("a simulated survey is a sites x visits matrix of 0, 1 and NA, with the truth attached", {
  set.seed(1)
  y <- pk_sim_occupancy(n_site = 50, n_visit = 4, psi = 0.6, p = 0.3)
  expect_true(is.matrix(y))
  expect_identical(dim(y), c(50L, 4L))
  expect_type(y, "integer")
  expect_true(all(y %in% c(0L, 1L)))
  truth <- attr(y, "truth")
  expect_named(truth, c("psi", "p", "z", "turnover"))
  expect_identical(truth$psi, rep(0.6, 50))
  expect_identical(dim(truth$p), c(50L, 4L))
  expect_identical(dim(truth$z), c(50L, 4L))
  expect_identical(truth$turnover, 0)
})

test_that("nothing is detected where the species is absent", {
  set.seed(2)
  y <- pk_sim_occupancy(200, 5, psi = 0.4, p = 0.9)
  z <- attr(y, "truth")$z
  expect_gt(sum(z == 0), 0)
  expect_identical(sum(y[z == 0]), 0L)
  expect_gt(sum(y[z == 1]), 0L)
})

test_that("occupancy and detection come out at the values put in", {
  set.seed(3)
  n <- 20000
  y <- pk_sim_occupancy(n, 3, psi = 0.35, p = 0.25)
  z <- attr(y, "truth")$z
  # four binomial standard errors either side
  expect_lt(abs(mean(z[, 1]) - 0.35), 4 * sqrt(0.35 * 0.65 / n))
  n_occ <- sum(z == 1)
  expect_lt(abs(mean(y[z == 1]) - 0.25), 4 * sqrt(0.25 * 0.75 / n_occ))
})

test_that("psi and p swapped would be noticed", {
  # the two values are far enough apart that a swap moves each rate by 0.5
  set.seed(4)
  y <- pk_sim_occupancy(5000, 2, psi = 0.2, p = 0.7)
  z <- attr(y, "truth")$z
  expect_lt(mean(z[, 1]), 0.3)
  expect_gt(mean(y[z == 1]), 0.6)
})

test_that("p can differ by visit, and by site and visit", {
  set.seed(5)
  p_visit <- c(0.8, 0.5, 0.2)
  y <- pk_sim_occupancy(20000, 3, psi = 1, p = p_visit)
  expect_lt(max(abs(colMeans(y) - p_visit)), 0.02)
  expect_identical(attr(y, "truth")$p[7, ], p_visit)

  p_mat <- matrix(c(0, 1), 10, 2, byrow = TRUE)
  y <- pk_sim_occupancy(10, 2, psi = 1, p = p_mat)
  expect_identical(unname(y[, 1]), rep(0L, 10))
  expect_identical(unname(y[, 2]), rep(1L, 10))
})

test_that("psi can differ by site", {
  set.seed(6)
  psi <- rep(c(0, 1), each = 25)
  y <- pk_sim_occupancy(50, 3, psi = psi, p = 1)
  expect_identical(attr(y, "truth")$z[, 1], as.integer(psi))
  expect_identical(rowSums(y), 3 * psi)
})

test_that("visits with no effort are NA, at the share asked for", {
  set.seed(7)
  y <- pk_sim_occupancy(2000, 5, psi = 0.5, p = 0.5, missing = 0.2)
  expect_lt(abs(mean(is.na(y)) - 0.2), 0.02)
  expect_false(anyNA(pk_sim_occupancy(20, 5, psi = 0.5, p = 0.5)))
  # the state behind a missing visit is still part of the truth
  expect_false(anyNA(attr(y, "truth")$z))
})

test_that("closure holds unless turnover is asked for", {
  set.seed(8)
  z <- attr(pk_sim_occupancy(500, 6, psi = 0.5, p = 0.5), "truth")$z
  expect_true(all(z == z[, 1]))

  z <- attr(pk_sim_occupancy(5000, 6, psi = 0.3, p = 0.5, turnover = 0.5), "truth")$z
  expect_gt(sum(z != z[, 1]), 0)
  # occupancy at any one visit is still psi
  expect_lt(max(abs(colMeans(z) - 0.3)), 0.03)
  # and more sites are used at some point than are occupied at any one visit
  expect_gt(mean(rowSums(z) > 0), 0.4)
})

test_that("the same seed gives the same survey", {
  set.seed(9)
  a <- pk_sim_occupancy(30, 4, psi = 0.5, p = 0.4, missing = 0.1, turnover = 0.2)
  set.seed(9)
  b <- pk_sim_occupancy(30, 4, psi = 0.5, p = 0.4, missing = 0.1, turnover = 0.2)
  expect_identical(a, b)
})

test_that("arguments that make no survey are refused", {
  expect_error(pk_sim_occupancy(0, 3, psi = 0.5, p = 0.5), "`n_site`", fixed = TRUE)
  expect_error(pk_sim_occupancy(10.5, 3, psi = 0.5, p = 0.5), "`n_site`", fixed = TRUE)
  expect_error(pk_sim_occupancy(10, 0, psi = 0.5, p = 0.5), "`n_visit`", fixed = TRUE)
  expect_error(pk_sim_occupancy(10, 3, psi = 1.2, p = 0.5), "`psi`", fixed = TRUE)
  expect_error(pk_sim_occupancy(10, 3, psi = c(0.2, 0.4), p = 0.5), "`psi`", fixed = TRUE)
  expect_error(pk_sim_occupancy(10, 3, psi = NA_real_, p = 0.5), "`psi`", fixed = TRUE)
  expect_error(pk_sim_occupancy(10, 3, psi = 0.5, p = -0.1), "`p`", fixed = TRUE)
  expect_error(pk_sim_occupancy(10, 3, psi = 0.5, p = c(0.1, 0.2)), "`p`", fixed = TRUE)
  expect_error(pk_sim_occupancy(10, 3, psi = 0.5, p = matrix(0.5, 3, 10)), "`p`", fixed = TRUE)
  expect_error(pk_sim_occupancy(10, 3, psi = 0.5, p = 0.5, missing = 1), "`missing`", fixed = TRUE)
  expect_error(pk_sim_occupancy(10, 3, psi = 0.5, p = 0.5, turnover = 2), "`turnover`", fixed = TRUE)
})
