#' Check whether an estimate sits on a boundary
#'
#' An estimated probability of almost exactly 0 or 1 is usually the data running out, not a
#' finding. With few visits and low detection, a survey can show nothing that says any site is
#' empty, and the fit answers that every site is occupied. Such an estimate has no usable
#' interval, and this check flags it.
#'
#' One row per parameter of `fit$estimates`. The value is the estimate's distance to the
#' nearer of 0 and 1, and the check fails when that is below `distance`.
#'
#' @param fit A fit returned by a `pk_fit_*()` function.
#' @param distance How close to 0 or 1 counts as on the boundary. Default 0.01.
#'
#' @return A data frame with one row per parameter and the columns of `fit$diagnostics`:
#'   `check`, `parameter`, `value`, `limit`, `pass` and `note`.
#'
#' @references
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
#' fit$estimates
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
