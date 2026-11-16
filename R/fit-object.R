# The object every `pk_fit_*()` returns. One constructor, so each model's fit has the same
# parts and the tables made from a fit live on it (peek#3, gate decision 1).
#
#   model         the model's name, the <model> of pk_fit_<model>()
#   backend       the package that fitted it and its version, or peek and its version
#   estimates     one row per parameter on the probability scale: estimate, se, lower, upper
#   coefficients  one row per coefficient on the link scale
#   vcov          the coefficients' covariance, named "<parameter>:<term>"; NULL if none exists
#   loglik        the log-likelihood at the estimates
#   aic           Akaike's information criterion, for comparing fits to the same data
#   n             what the fit was made from
#   level         the level of every interval
#   convergence   what the optimiser reported: code, messages, hessian
#   designs       per parameter, the design matrix and what predict() needs to rebuild it
#   fitted        per parameter, the fitted probability for every row of its design
#   data          the data as fitted
#   diagnostics   one row per check: check, parameter, value, limit, pass, note
new_pk_fit <- function(model, backend, estimates, coefficients, vcov, loglik, aic, n, level,
                       convergence, designs, fitted, data) {
  structure(
    list(
      model = model, backend = backend, estimates = estimates, coefficients = coefficients,
      vcov = vcov, loglik = loglik, aic = aic, n = n, level = level, convergence = convergence,
      designs = designs, fitted = fitted, data = data, diagnostics = diagnostics_empty()
    ),
    class = c(paste0("pk_", model), "pk_fit")
  )
}

# The diagnostics table with no rows, and one row of it. Every check writes its rows with
# `diagnostics_row()`, so the columns are set in one place.
diagnostics_empty <- function() {
  data.frame(
    check = character(), parameter = character(), value = numeric(), limit = numeric(),
    pass = logical(), note = character()
  )
}

diagnostics_row <- function(check, value, limit, pass, note = "", parameter = NA_character_) {
  data.frame(
    check = check, parameter = parameter, value = as.numeric(value), limit = as.numeric(limit),
    pass = as.logical(pass), note = note
  )
}

# The coefficients and covariance of one parameter's part of the model.
fit_part <- function(fit, parameter) {
  co <- fit$coefficients[fit$coefficients$parameter == parameter, , drop = FALSE]
  key <- paste0(parameter, ":", co$term)
  list(
    beta = stats::setNames(co$estimate, co$term),
    vcov = if (is.null(fit$vcov)) NULL else fit$vcov[key, key, drop = FALSE]
  )
}

# The parameters whose row of `estimates` the boundary check flags. What the optimiser returns
# for such a parameter is where it stopped, so the parameter's rows in `estimates` and from
# `predict()` carry no standard error and no interval (peek#19). The coefficient table keeps
# both: they are the evidence. A parameter flagged by its fitted values alone keeps its
# intervals, apart from the predictions that are themselves stuck (`predict.pk_fit()`).
boundary_flagged <- function(fit) {
  d <- fit$diagnostics
  failed <- d$check == "boundary" & !is.na(d$pass) & !d$pass
  unique(d$parameter[failed])
}

# The last step of every `pk_fit_*()`: the checks, and then what they change. A parameter the
# boundary check flags loses its standard error and interval here, after the checks have read
# the rows as the optimiser left them, so `fit$estimates` and `predict()` agree for every model.
fit_checked <- function(fit, nsim) {
  fit$diagnostics <- diagnostics_all(fit, nsim)
  fit$estimates[fit$estimates$parameter %in% boundary_flagged(fit), interval_cols] <- NA_real_
  fit
}

#' The fit object: its tables, and predictions from it
#'
#' Every `pk_fit_*()` function returns an object of class `pk_fit`. The tables made from a fit
#' are parts of it, so there is nothing more to call to read a result:
#'
#' - `fit$estimates`: one row per parameter on the probability scale, with its standard error
#'   and interval. Where a parameter has covariates, the row is its value at the mean of each
#'   column of the design: the mean of the fitted logits, carried back to a probability. That
#'   is not the mean over sites or visits, and for a factor it is a value no level has. Use
#'   `predict()` for the value at covariates you choose.
#' - `fit$coefficients`: one row per coefficient on the logit scale.
#' - `fit$diagnostics`: one row per check, with the value it found, the limit it was held to
#'   and whether it passed. A check that fails is part of the result, and a check that was not
#'   run is a row that says so. A pass means the check did not flag the fit against its limit.
#'   It does not say an estimate is sound: a survey too small for the model can pass every
#'   check and still give an estimate that runs high.
#' - `fit$loglik` and `fit$aic`: the log-likelihood and Akaike's information criterion, for
#'   comparing fits of different formulas to the same data.
#'
#' `predict()` returns the same kind of table for covariate values you choose.
#'
#' Intervals are Wald intervals taken on the logit scale, so they stay inside 0 and 1. A
#' standard error that could not be computed gives an estimate with no interval. So does an
#' estimate the boundary check flags ([pk_diag_boundary()]): it comes back with `NA` for `se`,
#' `lower` and `upper`, in `fit$estimates` and from `predict()`, because what a fit returns at
#' a boundary is where its search stopped. `predict()` holds each value it returns to the same
#' rule: one within the check's distance of 0 or 1 whose interval, at the level asked for,
#' would reach past one half has no interval. `fit$coefficients` keeps what the search returned.
#'
#' @param object,x A fit returned by a `pk_fit_*()` function.
#' @param newdata A data frame with a column for each covariate the parameter's formula uses,
#'   one row per prediction. Left out, the parameter's row of `fit$estimates` is returned.
#' @param parameter Which parameter to predict, for example `"psi"` or `"p"`. Default: the
#'   first the fit has.
#' @param level The level of the interval. Default: the level the fit was made with.
#' @param ... Not used.
#'
#' @return `predict()` returns a data frame: the covariate columns of `newdata` that were
#'   used, then `estimate`, `se`, `lower` and `upper` on the probability scale. `print()`
#'   returns the fit, invisibly.
#'
#' @name pk_fit
#' @examplesIf requireNamespace("unmarked", quietly = TRUE)
#' set.seed(1)
#' site <- data.frame(elev = rnorm(150))
#' y <- pk_sim_occupancy(150, n_visit = 5, psi = plogis(0.2 + 1 * site$elev), p = 0.4)
#' fit <- pk_fit_occupancy(y, psi = ~elev, site = site, nsim = 0)
#'
#' fit$estimates
#' fit$coefficients
#'
#' # occupancy one standard deviation below the mean elevation, at it, and above it
#' predict(fit, data.frame(elev = c(-1, 0, 1)))
NULL

