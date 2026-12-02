#' Fit a removal model to catches from repeated passes
#'
#' Estimates how many fish were at each site (`N`) and the probability that one pass catches
#' a fish that is still there (`p`), from the number caught on each of two or more passes.
#' Electrofishing passes through a reach closed by stop nets are the case it was written for:
#' each pass takes fish out, so the catch falls from pass to pass, and how fast it falls says
#' how many were missed.
#'
#' The model is the multinomial removal model across sites (Royle 2004; Dorazio et al. 2005):
#' one capture probability shared by every site and every pass, and the fish at each site
#' closed to coming and going during the passes. It is fitted by maximum likelihood, from the
#' likelihood of each site's catches given its total catch, which is the part of the model
#' that carries `p`. Abundance at a site is then its total catch divided by the probability
#' that a fish is caught on one of the passes, `1 - (1 - p)^K` for `K` passes. On one site
#' with two or three passes this is the estimate the FSA package calls Seber's; Hedger et al.
#' (2013, Table 1) give its closed form for three passes and credit the method to Seber and Le
#' Cren (1967), who give the variance of the two-catch estimate.
#'
#' Sharing one `p` is what lets a site whose catch did not fall still be fitted: its abundance
#' is read with the `p` the other sites show. A capture probability that falls from pass to
#' pass breaks the model, and the abundance then comes out low (Peterson et al. 2004).
#'
#' # Abundance and its interval
#'
#' `fit$estimates` has a row for `p`, then one row for `N` at each site, in the order of the
#' rows of `y`, with the site named in its `site` column. The interval for `p` is a Wald
#' interval on the logit scale. The interval for `N` takes the log of the fish not caught
#' (`N` less the catch) as normal, as Chao (1987) does, then is carried back and widened to
#' whole fish, so it never falls below the fish caught and can hold "every fish was caught".
#' Its standard error takes in both the chance that some fish were missed and the uncertainty
#' in `p`, moved to the chance of being caught by the delta method. A site where no fish were
#' caught has an abundance of 0 and no interval.
#'
#' # Diagnostics
#'
#' `fit$diagnostics` has one row per check. `pass` is `FALSE` where a check failed and `NA`
#' where it was not run. Nothing is dropped and nothing stops the fit: a failed check is part
#' of the result.
#'
#' Two rows say whether the catches can inform the estimates. `sites_with_catch` needs a fish
#' caught somewhere. `catch_declines` reads the mean pass on which the fish were caught, over
#' every site: where it is not below the middle pass, the catch did not fall, the likelihood
#' has its maximum at `p` = 0, and every abundance is where the search stopped. Its note
#' counts the sites whose catch did not fall and the sites that caught none.
#'
#' An estimate the boundary check flags at 0 or 1 is returned with no standard error and no
#' interval: see [pk_diag_boundary()]. Every abundance is computed from `p`, so when `p` is
#' flagged the `N` rows lose their intervals too.
#'
#' Two rows check the fit by simulation ([pk_diag_gof()]), both from the same simulated
#' surveys. `gof` compares the catch on each pass, summed over the sites, with what the fit
#' expects: it sees a capture probability that falls from pass to pass, now and then. `gof_sites`
#' makes the same comparison site by site, each site's catch shared among its passes as the fit
#' expects, and sums it: it sees a capture probability that differs among sites, which the
#' summed catch hides. Neither is run where the catch did not fall, at any number of passes,
#' since there is then no fitted abundance to simulate from. With two passes where the catch
#' fell, `gof` is not run, since the model then fits the summed catch exactly, and `gof_sites`
#' is. Each row says why it was not run.
#'
#' @param y A sites x passes matrix of whole numbers: the fish caught on each pass at each
#'   site. Every site needs a catch, 0 included, for every pass. Row names, if any, name the
#'   sites in `fit$estimates`.
#' @param level The level of the intervals. Default 0.95.
#' @param nsim Number of simulated surveys for the goodness-of-fit check. Default 199. 0 skips
#'   it, and its row says so.
#'
#' @return A fit of class `pk_fit` (see [pk_fit]). `fit$estimates` has a row for `p` and one
#'   for `N` at each site, with a `site` column; `fit$coefficients` the logit of `p`;
#'   `fit$fitted$N` the abundance at each site and `fit$fitted$pi` the probability that a fish
#'   is caught on each pass; `fit$n` the sites, the passes and the fish caught.
#'
#' @references
#' Royle, J. A. (2004). Generalized estimators of avian abundance from count survey data.
#' *Animal Biodiversity and Conservation* 27, 375-386. \doi{10.32800/abc.2004.27.0375}
#'
#' Chao, A. (1987). Estimating the population size for capture-recapture data with unequal
#' catchability. *Biometrics* 43, 783-791. \doi{10.2307/2531532}
#'
#' Dorazio, R. M., Jelks, H. L. and Jordan, F. (2005). Improving removal-based estimates of
#' abundance by sampling a population of spatially distinct subpopulations. *Biometrics* 61,
#' 1093-1101. \doi{10.1111/j.1541-0420.2005.00360.x}
#'
#' Hedger, R. D., de Eyto, E., Dillane, M., Diserud, O. H., Hindar, K., McGinnity, P., Poole,
#' R. and Rogan, G. (2013). Improving abundance estimates from electrofishing removal sampling.
#' *Fisheries Research* 137, 104-115. \doi{10.1016/j.fishres.2012.09.015}
#'
#' Peterson, J. T., Thurow, R. F. and Guzevich, J. W. (2004). An evaluation of multipass
#' electrofishing for estimating the abundance of stream-dwelling salmonids. *Transactions of
#' the American Fisheries Society* 133, 462-475. \doi{10.1577/03-044}
#'
#' @seealso [pk_sim_removal()] to draw a survey from known values; [pk_fit] for the object
#'   returned; [pk_history_build()] with `count = TRUE` to build `y` from records.
#' @export
#' @examples
#' set.seed(1)
#' y <- pk_sim_removal(20, n_pass = 3, n_fish = 40, p = 0.5)
#' fit <- pk_fit_removal(y, nsim = 0)
#' fit
#'
#' # the capture probability, and abundance at the first sites
#' head(fit$estimates)
#'
#' # catches that rise from the first pass to the last cannot be read
#' y_flat <- matrix(c(5, 6, 7), 10, 3, byrow = TRUE)
#' fit_flat <- pk_fit_removal(y_flat, nsim = 0)
#' fit_flat$diagnostics
pk_fit_removal <- function(y, level = 0.95, nsim = 199) {
  chk::chk_number(level)
  chk::chk_range(level, c(0, 1), inclusive = FALSE)
  chk::chk_whole_number(nsim)
  chk::chk_gte(nsim)
  y <- removal_data(y)
  core <- removal_core(y, level)
  fit <- new_pk_fit(
    model = "removal",
    backend = c(package = "peek", version = as.character(utils::packageVersion("peek"))),
    estimates = core$estimates, coefficients = core$coefficients, vcov = core$vcov,
    loglik = core$loglik, aic = core$aic,
    n = c(sites = nrow(y), passes = ncol(y), fish = sum(y)),
    level = level, convergence = core$convergence,
    designs = list(p = removal_design()), fitted = core$fitted, data = list(y = y)
  )
  fit_checked(fit, nsim)
}

