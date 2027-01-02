#' Estimate how much two species' daily activity overlaps
#'
#' Estimates the overlap of two species' activity through the day from the times of day each
#' was detected, such as by camera traps: 1 where the two are active at the same times, 0
#' where they never are. The detections of each species are smoothed into a pattern of
#' activity round the clock, and the overlap is read from the two patterns.
#'
#' The estimate is the coefficient of overlapping of Ridout and Linkie (2009). Each species'
#' pattern is a kernel density on the circle: a von Mises kernel at every detection, whose
#' concentration is set from the data by Taylor's (2008) rule, with the data's concentration
#' taken as the largest of the three that its first three trigonometric moments give. Two
#' estimators are used, as Ridout and Linkie recommend. Where the scarcer species has fewer
#' than 50 detections, the overlap is the area under the lower of the two densities, on 512
#' equally spaced times of day (their estimator 1). With 50 or more, it is read at the
#' detections themselves: the mean, over each species' detections, of the other species'
#' density as a share of its own, counted as 1 where it is higher (their estimator 4).
#' `fit$fitted$estimator` says which was used. The count of 50 is the one the overlap package
#' gives; the paper states none.
#'
#' One thing differs from the paper. For the estimator read at the detections, the kernel's
#' concentration is 1.5 times Taylor's rule, where the paper uses the rule as it is. With the
#' paper's value the estimates averaged 0.02 or more from the truth for some pairs of activity
#' patterns, at 100, 200 and 400 detections of each species; at 1.5 every pair simulated with a
#' true overlap from 0.4 to 0.8 averaged within 0.02 of it at 400 detections
#' (`vignette("overlap")`). `overlap::overlapEst()` gives this estimate with `adjust = 1 / 1.5`,
#' and the paper's with its default, where it reads the densities at each detection. Once
#' there are more than 140 detections in all it reads them off 128 times of day, and its
#' number then differs from this function's, in the fourth decimal for smooth patterns and
#' the third for sharp peaks.
#'
#' Times of day are angles in radians: 0 is midnight, `pi` is noon, and `2 * pi` is midnight
#' again. An hour of the day is `2 * pi * hour / 24`.
#'
#' # What the estimate takes as given
#'
#' The estimate takes four things as given, and nothing in a fit tests any of them:
#'
#' - Each detection is its own event, so a burst of pictures of one animal has been counted
#'   once: see [pk_events_group()].
#' - A species has one pattern over the places and dates its detections come from.
#' - The times of day are the ones that matter to the animals. [pk_history_times()] takes them
#'   from detection records, by default against each day's sunrise and sunset.
#' - While it is active, a species is as likely to be detected at one hour as at another. The
#'   estimate reads when a species was detected as when it is active, so cameras that detect
#'   less well at night make a species look less active at night than it is.
#'
#' # The interval
#'
#' `fit$estimates` has one row, `overlap`. Its standard error and interval come from a
#' bootstrap: each species' detections are drawn again with replacement, `nboot` times, and
#' the overlap is estimated from each draw. `se` is the standard deviation of those estimates.
#' The interval runs between their quantiles, moved by how far their mean sits from the
#' estimate, and kept inside 0 and 1. A draw repeats some detections and leaves others out,
#' which makes its two patterns look less alike than the data's, so the draws' estimates mostly
#' sit below the estimate itself; the move takes that out. `nboot = 0` gives the estimate alone.
#' The draws use R's random number generator, so call [set.seed()] first for an interval that
#' can be reproduced.
#'
#' # What kind of estimate this is
#'
#' There is no model of the detections behind this estimate, so it has no likelihood:
#' `fit$loglik` and `fit$aic` are `NA`, there is nothing for [predict()][pk_fit] to predict,
#' and no goodness-of-fit check can be run, because there is no fitted model to simulate a
#' survey from. What stands in for those is how the estimator behaves over many surveys
#' simulated from known patterns: see `vignette("overlap")`.
#'
#' # Diagnostics
#'
#' `fit$diagnostics` has one row per check. `detections_a` and `detections_b` count each
#' species' detections, and fail below 50: the estimate then rests on few detections and on the
#' small-sample estimator. They are the only rows that can fail, and passing both does not say
#' the estimate is close. They pass from 50 detections, and the range the estimate was measured
#' to work in starts at 400 of each species. With 100 and with 200 of each it was measured to
#' run low where the overlap is high: on simulated surveys of one pair of species whose
#' patterns nearly coincide, with a true overlap of 79.4%, the estimates averaged 75.1% at 100
#' and 77.0% at 200, and every fit passed both (`vignette("overlap")`). At 100, some other
#' pairs averaged more than 2 percentage points low too, each with a true overlap of about 65%
#' or more. The convergence rows and the goodness-of-fit row are there and not run, and each
#' says why. There is no boundary row: the estimate is computed from the data with no search
#' that could stop at 0 or 1. An overlap that is truly 1 is estimated below 1, and no check can
#' see that.
#'
#' @param a,b The detection times of each species, in radians from 0 to `2 * pi`: two numeric
#'   vectors, each with at least two times and none missing.
#' @param level The level of the interval. Default 0.95.
#' @param nboot Number of bootstrap resamples. Default 999. 0 gives the estimate with no
#'   standard error or interval.
#'
#' @return A fit of class `pk_fit` (see [pk_fit]). `fit$estimates` has one row, `overlap`;
#'   `fit$fitted$estimator` is `"delta1"` or `"delta4"`, `fit$fitted$concentration` the
#'   kernel's concentration for each species, `fit$fitted$density` each species' density on
#'   512 times of day, and `fit$fitted$resamples` the bootstrap estimates; `fit$n` the
#'   detections of each species and the resamples.
#'
#' @references
#' Ridout, M. S. and Linkie, M. (2009). Estimating overlap of daily activity patterns from
#' camera trap data. *Journal of Agricultural, Biological, and Environmental Statistics* 14,
#' 322-337. \doi{10.1198/jabes.2009.08038}
#'
#' Taylor, C. C. (2008). Automatic bandwidth selection for circular density estimation.
#' *Computational Statistics and Data Analysis* 52, 3493-3500.
#' \doi{10.1016/j.csda.2007.11.003}
#'
#' @seealso [pk_history_times()] to take the times from a table of detection records;
#'   [pk_sim_overlap()] to draw them from known patterns; [pk_fit] for the object returned.
#' @export
#' @examples
#' set.seed(1)
#' night <- list(mu = 0, kappa = 2)
#' dusk <- list(mu = 2 * pi * c(5, 19) / 24, kappa = c(3, 3), weight = c(0.5, 0.5))
#' y <- pk_sim_overlap(n_a = 200, n_b = 200, a = night, b = dusk)
#' fit <- pk_fit_overlap(y$a, y$b, nboot = 200)
#' fit
#'
#' # the overlap the two patterns have
#' attr(y, "truth")$overlap
#'
#' # each species' estimated activity through the day
#' head(fit$fitted$density)
pk_fit_overlap <- function(a, b, level = 0.95, nboot = 999) {
  chk::chk_number(level)
  chk::chk_range(level, c(0, 1), inclusive = FALSE)
  chk::chk_whole_number(nboot)
  chk::chk_gte(nboot)
  chk::chk_lte(nboot, .Machine$integer.max)
  nboot <- as.integer(round(nboot))
  # an interval's end is a quantile of the resampled estimates: with fewer than this, the
  # tail it is read from holds less than one of them
  needed <- ceiling(2 / (1 - level) - 1e-9)
  if (nboot > 0 && nboot < needed) {
    chk::abort_chk(
      "`nboot` must be 0, or at least ", needed, " for an interval at the level ", level, ", not ", nboot, "."
    )
  }
  a <- overlap_times(a, "a")
  b <- overlap_times(b, "b")
  core <- overlap_core(a, b, level, nboot)
  fit <- new_pk_fit(
    model = "overlap",
    backend = c(package = "peek", version = as.character(utils::packageVersion("peek"))),
    estimates = core$estimates,
    coefficients = data.frame(
      parameter = character(), term = character(), estimate = numeric(), se = numeric(),
      lower = numeric(), upper = numeric()
    ),
    vcov = NULL, loglik = NA_real_, aic = NA_real_,
    n = c(detections_a = length(a), detections_b = length(b), resamples = nboot),
    level = level,
    convergence = list(none = "the estimate is computed from the data, with no likelihood to maximise"),
    designs = list(), fitted = core$fitted, data = list(a = a, b = b)
  )
  # a positive number of simulated surveys, so the goodness-of-fit row gives the model's own
  # reason for not running and not "nsim = 0": none is ever simulated
  fit_checked(fit, nsim = 1)
}

