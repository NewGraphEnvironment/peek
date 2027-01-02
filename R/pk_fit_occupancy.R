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
#' of the result. A pass means the check did not flag the fit against its limit, not that the
#' estimates are sound.
#'
#' An estimate the boundary check flags at 0 or 1 is returned with no standard error and no
#' interval: see [pk_diag_boundary()].
#'
#' The goodness-of-fit check takes the visits that were not made as fixed before the survey
#' began. Where no site was visited after its first detection, and some site had an occasion
#' left, as when a protocol stops at a detection, its row says it was not run: see
#' [pk_diag_gof()]. The estimates do not need that assumption. The likelihood is of the visits
#' that were made, and stopping on what earlier visits showed does not change it. MacKenzie and
#' Royle (2005) call this a removal design, and note that its data leave less to tell variation
#' in detection from.
#'
#' With many visits the c-hat in that row's `note` may measure nothing: see [pk_diag_gof()].
#'
#' # Was it here?
#'
#' `fit$states$site` answers for each site: one row per site, with `detected` and the
#' probability (`estimate`) that the site holds the species given what its visits showed. At a
#' site with a detection that is 1. At a site with none it is
#'
#' `psi * prod(1 - p) / (psi * prod(1 - p) + 1 - psi)`
#'
#' over the visits made there, from the fitted `psi` and `p`: lower than `psi`, and lower still
#' with each empty visit. `fit$fitted$psi` is occupancy before the visits; this is occupancy
#' after them. Its interval is a Wald interval on the logit scale, from the uncertainty in
#' every coefficient. `site` is the row of `y`, so a site with no visit, which is left out, is
#' a gap in it.
#'
#' With one `psi` for every site, the mean of `estimate` over the sites is the estimate of
#' `psi` again, not a second measurement of it.
#'
#' At a boundary the table follows the estimates. If the `boundary` row of `psi` or of `p` fails
#' in `fit$diagnostics`, the row that reads the estimate in `fit$estimates`, every site with no
#' detection keeps its probability and has no standard error or interval. In any other fit, one
#' flagged by a `boundary_fitted` row alone included, a site with no detection has none where
#' its probability is itself stuck at 0 or 1, where the fitted `psi` or a fitted `p` it is
#' computed from is (see [pk_diag_boundary()]), or where the fit has no covariance to take a
#' standard error from; with no covariates the first two are rare, and the row's `NA` is the
#' only sign of them. A site with a detection always keeps its 1.
#' With one `psi` for every site, a fit whose search ran occupancy to 1 gives every site a
#' probability of nearly 1, which says the survey could not tell a missed species from an absent
#' one.
#'
#' # Covariates
#'
#' Each formula is read against the data the fit keeps: the sites with a visit for `psi`, the
#' visits that were made for `p`. A value where there is no data, at a site with no visit or at
#' a visit not made, changes nothing, whatever it is, missing included.
#'
#' A function of a covariate is worked out from those data alone. `unmarked::occu()` called
#' directly works it out over every cell it is given, so the two can differ where a covariate
#' holds values at visits not made:
#'
#' - for `scale()` and `poly()` the fitted model is the same and only the coefficients differ;
#' - for a term whose shape is set by the data, such as a split at the median or a spline's
#'   knots, the model is the one the kept data define.
#'
#' [predict()][pk_fit] carries `scale()`, `poly()` and splines to new values. An expression
#' that takes a summary of the covariate itself, such as `I(x > median(x))`, is worked out
#' again from the new values, as in any R model: give it the cut-off as a number.
#'
#' Wherever a formula gives two or more columns, an intercept included, the search is made
#' on columns built from them that are on one scale and do not move together, held to a
#' tighter tolerance than unmarked's default, and the coefficients and their intervals are then
#' given for the formula as written. So with an intercept in the formula the units of a
#' covariate do not change the fit, and `~ x + I(x^2)` with `x` far from zero is the fit
#' `~ poly(x, 2)` gives: [predict()][pk_fit] says the same from either. Its coefficients are
#' still those of `x` and of its square, which move together: each has a wide interval and none
#' can be read alone. Where a coefficient is what is wanted, centre the covariate before
#' squaring it, or write `poly(x, 2)`.
#'
#' Four kinds of formula are searched as written. The tolerance is the whole fit's, so such a
#' formula keeps unmarked's own only where the other formula is searched as written too. An
#' intercept alone, `~ 1`, which such columns would leave as it is. One with a single column and
#' no intercept, such as `~ 0 + x`, which no such columns change; with `x` near 30, the fits
#' measured came within 0.001 in log-likelihood of the same model with `x` divided by 30. One
#' whose columns repeat one another, such as a covariate beside a multiple of it: no search can
#' tell them apart, and the fit fails its `hessian` check. And one with a covariate whose
#' spread is a tiny share of its distance from zero, beside its square: the two are then the
#' same column to within R's tolerance, and every fit measured at a spread of 1e-4 of the mean
#' failed the same check. Centre such a covariate.
#'
#' An offset and a random-effect term (`(1 | g)`) are refused.
#'
#' # Starting values
#'
#' The model is fitted twice, once from unmarked's default starting values and once from
#' values taken from the data (the share of sites with a detection, and the detection rate at
#' those sites), and the fit from the default is kept unless the other has
#' a log-likelihood more than 0.001 higher. From the default alone the
#' optimiser can stop at `psi` = 1 and report that it converged. `fit$convergence$start` says
#' which start the kept fit came from.
#'
#' @param y A sites x visits matrix: 1 for a detection, 0 for none, `NA` for a visit not made.
#' @param psi,p One-sided formulas for occupancy and detection. Default `~ 1`, one value for
#'   every site and visit. `psi` may use columns of `site`; `p` may use columns of `site` and
#'   members of `visit`.
#' @param site A data frame of site covariates, one row per row of `y`, in the same order.
#'   Columns the formulas do not use are ignored.
#' @param visit A named list of visit covariates, each a sites x visits matrix shaped like
#'   `y`. A value may be missing only where the visit was not made. Members the formula for
#'   `p` does not use are ignored.
#' @param level The level of the intervals. Default 0.95.
#' @param nsim Number of simulated surveys for the goodness-of-fit check. Default 199. 0 skips
#'   the check, and the diagnostics say it was not run.
#'
#' @return A fit of class `pk_fit` (see [pk_fit]). `fit$estimates` has a row for `psi` and a
#'   row for `p` on the probability scale, each at the mean of its covariates;
#'   `fit$coefficients` has the logit-scale coefficients; `fit$diagnostics` has the checks;
#'   `fit$states$site` has, for each site, the probability that it holds the species.
#'   A site with no visit at all is left out, with a warning. `fit$fitted` holds only the sites
#'   that are kept: `psi` has a value for each, and `p` a row for each and a column for each
#'   visit, both in the order of `fit$states$site$site`, which gives each one's row of `y`.
#'
#' @references
#' MacKenzie, D. I., Nichols, J. D., Lachman, G. B., Droege, S., Royle, J. A. and Langtimm,
#' C. A. (2002). Estimating site occupancy rates when detection probabilities are less than
#' one. *Ecology* 83, 2248-2255. \doi{10.1890/0012-9658(2002)083[2248:ESORWD]2.0.CO;2}
#'
#' MacKenzie, D. I. and Royle, J. A. (2005). Designing occupancy studies: general advice and
#' allocating survey effort. *Journal of Applied Ecology* 42, 1105-1114.
#' \doi{10.1111/j.1365-2664.2005.01098.x}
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
#' # was it here? Each site with no detection, after its five empty visits
#' head(fit$states$site[!fit$states$site$detected, ], 3)
#'
#' # a site with no visit is left out: put the fitted values back beside the sites passed in
#' sites <- data.frame(elevation = runif(100, 200, 1200))
#' y[3, ] <- NA
#' fit <- suppressWarnings(pk_fit_occupancy(y, psi = ~elevation, site = sites, nsim = 0))
#' psi <- rep(NA_real_, nrow(y))
#' psi[fit$states$site$site] <- fit$fitted$psi
#' head(cbind(sites, psi), 4)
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
  fit <- new_pk_fit(
    model = "occupancy",
    backend = c(package = "unmarked", version = as.character(utils::packageVersion("unmarked"))),
    estimates = core$estimates, coefficients = core$coefficients, vcov = core$vcov,
    loglik = core$loglik, aic = core$aic,
    n = c(sites = nrow(d$y), visits = sum(!is.na(d$y)), detections = sum(d$y, na.rm = TRUE)),
    level = level, convergence = core$convergence,
    designs = list(psi = d$psi, p = d$p), fitted = core$fitted,
    data = list(y = d$y, site = d$site, visit = d$visit, frame = d$frame),
    states = occupancy_states(d, core, level)
  )
  fit_checked(fit, nsim)
}

