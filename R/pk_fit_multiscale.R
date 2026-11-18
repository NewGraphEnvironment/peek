#' Fit multi-scale occupancy to a survey with two levels of repeats
#'
#' Estimates the probability that a site holds a species (`psi`), the probability that a
#' sample taken there holds what detects it, such as its DNA (`theta`), and the probability
#' that one replicate of such a sample shows it (`p`). Water samples at a site, each run as
#' several PCR replicates, are the case it was written for: a sample can miss the species at
#' a site that holds it, and a PCR can miss DNA that is in the sample.
#'
#' The model is the multi-scale occupancy model of Nichols et al. (2008), used for
#' environmental DNA by Schmidt et al. (2013), fitted by maximum likelihood. It assumes a
#' site's state does not change between samples, that samples are independent given the
#' site's state and replicates independent given the sample's, and that nothing is detected
#' where the species or its DNA is absent: a positive from contamination is outside the model.
#' The fit comes back with the checks that say whether it can be read; see **Diagnostics**.
#'
#' A "sample" is whatever was repeated at the site and a "replicate" whatever was repeated
#' within it. Two ways of looking at the same sample, such as a water sample and a seine haul,
#' are two replicates with a covariate that says which is which (`p = ~ method`).
#'
#' # Diagnostics
#'
#' `fit$diagnostics` has one row per check. `pass` is `FALSE` where a check failed and `NA`
#' where it was not run. Nothing is dropped and nothing stops the fit: a failed check is part
#' of the result. A pass means the check did not flag the fit against its limit, not that the
#' estimates are sound.
#'
#' Four rows say whether the survey can inform the three estimates at all: sites with a
#' positive, sites with two or more samples (`sites_resampled`), samples with two or more
#' replicates (`samples_replicated`), and replicates that were not positive. With one sample
#' a site, `psi` and `theta` cannot be told apart: only their product is estimated. With one
#' replicate a sample, `theta` and `p` cannot.
#'
#' An estimate the boundary check flags at 0 or 1 is returned with no standard error and no
#' interval: see [pk_diag_boundary()].
#'
#' # Covariates
#'
#' Each formula is read against the data the fit keeps: the sites with a sample for `psi`,
#' the samples with a replicate that was run for `theta`, the replicates that were run for
#' `p`. A value where there is no data changes nothing, whatever it is, missing included.
#' A function of a covariate, such as `scale()` or `poly()`, is worked out from those data
#' alone, and [predict()][pk_fit] carries it to new values.
#'
#' An offset and a random-effect term (`(1 | g)`) are refused.
#'
#' # Starting values
#'
#' The model is fitted twice, once from a start of zero for every coefficient and once from
#' values taken from the data (the share of sites with a positive, of their samples with one,
#' and of those samples' replicates that were positive). The fit from zero is kept unless the
#' other has a log-likelihood more than 0.001 higher. `fit$convergence$start` says which
#' start the kept fit came from.
#'
#' @param y A sites x samples x replicates array: 1 for a positive, 0 for none, `NA` for a
#'   replicate not run. A sample with no replicate run was not taken.
#' @param psi,theta,p One-sided formulas for occupancy, for a sample holding the species'
#'   DNA, and for a replicate showing it. Default `~ 1`, one value each. `psi` may use columns
#'   of `site`; `theta` columns of `site` and members of `sample`; `p` those and members of
#'   `replicate`.
#' @param site A data frame of site covariates, one row per row of `y`, in the same order.
#'   Columns the formulas do not use are ignored.
#' @param sample A named list of sample covariates, each a sites x samples matrix. A value
#'   may be missing only where the sample was not taken. Members the formulas do not use are
#'   ignored.
#' @param replicate A named list of replicate covariates, each a sites x samples x
#'   replicates array shaped like `y`. A value may be missing only where the replicate was not
#'   run. Members the formula for `p` does not use are ignored.
#' @param level The level of the intervals. Default 0.95.
#' @param nsim Number of simulated surveys for the goodness-of-fit check. Default 199. 0 skips
#'   the check, and the diagnostics say it was not run.
#'
#' @return A fit of class `pk_fit` (see [pk_fit]). `fit$estimates` has a row for `psi`, for
#'   `theta` and for `p` on the probability scale, each at the mean of its covariates;
#'   `fit$coefficients` has the logit-scale coefficients; `fit$diagnostics` has the checks. A
#'   site with no sample at all is left out, with a warning.
#'
#' @references
#' Nichols, J. D., Bailey, L. L., O'Connell, A. F., Talancy, N. W., Campbell Grant, E. H.,
#' Gilbert, A. T., Annand, E. M., Husband, T. P. and Hines, J. E. (2008). Multi-scale occupancy
#' estimation and modelling using multiple detection methods. *Journal of Applied Ecology* 45,
#' 1321-1329. \doi{10.1111/j.1365-2664.2008.01509.x}
#'
#' Schmidt, B. R., Kery, M., Ursenbacher, S., Hyman, O. J. and Collins, J. P. (2013). Site
#' occupancy models in the analysis of environmental DNA presence/absence surveys: a case
#' study of an emerging amphibian pathogen. *Methods in Ecology and Evolution* 4, 646-653.
#' \doi{10.1111/2041-210X.12052}
#'
#' @seealso [pk_sim_multiscale()] to draw a survey from known values; [pk_fit] for the object
#'   returned.
#' @export
#' @examples
#' # 60 sites, 5 water samples each, 3 PCR replicates a sample
#' set.seed(1)
#' y <- pk_sim_multiscale(n_site = 60, n_sample = 5, n_replicate = 3, psi = 0.5, theta = 0.6, p = 0.7)
#' mean(apply(y, 1, sum) > 0) # the share of sites with a positive understates occupancy
#'
#' fit <- pk_fit_multiscale(y, nsim = 0)
#' fit$estimates
#'
#' # DNA that is likelier in a sample the more water was filtered
#' litres <- matrix(runif(300, 0.5, 2), 60, 5)
#' y <- pk_sim_multiscale(60, 5, 3, psi = 0.5, theta = plogis(-1 + 1.2 * litres), p = 0.7)
#' fit <- pk_fit_multiscale(y, theta = ~litres, sample = list(litres = litres), nsim = 0)
#' predict(fit, data.frame(litres = c(0.5, 2)), parameter = "theta")
#'
#' # two methods on each sample: a replicate covariate says which
#' method <- array(rep(c("pcr", "seine"), each = 300), c(60, 5, 2))
#' y <- pk_sim_multiscale(60, 5, 2, psi = 0.5, theta = 0.6, p = c(0.8, 0.3))
#' fit <- pk_fit_multiscale(y, p = ~method, replicate = list(method = method), nsim = 0)
#' predict(fit, data.frame(method = c("pcr", "seine")), parameter = "p")
pk_fit_multiscale <- function(y, psi = ~1, theta = ~1, p = ~1, site = NULL, sample = NULL, replicate = NULL,
                              level = 0.95, nsim = 199) {
  chk::chk_number(level)
  chk::chk_range(level, c(0, 1), inclusive = FALSE)
  chk::chk_whole_number(nsim)
  chk::chk_gte(nsim)
  d <- multiscale_data(y, psi, theta, p, site, sample, replicate)
  core <- multiscale_core(d, d$y, level)
  taken <- multiscale_layout(d$y)$taken
  fit <- new_pk_fit(
    model = "multiscale",
    backend = c(package = "peek", version = as.character(utils::packageVersion("peek"))),
    estimates = core$estimates, coefficients = core$coefficients, vcov = core$vcov,
    loglik = core$loglik, aic = core$aic,
    n = c(sites = nrow(d$y), samples = sum(taken), replicates = sum(!is.na(d$y)),
          detections = sum(d$y, na.rm = TRUE)),
    level = level, convergence = core$convergence,
    designs = list(psi = d$psi, theta = d$theta, p = d$p), fitted = core$fitted,
    data = list(y = d$y, site = d$site, sample = d$sample, replicate = d$replicate, rows = d$rows)
  )
  fit_checked(fit, nsim)
}

