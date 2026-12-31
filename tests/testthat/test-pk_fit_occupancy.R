# The fit is unmarked::occu() behind peek's interface, so each test of the numbers compares
# against occu() called directly on the same data.
sim_survey <- function(n_site = 120, n_visit = 5, psi = 0.6, p = 0.4, missing = 0, seed = 11) {
  set.seed(seed)
  pk_sim_occupancy(n_site, n_visit, psi = psi, p = p, missing = missing)
}
occu_direct <- function(formula, y, site = NULL, visit = NULL, ...) {
  unmarked::occu(formula, unmarked::unmarkedFrameOccu(y = y, siteCovs = site, obsCovs = visit), ...)
}
# the tolerance the fit hands unmarked where a design is searched on its form (peek#85): an
# independent search held to the fit at 1e-6 needs it too, since at unmarked's default either
# can stop up to 1e-3 short of the top
tight <- list(reltol = 1e-12, maxit = 1000)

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
  m <- occu_direct(~1 ~ elev + habitat, y, site = site, control = tight)

  co <- fit$coefficients
  expect_named(co, c("parameter", "term", "estimate", "se", "lower", "upper"))
  expect_identical(co$parameter, c(rep("psi", 4), "p"))
  expect_identical(co$term, c("(Intercept)", "elev", "habitatb", "habitatc", "(Intercept)"))
  expect_equal(co$estimate, unname(unmarked::coef(m)), tolerance = 1e-5)
  expect_equal(co$se, unname(sqrt(diag(unmarked::vcov(m)))), tolerance = 1e-5)
  # fitted psi, site by site, from our design matrix against unmarked's own
  expect_equal(fit$fitted$psi, unmarked::predict(m, type = "state")$Predicted, tolerance = 1e-5)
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
  m <- occu_direct(~ log(effort) ~ 1, y, visit = list(effort = effort), control = tight)
  expect_identical(fit$coefficients$term, c("(Intercept)", "(Intercept)", "log(effort)"))
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 5e-5)
  p_unmarked <- matrix(unmarked::predict(m, type = "det")$Predicted, 100, 6, byrow = TRUE)
  expect_equal(fit$fitted$p[!is.na(y)], p_unmarked[!is.na(y)], tolerance = 1e-5)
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
    m <- occu_direct(~ pass + road ~ 1, y, site = site, visit = list(pass = pass), control = tight),
    "Converting them to factors"
  )
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-5)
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
  # From its default start occu() on the design as written stops at psi = 1 on this survey
  # (logit 14.6), so the oracle is occu() started at the fit: it stays there, and its likelihood
  # beats the default's. Detection's design has two columns, so the fit searches its form, from
  # which the default start reaches the top as well (peek#85): the data's start was kept here
  # before.
  m_default <- occu_direct(~effort ~ 1, y, visit = list(effort = eff))
  expect_gt(unmarked::coef(m_default)[[1]], 10)
  expect_identical(fit$convergence$start, "default")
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
  m <- occu_direct(~ row ~ row, y, site = site["row"], control = tight)
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-5)
  expect_equal(fit$fitted$psi, unmarked::predict(m, type = "state")$Predicted, tolerance = 1e-5)
  p_unmarked <- matrix(unmarked::predict(m, type = "det")$Predicted, 100, 5, byrow = TRUE)
  expect_equal(fit$fitted$p, p_unmarked, tolerance = 1e-5)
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
  m <- occu_direct(~ effort ~ elev + habitat, y[-gone, ], site = kept, visit = list(effort = effort[-gone, ]),
                   control = tight)
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 5e-5)
  expect_identical(fit$n[["sites"]], 57L)
  expect_identical(length(fit$fitted$psi), 57L)
  expect_equal(fit$fitted$psi, unmarked::predict(m, type = "state")$Predicted, tolerance = 1e-5)
  expect_identical(dim(fit$fitted$p), c(57L, 4L))
  # its rows are the kept sites in the order of `y`, as `fitted$psi` is, and NA at a visit not made
  p_direct <- matrix(unmarked::predict(m, type = "det")$Predicted, 57, 4, byrow = TRUE)
  p_direct[is.na(y[-gone, ])] <- NA
  expect_equal(fit$fitted$p, p_direct, tolerance = 1e-5)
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
  ), control = tight)
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-5)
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
  m <- occu_direct(~ z ~ 1, y, visit = list(z = z), control = tight)
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 5e-5)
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
  m <- occu_direct(~ high ~ 1, y, visit = list(high = high), control = tight)
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 5e-5)
  expect_equal(fit$loglik, -m@negLogLike, tolerance = 1e-10)

  # poly(): the orthogonal basis of the visits made
  basis <- stats::poly(temp[made], 2)
  p1 <- p2 <- matrix(0, n, 5)
  p1[made] <- basis[, 1]
  p2[made] <- basis[, 2]
  fit <- pk_fit_occupancy(y, p = ~ poly(temp, 2), visit = list(temp = temp), nsim = 0)
  m <- occu_direct(~ p1 + p2 ~ 1, y, visit = list(p1 = p1, p2 = p2), control = tight)
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 5e-5)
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
  m <- occu_direct(~ 1 ~ z, y[-81, ], site = z, control = tight)
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-5)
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
  # seed 45 until the fit searched the form (peek#85): its tail was flagged there only because
  # the search on the design as written stopped short of the top
  set.seed(4)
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

