# A von Mises density written out here, so the tests do not read the package's own.
vm_by_hand <- function(x, mu, kappa) exp(kappa * cos(x - mu)) / (2 * pi * besselI(kappa, 0))

test_that("a simulated survey is two vectors of times of day in radians, with the truth attached", {
  set.seed(1)
  a <- list(mu = 0, kappa = 2)
  b <- list(mu = c(1.3, 5), kappa = c(3, 3), weight = c(0.5, 0.5))
  y <- pk_sim_overlap(n_a = 100, n_b = 60, a = a, b = b)
  expect_type(y, "list")
  expect_named(y, c("a", "b"))
  expect_type(y$a, "double")
  expect_length(y$a, 100)
  expect_length(y$b, 60)
  expect_false(anyNA(unlist(y)))
  expect_true(all(unlist(y) >= 0 & unlist(y) < 2 * pi))
  truth <- attr(y, "truth")
  expect_named(truth, c("overlap", "a", "b"))
  expect_identical(truth$a, list(mu = 0, kappa = 2, weight = 1))
  expect_identical(truth$b, list(mu = c(1.3, 5), kappa = c(3, 3), weight = c(0.5, 0.5)))
  expect_true(truth$overlap > 0 && truth$overlap < 1)
})

test_that("each peak comes out at the place and the concentration put in", {
  set.seed(2)
  n <- 20000
  for (kappa in c(0.5, 2, 30)) {
    mu <- 1.2
    x <- pk_sim_overlap(n, 2, a = list(mu = mu, kappa = kappa), b = list(mu = 0, kappa = 1))$a
    a1 <- besselI(kappa, 1) / besselI(kappa, 0)
    a2 <- besselI(kappa, 2) / besselI(kappa, 0)
    a4 <- besselI(kappa, 4) / besselI(kappa, 0)
    # four standard errors either side of the first two trigonometric moments about the peak:
    # the variance of cos(k t) is (1 + A_2k) / 2 - A_k^2, and of sin(t), (1 - A_2) / 2
    expect_lt(abs(mean(cos(x - mu)) - a1), 4 * sqrt(((1 + a2) / 2 - a1^2) / n))
    expect_lt(abs(mean(sin(x - mu))), 4 * sqrt((1 - a2) / 2 / n))
    expect_lt(abs(mean(cos(2 * (x - mu))) - a2), 4 * sqrt(((1 + a4) / 2 - a2^2) / n))
  }
  # no concentration is no peak: every time of day as likely as any other
  u <- pk_sim_overlap(n, 2, a = list(mu = 3, kappa = 0), b = list(mu = 0, kappa = 1))$a
  expect_lt(abs(mean(cos(u))), 4 * sqrt(0.5 / n))
  expect_lt(abs(mean(u < pi) - 0.5), 4 * sqrt(0.25 / n))
})

test_that("a peak's place wraps round midnight", {
  set.seed(3)
  x <- pk_sim_overlap(5000, 2, a = list(mu = -0.2, kappa = 40), b = list(mu = 0, kappa = 1))$a
  expect_true(all(x >= 0 & x < 2 * pi))
  expect_gt(mean(x > 5), 0.5)
  expect_gt(mean(x < 1), 0.05)
  expect_identical(attr(pk_sim_overlap(2, 2, list(mu = -0.2, kappa = 4), list(mu = 7, kappa = 1)), "truth")$a$mu, -0.2)
})

test_that("two peaks are drawn in the shares given", {
  set.seed(4)
  n <- 20000
  # peaks at 06:00 and 18:00, sharp enough that neither reaches the other's half of the day
  x <- pk_sim_overlap(n, 2, a = list(mu = c(pi / 2, 3 * pi / 2), kappa = c(60, 60), weight = c(0.75, 0.25)),
                      b = list(mu = 0, kappa = 1))$a
  expect_lt(abs(mean(x < pi) - 0.75), 4 * sqrt(0.75 * 0.25 / n))
})

test_that("each of two peaks is drawn at its own concentration", {
  set.seed(5)
  n <- 20000
  # a sharp peak at 06:00 and a broad one at 18:00, half the detections each: the afternoon and
  # evening hold half of the broad peak's own half-day share, and next to none of the sharp one
  x <- pk_sim_overlap(n, 2, a = list(mu = c(pi / 2, 3 * pi / 2), kappa = c(60, 1), weight = c(0.5, 0.5)),
                      b = list(mu = 0, kappa = 1))$a
  broad <- stats::integrate(function(t) vm_by_hand(t, 3 * pi / 2, 1), pi, 2 * pi)$value
  expect_lt(broad, 0.9)
  expect_lt(abs(mean(x > pi) - 0.5 * broad), 4 * sqrt(0.25 / n))
})

