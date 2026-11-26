# The fit is peek's own likelihood. Each test of the numbers compares it with one of two
# things written apart from it: the likelihood as a plain loop over sites and samples, below,
# and unmarked::goccu(), which sums over every pattern of samples and so runs only where
# there are few of them.
sim_survey <- function(n_site = 60, n_sample = 4, n_replicate = 3, psi = 0.6, theta = 0.6, p = 0.5,
                       missing = 0, seed = 11) {
  set.seed(seed)
  pk_sim_multiscale(n_site, n_sample, n_replicate, psi = psi, theta = theta, p = p, missing = missing)
}

# The negative log-likelihood from the model's definition, one site and one sample at a time.
#   psi: one per site; theta: sites x samples; p: sites x samples x replicates
nll_loop <- function(y, psi, theta, p) {
  total <- 0
  for (i in seq_len(dim(y)[1])) {
    site <- 1
    for (t in seq_len(dim(y)[2])) {
      run <- !is.na(y[i, t, ])
      if (!any(run)) next
      shown <- prod(ifelse(y[i, t, run] == 1, p[i, t, run], 1 - p[i, t, run]))
      site <- site * (theta[i, t] * shown + (1 - theta[i, t]) * !any(y[i, t, run] == 1))
    }
    total <- total + log(psi[i] * site + (1 - psi[i]) * !any(y[i, , ] == 1, na.rm = TRUE))
  }
  -total
}
# the same at a fit's own fitted values
nll_fitted <- function(fit) {
  f <- fit$fitted
  nll_loop(fit$data$y, f$psi, f$theta, f$p)
}

# goccu() on the same survey. unmarked lays a survey out as sites x (samples * replicates),
# replicates within a sample, with sample covariates by site then sample and replicate
# covariates by site, then sample, then replicate.
goccu_direct <- function(y, psi = ~1, theta = ~1, p = ~1, site = NULL, sample = NULL, replicate = NULL) {
  d <- dim(y)
  yearly <- if (!is.null(sample)) as.data.frame(lapply(sample, function(m) as.vector(t(m))))
  obs <- if (!is.null(replicate)) as.data.frame(lapply(replicate, function(a) as.vector(aperm(a, c(3, 2, 1)))))
  umf <- unmarked::unmarkedFrameGOccu(
    y = matrix(aperm(unclass(y), c(1, 3, 2)), d[1], d[2] * d[3]), siteCovs = site, yearlySiteCovs = yearly,
    obsCovs = obs, numPrimary = d[2]
  )
  unmarked::goccu(psi, theta, p, data = umf)
}
# peek's likelihood at any parameter vector, for the same survey and formulas
peek_nll <- function(par, y, psi = ~1, theta = ~1, p = ~1, site = NULL, sample = NULL, replicate = NULL) {
  d <- peek:::multiscale_data(y, psi, theta, p, site, sample, replicate)
  peek:::multiscale_nll(par, d, peek:::multiscale_layout(d$y))
}
# The fit against goccu(): the same likelihood at the estimates and at random parameter
# vectors, the same coefficients and the same standard errors. Two optimisers stop at
# slightly different places, so the coefficients agree to 1e-3 of their size and the standard
# errors to 1e-2; the likelihood is one function, and agrees to 1e-9.
expect_goccu <- function(fit, m, ...) {
  # goccu()'s standard errors are read before its likelihood is called anywhere else: calling
  # it moves the place its covariance is taken at
  se <- unname(sqrt(diag(unmarked::vcov(m))))
  testthat::expect_equal(fit$loglik, -m@negLogLike, tolerance = 1e-7)
  testthat::expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-3)
  testthat::expect_equal(fit$coefficients$se, se, tolerance = 1e-2)
  set.seed(20261118)
  k <- nrow(fit$coefficients)
  for (par in c(list(fit$coefficients$estimate), lapply(1:10, function(i) stats::rnorm(k, 0, 1.5)))) {
    testthat::expect_equal(peek_nll(par, ...), m@nllFun(par), tolerance = 1e-9)
  }
}

test_that("a constant fit returns psi, theta and p with intervals, at the top of the likelihood", {
  y <- sim_survey()
  fit <- pk_fit_multiscale(y, nsim = 0)
  expect_s3_class(fit, c("pk_multiscale", "pk_fit"), exact = TRUE)
  expect_identical(fit$model, "multiscale")
  expect_identical(fit$backend[["package"]], "peek")
  expect_identical(fit$backend[["version"]], as.character(utils::packageVersion("peek")))

  est <- fit$estimates
  expect_s3_class(est, "data.frame")
  expect_named(est, c("parameter", "estimate", "se", "lower", "upper"))
  expect_identical(est$parameter, c("psi", "theta", "p"))
  expect_true(all(est$lower < est$estimate & est$estimate < est$upper))
  expect_identical(fit$n, c(sites = 60L, samples = 240L, replicates = 720L, detections = sum(y)))

  # the log-likelihood is the loop's, and no nearby value of any estimate does better
  expect_equal(fit$loglik, -nll_loop(y, fit$fitted$psi, fit$fitted$theta, fit$fitted$p), tolerance = 1e-10)
  for (i in 1:3) {
    for (step in c(-0.01, 0.01)) {
      near <- est$estimate
      near[i] <- near[i] + step
      there <- nll_loop(y, rep(near[1], 60), matrix(near[2], 60, 4), array(near[3], dim(y)))
      expect_gt(there, -fit$loglik)
    }
  }
})

test_that("the three estimates come out near the values a large survey was drawn from", {
  fit <- pk_fit_multiscale(sim_survey(n_site = 400, psi = 0.3, theta = 0.55, p = 0.8), nsim = 0)
  # far enough apart that an estimate under the wrong name is 0.25 or more off
  expect_equal(fit$estimates$estimate, c(0.3, 0.55, 0.8), tolerance = 0.15)
})

test_that("the estimates are on the probability scale, not the logit scale", {
  fit <- pk_fit_multiscale(sim_survey(n_site = 150, psi = 0.3, theta = 0.3, p = 0.3), nsim = 0)
  # logit(0.3) is -0.85: an estimate left on the logit scale is negative
  expect_true(all(fit$estimates$estimate > 0 & fit$estimates$estimate < 1))
  expect_true(all(fit$coefficients$estimate < 0))
})

test_that("the interval is the level asked for", {
  y <- sim_survey()
  fit95 <- pk_fit_multiscale(y, nsim = 0)
  fit80 <- pk_fit_multiscale(y, level = 0.8, nsim = 0)
  expect_true(all(with(fit80$estimates, upper - lower) < with(fit95$estimates, upper - lower)))
  co <- fit80$coefficients
  expect_equal(fit80$estimates$lower, stats::plogis(co$estimate - stats::qnorm(0.9) * co$se), tolerance = 1e-10)
  expect_equal(fit80$estimates$upper, stats::plogis(co$estimate + stats::qnorm(0.9) * co$se), tolerance = 1e-10)
  expect_equal(co$upper, co$estimate + stats::qnorm(0.9) * co$se, tolerance = 1e-10)
  expect_identical(fit80$level, 0.8)
})

test_that("the likelihood is the loop's at any parameter values, with covariates and missing data", {
  set.seed(12)
  y <- pk_sim_multiscale(25, c(rep(2, 10), rep(5, 15)), 4, psi = 0.6, theta = 0.6, p = 0.5, missing = 0.15)
  site <- data.frame(elev = stats::rnorm(25))
  sample <- list(litres = matrix(stats::runif(125, 0.5, 2), 25, 5))
  replicate <- list(dilution = array(stats::rnorm(500), dim(y)))
  d <- peek:::multiscale_data(y, ~elev, ~ litres + elev, ~ dilution + litres, site, sample, replicate)
  layout <- peek:::multiscale_layout(d$y)
  expect_identical(lengths(d$index), c(psi = 2L, theta = 3L, p = 3L))
  for (i in 1:10) {
    par <- stats::rnorm(8, 0, 1.2)
    psi <- stats::plogis(par[1] + par[2] * site$elev)
    theta <- stats::plogis(par[3] + par[4] * sample$litres + par[5] * site$elev)
    p <- stats::plogis(par[6] + par[7] * replicate$dilution + par[8] * rep(sample$litres, 4))
    expect_equal(peek:::multiscale_nll(par, d, layout), nll_loop(y, psi, theta, p), tolerance = 1e-10)
    # the gradient is the slope of that likelihood, coefficient by coefficient
    slope <- vapply(seq_along(par), function(k) {
      step <- replace(numeric(8), k, 1e-5)
      (peek:::multiscale_nll(par + step, d, layout) - peek:::multiscale_nll(par - step, d, layout)) / 2e-5
    }, numeric(1))
    expect_equal(peek:::multiscale_gradient(par, d, layout), slope, tolerance = 1e-6)
  }
})

test_that("the likelihood stays a number where a probability is as good as 0 or 1", {
  y <- sim_survey(n_site = 20)
  d <- peek:::multiscale_data(y, ~1, ~1, ~1, NULL, NULL, NULL)
  layout <- peek:::multiscale_layout(d$y)
  for (par in list(c(40, 40, 40), c(-40, -40, -40), c(40, -40, 40), c(-40, 40, -40))) {
    expect_true(is.finite(peek:::multiscale_nll(par, d, layout)))
    expect_true(all(is.finite(peek:::multiscale_gradient(par, d, layout))))
  }
})

test_that("replicates not run and samples not taken are left out", {
  y <- sim_survey(missing = 0.25)
  y[5, 2, ] <- NA
  fit <- pk_fit_multiscale(y, nsim = 0)
  expect_identical(fit$n[["replicates"]], sum(!is.na(y)))
  expect_identical(fit$n[["samples"]], sum(apply(!is.na(y), c(1, 2), any)))
  expect_equal(fit$loglik, -nll_fitted(fit), tolerance = 1e-10)
  expect_true(all(is.na(fit$fitted$theta[5, 2]), is.na(fit$fitted$p[is.na(y)]), !anyNA(fit$fitted$p[!is.na(y)])))
  # a sample no site took and a replicate no sample ran add nothing
  wider <- array(NA_integer_, dim(y) + c(0L, 2L, 1L))
  wider[, 1:4, 1:3] <- y
  again <- pk_fit_multiscale(wider, nsim = 0)
  expect_equal(again$coefficients$estimate, fit$coefficients$estimate, tolerance = 1e-10)
  expect_identical(again$n, fit$n)
})