# The probability that a site holds the species, given what its visits showed (peek#20). The
# likelihood sums that state out; `fit$states$site` gives it back, one row per fitted site.
state_cols <- c("site", "detected", "estimate", "se", "lower", "upper")
# the same probability from unmarked: the mean of its conditional distribution of the state
state_direct <- function(m) as.vector(unmarked::bup(unmarked::ranef(m), stat = "mean"))

test_that("the state table has one row per fitted site, and a detected site is known to hold the species", {
  skip_if_not_installed("unmarked")
  y <- sim_survey()
  fit <- pk_fit_occupancy(y, nsim = 0)
  expect_named(fit$states, "site")
  s <- fit$states$site
  expect_s3_class(s, "data.frame")
  expect_named(s, state_cols)
  # what the fit function handed the boundary rule is not left on the table
  expect_setequal(names(attributes(s)), c("names", "row.names", "class"))
  expect_identical(s$site, seq_len(nrow(y)))
  expect_type(s$detected, "logical")
  expect_identical(s$detected, unname(rowSums(y) > 0))
  expect_true(any(s$detected) && any(!s$detected))
  expect_identical(s[s$detected, c("estimate", "se", "lower", "upper")],
                   data.frame(estimate = 1, se = 0, lower = 1, upper = 1)[rep(1, sum(s$detected)), ],
                   ignore_attr = TRUE)
  u <- s[!s$detected, ]
  expect_true(all(u$lower < u$estimate & u$estimate < u$upper))
  expect_true(all(u$se > 0))
  # five empty visits leave a site less likely to hold the species than occupancy says
  expect_true(all(u$estimate < fit$estimates$estimate[1]))
})

test_that("the state probability is psi * prod(1 - p) / (psi * prod(1 - p) + 1 - psi) over the visits made", {
  skip_if_not_installed("unmarked")
  y <- sim_survey(n_site = 80, n_visit = 4, psi = 0.5, p = 0.3, seed = 61)
  empty <- which(rowSums(y) == 0)
  # sites with no detection and four, three and one visits made, and one site with no visit
  y[empty[1], 2] <- NA
  y[empty[2], 2:4] <- NA
  y[empty[3], ] <- NA
  expect_warning(fit <- pk_fit_occupancy(y, nsim = 0), "1 site with no visit")
  psi <- fit$estimates$estimate[1]
  p <- fit$estimates$estimate[2]
  by_hand <- function(visits) psi * (1 - p)^visits / (psi * (1 - p)^visits + 1 - psi)
  s <- fit$states$site
  at <- function(i) s$estimate[s$site == i]
  expect_equal(at(empty[4]), by_hand(4), tolerance = 1e-12)
  expect_equal(at(empty[1]), by_hand(3), tolerance = 1e-12)
  expect_equal(at(empty[2]), by_hand(1), tolerance = 1e-12)
  expect_gt(at(empty[2]), at(empty[1]))
  expect_gt(at(empty[1]), at(empty[4]))
  # `site` is the row of `y` as it was passed: the site with no visit is a gap, not a shift
  expect_identical(s$site, setdiff(seq_len(80), empty[3]))
  expect_identical(nrow(s), 79L)
  expect_identical(s$detected, unname(rowSums(y, na.rm = TRUE) > 0)[-empty[3]])
})

