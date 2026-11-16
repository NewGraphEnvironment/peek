# The fit is unmarked::occu() behind peek's interface, so each test of the numbers compares
# against occu() called directly on the same data.
sim_survey <- function(n_site = 120, n_visit = 5, psi = 0.6, p = 0.4, missing = 0, seed = 11) {
  set.seed(seed)
  pk_sim_occupancy(n_site, n_visit, psi = psi, p = p, missing = missing)
}
occu_direct <- function(formula, y, site = NULL, visit = NULL) {
  unmarked::occu(formula, unmarked::unmarkedFrameOccu(y = y, siteCovs = site, obsCovs = visit))
}

test_that("a constant fit returns psi and p with intervals, as occu() gives them", {
  skip_if_not_installed("unmarked")
  y <- sim_survey()
  fit <- pk_fit_occupancy(y, nsim = 0)
  expect_s3_class(fit, c("pk_occupancy", "pk_fit"), exact = TRUE)
  expect_identical(fit$model, "occupancy")
  expect_identical(fit$backend[["package"]], "unmarked")
  expect_identical(fit$backend[["version"]], as.character(utils::packageVersion("unmarked")))

  est <- fit$estimates
  expect_s3_class(est, "data.frame")
  expect_named(est, c("parameter", "estimate", "se", "lower", "upper"))
  expect_identical(est$parameter, c("psi", "p"))
  expect_true(all(est$lower < est$estimate & est$estimate < est$upper))

  m <- occu_direct(~ 1 ~ 1, y)
  expect_equal(est$estimate, unname(stats::plogis(unmarked::coef(m))), tolerance = 1e-10)
  ci <- stats::plogis(unmarked::confint(m, type = "state", level = 0.95))
  expect_equal(c(est$lower[1], est$upper[1]), as.vector(ci), tolerance = 1e-8)
  expect_identical(fit$n, c(sites = 120L, visits = 600L, detections = sum(y)))
  expect_equal(fit$loglik, -m@negLogLike, tolerance = 1e-10)
})

test_that("the estimates are on the probability scale, not the logit scale", {
  skip_if_not_installed("unmarked")
  fit <- pk_fit_occupancy(sim_survey(psi = 0.2, p = 0.3), nsim = 0)
  # logit(0.2) is -1.39 and logit(0.3) is -0.85: an estimate left on the logit scale is negative
  expect_true(all(fit$estimates$estimate > 0 & fit$estimates$estimate < 1))
  expect_true(all(fit$coefficients$estimate < 0))
})

test_that("the interval is the level asked for", {
  skip_if_not_installed("unmarked")
  y <- sim_survey()
  w95 <- with(pk_fit_occupancy(y, nsim = 0)$estimates, upper - lower)
  w80 <- with(pk_fit_occupancy(y, level = 0.8, nsim = 0)$estimates, upper - lower)
  expect_true(all(w80 < w95))
  m <- occu_direct(~ 1 ~ 1, y)
  ci80 <- stats::plogis(unmarked::confint(m, type = "det", level = 0.8))
  fit80 <- pk_fit_occupancy(y, level = 0.8, nsim = 0)
  expect_equal(c(fit80$estimates$lower[2], fit80$estimates$upper[2]), as.vector(ci80), tolerance = 1e-8)
  expect_identical(fit80$level, 0.8)
})

test_that("visits with no effort are left out, as occu() leaves them out", {
  skip_if_not_installed("unmarked")
  y <- sim_survey(missing = 0.25)
  expect_gt(sum(is.na(y)), 0)
  fit <- pk_fit_occupancy(y, nsim = 0)
  m <- occu_direct(~ 1 ~ 1, y)
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-10)
  expect_identical(fit$n[["visits"]], sum(!is.na(y)))
})

test_that("a site covariate on psi gives occu()'s coefficients and fitted values", {
  skip_if_not_installed("unmarked")
  set.seed(12)
  site <- data.frame(elev = stats::rnorm(150), habitat = factor(sample(c("a", "b", "c"), 150, TRUE)))
  y <- pk_sim_occupancy(150, 5, psi = stats::plogis(0.2 + 1.1 * site$elev), p = 0.4)
  fit <- pk_fit_occupancy(y, psi = ~ elev + habitat, site = site, nsim = 0)
  m <- occu_direct(~1 ~ elev + habitat, y, site = site)

  co <- fit$coefficients
  expect_named(co, c("parameter", "term", "estimate", "se", "lower", "upper"))
  expect_identical(co$parameter, c(rep("psi", 4), "p"))
  expect_identical(co$term, c("(Intercept)", "elev", "habitatb", "habitatc", "(Intercept)"))
  expect_equal(co$estimate, unname(unmarked::coef(m)), tolerance = 1e-10)
  expect_equal(co$se, unname(sqrt(diag(unmarked::vcov(m)))), tolerance = 1e-8)
  # fitted psi, site by site, from our design matrix against unmarked's own
  expect_equal(fit$fitted$psi, unmarked::predict(m, type = "state")$Predicted, tolerance = 1e-8)
  # the estimates table gives psi at the mean of the design
  x_bar <- colMeans(stats::model.matrix(~ elev + habitat, site))
  expect_equal(fit$estimates$estimate[1], stats::plogis(sum(x_bar * co$estimate[1:4])), tolerance = 1e-10)
})

