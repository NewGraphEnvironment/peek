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
#' The goodness-of-fit check takes the replicates that were not run as fixed before the survey
#' began. Where no sample had a replicate run after its first positive, and some sample had one
#' left, as when a laboratory stops at a positive, its row says it was not run: see
#' [pk_diag_gof()]. The estimates do not need that assumption. The likelihood is of the
#' replicates that were run, and stopping on what earlier replicates showed does not change it.
#' Only that pattern is read: replicates run in batches, with the next batch run only where the
#' first showed nothing, keep a check that runs, and it can fail a survey the model fits.
#'
#' # Was it here?
#'
#' The fit sums out two things nobody saw: whether each site holds the species, and whether
#' each sample holds its DNA. `fit$states` gives each back, given what the survey showed.
#'
#' `fit$states$site` has one row per site, with `detected` and the probability (`estimate`)
#' that the site holds the species. At a site with a positive that is 1. At a site with none
#' it is lower than `psi`, and lower still with each empty sample. `site` is the row of `y`,
#' so a site with no sample, which is left out, is a gap in it.
#'
#' `fit$states$sample` has one row per sample taken, by `site` and `sample` (the row and
#' column of `y`), with `detected` and the probability that the sample held the DNA. In a
#' sample with a positive that is 1. In an empty sample at a site with a positive elsewhere it
#' is
#'
#' `theta * prod(1 - p) / (theta * prod(1 - p) + 1 - theta)`
#'
#' over the replicates run, from the fitted `theta` and `p`: lower than `theta`, and lower
#' still with each empty replicate. In an empty sample at a site with no positive it is that
#' times the probability that the site holds the species at all.
#'
#' Each interval is a Wald interval on the logit scale, from the uncertainty in every
#' coefficient. At a boundary the tables follow the estimates. A state that is estimated has
#' no standard error or interval where the `boundary` row of a parameter it is computed from
#' fails in `fit$diagnostics`, where its probability or a fitted value it is computed from is
#' itself stuck at 0 or 1 (see [pk_diag_boundary()]), or where the fit has no covariance to
#' take one from. An empty sample at a site with a positive is computed from `theta` and `p`
#' alone, so it keeps its interval when only occupancy is at a boundary. A site or a sample
#' with a positive always keeps its 1.
#'
#' # Covariates
#'
#' Each formula is read against the data the fit keeps: the sites with a sample for `psi`,
#' the samples with a replicate that was run for `theta`, the replicates that were run for
#' `p`. A value where there is no data changes nothing, whatever it is, missing included.
#' A function of a covariate, such as `scale()` or `poly()`, is worked out from those data
#' alone, and [predict()][pk_fit] carries it to new values.
#'
#' Wherever a formula gives two or more columns, an intercept included, the search is made
#' on columns built from them that are on one scale and do not move together, and the
#' coefficients and their intervals are then given for the formula as written. So with an
#' intercept in the formula the units of a covariate do not change the fit, and
#' `~ x + I(x^2)` with `x` far from zero is the fit `~ poly(x, 2)` gives:
#' [predict()][pk_fit] says the same from either. Its coefficients are still those of `x` and
#' of its square, which move together: each has a wide interval and none can be read alone.
#' Where a coefficient is what is wanted, centre the covariate before squaring it, or write
#' `poly(x, 2)`.
#'
#' Three formulas are searched as written. One with a single column and no intercept, such
#' as `~ 0 + x`: there the units of `x` do matter, so keep its values near 1. One whose terms
#' repeat one another, such as a covariate entered twice: no search can tell them apart, and
#' the fit fails its `hessian` check. And one with a covariate whose spread is a tiny share of
#' its distance from zero, beside its square: the two are then the same column to within R's
#' tolerance, and the fit fails the same check. Centre such a covariate.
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
#'   `fit$coefficients` has the logit-scale coefficients; `fit$diagnostics` has the checks;
#'   `fit$states$site` and `fit$states$sample` have, for each site and each sample taken, the
#'   probability that it holds the species or its DNA. A site with no sample at all is left
#'   out, with a warning.
#'
#' @references
#' Nichols, J. D., Bailey, L. L., O'Connell, A. F., Jr., Talancy, N. W., Campbell Grant, E. H.,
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
#' # 80 sites, 3 water samples each, 3 PCR replicates a sample; the species is at half the sites
#' set.seed(5)
#' y <- pk_sim_multiscale(n_site = 80, n_sample = 3, n_replicate = 3, psi = 0.5, theta = 0.5, p = 0.6)
#' mean(apply(y, 1, sum) > 0) # the share of sites with a positive: fewer than hold the species
#'
#' fit <- pk_fit_multiscale(y, nsim = 0)
#' fit$estimates
#'
#' # was it here? Sites with no positive, and the samples of the first site with one
#' head(fit$states$site[!fit$states$site$detected, ], 3)
#' found <- fit$states$site$site[fit$states$site$detected][1]
#' fit$states$sample[fit$states$sample$site == found, ]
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
    data = list(y = d$y, site = d$site, sample = d$sample, replicate = d$replicate, rows = d$rows),
    states = multiscale_states(d, core, level)
  )
  fit_checked(fit, nsim)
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
  rows <- unname(which(sampled))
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
  designs <- list(psi = d_psi, theta = d_theta, p = d_p)
  c(list(y = y, site = site, sample = sample, replicate = replicate), designs,
    list(index = multiscale_index(designs), rows = rows))
}

