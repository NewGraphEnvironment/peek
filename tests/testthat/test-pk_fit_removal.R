# The removal fit: catches given each site's total carry p, and abundance is the catch over the
# chance of being caught (gate decisions 13, 14, 17 and 18 of #12).

# The log-likelihood of the catches given each site's total, by hand, at p.
loglik_by_hand <- function(y, p) {
  k <- ncol(y)
  pi <- p * (1 - p)^(seq_len(k) - 1)
  cell <- pi / (1 - (1 - p)^k)
  sum(apply(y, 1, function(r) stats::dmultinom(r, prob = cell, log = TRUE)))
}

# A second derivative by central differences.
second_difference <- function(f, x, h = 1e-4) (f(x + h) - 2 * f(x) + f(x - h)) / h^2

test_that("a fit is a pk_fit with p, then abundance at each site, named by the rows of y", {
  set.seed(1)
  y <- pk_sim_removal(12, 3, n_fish = 30, p = 0.5)
  rownames(y) <- paste0("reach_", 1:12)
  fit <- pk_fit_removal(y, nsim = 0)
  expect_s3_class(fit, c("pk_removal", "pk_fit"))
  expect_named(fit$estimates, c("parameter", "site", "estimate", "se", "lower", "upper"))
  expect_identical(fit$estimates$parameter, c("p", rep("N", 12)))
  expect_identical(fit$estimates$site, c(NA, paste0("reach_", 1:12)))
  expect_equal(fit$n, c(sites = 12, passes = 3, fish = sum(y)))
  expect_identical(fit$backend[["package"]], "peek")
  expect_identical(fit$coefficients$parameter, "p")
  expect_identical(dimnames(fit$vcov), list("p:(Intercept)", "p:(Intercept)"))
  unnamed <- pk_fit_removal(unname(y), nsim = 0)
  expect_identical(unnamed$estimates$site, c(NA, as.character(1:12)))
})

test_that("p is where the likelihood of the catches given each site's total is highest", {
  set.seed(2)
  y <- pk_sim_removal(25, 3, n_fish = rep(c(10, 40), length.out = 25), p = 0.45)
  fit <- pk_fit_removal(y, nsim = 0)
  p <- fit$estimates$estimate[1]
  expect_equal(fit$loglik, loglik_by_hand(y, p), tolerance = 1e-10)
  expect_gt(fit$loglik, loglik_by_hand(y, p - 0.005))
  expect_gt(fit$loglik, loglik_by_hand(y, p + 0.005))
  expect_equal(fit$aic, -2 * fit$loglik + 2)
  # the fitted mean pass of capture is the observed one: the model is an exponential family
  k <- ncol(y)
  cell <- p * (1 - p)^(seq_len(k) - 1) / (1 - (1 - p)^k)
  expect_equal(sum(seq_len(k) * cell), sum(y %*% seq_len(k)) / sum(y), tolerance = 1e-8)
})

test_that("abundance is each site's catch over the chance of being caught, never below the catch", {
  set.seed(3)
  y <- pk_sim_removal(20, 4, n_fish = 25, p = 0.4)
  fit <- pk_fit_removal(y, nsim = 0)
  p <- fit$estimates$estimate[1]
  n_rows <- fit$estimates[-1, ]
  total <- rowSums(y)
  expect_equal(n_rows$estimate, unname(total / (1 - (1 - p)^4)))
  expect_equal(fit$fitted$N, n_rows$estimate)
  expect_true(all(n_rows$estimate >= total))
  expect_true(all(n_rows$lower >= total))
  expect_true(all(n_rows$lower <= n_rows$estimate & n_rows$estimate <= n_rows$upper))
  expect_identical(n_rows$lower, round(n_rows$lower))
  expect_identical(n_rows$upper, round(n_rows$upper))
})