test_that("a visit covariate on p gives occu()'s coefficients and fitted values", {
  skip_if_not_installed("unmarked")
  set.seed(13)
  effort <- matrix(stats::runif(100 * 6, 1, 7), 100, 6)
  y <- pk_sim_occupancy(100, 6, psi = 0.6, p = stats::plogis(-2 + 0.4 * effort), missing = 0.1)
  fit <- pk_fit_occupancy(y, p = ~ log(effort), visit = list(effort = effort), nsim = 0)
  m <- occu_direct(~ log(effort) ~ 1, y, visit = list(effort = effort))
  expect_identical(fit$coefficients$term, c("(Intercept)", "(Intercept)", "log(effort)"))
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-10)
  p_unmarked <- matrix(unmarked::predict(m, type = "det")$Predicted, 100, 6, byrow = TRUE)
  expect_equal(fit$fitted$p[!is.na(y)], p_unmarked[!is.na(y)], tolerance = 1e-8)
})

test_that("p can depend on a site covariate and a visit covariate together", {
  skip_if_not_installed("unmarked")
  set.seed(14)
  site <- data.frame(road = stats::rbinom(90, 1, 0.5))
  pass <- matrix(factor(rep(1:3, each = 90)), 90, 3)
  y <- pk_sim_occupancy(90, 3, psi = 0.7, p = c(0.6, 0.4, 0.25))
  fit <- pk_fit_occupancy(y, p = ~ pass + road, site = site, visit = list(pass = pass), nsim = 0)
  # called directly, unmarked says it is reading the text as a factor
  expect_warning(
    m <- occu_direct(~ pass + road ~ 1, y, site = site, visit = list(pass = pass)),
    "Converting them to factors"
  )
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-10)
  expect_identical(fit$coefficients$term, c("(Intercept)", "(Intercept)", "pass2", "pass3", "road"))
})

test_that("data that are not a detection history are refused", {
  skip_if_not_installed("unmarked")
  y <- sim_survey(n_site = 30)
  expect_error(pk_fit_occupancy(as.vector(y), nsim = 0), "matrix")
  expect_error(pk_fit_occupancy(y + 1L, nsim = 0), "0, 1")
  expect_error(pk_fit_occupancy(y * 0.5, nsim = 0), "0, 1")
  expect_error(pk_fit_occupancy(matrix(NA_integer_, 4, 3), nsim = 0), "visit")
  expect_error(pk_fit_occupancy(y, level = 1.5, nsim = 0), "level")
  expect_error(pk_fit_occupancy(y, nsim = -1), "nsim")
})

test_that("covariates that do not line up with the history are refused", {
  skip_if_not_installed("unmarked")
  y <- sim_survey(n_site = 30)
  expect_error(pk_fit_occupancy(y, psi = ~elev, nsim = 0), "site")
  expect_error(pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = 1:29), nsim = 0), "30")
  expect_error(
    pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = c(NA, 2:30)), nsim = 0),
    "`site` has a missing value in a covariate the model uses", fixed = TRUE
  )
  expect_error(pk_fit_occupancy(y, psi = ~elev, site = data.frame(other = 1:30), nsim = 0), "elev")
  expect_error(pk_fit_occupancy(y, p = ~effort, visit = list(effort = matrix(1, 30, 4)), nsim = 0), "30 x 5")
  expect_error(pk_fit_occupancy(y, p = ~effort, visit = list(matrix(1, 30, 5)), nsim = 0), "named")
  eff <- matrix(1, 30, 5)
  eff[2, 3] <- NA
  expect_error(pk_fit_occupancy(y, p = ~effort, visit = list(effort = eff), nsim = 0), "missing")
  expect_error(
    pk_fit_occupancy(y, p = ~x, site = data.frame(x = 1:30), visit = list(x = matrix(1, 30, 5)), nsim = 0),
    "both"
  )
  expect_error(pk_fit_occupancy(y, psi = y ~ 1, nsim = 0), "one-sided")
})