#' @rdname pk_fit
#' @export
predict.pk_fit <- function(object, newdata = NULL, parameter = NULL, level = object$level, ...) {
  parameters <- names(object$designs)
  if (is.null(parameter)) parameter <- parameters[1]
  chk::chk_string(parameter)
  if (!parameter %in% parameters) {
    chk::abort_chk("`parameter` must be one of ", paste(parameters, collapse = ", "), ", not ", parameter, ".")
  }
  chk::chk_number(level)
  chk::chk_range(level, c(0, 1), inclusive = FALSE)
  part <- fit_part(object, parameter)
  design <- object$designs[[parameter]]
  flagged <- parameter %in% boundary_flagged(object)
  if (is.null(newdata)) {
    x_bar <- matrix(design$x_mean, nrow = 1)
    out <- wald_logit(drop(x_bar %*% part$beta), se_linear(x_bar, part$vcov), level)
    if (flagged) out <- no_interval(out)
    return(out)
  }
  if (!is.data.frame(newdata)) chk::abort_chk("`newdata` must be a data frame.")
  tt <- stats::delete.response(design$terms)
  vars <- all.vars(tt)
  absent <- setdiff(vars, names(newdata))
  if (length(absent)) {
    chk::abort_chk("`newdata` has no column for ", paste(absent, collapse = ", "), ", which ", parameter, " uses.")
  }
  used <- as.data.frame(newdata)[, vars, drop = FALSE]
  if (anyNA(used)) chk::abort_chk("`newdata` has a missing value in a covariate ", parameter, " uses.")
  x_new <- if (length(vars)) {
    stats::model.matrix(tt, stats::model.frame(tt, used, xlev = design$xlev, na.action = stats::na.fail))
  } else {
    matrix(1, nrow(newdata), 1L)
  }
  eta <- drop(x_new %*% part$beta)
  se_eta <- se_linear(x_new, part$vcov)
  out <- wald_logit(eta, se_eta, level)
  # A prediction that is itself stuck at 0 or 1 has no interval: the rule of the fit's
  # `boundary_fitted` check, at the distance the fit was checked with and the level asked for.
  distance <- object$diagnostics$limit[object$diagnostics$check == "boundary"][1]
  ratio <- fitted_ratio(eta, se_eta, distance)
  stuck <- !is.na(ratio) & ratio < stats::qnorm(1 - (1 - level) / 2)
  out <- no_interval(out, flagged | stuck)
  rownames(out) <- NULL
  cbind(used, out)
}

# The standard error of each row of `x %*% beta`. With no covariance, there is none.
se_linear <- function(x, vcov) {
  if (is.null(vcov)) return(rep(NA_real_, nrow(x)))
  v <- rowSums((x %*% vcov) * x)
  v[!is.finite(v) | v < 0] <- NA_real_
  sqrt(v)
}

#' @rdname pk_fit
#' @export
print.pk_fit <- function(x, ...) {
  cat("<pk_fit> ", x$model, ", fitted with ", x$backend[["package"]], " ", x$backend[["version"]], "\n", sep = "")
  cat(paste(x$n, gsub("_", " ", names(x$n)), collapse = ", "), "\n", sep = "")
  cat("\nEstimates (", format(100 * x$level), "% interval):\n", sep = "")
  est <- x$estimates
  num <- vapply(est, is.numeric, logical(1))
  est[num] <- lapply(est[num], function(v) round(v, 3))
  print(est, row.names = FALSE)
  cat("\nDiagnostics:\n")
  if (nrow(x$diagnostics)) {
    d <- x$diagnostics
    number <- function(v) ifelse(is.na(v), "", formatC(v, digits = 3, format = "g"))
    shown <- data.frame(
      check = d$check, parameter = ifelse(is.na(d$parameter), "", d$parameter),
      value = number(d$value), limit = number(d$limit),
      pass = ifelse(is.na(d$pass), "not run", ifelse(d$pass, "yes", "NO"))
    )
    print(shown, row.names = FALSE, right = FALSE)
    noted <- nzchar(d$note)
    if (any(noted)) cat(paste0("  ", d$check[noted], ": ", d$note[noted], "\n"), sep = "")
    failed <- which(!is.na(d$pass) & !d$pass)
    not_run <- sum(is.na(d$pass))
    if (length(failed)) {
      cat("\n", length(failed), " check", if (length(failed) > 1) "s", " failed: ",
          paste(unique(d$check[failed]), collapse = ", "), ". Read the estimates with that in mind.\n", sep = "")
    }
    if (not_run) cat(not_run, " check", if (not_run > 1) "s", " not run.\n", sep = "")
  } else {
    cat("none run\n")
  }
  invisible(x)
}