test_that("a site covariate on psi is fitted, and the headline row is psi at the mean of the design", {
  set.seed(13)
  site <- data.frame(elev = stats::rnorm(200), habitat = factor(sample(c("a", "b", "c"), 200, TRUE)))
  y <- pk_sim_multiscale(200, 4, 3, psi = stats::plogis(0.2 + 1.1 * site$elev), theta = 0.6, p = 0.6)
  fit <- pk_fit_multiscale(y, psi = ~ elev + habitat, site = site, nsim = 0)
  co <- fit$coefficients
  expect_named(co, c("parameter", "term", "estimate", "se", "lower", "upper"))
  expect_identical(co$parameter, c(rep("psi", 4), "theta", "p"))
  expect_identical(co$term, c("(Intercept)", "elev", "habitatb", "habitatc", "(Intercept)", "(Intercept)"))
  x <- stats::model.matrix(~ elev + habitat, site)
  expect_equal(fit$fitted$psi, unname(stats::plogis(drop(x %*% co$estimate[1:4]))), tolerance = 1e-10)
  expect_equal(fit$estimates$estimate[1], stats::plogis(sum(colMeans(x) * co$estimate[1:4])), tolerance = 1e-10)
  expect_equal(fit$loglik, -nll_fitted(fit), tolerance = 1e-10)
  # the slope the survey was drawn from is inside its interval, and a slope of none is not
  expect_true(co$lower[2] < 1.1 && 1.1 < co$upper[2])
  expect_gt(co$lower[2], 0)
})

test_that("a sample covariate on theta and a replicate covariate on p are each fitted where they belong", {
  set.seed(14)
  litres <- matrix(stats::runif(150 * 4, 0.5, 2), 150, 4)
  method <- array(rep(c("pcr", "seine"), each = 600), c(150, 4, 2))
  y <- pk_sim_multiscale(150, 4, 2, psi = 0.6, theta = stats::plogis(-1.5 + 1.6 * litres), p = c(0.8, 0.3))
  fit <- pk_fit_multiscale(
    y, theta = ~litres, p = ~method, sample = list(litres = litres), replicate = list(method = method), nsim = 0
  )
  co <- fit$coefficients
  expect_identical(co$parameter, c("psi", "theta", "theta", "p", "p"))
  expect_identical(co$term, c("(Intercept)", "(Intercept)", "litres", "(Intercept)", "methodseine"))
  expect_equal(fit$fitted$theta, stats::plogis(co$estimate[2] + co$estimate[3] * litres), tolerance = 1e-10)
  expect_equal(fit$fitted$p[, , 1], matrix(stats::plogis(co$estimate[4]), 150, 4), tolerance = 1e-10)
  expect_equal(fit$fitted$p[, , 2], matrix(stats::plogis(co$estimate[4] + co$estimate[5]), 150, 4), tolerance = 1e-10)
  expect_equal(fit$loglik, -nll_fitted(fit), tolerance = 1e-10)
  expect_true(co$lower[3] < 1.6 && 1.6 < co$upper[3])
  # the two methods, each near the value it was drawn from
  each <- stats::predict(fit, data.frame(method = c("pcr", "seine")), parameter = "p")
  expect_equal(each$estimate, c(0.8, 0.3), tolerance = 0.15)
  expect_true(all(each$lower < c(0.8, 0.3) & c(0.8, 0.3) < each$upper))
})

test_that("theta can use a site covariate, and p a site, a sample and a replicate covariate together", {
  set.seed(15)
  site <- data.frame(shade = stats::rbinom(80, 1, 0.5))
  sample <- list(litres = matrix(stats::runif(240, 0.5, 2), 80, 3))
  replicate <- list(dilution = array(stats::rnorm(720), c(80, 3, 3)))
  y <- pk_sim_multiscale(80, 3, 3, psi = 0.7, theta = 0.6, p = 0.5)
  fit <- pk_fit_multiscale(
    y, theta = ~ shade + litres, p = ~ shade + litres + dilution, site = site, sample = sample,
    replicate = replicate, nsim = 0
  )
  co <- fit$coefficients
  expect_identical(
    co$term, c("(Intercept)", "(Intercept)", "shade", "litres", "(Intercept)", "shade", "litres", "dilution")
  )
  b <- co$estimate
  theta <- stats::plogis(b[2] + b[3] * site$shade + b[4] * sample$litres)
  p <- stats::plogis(b[5] + b[6] * site$shade + b[7] * rep(sample$litres, 3) + b[8] * replicate$dilution)
  expect_equal(fit$fitted$theta, theta, tolerance = 1e-10)
  expect_equal(fit$fitted$p, array(p, c(80, 3, 3)), tolerance = 1e-10)
  expect_equal(fit$loglik, -nll_loop(y, rep(stats::plogis(b[1]), 80), theta, array(p, c(80, 3, 3))), tolerance = 1e-10)
})

test_that("data that are not a survey are refused", {
  y <- sim_survey(n_site = 20)
  expect_error(pk_fit_multiscale(y[, , 1], nsim = 0), "sites x samples x replicates array", fixed = TRUE)
  expect_error(pk_fit_multiscale(as.vector(y), nsim = 0), "sites x samples x replicates array", fixed = TRUE)
  expect_error(pk_fit_multiscale(y + 1L, nsim = 0), "0, 1")
  expect_error(pk_fit_multiscale(y * 0.5, nsim = 0), "0, 1")
  expect_error(pk_fit_multiscale(array(NA_integer_, c(4, 3, 2)), nsim = 0), "no replicate that was run", fixed = TRUE)
  expect_error(pk_fit_multiscale(y, level = 1.5, nsim = 0), "level")
  expect_error(pk_fit_multiscale(y, nsim = -1), "nsim")
})

test_that("covariates that do not line up with the survey are refused", {
  y <- sim_survey(n_site = 20)
  m <- matrix(1, 20, 4)
  a <- array(1, c(20, 4, 3))
  expect_error(pk_fit_multiscale(y, psi = ~elev, nsim = 0), "not a column of `site`", fixed = TRUE)
  expect_error(pk_fit_multiscale(y, psi = ~elev, site = list(elev = 1:20), nsim = 0), "data frame")
  expect_error(
    pk_fit_multiscale(y, psi = ~elev, site = data.frame(elev = 1:19), nsim = 0),
    "(20), not 19", fixed = TRUE
  )
  expect_error(
    pk_fit_multiscale(y, psi = ~elev, site = data.frame(elev = c(NA, 2:20)), nsim = 0),
    "`site` has a missing value in a covariate the model uses", fixed = TRUE
  )
  expect_error(
    pk_fit_multiscale(y, theta = ~x, sample = list(x = matrix(1, 20, 3)), nsim = 0),
    "20 x 4 matrix", fixed = TRUE
  )
  expect_error(pk_fit_multiscale(y, theta = ~x, sample = list(x = a), nsim = 0), "20 x 4 matrix", fixed = TRUE)
  expect_error(
    pk_fit_multiscale(y, theta = ~x, sample = list(m), nsim = 0),
    "`sample` must be a named list", fixed = TRUE
  )
  expect_error(
    pk_fit_multiscale(y, theta = ~x, sample = data.frame(x = 1:20), nsim = 0),
    "`sample` must be a named list", fixed = TRUE
  )
  expect_error(pk_fit_multiscale(y, p = ~x, replicate = list(x = m), nsim = 0), "20 x 4 x 3 array", fixed = TRUE)
  expect_error(
    pk_fit_multiscale(y, p = ~x, replicate = list(a), nsim = 0),
    "`replicate` must be a named list", fixed = TRUE
  )
  expect_error(
    pk_fit_multiscale(y, theta = ~x, site = data.frame(x = 1:20), sample = list(x = m), nsim = 0),
    "more than one of `site`, `sample` and `replicate`: x", fixed = TRUE
  )
  expect_error(
    pk_fit_multiscale(y, p = ~x, sample = list(x = m), replicate = list(x = a), nsim = 0),
    "more than one of `site`, `sample` and `replicate`: x", fixed = TRUE
  )
  holed <- m
  holed[2, 3] <- NA
  expect_error(
    pk_fit_multiscale(y, theta = ~x, sample = list(x = holed), nsim = 0),
    "missing where a sample was taken", fixed = TRUE
  )
  expect_error(
    pk_fit_multiscale(y, p = ~x, sample = list(x = holed), nsim = 0),
    "missing where a sample was taken", fixed = TRUE
  )
  holed <- a
  holed[2, 3, 1] <- NA
  expect_error(
    pk_fit_multiscale(y, p = ~x, replicate = list(x = holed), nsim = 0),
    "missing where a replicate was run", fixed = TRUE
  )
})

test_that("each parameter takes covariates only from its own level and the levels above it", {
  y <- sim_survey(n_site = 20)
  sample <- list(litres = matrix(1, 20, 4))
  replicate <- list(dilution = array(1, c(20, 4, 3)))
  expect_error(
    pk_fit_multiscale(y, psi = ~litres, sample = sample, nsim = 0),
    "`psi` cannot use a sample or replicate covariate: litres", fixed = TRUE
  )
  expect_error(
    pk_fit_multiscale(y, psi = ~dilution, replicate = replicate, nsim = 0),
    "`psi` cannot use a sample or replicate covariate: dilution", fixed = TRUE
  )
  expect_error(
    pk_fit_multiscale(y, theta = ~dilution, replicate = replicate, nsim = 0),
    "`theta` cannot use a replicate covariate: dilution", fixed = TRUE
  )
  expect_error(pk_fit_multiscale(y, theta = ~depth, sample = sample, nsim = 0), "`theta` uses depth", fixed = TRUE)
  expect_error(
    pk_fit_multiscale(y, p = ~depth, sample = sample, replicate = replicate, nsim = 0),
    "`p` uses depth", fixed = TRUE
  )
})

test_that("a covariate may be missing where there is no data, and a value there changes nothing", {
  set.seed(16)
  y <- pk_sim_multiscale(60, c(rep(2, 30), rep(4, 30)), 3, psi = 0.6, theta = 0.6, p = 0.5, missing = 0.2)
  taken <- apply(!is.na(y), c(1, 2), any)
  litres <- matrix(stats::runif(240, 0.5, 2), 60, 4)
  dilution <- array(stats::rnorm(720), dim(y))
  crew <- matrix(sample(c("a", "b"), 240, TRUE), 60, 4)
  fit <- pk_fit_multiscale(
    y, theta = ~ litres + crew, p = ~ poly(dilution, 2) + scale(litres),
    sample = list(litres = litres, crew = crew), replicate = list(dilution = dilution), nsim = 0
  )
  # missing where nothing was looked at
  holed <- list(litres = litres, crew = crew, dilution = dilution)
  holed$litres[!taken] <- NA
  holed$crew[!taken] <- NA
  holed$dilution[is.na(y)] <- NA
  expect_gt(sum(is.na(holed$litres)), 0)
  expect_gt(sum(is.na(holed$dilution)), 0)
  again <- pk_fit_multiscale(
    y, theta = ~ litres + crew, p = ~ poly(dilution, 2) + scale(litres),
    sample = holed[c("litres", "crew")], replicate = holed["dilution"], nsim = 0
  )
  expect_identical(again$coefficients, fit$coefficients)
  # any value there, a level no sample taken has included: scale() and poly() are worked out
  # from the data alone, and a level with nothing to estimate it is not a coefficient
  wild <- holed
  wild$litres[!taken] <- 1e6
  wild$crew[!taken] <- "nobody"
  wild$dilution[is.na(y)] <- -1e6
  again <- pk_fit_multiscale(
    y, theta = ~ litres + crew, p = ~ poly(dilution, 2) + scale(litres),
    sample = wild[c("litres", "crew")], replicate = wild["dilution"], nsim = 0
  )
  expect_identical(again$coefficients, fit$coefficients)
  theta_terms <- again$coefficients$term[again$coefficients$parameter == "theta"]
  expect_identical(theta_terms, c("(Intercept)", "litres", "crewb"))
})

