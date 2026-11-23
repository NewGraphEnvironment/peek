#' Simulate two species' detection times from known activity patterns
#'
#' Draws the times of day at which two species were detected, such as by camera traps, where
#' the truth is known: each species' pattern of activity through the day, and how much the two
#' patterns overlap. Fit the result with [pk_fit_overlap()] to see how close an estimate comes
#' to the overlap you put in, for a number of detections like your own.
#'
#' A time of day is an angle in radians: 0 is midnight, `pi` is noon, and `2 * pi` is midnight
#' again, so 23:00 and 01:00 are two hours apart. A pattern is one or more peaks of activity.
#' Each peak is a von Mises distribution, the circle's counterpart of the normal: `mu` is the
#' time of day of the peak and `kappa` its concentration, where 0 is activity spread evenly
#' over the day and a larger value is a sharper peak. With several peaks, `weight` is the share
#' of detections that belongs to each.
#'
#' The true overlap is the coefficient of overlapping (Ridout and Linkie 2009): the area under
#' the lower of the two patterns' densities at every time of day. It is 1 where the patterns
#' are the same and 0 where the species are never active at the same time. It is computed from
#' the patterns, not from the detections drawn, by the trapezoidal rule on 65,536 equally
#' spaced times of day, as 1 less half the area between the two densities, which is the same
#' area.
#'
#' @param n_a,n_b Number of detections of each species.
#' @param a,b The activity pattern of each species: a list with `mu`, the time of day of each
#'   peak in radians, `kappa`, the concentration of each peak (0 or more), and, for more than
#'   one peak, `weight`, the share of detections in each peak, summing to 1.
#'
#' @return A list of two numeric vectors, `a` and `b`: the detection times of each species in
#'   radians, from 0 up to but not including `2 * pi`. Its `truth` attribute is a list of the
#'   values the survey was drawn from: `overlap`, and the patterns `a` and `b` as given, each
#'   with its `weight`.
#'
#' @references
#' Best, D. J. and Fisher, N. I. (1979). Efficient simulation of the von Mises distribution.
#' *Applied Statistics* 28, 152-157. \doi{10.2307/2346732}
#'
#' Ridout, M. S. and Linkie, M. (2009). Estimating overlap of daily activity patterns from
#' camera trap data. *Journal of Agricultural, Biological, and Environmental Statistics* 14,
#' 322-337. \doi{10.1198/jabes.2009.08038}
#'
#' @seealso [pk_fit_overlap()]
#' @export
#' @examples
#' set.seed(1)
#' # one species active around midnight, the other at dawn and dusk (05:00 and 19:00)
#' night <- list(mu = 0, kappa = 2)
#' dusk <- list(mu = 2 * pi * c(5, 19) / 24, kappa = c(3, 3), weight = c(0.5, 0.5))
#' y <- pk_sim_overlap(n_a = 100, n_b = 100, a = night, b = dusk)
#'
#' # the first detections of each species, as hours of the day
#' round(head(y$a) * 24 / (2 * pi), 1)
#' round(head(y$b) * 24 / (2 * pi), 1)
#'
#' # the overlap the two patterns have
#' attr(y, "truth")$overlap
pk_sim_overlap <- function(n_a, n_b, a, b) {
  chk::chk_whole_number(n_a)
  chk::chk_gt(n_a)
  chk::chk_lte(n_a, .Machine$integer.max)
  chk::chk_whole_number(n_b)
  chk::chk_gt(n_b)
  chk::chk_lte(n_b, .Machine$integer.max)
  a <- overlap_pattern(a, "a")
  b <- overlap_pattern(b, "b")
  truth <- overlap_true(a, b)
  y <- list(
    a = overlap_draw(as.integer(round(n_a)), a),
    b = overlap_draw(as.integer(round(n_b)), b)
  )
  attr(y, "truth") <- list(overlap = truth, a = a, b = b)
  y
}

