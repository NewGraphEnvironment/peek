test_that("a simulated survey is a species x units matrix of 0 and 1, with the truth attached", {
  set.seed(1)
  y <- pk_sim_richness(n_species = 12, n_site = 40, p = 0.2)
  expect_true(is.matrix(y))
  expect_identical(dim(y), c(12L, 40L))
  expect_type(y, "integer")
  expect_false(anyNA(y))
  expect_true(all(y %in% 0:1))
  truth <- attr(y, "truth")
  expect_named(truth, c("richness", "richness_sites", "coverage", "psi", "p"))
  expect_identical(truth$richness, 12L)
  # every species is at every site, so every one is at the sampled sites
  expect_identical(truth$richness_sites, 12L)
  expect_identical(truth$psi, rep(1, 12))
  expect_identical(truth$p, rep(0.2, 12))
  # a unit is every visit of every site
  expect_identical(dim(pk_sim_richness(5, n_site = 7, n_visit = 3, psi = 0.5, p = 0.5)), c(5L, 21L))
})

test_that("with every species at every site and one visit, a species is detected in p of the units", {
  set.seed(2)
  p <- c(0.05, 0.2, 0.5, 0.9)
  n <- 4000
  y <- pk_sim_richness(4, n_site = n, p = p)
  # four binomial standard errors either side, for each species
  expect_true(all(abs(rowMeans(y) - p) < 4 * sqrt(p * (1 - p) / n)))
  # and one species' detections say nothing about another's
  expect_lt(abs(stats::cor(y[2, ], y[3, ])), 4 / sqrt(n))
})

test_that("a species is detected only at sites that hold it, in psi of the sites", {
  set.seed(3)
  psi <- c(0.1, 0.4, 0.8)
  n <- 3000
  # detected whenever present, so the three visits to a site say the same thing
  y <- pk_sim_richness(3, n_site = n, n_visit = 3, psi = psi, p = 1)
  site <- array(y, c(3, 3, n))
  expect_true(all(site[, 1, ] == site[, 2, ]))
  expect_true(all(site[, 1, ] == site[, 3, ]))
  held <- site[, 1, ]
  expect_true(all(abs(rowMeans(held) - psi) < 4 * sqrt(psi * (1 - psi) / n)))
  # missed on some visits to a site that holds it, never found at one that does not
  set.seed(4)
  y <- pk_sim_richness(3, n_site = n, n_visit = 3, psi = psi, p = 0.5)
  share <- rowMeans(y)
  # a site's three visits share whether it holds the species, so a site counts once
  expect_true(all(abs(share - psi * 0.5) < 4 * sqrt(psi * 0.5 / n)))
  site <- array(y, c(3, 3, n))
  found <- apply(site, c(1, 3), max)
  # a site that holds a species shows it on one or more of three visits with probability 7/8
  expect_true(all(abs(rowMeans(found) - psi * 7 / 8) < 4 * sqrt(psi / n)))
})

test_that("the truth counts the community, and the species at the sampled sites apart", {
  set.seed(5)
  # the third species is in the community and at none of these sites; the fourth cannot be detected
  y <- pk_sim_richness(4, n_site = 30, n_visit = 2, psi = c(1, 1, 1e-300, 1), p = c(0.5, 0.5, 0.5, 0))
  truth <- attr(y, "truth")
  expect_identical(truth$richness, 3L)
  expect_identical(truth$richness_sites, 2L)
  expect_identical(sum(y[3, ]), 0L)
  expect_identical(sum(y[4, ]), 0L)
  # a species that is nowhere is not in the community
  set.seed(6)
  y <- pk_sim_richness(3, n_site = 30, psi = c(1, 0, 1), p = 0.5)
  expect_identical(attr(y, "truth")$richness, 2L)
  expect_identical(attr(y, "truth")$richness_sites, 2L)
})

test_that("the true coverage is the detected species' share of all expected detections", {
  set.seed(7)
  psi <- c(0.9, 0.5, 0.3, 0.05, 0.02, 0.01)
  p <- c(0.8, 0.5, 0.3, 0.3, 0.2, 0.1)
  y <- pk_sim_richness(6, n_site = 25, n_visit = 2, psi = psi, p = p)
  seen <- rowSums(y) > 0
  # the survey missed something, or the test would hold for a coverage always 1
  expect_false(all(seen))
  expect_equal(attr(y, "truth")$coverage, sum((psi * p)[seen]) / sum(psi * p), tolerance = 1e-12)
  # every species detected: nothing is left to find
  set.seed(8)
  y <- pk_sim_richness(3, n_site = 50, p = 0.9)
  expect_identical(attr(y, "truth")$coverage, 1)
  # nothing detected: none of it is covered
  y <- pk_sim_richness(3, n_site = 5, psi = 1e-300, p = 0.5)
  expect_identical(attr(y, "truth")$coverage, 0)
  # nothing that could be detected: there is no coverage to speak of
  y <- pk_sim_richness(3, n_site = 5, p = 0)
  expect_identical(attr(y, "truth")$coverage, NA_real_)
  expect_identical(attr(y, "truth")$richness, 0L)
})

test_that("the same seed gives the same survey", {
  set.seed(9)
  a <- pk_sim_richness(20, n_site = 15, n_visit = 4, psi = seq(0.1, 0.9, length.out = 20), p = 0.3)
  set.seed(9)
  b <- pk_sim_richness(20, n_site = 15, n_visit = 4, psi = seq(0.1, 0.9, length.out = 20), p = 0.3)
  expect_identical(a, b)
})

test_that("arguments that make no survey are refused", {
  sim <- function(n_species = 5, n_site = 10, n_visit = 1, psi = 1, p = 0.5) {
    pk_sim_richness(n_species, n_site, n_visit, psi = psi, p = p)
  }
  expect_error(sim(n_species = 0), "`n_species`", fixed = TRUE)
  expect_error(sim(n_species = 2.5), "`n_species`", fixed = TRUE)
  expect_error(sim(n_species = Inf), "`n_species`", fixed = TRUE)
  expect_error(sim(n_site = 0), "`n_site`", fixed = TRUE)
  expect_error(sim(n_site = 10.5), "`n_site`", fixed = TRUE)
  expect_error(sim(n_site = 3e9), "`n_site`", fixed = TRUE)
  expect_error(sim(n_visit = 0), "`n_visit`", fixed = TRUE)
  expect_error(sim(n_visit = 1.5), "`n_visit`", fixed = TRUE)
  expect_error(sim(psi = 1.5), "`psi`", fixed = TRUE)
  expect_error(sim(psi = -0.1), "`psi`", fixed = TRUE)
  expect_error(sim(psi = NA_real_), "`psi`", fixed = TRUE)
  expect_error(sim(psi = c(0.5, 0.4)), "`psi`", fixed = TRUE)
  expect_error(sim(p = 1.5), "`p`", fixed = TRUE)
  expect_error(sim(p = NA_real_), "`p`", fixed = TRUE)
  expect_error(sim(p = c(0.5, 0.4)), "`p`", fixed = TRUE)
  # more cells than a matrix this session should be asked for
  expect_error(sim(n_species = 1e5, n_site = 1e5), "more cells than a matrix can hold", fixed = TRUE)
})