test_that("abundance's standard error takes in the fish missed and p's uncertainty; its interval is on log(N - T)", {
  set.seed(4)
  y <- pk_sim_removal(15, 3, n_fish = 40, p = 0.5)
  fit <- pk_fit_removal(y, nsim = 0, level = 0.9)
  b <- fit$coefficients$estimate
  v <- fit$vcov[1, 1]
  p <- plogis(b)
  caught <- 1 - (1 - p)^3
  total <- rowSums(y)
  d_caught <- 3 * p * (1 - p)^3
  se <- sqrt(total * (1 - caught) / caught^2 + (total / caught^2)^2 * d_caught^2 * v)
  n_rows <- fit$estimates[-1, ]
  expect_equal(n_rows$se, unname(se), tolerance = 1e-8)
  # Chao's (1987) interval: log(N - T) taken as normal, widened to whole fish
  missed <- n_rows$estimate - total
  z <- qnorm(0.95)
  spread <- exp(z * sqrt(log(1 + se^2 / missed^2)))
  expect_equal(n_rows$lower, unname(floor(total + missed / spread)))
  expect_equal(n_rows$upper, unname(ceiling(total + missed * spread)))
  # p's own interval is a Wald interval on the logit scale, at the fit's level
  expect_equal(fit$estimates$lower[1], plogis(b - z * sqrt(v)), tolerance = 1e-10)
  expect_equal(fit$estimates$upper[1], plogis(b + z * sqrt(v)), tolerance = 1e-10)
  # the standard error of logit(p) from the curvature of the likelihood
  h <- -second_difference(function(bb) loglik_by_hand(y, plogis(bb)), b)
  expect_equal(v, 1 / h, tolerance = 1e-4)
})

test_that("a narrower level gives narrower intervals", {
  set.seed(5)
  y <- pk_sim_removal(20, 3, n_fish = 40, p = 0.5)
  wide <- pk_fit_removal(y, nsim = 0)
  narrow <- pk_fit_removal(y, nsim = 0, level = 0.8)
  expect_true(all(narrow$estimates$upper - narrow$estimates$lower <= wide$estimates$upper - wide$estimates$lower))
  expect_lt(narrow$estimates$upper[1] - narrow$estimates$lower[1], wide$estimates$upper[1] - wide$estimates$lower[1])
})

test_that("where few fish are missed the interval for abundance stays near the catch", {
  # 40, 4 and 0 at every site: p near 0.92, a fish or two missed a site. A first-order step
  # from N's standard error to the log scale put the upper end at 4,260 here
  fit <- pk_fit_removal(matrix(c(40, 4, 0), 30, 3, byrow = TRUE), nsim = 0)
  n_rows <- fit$estimates[-1, ]
  expect_true(all(n_rows$lower == 44))
  expect_true(all(n_rows$upper <= 48))
  set.seed(15)
  high <- pk_fit_removal(pk_sim_removal(30, 3, n_fish = 40, p = 0.95), nsim = 0)$estimates[-1, ]
  expect_lt(max(high$upper - high$lower), 6)
})

test_that("the interval for abundance can hold 'every fish was caught'", {
  # one fish left in a hundred: the interval's lower end is the catch itself
  y <- matrix(c(70, 21, 6, 2), 30, 4, byrow = TRUE)
  fit <- pk_fit_removal(y, nsim = 0)
  n_rows <- fit$estimates[-1, ]
  expect_true(all(n_rows$lower == rowSums(y)))
})

test_that("a site with no catch has abundance 0 and no interval, and adds nothing to p", {
  set.seed(6)
  y <- pk_sim_removal(20, 3, n_fish = 30, p = 0.5)
  with_empty <- rbind(y, matrix(0L, 3, 3))
  fit <- pk_fit_removal(with_empty, nsim = 0)
  alone <- pk_fit_removal(y, nsim = 0)
  expect_equal(fit$estimates$estimate[1], alone$estimates$estimate[1], tolerance = 1e-8)
  empty <- fit$estimates[22:24, ]
  expect_identical(empty$estimate, c(0, 0, 0))
  expect_true(all(is.na(empty[c("se", "lower", "upper")])))
  expect_true(all(!is.na(fit$estimates$se[2:21])))
})