# Check the history and its covariates, and build the two design matrices. Everything a fit
# or a refit on simulated data needs comes back in one list.
occupancy_data <- function(y, psi, p, site, visit) {
  if (!is.matrix(y)) chk::abort_chk("`y` must be a sites x visits matrix.")
  if (!is.numeric(y) && !all(is.na(y))) chk::abort_chk("`y` must hold only 0, 1 and NA.")
  if (!all(y %in% c(0, 1, NA))) chk::abort_chk("`y` must hold only 0, 1 and NA.")
  check_formula(psi, "psi")
  check_formula(p, "p")
  check_terms(psi, "psi")
  check_terms(p, "p")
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
  for (k in intersect(vars_p, names(visit))) {
    if (anyNA(visit[[k]][!is.na(y)])) {
      chk::abort_chk("Visit covariate `", k, "` is missing where a visit was made.")
    }
  }

  # A site with no visit has no data; leave it out, and say so.
  visited <- rowSums(!is.na(y)) > 0
  if (!any(visited)) chk::abort_chk("`y` has no visit that was made: every cell is NA.")
  # the rows of `y` as it was passed that the fit keeps, so a result can say which site it is
  rows <- which(visited)
  if (!all(visited)) {
    warning(sum(!visited), " site", if (sum(!visited) > 1) "s", " with no visit left out of the fit.", call. = FALSE)
    y <- y[visited, , drop = FALSE]
    if (!is.null(site)) site <- site[visited, , drop = FALSE]
    if (!is.null(visit)) visit <- lapply(visit, function(m) m[visited, , drop = FALSE])
    n_site <- nrow(y)
  }
  # after the sites with no visit are gone: a value missing there is no concern of the fit's
  if (length(site_used) && anyNA(site[site_used])) {
    chk::abort_chk("`site` has a missing value in a covariate the model uses, at a site that was visited.")
  }

  # One design for each part of the model, built here and nowhere else, from the data the fit
  # keeps: the sites with a visit for psi, the visits that were made for p. unmarked is handed
  # the columns of these matrices, not the covariates and the formulas, so there is no second
  # design to keep in step with this one. What follows from that:
  #   - a function of a covariate in a formula (scale(), poly(), a split at the median) is
  #     worked out from those data alone; predict() carries to new values the ones R knows
  #     how to carry (scale(), poly(), splines), and recomputes the rest from the new values;
  #   - a value where there is no data (at a site with no visit, at a visit not made) cannot
  #     change the fit or become a factor level with nothing to estimate it, whatever it is;
  #   - unmarked sees numbers only, so a text covariate is read once, by model.frame() here.
  # Only the covariates the formulas use are kept, and the design data carry no column of
  # peek's own, so no covariate name can be shadowed.
  made <- as.vector(t(!is.na(y)))
  drop_unused <- function(d) {
    d[] <- lapply(d, function(v) if (is.factor(v)) droplevels(v) else v)
    rownames(d) <- NULL
    d
  }
  no_columns <- function(n) data.frame(row.names = seq_len(n))
  site <- if (length(site_used)) drop_unused(site[site_used]) else NULL
  visit_used <- intersect(vars_p, names(visit))
  visit <- if (length(visit_used)) visit[visit_used] else NULL

  d_psi <- design_build(psi, if (is.null(site)) no_columns(n_site) else site)
  d_psi$x_mean <- colMeans(d_psi$x)

  # one row per site and visit, sites in order and visits within a site; then the rows of the
  # visits that were made
  long <- if (is.null(site)) {
    no_columns(n_site * n_visit)
  } else {
    site[rep(seq_len(n_site), each = n_visit), , drop = FALSE]
  }
  for (k in names(visit)) long[[k]] <- as.vector(t(visit[[k]]))
  rows_p <- made
  d_p <- design_build(p, drop_unused(long[rows_p, , drop = FALSE]))
  d_p$x_mean <- colMeans(d_p$x)
  # the design for every site and visit, zero where no visit was made: those rows weigh nothing
  x_all <- matrix(0, n_site * n_visit, ncol(d_p$x), dimnames = list(NULL, colnames(d_p$x)))
  x_all[rows_p, ] <- d_p$x
  d_p$x <- x_all

  for (part in list(list("psi", d_psi), list("p", d_p))) {
    if (!ncol(part[[2]]$x)) chk::abort_chk("The formula for `", part[[1]], "` has no term to estimate.")
    if (!all(is.finite(part[[2]]$x))) {
      chk::abort_chk("The formula for `", part[[1]], "` gives a value that is not finite where there is data.")
    }
  }

  # what unmarked is given: each design's columns as plain numeric covariates, named s1, s2, ...
  # and v1, v2, ..., and a formula that lists them. An intercept stays the formula's own.
  # The columns are those of each design's form for the search (`design_search()`, peek#85),
  # over its rows with data: every kept site for psi, the visits made for p. A design of two or
  # more columns that are not linearly dependent is searched on columns that are orthogonal and
  # on one scale, so a covariate far from zero and its square do not leave the search short of
  # the top; any other design is searched as written. `back` takes the coefficients of a form to
  # those of its design as written (NULL where the design is searched as written). It is kept
  # inside `frame`, which a goodness-of-fit refit is handed, so a refit searches on the form too.
  as_covariates <- function(x, prefix) {
    x <- x[, colnames(x) != "(Intercept)", drop = FALSE]
    # paste0() of nothing is one name, not none: an intercept-only model has no covariate
    stats::setNames(as.data.frame(x), if (ncol(x)) paste0(prefix, seq_len(ncol(x))) else character())
  }
  rhs <- function(x, covariates) {
    paste(c(if ("(Intercept)" %in% colnames(x)) "1" else "0", names(covariates)), collapse = " + ")
  }
  form_psi <- design_search(d_psi$x, rep(TRUE, n_site))
  form_p <- design_search(d_p$x, rows_p)
  back <- function(form) if (is.null(form$r)) NULL else backsolve(form$r, diag(ncol(form$r)))
  frame_site <- as_covariates(form_psi$x, "s")
  frame_obs <- as_covariates(form_p$x, "v")
  frame <- list(
    site = if (ncol(frame_site)) frame_site else NULL,
    obs = if (ncol(frame_obs)) frame_obs else NULL,
    formula = stats::as.formula(paste("~", rhs(d_p$x, frame_obs), "~", rhs(d_psi$x, frame_site)), env = baseenv()),
    back = list(psi = back(form_psi), p = back(form_p))
  )
  list(y = y, site = site, visit = visit, psi = d_psi, p = d_p, made = made, frame = frame, rows = rows)
}

