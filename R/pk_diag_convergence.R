#' Check that a fit converged
#'
#' Three checks on the optimiser behind a fit. A fit that fails one has estimates that should
#' not be read as they stand: the optimiser stopped early, or the data do not hold enough to
#' pin an estimate down.
#'
#' - `optimiser`: the optimiser's own convergence code, which is 0 when it converged.
#' - `hessian`: the smallest eigenvalue of the Hessian of the negative log-likelihood at the
#'   estimates. It must be above `1e-6`. At or below that, the likelihood is flat in some
#'   direction, and a standard error on the logit scale would be in the hundreds or more.
#'   For [pk_fit_occupancy()] and [pk_fit_multiscale()] it is the Hessian of the coefficients
#'   the fit searched on. Where a formula gives two or more columns those are of columns on one
#'   scale that do not move together, so there the check does not turn on the units of a
#'   covariate; see "Covariates" on either page for the formulas searched as written.
#' - `standard_errors`: the number of coefficients whose standard error is missing or not
#'   finite, which must be 0.
#'
#' A fit that searched for nothing has no optimiser to check: [pk_fit_overlap()] computes its
#' estimate from the data directly. Its three rows are there, not run, and each `note` says why.
#' A fit whose optimiser cannot answer a check has that row not run, and its `note` says why:
#' [pk_fit_removal()] searches with [stats::optimize()], which returns no convergence code, so
#' its `optimiser` row is not run, and its other two rows read the fit as for any other.
#'
#' @param fit A fit returned by a `pk_fit_*()` function.
#'
#' @return A data frame with one row per check and the columns of `fit$diagnostics`: `check`,
#'   `parameter`, `value`, `limit`, `pass` and `note`. Anything the optimiser warned of is in
#'   the first row's `note`.
#'
#' @seealso [pk_diag_boundary()], [pk_diag_sample()], [pk_diag_gof()]
#' @export
#' @examplesIf requireNamespace("unmarked", quietly = TRUE)
#' set.seed(1)
#' fit <- pk_fit_occupancy(pk_sim_occupancy(100, 5, psi = 0.6, p = 0.3), nsim = 0)
#' pk_diag_convergence(fit)
#'
#' # every visit a detection: nothing in the data separates psi from p
#' pk_diag_convergence(pk_fit_occupancy(matrix(1L, 20, 4), nsim = 0))
pk_diag_convergence <- function(fit) {
  check_fit(fit)
  conv <- fit$convergence
  limit_hessian <- 1e-6
  # A fit with no optimiser says so, in `convergence$none`: its rows are not run, which is not
  # the same as failed.
  if (!is.null(conv$none)) {
    why <- paste0("not run: ", conv$none)
    return(rbind(
      diagnostics_row("optimiser", NA_real_, 0, NA, why),
      diagnostics_row("hessian", NA_real_, limit_hessian, NA, why),
      diagnostics_row("standard_errors", NA_real_, 0, NA, why)
    ))
  }
  code <- if (is.null(conv$code)) NA_real_ else conv$code
  note <- paste(unique(conv$warnings), collapse = "; ")
  # A check this fit's optimiser cannot answer is named in `convergence$not_run`, with the reason
  # (peek#95): its row is not run, which is not the same as failed. A fit with neither a code nor
  # such a reason still fails the optimiser row.
  not_run <- function(check) check %in% names(conv$not_run)
  why <- function(check, then = character()) {
    paste(c(paste0("not run: ", conv$not_run[[check]]), then[nzchar(then)]), collapse = "; ")
  }

  eig <- NA_real_
  h <- conv$hessian
  if (is.matrix(h) && length(h) && all(is.finite(h))) {
    eig <- min(eigen((h + t(h)) / 2, symmetric = TRUE, only.values = TRUE)$values)
  }
  se_bad <- sum(!is.finite(fit$coefficients$se))

  rbind(
    if (not_run("optimiser")) {
      diagnostics_row("optimiser", NA_real_, 0, NA, why("optimiser", note))
    } else {
      diagnostics_row("optimiser", code, 0, !is.na(code) && code == 0, note)
    },
    if (not_run("hessian")) {
      diagnostics_row("hessian", NA_real_, limit_hessian, NA, why("hessian"))
    } else {
      diagnostics_row("hessian", eig, limit_hessian, !is.na(eig) && eig > limit_hessian)
    },
    if (not_run("standard_errors")) {
      diagnostics_row("standard_errors", NA_real_, 0, NA, why("standard_errors"))
    } else {
      diagnostics_row("standard_errors", se_bad, 0, se_bad == 0)
    }
  )
}

# A fit, or an error that says what was expected.
check_fit <- function(fit) {
  if (!inherits(fit, "pk_fit")) {
    chk::abort_chk("`fit` must be a fit returned by a `pk_fit_*()` function.")
  }
  invisible(fit)
}
