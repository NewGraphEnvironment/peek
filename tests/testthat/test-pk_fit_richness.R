# The estimators written out here from the papers, so the tests do not read iNEXT's code or
# the package's. Colwell et al. (2012), eq. 21 and 22: the species observed, plus the species
# seen once squared over twice those seen twice, by (T - 1) / T for T units; and where none
# was seen twice, the species seen once times one fewer, over 2. Chao (1987): the variance,
# with the same factor on each term, and (eq. 12) an interval that takes the species not seen
# as log-normal. Chao et al. (2014), table 2: the sample coverage of T units.
skip_if_not_installed("iNEXT")

counts_of <- function(y) {
  seen <- rowSums(y)
  seen <- seen[seen > 0]
  list(units = ncol(y), observed = length(seen), incidences = sum(seen), once = sum(seen == 1), twice = sum(seen == 2))
}
chao2_by_hand <- function(y, level = 0.95) {
  n <- counts_of(y)
  k <- (n$units - 1) / n$units
  if (n$once > 0 && n$twice > 0) {
    r <- n$once / n$twice
    unseen <- k * n$once^2 / (2 * n$twice)
    variance <- n$twice * (k * r^2 / 2 + k^2 * r^3 + k^2 * r^4 / 4)
  } else if (n$once > 1) {
    unseen <- k * n$once * (n$once - 1) / 2
    variance <- NA_real_
  } else {
    return(c(estimate = n$observed, se = NA_real_, lower = NA_real_, upper = NA_real_))
  }
  spread <- exp(stats::qnorm(1 - (1 - level) / 2) * sqrt(log(1 + variance / unseen^2)))
  c(estimate = n$observed + unseen, se = sqrt(variance), lower = n$observed + unseen / spread,
    upper = n$observed + unseen * spread)
}
coverage_by_hand <- function(y) {
  n <- counts_of(y)
  if (n$once == 0) return(1)
  if (n$twice == 0) {
    # with none seen twice, the unseen species are counted by eq. 22
    unseen <- (n$units - 1) / n$units * n$once * (n$once - 1) / 2
    return(1 - n$once / n$incidences * n$units * unseen / (n$units * unseen + n$once))
  }
  1 - n$once / n$incidences * (n$units - 1) * n$once / ((n$units - 1) * n$once + 2 * n$twice)
}
# A survey in which each species was detected in the number of units given: the first units.
detected_in <- function(units_each, n_unit) {
  y <- t(vapply(units_each, function(k) as.integer(seq_len(n_unit) <= k), integer(n_unit)))
  storage.mode(y) <- "integer"
  y
}
survey <- function(seed, n_species = 25, n_site = 50, p = c(rep(0.4, 5), rep(0.02, 20))) {
  set.seed(seed)
  pk_sim_richness(n_species, n_site, p = p)
}

test_that("a fit is a pk_fit with richness and coverage, iNEXT's intervals, and no likelihood", {
  y <- survey(1)
  set.seed(2)
  fit <- pk_fit_richness(y)
  expect_s3_class(fit, c("pk_richness", "pk_fit"), exact = TRUE)
  expect_identical(fit$model, "richness")
  expect_identical(fit$backend, c(package = "iNEXT", version = as.character(utils::packageVersion("iNEXT"))))
  expect_named(fit$estimates, c("parameter", "estimate", "se", "lower", "upper"))
  expect_identical(fit$estimates$parameter, c("richness", "coverage"))
  n <- counts_of(y)
  expect_identical(fit$n, c(species = n$observed, units = 50L, incidences = as.integer(n$incidences), resamples = 50L))
  # the survey missed some species, so there is something to estimate
  expect_lt(n$observed, 25L)
  est <- fit$estimates
  expect_gte(est$estimate[1], n$observed)
  expect_true(est$lower[1] < est$estimate[1] && est$estimate[1] < est$upper[1])
  # the interval never starts below the species observed
  expect_gte(est$lower[1], n$observed)
  expect_true(est$estimate[2] > 0 && est$estimate[2] < 1)
  expect_true(est$lower[2] < est$estimate[2] && est$estimate[2] <= est$upper[2])
  expect_false(anyNA(est[c("se", "lower", "upper")]))
  expect_identical(fit$level, 0.95)
  expect_identical(fit$loglik, NA_real_)
  expect_identical(fit$aic, NA_real_)
  expect_null(fit$vcov)
  expect_identical(nrow(fit$coefficients), 0L)
  expect_identical(fit$designs, list())
  expect_identical(fit$states, list())
  # the data as fitted: the matrix, with nothing that says what it was simulated from
  expect_identical(fit$data, list(y = matrix(as.integer(y), nrow(y), ncol(y))))
  expect_error(predict(fit), "nothing to predict", fixed = TRUE)
  # what the estimate was computed from
  expect_named(fit$fitted, c("incidences", "once", "twice"))
  expect_identical(fit$fitted$incidences, as.integer(rowSums(y)[rowSums(y) > 0]))
  expect_identical(fit$fitted$once, n$once)
  expect_identical(fit$fitted$twice, n$twice)
  expect_output(print(fit), "<pk_fit> richness, fitted with iNEXT", fixed = TRUE)
})