test_that("the true overlap is the area under the lower of the two densities", {
  sim <- function(a, b) attr(pk_sim_overlap(2, 2, a, b), "truth")$overlap
  night <- list(mu = 0, kappa = 2)
  # the same pattern twice overlaps wholly, exactly, whatever the pattern; sharp peaks at
  # midnight and noon hardly at all
  expect_identical(sim(night, night), 1)
  for (p in peek:::recovery_smoothing_overlap$patterns) expect_identical(sim(p, p), 1)
  expect_lt(sim(list(mu = 0, kappa = 50), list(mu = pi, kappa = 50)), 1e-12)
  expect_equal(sim(list(mu = 0, kappa = 0), list(mu = 2, kappa = 0)), 1, tolerance = 1e-12)
  # against a sum over a finer grid than the package uses, with the density written out here
  dusk <- list(mu = c(1.3, 5), kappa = c(3, 8), weight = c(0.4, 0.6))
  x <- (seq_len(2^18) - 1) * 2 * pi / 2^18
  f <- vm_by_hand(x, 0, 2)
  g <- 0.4 * vm_by_hand(x, 1.3, 3) + 0.6 * vm_by_hand(x, 5, 8)
  by_hand <- sum(pmin(f, g)) * 2 * pi / 2^18
  expect_equal(sim(night, dusk), by_hand, tolerance = 1e-8)
  expect_equal(sim(dusk, night), by_hand, tolerance = 1e-8)
  # moving both patterns by the same time of day leaves it where it was
  moved <- function(p, by) utils::modifyList(p, list(mu = p$mu + by))
  expect_equal(sim(moved(night, 2.5), moved(dusk, 2.5)), by_hand, tolerance = 1e-8)
  # a known answer: one sharp peak against a pair of the same peak, far apart and in equal
  # shares, sits under half of itself
  one <- list(mu = 1, kappa = 80)
  pair <- list(mu = c(1, 4), kappa = c(80, 80), weight = c(0.5, 0.5))
  expect_equal(sim(one, pair), 0.5, tolerance = 1e-8)
})

test_that("the same seed gives the same survey", {
  a <- list(mu = 0, kappa = 2)
  b <- list(mu = c(1.3, 5), kappa = c(3, 3), weight = c(0.5, 0.5))
  set.seed(9)
  first <- pk_sim_overlap(50, 70, a, b)
  set.seed(9)
  second <- pk_sim_overlap(50, 70, a, b)
  expect_identical(first, second)
})

test_that("arguments that make no survey are refused", {
  ok <- list(mu = 0, kappa = 2)
  sim <- function(n_a = 10, n_b = 10, a = ok, b = ok) pk_sim_overlap(n_a, n_b, a, b)
  expect_error(sim(n_a = 0), "`n_a`", fixed = TRUE)
  expect_error(sim(n_a = 2.5), "`n_a`", fixed = TRUE)
  expect_error(sim(n_a = Inf), "`n_a`", fixed = TRUE)
  expect_error(sim(n_b = 0), "`n_b`", fixed = TRUE)
  expect_error(sim(n_b = 3e9), "`n_b`", fixed = TRUE)
  expect_error(sim(a = c(mu = 0, kappa = 2)), "`a`", fixed = TRUE)
  expect_error(sim(a = list(mu = 0)), "`a`", fixed = TRUE)
  expect_error(sim(a = list(mu = 0, kappa = 2, peak = 1)), "`a`", fixed = TRUE)
  expect_error(sim(a = list(mu = NA_real_, kappa = 2)), "`a`", fixed = TRUE)
  expect_error(sim(a = list(mu = 0, kappa = -1)), "`a`", fixed = TRUE)
  expect_error(sim(a = list(mu = 0, kappa = Inf)), "`a`", fixed = TRUE)
  expect_error(sim(a = list(mu = c(0, 1), kappa = 2, weight = c(0.5, 0.5))), "`a`", fixed = TRUE)
  expect_error(sim(a = list(mu = c(0, 1), kappa = c(2, 2))), "`a`", fixed = TRUE)
  expect_error(sim(b = list(mu = c(0, 1), kappa = c(2, 2), weight = c(0.5, 0.6))), "`b`", fixed = TRUE)
  expect_error(sim(b = list(mu = c(0, 1), kappa = c(2, 2), weight = c(1.5, -0.5))), "`b`", fixed = TRUE)
  expect_error(sim(b = list(mu = numeric(), kappa = numeric())), "`b`", fixed = TRUE)
  # a peak too sharp for the true overlap to be integrated is said, not returned wrong
  expect_error(sim(a = list(mu = 1, kappa = 1e9)), "too sharp", fixed = TRUE)
})