# One species' detection times, checked: numbers from 0 to 2 pi, two or more, none missing.
# 2 pi is midnight, as 0 is.
overlap_times <- function(x, x_name) {
  bad <- function(...) chk::abort_chk("`", x_name, "` ", ...)
  if (!is.numeric(x) || !is.null(dim(x))) bad("must be a numeric vector of detection times in radians.")
  if (length(x) < 2) bad("must hold at least two detection times.")
  if (anyNA(x) || !all(is.finite(x))) bad("has a detection time that is missing or not finite.")
  if (any(x < 0) || any(x > 2 * pi)) {
    bad(
      "has a time outside 0 to 2 * pi. Times of day are in radians: an hour of the day is ",
      "2 * pi * hour / 24, and a share of the day is 2 * pi times the share."
    )
  }
  if (all(x < 1)) {
    warning(
      "Every time in `", x_name, "` is below 1. Times of day are in radians, where a whole day is 2 * pi: ",
      "if these are shares of a day, multiply them by 2 * pi.",
      call. = FALSE
    )
  }
  x <- as.numeric(x)
  x[x == 2 * pi] <- 0
  x
}

# The count of the scarcer species' detections at which the estimator changes, and below which
# the sample check flags a species. It is the overlap package's (the help page of
# `overlapEst()`); Ridout and Linkie (2009) give the direction and no count.
overlap_switch <- 50