# Fit `y` with unmarked::occu() and return the parts of a fit. `y` is passed apart from the
# checked data so the goodness-of-fit check can refit simulated surveys on the same designs.
occupancy_core <- function(d, y, level) {
  umf <- unmarked::unmarkedFrameOccu(y = y, siteCovs = d$frame$site, obsCovs = d$frame$obs)
  # Two starting points. From unmarked's default start (every coefficient 0) the optimiser can
  # stop at psi = 1 with convergence code 0 and no warning: 46 of 1,000 surveys of 60 sites
  # and 12 visits at psi 0.5 and p 0.15, with a log-likelihood a median of 4.5 below the fit
  # started from the data (peek#3, plan review B2). The default's fit is kept unless the other
  # is better by more than `margin`, so an ordinary fit of one column a part is occu()'s own to
  # the last digit; two runs to the same optimum differ by about 1e-5. On a form both starts are
  # the same points as on the design as written, since an intercept there is the column of ones
  # it was (`design_search()`).
  n_psi <- ncol(d$psi$x)
  n_p <- ncol(d$p$x)
  from_data <- rep(0, n_psi + n_p)
  detected <- rowSums(y, na.rm = TRUE) > 0
  clamp <- function(x) min(max(x, 0.02), 0.98)
  i_psi0 <- match("(Intercept)", colnames(d$psi$x))
  i_p0 <- match("(Intercept)", colnames(d$p$x))
  if (!is.na(i_psi0)) from_data[i_psi0] <- stats::qlogis(clamp(mean(detected)))
  if (!is.na(i_p0) && any(detected)) {
    from_data[n_psi + i_p0] <- stats::qlogis(clamp(sum(y[detected, ], na.rm = TRUE) / sum(!is.na(y[detected, ]))))
  }
  # Where a design is searched on a form, optim() is held to a tighter tolerance than
  # unmarked's default, at which a search on the form ended up to 8.8e-4 short of the top in
  # log-likelihood, and 31 of 103 surveys more than 1e-6 short; with it, none more than 2e-10
  # (peek#85). A fit searched as written keeps unmarked's default, so it stays occu()'s own.
  on_form <- !is.null(d$frame$back$psi) || !is.null(d$frame$back$p)
  control <- if (on_form) list(reltol = 1e-12, maxit = 1000) else list()
  messages <- list(default = character(), data = character())
  fit_from <- function(start) {
    tryCatch(
      withCallingHandlers(
        if (start == "default") {
          unmarked::occu(d$frame$formula, data = umf, se = TRUE, control = control)
        } else {
          unmarked::occu(d$frame$formula, data = umf, se = TRUE, starts = from_data, control = control)
        },
        warning = function(w) {
          messages[[start]] <<- c(messages[[start]], conditionMessage(w))
          invokeRestart("muffleWarning")
        }
      ),
      error = function(e) {
        messages[[start]] <<- c(messages[[start]], conditionMessage(e))
        NULL
      }
    )
  }
  fits <- list(default = fit_from("default"), data = fit_from("data"))
  fits <- fits[!vapply(fits, is.null, logical(1))]
  if (!length(fits)) {
    chk::abort_chk("unmarked could not fit the model: ", paste(unique(unlist(messages)), collapse = "; "))
  }
  margin <- 1e-3
  nll <- vapply(fits, function(f) f@negLogLike, numeric(1))
  start <- names(fits)[1]
  if (length(fits) == 2 && nll[["data"]] < nll[["default"]] - margin) start <- "data"
  m <- fits[[start]]
  messages <- messages[[start]]
  b_psi <- unname(unmarked::coef(m, type = "state"))
  b_p <- unname(unmarked::coef(m, type = "det"))
  if (length(b_psi) != ncol(d$psi$x) || length(b_p) != ncol(d$p$x)) {
    chk::abort_chk("The design matrices do not match the coefficients unmarked returned.")
  }
  key <- c(paste0("psi:", colnames(d$psi$x)), paste0("p:", colnames(d$p$x)))
  v <- tryCatch(unmarked::vcov(m), error = function(e) NULL)
  # The coefficients of the designs as written, and their covariance: the search's, carried
  # back by a linear map, so both are exact. The Hessian stays the search's
  # (`convergence$hessian`): that is the scale its check reads.
  if (on_form) {
    as_is <- function(b, n) if (is.null(b)) diag(n) else b
    i_psi <- seq_along(b_psi)
    i_p <- length(b_psi) + seq_along(b_p)
    back <- matrix(0, length(key), length(key))
    back[i_psi, i_psi] <- as_is(d$frame$back$psi, length(i_psi))
    back[i_p, i_p] <- as_is(d$frame$back$p, length(i_p))
    b <- drop(back %*% c(b_psi, b_p))
    b_psi <- b[i_psi]
    b_p <- b[i_p]
    if (!is.null(v)) v <- back %*% v %*% t(back)
  }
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
    aic = 2 * m@negLogLike + 2 * length(key),
    convergence = list(
      code = m@opt$convergence, message = m@opt$message, hessian = m@opt$hessian, warnings = messages,
      start = start
    ),
    fitted = list(psi = unname(stats::plogis(drop(d$psi$x %*% b_psi))), p = p_fitted)
  )
}