test_that("richness is the papers' estimator, in each of its three forms", {
  # species seen once and twice: 4 once, 2 twice, of 9 observed in 20 units
  y <- detected_in(c(1, 1, 1, 1, 2, 2, 5, 9, 14), 20)
  by_hand <- chao2_by_hand(y)
  expect_equal(unname(by_hand[["estimate"]]), 9 + 19 / 20 * 16 / 4)
  est <- pk_fit_richness(y, nboot = 0)$estimates[1, ]
  # iNEXT rounds what it returns to 3 decimals
  expect_equal(est$estimate, by_hand[["estimate"]], tolerance = 1e-4)
  expect_equal(est$se, by_hand[["se"]], tolerance = 1e-4)
  expect_equal(est$lower, by_hand[["lower"]], tolerance = 1e-4)
  expect_equal(est$upper, by_hand[["upper"]], tolerance = 1e-4)
  # Chao's (1987) variance has no factor for the units: iNEXT's is between it by the factor
  # and by the factor squared
  r <- 4 / 2
  plain <- 2 * (r^2 / 2 + r^3 + r^4 / 4)
  expect_true(est$se^2 < plain * 19 / 20 && est$se^2 > plain * (19 / 20)^2)

  # none seen twice: 3 once, so 3 * 2 / 2 unseen, by 19 / 20
  y <- detected_in(c(1, 1, 1, 4, 6, 10), 20)
  est <- pk_fit_richness(y, nboot = 0)$estimates[1, ]
  expect_equal(est$estimate, 6 + 19 / 20 * 3, tolerance = 1e-4)
  expect_equal(est$estimate, chao2_by_hand(y)[["estimate"]], tolerance = 1e-4)
  expect_gte(est$lower, 6)
  expect_gt(est$upper, est$estimate)

  # none seen once: nothing says a species was missed, and the estimate is the count observed
  y <- detected_in(c(2, 3, 3, 8, 12), 20)
  est <- pk_fit_richness(y, nboot = 0)$estimates[1, ]
  expect_identical(est$estimate, 5)
  expect_gte(est$lower, 5)
  # one seen once and none twice: the same
  y <- detected_in(c(1, 3, 3, 8, 12), 20)
  expect_identical(pk_fit_richness(y, nboot = 0)$estimates$estimate[1], 5)
})

test_that("richness and coverage are iNEXT's own numbers", {
  for (seed in 3:6) {
    y <- survey(seed)
    seen <- rowSums(y)
    freq <- c(ncol(y), seen[seen > 0])
    fit <- pk_fit_richness(y, nboot = 0)
    theirs <- iNEXT::ChaoRichness(freq, datatype = "incidence_freq")
    expect_identical(fit$estimates$estimate[1], theirs[[2]], info = seed)
    expect_identical(fit$estimates$se[1], theirs[[3]], info = seed)
    expect_identical(fit$estimates$lower[1], theirs[[4]], info = seed)
    expect_identical(fit$estimates$upper[1], theirs[[5]], info = seed)
    info <- iNEXT::DataInfo(freq, datatype = "incidence_freq")
    # DataInfo() rounds coverage to 4 decimals; the fit keeps what iNEXT() returns
    expect_equal(round(fit$estimates$estimate[2], 4), info$SC, tolerance = 1e-12, info = seed)
    expect_identical(fit$fitted$once, as.integer(info$Q1), info = seed)
    expect_identical(fit$fitted$twice, as.integer(info$Q2), info = seed)
    expect_equal(fit$estimates$estimate[2], coverage_by_hand(y), tolerance = 1e-12, info = seed)
  }
})