test_that("predict() returns p, and abundance is read from the estimates", {
  set.seed(7)
  fit <- pk_fit_removal(pk_sim_removal(20, 3, n_fish = 30, p = 0.5), nsim = 0)
  expect_equal(predict(fit)$estimate, fit$estimates$estimate[1])
  expect_equal(predict(fit, data.frame(site = 1:2))$estimate, rep(fit$estimates$estimate[1], 2))
  expect_error(predict(fit, parameter = "N"), "`parameter` must be one of p", fixed = TRUE)
})

test_that("catches that do not fall put p at the edge: flagged, and every abundance loses its interval", {
  y <- matrix(c(5, 6, 7), 10, 3, byrow = TRUE)
  fit <- pk_fit_removal(y, nsim = 19)
  d <- fit$diagnostics
  expect_false(d$pass[d$check == "catch_declines"])
  expect_false(d$pass[d$check == "boundary" & d$parameter == "p"])
  expect_identical(sum(d$check == "boundary"), 1L)
  expect_true(all(is.na(fit$estimates[c("se", "lower", "upper")])))
  expect_true(all(is.na(d$pass[d$check %in% c("gof", "gof_sites")])))
  expect_match(d$note[d$check %in% c("gof", "gof_sites")], "did not fall", fixed = TRUE)
  # every fish on the first pass puts p at the other edge
  y <- matrix(c(12, 0, 0), 10, 3, byrow = TRUE)
  fit <- pk_fit_removal(y, nsim = 0)
  d <- fit$diagnostics
  expect_false(d$pass[d$check == "boundary" & d$parameter == "p"])
  expect_true(all(is.na(fit$estimates$lower)))
})

test_that("a sound survey passes every check", {
  set.seed(8)
  fit <- pk_fit_removal(pk_sim_removal(30, 3, n_fish = 40, p = 0.5), nsim = 19)
  d <- fit$diagnostics
  expect_true(all(d$pass[!is.na(d$pass)]))
  expect_identical(d$check, c(
    "optimiser", "hessian", "standard_errors", "boundary", "sites_with_catch", "catch_declines", "gof", "gof_sites"
  ))
})

test_that("the optimiser row is not run, with its reason, on a catch that fell and on one that rose (#95)", {
  for (y in list(matrix(c(30, 15, 8), 10, 3, byrow = TRUE), matrix(c(20, 25, 30), 50, 3, byrow = TRUE))) {
    fit <- pk_fit_removal(y, nsim = 0)
    expect_null(fit$convergence$code)
    expect_identical(fit$convergence$not_run, c(optimiser = "stats::optimize() returns no convergence code"))
    row <- fit$diagnostics[fit$diagnostics$check == "optimiser", ]
    expect_true(is.na(row$pass))
    expect_match(row$note, "^not run: stats::optimize\\(\\) returns no convergence code")
  }
  # the Hessian and the standard errors are read as before: sound where the catch fell, and the
  # boundary flags the catch that rose
  d <- pk_fit_removal(matrix(c(30, 15, 8), 10, 3, byrow = TRUE), nsim = 0)$diagnostics
  expect_identical(d$pass[d$check %in% c("hessian", "standard_errors")], c(TRUE, TRUE))
})

test_that("input that is not a sites x passes matrix of whole catches is refused", {
  y <- matrix(c(10, 5, 2), 4, 3, byrow = TRUE)
  expect_error(pk_fit_removal(as.data.frame(y)), "`y` must be a numeric matrix", fixed = TRUE)
  expect_error(pk_fit_removal(y[, 1, drop = FALSE]), "two or more passes", fixed = TRUE)
  expect_error(pk_fit_removal(y[0, ]), "at least one site", fixed = TRUE)
  bad <- y
  bad[2, 2] <- NA
  expect_error(pk_fit_removal(bad), "missing catch", fixed = TRUE)
  bad[2, 2] <- -1
  expect_error(pk_fit_removal(bad), "whole numbers", fixed = TRUE)
  bad[2, 2] <- 2.5
  expect_error(pk_fit_removal(bad), "whole numbers", fixed = TRUE)
  bad[2, 2] <- Inf
  expect_error(pk_fit_removal(bad), "whole numbers", fixed = TRUE)
  expect_error(pk_fit_removal(y, level = 1), "`level`", fixed = TRUE)
  expect_error(pk_fit_removal(y, nsim = -1), "`nsim`", fixed = TRUE)
})

