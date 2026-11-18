#' Simulate a multi-scale occupancy survey from known values
#'
#' Draws a survey with two levels of repeats, such as water samples at a site and PCR
#' replicates of each sample, where the truth is known: which sites hold the species, which
#' samples hold its DNA, and how likely one replicate is to show it. Fit the result with
#' [pk_fit_multiscale()] to see how close a fit comes to the values you put in, for a design
#' like your own.
#'
#' A site holds the species with probability `psi`. At a site that holds it, each sample holds
#' its DNA with probability `theta`; at a site that does not, no sample does. Each replicate of
#' a sample that holds the DNA is positive with probability `p`; a replicate of a sample that
#' does not is never positive. A "sample" is whatever was repeated at the site, and a
#' "replicate" whatever was repeated within it.
#'
#' @param n_site Number of sites.
#' @param n_sample Number of samples at each site. One value, or one per site: a site with
#'   fewer than the most has `NA` in the samples it did not take.
#' @param n_replicate Number of replicates of each sample.
#' @param psi Probability that a site holds the species. One value, or one per site.
#' @param theta Probability that a sample holds the species' DNA at a site that holds the
#'   species. One value, one per site, or a sites x samples matrix. A vector is read as one
#'   value per site.
#' @param p Probability that a replicate is positive in a sample that holds the DNA. One
#'   value, one per replicate, or a sites x samples x replicates array. A vector is read as
#'   one value per replicate.
#' @param missing Probability that a replicate was not run, so its cell is `NA`. Default 0.
#'
#' @return An integer array with one row per site, one column per sample and one slice per
#'   replicate: 1 for a positive, 0 for none, `NA` for a replicate not run or a sample not
#'   taken. Its `truth` attribute is a list of the values the survey was drawn from: `psi` (one
#'   per site), `theta` (sites x samples), `p` (sites x samples x replicates), `z` (one per
#'   site, 1 where the species was present) and `a` (sites x samples, 1 where the sample held
#'   its DNA; a sample a site did not take has a draw too, which nothing in the survey shows).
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
#' @seealso [pk_fit_multiscale()]
#' @export
#' @examples
#' set.seed(1)
#' y <- pk_sim_multiscale(n_site = 6, n_sample = 3, n_replicate = 2, psi = 0.6, theta = 0.7, p = 0.8)
#' y[, , 1] # the first replicate of every sample
#'
#' # the sites that held the species, and the samples that held its DNA
#' attr(y, "truth")$z
#' attr(y, "truth")$a
#'
#' # sites sampled once, three times and five times
#' y <- pk_sim_multiscale(n_site = 3, n_sample = c(1, 3, 5), n_replicate = 2, psi = 0.6, theta = 0.7, p = 0.8)
#' apply(!is.na(y), c(1, 2), all)
pk_sim_multiscale <- function(n_site, n_sample, n_replicate, psi, theta, p, missing = 0) {
  chk::chk_whole_number(n_site)
  chk::chk_gt(n_site)
  chk::chk_whole_numeric(n_sample)
  chk::chk_not_any_na(n_sample)
  chk::chk_gt(n_sample)
  chk::chk_whole_number(n_replicate)
  chk::chk_gt(n_replicate)
  chk::chk_numeric(psi)
  chk::chk_not_any_na(psi)
  chk::chk_range(psi)
  chk::chk_numeric(theta)
  chk::chk_not_any_na(theta)
  chk::chk_range(theta)
  chk::chk_numeric(p)
  chk::chk_not_any_na(p)
  chk::chk_range(p)
  chk::chk_number(missing)
  chk::chk_range(missing)
  chk::chk_lt(missing, 1)
  if (!length(n_sample) %in% c(1L, n_site)) {
    chk::abort_chk("`n_sample` must be one value or one per site (", n_site, "), not ", length(n_sample), ".")
  }
  if (!length(psi) %in% c(1L, n_site)) {
    chk::abort_chk("`psi` must be one value or one per site (", n_site, "), not ", length(psi), ".")
  }
  n_sample <- rep_len(as.integer(n_sample), n_site)
  most <- max(n_sample)
  shape <- c(as.integer(n_site), most, as.integer(n_replicate))
  if (is.matrix(theta)) {
    if (!identical(dim(theta), shape[1:2])) {
      chk::abort_chk(
        "A matrix `theta` must be sites x samples (", n_site, " x ", most, "), not ", nrow(theta), " x ",
        ncol(theta), "."
      )
    }
    theta_mat <- unname(theta)
  } else {
    if (!length(theta) %in% c(1L, n_site)) {
      chk::abort_chk(
        "`theta` must be one value, one per site (", n_site, ") or a matrix, not ", length(theta), " values."
      )
    }
    theta_mat <- matrix(rep_len(theta, n_site), n_site, most)
  }
  if (is.array(p)) {
    if (!identical(dim(p), shape)) {
      chk::abort_chk(
        "An array `p` must be sites x samples x replicates (", paste(shape, collapse = " x "), "), not ",
        paste(dim(p), collapse = " x "), "."
      )
    }
    p_arr <- unname(p)
  } else {
    if (!length(p) %in% c(1L, n_replicate)) {
      chk::abort_chk(
        "`p` must be one value, one per replicate (", n_replicate, ") or an array, not ", length(p), " values."
      )
    }
    p_arr <- array(rep(rep_len(p, n_replicate), each = n_site * most), shape)
  }
  psi <- rep_len(as.numeric(psi), n_site)

  z <- stats::rbinom(n_site, 1L, psi)
  a <- matrix(stats::rbinom(n_site * most, 1L, theta_mat), n_site, most) * z
  y <- array(stats::rbinom(prod(shape), 1L, p_arr), shape) * rep(a, n_replicate)
  if (missing > 0) {
    y[stats::runif(prod(shape)) < missing] <- NA_integer_
  }
  # a sample a site did not take, in every replicate
  not_taken <- col(a) > n_sample
  y[rep(not_taken, n_replicate)] <- NA_integer_
  storage.mode(y) <- "integer"
  storage.mode(a) <- "integer"
  attr(y, "truth") <- list(psi = psi, theta = theta_mat, p = p_arr, z = z, a = a)
  y
}