test_that("the state probability is unmarked's, with and without covariates and missing visits", {
  skip_if_not_installed("unmarked")
  y <- sim_survey()
  expect_equal(pk_fit_occupancy(y, nsim = 0)$states$site$estimate, state_direct(occu_direct(~ 1 ~ 1, y)),
               tolerance = 1e-8)

  y <- sim_survey(missing = 0.2, seed = 62)
  expect_equal(pk_fit_occupancy(y, nsim = 0)$states$site$estimate, state_direct(occu_direct(~ 1 ~ 1, y)),
               tolerance = 1e-8)

  set.seed(63)
  site <- data.frame(elev = stats::rnorm(150))
  effort <- matrix(stats::runif(150 * 5, 1, 7), 150, 5)
  y <- pk_sim_occupancy(150, 5, psi = stats::plogis(0.2 + site$elev), p = stats::plogis(-2 + 0.4 * effort),
                        missing = 0.15)
  # a site whose visits are all missing is in neither fit
  kept <- rowSums(!is.na(y)) > 0
  expect_false(all(kept))
  fit <- suppressWarnings(
    pk_fit_occupancy(y, psi = ~elev, p = ~effort, site = site, visit = list(effort = effort), nsim = 0)
  )
  m <- occu_direct(~ effort ~ elev, y[kept, ], site = site[kept, , drop = FALSE], visit = list(effort = effort[kept, ]),
                   control = tight)
  expect_identical(fit$states$site$site, which(kept))
  expect_equal(fit$states$site$estimate, state_direct(m), tolerance = 1e-5)
  # with covariates the sites with no detection differ
  expect_gt(stats::sd(fit$states$site$estimate[!fit$states$site$detected]), 0.05)
})

test_that("the state's interval is a Wald interval on the logit scale, from the gradient in every coefficient", {
  skip_if_not_installed("unmarked")
  set.seed(64)
  site <- data.frame(elev = stats::rnorm(150))
  effort <- matrix(stats::runif(150 * 5, 1, 7), 150, 5)
  y <- pk_sim_occupancy(150, 5, psi = stats::plogis(0.2 + site$elev), p = stats::plogis(-2 + 0.4 * effort),
                        missing = 0.15)
  fit <- pk_fit_occupancy(y, psi = ~elev, p = ~effort, site = site, visit = list(effort = effort), nsim = 0)
  n_psi <- ncol(fit$designs$psi$x)
  made <- !is.na(fit$data$y)
  # the logit of each site's probability as a function of the coefficients, written out
  logit_state <- function(beta) {
    p <- matrix(stats::plogis(drop(fit$designs$p$x %*% beta[-seq_len(n_psi)])), nrow(made), ncol(made), byrow = TRUE)
    drop(fit$designs$psi$x %*% beta[seq_len(n_psi)]) + rowSums(log(1 - p) * made)
  }
  beta <- fit$coefficients$estimate
  h <- 1e-6
  jac <- vapply(seq_along(beta), function(k) {
    step <- replace(numeric(length(beta)), k, h)
    (logit_state(beta + step) - logit_state(beta - step)) / (2 * h)
  }, numeric(nrow(made)))
  se <- sqrt(rowSums((jac %*% fit$vcov) * jac))
  ref <- peek:::wald_logit(logit_state(beta), se, 0.95)
  s <- fit$states$site
  u <- !s$detected
  expect_equal(s$estimate[u], ref$estimate[u], tolerance = 1e-10)
  expect_equal(s$se[u], ref$se[u], tolerance = 1e-6)
  expect_equal(s$lower[u], ref$lower[u], tolerance = 1e-6)
  expect_equal(s$upper[u], ref$upper[u], tolerance = 1e-6)
  # detection's coefficients are part of it: an interval from occupancy's alone is narrower
  i <- seq_len(n_psi)
  psi_only <- sqrt(rowSums((jac[, i] %*% fit$vcov[i, i]) * jac[, i]))
  expect_true(all(se[u] > psi_only[u]))
})