# --- Oracles ---------------------------------------------------------------------------

test_that("on one site the fit is Seber's estimator, as FSA computes it, and differs from Zippin's by definition", {
  skip_if_not_installed("FSA")
  for (catch in list(c(60, 20), c(33, 12), c(45, 22, 10), c(20, 12, 8), c(15, 9, 4))) {
    fit <- pk_fit_removal(matrix(catch, 1), nsim = 0)
    method <- if (length(catch) == 2) "Seber2" else "Seber3"
    fsa <- summary(FSA::removal(catch, method = method))
    expect_equal(fit$estimates$estimate[2], fsa["No", "Estimate"], tolerance = 1e-6, info = method)
    expect_equal(fit$estimates$estimate[1], fsa["p", "Estimate"], tolerance = 1e-6, info = method)
  }
  # Zippin's N is the whole number that maximises the likelihood with N a parameter; ours is
  # the catch over the chance of being caught, from the catches given their total. On
  # (45, 22, 10) they are 85 and 86.3: 1.5% apart.
  ours <- pk_fit_removal(matrix(c(45, 22, 10), 1), nsim = 0)$estimates$estimate[2]
  zippin <- summary(FSA::removal(c(45, 22, 10), method = "Zippin"))["No", "Estimate"]
  expect_identical(zippin, 85)
  expect_lt(abs(ours - zippin) / zippin, 0.02)
  # Moran's estimator is the same full likelihood with N continuous (84.66 here), and Carle &
  # Strub weigh it by a prior on p (84): each within 3% of ours.
  expect_equal(summary(FSA::removal(c(45, 22, 10), method = "Moran"))["No", "Estimate"], 84.6558, tolerance = 1e-5)
  expect_identical(summary(FSA::removal(c(45, 22, 10), method = "CarleStrub"))["No", "Estimate"], 84)
  expect_equal(ours, 86.2914, tolerance = 1e-5)
})

test_that("across sites, p and its standard error are multinomPois()'s, and the mean abundance is its lambda", {
  skip_if_not_installed("unmarked")
  set.seed(9)
  for (k in c(3, 4)) {
    y <- pk_sim_removal(25, k, n_fish = stats::rpois(25, 30), p = 0.5)
    fit <- pk_fit_removal(y, nsim = 0)
    um <- suppressWarnings(unmarked::multinomPois(~1 ~ 1, unmarked::unmarkedFrameMPois(y = y, type = "removal")))
    co <- unmarked::coef(um)
    expect_lt(abs(fit$coefficients$estimate - unname(co[2])), 1e-5)
    expect_equal(fit$coefficients$se, unname(sqrt(diag(unmarked::vcov(um)))[2]), tolerance = 1e-4)
    expect_equal(mean(fit$fitted$N), unname(exp(co[1])), tolerance = 1e-5)
  }
})

# --- The checks -------------------------------------------------------------------------

test_that("the sample check counts sites with a catch, and reads the mean pass of capture against the middle pass", {
  # a site whose catch rose, one whose last pass caught as many as its first, and one with none
  y <- rbind(matrix(c(10, 5, 2), 4, 3, byrow = TRUE), c(3, 3, 4), c(5, 1, 5), c(0, 0, 0))
  rows <- diag_sample(pk_fit_removal(y, nsim = 0))
  expect_identical(rows$check, c("sites_with_catch", "catch_declines"))
  expect_identical(rows$value[1], 6)
  expect_equal(rows$value[2], sum(y %*% 1:3) / sum(y))
  expect_identical(rows$limit[2], 2)
  expect_identical(rows$pass, c(TRUE, TRUE))
  expect_identical(
    rows$note[2], "2 of 6 sites with a catch caught as many on the last pass as on the first; 1 caught none"
  )

  none <- diag_sample(pk_fit_removal(matrix(0L, 5, 3), nsim = 0))
  expect_identical(none$pass, c(FALSE, FALSE))
  expect_true(is.na(none$value[2]))
  # a mean pass exactly at the middle is a catch that did not fall
  flat <- diag_sample(pk_fit_removal(matrix(c(4, 4), 6, 2, byrow = TRUE), nsim = 0))
  expect_identical(flat$value[2], 1.5)
  expect_false(flat$pass[2])
})

