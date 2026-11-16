#' Check whether an estimate sits on a boundary
#'
#' An estimated probability of almost exactly 0 or 1 is usually the data running out, not a
#' finding. With few visits and low detection, a survey can show nothing that says any site is
#' empty, and the fit answers that every site is occupied. What a fit returns there is where
#' its search stopped, not a measurement, and this check flags it.
#'
#' The check has two kinds of row:
#'
#' - `boundary`, one per parameter of `fit$estimates`. The value is the estimate's distance to
#'   the nearer of 0 and 1, and the row fails when that is below `distance`.
#' - `boundary_slope`, one per coefficient other than an intercept, so only where a formula has
#'   covariates. The value is the coefficient's standard error times the standard deviation of
#'   its column of the design, and the row fails when that is above `qlogis(1 - distance)`, or
#'   when the coefficient has no standard error.
#'
#' The second kind is there because, with covariates, the row in `fit$estimates` is one value,
#' taken at the mean of the covariates, and it can sit well inside 0 and 1 while a slope has
#' run away. Where a covariate splits the sites, the species at every site on one side of some
#' value and at none on the other, no finite slope fits best (Albert and Anderson 1984): the
#' search climbs until it is stopped, and the slope and its standard error are both large.
#'
#' The value of a `boundary_slope` row is the standard error of the change in the logit across
#' one standard deviation of the covariate, so it does not depend on the covariate's units.
#' Its limit is `distance` carried to the logit scale, 4.6 at the default, so the two kinds of
#' row share one number. A slope near zero with an ordinary standard error passes, and so does
#' a steep slope the data pin down, even where it puts sites within `distance` of 0 or 1. For
#' detection the standard deviation is taken over the visits that were made.
#'
#' A parameter with a failed row of either kind keeps its estimate and reports `NA` for `se`,
#' `lower` and `upper`, in `fit$estimates` and from [predict()][pk_fit]. `fit$coefficients`
#' keeps what the search returned.
#'
#' @param fit A fit returned by a `pk_fit_*()` function.
#' @param distance How close to 0 or 1 counts as on the boundary. Default 0.01.
#'
#' @return A data frame with one row per parameter, then one per coefficient other than an
#'   intercept, and the columns of `fit$diagnostics`: `check`, `parameter`, `value`, `limit`,
#'   `pass` and `note`. A coefficient's row names it as `<parameter>:<term>`, for example
#'   `psi:elev`.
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
  est <- fit$estimates$estimate
  value <- pmin(est, 1 - est)
  rows <- diagnostics_row(
    "boundary", value, distance, !is.na(value) & value >= distance,
    parameter = fit$estimates$parameter
  )
  co <- fit$coefficients
  slope <- co$term != "(Intercept)"
  if (!any(slope)) return(rows)
  # the same distance on the logit scale, so the two limits are one number
  limit <- stats::qlogis(1 - distance)
  spread <- mapply(function(parameter, term) fit$designs[[parameter]]$x_sd[[term]], co$parameter[slope], co$term[slope])
  value <- co$se[slope] * unname(spread)
  rbind(
    rows,
    diagnostics_row(
      "boundary_slope", value, limit, !is.na(value) & value <= limit,
      parameter = paste0(co$parameter[slope], ":", co$term[slope])
    )
  )
}