# How much sharper or flatter than Taylor's rule each estimator's kernel is: the multiplier of
# the concentration, c in Ridout and Linkie (2009). 1.25 for their estimator 1 is the paper's.
# For estimator 4 the paper has 1, at which the estimate's mean was 0.02 or more from the
# truth for some pair of patterns at every number of detections tried; 1.5 is the value
# data-raw/overlap_smoothing.R chose, by a rule written before it ran (peek#13, decision 19),
# and tests/testthat/test-recovery-bundle.R holds it to that run's bundle.
overlap_smooth <- c(delta1 = 1.25, delta4 = 1.5)

# The three intervals a bootstrap of the overlap can give, each from the estimate and its
# resampled estimates, as a matrix with a row for each and the columns `lower` and `upper`:
#   percentile  the resamples' quantiles
#   basic       those quantiles reflected about the estimate
#   moved       those quantiles moved by the bootstrap's own bias, the resamples' mean less the
#               estimate (the overlap package's `basic0`)
# The last two are kept inside 0 and 1. The order is from the simplest.
overlap_intervals <- function(estimate, resamples, level) {
  tail <- (1 - level) / 2
  q <- unname(stats::quantile(resamples, c(tail, 1 - tail)))
  rbind(
    percentile = c(lower = q[1], upper = q[2]),
    basic = overlap_inside(c(lower = 2 * estimate - q[2], upper = 2 * estimate - q[1])),
    moved = overlap_inside(c(lower = q[1], upper = q[2]) - (mean(resamples) - estimate))
  )
}

# The one a fit reports. Chosen by a rule written before any was measured (peek#13, decisions
# 10 and 20; `recovery_interval_choose()`, R/recovery-overlap.R): of the three, it has the
# highest lowest coverage over the standard designs. data-raw/overlap_interval.R measures them,
# and tests/testthat/test-recovery-bundle.R holds this to that run's bundle.
overlap_interval <- "moved"

# The largest concentration a sample's moments are read as, and the largest a kernel is given:
# past 1e5 R returns a scaled Bessel function of 0, and a kernel that sharp is a spike at each
# detection whatever its number.
overlap_kappa_max <- 500
overlap_nu_max <- 1e5

# A_k(kappa) = I_k(kappa) / I_0(kappa), the length of the kth trigonometric moment of a von
# Mises distribution with concentration kappa. Vectorised over both.
overlap_a <- function(kappa, k) {
  besselI(kappa, k, expon.scaled = TRUE) / besselI(kappa, 0, expon.scaled = TRUE)
}