test_that("a visit covariate may be missing where there was no visit", {
  skip_if_not_installed("unmarked")
  y <- sim_survey(n_site = 60, missing = 0.2)
  set.seed(15)
  eff <- matrix(stats::runif(60 * 5, 1, 7), 60, 5)
  eff[is.na(y)] <- NA
  fit <- pk_fit_occupancy(y, p = ~effort, visit = list(effort = eff), nsim = 0)
  # From its default start occu() stops at psi = 1 on this survey (logit 14.6), so the oracle
  # is occu() started at the fit: it stays there, and its likelihood beats the default's.
  m_default <- occu_direct(~effort ~ 1, y, visit = list(effort = eff))
  expect_gt(unmarked::coef(m_default)[[1]], 10)
  expect_identical(fit$convergence$start, "data")
  expect_gt(fit$loglik, -m_default@negLogLike + 0.001)
  m <- unmarked::occu(
    ~effort ~ 1, unmarked::unmarkedFrameOccu(y = y, obsCovs = list(effort = eff)),
    starts = fit$coefficients$estimate
  )
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-4)
  expect_equal(fit$loglik, -m@negLogLike, tolerance = 1e-8)
})

test_that("a fit is not left at psi = 1 by unmarked's default starting values", {
  skip_if_not_installed("unmarked")
  # 60 sites, 12 visits, psi 0.5, p 0.15. From its default start occu() stops at psi = 1 for
  # these three surveys, with convergence code 0 and a lower likelihood than the fit kept here.
  for (seed in c(12, 13, 32)) {
    set.seed(seed)
    y <- pk_sim_occupancy(60, 12, psi = 0.5, p = 0.15)
    m <- occu_direct(~ 1 ~ 1, y)
    expect_gt(stats::plogis(unmarked::coef(m)[[1]]), 0.99)
    expect_identical(m@opt$convergence, 0L)
    fit <- pk_fit_occupancy(y, nsim = 0)
    expect_lt(fit$estimates$estimate[1], 0.95)
    expect_gt(fit$loglik, -m@negLogLike + 1)
    expect_identical(fit$convergence$start, "data")
    expect_true(all(fit$diagnostics$pass, na.rm = TRUE))
  }
})

test_that("the kept fit is never worse than occu() from its default start", {
  skip_if_not_installed("unmarked")
  set.seed(16)
  site <- data.frame(elev = stats::rnorm(80))
  for (i in 1:20) {
    y <- pk_sim_occupancy(80, 4, psi = stats::plogis(-0.5 + site$elev), p = 0.2)
    m <- occu_direct(~ 1 ~ elev, y, site = site)
    fit <- pk_fit_occupancy(y, psi = ~elev, site = site, nsim = 0)
    expect_gte(fit$loglik, -m@negLogLike - 1e-6)
    expect_true(fit$convergence$start %in% c("default", "data"))
  }
})

test_that("the fit carries its log-likelihood and AIC", {
  skip_if_not_installed("unmarked")
  set.seed(17)
  site <- data.frame(elev = stats::rnorm(150))
  y <- pk_sim_occupancy(150, 5, psi = stats::plogis(1.5 * site$elev), p = 0.4)
  fit0 <- pk_fit_occupancy(y, nsim = 0)
  fit1 <- pk_fit_occupancy(y, psi = ~elev, site = site, nsim = 0)
  expect_equal(fit0$aic, -2 * fit0$loglik + 2 * 2)
  expect_equal(fit1$aic, -2 * fit1$loglik + 2 * 3)
  # a covariate the data were drawn from improves the fit
  expect_lt(fit1$aic, fit0$aic)
})

test_that("a covariate may have any name, and columns the model does not use are left alone", {
  skip_if_not_installed("unmarked")
  set.seed(18)
  # `row` was once the name of a helper column, which a site covariate of that name lost to
  site <- data.frame(row = stats::rnorm(100), id = sprintf("s%03d", 1:100))
  spare <- matrix(NA_real_, 100, 5)
  y <- pk_sim_occupancy(100, 5, psi = stats::plogis(site$row), p = 0.4)
  expect_no_warning(
    fit <- pk_fit_occupancy(y, psi = ~row, p = ~row, site = site, visit = list(spare = spare), nsim = 5)
  )
  m <- occu_direct(~ row ~ row, y, site = site["row"])
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-10)
  expect_equal(fit$fitted$psi, unmarked::predict(m, type = "state")$Predicted, tolerance = 1e-8)
  p_unmarked <- matrix(unmarked::predict(m, type = "det")$Predicted, 100, 5, byrow = TRUE)
  expect_equal(fit$fitted$p, p_unmarked, tolerance = 1e-8)
  expect_equal(unname(fit$designs$psi$x_mean), c(1, mean(site$row)))
  expect_equal(fit$estimates$estimate[1], stats::plogis(sum(c(1, mean(site$row)) * fit$coefficients$estimate[1:2])))
  # the goodness-of-fit refits ran without a warning too, and gave a p-value
  expect_false(is.na(fit$diagnostics$value[fit$diagnostics$check == "gof"]))
})

