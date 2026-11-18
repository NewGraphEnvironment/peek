test_that("a simulated survey is a sites x samples x replicates array of 0, 1 and NA, with the truth attached", {
  set.seed(1)
  y <- pk_sim_multiscale(n_site = 30, n_sample = 4, n_replicate = 3, psi = 0.6, theta = 0.5, p = 0.4)
  expect_true(is.array(y))
  expect_identical(dim(y), c(30L, 4L, 3L))
  expect_type(y, "integer")
  expect_true(all(y %in% c(0L, 1L)))
  truth <- attr(y, "truth")
  expect_named(truth, c("psi", "theta", "p", "z", "a"))
  expect_identical(truth$psi, rep(0.6, 30))
  expect_identical(truth$theta, matrix(0.5, 30, 4))
  expect_identical(truth$p, array(0.4, c(30L, 4L, 3L)))
  expect_type(truth$z, "integer")
  expect_length(truth$z, 30)
  expect_type(truth$a, "integer")
  expect_identical(dim(truth$a), c(30L, 4L))
})

test_that("there is no DNA in a sample where the species is absent, and no positive in a sample without DNA", {
  set.seed(2)
  y <- pk_sim_multiscale(300, 4, 3, psi = 0.4, theta = 0.6, p = 0.9)
  truth <- attr(y, "truth")
  expect_gt(sum(truth$z == 0), 0)
  expect_identical(sum(truth$a[truth$z == 0, ]), 0L)
  expect_gt(sum(truth$a[truth$z == 1, ]), 0L)
  positives <- apply(y, c(1, 2), sum)
  expect_gt(sum(truth$a == 0 & truth$z[row(truth$a)] == 1), 0)
  expect_identical(sum(positives[truth$a == 0]), 0L)
  expect_gt(sum(positives[truth$a == 1]), 0L)
})

test_that("occupancy, DNA in a sample and detection come out at the values put in", {
  set.seed(3)
  n <- 8000
  y <- pk_sim_multiscale(n, 3, 2, psi = 0.35, theta = 0.55, p = 0.25)
  truth <- attr(y, "truth")
  # four binomial standard errors either side
  expect_lt(abs(mean(truth$z) - 0.35), 4 * sqrt(0.35 * 0.65 / n))
  held <- truth$a[truth$z == 1, ]
  expect_lt(abs(mean(held) - 0.55), 4 * sqrt(0.55 * 0.45 / length(held)))
  with_dna <- y[rep(truth$a == 1, 2)]
  expect_lt(abs(mean(with_dna) - 0.25), 4 * sqrt(0.25 * 0.75 / length(with_dna)))
})

test_that("psi, theta and p swapped with one another would be noticed", {
  # the three values are far enough apart that any swap moves a rate by 0.3 or more
  set.seed(4)
  y <- pk_sim_multiscale(4000, 3, 2, psi = 0.2, theta = 0.5, p = 0.85)
  truth <- attr(y, "truth")
  expect_lt(mean(truth$z), 0.3)
  share_dna <- mean(truth$a[truth$z == 1, ])
  expect_gt(share_dna, 0.4)
  expect_lt(share_dna, 0.6)
  expect_gt(mean(y[rep(truth$a == 1, 2)]), 0.75)
})

test_that("psi can differ by site, theta by site or by site and sample, and p by replicate or by cell", {
  set.seed(5)
  psi <- rep(c(0, 1), each = 20)
  y <- pk_sim_multiscale(40, 3, 2, psi = psi, theta = 1, p = 1)
  expect_identical(attr(y, "truth")$z, as.integer(psi))
  expect_identical(apply(y, 1, sum), as.integer(6 * psi))

  theta_site <- rep(c(0, 1), each = 20)
  y <- pk_sim_multiscale(40, 3, 2, psi = 1, theta = theta_site, p = 1)
  expect_identical(attr(y, "truth")$theta, matrix(theta_site, 40, 3))
  expect_identical(apply(y, 1, sum), as.integer(6 * theta_site))

  theta_mat <- matrix(c(0, 1, 1), 40, 3, byrow = TRUE)
  y <- pk_sim_multiscale(40, 3, 2, psi = 1, theta = theta_mat, p = 1)
  expect_identical(unname(apply(y, 2, sum)), c(0L, 80L, 80L))

  p_rep <- c(0, 1)
  y <- pk_sim_multiscale(40, 3, 2, psi = 1, theta = 1, p = p_rep)
  expect_identical(unname(apply(y, 3, sum)), c(0L, 120L))
  expect_identical(attr(y, "truth")$p[7, 2, ], p_rep)

  p_cell <- array(0, c(40, 3, 2))
  p_cell[5, 2, 1] <- 1
  y <- pk_sim_multiscale(40, 3, 2, psi = 1, theta = 1, p = p_cell)
  expect_identical(sum(y), 1L)
  expect_identical(y[5, 2, 1], 1L)
})

