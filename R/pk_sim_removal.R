#' Simulate a removal survey from known values
#'
#' Draws a removal survey, such as electrofishing passes through a reach closed by stop nets,
#' where the truth is known: how many fish each site held, and how likely one pass is to catch
#' a fish still there. Fit the result with [pk_fit_removal()] to see how close a fit comes to
#' the values you put in, for a design like your own.
#'
#' Each site holds `n_fish` fish. Each pass catches each fish still there with probability `p`,
#' and a fish caught is removed, so a pass can only catch what the passes before it left.
#' `p` is one value for every pass, as the removal model assumes, or one per pass. Peterson et
#' al. (2004) measured capture falling with each pass in electrofishing surveys of salmonids,
#' which breaks that assumption.
#'
#' @param n_site Number of sites.
#' @param n_pass Number of passes at each site.
#' @param n_fish Number of fish at each site: one whole number, or one per site.
#' @param p Probability that a pass catches a fish that is still there. One value, or one
#'   per pass.
#'
#' @return An integer matrix with one row per site and one column per pass: the number of
#'   fish each pass caught. Its `truth` attribute is a list of the values the survey was
#'   drawn from: `N` (one per site) and `p` (one per pass).
#'
#' @references
#' Royle, J. A. (2004). Generalized estimators of avian abundance from count survey data.
#' *Animal Biodiversity and Conservation* 27, 375-386. \doi{10.32800/abc.2004.27.0375}
#'
#' Peterson, J. T., Thurow, R. F. and Guzevich, J. W. (2004). An evaluation of multipass
#' electrofishing for estimating the abundance of stream-dwelling salmonids. *Transactions of
#' the American Fisheries Society* 133, 462-475. \doi{10.1577/03-044}
#'
#' @seealso [pk_fit_removal()]
#' @export
#' @examples
#' set.seed(1)
#' y <- pk_sim_removal(5, n_pass = 3, n_fish = 40, p = 0.5)
#' y
#'
#' # the fish each site held, and the catch each pass was drawn with
#' attr(y, "truth")
#'
#' # a capture probability that falls from pass to pass
#' pk_sim_removal(5, n_pass = 3, n_fish = 40, p = c(0.6, 0.45, 0.3))
pk_sim_removal <- function(n_site, n_pass, n_fish, p) {
  chk::chk_whole_number(n_site)
  chk::chk_gt(n_site)
  chk::chk_lte(n_site, .Machine$integer.max)
  chk::chk_whole_number(n_pass)
  chk::chk_gt(n_pass)
  chk::chk_lte(n_pass, .Machine$integer.max)
  chk::chk_whole_numeric(n_fish)
  chk::chk_not_any_na(n_fish)
  chk::chk_gte(n_fish)
  chk::chk_lte(n_fish, .Machine$integer.max)
  chk::chk_numeric(p)
  chk::chk_not_any_na(p)
  chk::chk_range(p)
  if (!length(n_fish) %in% c(1L, n_site)) {
    chk::abort_chk("`n_fish` must be one value or one per site (", n_site, "), not ", length(n_fish), ".")
  }
  if (!length(p) %in% c(1L, n_pass)) {
    chk::abort_chk("`p` must be one value or one per pass (", n_pass, "), not ", length(p), ".")
  }
  n_site <- as.integer(round(n_site))
  n_pass <- as.integer(round(n_pass))
  n_fish <- rep_len(as.integer(round(n_fish)), n_site)
  p <- rep_len(as.numeric(p), n_pass)

  y <- matrix(0L, n_site, n_pass)
  left <- n_fish
  for (j in seq_len(n_pass)) {
    y[, j] <- stats::rbinom(n_site, left, p[j])
    left <- left - y[, j]
  }
  storage.mode(y) <- "integer"
  attr(y, "truth") <- list(N = n_fish, p = p)
  y
}