test_that("scale() in a formula is that of the data the fit keeps, checked by hand", {
  set.seed(17)
  y <- pk_sim_multiscale(80, 4, 3, psi = 0.6, theta = 0.6, p = 0.5, missing = 0.2)
  y[1:10, 3:4, ] <- NA
  taken <- apply(!is.na(y), c(1, 2), any)
  litres <- matrix(stats::runif(320, 0.5, 2), 80, 4)
  litres[!taken] <- 50
  by_hand <- (litres - mean(litres[taken])) / stats::sd(litres[taken])
  fit <- pk_fit_multiscale(y, theta = ~ scale(litres), sample = list(litres = litres), nsim = 0)
  hand <- pk_fit_multiscale(y, theta = ~z, sample = list(z = by_hand), nsim = 0)
  # Two searches, on columns that agree to their last places and no further. Where each stops
  # is its own, so they are held to 1e-6, not to 1e-8: moved by 1 to 60 units in the last
  # place, the hand-scaled column put the two more than 1e-8 apart in over half of 60 tries
  # (peek#68's third review). The defects this test is for move a coefficient by 0.004 or more.
  expect_equal(fit$coefficients$estimate, hand$coefficients$estimate, tolerance = 1e-6)
  # for p the data are the replicates run, so a sample's value counts once for each
  run_in <- apply(!is.na(y), c(1, 2), sum)
  weighted <- rep(litres, run_in)
  by_hand <- (litres - mean(weighted)) / stats::sd(weighted)
  fit <- pk_fit_multiscale(y, p = ~ scale(litres), sample = list(litres = litres), nsim = 0)
  hand <- pk_fit_multiscale(y, p = ~z, sample = list(z = by_hand), nsim = 0)
  expect_equal(fit$coefficients$estimate, hand$coefficients$estimate, tolerance = 1e-6)
})

test_that("a site with no sample is left out, with a warning, and its covariates with it", {
  set.seed(19)
  site <- data.frame(elev = stats::rnorm(50), habitat = sample(c("pool", "riffle"), 50, TRUE))
  litres <- matrix(stats::runif(200, 0.5, 2), 50, 4)
  y <- pk_sim_multiscale(50, 4, 3, psi = stats::plogis(0.3 + site$elev), theta = 0.6, p = 0.5, missing = 0.1)
  gone <- c(4, 17, 50)
  y[gone, , ] <- NA
  site$elev[4] <- NA
  expect_warning(
    fit <- pk_fit_multiscale(
      y, psi = ~ elev + habitat, theta = ~litres, site = site, sample = list(litres = litres), nsim = 0
    ),
    "3 sites with no sample left out of the fit"
  )
  expect_warning(one <- pk_fit_multiscale(y[-c(17, 50), , ], nsim = 0), "1 site with no sample left out of the fit")
  expect_identical(one$n[["sites"]], 47L)
  kept <- site[-gone, ]
  direct <- pk_fit_multiscale(
    y[-gone, , ], psi = ~ elev + habitat, theta = ~litres, site = kept, sample = list(litres = litres[-gone, ]),
    nsim = 0
  )
  expect_identical(fit$coefficients, direct$coefficients)
  expect_identical(fit$n[["sites"]], 47L)
  expect_length(fit$fitted$psi, 47)
  expect_identical(dim(fit$fitted$theta), c(47L, 4L))
  expect_identical(dim(fit$fitted$p), c(47L, 4L, 3L))
  expect_identical(fit$data$y, y[-gone, , ], ignore_attr = TRUE)
  expect_identical(fit$data$rows, setdiff(1:50, gone))
  # a level of a factor that only a site with no sample has is not a coefficient
  site$habitat <- factor(replace(site$habitat, 17, "bog"))
  expect_true("bog" %in% levels(site$habitat))
  bog <- suppressWarnings(pk_fit_multiscale(y, psi = ~habitat, site = site, nsim = 0))
  expect_identical(bog$coefficients$term[bog$coefficients$parameter == "psi"], c("(Intercept)", "habitatriffle"))
})

test_that("a covariate may have any name, and members the model does not use are left alone", {
  set.seed(18)
  site <- data.frame(row = stats::rnorm(80), site = sprintf("s%03d", 1:80), id = sprintf("s%03d", 1:80))
  spare <- matrix(NA_real_, 80, 4)
  y <- pk_sim_multiscale(80, 4, 3, psi = stats::plogis(site$row), theta = 0.6, p = 0.5)
  expect_no_warning(
    fit <- pk_fit_multiscale(
      y, psi = ~row, theta = ~row, p = ~sample, site = site,
      sample = list(spare = spare, sample = matrix(stats::rnorm(320), 80, 4)), nsim = 0
    )
  )
  expect_identical(fit$coefficients$term, c("(Intercept)", "row", "(Intercept)", "row", "(Intercept)", "sample"))
  expect_equal(unname(fit$designs$psi$x_mean), c(1, mean(site$row)))
  expect_named(fit$data$sample, "sample")
  expect_named(fit$data$site, "row")
})

test_that("a formula that gives no number, no term, or a model other than the one written is refused", {
  y <- sim_survey(n_site = 30)
  site <- data.frame(x = c(0, rep(1, 29)), g = rep(1:6, 5))
  litres <- matrix(c(0, rep(1, 119)), 30, 4)
  expect_error(
    pk_fit_multiscale(y, psi = ~ log(x), site = site, nsim = 0),
    "formula for `psi` gives a value that is not finite where there is data", fixed = TRUE
  )
  expect_error(
    pk_fit_multiscale(y, theta = ~ log(litres), sample = list(litres = litres), nsim = 0),
    "formula for `theta` gives a value that is not finite where there is data", fixed = TRUE
  )
  expect_error(
    pk_fit_multiscale(y, p = ~ log(litres), sample = list(litres = litres), nsim = 0),
    "formula for `p` gives a value that is not finite where there is data", fixed = TRUE
  )
  expect_error(pk_fit_multiscale(y, psi = ~0, nsim = 0), "formula for `psi` has no term to estimate", fixed = TRUE)
  expect_error(pk_fit_multiscale(y, theta = ~0, nsim = 0), "formula for `theta` has no term to estimate", fixed = TRUE)
  expect_error(pk_fit_multiscale(y, p = ~0, nsim = 0), "formula for `p` has no term to estimate", fixed = TRUE)
  for (k in c("psi", "theta", "p")) {
    expect_error(
      do.call(pk_fit_multiscale, c(list(y, site = site, nsim = 0), stats::setNames(list(~ x + offset(g)), k))),
      paste0("formula for `", k, "` has an offset"), fixed = TRUE
    )
    expect_error(
      do.call(pk_fit_multiscale, c(list(y, site = site, nsim = 0), stats::setNames(list(~ x + (1 | g)), k))),
      paste0("formula for `", k, "` has a `|`"), fixed = TRUE
    )
    expect_error(
      do.call(pk_fit_multiscale, c(list(y, nsim = 0), stats::setNames(list(y ~ 1), k))),
      paste0("`", k, "` must be a one-sided formula"), fixed = TRUE
    )
  }
})

test_that("the fit carries its log-likelihood and AIC", {
  set.seed(21)
  site <- data.frame(elev = stats::rnorm(150))
  y <- pk_sim_multiscale(150, 4, 3, psi = stats::plogis(1.5 * site$elev), theta = 0.6, p = 0.6)
  fit0 <- pk_fit_multiscale(y, nsim = 0)
  fit1 <- pk_fit_multiscale(y, psi = ~elev, site = site, nsim = 0)
  expect_equal(fit0$aic, -2 * fit0$loglik + 2 * 3)
  expect_equal(fit1$aic, -2 * fit1$loglik + 2 * 4)
  # a covariate the data were drawn from improves the fit
  expect_lt(fit1$aic, fit0$aic)
})

test_that("predict() gives each parameter at covariate values, as the coefficients have it", {
  set.seed(22)
  site <- data.frame(elev = stats::rnorm(120))
  litres <- matrix(stats::runif(480, 0.5, 2), 120, 4)
  y <- pk_sim_multiscale(
    120, 4, 3, psi = stats::plogis(0.8 * site$elev), theta = stats::plogis(-1 + 1.2 * litres), p = 0.6
  )
  fit <- pk_fit_multiscale(
    y, psi = ~elev, theta = ~ poly(litres, 2), site = site, sample = list(litres = litres), nsim = 0
  )
  b <- fit$coefficients$estimate
  at <- stats::predict(fit, data.frame(elev = c(-1, 0, 1)))
  expect_equal(at$estimate, stats::plogis(b[1] + b[2] * c(-1, 0, 1)), tolerance = 1e-10)
  expect_true(all(at$lower < at$estimate & at$estimate < at$upper))
  # poly() is carried to new values: the prediction at a sample's own value is its fitted value
  at <- stats::predict(fit, data.frame(litres = litres[7, 2]), parameter = "theta")
  expect_equal(at$estimate, fit$fitted$theta[7, 2], tolerance = 1e-10)
  headline <- stats::predict(fit, parameter = "p")
  expect_identical(headline[c("estimate", "se", "lower", "upper")], fit$estimates[3, -1], ignore_attr = TRUE)
  expect_error(stats::predict(fit, data.frame(elev = 0), parameter = "theta"), "no column for litres")
  expect_error(stats::predict(fit, parameter = "phi"), "psi, theta, p")
})

test_that("a parameter on the boundary keeps its estimate and reports no standard error or interval", {
  # DNA in every sample at a site with the species: theta is at 1
  set.seed(23)
  y <- pk_sim_multiscale(60, 4, 4, psi = 0.5, theta = 1, p = 0.9)
  fit <- pk_fit_multiscale(y, nsim = 0)
  est <- fit$estimates
  expect_gt(est$estimate[2], 0.99)
  d <- fit$diagnostics
  expect_identical(d$pass[d$check == "boundary"], c(TRUE, FALSE, TRUE))
  expect_true(all(is.na(est[2, c("se", "lower", "upper")])))
  expect_false(anyNA(est[c(1, 3), ]))
  expect_true(all(is.na(stats::predict(fit, parameter = "theta")[c("se", "lower", "upper")])))
  # the coefficient table keeps what the search returned
  expect_gt(fit$coefficients$estimate[2], 4)
})