# The probability that each fitted site holds the species, given what its visits showed
# (peek#20). The likelihood sums that state out; this gives it back. At a site with no
# detection it is
#   psi * prod(1 - p) / (psi * prod(1 - p) + 1 - psi)
# over the visits made, whose logit is exactly logit(psi) + sum(log(1 - p)). So the interval is
# a Wald interval on that logit, like every other interval of a fit: its gradient in occupancy's
# coefficients is the site's row of that design, and in detection's it is minus the sum over the
# visits made of p times the visit's row. A site with a detection holds the species, since
# nothing is detected where it is absent: its state is known, not estimated.
#
# Returned as the list of a fit's states, one table per unseen state. Each table carries what
# `fit_checked()` needs to hold it to the boundary rule, and loses it there: its own logit, and
# the fitted occupancy and detection it was computed from, each with the row it belongs to.
occupancy_states <- function(d, core, level) {
  y <- d$y
  n_site <- nrow(y)
  n_visit <- ncol(y)
  co <- core$coefficients
  b_psi <- co$estimate[co$parameter == "psi"]
  b_p <- co$estimate[co$parameter == "p"]
  made <- !is.na(y)
  eta_p <- drop(d$p$x %*% b_p)
  # log(1 - p) at every visit made, taken on the logit so that p near 1 keeps its digits
  log_miss <- matrix(stats::plogis(eta_p, lower.tail = FALSE, log.p = TRUE), n_site, n_visit, byrow = TRUE)
  eta <- drop(d$psi$x %*% b_psi) + rowSums(log_miss * made)
  # a row of detection's design with no visit is all zero, so it adds nothing here
  grad_p <- -rowsum(d$p$x * stats::plogis(eta_p), rep(seq_len(n_site), each = n_visit))
  se_eta <- se_linear(cbind(d$psi$x, grad_p), core$vcov)
  detected <- unname(rowSums(y, na.rm = TRUE) > 0)
  out <- wald_logit(eta, se_eta, level)
  out[detected, ] <- data.frame(estimate = 1, se = 0, lower = 1, upper = 1)
  rownames(out) <- NULL
  table <- cbind(data.frame(site = d$rows, detected = detected), out)
  i_psi <- seq_along(b_psi)
  block <- function(i) if (is.null(core$vcov)) NULL else core$vcov[i, i, drop = FALSE]
  visits <- which(as.vector(t(made)))
  inputs <- rbind(
    data.frame(row = seq_len(n_site), eta = drop(d$psi$x %*% b_psi), se = se_linear(d$psi$x, block(i_psi))),
    data.frame(
      row = rep(seq_len(n_site), each = n_visit)[visits], eta = eta_p[visits],
      se = se_linear(d$p$x[visits, , drop = FALSE], block(length(b_psi) + seq_along(b_p)))
    )
  )
  list(site = structure(table, link = data.frame(eta = eta, se = se_eta), known = detected,
                        parameters = c("psi", "p"), inputs = inputs))
}