test_that("coverage is the paper's estimator, with and without a species seen twice", {
  y <- detected_in(c(1, 1, 1, 1, 2, 2, 5, 9, 14), 20)
  # 4 seen once of 36 incidences, by 19 * 4 / (19 * 4 + 2 * 2)
  expect_equal(pk_fit_richness(y, nboot = 0)$estimates$estimate[2], 1 - 4 / 36 * 76 / 80, tolerance = 1e-12)
  y <- detected_in(c(1, 1, 1, 4, 6, 10), 20)
  expect_equal(pk_fit_richness(y, nboot = 0)$estimates$estimate[2], coverage_by_hand(y), tolerance = 1e-12)
  # none seen once: the species detected are taken to carry every detection
  y <- detected_in(c(2, 3, 3, 8, 12), 20)
  expect_identical(pk_fit_richness(y, nboot = 0)$estimates$estimate[2], 1)
})

test_that("the level asked for sets both intervals", {
  y <- survey(7)
  set.seed(8)
  wide <- pk_fit_richness(y, level = 0.95)
  set.seed(8)
  narrow <- pk_fit_richness(y, level = 0.8)
  expect_identical(narrow$level, 0.8)
  expect_identical(narrow$estimates$estimate, wide$estimates$estimate)
  expect_identical(narrow$estimates$se[1], wide$estimates$se[1])
  by_hand <- chao2_by_hand(y, level = 0.8)
  expect_equal(narrow$estimates$lower[1], by_hand[["lower"]], tolerance = 1e-4)
  expect_equal(narrow$estimates$upper[1], by_hand[["upper"]], tolerance = 1e-4)
  expect_gt(narrow$estimates$lower[1], wide$estimates$lower[1])
  expect_lt(narrow$estimates$upper[1], wide$estimates$upper[1])
  # coverage: the estimate less the level's normal quantile times the standard error
  for (fit in list(wide, narrow)) {
    z <- stats::qnorm(1 - (1 - fit$level) / 2)
    cov <- fit$estimates[2, ]
    expect_equal(cov$lower, cov$estimate - z * cov$se, tolerance = 1e-10)
    expect_equal(cov$upper, min(1, cov$estimate + z * cov$se), tolerance = 1e-10)
  }
  expect_equal(narrow$estimates$se[2], wide$estimates$se[2], tolerance = 1e-10)
})

test_that("with no resamples coverage has its estimate and no interval, and richness keeps its own", {
  y <- survey(9)
  fit <- pk_fit_richness(y, nboot = 0)
  expect_identical(fit$n[["resamples"]], 0L)
  expect_false(is.na(fit$estimates$estimate[2]))
  expect_identical(unlist(fit$estimates[2, c("se", "lower", "upper")], use.names = FALSE), rep(NA_real_, 3))
  expect_false(anyNA(fit$estimates[1, ]))
  set.seed(10)
  drawn <- pk_fit_richness(y, nboot = 50)
  expect_identical(drawn$estimates[1, ], fit$estimates[1, ])
  expect_identical(drawn$estimates$estimate[2], fit$estimates$estimate[2])
})

test_that("a seed gives the same coverage interval, and the resamples touch nothing else", {
  y <- survey(11)
  set.seed(12)
  a <- pk_fit_richness(y)
  set.seed(12)
  b <- pk_fit_richness(y)
  expect_identical(a$estimates, b$estimates)
  set.seed(13)
  other <- pk_fit_richness(y)
  expect_false(identical(other$estimates$se[2], a$estimates$se[2]))
  expect_identical(other$estimates[1, ], a$estimates[1, ])
  expect_identical(other$estimates$estimate[2], a$estimates$estimate[2])
  # more resamples is another interval, of much the same width
  set.seed(12)
  more <- pk_fit_richness(y, nboot = 400)
  expect_identical(more$n[["resamples"]], 400L)
  expect_lt(abs(more$estimates$se[2] / a$estimates$se[2] - 1), 0.5)
})

