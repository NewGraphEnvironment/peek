#' Estimate how many species a community holds, and how complete the survey is
#'
#' Estimates the number of species in the community a survey sampled, from which species each
#' unit detected, such as each camera station. A survey misses rare species, so the count it
#' observed is too low; the estimate adds the species it judges were missed, from how many
#' were detected in one unit only and in two. It also estimates the survey's sample coverage:
#' of all the detections a unit is expected to make, the share that belongs to species the
#' survey detected.
#'
#' Both estimates are computed by the iNEXT package (Hsieh, Ma and Chao 2016), which this
#' function wraps. Richness is `iNEXT::ChaoRichness()`: the estimator of Chao (1987), known as
#' Chao2, in the form Colwell et al. (2012) give for sampling units. With `T` units, `Q1`
#' species detected in exactly one and `Q2` in exactly two, it is the species observed plus
#' `(T - 1) / T * Q1^2 / (2 * Q2)`, or plus `(T - 1) / T * Q1 * (Q1 - 1) / 2` where no species
#' was detected in exactly two. Where none was detected in exactly one it is the count
#' observed. Coverage is the estimator of Chao et al. (2014) for sampling units, from the same
#' counts and the total number of detections.
#'
#' # What the estimate is of
#'
#' The community is every species with some chance of being detected in a unit like these:
#' the count a survey with more and more units would level off at. It is not the species
#' present at these particular units, which can be fewer. The estimator takes each unit as
#' drawn at random and on its own, with one probability of detecting each species. Repeat
#' visits to the same sites are not such units: a species absent from every site visited is
#' never detected, however many visits are made.
#'
#' Chao (1987) derives the estimate as a lower bound: a count the community is expected to
#' hold at least, close to the truth where the species missed are about as hard to detect as
#' those detected once or twice, and below it where some are much harder. Read it as "at
#' least this many".
#'
#' # The intervals
#'
#' `fit$estimates` has two rows. `richness` has iNEXT's standard error and interval: the
#' species not observed are taken as log-normal (Chao 1987), so the interval starts at or
#' above the count observed and reaches further above the estimate than below it. `coverage`
#' has the interval of `iNEXT::iNEXT()`, from `nboot` bootstrap surveys drawn from the
#' community iNEXT estimates: the estimate plus and minus the normal quantile times their
#' standard deviation, kept inside 0 and 1. iNEXT returns the interval and no standard error,
#' so `se` is read back from the lower end. `nboot = 0` gives coverage with no interval. The
#' draws use R's random number generator, so call [set.seed()] first for an interval that can
#' be reproduced. iNEXT rounds richness, its standard error and its interval to 3 decimals.
#' Where no species was detected in exactly one unit, iNEXT's variance for richness can come
#' out below zero; richness then has its estimate and no standard error or interval.
#'
#' # What kind of estimate this is
#'
#' No detection probability is fitted to any species, so there is no likelihood: `fit$loglik`
#' and `fit$aic` are `NA`, there is nothing for [predict()][pk_fit] to predict, and no
#' goodness-of-fit check can be run, because there is no fitted model to simulate a survey
#' from.
#'
#' # Diagnostics
#'
#' `fit$diagnostics` has one row per check. `coverage` is the estimated sample coverage, and
#' fails under 0.9: the species detected carry less than nine tenths of the detections. A
#' high coverage does not say most species were found: coverage counts detections, and rare
#' species have few to count. `seen_once` and `seen_twice` count the species detected in
#' exactly one unit and in exactly two, and each fails at 0. With none detected in one unit
#' the estimate is the count observed, which a complete survey gives and so does one that
#' missed every rare species. With none detected in two, the estimate rests on the species
#' detected once alone. The convergence rows and the goodness-of-fit row are there and not
#' run, and each says why. There is no boundary row: the estimate is computed from the data
#' with no search that could stop at a boundary.
#'
#' @param y A species x units matrix of 0 and 1, or of `TRUE` and `FALSE`: one row per
#'   species and one column per unit, 1 where the unit detected the species. At least two
#'   units, at least one detection, and no missing value. A species with no detection is not a
#'   species observed, so a row of zeros changes nothing.
#' @param level The level of both intervals. Default 0.95.
#' @param nboot Number of bootstrap surveys for the interval of the sample coverage. Default
#'   50, which is iNEXT's. 0 gives coverage with no standard error or interval; richness's
#'   interval does not use them.
#'
#' @return A fit of class `pk_fit` (see [pk_fit]). `fit$estimates` has the rows `richness`, a
#'   count of species, and `coverage`, a share from 0 to 1. `fit$n` has the species observed,
#'   the units, the detections (`incidences`) and the bootstrap surveys. `fit$fitted$incidences`
#'   is the number of units each observed species was detected in, named where `y` has row
#'   names, and `fit$fitted$once` and `fit$fitted$twice` the species detected in exactly one
#'   unit and in exactly two.
#'
#' @references
#' Chao, A. (1987). Estimating the population size for capture-recapture data with unequal
#' catchability. *Biometrics* 43, 783-791. \doi{10.2307/2531532}
#'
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
#' Hsieh, T. C., Ma, K. H. and Chao, A. (2016). iNEXT: an R package for rarefaction and
#' extrapolation of species diversity (Hill numbers). *Methods in Ecology and Evolution* 7,
#' 1451-1456. \doi{10.1111/2041-210X.12613}
#'
#' @seealso [pk_sim_richness()] to draw a survey from a community of known size; [pk_fit] for
#'   the object returned.
#' @export
#' @examplesIf requireNamespace("iNEXT", quietly = TRUE)
#' set.seed(1)
#' # 20 species over 40 camera stations: 5 common, 15 detected at about 1 station in 30
#' y <- pk_sim_richness(n_species = 20, n_site = 40, p = c(rep(0.4, 5), rep(0.03, 15)))
#' fit <- pk_fit_richness(y)
#' fit
#'
#' # the species in the community, and this survey's true coverage
#' attr(y, "truth")[c("richness", "coverage")]
#'
#' # the species detected in exactly one station, and in exactly two
#' fit$fitted[c("once", "twice")]
pk_fit_richness <- function(y, level = 0.95, nboot = 50) {
  chk::chk_number(level)
  chk::chk_range(level, c(0, 1), inclusive = FALSE)
  chk::chk_whole_number(nboot)
  chk::chk_gte(nboot)
  chk::chk_lte(nboot, .Machine$integer.max)
  nboot <- as.integer(round(nboot))
  # the interval is built on the standard deviation of the bootstrap surveys' coverage
  if (nboot == 1L) chk::abort_chk("`nboot` must be 0, or at least 2 for an interval, not 1.")
  check_backend("iNEXT")
  y <- richness_incidence(y)
  core <- richness_core(y, level, nboot)
  fit <- new_pk_fit(
    model = "richness",
    backend = c(package = "iNEXT", version = as.character(utils::packageVersion("iNEXT"))),
    estimates = core$estimates,
    coefficients = data.frame(
      parameter = character(), term = character(), estimate = numeric(), se = numeric(),
      lower = numeric(), upper = numeric()
    ),
    vcov = NULL, loglik = NA_real_, aic = NA_real_,
    n = c(
      species = length(core$fitted$incidences), units = ncol(y), incidences = sum(core$fitted$incidences),
      resamples = nboot
    ),
    level = level,
    convergence = list(none = "the estimate is computed from the data, with no likelihood to maximise"),
    designs = list(), fitted = core$fitted, data = list(y = y)
  )
  # a positive number of simulated surveys, so the goodness-of-fit row gives the estimate's own
  # reason for not running and not "nsim = 0": none is ever simulated
  fit_checked(fit, nsim = 1)
}