test_that("a site with no visit is left out, with a warning, and its covariates with it", {
  skip_if_not_installed("unmarked")
  set.seed(19)
  site <- data.frame(elev = stats::rnorm(60), habitat = sample(c("pool", "riffle"), 60, TRUE))
  effort <- matrix(stats::runif(60 * 4, 1, 7), 60, 4)
  y <- pk_sim_occupancy(60, 4, psi = stats::plogis(0.3 + site$elev), p = 0.45, missing = 0.1)
  gone <- c(4, 17, 60)
  y[gone, ] <- NA
  expect_warning(
    fit <- pk_fit_occupancy(y, psi = ~ elev + habitat, p = ~effort, site = site, visit = list(effort = effort),
                            nsim = 0),
    "3 sites with no visit"
  )
  kept <- site[-gone, ]
  kept$habitat <- factor(kept$habitat)
  m <- occu_direct(~ effort ~ elev + habitat, y[-gone, ], site = kept, visit = list(effort = effort[-gone, ]))
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-10)
  expect_identical(fit$n[["sites"]], 57L)
  expect_identical(length(fit$fitted$psi), 57L)
  expect_equal(fit$fitted$psi, unmarked::predict(m, type = "state")$Predicted, tolerance = 1e-8)
  expect_identical(dim(fit$fitted$p), c(57L, 4L))
  expect_identical(fit$data$y, unname(y[-gone, ]), ignore_attr = TRUE)
})

test_that("text covariates the model uses are read as factors, with no warning from unmarked", {
  skip_if_not_installed("unmarked")
  set.seed(20)
  site <- data.frame(habitat = sample(c("pool", "riffle", "run"), 90, TRUE))
  method <- matrix(sample(c("net", "trap"), 90 * 4, TRUE), 90, 4)
  y <- pk_sim_occupancy(
    90, 4, psi = unname(c(pool = 0.8, riffle = 0.5, run = 0.3)[site$habitat]), p = ifelse(method == "net", 0.5, 0.3)
  )
  # the fit and its five goodness-of-fit refits
  expect_no_warning(
    fit <- pk_fit_occupancy(y, psi = ~habitat, p = ~method, site = site, visit = list(method = method), nsim = 5)
  )
  expect_identical(
    fit$coefficients$term, c("(Intercept)", "habitatriffle", "habitatrun", "(Intercept)", "methodtrap")
  )
  m <- unmarked::occu(~method ~ habitat, unmarked::unmarkedFrameOccu(
    y = y, siteCovs = data.frame(habitat = factor(site$habitat)),
    obsCovs = data.frame(method = factor(as.vector(t(method))))
  ))
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-10)
  expect_false(is.na(fit$diagnostics$value[fit$diagnostics$check == "gof"]))
})

test_that("a factor level that occurs only where there is no data costs the fit nothing", {
  skip_if_not_installed("unmarked")
  set.seed(21)
  # a site level found only at a site with no visit
  site <- data.frame(habitat = factor(c(rep(c("pool", "riffle"), 30), "weir")))
  y <- pk_sim_occupancy(61, 4, psi = 0.6, p = 0.45)
  y[61, ] <- NA
  expect_warning(fit <- pk_fit_occupancy(y, psi = ~habitat, site = site, nsim = 0), "1 site with no visit")
  expect_identical(fit$coefficients$term[fit$coefficients$parameter == "psi"], c("(Intercept)", "habitatriffle"))
  expect_true(all(is.finite(fit$coefficients$se)))
  expect_identical(fit$diagnostics$pass[1:3], c(TRUE, TRUE, TRUE))
  same <- pk_fit_occupancy(y[-61, ], psi = ~habitat, site = droplevels(site[-61, , drop = FALSE]), nsim = 0)
  expect_equal(fit$coefficients$estimate, same$coefficients$estimate, tolerance = 1e-10)

  # a visit value found only at a visit that was not made
  method <- matrix(rep(c("net", "trap"), length.out = 60 * 4), 60, 4)
  y2 <- pk_sim_occupancy(60, 4, psi = 0.6, p = 0.45)
  y2[5, 2] <- NA
  method[5, 2] <- "none"
  fit2 <- pk_fit_occupancy(y2, p = ~method, visit = list(method = method), nsim = 0)
  expect_identical(fit2$coefficients$term[fit2$coefficients$parameter == "p"], c("(Intercept)", "methodtrap"))
  expect_true(all(is.finite(fit2$coefficients$se)))
  expect_identical(fit2$diagnostics$pass[1:3], c(TRUE, TRUE, TRUE))
  expect_true(is.na(fit2$fitted$p[5, 2]))

  # the same through the formula: a numeric code, with a placeholder at the visit not made,
  # made a factor by the formula itself
  code <- matrix(rep(c(1, 2), length.out = 60 * 4), 60, 4)
  code[5, 2] <- 99
  fit3 <- pk_fit_occupancy(y2, p = ~ factor(code), visit = list(code = code), nsim = 0)
  expect_identical(fit3$coefficients$term[fit3$coefficients$parameter == "p"], c("(Intercept)", "factor(code)2"))
  expect_true(all(is.finite(fit3$coefficients$se)))
  expect_lt(max(fit3$coefficients$se), 5)
  expect_identical(fit3$diagnostics$pass[1:3], c(TRUE, TRUE, TRUE))
  expect_equal(fit3$coefficients$estimate, fit2$coefficients$estimate, tolerance = 1e-8)
})