#' @export
diag_sample.pk_occupancy <- function(fit) {
  y <- fit$data$y
  detected <- sum(rowSums(y, na.rm = TRUE) > 0)
  revisited <- sum(rowSums(!is.na(y)) >= 2)
  missed <- sum(y == 0, na.rm = TRUE)
  rbind(
    diagnostics_row("sites_with_detection", detected, 1, detected >= 1),
    diagnostics_row("sites_revisited", revisited, 1, revisited >= 1),
    diagnostics_row("visits_without_detection", missed, 1, missed >= 1)
  )
}

# The chi-square of MacKenzie and Bailey (2004). Sites are grouped by the occasions they were
# visited on. Within a group, the observed number of sites with each detection history is
# compared with the number expected, which is the sum over the group's sites of the
# probability of that history; histories that no site showed add their expected number.
#   y: sites x visits; psi: one per site; p: sites x visits (ignored where y is NA)
occupancy_chisq <- function(y, psi, p) {
  made <- !is.na(y)
  group <- apply(made, 1, function(r) paste(as.integer(r), collapse = ""))
  total <- 0
  for (g in unique(group)) {
    i <- which(group == g)
    cols <- which(made[i[1], ])
    if (!length(cols)) next
    y_g <- y[i, cols, drop = FALSE]
    p_g <- p[i, cols, drop = FALSE]
    key <- apply(y_g, 1, paste, collapse = "")
    histories <- unique(y_g)
    observed <- as.vector(table(factor(key, levels = apply(histories, 1, paste, collapse = ""))))
    expected <- vapply(seq_len(nrow(histories)), function(r) {
      h <- histories[r, ]
      lik <- rep(1, length(i))
      for (j in seq_along(cols)) lik <- lik * (if (h[j] == 1) p_g[, j] else 1 - p_g[, j])
      sum(psi[i] * lik + (1 - psi[i]) * all(h == 0))
    }, numeric(1))
    total <- total + sum((observed - expected)^2 / expected) + (length(i) - sum(expected))
  }
  total
}