# Two things a formula can ask for that a design matrix cannot hold. Each would otherwise fit,
# as a different model from the one written.
check_terms <- function(formula, name) {
  if (!is.null(attr(stats::terms(formula), "offset"))) {
    chk::abort_chk("The formula for `", name, "` has an offset, which is not supported.")
  }
  if (any(c("|", "||") %in% all.names(formula))) {
    chk::abort_chk(
      "The formula for `", name, "` has a `|`. Random effects are not fitted; for a logical \"or\", ",
      "make the covariate before the fit."
    )
  }
  invisible(formula)
}

# The design of one part of the model, built from the rows of `data` that hold data and set
# into a matrix with a row for every unit: zero where there is none, so those rows weigh
# nothing. `x_mean` is the mean over the rows with data. A factor level that occurs only where
# there is no data is dropped before the design is built, so it costs the fit nothing.
design_kept <- function(formula, data, rows, name) {
  kept <- data[rows, , drop = FALSE]
  kept[] <- lapply(kept, function(v) if (is.factor(v)) droplevels(v) else v)
  rownames(kept) <- NULL
  design <- design_build(formula, kept)
  if (!ncol(design$x)) chk::abort_chk("The formula for `", name, "` has no term to estimate.")
  if (!all(is.finite(design$x))) {
    chk::abort_chk("The formula for `", name, "` gives a value that is not finite where there is data.")
  }
  design$x_mean <- colMeans(design$x)
  x_all <- matrix(0, length(rows), ncol(design$x), dimnames = list(NULL, colnames(design$x)))
  x_all[rows, ] <- design$x
  design$x <- x_all
  design
}