test_that("a formula function that refuses NA still fits when a visit was not made", {
  skip_if_not_installed("unmarked")
  # poly() stops on a missing value. The covariate is complete; only the history has gaps.
  set.seed(22)
  temp <- matrix(stats::rnorm(80 * 5), 80, 5)
  y <- pk_sim_occupancy(80, 5, psi = 0.6, p = stats::plogis(-0.4 + 0.8 * temp - 0.3 * temp^2), missing = 0.15)
  expect_gt(sum(is.na(y)), 20)
  fit <- pk_fit_occupancy(y, p = ~ poly(temp, 2), visit = list(temp = temp), nsim = 0)
  expect_identical(fit$coefficients$term[-1], c("(Intercept)", "poly(temp, 2)1", "poly(temp, 2)2"))
  expect_true(all(is.finite(fit$coefficients$se)))
  # the same model through unmarked directly: the basis differs (its poly() also sees the
  # covariate at visits not made), so the likelihood and the fitted values are what must agree
  m <- occu_direct(~ poly(temp, 2) ~ 1, y, visit = list(temp = temp))
  expect_equal(fit$loglik, -m@negLogLike, tolerance = 1e-6)
  p_unmarked <- matrix(unmarked::predict(m, type = "det")$Predicted, 80, 5, byrow = TRUE)
  expect_equal(fit$fitted$p[!is.na(y)], p_unmarked[!is.na(y)], tolerance = 1e-4)
  expect_equal(fit$estimates$estimate[1], unname(stats::plogis(unmarked::coef(m)[[1]])), tolerance = 1e-4)
  # and the covariate itself may be NA where there was no visit
  temp_na <- temp
  temp_na[is.na(y)] <- NA
  fit_na <- pk_fit_occupancy(y, p = ~ poly(temp, 2), visit = list(temp = temp_na), nsim = 0)
  expect_equal(fit_na$loglik, fit$loglik, tolerance = 1e-6)
  expect_equal(fit_na$fitted$p[!is.na(y)], fit$fitted$p[!is.na(y)], tolerance = 1e-4)
})

# peek builds each design once, from the data the fit keeps (sites with a visit; visits that
# were made), and unmarked fits those columns. So a function of a covariate in a formula is
# worked out from those data alone, and a value where there is no data changes nothing.
test_that("a value at a visit not made changes nothing, whatever the formula does with the covariate", {
  skip_if_not_installed("unmarked")
  set.seed(23)
  n <- 150
  temp <- matrix(stats::rnorm(n * 5, 10, 3), n, 5)
  y <- pk_sim_occupancy(n, 5, psi = 0.6, p = stats::plogis(-0.5 + 0.25 * (temp - 10)), missing = 0.3)
  y[1, 1] <- NA
  made <- !is.na(y)
  wild <- temp
  wild[!made] <- 1000
  gone <- temp
  gone[!made] <- NA
  formulas <- list(
    ~temp, ~ log(temp + 20), ~ scale(temp), ~ poly(temp, 2), ~ I(temp > stats::median(temp)),
    ~ factor(round(temp) %% 3), ~ cut(temp, 3)
  )
  for (f in formulas) {
    as_is <- pk_fit_occupancy(y, p = f, visit = list(temp = temp), nsim = 0)
    for (other in list(wild, gone)) {
      fit <- pk_fit_occupancy(y, p = f, visit = list(temp = other), nsim = 0)
      expect_identical(fit$coefficients$term, as_is$coefficients$term, info = deparse(f))
      expect_equal(fit$coefficients$estimate, as_is$coefficients$estimate, tolerance = 1e-8, info = deparse(f))
      expect_equal(fit$loglik, as_is$loglik, tolerance = 1e-10, info = deparse(f))
      expect_equal(fit$estimates$estimate, as_is$estimates$estimate, tolerance = 1e-8, info = deparse(f))
    }
    expect_true(all(is.finite(as_is$coefficients$se)), info = deparse(f))
  }
})