test_that("the state's interval is at the fit's level", {
  skip_if_not_installed("unmarked")
  y <- sim_survey()
  s95 <- pk_fit_occupancy(y, nsim = 0)$states$site
  s80 <- pk_fit_occupancy(y, nsim = 0, level = 0.8)$states$site
  u <- !s95$detected
  expect_identical(s80$estimate, s95$estimate)
  expect_identical(s80$se, s95$se)
  eta <- stats::qlogis(s95$estimate[u])
  se_eta <- s95$se[u] / (s95$estimate[u] * (1 - s95$estimate[u]))
  expect_equal(s80$lower[u], stats::plogis(eta - stats::qnorm(0.9) * se_eta), tolerance = 1e-8)
  expect_equal(s80$upper[u], stats::plogis(eta + stats::qnorm(0.9) * se_eta), tolerance = 1e-8)
  expect_true(all(s80$upper[u] - s80$lower[u] < s95$upper[u] - s95$lower[u]))
})

test_that("with no covariance, a site with no detection has its probability and no interval", {
  skip_if_not_installed("unmarked")
  y <- sim_survey()
  d <- peek:::occupancy_data(y, ~1, ~1, NULL, NULL)
  core <- peek:::occupancy_core(d, d$y, 0.95)
  with <- peek:::occupancy_states(d, core, 0.95)$site
  core$vcov <- NULL
  without <- peek:::occupancy_states(d, core, 0.95)$site
  u <- !with$detected
  expect_identical(without$estimate, with$estimate)
  expect_false(anyNA(with[u, interval]))
  expect_true(all(is.na(without[u, interval])))
  expect_identical(without[!u, ], with[!u, ], ignore_attr = TRUE)
})

test_that("where the boundary check flags psi, a site with no detection keeps its probability and no interval", {
  skip_if_not_installed("unmarked")
  # low detection and few visits: in some surveys nothing says any site is empty
  set.seed(65)
  found <- FALSE
  for (i in 1:40) {
    y <- pk_sim_occupancy(100, 3, psi = 0.5, p = 0.1)
    fit <- pk_fit_occupancy(y, nsim = 0)
    if ("psi" %in% flagged(fit, "boundary")) {
      found <- TRUE
      break
    }
  }
  expect_true(found)
  s <- fit$states$site
  u <- !s$detected
  expect_gt(sum(u), 0)
  expect_false(anyNA(s$estimate))
  # one occupancy for every site, fitted at 1: so is every site
  expect_true(all(s$estimate[u] > 0.9))
  expect_true(all(is.na(s[u, interval])))
  # a site with a detection is known, whatever the fit
  expect_identical(unique(s[!u, c("estimate", "se", "lower", "upper")]),
                   data.frame(estimate = 1, se = 0, lower = 1, upper = 1), ignore_attr = TRUE)
  d <- peek:::occupancy_data(y, ~1, ~1, NULL, NULL)
  raw <- peek:::occupancy_states(d, peek:::occupancy_core(d, d$y, 0.95), 0.95)$site
  expect_identical(raw$estimate, s$estimate)
})

test_that("the flag alone takes the interval: no state and no fitted value need be stuck", {
  skip_if_not_installed("unmarked")
  # a large survey with the species nearly everywhere: occupancy is within 0.01 of 1 and well
  # measured, so the boundary row fails and nothing is stuck. In the fits before and after this
  # one every state is stuck as well, and would have no interval with or without the flag
  set.seed(5)
  y <- pk_sim_occupancy(5000, 5, psi = 0.995, p = 0.8)
  fit <- pk_fit_occupancy(y, nsim = 0)
  expect_identical(flagged(fit, "boundary"), "psi")
  d <- peek:::occupancy_data(y, ~1, ~1, NULL, NULL)
  raw <- peek:::occupancy_states(d, peek:::occupancy_core(d, d$y, 0.95), 0.95)$site
  s <- fit$states$site
  u <- !s$detected
  expect_gt(sum(u), 10)
  # as computed, each has an interval, and by the stuck rule alone each would keep it
  expect_false(anyNA(raw[u, interval]))
  limit <- stats::qnorm(0.975)
  own <- peek:::fitted_ratio(attr(raw, "link")$eta, attr(raw, "link")$se, 0.01)
  behind <- peek:::fitted_ratio(attr(raw, "inputs")$eta, attr(raw, "inputs")$se, 0.01)
  expect_false(any(own[u] < limit, na.rm = TRUE))
  expect_false(any(behind < limit, na.rm = TRUE))
  # the fit reports none, and keeps the values
  expect_true(all(is.na(s[u, interval])))
  expect_identical(s$estimate, raw$estimate)
  expect_true(all(s$estimate[u] > 0.01 & s$estimate[u] < 0.99))
})

