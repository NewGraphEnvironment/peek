#' Fit single-season occupancy to a detection history
#'
#' Estimates the probability that a site holds a species (`psi`) and the probability that one
#' visit detects it where it is present (`p`), from repeat visits to each site. A site where
#' the species was never detected may still hold it; the repeat visits are what let the two be
#' told apart.
#'
#' The model is the single-season occupancy model of MacKenzie et al. (2002), fitted by
#' maximum likelihood with [unmarked::occu()]. It assumes a site's state does not change
#' between visits, that visits are independent, and that nothing is detected where the species
#' is absent. The fit comes back with the checks that say whether it can be read; see
#' **Diagnostics**.
#'
#' A "visit" is whatever was repeated: a week of camera days, an electrofishing pass, a PCR
#' replicate, a baited drop in a group of drops. `y` does not record which.
#'
#' # Diagnostics
#'
#' `fit$diagnostics` has one row per check. `pass` is `FALSE` where a check failed and `NA`
#' where it was not run. Nothing is dropped and nothing stops the fit: a failed check is part
#' of the result.
#'
#' @param y A sites x visits matrix: 1 for a detection, 0 for none, `NA` for a visit not made.
#' @param psi,p One-sided formulas for occupancy and detection. Default `~ 1`, one value for
#'   every site and visit. `psi` may use columns of `site`; `p` may use columns of `site` and
#'   members of `visit`.
#' @param site A data frame of site covariates, one row per row of `y`, in the same order.
#' @param visit A named list of visit covariates, each a sites x visits matrix shaped like
#'   `y`. A value may be missing only where the visit was not made.
#' @param level The level of the intervals. Default 0.95.
#' @param nsim Number of simulated surveys for the goodness-of-fit check. Default 199. 0 skips
#'   the check, and the diagnostics say it was not run.
#'
#' @return A fit of class `pk_fit` (see [pk_fit]). `fit$estimates` has a row for `psi` and a
#'   row for `p` on the probability scale, each at the mean of its covariates;
#'   `fit$coefficients` has the logit-scale coefficients; `fit$diagnostics` has the checks.
#'   A site with no visit at all is left out, with a warning.
#'
#' @references
#' MacKenzie, D. I., Nichols, J. D., Lachman, G. B., Droege, S., Royle, J. A. and Langtimm,
#' C. A. (2002). Estimating site occupancy rates when detection probabilities are less than
#' one. *Ecology* 83, 2248-2255. \doi{10.1890/0012-9658(2002)083[2248:ESORWD]2.0.CO;2}
#'
#' Kellner, K. F., Smith, A. D., Royle, J. A., Kery, M., Belant, J. L. and Chandler, R. B.
#' (2023). The unmarked R package: Twelve years of advances in occurrence and abundance
#' modelling in ecology. *Methods in Ecology and Evolution* 14, 1408-1415.
#' \doi{10.1111/2041-210X.14123}
#'
#' @seealso [pk_sim_occupancy()] to draw a survey from known values; [pk_fit] for the object
#'   returned.
#' @export
#' @examplesIf requireNamespace("unmarked", quietly = TRUE)
#' # 100 sites visited 5 times; the species is at 6 sites in 10 and seen on 3 visits in 10
#' set.seed(1)
#' y <- pk_sim_occupancy(n_site = 100, n_visit = 5, psi = 0.6, p = 0.3)
#' mean(rowSums(y) > 0) # the share of sites with a detection understates occupancy
#'
#' fit <- pk_fit_occupancy(y, nsim = 0)
#' fit$estimates
#'
#' # detection that depends on the days a camera worked in each week
#' days <- matrix(sample(1:7, 500, replace = TRUE), 100, 5)
#' y <- pk_sim_occupancy(100, 5, psi = 0.6, p = plogis(-2 + 0.35 * days))
#' fit <- pk_fit_occupancy(y, p = ~days, visit = list(days = days), nsim = 0)
#' predict(fit, data.frame(days = c(1, 7)), parameter = "p")
pk_fit_occupancy <- function(y, psi = ~1, p = ~1, site = NULL, visit = NULL, level = 0.95, nsim = 199) {
  check_backend("unmarked")
  chk::chk_number(level)
  chk::chk_range(level, c(0, 1), inclusive = FALSE)
  chk::chk_whole_number(nsim)
  chk::chk_gte(nsim)
  d <- occupancy_data(y, psi, p, site, visit)
  core <- occupancy_core(d, d$y, level)
  new_pk_fit(
    model = "occupancy",
    backend = c(package = "unmarked", version = as.character(utils::packageVersion("unmarked"))),
    estimates = core$estimates, coefficients = core$coefficients, vcov = core$vcov,
    loglik = core$loglik,
    n = c(sites = nrow(d$y), visits = sum(!is.na(d$y)), detections = sum(d$y, na.rm = TRUE)),
    level = level, convergence = core$convergence,
    designs = list(psi = d$psi, p = d$p), fitted = core$fitted,
    data = list(y = d$y, site = d$site, visit = d$visit, nsim = as.integer(nsim))
  )
}