test_that("a species never detected is not a species observed, whatever rows the matrix has", {
  y <- survey(14)
  seen <- rowSums(y) > 0
  expect_false(all(seen))
  set.seed(15)
  whole <- pk_fit_richness(y)
  set.seed(15)
  trimmed <- pk_fit_richness(y[seen, ])
  expect_identical(whole$estimates, trimmed$estimates)
  expect_identical(whole$n, trimmed$n)
  expect_identical(whole$diagnostics, trimmed$diagnostics)
  # the order of the species and of the units changes nothing either
  set.seed(15)
  shuffled <- pk_fit_richness(y[rev(seq_len(nrow(y))), rev(seq_len(ncol(y)))])
  expect_identical(shuffled$estimates, whole$estimates)
})

test_that("a matrix of TRUE and FALSE, or of 0 and 1 as doubles, is the same survey", {
  y <- survey(16)
  fit <- pk_fit_richness(y, nboot = 0)
  expect_identical(pk_fit_richness(y == 1L, nboot = 0)$estimates, fit$estimates)
  expect_identical(pk_fit_richness(y + 0, nboot = 0)$estimates, fit$estimates)
  expect_identical(pk_fit_richness(y == 1L, nboot = 0)$data, fit$data)
  # species' names are kept with their counts
  rownames(y) <- paste0("sp", seq_len(nrow(y)))
  named <- pk_fit_richness(y, nboot = 0)
  expect_identical(names(named$fitted$incidences), rownames(y)[rowSums(y) > 0])
  expect_identical(named$estimates, fit$estimates)
})

test_that("a matrix that is no survey is refused, with what is wrong", {
  y <- survey(17)
  fit <- function(y, ...) pk_fit_richness(y, nboot = 0, ...)
  expect_error(fit(as.data.frame(y)), "species x units matrix", fixed = TRUE)
  expect_error(fit(y[, 1]), "species x units matrix", fixed = TRUE)
  expect_error(fit(array(0L, c(2, 3, 2))), "species x units matrix", fixed = TRUE)
  chr <- y
  storage.mode(chr) <- "character"
  expect_error(fit(chr), "only 0 and 1", fixed = TRUE)
  unknown <- y
  unknown[2, 3] <- NA
  expect_error(fit(unknown), "has a missing value", fixed = TRUE)
  expect_error(fit(unknown), "could not assess", fixed = TRUE)
  counts <- y
  counts[which(y == 1L)[1]] <- 2L
  expect_error(fit(counts), "only 0 and 1", fixed = TRUE)
  expect_error(fit(y + 0.5), "only 0 and 1", fixed = TRUE)
  expect_error(fit(-y), "only 0 and 1", fixed = TRUE)
  expect_error(fit(y[, 1, drop = FALSE]), "at least two units", fixed = TRUE)
  expect_error(fit(y[, 0, drop = FALSE]), "at least two units", fixed = TRUE)
  expect_error(fit(y * 0L), "No species was detected", fixed = TRUE)
  expect_error(fit(y[0, , drop = FALSE]), "No species was detected", fixed = TRUE)
  expect_error(fit(y, level = 1), "`level`", fixed = TRUE)
  expect_error(fit(y, level = 0), "`level`", fixed = TRUE)
  expect_error(pk_fit_richness(y, nboot = -1), "`nboot`", fixed = TRUE)
  expect_error(pk_fit_richness(y, nboot = 2.5), "`nboot`", fixed = TRUE)
  expect_error(pk_fit_richness(y, nboot = 1), "`nboot` must be 0, or at least 2", fixed = TRUE)
  expect_error(pk_fit_richness(y, nboot = 3e9), "`nboot`", fixed = TRUE)
})

test_that("one species observed has an estimate, and coverage has no interval to give", {
  y <- detected_in(c(3), 10)
  fit <- suppressWarnings(pk_fit_richness(y, nboot = 50))
  expect_identical(fit$estimates$estimate, c(1, 1))
  expect_true(all(is.na(fit$estimates[2, c("se", "lower", "upper")])))
})