test_that("scale(), poly() and a split at the median are those of the visits made, checked by hand", {
  skip_if_not_installed("unmarked")
  set.seed(24)
  n <- 150
  temp <- matrix(stats::rnorm(n * 5, 10, 3), n, 5)
  y <- pk_sim_occupancy(n, 5, psi = 0.6, p = stats::plogis(-0.5 + 0.25 * (temp - 10)), missing = 0.3)
  made <- !is.na(y)

  # scale(): standardised by hand over the visits made, then fitted by unmarked as a plain number
  z <- (temp - mean(temp[made])) / stats::sd(temp[made])
  fit <- pk_fit_occupancy(y, p = ~ scale(temp), visit = list(temp = temp), nsim = 0)
  m <- occu_direct(~ z ~ 1, y, visit = list(z = z))
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-8)
  # unmarked alone standardises over every cell it is given, visits not made included
  m_all <- occu_direct(~ scale(temp) ~ 1, y, visit = list(temp = temp))
  expect_equal(fit$loglik, -m_all@negLogLike, tolerance = 1e-6)
  # predict() carries the same centre and scale to new values
  b <- fit$coefficients$estimate[2:3]
  at <- c(8, 12)
  expect_equal(
    predict(fit, data.frame(temp = at), parameter = "p")$estimate,
    stats::plogis(b[1] + b[2] * (at - mean(temp[made])) / stats::sd(temp[made])), tolerance = 1e-10
  )

  # a split at the median: the median of the visits made
  high <- matrix(as.numeric(temp > stats::median(temp[made])), n, 5)
  fit <- pk_fit_occupancy(y, p = ~ I(temp > stats::median(temp)), visit = list(temp = temp), nsim = 0)
  m <- occu_direct(~ high ~ 1, y, visit = list(high = high))
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-8)
  expect_equal(fit$loglik, -m@negLogLike, tolerance = 1e-10)

  # poly(): the orthogonal basis of the visits made
  basis <- stats::poly(temp[made], 2)
  p1 <- p2 <- matrix(0, n, 5)
  p1[made] <- basis[, 1]
  p2[made] <- basis[, 2]
  fit <- pk_fit_occupancy(y, p = ~ poly(temp, 2), visit = list(temp = temp), nsim = 0)
  m <- occu_direct(~ p1 + p2 ~ 1, y, visit = list(p1 = p1, p2 = p2))
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-6)
})

test_that("a function of a site covariate is worked out from the sites with a visit", {
  skip_if_not_installed("unmarked")
  set.seed(25)
  site <- data.frame(elev = stats::rnorm(81, 500, 100))
  y <- pk_sim_occupancy(81, 4, psi = stats::plogis((site$elev - 500) / 100), p = 0.45)
  y[81, ] <- NA
  site$elev[81] <- 9000
  expect_warning(fit <- pk_fit_occupancy(y, psi = ~ scale(elev), site = site, nsim = 0), "1 site with no visit")
  kept <- site$elev[-81]
  z <- data.frame(z = (kept - mean(kept)) / stats::sd(kept))
  m <- occu_direct(~ 1 ~ z, y[-81, ], site = z)
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-8)
})

test_that("a formula that gives a value that is not finite where there is data is refused", {
  skip_if_not_installed("unmarked")
  set.seed(26)
  y <- pk_sim_occupancy(40, 4, psi = 0.6, p = 0.4)
  days <- matrix(3, 40, 4)
  days[2, 3] <- 0
  # peek's own refusal, naming the part: without it the optimiser stops with "initial value in
  # 'vmmin' is not finite", which a looser pattern would take for this one
  expect_error(
    pk_fit_occupancy(y, p = ~ log(days), visit = list(days = days), nsim = 0),
    "formula for `p` gives a value that is not finite where there is data", fixed = TRUE
  )
  expect_error(
    pk_fit_occupancy(y, psi = ~ log(x), site = data.frame(x = c(0, rep(1, 39))), nsim = 0),
    "formula for `psi` gives a value that is not finite where there is data", fixed = TRUE
  )
  expect_error(pk_fit_occupancy(y, psi = ~0, nsim = 0), "formula for `psi` has no term to estimate", fixed = TRUE)
  expect_error(pk_fit_occupancy(y, p = ~0, nsim = 0), "formula for `p` has no term to estimate", fixed = TRUE)
})

test_that("a formula peek cannot fit as written is refused, not fitted as something else", {
  skip_if_not_installed("unmarked")
  set.seed(27)
  y <- pk_sim_occupancy(60, 4, psi = 0.6, p = 0.4)
  temp <- matrix(stats::rnorm(240), 60, 4)
  eff <- matrix(stats::runif(240, 1, 7), 60, 4)
  site <- data.frame(x = stats::rnorm(60), g = rep(1:6, 10))
  # an offset is left out of a design matrix, so the fit would be the model without it
  expect_error(
    pk_fit_occupancy(y, p = ~ temp + offset(log(eff)), visit = list(temp = temp, eff = eff), nsim = 0),
    "formula for `p` has an offset", fixed = TRUE
  )
  expect_error(
    pk_fit_occupancy(y, psi = ~ offset(x), site = site, nsim = 0), "formula for `psi` has an offset", fixed = TRUE
  )
  # unmarked reads `(1 | g)` as a random effect; in a design matrix it is a logical "or"
  expect_error(pk_fit_occupancy(y, psi = ~ (1 | g), site = site, nsim = 0), "formula for `psi` has a `|`", fixed = TRUE)
  expect_error(
    pk_fit_occupancy(y, p = ~ temp + (1 | g), site = site, visit = list(temp = temp), nsim = 0),
    "formula for `p` has a `|`", fixed = TRUE
  )
})