# Check the history and its covariates, and build the two design matrices. Everything a fit
# or a refit on simulated data needs comes back in one list.
occupancy_data <- function(y, psi, p, site, visit) {
  if (!is.matrix(y)) chk::abort_chk("`y` must be a sites x visits matrix.")
  if (!is.numeric(y) && !all(is.na(y))) chk::abort_chk("`y` must hold only 0, 1 and NA.")
  if (!all(y %in% c(0, 1, NA))) chk::abort_chk("`y` must hold only 0, 1 and NA.")
  check_formula(psi, "psi")
  check_formula(p, "p")
  n_site <- nrow(y)
  n_visit <- ncol(y)
  attr(y, "truth") <- NULL
  storage.mode(y) <- "integer"

  if (!is.null(site)) {
    if (!is.data.frame(site)) chk::abort_chk("`site` must be a data frame with one row per site.")
    site <- as.data.frame(site)
    if (nrow(site) != n_site) {
      chk::abort_chk("`site` must have one row per site (", n_site, "), not ", nrow(site), ".")
    }
  }
  if (!is.null(visit)) {
    if (!is.list(visit) || is.data.frame(visit) || is.null(names(visit)) || any(!nzchar(names(visit)))) {
      chk::abort_chk("`visit` must be a named list of sites x visits matrices.")
    }
    for (k in names(visit)) {
      if (!is.matrix(visit[[k]]) || !identical(dim(visit[[k]]), dim(y))) {
        chk::abort_chk("Visit covariate `", k, "` must be a ", n_site, " x ", n_visit, " matrix, shaped like `y`.")
      }
    }
    both <- intersect(names(visit), names(site))
    if (length(both)) {
      chk::abort_chk("A covariate cannot be in both `site` and `visit`: ", paste(both, collapse = ", "), ".")
    }
  }

  vars_psi <- all.vars(psi)
  vars_p <- all.vars(p)
  if (length(bad <- intersect(vars_psi, names(visit)))) {
    chk::abort_chk("`psi` cannot use a visit covariate: ", paste(bad, collapse = ", "), ".")
  }
  if (length(absent <- setdiff(vars_psi, names(site)))) {
    chk::abort_chk("`psi` uses ", paste(absent, collapse = ", "), ", which is not a column of `site`.")
  }
  if (length(absent <- setdiff(vars_p, c(names(site), names(visit))))) {
    chk::abort_chk("`p` uses ", paste(absent, collapse = ", "), ", which is in neither `site` nor `visit`.")
  }
  site_used <- union(vars_psi, intersect(vars_p, names(site)))
  if (length(site_used) && anyNA(site[site_used])) {
    chk::abort_chk("`site` has a missing value in a covariate the model uses.")
  }
  for (k in intersect(vars_p, names(visit))) {
    if (anyNA(visit[[k]][!is.na(y)])) {
      chk::abort_chk("Visit covariate `", k, "` is missing where a visit was made.")
    }
  }

  # A site with no visit has no data; leave it out, and say so.
  visited <- rowSums(!is.na(y)) > 0
  if (!any(visited)) chk::abort_chk("`y` has no visit that was made: every cell is NA.")
  if (!all(visited)) {
    warning(sum(!visited), " site", if (sum(!visited) > 1) "s", " with no visit left out of the fit.", call. = FALSE)
    y <- y[visited, , drop = FALSE]
    if (!is.null(site)) site <- site[visited, , drop = FALSE]
    if (!is.null(visit)) visit <- lapply(visit, function(m) m[visited, , drop = FALSE])
    n_site <- nrow(y)
  }

  rows <- data.frame(row = seq_len(n_site))
  d_psi <- design_build(psi, if (is.null(site)) rows else cbind(rows, site))
  d_psi$x_mean <- colMeans(d_psi$x)

  # one row per site and visit, sites in order and visits within a site
  long <- data.frame(row = seq_len(n_site * n_visit))
  if (!is.null(site)) long <- cbind(long, site[rep(seq_len(n_site), each = n_visit), , drop = FALSE])
  for (k in names(visit)) long[[k]] <- as.vector(t(visit[[k]]))
  d_p <- design_build(p, long)
  made <- as.vector(t(!is.na(y)))
  d_p$x_mean <- colMeans(d_p$x[made, , drop = FALSE])
  d_p$x[!made, ] <- 0

  form <- stats::as.formula(paste("~", formula_rhs(p), "~", formula_rhs(psi)), env = environment(psi))
  # unmarked takes visit covariates as one row per site and visit, in the order of `long`.
  # Text becomes a factor here, as model.frame() reads it, so unmarked has nothing to convert.
  obs <- NULL
  if (!is.null(visit)) {
    obs <- long[names(visit)]
    obs[] <- lapply(obs, function(v) if (is.character(v)) factor(v) else v)
  }
  list(y = y, site = site, visit = visit, obs = obs, psi = d_psi, p = d_p, made = made, formula = form)
}

