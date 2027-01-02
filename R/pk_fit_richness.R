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
#' observed.
#'
#' Coverage is the estimator of Chao et al. (2014) for sampling units, from the same
#' counts and the total number of detections. Where no species was detected in exactly two
#' units iNEXT uses another form of it, which that paper's table does not give.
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
#' It also takes the species as told apart correctly, in a community that does not change while
#' the survey runs. One detection recorded as a species the survey did not otherwise detect is
#' a species detected in exactly one unit, and that count is what the estimate adds species
#' from. Nothing in a fit tests any of this.
#'
#' Chao (1987) derives the estimate as a lower bound. That it is close to the truth where the
#' species missed are about as hard to detect as those detected once or twice, and below it
#' where some are much harder, is peek's own reading, measured in the article on richness
#' (`vignette("richness", package = "peek")`). It is not a bound in every survey, or on average
#' in every design: where few species are detected in exactly two units it can run above the
#' truth.
#'
#' # The interval, and what has none
#'
#' `fit$estimates` has two rows. `richness` has iNEXT's standard error and an interval that
#' runs from the species observed, since the community holds at least those, to the upper end
#' iNEXT gives. Where iNEXT's estimate adds species to those observed, its interval takes
#' the species not observed as log-normal (Chao 1987) and starts above the species observed,
#' unless the estimate adds so little that rounding to 3 decimals hides it (about 0.02 of a
#' species at the default level). So a survey that has found every species can get an interval
#' that is wholly above the truth.
#' Over simulated surveys of one community iNEXT's interval held the truth in 61 to 91% of
#' surveys, by the number of units a survey had, where the interval reported here held it in
#' 86 to 97% (`vignette("richness")`). iNEXT rounds richness, its standard error and its
#' upper end to 3 decimals.
#'
#' Where no species was detected in exactly one unit, or one was and none in exactly two, the
#' estimate is the species observed, and iNEXT's standard error and upper end are of another
#' kind, which none of the papers above gives: a normal interval about a count above the
#' species observed. That count is close to the species observed, and the interval short, where
#' nearly every species was detected in many units. Where many were detected in only two it is
#' well above them: with 30 of 35 species each detected in exactly two of 200 units the
#' interval reported runs from 35 to 43.5, and iNEXT's own starts above 35. With no species
#' detected once, nothing in the data says one was missed, whether or not one was. iNEXT's
#' variance can also come out below zero there; richness then has its estimate and no standard
#' error or interval.
#'
#' `coverage` is an estimate with no standard error and no interval. iNEXT offers one by
#' bootstrap, built for the coverage surveys like this one have on average; over simulated
#' surveys it held a survey's own coverage about three times in four, so it is not reported.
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
#' fails under 0.9: the species detected carry less than nine tenths of the detections. A high
#' coverage does not say most species were found: coverage counts detections, and rare species
#' have few to count. `seen_twice` counts the species detected in exactly two units, and fails
#' where there is none and two or more species were detected in exactly one: the estimate then
#' uses its second form and rests on the species detected once alone. Where the estimate adds
#' no species to those observed (none detected in exactly one unit, or one and none in exactly
#' two), the row passes: that is what a survey with nothing left to find looks like, and no
#' check here can tell it from one that missed every rare species. Nor does passing both rows
#' say the estimate is close. Over simulated surveys of 60 units, of a community of 30 species
#' with 20 of them each detected in about one unit in 500, the estimates averaged 15.1 species,
#' and those of the fits that passed both averaged 14.3 (`vignette("richness")`). The
#' convergence rows and the goodness-of-fit row are there and not run, and each says why. There
#' is no boundary row: the estimate is computed from the data with no search that could stop at
#' a boundary.
#'
#' @param y A species x units matrix of 0 and 1, or of `TRUE` and `FALSE`: one row per
#'   species and one column per unit, 1 where the unit detected the species. At least two
#'   units, at least one detection, and no missing value. A species with no detection is not a
#'   species observed, so a row of zeros changes nothing.
#' @param level The level of richness's interval. Default 0.95.
#'
#' @return A fit of class `pk_fit` (see [pk_fit]). `fit$estimates` has the rows `richness`, a
#'   count of species, and `coverage`, a share from 0 to 1 with no interval. `fit$n` has the
#'   species observed, the units and the detections (`incidences`). `fit$fitted$incidences`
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
#' @seealso [pk_history_matrix()] to make `y` from detection records; [pk_sim_richness()] to draw a
#'   survey from a community of known size; [pk_fit] for the object returned.
#' @export
#' @examplesIf requireNamespace("iNEXT", quietly = TRUE) && utils::packageVersion("iNEXT") >= "3.0.0"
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
pk_fit_richness <- function(y, level = 0.95) {
  chk::chk_number(level)
  chk::chk_range(level, c(0, 1), inclusive = FALSE)
  check_backend("iNEXT", richness_inext)
  y <- richness_incidence(y)
  core <- richness_core(y, level)
  fit <- new_pk_fit(
    model = "richness",
    backend = c(package = "iNEXT", version = as.character(utils::packageVersion("iNEXT"))),
    estimates = core$estimates,
    coefficients = data.frame(
      parameter = character(), term = character(), estimate = numeric(), se = numeric(),
      lower = numeric(), upper = numeric()
    ),
    vcov = NULL, loglik = NA_real_, aic = NA_real_,
    n = c(species = length(core$fitted$incidences), units = ncol(y), incidences = sum(core$fitted$incidences)),
    level = level,
    convergence = list(none = "the estimate is computed from the data, with no likelihood to maximise"),
    designs = list(), fitted = core$fitted, data = list(y = y)
  )
  # a positive number of simulated surveys, so the goodness-of-fit row gives the estimate's own
  # reason for not running and not "nsim = 0": none is ever simulated
  fit_checked(fit, nsim = 1)
}