test_that("a level of a factor with DNA in every sample is flagged by its fitted values, and loses its own interval", {
  set.seed(24)
  # crew b took the samples at 18 of the 120 sites, and found DNA in every one
  crew <- matrix(rep(c("b", "a"), c(18, 102)), 120, 4)
  y <- pk_sim_multiscale(120, 4, 4, psi = 0.9, theta = ifelse(crew == "a", 0.5, 1), p = 0.9)
  fit <- pk_fit_multiscale(y, theta = ~crew, sample = list(crew = crew), nsim = 0)
  d <- fit$diagnostics
  # the headline row is not at 0 or 1, so it does not see it
  expect_true(all(d$pass[d$check == "boundary"]))
  expect_false(anyNA(fit$estimates))
  expect_false(d$pass[d$check == "boundary_fitted" & d$parameter == "theta"])
  expect_identical(d$parameter[d$check == "boundary_fitted"], "theta")
  each <- stats::predict(fit, data.frame(crew = c("a", "b")), parameter = "theta")
  expect_false(anyNA(each[1, ]))
  expect_gt(each$estimate[2], 0.99)
  expect_true(all(is.na(each[2, c("se", "lower", "upper")])))
})

# What the fit searches on (peek#40): each design of two or more columns on the form
# `design_search()` gives it, with the coefficients and their covariance carried back to the
# design as written. A search on a design as written is made here with optim() on the package's
# own likelihood, the search the fit made before it had a form.
search_written <- function(d, start = NULL) {
  layout <- peek:::multiscale_layout(d$y)
  if (is.null(start)) start <- rep(0, length(unlist(d$index)))
  stats::optim(
    start, peek:::multiscale_nll, peek:::multiscale_gradient, d = d, layout = layout, method = "BFGS",
    hessian = TRUE, control = list(maxit = 1000, reltol = 1e-12)
  )
}

test_that("the form a design is searched on has orthogonal columns of mean square 1, and gives the design back", {
  set.seed(40)
  x <- stats::rnorm(60, 30, 1)
  design <- cbind(`(Intercept)` = 1, x = x, `I(x^2)` = x^2)
  # in a fit's design a row with no data is zero: it stays zero, and is not counted
  rows <- rep(c(TRUE, TRUE, FALSE), 20)
  design[!rows, ] <- 0
  f <- peek:::design_search(design, rows)
  n <- sum(rows)
  expect_identical(dimnames(f$x), dimnames(design))
  expect_equal(unname(crossprod(f$x[rows, ])) / n, diag(3), tolerance = 1e-10)
  expect_identical(unname(f$x[!rows, ]), matrix(0, sum(!rows), 3))
  # the design as written is the form times r, an upper triangle with a positive diagonal
  expect_equal(unname(f$x %*% f$r), unname(design), tolerance = 1e-12)
  expect_identical(f$r[lower.tri(f$r)], rep(0, 3))
  expect_true(all(diag(f$r) > 0))
  # an intercept is the column of ones it was, so a value on the intercept alone, which is all
  # the start taken from the data holds, is the same point on the form
  expect_equal(unname(f$x[rows, 1]), rep(1, n), tolerance = 1e-12)
  expect_equal(f$r[, 1], c(1, 0, 0), tolerance = 1e-12)
  expect_equal(drop(f$r %*% c(0.7, 0, 0)), c(0.7, 0, 0), tolerance = 1e-12)
  # the columns as written move together; the form's do not
  expect_gt(abs(stats::cor(design[rows, 2], design[rows, 3])), 0.999)
  expect_lt(abs(stats::cor(f$x[rows, 2], f$x[rows, 3])), 1e-8)
  # one column is searched as it is, and so are columns that are linearly dependent
  one <- design[, 1, drop = FALSE]
  expect_identical(peek:::design_search(one, rows), list(x = one, r = NULL))
  dependent <- cbind(design[, 1:2], twice = 2 * design[, 2])
  expect_identical(peek:::design_search(dependent, rows), list(x = dependent, r = NULL))
})

test_that("a polynomial of a covariate far from zero is fitted as poly() of it is", {
  # x near 30 and its square move together. Searched on the design as written, the search
  # stops short of the top in these two surveys, and the fit failed its Hessian check with
  # standard errors missing (#40). How far short is not asserted: it turns on the last bits of a
  # matrix product, 0.47 and 0.56 from the worse start on the machine this was written on and
  # 0.47 and 0.08 on the same machine with R's own matrix product.
  for (seed in c(30, 71)) {
    set.seed(seed)
    x <- stats::rnorm(150, 30, 1)
    y <- pk_sim_multiscale(150, 3, 3, psi = stats::plogis(1.5 * (x - 30)), theta = 0.6, p = 0.6)
    site <- data.frame(x = x)
    raw <- pk_fit_multiscale(y, psi = ~ x + I(x^2), site = site, nsim = 0)
    # poly(x, 2) spans the same columns, so the two models have one maximum: found here by a
    # search on poly's own columns, as written
    d_poly <- peek:::multiscale_data(y, ~ poly(x, 2), ~1, ~1, site, NULL, NULL)
    top <- -search_written(d_poly)$value
    expect_lt(abs(raw$loglik - top), 1e-6)
    d_raw <- peek:::multiscale_data(y, ~ x + I(x^2), ~1, ~1, site, NULL, NULL)
    # every check of the search passes, and every coefficient has a standard error
    checks <- raw$diagnostics
    expect_identical(checks$pass[checks$check %in% c("optimiser", "hessian", "standard_errors")], rep(TRUE, 3))
    expect_false(anyNA(raw$coefficients))
    # the log-likelihood is that of the coefficients returned, on the design as written
    written <- peek:::multiscale_nll(raw$coefficients$estimate, d_raw, peek:::multiscale_layout(d_raw$y))
    expect_lt(abs(raw$loglik + written), 1e-8)
    # and the fit says of occupancy at any x what the fit of poly(x, 2) says
    orthogonal <- pk_fit_multiscale(y, psi = ~ poly(x, 2), site = site, nsim = 0)
    at <- data.frame(x = c(28.5, 30, 31.5))
    expect_equal(stats::predict(raw, at), stats::predict(orthogonal, at), tolerance = 1e-6)
    expect_equal(raw$estimates, orthogonal$estimates, tolerance = 1e-6)
    expect_equal(raw$states$site, orthogonal$states$site, tolerance = 1e-6)
  }
})

test_that("the search on a design's form gives the coefficients and covariance of a search on the design as written", {
  # Covariates near zero on a scale near 1: the design as written is searched well, and the
  # two searches must agree. The survey is sparse on purpose: half the sites have two samples
  # and half four, and some replicates were not run, so each of the three designs has its own
  # rows with data, and a form scaled by the wrong ones would show.
  set.seed(41)
  elev <- stats::rnorm(100)
  litres <- matrix(stats::runif(400, 0.5, 2), 100, 4)
  temp <- array(stats::rnorm(1200), c(100, 4, 3))
  y <- pk_sim_multiscale(
    100, rep(c(2L, 4L), 50), 3, psi = stats::plogis(0.6 * elev), theta = stats::plogis(-0.3 + 0.6 * litres),
    p = stats::plogis(0.2 + 0.5 * temp), missing = 0.15
  )
  site <- data.frame(elev = elev)
  fit <- pk_fit_multiscale(
    y, psi = ~elev, theta = ~litres, p = ~temp, site = site, sample = list(litres = litres),
    replicate = list(temp = temp), nsim = 0
  )
  d <- peek:::multiscale_data(y, ~elev, ~litres, ~temp, site, list(litres = litres), list(temp = temp))
  layout <- peek:::multiscale_layout(d$y)
  # of 400 cells about 300 hold a sample taken, and those samples lack some replicates
  expect_lt(sum(layout$taken), 320)
  expect_lt(sum(layout$run), 0.9 * 3 * sum(layout$taken))
  written <- search_written(d)
  expect_lt(abs(fit$loglik + written$value), 1e-8)
  expect_equal(fit$coefficients$estimate, written$par, tolerance = 1e-5)
  expect_equal(unname(fit$vcov), solve(written$hessian), tolerance = 1e-4)
  # The Hessian the fit keeps is the search's, which is what its check reads. With R the three
  # designs' `r` side by side, each from its own rows with data (every site; the samples
  # taken; the replicates run), the Hessian of the design as written is t(R) %*% H %*% R.
  r_all <- diag(6)
  r_all[1:2, 1:2] <- peek:::design_search(d$psi$x, rep(TRUE, 100))$r
  r_all[3:4, 3:4] <- peek:::design_search(d$theta$x, as.vector(layout$taken))$r
  r_all[5:6, 5:6] <- peek:::design_search(d$p$x, as.vector(layout$run))$r
  kept <- fit$convergence$hessian
  expect_equal(t(r_all) %*% kept %*% r_all, written$hessian, tolerance = 1e-4)
  expect_gt(max(abs(kept - written$hessian)), 1)
  # and the check's own number is the smallest eigenvalue of the one kept
  smallest <- min(eigen((kept + t(kept)) / 2, symmetric = TRUE, only.values = TRUE)$values)
  expect_identical(fit$diagnostics$value[fit$diagnostics$check == "hessian"], smallest)
})

test_that("a fit with no covariate is searched as it was, to the last bit", {
  y <- sim_survey(missing = 0.1)
  fit <- pk_fit_multiscale(y, nsim = 0)
  written <- search_written(peek:::multiscale_data(y, ~1, ~1, ~1, NULL, NULL, NULL))
  expect_identical(fit$convergence$start, "default")
  expect_identical(fit$coefficients$estimate, written$par)
  expect_identical(fit$loglik, -written$value)
  expect_identical(fit$convergence$hessian, written$hessian)
  expect_identical(unname(fit$vcov), solve((written$hessian + t(written$hessian)) / 2))
})

test_that("a design whose columns are linearly dependent is searched as written, and fails the checks it failed", {
  y <- sim_survey(n_site = 80, seed = 43)
  set.seed(44)
  site <- data.frame(x = stats::rnorm(80))
  fit <- pk_fit_multiscale(y, psi = ~ x + I(2 * x), site = site, nsim = 0)
  written <- search_written(peek:::multiscale_data(y, ~ x + I(2 * x), ~1, ~1, site, NULL, NULL))
  expect_identical(fit$coefficients$estimate, written$par)
  expect_identical(fit$convergence$hessian, written$hessian)
  checks <- fit$diagnostics
  expect_false(checks$pass[checks$check == "hessian"])
})

test_that("the search from zero is kept unless the one from the data ends more than 0.001 higher", {
  keep <- peek:::multiscale_keep
  # a negative log-likelihood for each search, named for its start
  expect_identical(keep(c(default = 100, data = 100)), "default")
  expect_identical(keep(c(default = 100, data = 99.9995)), "default")
  expect_identical(keep(c(default = 100, data = 99.998)), "data")
  expect_identical(keep(c(default = 100, data = 101)), "default")
  expect_identical(keep(c(default = 100, data = 99.9), margin = 0.5), "default")
  # a search that raised an error is not there to be chosen
  expect_identical(keep(c(data = 100)), "data")
  expect_identical(keep(c(default = 100)), "default")
})