# Fit `y` with unmarked::occu() and return the parts of a fit. `y` is passed apart from the
# checked data so the goodness-of-fit check can refit simulated surveys on the same designs.
occupancy_core <- function(d, y, level) {
  umf <- unmarked::unmarkedFrameOccu(y = y, siteCovs = d$site, obsCovs = d$obs)
  messages <- character()
  m <- withCallingHandlers(
    unmarked::occu(d$formula, data = umf, se = TRUE),
    warning = function(w) {
      messages <<- c(messages, conditionMessage(w))
      invokeRestart("muffleWarning")
    }
  )
  b_psi <- unname(unmarked::coef(m, type = "state"))
  b_p <- unname(unmarked::coef(m, type = "det"))
  if (length(b_psi) != ncol(d$psi$x) || length(b_p) != ncol(d$p$x)) {
    chk::abort_chk("The design matrices do not match the coefficients unmarked returned.")
  }
  key <- c(paste0("psi:", colnames(d$psi$x)), paste0("p:", colnames(d$p$x)))
  v <- tryCatch(unmarked::vcov(m), error = function(e) NULL)
  if (!is.null(v)) dimnames(v) <- list(key, key)
  se <- if (is.null(v)) rep(NA_real_, length(key)) else suppressWarnings(sqrt(diag(v)))

  coefficients <- cbind(
    data.frame(
      parameter = rep(c("psi", "p"), c(length(b_psi), length(b_p))),
      term = c(colnames(d$psi$x), colnames(d$p$x))
    ),
    wald_link(c(b_psi, b_p), unname(se), level)
  )
  i_psi <- seq_along(b_psi)
  i_p <- length(b_psi) + seq_along(b_p)
  at_mean <- function(x_mean, beta, i) {
    x <- matrix(x_mean, nrow = 1)
    wald_logit(drop(x %*% beta), se_linear(x, if (is.null(v)) NULL else v[i, i, drop = FALSE]), level)
  }
  estimates <- cbind(
    data.frame(parameter = c("psi", "p")),
    rbind(at_mean(d$psi$x_mean, b_psi, i_psi), at_mean(d$p$x_mean, b_p, i_p))
  )
  p_fitted <- matrix(stats::plogis(drop(d$p$x %*% b_p)), nrow(y), ncol(y), byrow = TRUE)
  p_fitted[is.na(y)] <- NA_real_
  list(
    estimates = estimates, coefficients = coefficients, vcov = v, loglik = -m@negLogLike,
    convergence = list(
      code = m@opt$convergence, message = m@opt$message, hessian = m@opt$hessian, warnings = messages
    ),
    fitted = list(psi = unname(stats::plogis(drop(d$psi$x %*% b_psi))), p = p_fitted)
  )
}