# A pattern, checked: `mu` and `kappa` of the same length, one or more peaks, and a `weight`
# for each that sums to 1 (taken as 1 where there is one peak and none is given).
overlap_pattern <- function(x, x_name) {
  bad <- function(...) chk::abort_chk("`", x_name, "` ", ...)
  if (!is.list(x) || is.data.frame(x) || is.null(names(x))) {
    bad("must be a list with `mu`, `kappa` and, for more than one peak, `weight`.")
  }
  extra <- setdiff(names(x), c("mu", "kappa", "weight"))
  if (length(extra) || !all(c("mu", "kappa") %in% names(x))) {
    bad("must be a list with `mu`, `kappa` and, for more than one peak, `weight`, and nothing else.")
  }
  mu <- x$mu
  kappa <- x$kappa
  if (!is.numeric(mu) || !length(mu) || !all(is.finite(mu))) {
    bad("needs a time of day in radians for each peak, in `mu`.")
  }
  if (!is.numeric(kappa) || length(kappa) != length(mu) || !all(is.finite(kappa)) || any(kappa < 0)) {
    bad("needs a concentration, 0 or more, for each of its ", length(mu), " peaks, in `kappa`.")
  }
  weight <- x$weight
  if (is.null(weight)) {
    if (length(mu) > 1) bad("has ", length(mu), " peaks, so it needs the share of detections in each, in `weight`.")
    weight <- 1
  }
  if (!is.numeric(weight) || length(weight) != length(mu) || !all(is.finite(weight)) || any(weight <= 0) ||
        abs(sum(weight) - 1) > 1e-8) {
    bad("needs a share above 0 for each of its ", length(mu), " peaks, in `weight`, summing to 1.")
  }
  list(mu = as.numeric(mu), kappa = as.numeric(kappa), weight = as.numeric(weight))
}

# The von Mises density at `x`, for a peak at `mu` with concentration `kappa`. The Bessel
# function is taken scaled, so a sharp peak does not overflow.
overlap_dvm <- function(x, mu, kappa) {
  exp(kappa * (cos(x - mu) - 1)) / (2 * pi * besselI(kappa, 0, expon.scaled = TRUE))
}

# A pattern's density at `x`: its peaks, each in its share.
overlap_density <- function(x, pattern) {
  out <- numeric(length(x))
  for (j in seq_along(pattern$mu)) {
    out <- out + pattern$weight[j] * overlap_dvm(x, pattern$mu[j], pattern$kappa[j])
  }
  out
}

# The coefficient of overlapping of two patterns: the area under the lower density, taken as
# 1 less half the area between the two, which is the same area for two densities and is
# exactly 1 for a pattern against itself, where a sum of the lower density is 1 only to
# rounding. On a circle the trapezoidal rule is the sum over equally spaced points. A peak too sharp for the
# grid to see gives a density that does not sum to 1, and one past about 1e5 has a Bessel
# function R returns as 0, so a density with no value: both are refused.
overlap_true <- function(a, b, n_grid = 2^16) {
  x <- (seq_len(n_grid) - 1) * 2 * pi / n_grid
  step <- 2 * pi / n_grid
  f <- overlap_density(x, a)
  g <- overlap_density(x, b)
  sums_to_one <- function(d) isTRUE(abs(sum(d) * step - 1) <= 1e-8)
  if (!sums_to_one(f) || !sums_to_one(g)) {
    chk::abort_chk("A peak is too sharp for the true overlap to be computed: lower its `kappa`.")
  }
  max(0, 1 - sum(abs(f - g)) * step / 2)
}

# `n` times of day from a pattern: each detection belongs to one peak, by the shares.
overlap_draw <- function(n, pattern) {
  peaks <- length(pattern$mu)
  peak <- if (peaks == 1) rep(1L, n) else sample.int(peaks, n, replace = TRUE, prob = pattern$weight)
  x <- numeric(n)
  for (j in seq_len(peaks)) {
    here <- peak == j
    x[here] <- overlap_rvm(sum(here), pattern$mu[j], pattern$kappa[j])
  }
  x
}

# `n` draws from a von Mises distribution, in [0, 2 pi), by the rejection sampler of Best and
# Fisher (1979): a wrapped Cauchy envelope, accepted by their two tests. A concentration too
# small for the envelope's constants to be told from their limit is drawn as uniform.
overlap_rvm <- function(n, mu, kappa) {
  if (!n) return(numeric())
  if (kappa < 1e-6) return(stats::runif(n, 0, 2 * pi))
  tau <- 1 + sqrt(1 + 4 * kappa^2)
  rho <- (tau - sqrt(2 * tau)) / (2 * kappa)
  r <- (1 + rho^2) / (2 * rho)
  out <- numeric(n)
  left <- seq_len(n)
  while (length(left)) {
    m <- length(left)
    u1 <- stats::runif(m)
    u2 <- stats::runif(m)
    u3 <- stats::runif(m)
    z <- cos(pi * u1)
    f <- (1 + r * z) / (r + z)
    k <- kappa * (r - f)
    keep <- k * (2 - k) - u2 > 0 | log(k / u2) + 1 - k >= 0
    # rounding can leave `f` a hair outside [-1, 1], where acos() has no value
    angle <- acos(pmin(1, pmax(-1, f[keep])))
    out[left[keep]] <- ifelse(u3[keep] > 0.5, angle, -angle) + mu
    left <- left[!keep]
  }
  out <- out %% (2 * pi)
  # the remainder of a value a hair below a multiple of 2 pi can round up to 2 pi itself
  out[out >= 2 * pi] <- 0
  out
}