test_that("where the search from the data ends higher, the fit is that search", {
  # DNA in nearly every sample. From zero the search runs theta to 1 and stops there, without
  # converging; from the data it ends 6.2 higher in log-likelihood, at a theta of 0.98, and
  # that fit fails no check. (peek#68's first review found the survey; how often the data's
  # start is kept on such surveys is counted by data-raw/multiscale_starts.R.)
  set.seed(1607)
  y <- pk_sim_multiscale(80, 4, 3, psi = 0.5, theta = 0.997, p = 0.9)
  d <- peek:::multiscale_data(y, ~1, ~1, ~1, NULL, NULL, NULL)
  from_zero <- search_written(d)
  from_data <- search_written(d, peek:::multiscale_start(d, peek:::multiscale_layout(d$y)))
  expect_gt(from_zero$value - from_data$value, 3)
  fit <- pk_fit_multiscale(y, nsim = 0)
  expect_identical(fit$convergence$start, "data")
  expect_identical(fit$coefficients$estimate, from_data$par)
  expect_identical(fit$loglik, -from_data$value)
  expect_identical(fit$convergence$hessian, from_data$hessian)
  expect_identical(fit$convergence$code, 0L)
  checks <- fit$diagnostics
  expect_false(any(!checks$pass, na.rm = TRUE))
  # and where the search from zero ends as high, it is the one kept
  expect_identical(pk_fit_multiscale(sim_survey(missing = 0.1), nsim = 0)$convergence$start, "default")
})

test_that("the start taken from the data is the three shares the data show, on each intercept", {
  y <- sim_survey(n_site = 100, psi = 0.4, theta = 0.7, p = 0.3, missing = 0.1)
  site <- data.frame(elev = stats::rnorm(100))
  d <- peek:::multiscale_data(y, ~elev, ~1, ~1, site, NULL, NULL)
  start <- peek:::multiscale_start(d, peek:::multiscale_layout(d$y))
  positive <- apply(y, c(1, 2), function(v) any(v == 1, na.rm = TRUE))
  detected <- rowSums(positive) > 0
  expect_equal(start[c(1, 3)], stats::qlogis(c(mean(detected), mean(positive[detected, ]))), tolerance = 1e-10)
  in_positive <- y[rep(positive, 3)]
  expect_equal(start[4], stats::qlogis(mean(in_positive, na.rm = TRUE)), tolerance = 1e-10)
  expect_identical(start[2], 0)
  # a share of 0 or 1 is held off the edge, and a part with no intercept starts at zero
  all_in <- array(1L, c(10, 2, 2))
  d <- peek:::multiscale_data(all_in, ~1, ~ 0 + x, ~1, NULL, list(x = matrix(1, 10, 2)), NULL)
  start <- peek:::multiscale_start(d, peek:::multiscale_layout(d$y))
  expect_equal(start, c(stats::qlogis(0.98), 0, stats::qlogis(0.98)))
})

# ---- against unmarked::goccu(), at sample counts it can enumerate ---------------------------

test_that("a constant fit is goccu()'s, at 8 samples", {
  skip_if_not_installed("unmarked")
  y <- sim_survey(n_site = 39, n_sample = 8, n_replicate = 6, psi = 0.5, theta = 0.7, p = 0.8, seed = 31)
  expect_goccu(pk_fit_multiscale(y, nsim = 0), goccu_direct(y), y)
})

test_that("a fit with site, sample and replicate covariates is goccu()'s, at 8 samples", {
  skip_if_not_installed("unmarked")
  set.seed(32)
  site <- data.frame(elev = stats::rnorm(50))
  sample <- list(litres = matrix(stats::runif(400, 0.5, 2), 50, 8))
  replicate <- list(dilution = array(stats::rnorm(1200), c(50, 8, 3)))
  y <- pk_sim_multiscale(
    50, 8, 3, psi = stats::plogis(0.3 + 0.9 * site$elev), theta = stats::plogis(-0.8 + 1.1 * sample$litres),
    p = stats::plogis(0.4 - 0.7 * replicate$dilution)
  )
  fit <- pk_fit_multiscale(y, ~elev, ~litres, ~dilution, site, sample, replicate, nsim = 0)
  m <- goccu_direct(y, ~elev, ~litres, ~dilution, site, sample, replicate)
  expect_goccu(fit, m, y, ~elev, ~litres, ~dilution, site, sample, replicate)
})

test_that("a fit with replicates not run and whole samples not taken is goccu()'s, at 8 samples", {
  skip_if_not_installed("unmarked")
  set.seed(33)
  site <- data.frame(elev = stats::rnorm(45))
  sample <- list(litres = matrix(stats::runif(360, 0.5, 2), 45, 8))
  y <- pk_sim_multiscale(
    45, c(rep(3, 15), rep(8, 30)), 4, psi = stats::plogis(0.3 + 0.9 * site$elev),
    theta = stats::plogis(-0.8 + 1.1 * sample$litres), p = 0.6, missing = 0.15
  )
  y[20, 5, ] <- NA
  expect_gt(sum(!apply(!is.na(y), c(1, 2), any)), 75)
  fit <- pk_fit_multiscale(y, ~elev, ~litres, site = site, sample = sample, nsim = 0)
  m <- goccu_direct(y, ~elev, ~litres, site = site, sample = sample)
  expect_goccu(fit, m, y, ~elev, ~litres, ~1, site, sample)
})

test_that("a constant fit is goccu()'s at 23 samples, where goccu() can run that many", {
  skip_if_not_installed("unmarked")
  # goccu() of unmarked 1.5.2 and before builds every on-off pattern of the samples, 2^23 of
  # them here, and does not finish. Its likelihood after that release is a product, as peek's is.
  skip_if(
    utils::packageVersion("unmarked") <= "1.5.2",
    paste("goccu() of unmarked", utils::packageVersion("unmarked"), "enumerates 2^23 sample patterns")
  )
  set.seed(34)
  n_sample <- rep_len(c(1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18, 20, 23), 39)
  y <- pk_sim_multiscale(39, n_sample, 6, psi = 0.5, theta = 0.75, p = 0.75)
  expect_goccu(pk_fit_multiscale(y, nsim = 0), goccu_direct(y), y)
})

# ---- the two unseen states (peek#20's place for them) ---------------------------------------

# Both states from the model's definition, one site and one sample at a time, at any psi (one
# per site), theta (sites x samples) and p (sites x samples x replicates). `site` is one value
# per site; `sample` is sites x samples, NA where no sample was taken.
states_by_hand <- function(y, psi, theta, p) {
  n_site <- dim(y)[1]
  n_sample <- dim(y)[2]
  site <- numeric(n_site)
  sample <- matrix(NA_real_, n_site, n_sample)
  for (i in seq_len(n_site)) {
    empty <- 1
    for (t in seq_len(n_sample)) {
      run <- !is.na(y[i, t, ])
      if (!any(run)) next
      if (any(y[i, t, run] == 1)) {
        sample[i, t] <- 1
      } else {
        q <- prod(1 - p[i, t, run])
        sample[i, t] <- theta[i, t] * q / (theta[i, t] * q + 1 - theta[i, t])
        empty <- empty * (theta[i, t] * q + 1 - theta[i, t])
      }
    }
    site[i] <- if (any(y[i, , ] == 1, na.rm = TRUE)) 1 else psi[i] * empty / (psi[i] * empty + 1 - psi[i])
    sample[i, ] <- sample[i, ] * site[i]
  }
  list(site = site, sample = sample)
}
# the sample table's rows as a sites x samples matrix of one of its columns
sample_matrix <- function(fit, column = "estimate") {
  s <- fit$states$sample
  out <- matrix(NA_real_, max(fit$data$rows), dim(fit$data$y)[2])
  out[cbind(s$site, s$sample)] <- s[[column]]
  out[fit$data$rows, , drop = FALSE]
}
state_cols <- c("estimate", "se", "lower", "upper")
known_row <- data.frame(estimate = 1, se = 0, lower = 1, upper = 1)
flagged <- function(fit, check = c("boundary", "boundary_fitted")) {
  d <- fit$diagnostics
  unique(d$parameter[d$check %in% check & !is.na(d$pass) & !d$pass])
}
interval <- c("se", "lower", "upper")
# the states as the fit function hands them to the boundary rule, before the rule is applied
states_raw <- function(fit, y, ...) {
  d <- peek:::multiscale_data(y, ...)
  peek:::multiscale_states(d, peek:::multiscale_core(d, d$y, fit$level), fit$level)
}

test_that("the fit has a table for each state: a row per fitted site, and a row per sample taken", {
  y <- sim_survey(n_site = 80, psi = 0.5, theta = 0.5, p = 0.5, missing = 0.1, seed = 41)
  y[7, 3, ] <- NA
  fit <- pk_fit_multiscale(y, nsim = 0)
  expect_named(fit$states, c("site", "sample"))
  s <- fit$states$site
  expect_s3_class(s, "data.frame")
  expect_named(s, c("site", "detected", state_cols))
  # what the fit function handed the boundary rule is not left on either table
  expect_setequal(names(attributes(s)), c("names", "row.names", "class"))
  expect_identical(s$site, seq_len(80))
  expect_type(s$detected, "logical")
  expect_identical(s$detected, apply(y, 1, sum, na.rm = TRUE) > 0)
  expect_true(any(s$detected) && any(!s$detected))
  expect_identical(s[s$detected, state_cols], known_row[rep(1, sum(s$detected)), ], ignore_attr = TRUE)
  u <- s[!s$detected, ]
  expect_true(all(u$lower < u$estimate & u$estimate < u$upper))
  expect_true(all(u$se > 0))
  # four samples with nothing in them leave a site less likely to hold the species than psi says
  expect_true(all(u$estimate < fit$estimates$estimate[1]))

  a <- fit$states$sample
  expect_s3_class(a, "data.frame")
  expect_named(a, c("site", "sample", "detected", state_cols))
  expect_setequal(names(attributes(a)), c("names", "row.names", "class"))
  taken <- apply(!is.na(y), c(1, 2), any)
  expect_false(taken[7, 3])
  # by site, then by sample, and only the samples taken
  expect_identical(nrow(a), sum(taken))
  expect_identical(a$site, t(row(taken))[t(taken)])
  expect_identical(a$sample, t(col(taken))[t(taken)])
  positive <- apply(y, c(1, 2), sum, na.rm = TRUE) > 0
  expect_identical(a$detected, t(positive)[t(taken)])
  expect_identical(a[a$detected, state_cols], known_row[rep(1, sum(a$detected)), ], ignore_attr = TRUE)
  e <- a[!a$detected, ]
  expect_true(all(e$lower < e$estimate & e$estimate < e$upper))
  # an empty sample is less likely to hold the DNA than theta says, at a site with a positive
  # elsewhere, and less likely still at a site with none
  elsewhere <- e$site %in% s$site[s$detected]
  expect_gt(sum(elsewhere), 0)
  expect_gt(sum(!elsewhere), 0)
  expect_true(all(e$estimate[elsewhere] < fit$estimates$estimate[2]))
  expect_lt(max(e$estimate[!elsewhere]), min(e$estimate[elsewhere]))
})