test_that("a fit flagged by detection alone also reports no interval for a site's state", {
  skip_if_not_installed("unmarked")
  # every visit to a site with the species detects it: detection is at 1, occupancy is sound
  set.seed(66)
  y <- pk_sim_occupancy(100, 3, psi = 0.5, p = 1)
  fit <- suppressWarnings(pk_fit_occupancy(y, nsim = 0))
  expect_identical(flagged(fit, "boundary"), "p")
  s <- fit$states$site
  expect_true(all(is.na(s[!s$detected, interval])))
  expect_false(anyNA(s$estimate))
})

# The rule has an arm for each thing a state is computed from. Each of the next three fits is
# reached by one arm only, so a rule that lost that arm would show here and nowhere else.
arms <- function(fit, y, psi = ~1, p = ~1, site = NULL, visit = NULL) {
  d <- peek:::occupancy_data(y, psi, p, site, visit)
  raw <- peek:::occupancy_states(d, peek:::occupancy_core(d, d$y, fit$level), fit$level)$site
  limit <- stats::qnorm(1 - (1 - fit$level) / 2)
  stuck <- function(x) {
    z <- peek:::fitted_ratio(x$eta, x$se, 0.01)
    !is.na(z) & z < limit
  }
  inputs <- attr(raw, "inputs")
  n <- nrow(raw)
  is_psi <- seq_len(nrow(inputs)) <= n
  list(
    own = stuck(attr(raw, "link")),
    psi = seq_len(n) %in% inputs$row[is_psi & stuck(inputs)],
    p = seq_len(n) %in% inputs$row[!is_psi & stuck(inputs)]
  )
}

test_that("detection's flag alone takes the interval: nothing need be stuck", {
  skip_if_not_installed("unmarked")
  # nearly every visit to a site with the species finds it, and that is well measured
  set.seed(7)
  y <- pk_sim_occupancy(1000, 5, psi = 0.5, p = 0.995)
  fit <- pk_fit_occupancy(y, nsim = 0)
  expect_identical(flagged(fit), "p")
  s <- fit$states$site
  u <- !s$detected
  expect_gt(sum(u), 100)
  a <- arms(fit, y)
  expect_false(any(a$own[u] | a$psi[u] | a$p[u]))
  expect_true(all(is.na(s[u, interval])))
  expect_false(anyNA(s$estimate))
})

test_that("a fitted detection that is stuck takes the interval of the states computed from it, and no others", {
  skip_if_not_installed("unmarked")
  # the fourth visit never detects the species: its detection is fitted at 0 and not pinned down
  set.seed(3)
  obs <- matrix(as.character(rep(1:4, each = 200)), 200, 4)
  y <- pk_sim_occupancy(200, 4, psi = 0.5, p = c(0.5, 0.5, 0.5, 0))
  fit <- suppressWarnings(pk_fit_occupancy(y, p = ~obs, visit = list(obs = obs), nsim = 0))
  expect_length(flagged(fit, "boundary"), 0)
  expect_identical(flagged(fit, "boundary_fitted"), "p")
  s <- fit$states$site
  u <- !s$detected
  a <- arms(fit, y, p = ~obs, visit = list(obs = obs))
  # every site had the fourth visit, so every state is computed from that detection, and
  # neither the state itself nor occupancy is stuck
  expect_true(all(a$p))
  expect_false(any(a$own[u] | a$psi[u]))
  expect_true(all(is.na(s[u, interval])))
  expect_true(all(s$estimate[u] > 0.01 & s$estimate[u] < 0.99))
  # leave the fourth visit out at some sites: their states do not depend on it, and keep theirs
  y[1:60, 4] <- NA
  fit <- suppressWarnings(pk_fit_occupancy(y, p = ~obs, visit = list(obs = obs), nsim = 0))
  expect_identical(flagged(fit), "p")
  s <- fit$states$site
  u <- !s$detected
  without <- s$site <= 60
  expect_gt(sum(u & without), 5)
  expect_false(anyNA(s[u & without, interval]))
  expect_true(all(is.na(s[u & !without, interval])))
})