test_that("sites can have unequal numbers of samples: the slots a site did not take are NA", {
  set.seed(6)
  n_sample <- c(1, 3, 5, 2)
  y <- pk_sim_multiscale(4, n_sample, 2, psi = 1, theta = 1, p = 1)
  expect_identical(dim(y), c(4L, 5L, 2L))
  taken <- apply(!is.na(y), c(1, 2), all)
  expect_identical(rowSums(taken), n_sample)
  # the samples a site took are its first ones
  expect_identical(taken[3, ], rep(TRUE, 5))
  expect_identical(taken[1, ], c(TRUE, rep(FALSE, 4)))
  expect_identical(sum(y, na.rm = TRUE), as.integer(2 * sum(n_sample)))
  # a slot is taken whole or not at all
  expect_true(all(apply(is.na(y), c(1, 2), function(v) all(v) || !any(v))))
})

test_that("replicates not run are NA, at the share asked for", {
  set.seed(7)
  y <- pk_sim_multiscale(500, 4, 5, psi = 0.5, theta = 0.5, p = 0.5, missing = 0.2)
  expect_lt(abs(mean(is.na(y)) - 0.2), 0.02)
  expect_false(anyNA(pk_sim_multiscale(20, 4, 5, psi = 0.5, theta = 0.5, p = 0.5)))
  # the states behind a replicate not run are still part of the truth
  expect_false(anyNA(attr(y, "truth")$z))
  expect_false(anyNA(attr(y, "truth")$a))
})

test_that("the same seed gives the same survey", {
  set.seed(9)
  a <- pk_sim_multiscale(30, c(rep(2, 15), rep(4, 15)), 3, psi = 0.5, theta = 0.6, p = 0.4, missing = 0.1)
  set.seed(9)
  b <- pk_sim_multiscale(30, c(rep(2, 15), rep(4, 15)), 3, psi = 0.5, theta = 0.6, p = 0.4, missing = 0.1)
  expect_identical(a, b)
})

test_that("arguments that make no survey are refused", {
  sim <- function(n_site = 10, n_sample = 3, n_replicate = 2, psi = 0.5, theta = 0.5, p = 0.5, ...) {
    pk_sim_multiscale(n_site, n_sample, n_replicate, psi = psi, theta = theta, p = p, ...)
  }
  expect_error(sim(n_site = 0), "`n_site`", fixed = TRUE)
  expect_error(sim(n_site = 10.5), "`n_site`", fixed = TRUE)
  expect_error(sim(n_sample = 0), "`n_sample`", fixed = TRUE)
  expect_error(sim(n_sample = c(2, 3)), "`n_sample`", fixed = TRUE)
  expect_error(sim(n_sample = c(rep(2, 9), 1.5)), "`n_sample`", fixed = TRUE)
  expect_error(sim(n_replicate = 0), "`n_replicate`", fixed = TRUE)
  expect_error(sim(psi = 1.2), "`psi`", fixed = TRUE)
  expect_error(sim(psi = c(0.2, 0.4)), "`psi`", fixed = TRUE)
  expect_error(sim(psi = NA_real_), "`psi`", fixed = TRUE)
  expect_error(sim(theta = -0.1), "`theta`", fixed = TRUE)
  expect_error(sim(theta = c(0.2, 0.4)), "`theta`", fixed = TRUE)
  expect_error(sim(theta = matrix(0.5, 3, 10)), "`theta`", fixed = TRUE)
  expect_error(sim(p = 1.5), "`p`", fixed = TRUE)
  expect_error(sim(p = c(0.1, 0.2, 0.3)), "`p`", fixed = TRUE)
  expect_error(sim(p = array(0.5, c(10, 2, 3))), "`p`", fixed = TRUE)
  expect_error(sim(missing = 1), "`missing`", fixed = TRUE)
})
