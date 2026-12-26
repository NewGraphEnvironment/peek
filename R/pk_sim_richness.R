#' Simulate which species a survey detected, from a community of known size
#'
#' Draws which species each unit of a survey detected, such as each camera station, where the
#' truth is known: how many species the community holds, and how likely a unit is to detect
#' each. Fit the result with [pk_fit_richness()] to see how close its count of species comes to
#' the number you put in, for a survey like your own.
#'
#' A survey has `n_site` sites, each visited `n_visit` times, and a unit is one visit to one
#' site. Each species is present at a share `psi` of the sites, drawn for each site on its own,
#' and where it is present each visit detects it with probability `p`. A site that does not
#' hold a species never shows it. With one visit to each site every unit is its own site, so
#' what one unit detects says nothing about another: that is the survey the estimator of
#' [pk_fit_richness()] assumes (the Bernoulli product model of Colwell et al. 2012), and a
#' species is detected in `psi * p` of the units. With several visits to a site its units share
#' which species it holds, so they are not independent.
#'
#' Three true values are recorded. The **community** is every species with some chance of
#' being detected in a unit: the count a survey with more and more sites would level off at.
#' The **species at the sampled sites** are those of the community present at one or more of
#' the sites this survey drew, which can be fewer. The **sample coverage** is how complete the
#' survey is, as a share: of all the detections expected in a unit, the part that belongs to
#' species this survey detected (Chao et al. 2014). A common species missed costs more
#' coverage than a rare one.
#'
#' @param n_species Number of species to draw detections for.
#' @param n_site Number of sites.
#' @param n_visit Number of visits to each site. Default 1.
#' @param psi Share of sites each species is present at. One value, or one per species.
#'   Default 1: every species is at every site.
#' @param p Probability that one visit detects a species at a site where it is present. One
#'   value, or one per species.
#'
#' @return An integer matrix of 0 and 1 with one row per species and one column per unit: 1
#'   where the unit detected the species. A species never detected is a row of zeros. The
#'   columns are in the order of the sites, each site's visits together. Its `truth` attribute
#'   is a list of the values the survey was drawn from: `richness`, the species in the
#'   community (those with `psi * p` above 0); `richness_sites`, those of them present at one
#'   or more of the sites drawn; `coverage`, the sample coverage of this survey, `NA` where no
#'   species can be detected; and `psi` and `p`, one per species.
#'
#' @references
#' Chao, A., Gotelli, N. J., Hsieh, T. C., Sander, E. L., Ma, K. H., Colwell, R. K. and
#' Ellison, A. M. (2014). Rarefaction and extrapolation with Hill numbers: a framework for
#' sampling and estimation in species diversity studies. *Ecological Monographs* 84, 45-67.
#' \doi{10.1890/13-0133.1}
#'
#' Colwell, R. K., Chao, A., Gotelli, N. J., Lin, S.-Y., Mao, C. X., Chazdon, R. L. and
#' Longino, J. T. (2012). Models and estimators linking individual-based and sample-based
#' rarefaction, extrapolation and comparison of assemblages. *Journal of Plant Ecology* 5,
#' 3-21. \doi{10.1093/jpe/rtr044}
#'
#' @seealso [pk_fit_richness()], and [pk_history_matrix()] for a matrix from a survey's records, with a
#'   column for each site, not for each visit
#' @export
#' @examples
#' set.seed(1)
#' # 20 species over 40 camera stations: 5 common, 15 detected at about 1 station in 30
#' y <- pk_sim_richness(n_species = 20, n_site = 40, p = c(rep(0.4, 5), rep(0.03, 15)))
#' dim(y)
#'
#' # the species this survey detected, of the 20 in the community
#' sum(rowSums(y) > 0)
#' attr(y, "truth")$richness
#'
#' # how complete it is: the detected species' share of all expected detections
#' attr(y, "truth")$coverage
#'
#' # the same sites visited five times each: a species absent from every site is never found
#' y <- pk_sim_richness(20, n_site = 8, n_visit = 5, psi = 0.2, p = 0.5)
#' attr(y, "truth")[c("richness", "richness_sites")]
pk_sim_richness <- function(n_species, n_site, n_visit = 1, psi = 1, p) {
  chk::chk_whole_number(n_species)
  chk::chk_gt(n_species)
  chk::chk_lte(n_species, .Machine$integer.max)
  chk::chk_whole_number(n_site)
  chk::chk_gt(n_site)
  chk::chk_lte(n_site, .Machine$integer.max)
  chk::chk_whole_number(n_visit)
  chk::chk_gt(n_visit)
  chk::chk_lte(n_visit, .Machine$integer.max)
  chk::chk_numeric(psi)
  chk::chk_not_any_na(psi)
  chk::chk_range(psi)
  chk::chk_numeric(p)
  chk::chk_not_any_na(p)
  chk::chk_range(p)
  if (!length(psi) %in% c(1, n_species)) {
    chk::abort_chk("`psi` must be one value or one per species (", n_species, "), not ", length(psi), ".")
  }
  if (!length(p) %in% c(1, n_species)) {
    chk::abort_chk("`p` must be one value or one per species (", n_species, "), not ", length(p), ".")
  }
  if (n_species * n_site * n_visit > .Machine$integer.max) {
    chk::abort_chk(
      "The survey is too large: ", n_species, " species over ", n_site, " sites and ", n_visit,
      " visits is more cells than a matrix can hold."
    )
  }
  n_species <- as.integer(round(n_species))
  n_site <- as.integer(round(n_site))
  n_visit <- as.integer(round(n_visit))
  psi <- rep_len(as.numeric(psi), n_species)
  p <- rep_len(as.numeric(p), n_species)

  # which sites hold each species, then each visit's detection of a species its site holds
  held <- matrix(stats::rbinom(n_species * n_site, 1L, psi), n_species, n_site)
  at_unit <- held[, rep(seq_len(n_site), each = n_visit), drop = FALSE]
  y <- matrix(stats::rbinom(n_species * n_site * n_visit, 1L, p), n_species, n_site * n_visit) * at_unit
  storage.mode(y) <- "integer"

  # what a unit is expected to detect of each species, and so which are in the community
  expected <- psi * p
  detected <- rowSums(y) > 0
  attr(y, "truth") <- list(
    richness = sum(expected > 0),
    richness_sites = sum(expected > 0 & rowSums(held) > 0),
    coverage = if (sum(expected) > 0) sum(expected[detected]) / sum(expected) else NA_real_,
    psi = psi, p = p
  )
  y
}