test_that("a state is held to the rule at the fit's level, not at 95%", {
  skip_if_not_installed("unmarked")
  at <- function(level) {
    set.seed(81)
    x <- stats::rnorm(300, 10, 1)
    y <- pk_sim_occupancy(300, 3, psi = stats::plogis(2.5 * (x - 10)), p = 0.4)
    fit <- pk_fit_occupancy(y, psi = ~ x + I(x^2), site = data.frame(x = x), nsim = 0, level = level)
    s <- fit$states$site
    a <- arms(fit, y, psi = ~ x + I(x^2), site = data.frame(x = x))
    blank <- !s$detected & is.na(s$lower)
    # the fit's own table agrees with the rule worked out here at that level
    expect_identical(blank, !s$detected & (a$own | a$psi | a$p))
    sum(blank)
  }
  # a wider interval reaches past one half from further away: measured 0, 6 and 15 sites
  n50 <- at(0.5)
  n95 <- at(0.95)
  n999 <- at(0.999)
  expect_lt(n50, n95)
  expect_lt(n95, n999)
})

test_that("a fit flagged by its fitted values alone blanks the states that are stuck, and keeps the rest", {
  skip_if_not_installed("unmarked")
  # a steep effect fitted with a quadratic, and few visits: in its low tail neither occupancy
  # nor three empty visits pin a site down
  steep <- function(seed) {
    set.seed(seed)
    x <- stats::rnorm(300, 10, 1)
    y <- pk_sim_occupancy(300, 3, psi = stats::plogis(2.5 * (x - 10)), p = 0.4)
    pk_fit_occupancy(y, psi = ~ x + I(x^2), site = data.frame(x = x), nsim = 0)
  }
  fit <- steep(81)
  expect_length(flagged(fit, "boundary"), 0)
  expect_identical(flagged(fit, "boundary_fitted"), "psi")
  s <- fit$states$site
  u <- !s$detected
  blank <- u & is.na(s$lower)
  expect_gt(sum(blank), 0)
  expect_gt(sum(u & !blank), 0)
  expect_true(all(is.na(s[blank, interval])))
  expect_false(anyNA(s[u & !blank, interval]))
  # and a state that kept its interval near 0 has one that stays below one half
  near <- u & !blank & s$estimate < 0.01
  expect_gt(sum(near), 0)
  expect_true(all(s$upper[near] < 0.5))
  # a state is blank wherever the occupancy it is computed from is, as predict() reports it,
  # though the state itself may sit well inside 0 and 1
  psi_blank <- is.na(predict(fit, data.frame(x = fit$data$site$x))$lower)
  expect_gt(sum(psi_blank & u), 0)
  expect_true(all(blank[psi_blank & u]))
  # the rule is each state's own: empty visits move a state's logit toward zero from its
  # occupancy's, so a state near 1 can be stuck in a fit no boundary check flags
  # seed 72 until the fit searched the form (peek#85), which takes that survey's stuck state away
  fit <- steep(31)
  expect_length(flagged(fit), 0)
  s <- fit$states$site
  blank <- !s$detected & is.na(s$lower)
  expect_identical(sum(blank), 1L)
  expect_gt(s$estimate[blank], 0.99)
})

test_that("a sound fit keeps every state's interval, near 0 included", {
  skip_if_not_installed("unmarked")
  # high detection and many visits: an empty site is almost surely empty, and the fit knows it
  y <- sim_survey(n_site = 150, n_visit = 6, psi = 0.5, p = 0.7, seed = 67)
  fit <- pk_fit_occupancy(y, nsim = 0)
  expect_length(flagged(fit), 0)
  s <- fit$states$site
  u <- !s$detected
  expect_true(all(s$estimate[u] < 0.01))
  expect_false(anyNA(s[interval]))
})

# The form a design is searched on (peek#85). A design of two or more columns that are not
# linearly dependent is handed to unmarked as the form `design_search()` gives it, over the rows
# with data, and the coefficients and their covariance are carried back to the design as written.
# A fit of one column a part, or of columns that are linearly dependent, is searched as written.