# Where each part's coefficients sit in the one vector the optimiser moves: psi's, then
# theta's, then p's.
multiscale_index <- function(designs) {
  n_coef <- vapply(designs, function(d) ncol(d$x), integer(1))
  split(seq_len(sum(n_coef)), rep(factor(names(n_coef), names(n_coef)), n_coef))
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
  # (a sample not taken has no replicate, so it adds theta + 1 - theta: nothing)
  log_sample <- ifelse(layout$positive, with_dna, log_add(with_dna, without))
  # log of: the site holds the species, and its samples showed what they showed
  held <- stats::plogis(eta_psi, log.p = TRUE) + rowSums(log_sample)
  log_site <- ifelse(
    layout$detected, held, log_add(held, stats::plogis(eta_psi, lower.tail = FALSE, log.p = TRUE))
  )
  list(
    loglik = sum(log_site), eta = list(psi = eta_psi, theta = eta_theta, p = eta_p),
    # the probability that the site holds the species, given its data, and its log
    site = exp(held - log_site), log_site = held - log_site,
    # the probability that the sample holds the DNA, given its replicates and a site that holds
    # the species, and its log
    sample = exp(with_dna - log_sample), log_sample = with_dna - log_sample,
    # the logit of each where nothing was positive: what is added to the logit of psi by a
    # site's empty samples, and to the logit of theta by a sample's empty replicates
    logit_site = eta_psi + rowSums(log_sample), logit_sample = with_dna - without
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

# The form of a design the search is made on (peek#40). Columns that move together, as a
# covariate far from zero and its square do, leave a search short of the top and its Hessian
# too ill-conditioned for a standard error, though the model is the same whatever basis its
# columns are written in. So a design of two or more columns is searched on Q * sqrt(n) of its
# QR decomposition over the `rows` with data, n of them: columns that are orthogonal, each
# with a mean square of 1. `r` is what is left of the decomposition, with the design as
# written equal to the form times `r`: a coefficient vector b of the form is solve(r, b) of
# the design as written.
#
# The scale is chosen for the Hessian check, whose limit is one number: on this form an
# intercept is the column of ones it was (the first row of `r` starts with 1, and its diagonal
# is positive), so a Hessian's eigenvalues are on the scale they have for a fit with no
# covariate, and the start taken from the data, a value on each intercept and zero elsewhere,
# is the same point on the form as on the design.
#
# A design of one column is searched as it is, so a fit with no covariate is the fit it was,
# to the last bit. So is a design whose columns are linearly dependent: it has no such form,
# and the fit fails the checks it failed before. `r` is then NULL.
design_search <- function(x, rows) {
  as_is <- list(x = x, r = NULL)
  if (ncol(x) < 2L) return(as_is)
  q <- qr(x[rows, , drop = FALSE])
  if (q$rank < ncol(x)) return(as_is)
  n <- sum(rows)
  r <- qr.R(q) / sqrt(n)
  flip <- ifelse(diag(r) < 0, -1, 1)
  form <- x
  form[rows, ] <- t(t(qr.Q(q)) * flip) * sqrt(n)
  list(x = form, r = unname(r * flip))
}

# Which of the two searches is kept: the one from zero, unless the one from the data ended
# with a log-likelihood more than `margin` higher. `nll` is each search's negative
# log-likelihood, named for its start, the one from zero first; a search that raised an error
# is not in it.
multiscale_keep <- function(nll, margin = 1e-3) {
  if (length(nll) == 2 && nll[["data"]] < nll[["default"]] - margin) "data" else names(nll)[1]
}

# Fit `y` and return the parts of a fit. `y` is passed apart from the checked data so the
# goodness-of-fit check can refit simulated surveys on the same designs.
multiscale_core <- function(d, y, level) {
  layout <- multiscale_layout(y)
  parameters <- names(d$index)
  # each design as it is searched (`design_search()`), and `back`, which takes the searched
  # coefficients to those of the designs as written
  rows <- list(psi = rep(TRUE, nrow(d$psi$x)), theta = as.vector(layout$taken), p = as.vector(layout$run))
  searched <- d
  back <- diag(length(unlist(d$index)))
  for (k in parameters) {
    form <- design_search(d[[k]]$x, rows[[k]])
    if (is.null(form$r)) next
    searched[[k]]$x <- form$x
    back[d$index[[k]], d$index[[k]]] <- backsolve(form$r, diag(ncol(form$r)))
  }
  # Two starting points, as for occupancy: every coefficient at zero, and a crude estimate
  # from the data. The first is kept unless the second is better by more than a margin
  # (`multiscale_keep()`).
  starts <- list(default = rep(0, length(unlist(d$index))), data = multiscale_start(d, layout))
  messages <- list(default = character(), data = character())
  fit_from <- function(start) {
    tryCatch(
      withCallingHandlers(
        stats::optim(
          starts[[start]], multiscale_nll, multiscale_gradient, d = searched, layout = layout, method = "BFGS",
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
  start <- multiscale_keep(vapply(fits, function(f) f$value, numeric(1)))
  m <- fits[[start]]
  key <- unlist(lapply(parameters, function(k) paste0(k, ":", colnames(d[[k]]$x))))
  # The coefficients of the designs as written, and their covariance: the search's, carried
  # back by a linear map, so both are exact. The Hessian stays the search's
  # (`convergence$hessian`): that is the scale its check reads.
  par <- drop(back %*% m$par)
  v <- tryCatch(solve((m$hessian + t(m$hessian)) / 2), error = function(e) NULL)
  if (!is.null(v)) v <- back %*% v %*% t(back)
  if (!is.null(v) && !all(is.finite(v))) v <- NULL
  if (!is.null(v)) dimnames(v) <- list(key, key)
  se <- if (is.null(v)) rep(NA_real_, length(key)) else suppressWarnings(sqrt(diag(v)))

  coefficients <- cbind(
    data.frame(
      parameter = rep(parameters, lengths(d$index)),
      term = unlist(lapply(parameters, function(k) colnames(d[[k]]$x)))
    ),
    wald_link(par, unname(se), level)
  )
  at_mean <- function(k) {
    x <- matrix(d[[k]]$x_mean, nrow = 1)
    i <- d$index[[k]]
    wald_logit(drop(x %*% par[i]), se_linear(x, if (is.null(v)) NULL else v[i, i, drop = FALSE]), level)
  }
  estimates <- cbind(data.frame(parameter = parameters), do.call(rbind, lapply(parameters, at_mean)))
  eta <- multiscale_terms(par, d, layout)$eta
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

# The two states the likelihood sums out, given back for each unit (peek#20's place for them):
# the probability that each fitted site holds the species, and that each sample taken holds
# its DNA, given what the survey showed.
#
# A site with a positive holds the species and a sample with one holds the DNA, since nothing
# is detected where either is absent: those states are known, not estimated. For the rest,
# with q the probability that a sample's replicates are all empty when it holds the DNA,
# prod(1 - p) over the replicates run:
#   v, a sample with no positive, at a site known to hold the species:
#        theta * q / (theta * q + 1 - theta), whose logit is logit(theta) + sum(log(1 - p))
#   w, a site with no positive:
#        psi * F / (psi * F + 1 - psi), F the product over its samples of theta * q + 1 - theta,
#        whose logit is logit(psi) + sum(log(theta * q + 1 - theta))
#   a sample at a site with no positive: w * v
# Each interval is a Wald interval on the state's own logit, like every other interval of a
# fit. The gradients, in the coefficients of each part: of logit(v), theta's row of its
# design, and minus p times each replicate's row; of logit(w), psi's row, v - theta times each
# sample's row, and minus v * p times each replicate's row; of logit(w * v), those two weighed
# by 1 - w and 1 - v, over 1 - w * v.
#
# Returned as the list of a fit's states. Each table carries what `fit_checked()` needs to
# hold it to the boundary rule, and loses it there: its own logit, and every fitted value it
# was computed from, with the row it belongs to. A sample at a site with a positive is
# computed from its own theta and its replicates' p, and from no part of occupancy; one at a
# site with none, from everything the site's state is.
multiscale_states <- function(d, core, level) {
  layout <- multiscale_layout(d$y)
  dims <- dim(d$y)
  n_site <- dims[1]
  n_cell <- n_site * dims[2]
  par <- core$coefficients$estimate
  terms <- multiscale_terms(par, d, layout)
  # the site of each sample, and the sample of each replicate, in the designs' row order
  site_of <- rep(seq_len(n_site), dims[2])
  sample_of <- rep(seq_len(n_cell), dims[3])
  theta <- stats::plogis(terms$eta$theta)
  p <- stats::plogis(terms$eta$p)
  w <- terms$site
  v <- as.vector(terms$sample)
  # a part's gradient set into the columns of its coefficients
  block <- function(x, parameter) {
    out <- matrix(0, nrow(x), length(par))
    out[, d$index[[parameter]]] <- x
    out
  }
  # a row of a design with no data is all zero, so it adds nothing to these sums
  missed <- rowsum(d$p$x * p, sample_of)
  grad_v <- block(d$theta$x, "theta") - block(missed, "p")
  grad_w <- block(d$psi$x, "psi") + block(rowsum(d$theta$x * (v - theta), site_of), "theta") -
    block(rowsum(missed * v, site_of), "p")
  known <- data.frame(estimate = 1, se = 0, lower = 1, upper = 1)

  site <- wald_logit(terms$logit_site, se_linear(grad_w, core$vcov), level)
  link_site <- data.frame(eta = terms$logit_site, se = se_linear(grad_w, core$vcov))
  site[layout$detected, ] <- known
  rownames(site) <- NULL
  site <- cbind(data.frame(site = d$rows, detected = unname(layout$detected)), site)

  # the samples taken, by site and then by sample
  taken <- which(as.vector(layout$taken))
  taken <- taken[order(site_of[taken], taken)]
  at_detected <- layout$detected[site_of[taken]]
  u <- w[site_of[taken]] * v[taken]
  log_u <- terms$log_site[site_of[taken]] + as.vector(terms$log_sample)[taken]
  eta <- ifelse(at_detected, as.vector(terms$logit_sample)[taken], log_u - log1p(-exp(log_u)))
  grad <- grad_v[taken, , drop = FALSE]
  both <- !at_detected
  grad[both, ] <- ((1 - w[site_of[taken]]) * grad_w[site_of[taken], , drop = FALSE] + (1 - v[taken]) * grad)[both, ] /
    (1 - u[both])
  se_eta <- se_linear(grad, core$vcov)
  positive <- as.vector(layout$positive)[taken]
  sample <- wald_logit(eta, se_eta, level)
  sample[positive, ] <- known
  rownames(sample) <- NULL
  sample <- cbind(
    data.frame(site = d$rows[site_of[taken]], sample = (taken - 1L) %/% n_site + 1L, detected = positive), sample
  )

  # every fitted value, with its standard error, and the site and sample it belongs to
  part <- function(parameter, rows) {
    i <- d$index[[parameter]]
    x <- d[[parameter]]$x[rows, , drop = FALSE]
    v_part <- if (is.null(core$vcov)) NULL else core$vcov[i, i, drop = FALSE]
    data.frame(eta = drop(x %*% par[i]), se = se_linear(x, v_part))
  }
  run <- which(as.vector(layout$run))
  theta_rows <- which(as.vector(layout$taken))
  fitted <- rbind(
    cbind(site = seq_len(n_site), sample = NA_integer_, part("psi", seq_len(n_site))),
    cbind(site = site_of[theta_rows], sample = theta_rows, part("theta", theta_rows)),
    cbind(site = site_of[sample_of[run]], sample = sample_of[run], part("p", run))
  )
  inputs_site <- data.frame(row = fitted$site, eta = fitted$eta, se = fitted$se)
  # a sample's own theta and p; and, at a site with no positive, all that its site's state reads
  own <- !is.na(fitted$sample)
  by_site <- split(seq_len(nrow(fitted)), fitted$site)
  via_site <- by_site[site_of[taken][both]]
  inputs_sample <- rbind(
    data.frame(row = match(fitted$sample[own], taken), eta = fitted$eta[own], se = fitted$se[own]),
    data.frame(
      row = rep(which(both), lengths(via_site)), eta = fitted$eta[unlist(via_site, use.names = FALSE)],
      se = fitted$se[unlist(via_site, use.names = FALSE)]
    )
  )
  parameters <- names(d$index)
  reads <- ifelse(both, list(parameters), list(setdiff(parameters, "psi")))
  list(
    site = structure(site, link = link_site, known = unname(layout$detected), parameters = parameters,
                     inputs = inputs_site),
    sample = structure(sample, link = data.frame(eta = eta, se = se_eta), known = positive, parameters = reads,
                       inputs = inputs_sample)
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

# A chi-square over the samples taken: how many showed 0, 1, ... k positive replicates,
# against how many the fitted values expect. Samples are grouped by the number of replicates
# run, since a sample of three cannot show four. A sample holds the DNA with probability
# psi * theta, and then its positives follow each replicate's own p; a sample without it shows
# none. Replicates of one sample that are more alike than one p allows, as when the amount of
# DNA differs from sample to sample, put too many samples at both ends of the count.
#   y: sites x samples x replicates; psi: one per site; theta: sites x samples; p: shaped like
#   y (theta and p are ignored where there is no data)
multiscale_chisq <- function(y, psi, theta, p) {
  layout <- multiscale_layout(y)
  dims <- dim(y)
  n_cell <- dims[1] * dims[2]
  taken <- which(as.vector(layout$taken))
  run <- matrix(layout$run, n_cell, dims[3])[taken, , drop = FALSE]
  # a replicate not run is never positive, which leaves the count of the rest as it was
  each <- matrix(p, n_cell, dims[3])[taken, , drop = FALSE]
  each[!run] <- 0
  # the probability of each count of positives in a sample that holds the DNA
  count <- cbind(1, matrix(0, length(taken), dims[3]))
  for (j in seq_len(dims[3])) {
    count <- count * (1 - each[, j]) + cbind(0, count[, -ncol(count), drop = FALSE]) * each[, j]
  }
  holds <- psi[rep(seq_len(dims[1]), dims[2])[taken]] * as.vector(theta)[taken]
  prob <- count * holds
  prob[, 1] <- prob[, 1] + 1 - holds
  n_run <- rowSums(run)
  positives <- rowSums(matrix(layout$hit, n_cell, dims[3])[taken, , drop = FALSE])
  total <- 0
  for (g in unique(n_run)) {
    i <- n_run == g
    expected <- colSums(prob[i, seq_len(g + 1), drop = FALSE])
    observed <- tabulate(positives[i] + 1, g + 1)
    total <- total + sum(((observed - expected)^2 / expected)[expected > 0])
  }
  total
}

#' @export
gof_statistic.pk_multiscale <- function(fit, y, fitted) {
  multiscale_chisq(y, fitted$psi, fitted$theta, fitted$p)
}

# TRUE at every replicate after its sample's first positive, whether or not it was run.
multiscale_after_positive <- function(y) {
  first <- apply(y == 1, c(1, 2), function(r) which(r)[1])
  after <- slice.index(y, 3) > rep(first, dim(y)[3])
  after[is.na(after)] <- FALSE
  after
}

# Does the survey look like a protocol that stops running a sample's replicates once one is
# positive? TRUE when no sample had a replicate run after its first positive and at least one
# sample had a replicate left after it. That is a pattern, not the protocol: a survey that
# planned fewer replicates of some samples and has few positives can show it too
# (research/recovery.md).
multiscale_stopped <- function(y) {
  after <- multiscale_after_positive(y)
  any(after) && !any(after & !is.na(y))
}

# The check gives a simulated survey the data's own replicates not run, so it takes them as
# fixed before the survey. Replicates that stopped at a positive were not: simulated samples
# would keep the replicates the real ones had, whatever they showed, and a sound survey is
# rejected (peek#21, measured for this model in peek#11). So the check is not run there.
#' @export
gof_skip.pk_multiscale <- function(fit) {
  if (!multiscale_stopped(fit$data$y)) return(NULL)
  paste(
    "no sample had a replicate run after its first positive,",
    "and the check takes the replicates not run as fixed in advance"
  )
}

# A survey from the fitted probabilities, with the same replicates not run as the data.
#' @export
gof_simulate.pk_multiscale <- function(fit) {
  y <- fit$data$y
  theta <- fit$fitted$theta
  theta[is.na(theta)] <- 0
  p <- fit$fitted$p
  p[is.na(p)] <- 0
  sim <- pk_sim_multiscale(dim(y)[1], dim(y)[2], dim(y)[3], psi = fit$fitted$psi, theta = theta, p = p)
  attr(sim, "truth") <- NULL
  sim[is.na(y)] <- NA_integer_
  sim
}

#' @export
gof_refit.pk_multiscale <- function(fit, y) {
  d <- c(fit$designs, list(index = multiscale_index(fit$designs)))
  multiscale_core(d, y, fit$level)$fitted
}