test_that("each state's probability is the model's, by hand, with covariates, missing data and a site left out", {
  set.seed(42)
  site <- data.frame(elev = stats::rnorm(70))
  litres <- matrix(stats::runif(280, 0.5, 2), 70, 4)
  dilution <- array(stats::rnorm(840), c(70, 4, 3))
  y <- pk_sim_multiscale(
    70, c(rep(2, 20), rep(4, 50)), 3, psi = stats::plogis(0.2 + site$elev), theta = stats::plogis(-1.2 + litres),
    p = stats::plogis(-0.3 * dilution), missing = 0.15
  )
  y[11, , ] <- NA
  expect_warning(
    fit <- pk_fit_multiscale(
      y, ~elev, ~litres, ~dilution, site, list(litres = litres), list(dilution = dilution), nsim = 0
    ),
    "1 site with no sample"
  )
  by_hand <- states_by_hand(fit$data$y, fit$fitted$psi, fit$fitted$theta, fit$fitted$p)
  s <- fit$states$site
  # `site` is the row of `y` as it was passed: the site with no sample is a gap, not a shift
  expect_identical(s$site, setdiff(1:70, 11L))
  expect_equal(s$estimate, by_hand$site, tolerance = 1e-10)
  a <- fit$states$sample
  expect_false(11L %in% a$site)
  expect_true(all(a$sample[a$site <= 20] <= 2))
  expect_equal(sample_matrix(fit), by_hand$sample, tolerance = 1e-10)
  # the three kinds of sample are all here, and the two that are estimated differ by site
  some <- a$site %in% s$site[s$detected]
  expect_gt(sum(a$detected), 0)
  expect_gt(sum(!a$detected & some), 0)
  expect_gt(sum(!a$detected & !some), 0)
  expect_gt(stats::sd(s$estimate[!s$detected]), 0.01)
})

test_that("each state's interval is a Wald interval on the logit scale, from the gradient in every coefficient", {
  set.seed(43)
  site <- data.frame(elev = stats::rnorm(60))
  litres <- matrix(stats::runif(240, 0.5, 2), 60, 4)
  dilution <- array(stats::rnorm(720), c(60, 4, 3))
  y <- pk_sim_multiscale(
    60, 4, 3, psi = stats::plogis(0.2 + site$elev), theta = stats::plogis(-1.2 + litres),
    p = stats::plogis(-0.3 * dilution), missing = 0.15
  )
  fit <- pk_fit_multiscale(
    y, ~elev, ~litres, ~dilution, site, list(litres = litres), list(dilution = dilution), nsim = 0
  )
  # the logit of every state as a function of the coefficients, through the designs and the
  # by-hand formula; a known state is left at 0
  index <- split(seq_len(6), rep(1:3, each = 2))
  logit_states <- function(beta) {
    psi <- stats::plogis(drop(fit$designs$psi$x %*% beta[index[[1]]]))
    theta <- matrix(stats::plogis(drop(fit$designs$theta$x %*% beta[index[[2]]])), 60, 4)
    p <- array(stats::plogis(drop(fit$designs$p$x %*% beta[index[[3]]])), c(60, 4, 3))
    by_hand <- states_by_hand(fit$data$y, psi, theta, p)
    a <- fit$states$sample
    out <- c(by_hand$site, by_hand$sample[cbind(a$site, a$sample)])
    ifelse(out == 1, 0, stats::qlogis(out))
  }
  beta <- fit$coefficients$estimate
  h <- 1e-6
  jac <- vapply(seq_along(beta), function(k) {
    step <- replace(numeric(length(beta)), k, h)
    (logit_states(beta + step) - logit_states(beta - step)) / (2 * h)
  }, numeric(60 + nrow(fit$states$sample)))
  se <- sqrt(rowSums((jac %*% fit$vcov) * jac))
  ref <- peek:::wald_logit(logit_states(beta), se, 0.95)
  got <- rbind(fit$states$site[state_cols], fit$states$sample[state_cols])
  u <- !c(fit$states$site$detected, fit$states$sample$detected)
  expect_gt(sum(u[1:60]), 5)
  expect_gt(sum(u[-(1:60)]), 50)
  expect_equal(got$estimate[u], ref$estimate[u], tolerance = 1e-10)
  expect_equal(got$se[u], ref$se[u], tolerance = 1e-5)
  expect_equal(got$lower[u], ref$lower[u], tolerance = 1e-5)
  expect_equal(got$upper[u], ref$upper[u], tolerance = 1e-5)
  # every part's coefficients are in it: an interval from one part's alone is narrower
  for (i in index) {
    alone <- sqrt(rowSums((jac[, i] %*% fit$vcov[i, i]) * jac[, i]))
    expect_true(all(se[u] > alone[u]))
  }
})

test_that("each state's interval is at the fit's level", {
  y <- sim_survey(n_site = 80, psi = 0.5, theta = 0.5, p = 0.5, seed = 44)
  for (table in c("site", "sample")) {
    s95 <- pk_fit_multiscale(y, nsim = 0)$states[[table]]
    s80 <- pk_fit_multiscale(y, nsim = 0, level = 0.8)$states[[table]]
    u <- !s95$detected
    expect_identical(s80$estimate, s95$estimate)
    expect_identical(s80$se, s95$se)
    eta <- stats::qlogis(s95$estimate[u])
    se_eta <- s95$se[u] / (s95$estimate[u] * (1 - s95$estimate[u]))
    expect_equal(s80$lower[u], stats::plogis(eta - stats::qnorm(0.9) * se_eta), tolerance = 1e-8)
    expect_equal(s80$upper[u], stats::plogis(eta + stats::qnorm(0.9) * se_eta), tolerance = 1e-8)
    expect_true(all(s80$upper[u] - s80$lower[u] < s95$upper[u] - s95$lower[u]))
  }
})

test_that("with no covariance, a state that is estimated has its probability and no interval", {
  y <- sim_survey(n_site = 80, psi = 0.5, theta = 0.5, p = 0.5, seed = 44)
  d <- peek:::multiscale_data(y, ~1, ~1, ~1, NULL, NULL, NULL)
  core <- peek:::multiscale_core(d, d$y, 0.95)
  with <- peek:::multiscale_states(d, core, 0.95)
  core$vcov <- NULL
  without <- peek:::multiscale_states(d, core, 0.95)
  for (table in c("site", "sample")) {
    u <- !with[[table]]$detected
    expect_identical(without[[table]]$estimate, with[[table]]$estimate)
    expect_false(anyNA(with[[table]][u, interval]))
    expect_true(all(is.na(without[[table]][u, interval])))
    expect_identical(without[[table]][!u, ], with[[table]][!u, ], ignore_attr = TRUE)
  }
})

test_that("where the boundary check flags a parameter, an estimated state keeps its probability and no interval", {
  # DNA in nearly every sample at a site with the species, and that is well measured: theta is
  # within 0.01 of 1, so its boundary row fails, and nothing is stuck
  set.seed(47)
  y <- pk_sim_multiscale(800, 6, 4, psi = 0.5, theta = 0.997, p = 0.5)
  fit <- pk_fit_multiscale(y, nsim = 0)
  expect_identical(flagged(fit), "theta")
  raw <- states_raw(fit, y, ~1, ~1, ~1, NULL, NULL, NULL)
  limit <- stats::qnorm(0.975)
  for (table in c("site", "sample")) {
    s <- fit$states[[table]]
    u <- !s$detected
    expect_gt(sum(u), 10)
    # as computed each has an interval, and by the stuck rule alone each would keep it
    expect_false(anyNA(raw[[table]][u, interval]))
    own <- peek:::fitted_ratio(attr(raw[[table]], "link")$eta, attr(raw[[table]], "link")$se, 0.01)
    behind <- peek:::fitted_ratio(attr(raw[[table]], "inputs")$eta, attr(raw[[table]], "inputs")$se, 0.01)
    expect_false(any(own[u] < limit, na.rm = TRUE))
    expect_false(any(behind < limit, na.rm = TRUE))
    # the fit reports none, and keeps the values; a known state keeps what it has
    expect_true(all(is.na(s[u, interval])))
    expect_identical(s$estimate, raw[[table]]$estimate)
    expect_identical(unique(s[!u, state_cols]), known_row, ignore_attr = TRUE)
  }
})

test_that("a fitted value that is stuck takes the interval of the states computed from it, and no others", {
  # crew b took the samples at 18 of the 120 sites and found DNA in every one where the
  # species was: theta for crew b is fitted at 1 and not pinned down
  set.seed(24)
  crew <- matrix(rep(c("b", "a"), c(18, 102)), 120, 4)
  y <- pk_sim_multiscale(120, 4, 4, psi = 0.8, theta = ifelse(crew == "a", 0.5, 1), p = 0.9)
  fit <- pk_fit_multiscale(y, theta = ~crew, sample = list(crew = crew), nsim = 0)
  expect_length(flagged(fit, "boundary"), 0)
  expect_identical(flagged(fit, "boundary_fitted"), "theta")
  s <- fit$states$site
  u <- !s$detected
  crew_b <- s$site <= 18
  expect_gt(sum(u & crew_b), 1)
  expect_gt(sum(u & !crew_b), 5)
  # a site crew b sampled is computed from the stuck theta; a site crew a sampled is not
  expect_true(all(is.na(s[u & crew_b, interval])))
  expect_false(anyNA(s[u & !crew_b, interval]))
  expect_false(anyNA(s$estimate))
  a <- fit$states$sample
  e <- !a$detected
  expect_true(all(is.na(a[e & a$site <= 18, interval])))
  expect_false(anyNA(a[e & a$site > 18, interval]))
  expect_gt(sum(e & a$site <= 18), 1)
})

test_that("a sample at a site with a positive is held to its own theta and p, not to the site's occupancy", {
  # the species is at every site above a value of the covariate and at none below, so occupancy
  # has no finite slope: its headline row is at a boundary and its fitted values are stuck.
  # theta and p are sound
  set.seed(46)
  elev <- stats::rnorm(120)
  y <- pk_sim_multiscale(120, 4, 3, psi = as.numeric(elev > 0), theta = 0.6, p = 0.7)
  fit <- pk_fit_multiscale(y, psi = ~elev, site = data.frame(elev = elev), nsim = 0)
  expect_identical(flagged(fit, "boundary"), "psi")
  expect_identical(flagged(fit, "boundary_fitted"), "psi")
  s <- fit$states$site
  a <- fit$states$sample
  e <- !a$detected
  at_detected <- a$site %in% s$site[s$detected]
  expect_gt(sum(e & at_detected), 20)
  expect_gt(sum(e & !at_detected), 20)
  # an empty sample beside a positive one reads theta and p only, and keeps its interval,
  # though the boundary check flags occupancy
  expect_false(anyNA(a[e & at_detected, interval]))
  # one at a site with no positive reads the site's occupancy too
  expect_true(all(is.na(a[e & !at_detected, interval])))
  expect_true(all(is.na(s[!s$detected, interval])))
})