# Check the survey and its covariates, and build the three design matrices. Everything a fit
# or a refit on simulated data needs comes back in one list.
#
# One design for each part of the model, built here and nowhere else, from the data the fit
# keeps: the sites with a sample for psi, the samples with a replicate run for theta, the
# replicates run for p. A value where there is no data cannot change the fit or become a
# factor level with nothing to estimate it. Rows are in the order of `as.vector()`: sites
# vary fastest, then samples, then replicates.
multiscale_data <- function(y, psi, theta, p, site, sample, replicate) {
  if (!is.array(y) || length(dim(y)) != 3L) {
    chk::abort_chk("`y` must be a sites x samples x replicates array.")
  }
  if (!is.numeric(y) && !all(is.na(y))) chk::abort_chk("`y` must hold only 0, 1 and NA.")
  if (!all(y %in% c(0, 1, NA))) chk::abort_chk("`y` must hold only 0, 1 and NA.")
  formulas <- list(psi = psi, theta = theta, p = p)
  for (k in names(formulas)) {
    check_formula(formulas[[k]], k)
    check_terms(formulas[[k]], k)
  }
  attr(y, "truth") <- NULL
  storage.mode(y) <- "integer"
  dims <- dim(y)
  shape <- paste(dims, collapse = " x ")

  if (!is.null(site)) {
    if (!is.data.frame(site)) chk::abort_chk("`site` must be a data frame with one row per site.")
    site <- as.data.frame(site)
    if (nrow(site) != dims[1]) {
      chk::abort_chk("`site` must have one row per site (", dims[1], "), not ", nrow(site), ".")
    }
  }
  is_named_list <- function(x) is.list(x) && !is.data.frame(x) && !is.null(names(x)) && all(nzchar(names(x)))
  if (!is.null(sample)) {
    if (!is_named_list(sample)) chk::abort_chk("`sample` must be a named list of sites x samples matrices.")
    for (k in names(sample)) {
      if (!is.matrix(sample[[k]]) || !identical(dim(sample[[k]]), dims[1:2])) {
        chk::abort_chk("Sample covariate `", k, "` must be a ", dims[1], " x ", dims[2], " matrix.")
      }
    }
  }
  if (!is.null(replicate)) {
    if (!is_named_list(replicate)) {
      chk::abort_chk("`replicate` must be a named list of sites x samples x replicates arrays.")
    }
    for (k in names(replicate)) {
      if (!is.array(replicate[[k]]) || !identical(dim(replicate[[k]]), dims)) {
        chk::abort_chk("Replicate covariate `", k, "` must be a ", shape, " array, shaped like `y`.")
      }
    }
  }
  every <- c(names(site), names(sample), names(replicate))
  if (anyDuplicated(every)) {
    chk::abort_chk(
      "A covariate cannot be in more than one of `site`, `sample` and `replicate`: ",
      paste(unique(every[duplicated(every)]), collapse = ", "), "."
    )
  }

  vars <- lapply(formulas, all.vars)
  if (length(bad <- intersect(vars$psi, c(names(sample), names(replicate))))) {
    chk::abort_chk("`psi` cannot use a sample or replicate covariate: ", paste(bad, collapse = ", "), ".")
  }
  if (length(absent <- setdiff(vars$psi, names(site)))) {
    chk::abort_chk("`psi` uses ", paste(absent, collapse = ", "), ", which is not a column of `site`.")
  }
  if (length(bad <- intersect(vars$theta, names(replicate)))) {
    chk::abort_chk("`theta` cannot use a replicate covariate: ", paste(bad, collapse = ", "), ".")
  }
  if (length(absent <- setdiff(vars$theta, c(names(site), names(sample))))) {
    chk::abort_chk("`theta` uses ", paste(absent, collapse = ", "), ", which is in neither `site` nor `sample`.")
  }
  if (length(absent <- setdiff(vars$p, every))) {
    chk::abort_chk(
      "`p` uses ", paste(absent, collapse = ", "), ", which is in none of `site`, `sample` and `replicate`."
    )
  }

  layout <- multiscale_layout(y)
  if (!any(layout$run)) chk::abort_chk("`y` has no replicate that was run: every cell is NA.")
  sample_used <- intersect(union(vars$theta, vars$p), names(sample))
  for (k in sample_used) {
    if (anyNA(sample[[k]][layout$taken])) {
      chk::abort_chk("Sample covariate `", k, "` is missing where a sample was taken.")
    }
  }
  replicate_used <- intersect(vars$p, names(replicate))
  for (k in replicate_used) {
    if (anyNA(replicate[[k]][layout$run])) {
      chk::abort_chk("Replicate covariate `", k, "` is missing where a replicate was run.")
    }
  }

  # A site with no sample has no data; leave it out, and say so.
  sampled <- rowSums(layout$taken) > 0
  # the rows of `y` as it was passed that the fit keeps, so a result can say which site it is
  rows <- which(sampled)
  if (!all(sampled)) {
    gone <- sum(!sampled)
    warning(gone, " site", if (gone > 1) "s", " with no sample left out of the fit.", call. = FALSE)
    y <- y[sampled, , , drop = FALSE]
    if (!is.null(site)) site <- site[sampled, , drop = FALSE]
    sample <- lapply(sample, function(m) m[sampled, , drop = FALSE])
    replicate <- lapply(replicate, function(a) a[sampled, , , drop = FALSE])
    layout <- multiscale_layout(y)
    dims <- dim(y)
  }
  site_used <- intersect(unlist(vars, use.names = FALSE), names(site))
  # after the sites with no sample are gone: a value missing there is no concern of the fit's
  if (length(site_used) && anyNA(site[site_used])) {
    chk::abort_chk("`site` has a missing value in a covariate the model uses, at a site that was sampled.")
  }
  site <- if (length(site_used)) site[site_used] else NULL
  sample <- if (length(sample_used)) sample[sample_used] else NULL
  replicate <- if (length(replicate_used)) replicate[replicate_used] else NULL
  if (!is.null(site)) rownames(site) <- NULL

  # One row per unit of each level, holding only the covariates that level's formula uses, so
  # no covariate name can be shadowed by a column of peek's own.
  n_site <- dims[1]
  frame <- function(n, used, index) {
    out <- data.frame(row.names = seq_len(n))
    for (k in intersect(used, names(site))) out[[k]] <- site[[k]][index$site]
    for (k in intersect(used, names(sample))) out[[k]] <- as.vector(sample[[k]])[index$sample]
    for (k in intersect(used, names(replicate))) out[[k]] <- as.vector(replicate[[k]])
    out
  }
  n_cell <- n_site * dims[2]
  d_psi <- design_kept(
    psi, frame(n_site, vars$psi, list(site = seq_len(n_site))), rep(TRUE, n_site), "psi"
  )
  d_theta <- design_kept(
    theta, frame(n_cell, vars$theta, list(site = rep(seq_len(n_site), dims[2]), sample = seq_len(n_cell))),
    as.vector(layout$taken), "theta"
  )
  d_p <- design_kept(
    p, frame(n_cell * dims[3], vars$p, list(
      site = rep(seq_len(n_site), dims[2] * dims[3]), sample = rep(seq_len(n_cell), dims[3])
    )),
    as.vector(layout$run), "p"
  )
  n_coef <- c(psi = ncol(d_psi$x), theta = ncol(d_theta$x), p = ncol(d_p$x))
  index <- split(seq_len(sum(n_coef)), rep(factor(names(n_coef), names(n_coef)), n_coef))
  list(
    y = y, site = site, sample = sample, replicate = replicate, psi = d_psi, theta = d_theta, p = d_p,
    index = index, rows = rows
  )
}