test_that("the goodness-of-fit statistics: a chi-square of the catch on each pass, pooled and site by site", {
  y <- matrix(c(20, 9, 6, 15, 10, 2, 30, 12, 5), 3, 3, byrow = TRUE)
  fit <- pk_fit_removal(y, nsim = 0)
  p <- fit$fitted$p
  pi <- p * (1 - p)^(0:2)
  expected <- sum(y) * pi / sum(pi)
  expect_equal(fit$fitted$pi, pi)
  stat <- gof_statistic(fit, y, fit$fitted)
  expect_named(stat, c("gof", "gof_sites"))
  expect_equal(stat[["gof"]], sum((colSums(y) - expected)^2 / expected))
  # site by site: each site's catch shared among the passes as the fit expects, by hand for
  # the first site, (20, 9, 6) of 35
  share <- pi / sum(pi)
  first <- sum((c(20, 9, 6) - 35 * share)^2 / (35 * share))
  by_site <- vapply(1:3, function(i) sum((y[i, ] - sum(y[i, ]) * share)^2 / (sum(y[i, ]) * share)), numeric(1))
  expect_equal(by_site[1], first)
  expect_equal(stat[["gof_sites"]], sum(by_site))
  # a site that caught nothing adds nothing, and is not a division by 0
  none <- rbind(y, 0)
  fit0 <- pk_fit_removal(none, nsim = 0)
  sites <- function(x) gof_statistic(fit0, x, fit0$fitted)[["gof_sites"]]
  expect_equal(sites(none), sites(y))
  # with two passes the model fits the pooled catch exactly, so that row is not run; the site by
  # site statistic is not exact there, and runs
  two <- pk_fit_removal(y[, 1:2], nsim = 19)
  stat2 <- gof_statistic(two, two$data$y, two$fitted)
  expect_equal(stat2[["gof"]], 0, tolerance = 1e-8)
  expect_gt(stat2[["gof_sites"]], 0.1)
  row <- two$diagnostics[two$diagnostics$check == "gof", ]
  expect_true(is.na(row$value) && is.na(row$pass))
  expect_match(row$note, "two passes", fixed = TRUE)
  row <- two$diagnostics[two$diagnostics$check == "gof_sites", ]
  expect_false(is.na(row$value))
  expect_match(row$note, "19 simulated surveys", fixed = TRUE)
})

test_that("at two passes the reason the check is not run is true of the fit: the catch is read first (#98)", {
  # where the catch rose or tied the search runs to p's lower edge, so the abundance is where the
  # search stopped; the fitted shares of the two passes are then equal, which matches a tie and
  # not a rise. Only where the catch fell is the fit both inside 0 and 1 and exact on each pass
  rose <- matrix(c(4, 6), 50, 2, byrow = TRUE)
  tied <- matrix(c(5, 5), 50, 2, byrow = TRUE)
  fell <- matrix(c(6, 4), 50, 2, byrow = TRUE)
  for (nsim in c(19, 0)) {
    for (case in list(list(y = rose, why = "did not fall"), list(y = tied, why = "did not fall"),
                      list(y = fell, why = "where the catch fell, the model fits the catch on each pass exactly"))) {
      fit <- pk_fit_removal(case$y, nsim = nsim)
      why <- gof_skip(fit)
      expect_match(why, case$why, fixed = TRUE, info = paste(nsim, case$why))
      row <- fit$diagnostics[fit$diagnostics$check == "gof", ]
      expect_true(is.na(row$value) && is.na(row$pass))
      expect_identical(row$note, if (nsim) paste0("not run: ", unname(why)) else "not run (nsim = 0)")
      # where the catch did not fall, the reason is the fit's, and the site by site row is not
      # run either; where it fell, the reason is the pooled row's alone
      expect_identical(is.null(names(why)), case$why == "did not fall", info = case$why)
      sites <- fit$diagnostics[fit$diagnostics$check == "gof_sites", ]
      expect_identical(is.na(sites$value), nsim == 0 || case$why == "did not fall", info = paste(nsim, case$why))
    }
  }
  # the fit that rose expects equal catches, not the catch on each pass
  fit <- pk_fit_removal(rose, nsim = 0)
  expect_equal(sum(rose) * fit$fitted$pi / sum(fit$fitted$pi), c(250, 250), tolerance = 1e-3)
})