test_that("a detection that is stuck takes the interval of every empty sample beside a positive that ran it", {
  # the tenth replicate of each sample is run by a method that never shows the DNA: its
  # detection is fitted at 0 and not pinned down. No headline row is at a boundary
  set.seed(5)
  method <- array(rep(c("usual", "never"), c(80 * 4 * 9, 80 * 4)), c(80, 4, 10))
  y <- pk_sim_multiscale(80, 4, 10, psi = 0.5, theta = 0.6, p = c(rep(0.15, 9), 0))
  # at the first 30 sites that method was not run
  y[1:30, , 10] <- NA
  fit <- pk_fit_multiscale(y, p = ~method, replicate = list(method = method), nsim = 0)
  expect_length(flagged(fit, "boundary"), 0)
  expect_identical(flagged(fit, "boundary_fitted"), "p")
  each <- stats::predict(fit, data.frame(method = c("usual", "never")), parameter = "p")
  expect_identical(is.na(each$lower), c(FALSE, TRUE))
  s <- fit$states$site
  a <- fit$states$sample
  beside <- !a$detected & s$detected[a$site]
  ran_it <- a$site > 30
  expect_gt(sum(beside & ran_it), 20)
  expect_gt(sum(beside & !ran_it), 20)
  # an empty sample beside a positive one reads its own replicates' detection: stuck where
  # the tenth was run, and sound where it was not
  expect_true(all(is.na(a[beside & ran_it, interval])))
  expect_false(anyNA(a[beside & !ran_it, interval]))
  # and none of those samples is stuck by its own probability
  raw <- states_raw(fit, y, ~1, ~1, ~method, NULL, NULL, list(method = method))$sample
  own <- peek:::fitted_ratio(attr(raw, "link")$eta, attr(raw, "link")$se, 0.01)
  expect_false(any(own[beside] < stats::qnorm(0.975), na.rm = TRUE))
})

test_that("an occupancy that is stuck takes the interval of every state at its site but a sample beside a positive", {
  # a steep effect fitted with a quadratic, and little looking: in its low tail occupancy is
  # fitted near 0 and not pinned down. No headline row is at a boundary
  set.seed(81)
  x <- stats::rnorm(300, 10, 1)
  y <- pk_sim_multiscale(300, 2, 3, psi = stats::plogis(2.5 * (x - 10)), theta = 0.5, p = 0.4)
  fit <- pk_fit_multiscale(y, psi = ~ x + I(x^2), site = data.frame(x = x), nsim = 0)
  expect_length(flagged(fit, "boundary"), 0)
  expect_identical(flagged(fit, "boundary_fitted"), "psi")
  # the sites whose occupancy is stuck, as predict() reports it
  psi_stuck <- is.na(stats::predict(fit, data.frame(x = x))$lower)
  expect_gt(sum(psi_stuck), 5)
  s <- fit$states$site
  u <- !s$detected
  expect_gt(sum(u & psi_stuck), 5)
  expect_true(all(is.na(s[u & psi_stuck, interval])))
  expect_gt(sum(u & !is.na(s$lower)), 20)
  # a sample at such a site reads its occupancy, though its own probability is not stuck
  a <- fit$states$sample
  e <- !a$detected
  at_stuck <- psi_stuck[a$site] & !s$detected[a$site]
  expect_gt(sum(e & at_stuck), 5)
  expect_true(all(is.na(a[e & at_stuck, interval])))
  d <- peek:::multiscale_data(y, ~ x + I(x^2), ~1, ~1, data.frame(x = x), NULL, NULL)
  raw <- peek:::multiscale_states(d, peek:::multiscale_core(d, d$y, 0.95), 0.95)$sample
  own <- peek:::fitted_ratio(attr(raw, "link")$eta, attr(raw, "link")$se, 0.01)
  expect_gt(sum(e & at_stuck & !(!is.na(own) & own < stats::qnorm(0.975))), 0)
  # and one beside a positive sample keeps its interval, whatever the site's occupancy is
  beside <- e & s$detected[a$site]
  expect_gt(sum(beside), 50)
  expect_false(anyNA(a[beside, interval]))
})

test_that("a state is held to the rule at the fit's level, not at 95%", {
  at <- function(level) {
    set.seed(81)
    x <- stats::rnorm(300, 10, 1)
    y <- pk_sim_multiscale(300, 2, 3, psi = stats::plogis(2.5 * (x - 10)), theta = 0.5, p = 0.4)
    fit <- pk_fit_multiscale(y, psi = ~ x + I(x^2), site = data.frame(x = x), nsim = 0, level = level)
    raw <- states_raw(fit, y, ~ x + I(x^2), ~1, ~1, data.frame(x = x), NULL, NULL)
    limit <- stats::qnorm(1 - (1 - level) / 2)
    stuck <- function(x) {
      z <- peek:::fitted_ratio(x$eta, x$se, 0.01)
      !is.na(z) & z < limit
    }
    blank <- 0L
    for (table in c("site", "sample")) {
      s <- fit$states[[table]]
      by_rule <- stuck(attr(raw[[table]], "link"))
      inputs <- attr(raw[[table]], "inputs")
      by_rule[inputs$row[stuck(inputs)]] <- TRUE
      # the fit's own table agrees with the rule worked out here at that level
      expect_identical(!s$detected & is.na(s$lower), !s$detected & by_rule)
      blank <- blank + sum(!s$detected & is.na(s$lower))
    }
    blank
  }
  # a wider interval reaches past one half from further away: measured 0, 42 and 63 states
  n50 <- at(0.5)
  n95 <- at(0.95)
  n999 <- at(0.999)
  expect_lt(n50, n95)
  expect_lt(n95, n999)
})

test_that("a sound fit keeps every state's interval", {
  y <- sim_survey(n_site = 150, n_sample = 5, n_replicate = 3, psi = 0.5, theta = 0.6, p = 0.7, seed = 47)
  fit <- pk_fit_multiscale(y, nsim = 0)
  expect_length(flagged(fit), 0)
  expect_false(anyNA(fit$states$site[interval]))
  expect_false(anyNA(fit$states$sample[interval]))
})

# ---- the checks a fit comes back with -------------------------------------------------------

test_that("the sample check has a row for each thing a multi-scale survey needs, and a sound survey passes all four", {
  y <- sim_survey()
  fit <- pk_fit_multiscale(y, nsim = 0)
  d <- pk_diag_sample(fit)
  expect_named(d, diag_cols)
  expect_identical(
    d$check, c("sites_with_detection", "sites_resampled", "samples_replicated", "replicates_without_detection")
  )
  positive <- apply(y, c(1, 2), sum) > 0
  expect_identical(d$value, c(sum(rowSums(positive) > 0), 60, 240, sum(y == 0)))
  expect_identical(d$limit, rep(1, 4))
  expect_true(all(d$pass))
  expect_identical(fit$diagnostics[fit$diagnostics$check %in% d$check, ], d, ignore_attr = TRUE)
  # a site counts as resampled, and a sample as replicated, by what was taken and run
  y[1:10, 2:4, ] <- NA
  y[, , 2:3][rep(col(positive) == 1, 2)] <- NA
  d <- pk_diag_sample(pk_fit_multiscale(y, nsim = 0))
  expect_identical(d$value[2:3], c(50, 50 * 3))
})

test_that("a survey that cannot inform an estimate fails its row, and the fit still comes back", {
  failed <- function(y) {
    fit <- suppressWarnings(pk_fit_multiscale(y, nsim = 0))
    d <- pk_diag_sample(fit)
    d$check[!d$pass]
  }
  y <- sim_survey(n_site = 40)
  # no positive anywhere
  expect_identical(failed(y * 0L), "sites_with_detection")
  # one sample a site: psi and theta cannot be told apart
  expect_identical(failed(y[, 1, , drop = FALSE]), "sites_resampled")
  # one replicate a sample: theta and p cannot be told apart
  expect_identical(failed(y[, , 1, drop = FALSE]), "samples_replicated")
  # every replicate positive
  expect_identical(failed(y * 0L + 1L), "replicates_without_detection")
  # both levels of repeats missing at once
  expect_identical(failed(y[, 1, 1, drop = FALSE]), c("sites_resampled", "samples_replicated"))
})

# The statistic by hand: every pattern of a sample's replicates is written out, so the
# probability of each count of positives is a plain sum.
chisq_by_hand <- function(y, psi, theta, p) {
  taken <- which(apply(!is.na(y), c(1, 2), any), arr.ind = TRUE)
  cells <- lapply(seq_len(nrow(taken)), function(r) {
    i <- taken[r, 1]
    t <- taken[r, 2]
    run <- which(!is.na(y[i, t, ]))
    patterns <- as.matrix(expand.grid(rep(list(0:1), length(run))))
    each <- apply(patterns, 1, function(h) prod(ifelse(h == 1, p[i, t, run], 1 - p[i, t, run])))
    prob <- vapply(0:length(run), function(k) sum(each[rowSums(patterns) == k]), numeric(1)) * psi[i] * theta[i, t]
    prob[1] <- prob[1] + 1 - psi[i] * theta[i, t]
    list(run = length(run), positives = sum(y[i, t, run]), prob = prob)
  })
  total <- 0
  for (g in unique(vapply(cells, function(x) x$run, numeric(1)))) {
    group <- cells[vapply(cells, function(x) x$run == g, logical(1))]
    expected <- Reduce(`+`, lapply(group, function(x) x$prob))
    observed <- tabulate(vapply(group, function(x) x$positives, numeric(1)) + 1, g + 1)
    total <- total + sum((observed - expected)^2 / expected)
  }
  total
}

test_that("the chi-square matches a hand calculation, one p and nothing missing", {
  # four samples of two replicates at two sites: one with two positives, one with one, two with none
  y <- array(0L, c(2, 2, 2))
  y[1, 1, ] <- 1L
  y[1, 2, 1] <- 1L
  psi <- 0.6
  theta <- 0.5
  p <- 0.4
  held <- psi * theta
  e <- 4 * c(held * (1 - p)^2 + 1 - held, held * 2 * p * (1 - p), held * p^2)
  o <- c(2, 1, 1)
  got <- peek:::multiscale_chisq(y, rep(psi, 2), matrix(theta, 2, 2), array(p, c(2, 2, 2)))
  expect_equal(got, sum((o - e)^2 / e))
})