# The survey, checked: a species x units matrix of 0 and 1 with two or more units, a detection
# and nothing missing, returned as integers. An unknown cell is refused: what a unit that
# could not assess a species means for a count of species is not this function's to guess.
richness_incidence <- function(y) {
  if (!is.matrix(y)) chk::abort_chk("`y` must be a species x units matrix of 0 and 1.")
  if (!is.numeric(y) && !is.logical(y)) chk::abort_chk("`y` must hold only 0 and 1.")
  if (anyNA(y)) {
    chk::abort_chk(
      "`y` has a missing value. A unit that could not assess a species has no place in this estimate: ",
      "leave out the unit or the species, and say which."
    )
  }
  if (!all(y %in% c(0, 1))) chk::abort_chk("`y` must hold only 0 and 1.")
  if (ncol(y) < 2) chk::abort_chk("`y` must have at least two units (columns), not ", ncol(y), ".")
  if (!any(y == 1)) chk::abort_chk("No species was detected in `y`, so there is nothing to estimate from.")
  out <- matrix(as.integer(y), nrow(y), ncol(y), dimnames = dimnames(y))
  out
}

# The floors of the sample check (peek#14, decision 14): estimated sample coverage, and the
# species detected in exactly one unit and in exactly two. None is published in the papers
# the estimator is from, so they are ours, written at the plan gate before any fit.
richness_floor <- c(coverage = 0.9, seen_once = 1, seen_twice = 1)