# x near 30 and its square, as #85 measured them
quadratic_survey <- function(seed) {
  set.seed(seed)
  x <- stats::rnorm(150, 30, 1)
  list(y = pk_sim_occupancy(150, 5, psi = stats::plogis(1.5 * (x - 30)), p = 0.4), site = data.frame(x = x))
}

test_that("a polynomial of a covariate far from zero is fitted as poly() of it is", {
  skip_if_not_installed("unmarked")
  # Searched on the design as written, unmarked stopped short of the top in these three surveys
  # by 5.96, 2.35 and 2.31 in log-likelihood with every check passing: the largest shortfalls of
  # #85's 120 surveys where neither fit failed a check (planning archive of #93, findings).
  for (seed in c(88, 46, 53)) {
    s <- quadratic_survey(seed)
    raw <- pk_fit_occupancy(s$y, psi = ~ x + I(x^2), site = s$site, nsim = 0)
    # poly(x, 2) spans the same columns, so the two models have one maximum: found here by
    # unmarked on poly's own columns, independent of peek's search
    pc <- stats::poly(s$site$x, 2)
    m <- occu_direct(~ 1 ~ a + b, s$y, site = data.frame(a = pc[, 1], b = pc[, 2]), control = tight)
    expect_lt(abs(raw$loglik + m@negLogLike), 1e-6)
    checks <- raw$diagnostics
    expect_identical(checks$pass[checks$check %in% c("optimiser", "hessian", "standard_errors")], rep(TRUE, 3))
    expect_false(anyNA(raw$coefficients))
    # and the fit says of occupancy what the fit of poly(x, 2) says
    orthogonal <- pk_fit_occupancy(s$y, psi = ~ poly(x, 2), site = s$site, nsim = 0)
    at <- data.frame(x = c(28.5, 30, 31.5))
    expect_equal(stats::predict(raw, at, parameter = "psi"), stats::predict(orthogonal, at, parameter = "psi"),
                 tolerance = 1e-6)
    expect_equal(raw$estimates, orthogonal$estimates, tolerance = 1e-6)
    expect_equal(raw$states$site, orthogonal$states$site, tolerance = 1e-6)
  }
})

# The block-diagonal map from the coefficients of each design as written to those of its form:
# a form's coefficients are R times the design's.
form_r <- function(fit) {
  y <- fit$data$y
  r <- list(
    psi = peek:::design_search(fit$designs$psi$x, rep(TRUE, nrow(y)))$r,
    p = peek:::design_search(fit$designs$p$x, as.vector(t(!is.na(y))))$r
  )
  n <- c(ncol(fit$designs$psi$x), ncol(fit$designs$p$x))
  out <- matrix(0, sum(n), sum(n))
  out[seq_len(n[1]), seq_len(n[1])] <- if (is.null(r$psi)) diag(n[1]) else r$psi
  out[n[1] + seq_len(n[2]), n[1] + seq_len(n[2])] <- if (is.null(r$p)) diag(n[2]) else r$p
  out
}

test_that("a design near zero is the fit of the design as written: coefficients, covariance and Hessian", {
  skip_if_not_installed("unmarked")
  set.seed(851)
  site <- data.frame(elev = stats::rnorm(120))
  temp <- matrix(stats::rnorm(120 * 5), 120, 5)
  y <- pk_sim_occupancy(120, 5, psi = stats::plogis(0.3 + 0.8 * site$elev), p = stats::plogis(-0.2 + 0.6 * temp),
                        missing = 0.15)
  # a value at a visit not made: detection's form is built over the visits made, so it is not seen
  temp[is.na(y)] <- 50
  fit <- pk_fit_occupancy(y, psi = ~elev, p = ~temp, site = site, visit = list(temp = temp), nsim = 0)
  expect_identical(nrow(fit$data$y), 120L)
  m <- occu_direct(~temp ~ elev, y, site = site, visit = list(temp = temp), control = tight)
  expect_lt(abs(fit$loglik + m@negLogLike), 1e-8)
  expect_equal(fit$coefficients$estimate, unname(unmarked::coef(m)), tolerance = 1e-6)
  expect_equal(unname(fit$vcov), unname(unmarked::vcov(m)), tolerance = 1e-6)
  # the Hessian is the search's, of the forms' coefficients: carried to the designs as written,
  # it is unmarked's there
  r <- form_r(fit)
  expect_false(isTRUE(all.equal(r, diag(4))))
  expect_equal(t(r) %*% fit$convergence$hessian %*% r, unname(m@opt$hessian), tolerance = 1e-6)
})