# The catches, checked: a matrix of whole numbers, 0 or more, with no missing value, two or
# more passes and one or more sites. Row names are kept; with none, sites are numbered.
removal_data <- function(y) {
  if (!is.matrix(y) || !is.numeric(y)) {
    chk::abort_chk("`y` must be a numeric matrix of catches, one row per site and one column per pass.")
  }
  if (!nrow(y)) chk::abort_chk("`y` must have a row for at least one site.")
  if (ncol(y) < 2) chk::abort_chk("`y` must have two or more passes: one pass cannot say how many were missed.")
  if (anyNA(y)) {
    chk::abort_chk("`y` has a missing catch: every site needs a catch, 0 included, for every pass.")
  }
  if (!all(is.finite(y)) || any(y < 0) || any(abs(y - round(y)) > 1e-8)) {
    chk::abort_chk("`y` must hold whole numbers of fish, 0 or more.")
  }
  sites <- rownames(y)
  # whole numbers kept as doubles, so a sum of many catches cannot pass the integer range
  y <- matrix(round(as.numeric(y)), nrow(y), ncol(y))
  rownames(y) <- if (is.null(sites)) as.character(seq_len(nrow(y))) else sites
  y
}

# The design of `p`: one value for every site and pass. Built in the shape `predict()` and
# the boundary check read.
removal_design <- function() {
  design <- design_build(~1, data.frame(row = 1))
  design$x_mean <- colMeans(design$x)
  design
}

