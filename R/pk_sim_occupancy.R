#' Simulate an occupancy survey from known values
#'
#' Draws a detection history for a survey where the truth is known: which sites hold the
#' species, and how likely one visit is to detect it there. Fit the result with
#' [pk_fit_occupancy()] to see how close a fit comes to the values you put in, for a design
#' like your own.
#'
#' A site holds the species with probability `psi`. At a site that holds it, each visit
#' detects it with probability `p`; at a site that does not, nothing is detected. A "visit" is
#' whatever was repeated: a week of camera days, an electrofishing pass, a PCR replicate.
#'
#' The model a fit assumes is that a site's state does not change between visits (closure).
#' `turnover` breaks that on purpose: before each visit after the first, a site's state is
#' drawn again with that probability. Occupancy at any one visit is still `psi`, but more sites
#' are used at some point in the survey than are occupied at once. A fit that assumes closure
#' then estimates neither number: in simulation it lands between the two.
#'
#' @param n_site Number of sites.
#' @param n_visit Number of visits to each site.
#' @param psi Probability that a site holds the species. One value, or one per site.
#' @param p Probability that a visit detects the species where it is present. One value, one
#'   per visit, or a sites x visits matrix. A vector is read as one value per visit.
#' @param missing Probability that a visit was not made, so its cell is `NA`. Default 0.
#' @param turnover Probability that a site's state is drawn again before each visit after the
#'   first. Default 0, which is closure.
#'
#' @return An integer matrix with one row per site and one column per visit: 1 for a
#'   detection, 0 for none, `NA` for a visit not made. Its `truth` attribute is a list of the
#'   values the survey was drawn from: `psi` (one per site), `p` and `z` (sites x visits, `z`
#'   being 1 where the species was present at that visit) and `turnover`.
#'
#' @references
#' MacKenzie, D. I., Nichols, J. D., Lachman, G. B., Droege, S., Royle, J. A. and Langtimm,
#' C. A. (2002). Estimating site occupancy rates when detection probabilities are less than
#' one. *Ecology* 83, 2248-2255. \doi{10.1890/0012-9658(2002)083[2248:ESORWD]2.0.CO;2}
#'
#' Rota, C. T., Fletcher, R. J., Jr., Dorazio, R. M. and Betts, M. G. (2009). Occupancy estimation
#' and the closure assumption. *Journal of Applied Ecology* 46, 1173-1181.
#' \doi{10.1111/j.1365-2664.2009.01734.x}
#'
#' @seealso [pk_fit_occupancy()]
#' @export
#' @examples
#' set.seed(1)
#' y <- pk_sim_occupancy(n_site = 8, n_visit = 4, psi = 0.6, p = 0.4)
#' y
#'
#' # the sites that held the species, including those where it was never detected
#' attr(y, "truth")$z[, 1]
#'
#' # detection that falls from one electrofishing pass to the next
#' y <- pk_sim_occupancy(n_site = 100, n_visit = 3, psi = 0.7, p = c(0.6, 0.4, 0.25))
#' colMeans(y)
pk_sim_occupancy <- function(n_site, n_visit, psi, p, missing = 0, turnover = 0) {
  chk::chk_whole_number(n_site)
  chk::chk_gt(n_site)
  chk::chk_whole_number(n_visit)
  chk::chk_gt(n_visit)
  chk::chk_numeric(psi)
  chk::chk_not_any_na(psi)
  chk::chk_range(psi)
  chk::chk_numeric(p)
  chk::chk_not_any_na(p)
  chk::chk_range(p)
  chk::chk_number(missing)
  chk::chk_range(missing)
  chk::chk_lt(missing, 1)
  chk::chk_number(turnover)
  chk::chk_range(turnover)
  if (!length(psi) %in% c(1L, n_site)) {
    chk::abort_chk("`psi` must be one value or one per site (", n_site, "), not ", length(psi), ".")
  }
  if (is.matrix(p)) {
    if (!identical(dim(p), c(as.integer(n_site), as.integer(n_visit)))) {
      chk::abort_chk(
        "A matrix `p` must be sites x visits (", n_site, " x ", n_visit, "), not ",
        nrow(p), " x ", ncol(p), "."
      )
    }
    p_mat <- unname(p)
  } else {
    if (!length(p) %in% c(1L, n_visit)) {
      chk::abort_chk("`p` must be one value, one per visit (", n_visit, ") or a matrix, not ", length(p), " values.")
    }
    p_mat <- matrix(rep_len(p, n_visit), n_site, n_visit, byrow = TRUE)
  }
  psi <- rep_len(as.numeric(psi), n_site)

  z <- matrix(stats::rbinom(n_site, 1L, psi), n_site, n_visit)
  if (turnover > 0) {
    for (j in seq_len(n_visit)[-1]) {
      redrawn <- stats::rbinom(n_site, 1L, turnover) == 1L
      z[, j] <- ifelse(redrawn, stats::rbinom(n_site, 1L, psi), z[, j - 1L])
    }
  }
  y <- matrix(stats::rbinom(n_site * n_visit, 1L, p_mat), n_site, n_visit) * z
  if (missing > 0) {
    y[stats::runif(n_site * n_visit) < missing] <- NA_integer_
  }
  storage.mode(y) <- "integer"
  storage.mode(z) <- "integer"
  attr(y, "truth") <- list(psi = psi, p = p_mat, z = z, turnover = turnover)
  y
}