# The concentration whose kth moment has length `r`: the root of A_k(kappa) = r, for vectors
# `r` and `k`, with k of 1, 2 or 3. A moment of no length is no concentration, and one at or
# past the length the largest concentration gives is read as that concentration. Newton's
# method from a start read off a table, every root at once, then `uniroot()` for any it has
# not settled, so the answer never rests on the quicker of the two.
#
# One step needs I_0, I_1, I_(k-1) and I_k at each root's kappa, which is orders 0 to 3: one
# call. The slope is A_k' = A_(k-1) - (k / kappa) A_k - A_k A_1.
overlap_kappa <- function(r, k) {
  out <- numeric(length(r))
  top <- overlap_kappa_table$top[k]
  out[r >= top] <- overlap_kappa_max
  # a moment shorter than this is the rounding of a sum of cosines, not a concentration
  open <- which(r > 1e-12 & r < top)
  m <- length(open)
  if (!m) return(out)
  ro <- r[open]
  ko <- k[open]
  kappa <- numeric(m)
  for (order in unique(ko)) {
    these <- which(ko == order)
    known <- overlap_kappa_table$a[[order]]
    j <- findInterval(ro[these], known, all.inside = TRUE)
    share <- (ro[these] - known[j]) / (known[j + 1] - known[j])
    at <- overlap_kappa_table$kappa
    kappa[these] <- at[j] + share * (at[j + 1] - at[j])
  }
  orders <- rep(0:3, m)
  at_k <- cbind(ko + 1L, seq_len(m))
  below_k <- cbind(ko, seq_len(m))
  settled <- rep(FALSE, m)
  for (step in 1:8) {
    b <- matrix(besselI(rep(kappa, each = 4), orders, expon.scaled = TRUE), nrow = 4)
    a <- b[at_k] / b[1, ]
    slope <- b[below_k] / b[1, ] - (ko / kappa) * a - a * b[2, ] / b[1, ]
    moved <- pmin(overlap_kappa_max, pmax(1e-10, kappa - (a - ro) / slope))
    settled <- is.finite(moved) & abs(moved - kappa) <= 1e-13 * pmax(1, kappa)
    kappa <- moved
    if (all(settled)) break
  }
  for (i in which(!settled)) {
    kappa[i] <- stats::uniroot(
      function(x) overlap_a(x, ko[i]) - ro[i], c(0, overlap_kappa_max), tol = 1e-12
    )$root
  }
  out[open] <- kappa
  out
}

# Where Newton's method starts: A_k on a grid of concentrations, for k of 1, 2 and 3, and the
# length of each moment at the largest concentration read.
overlap_kappa_table <- local({
  kappa <- c(0, exp(seq(log(1e-4), log(overlap_kappa_max), length.out = 600)))
  list(kappa = kappa, a = lapply(1:3, function(k) overlap_a(kappa, k)), top = overlap_a(overlap_kappa_max, 1:3))
})

# The concentration of the kernel for a sample of `n` times whose moments give a concentration
# of `kappa` (the largest of the three its first three moments give): Taylor's (2008) rule,
# times `smooth`. The Bessel functions are scaled, and their scales cancel.
overlap_nu <- function(n, kappa, smooth) {
  nu <- (3 * n * kappa^2 * besselI(2 * kappa, 2, expon.scaled = TRUE) /
           (4 * sqrt(pi) * besselI(kappa, 0, expon.scaled = TRUE)^2))^(2 / 5)
  min(overlap_nu_max, smooth * nu)
}

# How many terms of the series below a kernel of concentration `nu` needs: A_k falls like
# exp(-k^2 / (2 nu)), and terms under 1e-12 are left out.
overlap_terms <- function(nu) {
  max(3L, as.integer(ceiling(sqrt(2 * nu * 27.7))) + 2L)
}