# What a survey's cells say, worked out once: which replicates were run and which were
# positive, which samples were taken (a replicate was run) and which had a positive, and
# which sites had one.
multiscale_layout <- function(y) {
  run <- !is.na(y)
  hit <- run & y %in% 1L
  dim(hit) <- dim(y)
  list(
    run = run, hit = hit, taken = rowSums(run, dims = 2) > 0, positive = rowSums(hit, dims = 2) > 0,
    detected = rowSums(hit) > 0
  )
}

# log(exp(a) + exp(b)), without leaving the log scale
log_add <- function(a, b) pmax(a, b) + log1p(exp(-abs(a - b)))

# The likelihood at `par`, site by site, and the two probabilities its gradient is made of.
# With z the site's state and a the sample's, summed out:
#   a sample with a positive:  theta * prod(p^y (1 - p)^(1 - y))
#   a sample with none:        theta * prod(1 - p) + (1 - theta)
#   a site with a positive:    psi * prod over its samples
#   a site with none:          psi * prod over its samples + (1 - psi)
# over the replicates run and the samples taken. A sample holds or lacks the DNA apart from
# the site's other samples, so the sum over every pattern of samples is this product, and
# needs no enumeration. Everything is kept on the log scale.
#   d: the designs and `index`, from `multiscale_data()`; layout: `multiscale_layout(y)`
multiscale_terms <- function(par, d, layout) {
  dims <- dim(layout$run)
  eta_psi <- drop(d$psi$x %*% par[d$index$psi])
  eta_theta <- drop(d$theta$x %*% par[d$index$theta])
  eta_p <- drop(d$p$x %*% par[d$index$p])
  cell <- ifelse(
    layout$hit, stats::plogis(eta_p, log.p = TRUE), stats::plogis(eta_p, lower.tail = FALSE, log.p = TRUE)
  )
  cell[!layout$run] <- 0
  dim(cell) <- dims
  # log of: the sample holds the DNA, and its replicates showed what they showed
  with_dna <- matrix(stats::plogis(eta_theta, log.p = TRUE), dims[1], dims[2]) + rowSums(cell, dims = 2)
  without <- matrix(stats::plogis(eta_theta, lower.tail = FALSE, log.p = TRUE), dims[1], dims[2])
  log_sample <- ifelse(layout$positive, with_dna, log_add(with_dna, without))
  log_sample[!layout$taken] <- 0
  # log of: the site holds the species, and its samples showed what they showed
  held <- stats::plogis(eta_psi, log.p = TRUE) + rowSums(log_sample)
  log_site <- ifelse(
    layout$detected, held, log_add(held, stats::plogis(eta_psi, lower.tail = FALSE, log.p = TRUE))
  )
  list(
    loglik = sum(log_site), eta = list(psi = eta_psi, theta = eta_theta, p = eta_p),
    # the probability that the site holds the species, given its data
    site = exp(held - log_site),
    # the probability that the sample holds the DNA, given its replicates and a site that holds the species
    sample = exp(with_dna - log_sample)
  )
}

