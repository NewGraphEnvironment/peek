test_that("a simulated survey is a sites x passes matrix of whole catches, with the truth attached", {
  set.seed(1)
  y <- pk_sim_removal(n_site = 30, n_pass = 3, n_fish = 40, p = 0.5)
  expect_true(is.matrix(y))
  expect_identical(dim(y), c(30L, 3L))
  expect_type(y, "integer")
  expect_false(anyNA(y))
  expect_true(all(y >= 0L))
  truth <- attr(y, "truth")
  expect_named(truth, c("N", "p"))
  expect_identical(truth$N, rep(40L, 30))
  expect_identical(truth$p, rep(0.5, 3))
})

test_that("no site gives up more fish than it holds, and with p = 1 the first pass takes them all", {
  set.seed(2)
  fish <- rep(c(0, 3, 25, 80), each = 25)
  y <- pk_sim_removal(100, 4, n_fish = fish, p = 0.6)
  expect_true(all(rowSums(y) <= fish))
  expect_identical(unname(rowSums(y)[fish == 0]), rep(0, 25))
  y <- pk_sim_removal(100, 4, n_fish = fish, p = 1)
  expect_identical(y[, 1], as.integer(fish))
  expect_identical(sum(y[, -1]), 0L)
  expect_identical(sum(pk_sim_removal(100, 4, n_fish = fish, p = 0)), 0L)
})

test_that("each pass takes p of the fish still there", {
  set.seed(3)
  n <- 4000
  y <- pk_sim_removal(n, 3, n_fish = 30, p = 0.35)
  left <- cbind(30, 30 - y[, 1], 30 - y[, 1] - y[, 2])
  share <- colSums(y) / colSums(left)
  # four binomial standard errors either side, on each pass
  expect_true(all(abs(share - 0.35) < 4 * sqrt(0.35 * 0.65 / colSums(left))))
})

test_that("p can fall by pass and N can differ by site, and the truth says so", {
  set.seed(4)
  y <- pk_sim_removal(40, 3, n_fish = rep(c(10, 60), each = 20), p = c(1, 0, 0))
  expect_identical(y[, 1], as.integer(rep(c(10, 60), each = 20)))
  expect_identical(attr(y, "truth")$N, as.integer(rep(c(10, 60), each = 20)))
  expect_identical(attr(y, "truth")$p, c(1, 0, 0))

  set.seed(5)
  n <- 4000
  y <- pk_sim_removal(n, 3, n_fish = 50, p = c(0.6, 0.4, 0.2))
  left <- cbind(50, 50 - y[, 1], 50 - y[, 1] - y[, 2])
  share <- colSums(y) / colSums(left)
  expect_true(all(abs(share - c(0.6, 0.4, 0.2)) < 4 * sqrt(c(0.24, 0.24, 0.16) / colSums(left))))
})

test_that("the same seed gives the same survey", {
  set.seed(9)
  a <- pk_sim_removal(30, 3, n_fish = rep(c(20, 40), 15), p = c(0.5, 0.4, 0.3))
  set.seed(9)
  b <- pk_sim_removal(30, 3, n_fish = rep(c(20, 40), 15), p = c(0.5, 0.4, 0.3))
  expect_identical(a, b)
})

test_that("arguments that make no survey are refused", {
  sim <- function(n_site = 10, n_pass = 3, n_fish = 20, p = 0.5) pk_sim_removal(n_site, n_pass, n_fish, p = p)
  expect_error(sim(n_site = 0), "`n_site`", fixed = TRUE)
  expect_error(sim(n_site = 10.5), "`n_site`", fixed = TRUE)
  expect_error(sim(n_site = Inf), "`n_site`", fixed = TRUE)
  expect_error(sim(n_pass = 0), "`n_pass`", fixed = TRUE)
  expect_error(sim(n_pass = 2.5), "`n_pass`", fixed = TRUE)
  expect_error(sim(n_fish = -1), "`n_fish`", fixed = TRUE)
  expect_error(sim(n_fish = 20.5), "`n_fish`", fixed = TRUE)
  expect_error(sim(n_fish = Inf), "`n_fish`", fixed = TRUE)
  expect_error(sim(n_fish = 3e9), "`n_fish`", fixed = TRUE)
  expect_error(sim(n_site = 3e9), "`n_site`", fixed = TRUE)
  expect_error(sim(n_fish = NA_real_), "`n_fish`", fixed = TRUE)
  expect_error(sim(n_fish = c(20, 30)), "`n_fish`", fixed = TRUE)
  expect_error(sim(p = 1.5), "`p`", fixed = TRUE)
  expect_error(sim(p = NA_real_), "`p`", fixed = TRUE)
  expect_error(sim(p = c(0.5, 0.4)), "`p`", fixed = TRUE)
})