test_that("the chi-square groups samples by the replicates run, with each replicate's own p", {
  set.seed(51)
  y <- pk_sim_multiscale(12, c(rep(2, 6), rep(3, 6)), 4, psi = 0.7, theta = 0.7, p = 0.5, missing = 0.3)
  # a sample with one replicate run, and one with all four
  y[1, 1, 2:4] <- NA
  y[2, 1, ] <- c(1L, 0L, 1L, 1L)
  run_in <- apply(!is.na(y), c(1, 2), sum)
  expect_gt(length(unique(run_in[run_in > 0])), 2)
  psi <- stats::runif(12, 0.3, 0.9)
  theta <- matrix(stats::runif(36, 0.2, 0.9), 12, 3)
  p <- array(stats::runif(144, 0.1, 0.9), c(12, 3, 4))
  expect_equal(peek:::multiscale_chisq(y, psi, theta, p), chisq_by_hand(y, psi, theta, p), tolerance = 1e-10)
  # values where there is no data are not read
  theta[is.na(y[, , 1]) & run_in == 0] <- NA
  p[is.na(y)] <- NA
  expect_equal(peek:::multiscale_chisq(y, psi, theta, p), chisq_by_hand(y, psi, theta, p), tolerance = 1e-10)
  # and the fit's own statistic is this one, at its fitted values
  fit <- pk_fit_multiscale(y, nsim = 0)
  f <- fit$fitted
  expect_equal(peek:::gof_statistic(fit, fit$data$y, f), chisq_by_hand(y, f$psi, f$theta, f$p), tolerance = 1e-10)
})

test_that("a simulated survey is drawn from the fitted values, with the data's replicates not run", {
  set.seed(52)
  litres <- matrix(stats::runif(200, 0.5, 2), 50, 4)
  y <- pk_sim_multiscale(50, c(rep(2, 25), rep(4, 25)), 3, psi = 0.6, theta = 0.6, p = 0.5, missing = 0.2)
  fit <- pk_fit_multiscale(y, theta = ~litres, sample = list(litres = litres), nsim = 0)
  sim <- peek:::gof_simulate(fit)
  expect_identical(dim(sim), dim(y))
  expect_type(sim, "integer")
  expect_identical(is.na(sim), is.na(fit$data$y))
  expect_null(attr(sim, "truth"))
  expect_true(all(sim %in% c(0L, 1L, NA)))
  expect_false(identical(sim, peek:::gof_simulate(fit)))
  # from the fitted values: no site holds the species, then every cell is sure
  nowhere <- fit
  nowhere$fitted$psi[] <- 0
  expect_identical(sum(peek:::gof_simulate(nowhere), na.rm = TRUE), 0L)
  everywhere <- fit
  everywhere$fitted$psi[] <- 1
  everywhere$fitted$theta[!is.na(everywhere$fitted$theta)] <- 1
  everywhere$fitted$p[!is.na(everywhere$fitted$p)] <- 1
  expect_identical(sum(peek:::gof_simulate(everywhere), na.rm = TRUE), sum(!is.na(y)))
  # theta by sample: DNA only in the first sample of each site
  first <- everywhere
  first$fitted$theta[, -1] <- 0 * first$fitted$theta[, -1]
  expect_identical(sum(peek:::gof_simulate(first)[, -1, ], na.rm = TRUE), 0L)
})

test_that("a refit uses the fit's own designs, so the data refitted give the fit back", {
  set.seed(53)
  site <- data.frame(elev = stats::rnorm(60))
  litres <- matrix(stats::runif(240, 0.5, 2), 60, 4)
  dilution <- array(stats::rnorm(720), c(60, 4, 3))
  y <- pk_sim_multiscale(60, 4, 3, psi = stats::plogis(site$elev), theta = 0.6, p = 0.5, missing = 0.1)
  fit <- pk_fit_multiscale(
    y, ~elev, ~ scale(litres), ~dilution, site, list(litres = litres), list(dilution = dilution), nsim = 0
  )
  expect_identical(peek:::gof_refit(fit, fit$data$y), fit$fitted)
  other <- peek:::gof_refit(fit, peek:::gof_simulate(fit))
  expect_named(other, c("psi", "theta", "p"))
  expect_identical(lapply(other, dim), lapply(fit$fitted, dim))
  expect_false(isTRUE(all.equal(other$psi, fit$fitted$psi)))
})

test_that("the goodness-of-fit check gives one row, and the same seed gives the same p-value", {
  y <- sim_survey(n_site = 50)
  set.seed(54)
  fit <- pk_fit_multiscale(y, nsim = 19)
  d <- fit$diagnostics[fit$diagnostics$check == "gof", ]
  expect_identical(nrow(d), 1L)
  expect_true(d$value >= 1 / 20 && d$value <= 1)
  expect_identical(d$limit, 0.05)
  expect_match(d$note, "^chi-square [0-9.]+, c-hat [0-9.]+, 19 simulated surveys$")
  set.seed(54)
  again <- pk_fit_multiscale(y, nsim = 19)
  expect_identical(again$diagnostics, fit$diagnostics)
  off <- pk_fit_multiscale(y, nsim = 0)$diagnostics
  expect_true(is.na(off$pass[off$check == "gof"]))
  expect_match(off$note[off$check == "gof"], "not run")
})

# The check gives a simulated survey the data's replicates not run, so it takes them as fixed
# before the survey. A laboratory that stops at a sample's first positive breaks that (peek#21):
# the pattern it leaves is that no sample had a replicate run after its first positive, and
# some sample had one left.
test_that("a stopping rule is read from the survey: no replicate run after any sample's first positive", {
  # each argument is one sample's replicates, each sample at a site of its own
  one <- function(...) {
    rows <- do.call(rbind, list(...))
    array(rows, c(nrow(rows), 1L, ncol(rows)))
  }
  stopped <- peek:::multiscale_stopped
  # each sample stops at its first positive; a sample with none is run throughout
  expect_true(stopped(one(c(1L, NA, NA), c(0L, 1L, NA), c(0L, 0L, 1L), c(0L, 0L, 0L))))
  # and still with other replicates not run: before a positive, and in a sample with none
  expect_true(stopped(one(c(1L, NA, NA), c(NA, 1L, NA), c(0L, NA, 0L))))
  # one sample had a replicate run after its first positive
  expect_false(stopped(one(c(1L, NA, NA), c(1L, 0L, NA), c(0L, 0L, 0L))))
  # run again after a gap, with a second positive
  expect_false(stopped(one(c(1L, NA, 1L), c(0L, 1L, NA))))
  # nothing missing
  expect_false(stopped(one(c(1L, 0L, 1L), c(0L, 0L, 0L))))
  # replicates not run only where nothing had been positive
  expect_false(stopped(one(c(0L, NA, NA), c(0L, 0L, 1L), c(0L, 0L, 0L))))
  # no positive at all
  expect_false(stopped(one(c(0L, NA, 0L), c(0L, 0L, NA))))
  # every first positive on the last replicate: none was left to skip
  expect_false(stopped(one(c(0L, 0L, 1L), c(0L, NA, 1L), c(0L, 0L, 0L))))
  # one replicate a sample
  expect_false(stopped(array(c(1L, 0L, 1L), c(3L, 1L, 1L))))
  # the smallest survey that shows it: one sample is enough
  expect_true(stopped(one(c(1L, NA), c(0L, 0L))))
  # a sample that was not taken changes nothing, either way
  expect_true(stopped(one(c(1L, NA), c(NA, NA), c(0L, 0L))))
  expect_false(stopped(one(c(1L, 0L), c(NA, NA), c(0L, 0L))))
  # it is read sample by sample, not site by site: two samples at one site, the second run to
  # its end after the first one's positive
  two <- array(c(1L, 0L, NA, 0L, NA, 0L), c(1L, 2L, 3L))
  expect_identical(two[1, 1, ], c(1L, NA, NA))
  expect_identical(two[1, 2, ], c(0L, 0L, 0L))
  expect_true(stopped(two))
  two[1, 2, ] <- c(1L, 0L, NA)
  expect_false(stopped(two))
  # the cells after a first positive are the ones a protocol that stops leaves out
  after <- peek:::multiscale_after_positive(one(c(0L, 1L, 0L, 1L), c(0L, 0L, 0L, 0L), c(NA, 1L, NA, NA)))
  expect_identical(after[, 1, ], rbind(c(FALSE, FALSE, TRUE, TRUE), rep(FALSE, 4), c(FALSE, FALSE, TRUE, TRUE)))
})

test_that("where replicates stopped at a positive the check is not run, and its row says why", {
  stops <- peek:::recovery_gof_multiscale()$stops
  set.seed(58)
  y <- peek:::recovery_gof_sim_multiscale(stops)
  expect_true(peek:::multiscale_stopped(y))
  fit <- pk_fit_multiscale(y, nsim = 0)
  gof <- which(fit$diagnostics$check == "gof")
  expect_match(fit$diagnostics$note[gof], "not run (nsim = 0)", fixed = TRUE)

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
  expect_match(d$note, "after its first positive", fixed = TRUE)
  expect_match(d$note, "fixed in advance", fixed = TRUE)

  # the same row comes back with the fit, and printing it shows the reason
  checked <- pk_fit_multiscale(y, nsim = 19)
  expect_identical(as.list(checked$diagnostics[gof, ]), as.list(d))
  expect_identical(sum(is.na(checked$diagnostics$pass)), 1L)
  out <- utils::capture.output(print(checked))
  expect_match(out, "gof: not run: ", all = FALSE, fixed = TRUE)
  expect_match(out, "1 check not run", all = FALSE, fixed = TRUE)
  # the estimates are those of the fit with the check off
  expect_identical(checked$estimates, fit$estimates)

  # the same survey with every replicate run has a check that runs
  set.seed(58)
  whole <- peek:::recovery_gof_sim_multiscale(utils::modifyList(stops, list(stop = FALSE)))
  expect_false(peek:::multiscale_stopped(whole))
  expect_null(peek:::gof_skip(pk_fit_multiscale(whole, nsim = 0)))
})

test_that("replicates of a sample that are more alike than one p allows raise the statistic", {
  # half the samples hold much DNA and half little, fitted with one p
  set.seed(55)
  rich <- matrix(stats::rbinom(600, 1, 0.5), 150, 4)
  alike <- pk_sim_multiscale(150, 4, 6, psi = 0.8, theta = 0.8, p = array(ifelse(rich == 1, 0.9, 0.15), c(150, 4, 6)))
  plain <- pk_sim_multiscale(150, 4, 6, psi = 0.8, theta = 0.8, p = 0.525)
  statistic <- function(y) {
    fit <- pk_fit_multiscale(y, nsim = 0)
    peek:::gof_statistic(fit, fit$data$y, fit$fitted)
  }
  # six cells of a count, so a statistic near 6 where the model holds
  expect_lt(statistic(plain), 20)
  expect_gt(statistic(alike), 100)
})