multiscale_nll <- function(par, d, layout) {
  -multiscale_terms(par, d, layout)$loglik
}

# The gradient of the negative log-likelihood. On the logit of each probability the
# log-likelihood's slope is what the data say less what the model expects: for psi the
# probability that the site holds the species given its data, less psi; for theta the same
# for the sample, weighted by the site's; for p the replicate's result less p, weighted by
# both. Rows of a design with no data are zero, so they add nothing.
multiscale_gradient <- function(par, d, layout) {
  t <- multiscale_terms(par, d, layout)
  dims <- dim(layout$run)
  g_psi <- t$site - stats::plogis(t$eta$psi)
  g_theta <- t$site * (t$sample - matrix(stats::plogis(t$eta$theta), dims[1], dims[2]))
  g_p <- rep(as.vector(t$site * t$sample), dims[3]) * (as.vector(layout$hit) - stats::plogis(t$eta$p))
  -c(crossprod(d$psi$x, g_psi), crossprod(d$theta$x, as.vector(g_theta)), crossprod(d$p$x, g_p))
}

# A crude estimate from the data, for the second start: the share of sites with a positive,
# the share of their samples with one, and the share of those samples' replicates that were
# positive, each on its intercept. A part with no intercept starts at zero.
multiscale_start <- function(d, layout) {
  clamp <- function(x) min(max(x, 0.02), 0.98)
  from_data <- rep(0, length(unlist(d$index)))
  set <- function(parameter, value) {
    i <- match("(Intercept)", colnames(d[[parameter]]$x))
    if (!is.na(i) && is.finite(value)) from_data[d$index[[parameter]][i]] <<- stats::qlogis(clamp(value))
  }
  at_detected <- layout$taken & layout$detected
  in_positive <- layout$run & as.vector(layout$positive)
  set("psi", mean(layout$detected))
  set("theta", sum(layout$positive) / sum(at_detected))
  set("p", sum(layout$hit) / sum(in_positive))
  from_data
}