# The negative log-likelihood of the catches given each site's total, without the terms that
# do not depend on p, at b = logit(p). A fish caught is caught on pass j with probability
# p * q^(j - 1) / (1 - q^K), q = 1 - p. The logs are taken from b directly, so a p near 0 or
# 1 stays finite.
removal_nll <- function(b, y) {
  k <- ncol(y)
  log_p <- stats::plogis(b, log.p = TRUE)
  log_q <- stats::plogis(-b, log.p = TRUE)
  log_caught <- log(-expm1(k * log_q))
  -(sum(y) * (log_p - log_caught) + sum(y %*% (seq_len(k) - 1)) * log_q)
}

# Its derivative in b: each fish adds q - (j - 1) p, and each fish caught takes away
# K p q^K / (1 - q^K).
removal_score <- function(b, y) {
  k <- ncol(y)
  p <- stats::plogis(b)
  q <- stats::plogis(-b)
  log_q <- stats::plogis(-b, log.p = TRUE)
  share <- exp(k * log_q) / -expm1(k * log_q)
  -(sum(y) * (q - k * p * share) - sum(y %*% (seq_len(k) - 1)) * p)
}

# Fit `y` and return the parts of a fit. Kept apart from the checks so the goodness-of-fit
# check can refit simulated surveys.
#
# The likelihood has one parameter and at most one maximum (the model is an exponential family
# in log q, so the fitted mean pass of capture equals the observed one), so it is searched
# over logit(p) in [-20, 20] by `stats::optimize()`. Where the catch did not fall the search
# ends at the lower edge, and the boundary check flags it.
removal_core <- function(y, level) {
  messages <- character()
  o <- withCallingHandlers(
    stats::optimize(removal_nll, c(-20, 20), y = y, tol = 1e-10),
    warning = function(w) {
      messages <<- c(messages, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  b <- o$minimum
  hessian <- tryCatch(
    stats::optimHess(b, removal_nll, removal_score, y = y),
    error = function(e) matrix(NA_real_, 1, 1)
  )
  key <- "p:(Intercept)"
  v <- if (all(is.finite(hessian)) && hessian[1, 1] > 0) matrix(1 / hessian[1, 1], 1, 1, dimnames = list(key, key))
  se_b <- if (is.null(v)) NA_real_ else sqrt(v[1, 1])

  k <- ncol(y)
  p <- stats::plogis(b)
  log_q <- stats::plogis(-b, log.p = TRUE)
  caught <- -expm1(k * log_q)
  pi <- exp(stats::plogis(b, log.p = TRUE) + (seq_len(k) - 1) * log_q)
  total <- rowSums(y)
  n_hat <- total / caught
  # the standard error of N: the fish missed given the catch, and p's own uncertainty, moved
  # to the probability of being caught by the delta method (d caught / d b = K p q^K)
  d_caught <- k * p * exp(k * log_q)
  # the share no pass catches, q^K, taken from its log: 1 - caught cancels to 0 where it is
  # below about 1e-16, as at ten passes of a high p, and would leave no fish missed
  missed_share <- exp(k * log_q)
  var_n <- total * missed_share / caught^2 + (total / caught^2)^2 * d_caught^2 * se_b^2
  se_n <- sqrt(var_n)
  z <- stats::qnorm(1 - (1 - level) / 2)
  # log(N - T) taken as normal (Chao 1987, eq. 12): its spread is log(1 + se^2 / (N - T)^2),
  # which stays bounded where few fish were missed
  missed <- total * missed_share / caught
  spread <- exp(z * sqrt(log(1 + se_n^2 / missed^2)))
  lower <- floor(total + missed / spread)
  upper <- ceiling(total + missed * spread)
  sites <- if (is.null(rownames(y))) as.character(seq_len(nrow(y))) else rownames(y)
  abundance <- data.frame(
    parameter = "N", site = sites, estimate = unname(n_hat), se = se_n, lower = lower, upper = upper
  )
  # a site with no catch has 0 and no fish missed to take a log of, so no interval
  abundance <- no_interval(abundance, !is.finite(spread))
  estimates <- rbind(
    cbind(data.frame(parameter = "p", site = NA_character_), wald_logit(b, se_b, level)),
    abundance
  )
  rownames(estimates) <- NULL

  loglik <- sum(lgamma(total + 1)) - sum(lgamma(y + 1)) - removal_nll(b, y)
  list(
    estimates = estimates,
    coefficients = cbind(data.frame(parameter = "p", term = "(Intercept)"), wald_link(b, se_b, level)),
    vcov = v, loglik = loglik, aic = -2 * loglik + 2,
    # stats::optimize() returns no convergence code, so the optimiser row is not run and says
    # why; the Hessian and the standard errors are read as for any fit (peek#95)
    convergence = list(
      not_run = c(optimiser = "stats::optimize() returns no convergence code"),
      message = "stats::optimize() over logit(p) in [-20, 20]", hessian = hessian, warnings = messages
    ),
    fitted = list(p = p, N = unname(n_hat), pi = pi)
  )
}

# The mean pass on which the fish were caught, over every site, and the middle pass. The
# likelihood has a maximum inside 0 < p < 1 only where the first is below the second and above
# 1: where it is not below, the catch did not fall.
removal_mean_pass <- function(y) {
  sum(y %*% seq_len(ncol(y))) / sum(y)
}

#' @export
diag_sample.pk_removal <- function(fit) {
  y <- fit$data$y
  k <- ncol(y)
  total <- rowSums(y)
  caught <- sum(total > 0)
  flat <- sum(total > 0 & y[, k] >= y[, 1])
  middle <- (k + 1) / 2
  mean_pass <- if (sum(y)) removal_mean_pass(y) else NA_real_
  note <- paste0(
    flat, " of ", caught, " site", if (caught != 1) "s", " with a catch caught as many on the last pass as on ",
    "the first; ", sum(total == 0), " caught none"
  )
  rbind(
    diagnostics_row("sites_with_catch", caught, 1, caught >= 1),
    diagnostics_row("catch_declines", mean_pass, middle, !is.na(mean_pass) && mean_pass < middle, note)
  )
}

# A chi-square of the catch on each pass, over every site, against what the fit expects: the
# total catch shared among the passes in proportion to the chance of being caught on each.
# A capture probability that falls by pass leaves too few fish in the first pass and too many
# in the last.
removal_chisq <- function(y, pi) {
  observed <- colSums(y)
  expected <- sum(y) * pi / sum(pi)
  sum(((observed - expected)^2 / expected)[expected > 0])
}

# The same chi-square site by site, summed over the sites (#105): each site's catch shared
# among its passes as the fit expects. A site where capture is high puts more of its catch on
# the first pass than the fit does, and one where it is low less, which the pooled statistic
# sums away. A site that caught nothing expects nothing and adds nothing. Chosen over a statistic
# on each site's mean pass by the rule written at #109's gate (`recovery_gof_choose_removal()`),
# read on data-raw/removal_gof_choose.R's measurement.
removal_chisq_sites <- function(y, pi) {
  expected <- outer(rowSums(y), pi / sum(pi))
  sum(((y - expected)^2 / expected)[expected > 0])
}

#' @export
gof_checks.pk_removal <- function(fit) {
  c("gof", "gof_sites")
}

#' @export
gof_statistic.pk_removal <- function(fit, y, fitted) {
  c(gof = removal_chisq(y, fitted$pi), gof_sites = removal_chisq_sites(y, fitted$pi))
}

# Where the catch did not fall, the fit has its maximum at p = 0, and the abundance a simulated
# survey would be drawn from is where the search stopped, not a fitted value: at any number of
# passes, so this is read first (#98), and stops both rows, as an abundance beyond the whole
# numbers does. With two passes and a catch that fell, the model has as many free numbers as the
# pooled catch, so it fits the catch on each pass exactly and the pooled statistic is rounding
# error: that reason is the pooled row's alone, and the site by site row runs (#109). Where the
# catch rose the fit expects equal catches on the two passes and matches neither; where it tied
# it matches them, but with p at its lower edge, so its abundance is where the search stopped.
#' @export
gof_skip.pk_removal <- function(fit) {
  y <- fit$data$y
  if (!sum(y) || removal_mean_pass(y) >= (ncol(y) + 1) / 2) {
    return("the catch did not fall from pass to pass, so there is no fitted abundance to simulate from")
  }
  if (any(round(fit$fitted$N) > .Machine$integer.max)) {
    return("a fitted abundance is beyond the whole numbers a survey can be simulated with")
  }
  if (ncol(y) == 2) {
    return(c(gof = "with two passes, where the catch fell, the model fits the catch on each pass exactly"))
  }
  NULL
}

# A survey from the fitted abundance, to the nearest fish, and the fitted p.
#' @export
gof_simulate.pk_removal <- function(fit) {
  y <- fit$data$y
  sim <- pk_sim_removal(nrow(y), ncol(y), n_fish = round(fit$fitted$N), p = fit$fitted$p)
  attr(sim, "truth") <- NULL
  sim
}

#' @export
gof_refit.pk_removal <- function(fit, y) {
  removal_core(y, fit$level)$fitted
}