# The cosines and sines of k times each detection and each time of the grid, for k up to
# `terms`: what every resample's densities are computed from. Kept in an environment, so a
# resample whose kernel needs more terms than there are adds them once, for all that follow.
overlap_basis <- function(a, b, terms, n_grid = 512) {
  basis <- new.env(parent = emptyenv())
  basis$at <- list(a = a, b = b, grid = (seq_len(n_grid) - 1) * 2 * pi / n_grid)
  basis$terms <- 0L
  basis$cos <- list(a = NULL, b = NULL, grid = NULL)
  basis$sin <- list(a = NULL, b = NULL, grid = NULL)
  overlap_basis_grow(basis, terms)
  basis
}

overlap_basis_grow <- function(basis, terms) {
  if (terms <= basis$terms) return(invisible(basis))
  if (terms * max(lengths(basis$at)) > 5e7) {
    chk::abort_chk(
      "The detections are too many and too tightly bunched for this estimate to be computed: a kernel ",
      "this sharp on this many detections needs more memory than is reasonable."
    )
  }
  k <- seq.int(basis$terms + 1L, terms)
  for (what in names(basis$at)) {
    basis$cos[[what]] <- rbind(basis$cos[[what]], cos(outer(k, basis$at[[what]])))
    basis$sin[[what]] <- rbind(basis$sin[[what]], sin(outer(k, basis$at[[what]])))
  }
  basis$terms <- terms
  invisible(basis)
}

# The weighted means of cos and sin of k times one species' detections, for every k the basis
# holds: the sample's trigonometric moments, by the weight each detection carries (1 / n each
# for the data, a resample's counts over n for a resample).
overlap_moments <- function(basis, which, weight) {
  list(cos = drop(basis$cos[[which]] %*% weight), sin = drop(basis$sin[[which]] %*% weight))
}

# Both species' kernel densities, each as a trigonometric series:
#   f(x) = (1 + 2 sum_k A_k(nu) (c_k cos kx + s_k sin kx)) / (2 pi),
# where c_k and s_k are the moments above. It is the sum of von Mises kernels of concentration
# nu, written by its Fourier coefficients, and equals it to rounding once the terms left out
# are below 1e-12. Each is returned as the series' coefficients, at the basis's length, so the
# densities at a set of times are two matrix products. The six concentrations the moments give
# are found in one call.
overlap_kernels <- function(basis, weight_a, weight_b, smooth) {
  moments <- list(a = overlap_moments(basis, "a", weight_a), b = overlap_moments(basis, "b", weight_b))
  first <- seq_len(3)
  lengths <- unlist(lapply(moments, function(m) sqrt(m$cos[first]^2 + m$sin[first]^2)), use.names = FALSE)
  kappa <- overlap_kappa(lengths, c(first, first))
  nu <- c(
    a = overlap_nu(length(basis$at$a), max(kappa[first]), smooth),
    b = overlap_nu(length(basis$at$b), max(kappa[first + 3L]), smooth)
  )
  terms <- c(a = overlap_terms(nu[["a"]]), b = overlap_terms(nu[["b"]]))
  # more terms than the basis holds: it grows, and the moments are taken again at its new length
  if (max(terms) > basis$terms) {
    overlap_basis_grow(basis, max(terms))
    moments <- list(a = overlap_moments(basis, "a", weight_a), b = overlap_moments(basis, "b", weight_b))
  }
  lapply(c(a = "a", b = "b"), function(which) {
    a <- numeric(basis$terms)
    k <- seq_len(terms[[which]])
    a[k] <- 2 * overlap_a(nu[[which]], k)
    list(cos = a * moments[[which]]$cos, sin = a * moments[[which]]$sin, nu = nu[[which]])
  })
}

# Both of those densities at the detections of `at` ("a" or "b") or at the grid: a matrix with
# a row for each species' density. The two series go through each product together.
overlap_densities_at <- function(basis, kernels, at) {
  dens <- (1 + rbind(kernels$a$cos, kernels$b$cos) %*% basis$cos[[at]] +
             rbind(kernels$a$sin, kernels$b$sin) %*% basis$sin[[at]]) / (2 * pi)
  rownames(dens) <- c("a", "b")
  dens
}