# Fit `y` and return the parts of a fit. `y` is passed apart from the checked data so the
# goodness-of-fit check can refit simulated surveys on the same designs.
multiscale_core <- function(d, y, level) {
  layout <- multiscale_layout(y)
  # Two starting points, as for occupancy: every coefficient at zero, and a crude estimate
  # from the data. The first is kept unless the second is better by more than `margin`.
  starts <- list(default = rep(0, length(unlist(d$index))), data = multiscale_start(d, layout))
  messages <- list(default = character(), data = character())
  fit_from <- function(start) {
    tryCatch(
      withCallingHandlers(
        stats::optim(
          starts[[start]], multiscale_nll, multiscale_gradient, d = d, layout = layout, method = "BFGS",
          hessian = TRUE, control = list(maxit = 1000, reltol = 1e-12)
        ),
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
    chk::abort_chk("The model could not be fitted: ", paste(unique(unlist(messages)), collapse = "; "))
  }
  margin <- 1e-3
  nll <- vapply(fits, function(f) f$value, numeric(1))
  start <- names(fits)[1]
  if (length(fits) == 2 && nll[["data"]] < nll[["default"]] - margin) start <- "data"
  m <- fits[[start]]
  parameters <- names(d$index)
  key <- unlist(lapply(parameters, function(k) paste0(k, ":", colnames(d[[k]]$x))))
  v <- tryCatch(solve((m$hessian + t(m$hessian)) / 2), error = function(e) NULL)
  if (!is.null(v) && !all(is.finite(v))) v <- NULL
  if (!is.null(v)) dimnames(v) <- list(key, key)
  se <- if (is.null(v)) rep(NA_real_, length(key)) else suppressWarnings(sqrt(diag(v)))

  coefficients <- cbind(
    data.frame(
      parameter = rep(parameters, lengths(d$index)),
      term = unlist(lapply(parameters, function(k) colnames(d[[k]]$x)))
    ),
    wald_link(m$par, unname(se), level)
  )
  at_mean <- function(k) {
    x <- matrix(d[[k]]$x_mean, nrow = 1)
    i <- d$index[[k]]
    wald_logit(drop(x %*% m$par[i]), se_linear(x, if (is.null(v)) NULL else v[i, i, drop = FALSE]), level)
  }
  estimates <- cbind(data.frame(parameter = parameters), do.call(rbind, lapply(parameters, at_mean)))
  eta <- multiscale_terms(m$par, d, layout)$eta
  dims <- dim(y)
  theta_fitted <- matrix(stats::plogis(eta$theta), dims[1], dims[2])
  theta_fitted[!layout$taken] <- NA_real_
  p_fitted <- array(stats::plogis(eta$p), dims)
  p_fitted[!layout$run] <- NA_real_
  list(
    estimates = estimates, coefficients = coefficients, vcov = v, loglik = -m$value,
    aic = 2 * m$value + 2 * length(key),
    convergence = list(
      code = m$convergence, message = m$message, hessian = m$hessian, warnings = messages[[start]], start = start
    ),
    fitted = list(psi = unname(stats::plogis(eta$psi)), theta = theta_fitted, p = p_fitted)
  )
}

#' @export
diag_sample.pk_multiscale <- function(fit) {
  layout <- multiscale_layout(fit$data$y)
  detected <- sum(layout$detected)
  resampled <- sum(rowSums(layout$taken) >= 2)
  replicated <- sum(rowSums(layout$run, dims = 2) >= 2)
  missed <- sum(layout$run & !layout$hit)
  rbind(
    diagnostics_row("sites_with_detection", detected, 1, detected >= 1),
    diagnostics_row("sites_resampled", resampled, 1, resampled >= 1),
    diagnostics_row("samples_replicated", replicated, 1, replicated >= 1),
    diagnostics_row("replicates_without_detection", missed, 1, missed >= 1)
  )
}