#' @export
gof_statistic.pk_occupancy <- function(fit, y, fitted) {
  occupancy_chisq(y, fitted$psi, fitted$p)
}

# TRUE at every cell after its site's first detection, whether or not a visit was made there.
occupancy_after_detection <- function(y) {
  first <- apply(y == 1, 1, function(r) which(r)[1])
  after <- col(y) > first
  after[is.na(after)] <- FALSE
  after
}

# Does the history look like a protocol that stops visiting a site once the species is found
# there? TRUE when no site was visited after its first detection and at least one site had an
# occasion left after it. That is a pattern, not the protocol: a survey that planned fewer
# visits at some sites and has few detections can show it too (research/recovery_occupancy.md).
occupancy_stopped <- function(y) {
  after <- occupancy_after_detection(y)
  any(after) && !any(after & !is.na(y))
}

# The check gives a simulated survey the data's own missing visits, so it takes them as fixed
# before the survey. Visits that stopped at a detection were not: simulated sites would keep
# the visits the real ones had, whatever they detected, and a sound survey is rejected
# (peek#21). So the check is not run there.
#' @export
gof_skip.pk_occupancy <- function(fit) {
  if (!occupancy_stopped(fit$data$y)) return(NULL)
  "no site was visited after its first detection, and the check takes the visits not made as fixed in advance"
}

# A survey from the fitted probabilities, with the same visits missing as the data.
#' @export
gof_simulate.pk_occupancy <- function(fit) {
  y <- fit$data$y
  p <- fit$fitted$p
  p[is.na(p)] <- 0
  sim <- pk_sim_occupancy(nrow(y), ncol(y), psi = fit$fitted$psi, p = p)
  attr(sim, "truth") <- NULL
  sim[is.na(y)] <- NA_integer_
  sim
}

#' @export
gof_refit.pk_occupancy <- function(fit, y) {
  d <- list(frame = fit$data$frame, psi = fit$designs$psi, p = fit$designs$p)
  occupancy_core(d, y, fit$level)$fitted
}