test_that("a fit of one column a part is occu()'s own, to the last digit", {
  skip_if_not_installed("unmarked")
  set.seed(852)
  site <- data.frame(x = stats::rnorm(100, 30, 1))
  y <- pk_sim_occupancy(100, 4, psi = stats::plogis(0.02 * site$x), p = 0.4)
  # an intercept alone cannot see a form; one column with no intercept is the case that can
  for (case in list(list(psi = ~ 0 + x, direct = ~ 1 ~ 0 + x), list(psi = ~1, direct = ~ 1 ~ 1))) {
    fit <- pk_fit_occupancy(y, psi = case$psi, site = site, nsim = 0)
    m <- occu_direct(case$direct, y, site = site)
    expect_identical(fit$convergence$start, "default")
    expect_identical(fit$loglik, -m@negLogLike)
    expect_identical(fit$coefficients$estimate, unname(unmarked::coef(m)))
    expect_identical(unname(fit$vcov), unname(unmarked::vcov(m)))
    expect_identical(fit$convergence$hessian, m@opt$hessian)
  }
})

test_that("columns that are linearly dependent are searched as written, and fail the Hessian check", {
  skip_if_not_installed("unmarked")
  set.seed(853)
  site <- data.frame(x = stats::rnorm(100))
  site$twice <- 2 * site$x
  y <- pk_sim_occupancy(100, 4, psi = stats::plogis(0.4 + 0.5 * site$x), p = 0.4)
  fit <- suppressWarnings(pk_fit_occupancy(y, psi = ~ x + twice, site = site, nsim = 0))
  m <- suppressWarnings(occu_direct(~ 1 ~ x + twice, y, site = site))
  expect_identical(fit$loglik, -m@negLogLike)
  expect_identical(fit$convergence$hessian, m@opt$hessian)
  # whether the near-singular Hessian then inverts to finite standard errors is the platform's
  # arithmetic: on macOS it does not, on GitHub's Linux runner it does, so `standard_errors` is
  # not held here
  checks <- fit$diagnostics
  expect_false(checks$pass[checks$check == "hessian"])
})

test_that("the goodness-of-fit refit searches on the form, as the fit does", {
  skip_if_not_installed("unmarked")
  s <- quadratic_survey(88)
  fit <- pk_fit_occupancy(s$y, psi = ~ x + I(x^2), site = s$site, nsim = 0)
  set.seed(854)
  sim <- peek:::gof_simulate(fit)
  fresh <- pk_fit_occupancy(sim, psi = ~ x + I(x^2), site = s$site, nsim = 0)
  expect_equal(peek:::gof_refit(fit, sim), fresh$fitted, tolerance = 1e-12)
})

test_that("the fit is unmarked's search on the form's own columns, carried back by the form's map", {
  skip_if_not_installed("unmarked")
  s <- quadratic_survey(46)
  fit <- pk_fit_occupancy(s$y, psi = ~ x + I(x^2), site = s$site, nsim = 0)
  form <- peek:::design_search(stats::model.matrix(~ x + I(x^2), s$site), rep(TRUE, 150))
  m <- occu_direct(~ 1 ~ s1 + s2, s$y, site = data.frame(s1 = form$x[, 2], s2 = form$x[, 3]), control = tight)
  expect_identical(fit$loglik, -m@negLogLike)
  expect_identical(fit$convergence$hessian, m@opt$hessian)
  b <- unname(unmarked::coef(m))
  expect_equal(fit$coefficients$estimate, c(backsolve(form$r, b[1:3]), b[4]), tolerance = 1e-12)
  v <- unname(unmarked::vcov(m))
  back <- diag(4)
  back[1:3, 1:3] <- backsolve(form$r, diag(3))
  expect_equal(unname(fit$vcov), back %*% v %*% t(back), tolerance = 1e-12)
})