test_that("where iNEXT's variance is not a number, richness has its estimate and no interval", {
  # every species detected in 3 of 4 units: iNEXT returns NaN for the standard error and both ends
  y <- detected_in(rep(3, 30), 4)
  theirs <- suppressWarnings(iNEXT::ChaoRichness(c(4, rep(3, 30)), datatype = "incidence_freq"))
  expect_true(is.nan(theirs[[3]]))
  expect_no_warning(fit <- pk_fit_richness(y, nboot = 0))
  expect_identical(fit$estimates$estimate[1], 30)
  expect_identical(unlist(fit$estimates[1, c("se", "lower", "upper")], use.names = FALSE), rep(NA_real_, 3))
  expect_identical(fit$estimates$estimate[2], 1)
})

test_that("without iNEXT the fit says which package it needs", {
  local_mocked_bindings(check_backend = function(package) stop("asked for ", package))
  expect_error(pk_fit_richness(survey(18), nboot = 0), "asked for iNEXT", fixed = TRUE)
  # and the question is put before the survey is read, so a bad survey does not hide it
  expect_error(pk_fit_richness("not a survey", nboot = 0), "asked for iNEXT", fixed = TRUE)
})

test_that("the checks say how complete the survey is and what the estimate rests on", {
  # 4 species seen once and 2 twice: coverage 1 - 4 / 36 * 76 / 80, under the floor of 0.9
  y <- detected_in(c(1, 1, 1, 1, 2, 2, 5, 9, 14), 20)
  fit <- pk_fit_richness(y, nboot = 0)
  d <- fit$diagnostics
  expect_named(d, diag_cols)
  expect_identical(d$check, c("optimiser", "hessian", "standard_errors", "coverage", "seen_once", "seen_twice", "gof"))
  # no search, so nothing converged or failed to, and nothing sits where a search stopped
  expect_identical(d$pass[1:3], rep(NA, 3))
  expect_true(all(grepl("^not run: the estimate is computed from the data", d$note[1:3])))
  expect_false("boundary" %in% d$check)
  expect_equal(d$value[4], 1 - 4 / 36 * 76 / 80, tolerance = 1e-12)
  expect_identical(d$limit[4], 0.9)
  expect_identical(d$pass[4], FALSE)
  expect_match(d$note[4], "under 0.9", fixed = TRUE)
  expect_identical(d$value[5:6], c(4, 2))
  expect_identical(d$limit[5:6], c(1, 1))
  expect_identical(d$pass[5:6], c(TRUE, TRUE))
  expect_identical(d$note[5:6], c("", ""))
  expect_identical(pk_diag_sample(fit), d[4:6, ], ignore_attr = TRUE)
  # no fitted detection probabilities, so no survey to simulate
  expect_identical(d$pass[7], NA)
  expect_match(d$note[7], "not run: the estimate fits no detection probability", fixed = TRUE)

  # a fuller survey: coverage at or above the floor
  y <- detected_in(c(1, 2, 2, 9, 12, 14, 15, 18), 20)
  d <- pk_fit_richness(y, nboot = 0)$diagnostics
  expect_gte(d$value[4], 0.9)
  expect_identical(d$pass[4:6], c(TRUE, TRUE, TRUE))
  expect_identical(d$note[4], "")

  # none seen twice: the estimate rests on the species seen once alone
  y <- detected_in(c(1, 1, 1, 4, 6, 10), 20)
  d <- pk_fit_richness(y, nboot = 0)$diagnostics
  expect_identical(d$value[6], 0)
  expect_identical(d$pass[6], FALSE)
  expect_match(d$note[6], "no species was detected in exactly two units", fixed = TRUE)
  expect_identical(d$pass[5], TRUE)

  # none seen once: nothing in the data says a species was missed
  y <- detected_in(c(2, 3, 3, 8, 12), 20)
  d <- pk_fit_richness(y, nboot = 0)$diagnostics
  expect_identical(d$value[5], 0)
  expect_identical(d$pass[5], FALSE)
  expect_match(d$note[5], "no species was detected in exactly one unit", fixed = TRUE)
  # the floor is exact: a coverage of 0.9 passes
  expect_identical(peek:::richness_floor, c(coverage = 0.9, seen_once = 1, seen_twice = 1))
})