test_that("a simulated survey has the data's shape and comes from the fitted abundance and p", {
  set.seed(10)
  fit <- pk_fit_removal(pk_sim_removal(40, 3, n_fish = 50, p = 0.3), nsim = 0)
  set.seed(11)
  sims <- replicate(200, gof_simulate(fit), simplify = FALSE)
  expect_identical(dim(sims[[1]]), c(40L, 3L))
  expect_null(attr(sims[[1]], "truth"))
  total <- Reduce(`+`, lapply(sims, rowSums)) / 200
  caught <- 1 - (1 - fit$fitted$p)^3
  expect_lt(max(abs(total - round(fit$fitted$N) * caught)), 2)
  refit <- gof_refit(fit, sims[[1]])
  expect_named(refit, c("p", "N", "pi"))
  expect_equal(refit$p, pk_fit_removal(sims[[1]], nsim = 0)$fitted$p)
})

test_that("the same seed gives the same goodness-of-fit p-value", {
  set.seed(12)
  y <- pk_sim_removal(30, 3, n_fish = 40, p = 0.5)
  set.seed(13)
  a <- pk_fit_removal(y, nsim = 49)$diagnostics
  set.seed(13)
  b <- pk_fit_removal(y, nsim = 49)$diagnostics
  expect_identical(a$value[a$check == "gof"], b$value[b$check == "gof"])
  expect_identical(a$value[a$check == "gof_sites"], b$value[b$check == "gof_sites"])
  expect_false(anyNA(a$value[a$check %in% c("gof", "gof_sites")]))
})

test_that("at many passes and a high p the fish missed are not lost to rounding, and every site keeps its interval", {
  # ten passes at p near 0.98: the share no pass catches is about 1e-17, below where 1 minus it
  # can be told from 1
  y <- matrix(c(98, 2, rep(0, 8)), 3, 10, byrow = TRUE)
  fit <- pk_fit_removal(y, nsim = 0)
  d <- fit$diagnostics
  expect_true(d$pass[d$check == "boundary"])
  n_rows <- fit$estimates[-1, ]
  expect_false(anyNA(n_rows[c("se", "lower", "upper")]))
  expect_true(all(n_rows$lower == 100 & n_rows$upper >= 100 & n_rows$upper <= 101))
})

test_that("at two passes, an abundance past the integer range stops the site by site row too", {
  y <- matrix(c(3e9, 1e9), 2, 2, byrow = TRUE)
  fit <- pk_fit_removal(y, nsim = 9)
  rows <- fit$diagnostics[fit$diagnostics$check %in% c("gof", "gof_sites"), ]
  expect_true(all(is.na(rows$pass)))
  expect_match(rows$note, "beyond the whole numbers", fixed = TRUE)
})

test_that("catches past the integer range are fitted, and the check is skipped where the abundance is past it", {
  y <- matrix(c(3e9, 1e9, 3e8), 2, 3, byrow = TRUE)
  fit <- pk_fit_removal(y, nsim = 9)
  expect_equal(fit$n[["fish"]], 2 * 4.3e9)
  expect_false(anyNA(fit$estimates$estimate))
  rows <- fit$diagnostics[fit$diagnostics$check %in% c("gof", "gof_sites"), ]
  expect_identical(nrow(rows), 2L)
  expect_true(all(is.na(rows$pass)))
  expect_match(rows$note, "beyond the whole numbers", fixed = TRUE)
})
