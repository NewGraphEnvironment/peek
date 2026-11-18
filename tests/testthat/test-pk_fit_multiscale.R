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
  expect_equal(fit$coefficients$estimate, hand$coefficients$estimate, tolerance = 1e-8)
  # for p the data are the replicates run, so a sample's value counts once for each
  run_in <- apply(!is.na(y), c(1, 2), sum)
  weighted <- rep(litres, run_in)
  by_hand <- (litres - mean(weighted)) / stats::sd(weighted)
  fit <- pk_fit_multiscale(y, p = ~ scale(litres), sample = list(litres = litres), nsim = 0)
  hand <- pk_fit_multiscale(y, p = ~z, sample = list(z = by_hand), nsim = 0)
  expect_equal(fit$coefficients$estimate, hand$coefficients$estimate, tolerance = 1e-8)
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

test_that("the fit kept is never worse than the fit from either start alone", {
  set.seed(25)
  litres <- matrix(stats::runif(60 * 12, 0.5, 2), 60, 12)
  for (i in 1:15) {
    y <- pk_sim_multiscale(60, 12, 3, psi = 0.5, theta = stats::plogis(-2.5 + 0.6 * litres), p = 0.6)
    fit <- pk_fit_multiscale(y, theta = ~litres, sample = list(litres = litres), nsim = 0)
    expect_true(fit$convergence$start %in% c("default", "data"))
    d <- peek:::multiscale_data(y, ~1, ~litres, ~1, NULL, list(litres = litres), NULL)
    layout <- peek:::multiscale_layout(d$y)
    for (start in list(rep(0, 4), peek:::multiscale_start(d, layout))) {
      alone <- stats::optim(
        start, peek:::multiscale_nll, peek:::multiscale_gradient, d = d, layout = layout, method = "BFGS",
        control = list(maxit = 1000, reltol = 1e-12)
      )
      expect_gte(fit$loglik, -alone$value - 1e-3)
    }
  }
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