# The oldest iNEXT the fit's calls work with: `estimateD()` took no `q` and no `nboot` before
# it (2.0.20, read in CRAN's archive). DESCRIPTION asks for the same, and a test holds the two
# together.
richness_inext <- "3.0.0"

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
# species detected in exactly two units. Neither is published in the papers the estimator is
# from, so they are ours, written at the plan gate before any fit.
richness_floor <- c(coverage = 0.9, seen_twice = 1)

# The estimates and the parts of a fit, each from iNEXT but for the lower end of richness's
# interval. A survey goes to iNEXT as its incidence frequencies: the number of units, then
# the number of units each observed species was detected in.
#
# Richness's interval runs from the species observed to iNEXT's upper end (peek#14, decision
# 19). Where iNEXT's estimate adds species to those observed, its own lower end is above the
# species observed, unless it adds so little that rounding to 3 decimals hides it, so it can
# miss a truth the survey has reached; where it adds none, its lower end is at the species
# observed or above them, and can miss that truth too. With no upper end there is no interval:
# the species observed alone would read as one.
#
# Coverage has no interval (decision 20): iNEXT's, from `iNEXT::iNEXT()`, held a survey's own
# coverage in about three surveys in four. Its estimate is `estimateD()`'s at the units
# surveyed, with no resamples, which is not rounded as `DataInfo()`'s is.
richness_core <- function(y, level) {
  seen <- rowSums(y)
  incidences <- seen[seen > 0]
  storage.mode(incidences) <- "integer"
  freq <- as.numeric(c(ncol(y), unname(incidences)))
  # iNEXT warns of the square root of a variance below 0; the row below says what that leaves
  chao <- suppressWarnings(iNEXT::ChaoRichness(freq, datatype = "incidence_freq", conf = level))
  info <- iNEXT::DataInfo(freq, datatype = "incidence_freq")
  at <- iNEXT::estimateD(freq, q = 0, datatype = "incidence_freq", base = "size", level = ncol(y), nboot = 0)
  richness <- data.frame(
    parameter = "richness", estimate = chao[[2]], se = chao[[3]], lower = as.numeric(chao[[1]]), upper = chao[[5]]
  )
  if (!is.finite(richness$se) || !is.finite(richness$upper)) richness <- no_interval(richness)
  estimates <- rbind(
    richness,
    data.frame(parameter = "coverage", estimate = at$SC[1], se = NA_real_, lower = NA_real_, upper = NA_real_)
  )
  list(
    estimates = estimates,
    fitted = list(incidences = incidences, once = as.integer(info$Q1), twice = as.integer(info$Q2))
  )
}

# The second row was two at first, one for the species detected in exactly one unit and one
# for those in exactly two, each failing at 0 (decision 14). The range run showed both failing
# on the best surveys, where nothing is left to find and so no species is detected once or
# twice: in every survey of 600 units and more with equal detection, where every estimate was
# right (decision 27). So the row fails only in the case the estimate is weakest: none
# detected in exactly two units and two or more in exactly one, where it uses its second form.
#' @export
diag_sample.pk_richness <- function(fit) {
  coverage <- fit$estimates$estimate[fit$estimates$parameter == "coverage"]
  once <- fit$fitted$once
  twice <- fit$fitted$twice
  floor <- richness_floor
  complete <- coverage >= floor[["coverage"]]
  rests <- twice >= floor[["seen_twice"]] || once < 2
  rbind(
    diagnostics_row(
      "coverage", coverage, floor[["coverage"]], complete,
      if (complete) {
        ""
      } else {
        paste0(
          "estimated sample coverage is under ", floor[["coverage"]],
          ": the species detected carry less than that share of the detections, and the survey is far from complete"
        )
      }
    ),
    diagnostics_row(
      "seen_twice", twice, floor[["seen_twice"]], rests,
      if (rests) {
        ""
      } else {
        paste0(
          "no species was detected in exactly two units, and ", once,
          " in exactly one: the estimate rests on the species detected once alone"
        )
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
