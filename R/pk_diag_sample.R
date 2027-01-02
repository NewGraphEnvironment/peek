#' Check that the data can inform the estimates
#'
#' Some surveys cannot answer the question a model asks of them, whatever the optimiser
#' reports. This check counts what the estimates rest on and flags a survey that has none of
#' it.
#'
#' For an occupancy fit:
#'
#' - `sites_with_detection`: sites with at least one detection. With none, there is nothing to
#'   estimate detection from.
#' - `sites_revisited`: sites visited at least twice. With none, a site that holds the species
#'   and was missed cannot be told from a site that is empty.
#' - `visits_without_detection`: visits made that detected nothing. With none, nothing in the
#'   data says the species is ever missed or ever absent.
#'
#' Each must be at least 1. Passing means the estimate exists, not that it is precise: see the
#' interval for that.
#'
#' For an overlap fit ([pk_fit_overlap()]) the rows are `detections_a` and `detections_b`, the
#' detections of each species, and each must be at least 50: below that the estimate rests on
#' few detections, and on the estimator kept for small samples. Passing both says there
#' are enough detections for the estimator kept for larger samples, not that the estimate is
#' close: with 100 and with 200 detections of each species it was measured to run low where the
#' overlap is high. See "Diagnostics" in the help of [pk_fit_overlap()].
#'
#' For a richness fit ([pk_fit_richness()]) the rows are `coverage`, the estimated sample
#' coverage, which must be at least 0.9, and `seen_twice`, the species detected in exactly two
#' units, which must be at least 1 where two or more species were detected in exactly one:
#' with none, the estimate of the species missed rests on those detected once alone. Passing
#' both does not say the estimate is close: on simulated surveys of 60 units, of a community
#' with many rare species, the fits that passed both averaged about half the species there
#' were. See "Diagnostics" in the help of [pk_fit_richness()].
#'
#' @param fit A fit returned by a `pk_fit_*()` function.
#'
#' @return A data frame with one row per check and the columns of `fit$diagnostics`: `check`,
#'   `parameter`, `value`, `limit`, `pass` and `note`.
#'
#' @seealso [pk_diag_convergence()], [pk_diag_boundary()], [pk_diag_gof()]
#' @export
#' @examplesIf requireNamespace("unmarked", quietly = TRUE)
#' # one visit to each site
#' set.seed(1)
#' y <- pk_sim_occupancy(n_site = 60, n_visit = 1, psi = 0.6, p = 0.5)
#' pk_diag_sample(pk_fit_occupancy(y, nsim = 0))
pk_diag_sample <- function(fit) {
  check_fit(fit)
  diag_sample(fit)
}

# What "the data can inform the estimates" means differs by model, so each model supplies its
# own rows as a method.
diag_sample <- function(fit) {
  UseMethod("diag_sample")
}

#' @export
diag_sample.default <- function(fit) {
  chk::abort_chk("No sample check is defined for a fit of model ", fit$model, ".")
}