test_that("a site covariate may be missing at a site with no visit, and nowhere else", {
  skip_if_not_installed("unmarked")
  set.seed(28)
  site <- data.frame(elev = stats::rnorm(61))
  y <- pk_sim_occupancy(61, 4, psi = stats::plogis(site$elev), p = 0.45)
  y[61, ] <- NA
  site$elev[61] <- NA
  expect_warning(fit <- pk_fit_occupancy(y, psi = ~elev, site = site, nsim = 0), "1 site with no visit")
  same <- pk_fit_occupancy(y[-61, ], psi = ~elev, site = site[-61, , drop = FALSE], nsim = 0)
  expect_equal(fit$coefficients$estimate, same$coefficients$estimate, tolerance = 1e-10)
  site$elev[3] <- NA
  expect_error(
    suppressWarnings(pk_fit_occupancy(y, psi = ~elev, site = site, nsim = 0)),
    "`site` has a missing value in a covariate the model uses, at a site that was visited", fixed = TRUE
  )
})

# What a fit reports at a boundary (peek#19). `interval` is the three columns that are a
# measure of precision, and `flagged()` the parameters whose boundary rows of one kind failed.
interval <- c("se", "lower", "upper")
flagged <- function(fit, check = c("boundary", "boundary_fitted")) {
  d <- fit$diagnostics
  unique(d$parameter[d$check %in% check & !is.na(d$pass) & !d$pass])
}

test_that("a parameter on the boundary keeps its estimate and reports no standard error or interval", {
  skip_if_not_installed("unmarked")
  # one detection in three visits at each of 30 sites: nothing in the data says any site is empty
  y <- matrix(0L, 30, 3)
  y[cbind(1:30, rep(1:3, 10))] <- 1L
  fit <- pk_fit_occupancy(y, nsim = 0)
  expect_identical(flagged(fit), "psi")
  expect_gt(fit$estimates$estimate[1], 0.99)
  expect_true(all(is.na(fit$estimates[1, interval])))
  # detection is not on the boundary, and its row is the one the fit computed
  d <- peek:::occupancy_data(y, ~1, ~1, NULL, NULL)
  core <- peek:::occupancy_core(d, d$y, 0.95)
  expect_identical(fit$estimates[2, ], core$estimates[2, ])
  expect_false(anyNA(fit$estimates[2, interval]))
  expect_identical(fit$estimates$estimate, core$estimates$estimate)
  # the coefficients are where the optimiser stopped, and stay as it left them
  expect_identical(fit$coefficients, core$coefficients)
  expect_gt(fit$coefficients$estimate[1], stats::qlogis(0.99))
})

test_that("with a factor, the headline row is the value at the mean of the design's columns", {
  skip_if_not_installed("unmarked")
  set.seed(41)
  pass <- matrix(as.character(rep(1:3, each = 150)), 150, 3)
  y <- pk_sim_occupancy(150, 3, psi = 0.7, p = c(0.6, 0.4, 0.2))
  fit <- pk_fit_occupancy(y, p = ~pass, visit = list(pass = pass), nsim = 0)
  each <- predict(fit, data.frame(pass = c("1", "2", "3")), parameter = "p")$estimate
  # the mean of the fitted logits carried back, which is no pass's detection and not their mean
  expect_equal(fit$estimates$estimate[2], stats::plogis(mean(stats::qlogis(each))))
  expect_false(isTRUE(all.equal(fit$estimates$estimate[2], mean(each))))
  expect_length(flagged(fit), 0)
  expect_false(anyNA(fit$estimates[interval]))
})

test_that("a factor level detected at every visit is flagged by its fitted values, and loses its own interval", {
  skip_if_not_installed("unmarked")
  set.seed(42)
  pass <- matrix(as.character(rep(1:3, each = 150)), 150, 3)
  # the species is seen on the first pass wherever it is
  y <- pk_sim_occupancy(150, 3, psi = 0.7, p = c(1, 0.4, 0.2))
  fit <- suppressWarnings(pk_fit_occupancy(y, p = ~pass, visit = list(pass = pass), nsim = 0))
  # the headline row, 0.95, does not see it
  expect_length(flagged(fit, "boundary"), 0)
  expect_identical(flagged(fit, "boundary_fitted"), "p")
  each <- predict(fit, data.frame(pass = c("1", "2", "3")), parameter = "p")
  expect_false(anyNA(each$estimate))
  expect_gt(each$estimate[1], 0.99)
  # the pass that ran away has no interval; the other two are sound and keep theirs
  expect_true(all(is.na(each[1, interval])))
  expect_false(anyNA(each[2:3, interval]))
  # the row of estimates is not itself at 0 or 1, so it is the fit's to report
  expect_false(anyNA(fit$estimates[interval]))
  # occupancy is not flagged, and predict() says so
  expect_false(anyNA(predict(fit)[interval]))
})