# The estimates and the parts of a fit, each from iNEXT. A survey goes to iNEXT as its
# incidence frequencies: the number of units, then the number of units each observed species
# was detected in.
richness_core <- function(y, level, nboot) {
  seen <- rowSums(y)
  incidences <- seen[seen > 0]
  storage.mode(incidences) <- "integer"
  freq <- as.numeric(c(ncol(y), unname(incidences)))
  # iNEXT warns of the square root of a variance below 0; the row below says what that leaves
  chao <- suppressWarnings(iNEXT::ChaoRichness(freq, datatype = "incidence_freq", conf = level))
  info <- iNEXT::DataInfo(freq, datatype = "incidence_freq")
  # the coverage at the units surveyed, with its interval where bootstrap surveys are asked for
  curve <- iNEXT::iNEXT(
    freq, q = 0, datatype = "incidence_freq", size = ncol(y), se = nboot > 0, conf = level,
    nboot = max(nboot, 2L)
  )$iNextEst$size_based
  at <- curve[curve$Method == "Observed", , drop = FALSE]
  coverage <- richness_coverage(at$SC[1], at$SC.LCL[1], at$SC.UCL[1], level)
  estimates <- rbind(
    data.frame(parameter = "richness", estimate = chao[[2]], se = chao[[3]], lower = chao[[4]], upper = chao[[5]]),
    data.frame(parameter = "coverage", coverage)
  )
  rownames(estimates) <- NULL
  # With no species detected in exactly one unit, iNEXT's variance can come out below 0, and
  # its standard error and interval are then not numbers: the estimate has none.
  for (k in interval_cols) estimates[[k]][!is.finite(estimates[[k]])] <- NA_real_
  list(
    estimates = estimates,
    fitted = list(incidences = incidences, once = as.integer(info$Q1), twice = as.integer(info$Q2))
  )
}

# Coverage's row, from what iNEXT returns: the estimate and the two ends of its interval. The
# ends are the estimate plus and minus the normal quantile times a standard deviation, cut at
# 0 and 1, so the standard error is read back from the lower end, and is not known where that
# end was cut at 0. With no interval returned there is none.
richness_coverage <- function(estimate, lower, upper, level) {
  if (is.na(lower) || is.na(upper)) {
    return(data.frame(estimate = estimate, se = NA_real_, lower = NA_real_, upper = NA_real_))
  }
  z <- stats::qnorm(1 - (1 - level) / 2)
  se <- if (lower > 0) (estimate - lower) / z else NA_real_
  data.frame(estimate = estimate, se = se, lower = lower, upper = upper)
}

#' @export
diag_sample.pk_richness <- function(fit) {
  coverage <- fit$estimates$estimate[fit$estimates$parameter == "coverage"]
  once <- fit$fitted$once
  twice <- fit$fitted$twice
  floor <- richness_floor
  rbind(
    diagnostics_row(
      "coverage", coverage, floor[["coverage"]], coverage >= floor[["coverage"]],
      if (coverage >= floor[["coverage"]]) {
        ""
      } else {
        paste0(
          "estimated sample coverage is under ", floor[["coverage"]],
          ": the species detected carry less than that share of the detections, and the survey is far from complete"
        )
      }
    ),
    diagnostics_row(
      "seen_once", once, floor[["seen_once"]], once >= floor[["seen_once"]],
      if (once >= floor[["seen_once"]]) {
        ""
      } else {
        paste0(
          "no species was detected in exactly one unit, so the estimate is the count observed: ",
          "a complete survey gives that, and so does one that missed every rare species"
        )
      }
    ),
    diagnostics_row(
      "seen_twice", twice, floor[["seen_twice"]], twice >= floor[["seen_twice"]],
      if (twice >= floor[["seen_twice"]]) {
        ""
      } else {
        "no species was detected in exactly two units: the estimate rests on the species detected once alone"
      }
    )
  )
}

# No detection probability is fitted to a species, seen or unseen, so there is no fitted
# community to draw a survey from.
#' @export
gof_skip.pk_richness <- function(fit) {
  "the estimate fits no detection probability to any species, so there is no survey to simulate"
}