# The overlap from the weights each species' detections carry, by the estimator named:
# Ridout and Linkie's (2009) estimator 1, the area under the lower density by the trapezoidal
# rule, which on a circle is the equal-weight sum over the grid; or their estimator 4, each
# species' weighted mean of the other's density over its own, capped at 1.
overlap_estimate <- function(basis, weight_a, weight_b, estimator, smooth = overlap_smooth[[estimator]]) {
  kernels <- overlap_kernels(basis, weight_a, weight_b, smooth)
  if (estimator == "delta1") {
    on_grid <- overlap_densities_at(basis, kernels, "grid")
    return(overlap_inside(sum(pmin(on_grid["a", ], on_grid["b", ])) * 2 * pi / ncol(on_grid)))
  }
  # Read only at the detections a resample drew: a species' own density is above 0 at each of
  # those, and at one it did not draw it can be the rounding of a sum that cancels. The other
  # species' density can be that rounding anywhere, and is counted as 0 where it is below it.
  share <- function(weight, other, own) {
    drawn <- weight > 0
    ratio <- other[drawn] / own[drawn]
    ratio[ratio > 1] <- 1
    ratio[ratio < 0] <- 0
    sum(weight[drawn] * ratio)
  }
  at_a <- overlap_densities_at(basis, kernels, "a")
  at_b <- overlap_densities_at(basis, kernels, "b")
  overlap_inside((share(weight_a, at_a["b", ], at_a["a", ]) + share(weight_b, at_b["a", ], at_b["b", ])) / 2)
}

# An overlap is a share. The series a density is computed from is right to about 1e-12, so an
# estimate at 0 or 1 can come out that far past it, and is held there.
overlap_inside <- function(x) {
  pmin(1, pmax(0, x))
}

# The estimate, its bootstrap and the parts of a fit. A resample draws each species'
# detections again with replacement; it is carried as the count of times each detection was
# drawn, so the cosines and sines of the detections are computed once.
overlap_core <- function(a, b, level, nboot) {
  n_a <- length(a)
  n_b <- length(b)
  estimator <- if (min(n_a, n_b) >= overlap_switch) "delta4" else "delta1"
  smooth <- overlap_smooth[[estimator]]
  even_a <- rep(1 / n_a, n_a)
  even_b <- rep(1 / n_b, n_b)
  # three terms to read the moments from; each kernel adds the terms it needs
  basis <- overlap_basis(a, b, 3L)
  estimate <- overlap_estimate(basis, even_a, even_b, estimator)
  resamples <- vapply(seq_len(nboot), function(i) {
    overlap_estimate(
      basis, tabulate(sample.int(n_a, n_a, replace = TRUE), n_a) / n_a,
      tabulate(sample.int(n_b, n_b, replace = TRUE), n_b) / n_b, estimator
    )
  }, numeric(1))
  ends <- if (nboot) overlap_intervals(estimate, resamples, level)[overlap_interval, ] else c(NA_real_, NA_real_)
  estimates <- data.frame(
    parameter = "overlap", estimate = estimate, se = if (nboot) stats::sd(resamples) else NA_real_,
    lower = ends[[1]], upper = ends[[2]]
  )
  kernels <- overlap_kernels(basis, even_a, even_b, smooth)
  on_grid <- overlap_densities_at(basis, kernels, "grid")
  list(
    estimates = estimates,
    fitted = list(
      estimator = estimator, concentration = c(a = kernels$a$nu, b = kernels$b$nu),
      density = data.frame(time = basis$at$grid, a = unname(on_grid["a", ]), b = unname(on_grid["b", ])),
      resamples = resamples
    )
  )
}

#' @export
diag_sample.pk_overlap <- function(fit) {
  n <- c(a = length(fit$data$a), b = length(fit$data$b))
  note <- function(k) {
    if (n[[k]] >= overlap_switch) return("")
    paste0("fewer than ", overlap_switch, " detections: the estimate rests on few, and on the small-sample estimator")
  }
  rbind(
    diagnostics_row("detections_a", n[["a"]], overlap_switch, n[["a"]] >= overlap_switch, note("a")),
    diagnostics_row("detections_b", n[["b"]], overlap_switch, n[["b"]] >= overlap_switch, note("b"))
  )
}

# There is no fitted model of the detections, so no survey can be simulated from one.
#' @export
gof_skip.pk_overlap <- function(fit) {
  "the estimate has no model of the detections behind it, so there is no survey to simulate"
}
