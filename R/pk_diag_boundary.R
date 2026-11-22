#' Check whether an estimate sits on a boundary
#'
#' An estimated probability of almost exactly 0 or 1 is usually the data running out, not a
#' finding. With few visits and low detection, a survey can show nothing that says any site is
#' empty, and the fit answers that every site is occupied. What a fit returns there is where
#' its search stopped, not a measurement, and this check flags it.
#'
#' The check has two kinds of row:
#'
#' - `boundary`, one per probability in `fit$estimates` that a search could have stopped at: a
#'   row whose parameter has a design. Abundance has none, and neither has the overlap of
#'   [pk_fit_overlap()], which is computed from the data with no search, so a fit of that kind
#'   has no row here. The value is the estimate's distance to the nearer of 0 and 1, and the
#'   row fails when that is below `distance`.
#' - `boundary_fitted`, one per parameter whose formula has a covariate. It reads every fitted
#'   value of the parameter: each site's occupancy, each visit's detection. Among those within
#'   `distance` of 0 or 1, the value is the smallest ratio of the fitted logit to its standard
#'   error, and the row fails when that is below the normal quantile of the fit's level (1.96
#'   at 95%), or when such a fitted value has no standard error. With no fitted value that
#'   close to 0 or 1 the row passes, and its value is `NA`.
#'
#' The second kind is there because, with covariates, the row in `fit$estimates` is one value,
#' taken at the mean of the covariates, and it can sit well inside 0 and 1 while part of the
#' model has run away. Where a covariate splits the sites, the species at every site on one
#' side of some value and at none on the other, no finite slope fits best (Albert and Anderson
#' 1984): the search climbs until it is stopped. The same happens to one level of a factor
#' when the species was detected at every site, or on every visit, of that level.
#'
#' What tells such a fitted value from a real one is its interval. A fitted value of 0.9999
#' whose interval, at the fit's level, reaches down past one half says nothing about which side
#' of one half the truth is on, and that is the rule: a ratio below the quantile is an interval
#' that crosses one half. A steep effect the data pin down also puts sites within `distance`
#' of 0 or 1, with intervals that stay on their side, and passes. The rule reads fitted values
#' and not coefficients, so it does not depend on a covariate's units or on how a factor or a
#' polynomial is coded.
#'
#' A parameter whose `boundary` row fails keeps its estimate and reports `NA` for `se`, `lower`
#' and `upper`, in `fit$estimates` and from [predict()][pk_fit]. A row that is not a
#' probability, such as the abundance [pk_fit_removal()] gives at each site, is computed from
#' the probabilities, so it reports `NA` for them too where any `boundary` row fails. A failed `boundary_fitted` row
#' says that some fitted value is stuck, not that all are: `predict()` applies the same rule to
#' each value it returns and gives no interval for one that is itself stuck. So a level of a
#' factor that has run away loses its interval, and the other levels keep theirs.
#' `fit$coefficients` keeps what the search returned.
#'
#' A sound fit can fail a `boundary_fitted` row. Where an effect is steep and the formula has
#' more terms than the effect needs, such as a quadratic, a site in the tail can be fitted near
#' 0 or 1 with a wide interval. The flag is true of that site, and that site's prediction is
#' the one returned with no interval.
#'
#' @param fit A fit returned by a `pk_fit_*()` function.
#' @param distance How close to 0 or 1 counts as on the boundary. Default 0.01.
#'
#' @return A data frame with one `boundary` row per parameter that has a design, then one
#'   `boundary_fitted` row per parameter with a covariate, and the columns of
#'   `fit$diagnostics`: `check`, `parameter`, `value`, `limit`, `pass` and `note`. It has no
#'   rows for a fit with no such parameter.
#'
#' @references
#' Albert, A. and Anderson, J. A. (1984). On the existence of maximum likelihood estimates in
#' logistic regression models. *Biometrika* 71, 1-10. \doi{10.1093/biomet/71.1.1}
#'
#' Guillera-Arroita, G., Ridout, M. S. and Morgan, B. J. T. (2010). Design of occupancy studies
#' with imperfect detection. *Methods in Ecology and Evolution* 1, 131-139.
#' \doi{10.1111/j.2041-210X.2010.00017.x}
#'
#' @seealso [pk_diag_convergence()], [pk_diag_sample()], [pk_diag_gof()]
#' @export
#' @examplesIf requireNamespace("unmarked", quietly = TRUE)
#' # one detection in three visits at every one of 30 sites
#' y <- matrix(0L, 30, 3)
#' y[cbind(1:30, rep(1:3, 10))] <- 1L
#' fit <- pk_fit_occupancy(y, nsim = 0)
#' # occupancy is at 1: the estimate is kept, with no standard error and no interval
#' fit$estimates
#' pk_diag_boundary(fit)
#'
#' # occupancy that switches from 0 to 1 at an elevation of zero: the slope runs away
#' set.seed(1)
#' site <- data.frame(elev = rnorm(80))
#' y <- pk_sim_occupancy(80, n_visit = 4, psi = as.numeric(site$elev > 0), p = 0.9)
#' fit <- suppressWarnings(pk_fit_occupancy(y, psi = ~elev, site = site, nsim = 0))
#' fit$coefficients
#' pk_diag_boundary(fit)
pk_diag_boundary <- function(fit, distance = 0.01) {
  check_fit(fit)
  chk::chk_number(distance)
  chk::chk_range(distance, c(0, 0.5))
  # Only a probability has 0 and 1 to sit on: the rows of parameters with a design.
  probability <- fit$estimates[fit$estimates$parameter %in% names(fit$designs), , drop = FALSE]
  # A fit with no such row searched for nothing, so nothing of it can sit where a search stopped.
  if (!nrow(probability)) return(diagnostics_empty())
  est <- probability$estimate
  value <- pmin(est, 1 - est)
  rows <- diagnostics_row(
    "boundary", value, distance, !is.na(value) & value >= distance,
    parameter = probability$parameter
  )
  # With covariates the headline row is one value. Every fitted value is read too: one within
  # `distance` of 0 or 1 whose own interval, at the fit's level, reaches past one half is where
  # the search stopped. A row of the design with no data is all zero, a fitted value of one
  # half, so it is never read.
  limit <- stats::qnorm(1 - (1 - fit$level) / 2)
  fitted <- do.call(rbind, lapply(names(fit$designs), function(parameter) {
    x <- unique(fit$designs[[parameter]]$x)
    if (identical(colnames(x), "(Intercept)")) return(NULL)
    part <- fit_part(fit, parameter)
    z <- fitted_ratio(drop(x %*% part$beta), se_linear(x, part$vcov), distance)
    value <- if (all(is.na(z))) NA_real_ else min(z, na.rm = TRUE)
    diagnostics_row("boundary_fitted", value, limit, is.na(value) || value >= limit, parameter = parameter)
  }))
  rbind(rows, fitted)
}