test_that("a covariate that splits the sites is flagged, and occupancy on either side has no interval", {
  skip_if_not_installed("unmarked")
  set.seed(21)
  n_flagged <- 0L
  first <- NULL
  for (i in 1:20) {
    elev <- stats::rnorm(80)
    y <- pk_sim_occupancy(80, 4, psi = as.numeric(elev > 0), p = 0.9)
    fit <- suppressWarnings(pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = elev), nsim = 0))
    hit <- "psi" %in% flagged(fit, "boundary_fitted")
    n_flagged <- n_flagged + hit
    # the first fit the fitted values flag, whichever survey that is on this platform
    if (hit && is.null(first)) first <- fit
  }
  # measured: all 20, and 199 of the first 200. Where the search stops differs by platform.
  expect_gte(n_flagged, 18L)
  expect_false("p" %in% flagged(first))
  # the row of estimates has no interval exactly when its own boundary row fails
  expect_identical(all(is.na(first$estimates[1, interval])), "psi" %in% flagged(first, "boundary"))
  expect_false(anyNA(first$estimates[2, interval]))
  at <- predict(first, data.frame(elev = c(-1, 1)))
  expect_false(anyNA(at$estimate))
  expect_true(all(is.na(at[interval])))
  expect_false(anyNA(predict(first, parameter = "p")[interval]))
})

test_that("a sound slope is not flagged, flat or steep, and keeps its interval near 0 and 1", {
  skip_if_not_installed("unmarked")
  set.seed(24)
  elev <- stats::rnorm(80)
  flat <- pk_fit_occupancy(pk_sim_occupancy(80, 4, psi = 0.5, p = 0.5), psi = ~elev, site = data.frame(elev = elev),
                           nsim = 0)
  expect_length(flagged(flat), 0)
  expect_false(anyNA(flat$estimates[interval]))
  set.seed(27)
  elev <- stats::rnorm(150)
  y <- pk_sim_occupancy(150, 4, psi = stats::plogis(3 * elev), p = 0.5)
  steep <- pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = elev), nsim = 0)
  expect_length(flagged(steep), 0)
  # a real effect this steep puts sites within 0.01 of 0 and 1; the fit is sound there
  expect_gt(mean(pmin(steep$fitted$psi, 1 - steep$fitted$psi) < 0.01), 0.05)
  at <- predict(steep, data.frame(elev = c(-3, 3)))
  expect_true(all(pmin(at$estimate, 1 - at$estimate) < 0.01))
  expect_false(anyNA(at[interval]))
})

test_that("a factor level with the species at every one of its few sites is flagged, however the factor is coded", {
  skip_if_not_installed("unmarked")
  set.seed(44)
  hab <- factor(rep(c("b", "a"), c(5, 195)))
  y <- pk_sim_occupancy(200, 5, psi = ifelse(hab == "b", 1, 0.5), p = 0.5)
  y[hab == "b", 1] <- 1L
  for (formula in list(~hab, ~ 0 + hab)) {
    fit <- suppressWarnings(pk_fit_occupancy(y, psi = formula, site = data.frame(hab = hab), nsim = 0))
    expect_length(flagged(fit, "boundary"), 0)
    expect_identical(flagged(fit, "boundary_fitted"), "psi")
    each <- predict(fit, data.frame(hab = c("a", "b")))
    expect_gt(each$estimate[2], 0.99)
    expect_true(all(is.na(each[2, interval])))
    expect_false(anyNA(each[1, interval]))
  }
})

test_that("a steep effect fitted with a quadratic: its tail is flagged, and only the tail loses its interval", {
  skip_if_not_installed("unmarked")
  set.seed(45)
  x <- stats::rnorm(300, 10, 1)
  y <- pk_sim_occupancy(300, 5, psi = stats::plogis(2.5 * (x - 10)), p = 0.5)
  fit <- pk_fit_occupancy(y, psi = ~ x + I(x^2), site = data.frame(x = x), nsim = 0)
  # sound, and with sites fitted within 0.01 of 0 or 1 that the data do not pin down
  expect_length(flagged(fit, "boundary"), 0)
  expect_identical(flagged(fit, "boundary_fitted"), "psi")
  expect_false(anyNA(fit$estimates[interval]))
  at <- predict(fit, data.frame(x = c(min(x), 10, max(x))))
  expect_false(anyNA(at[2, interval]))
  expect_true(anyNA(at[c(1, 3), "lower"]))
  # every prediction with no interval is itself near 0 or 1
  all_sites <- predict(fit, data.frame(x = x))
  blank <- is.na(all_sites$lower)
  expect_gt(sum(blank), 0)
  expect_lt(mean(blank), 0.5)
  expect_true(all(pmin(all_sites$estimate, 1 - all_sites$estimate)[blank] < 0.01))
})
