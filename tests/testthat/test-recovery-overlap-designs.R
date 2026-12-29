# The surveys pk_fit_overlap() is measured on, without running them: the designs and the rule
# that makes one standard, as the plan fixed them (under planning/archive/, issue 13), and the
# rule that set the estimator's smoothing and the detections floor. The designs are run in
# test-recovery-overlap.R, the standard ones, and test-recovery-overlap-hard.R, the hard ones.
standard <- c("one_two_peaks", "shifted", "unequal", "high_end")
hard <- c("few", "hundred", "two_hundred", "sharp_peaks", "identical")

test_that("the designs are the ones the plan fixed, each marked standard or hard", {
  d <- peek:::recovery_designs("overlap")
  expect_identical(names(d), c(standard, hard))
  kind <- vapply(d, function(x) x$kind, "")
  expect_identical(names(kind)[kind == "standard"], standard)
  expect_identical(names(kind)[kind == "hard"], hard)
  pattern <- peek:::recovery_smoothing_overlap$patterns
  facts <- lapply(d, function(x) x$facts)
  as_planned <- function(n, a, b) list(n = n, a = a, b = b, resamples = 200)
  expect_identical(facts$one_two_peaks, as_planned(c(400, 400), pattern$night_2, pattern$dusk_even))
  expect_identical(facts$shifted, as_planned(c(400, 400), pattern$night_2, pattern$late))
  expect_identical(facts$unequal, as_planned(c(400, 800), pattern$night_2, pattern$dusk_uneven))
  expect_identical(facts$high_end, as_planned(c(400, 400), pattern$dusk_even, pattern$dusk_wide))
  expect_identical(facts$few, as_planned(c(25, 25), pattern$night_2, pattern$dusk_even))
  expect_identical(facts$hundred, as_planned(c(100, 100), pattern$dusk_even, pattern$dusk_wide))
  expect_identical(facts$two_hundred, as_planned(c(200, 200), pattern$dusk_even, pattern$dusk_wide))
  sharp <- list(mu = 2 * pi * c(5, 19) / 24, kappa = c(30, 30), weight = c(0.5, 0.5))
  expect_identical(facts$sharp_peaks, as_planned(c(400, 400), pattern$night_2, sharp))
  expect_identical(facts$identical, as_planned(c(400, 400), pattern$night_2, pattern$night_2))
  expect_false(any(vapply(unlist(facts, recursive = FALSE), is.function, logical(1))))
  # a description says what survey it is, from the facts
  expect_match(d$unequal$description, "400 and 800 detections", fixed = TRUE)
  expect_match(d$unequal$description, "peaks at 06 and 19 h, concentration 4 and 2", fixed = TRUE)
  expect_match(d$unequal$description, "true overlap 0.477", fixed = TRUE)
  expect_match(d$identical$description, "true overlap 1.000", fixed = TRUE)
})

test_that("every standard design meets the rule, and every hard one breaks it", {
  expect_identical(
    peek:::recovery_rule_overlap,
    c(detections = 400, overlap_low = 0.4, overlap_high = 0.8, peaks = 2, kappa = 5)
  )
  in_rule <- peek:::recovery_in_rule_overlap
  d <- peek:::recovery_designs("overlap")
  for (design in standard) {
    expect_identical(unname(in_rule(d[[design]]$facts)), rep(TRUE, 4), info = design)
  }
  breaks <- lapply(d[hard], function(x) names(which(!in_rule(x$facts))))
  expect_identical(breaks$few, "detections")
  expect_identical(breaks$hundred, "detections")
  expect_identical(breaks$two_hundred, "detections")
  # sharp peaks also put the truth below the range: the design is outside it twice
  expect_identical(breaks$sharp_peaks, c("overlap", "kappa"))
  expect_identical(breaks$identical, "overlap")
  # each part of the rule, at its edge
  base <- d$one_two_peaks$facts
  with <- function(...) utils::modifyList(base, list(...))
  expect_false(in_rule(with(n = c(400, 399)))[["detections"]])
  expect_false(in_rule(with(n = c(399, 800)))[["detections"]])
  expect_true(in_rule(with(n = c(400, 4000)))[["detections"]])
  expect_false(in_rule(with(b = list(mu = c(1, 3, 5), kappa = c(2, 2, 2), weight = c(0.3, 0.3, 0.4))))[["peaks"]])
  expect_false(in_rule(with(a = list(mu = 0, kappa = 5.1, weight = 1)))[["kappa"]])
  expect_true(in_rule(with(a = list(mu = 0, kappa = 5, weight = 1)))[["kappa"]])
  # the overlap of the same pattern twice is above the range, and of two that never meet below it
  expect_false(in_rule(with(b = base$a))[["overlap"]])
  expect_false(in_rule(with(b = list(mu = pi, kappa = 5, weight = 1)))[["overlap"]])
  # one standard design sits at the top of the range, where the estimate runs lowest
  top <- attr(pk_sim_overlap(2, 2, d$high_end$facts$a, d$high_end$facts$b), "truth")$overlap
  expect_gt(top, 0.79)
  expect_lt(top, 0.8)
})

test_that("a design's survey is the one its facts describe, and its target is the overlap against its truth", {
  d <- peek:::recovery_designs("overlap")
  set.seed(5)
  sim <- d$unequal$simulate()
  expect_identical(lengths(sim), c(a = 400L, b = 800L))
  truth <- attr(sim, "truth")
  expect_identical(truth$a, d$unequal$facts$a)
  expect_identical(truth$b, d$unequal$facts$b)
  set.seed(6)
  fit <- d$unequal$fit(sim)
  expect_identical(fit$n[["resamples"]], 200L)
  expect_identical(fit$fitted$estimator, "delta4")
  t <- d$unequal$targets(fit, sim)
  expect_named(t, c("parameter", "truth", "estimate", "lower", "upper"))
  expect_identical(t$parameter, "overlap")
  expect_identical(t$truth, truth$overlap)
  expect_identical(t[c("estimate", "lower", "upper")], fit$estimates[c("estimate", "lower", "upper")])
  set.seed(7)
  few <- d$few$fit(d$few$simulate())
  expect_identical(few$fitted$estimator, "delta1")
  expect_identical(few$n[["resamples"]], 200L)
})

# The rule that sets the smoothing (peek#13, decision 16), on tables made here: each line of
# it can choose, and each can fail to.
smoothing_table <- function(worst, sizes = c(100, 200, 400), smooth = c(1, 1.25, 1.5, 2), mcse = 0.001) {
  out <- expand.grid(size = sizes, smooth = smooth)
  out$worst <- as.vector(worst)
  out$mcse <- mcse
  out
}

test_that("the smoothing run's patterns, sizes and values of c are the ones written before it", {
  s <- peek:::recovery_smoothing_overlap
  expect_named(s, c("patterns", "sizes", "smooth", "range", "reps", "seed"))
  expect_named(s$patterns, c(
    "night_1", "night_2", "night_4", "late", "morning", "day", "evening", "dusk_even", "dusk_uneven", "dusk_wide"
  ))
  expect_identical(s$sizes, c(100, 200, 400))
  expect_identical(s$smooth, c(1, 1.25, 1.5, 2))
  expect_identical(s$range, c(0.4, 0.8))
  expect_identical(s$reps, 1000L)
  expect_identical(s$seed, 20261122L)
  hour <- function(h) 2 * pi * h / 24
  expect_identical(s$patterns$late, list(mu = hour(3), kappa = 1.5, weight = 1))
  expect_identical(s$patterns$dusk_uneven, list(mu = hour(c(6, 19)), kappa = c(4, 2), weight = c(0.35, 0.65)))
  expect_identical(s$patterns$dusk_wide, list(mu = hour(c(4, 20)), kappa = c(2, 2), weight = c(0.3, 0.7)))
  # each is a pattern the simulator takes, with one or two peaks no sharper than 5
  for (p in s$patterns) {
    expect_silent(pk_sim_overlap(2, 2, p, p))
    expect_true(length(p$mu) <= 2 && all(p$kappa <= 5))
  }
  # and the 45 pairs put a fair number inside the range and some outside it
  truth <- utils::combn(names(s$patterns), 2, function(k) {
    attr(pk_sim_overlap(2, 2, s$patterns[[k[1]]], s$patterns[[k[2]]]), "truth")$overlap
  })
  expect_length(truth, 45)
  inside <- truth >= 0.4 & truth <= 0.8
  expect_gte(sum(inside), 15)
  expect_gte(sum(!inside), 5)
})

test_that("the floor is the smallest size at which a c is inside there and at every larger size", {
  choose <- peek:::recovery_smoothing_choose
  #            size 100, 200, 400 for c = 1, then 1.25, 1.5, 2
  none <- smoothing_table(rep(0.03, 12))
  expect_null(choose(none))
  # inside at every size for c = 1.5 only
  t1 <- smoothing_table(c(0.03, 0.03, 0.03, 0.025, 0.025, 0.025, 0.012, 0.011, 0.010, 0.03, 0.03, 0.03))
  expect_identical(choose(t1)[c("smooth", "floor")], list(smooth = 1.5, floor = 100))
  # inside at 200 and 400 but not at 100: the floor is 200
  t2 <- smoothing_table(c(0.03, 0.03, 0.03, 0.025, 0.025, 0.025, 0.029, 0.011, 0.010, 0.03, 0.03, 0.03))
  expect_identical(choose(t2)[c("smooth", "floor")], list(smooth = 1.5, floor = 200))
  # inside at 200 but outside at 400: 200 is no floor, and 400 is
  t3 <- smoothing_table(c(0.03, 0.03, 0.03, 0.025, 0.025, 0.025, 0.029, 0.011, 0.025, 0.03, 0.03, 0.012))
  expect_identical(choose(t3)[c("smooth", "floor")], list(smooth = 2, floor = 400))
  # a cell is inside by its worst pair and two of its standard errors, not by the worst alone
  edge <- smoothing_table(c(rep(0.03, 6), 0.0185, 0.0185, 0.0185, rep(0.03, 3)), mcse = 0.001)
  expect_null(choose(edge))
  edge$mcse <- 0.0005
  expect_identical(choose(edge)$smooth, 1.5)
  # and the bar is the package's
  expect_null(choose(t1, bar = 0.005))
  expect_identical(formals(choose)$bar, quote(recovery_bar[["bias"]]))
})

test_that("among the values of c inside, the smallest worst case is taken, and a tie goes to the paper's", {
  choose <- peek:::recovery_smoothing_choose
  # c = 1.25 and c = 1.5 both inside at every size: 1.5 is clearly better
  clear <- smoothing_table(c(0.03, 0.03, 0.03, 0.017, 0.016, 0.017, 0.010, 0.009, 0.010, 0.03, 0.03, 0.03))
  expect_identical(choose(clear)[c("smooth", "floor")], list(smooth = 1.5, floor = 100))
  expect_identical(choose(clear)$worst, 0.010)
  # and the answer carries what it chose among: every c inside from the floor up, with its worst cell
  expect_identical(choose(clear)$scores, data.frame(smooth = c(1.25, 1.5), worst = c(0.017, 0.010), mcse = 0.001))
  # within two standard errors of each other: the one nearer 1
  close <- smoothing_table(c(0.03, 0.03, 0.03, 0.0115, 0.011, 0.0115, 0.010, 0.009, 0.010, 0.03, 0.03, 0.03))
  expect_identical(choose(close)[c("smooth", "floor")], list(smooth = 1.25, floor = 100))
  expect_identical(choose(close)$worst, 0.0115)
  # the score is the largest over the sizes from the floor up, not the smallest
  spike <- smoothing_table(c(0.03, 0.03, 0.03, 0.012, 0.012, 0.012, 0.002, 0.002, 0.017, 0.03, 0.03, 0.03))
  expect_identical(choose(spike)$smooth, 1.25)
  # the paper's own value is taken where it is inside and nothing is clearly better
  paper <- smoothing_table(c(0.012, 0.012, 0.012, 0.011, 0.011, 0.011, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03))
  expect_identical(choose(paper)$smooth, 1)
})

# The rule that chooses the interval (peek#13, decision 10), on tables made here.
interval_table <- function(percentile, basic, moved, mcse = 0.006) {
  designs <- paste0("d", seq_along(percentile))
  data.frame(
    design = rep(designs, 3), interval = rep(c("percentile", "basic", "moved"), each = length(designs)),
    coverage = c(percentile, basic, moved), mcse = mcse
  )
}

test_that("the interval kept covers the bar on every standard design, and has the highest lowest coverage", {
  choose <- peek:::recovery_interval_choose
  # as first measured: the percentile interval misses on one design, the basic on three
  measured <- interval_table(
    c(0.936, 0.935, 0.932, 0.814), c(0.892, 0.892, 0.897, 0.924), c(0.917, 0.928, 0.923, 0.921)
  )
  expect_identical(choose(measured), list(interval = "moved", coverage = 0.917, mcse = 0.006))
  # an interval below the bar on one design is out, however well it covers the rest
  one_miss <- interval_table(c(0.96, 0.96, 0.96, 0.89), c(0.91, 0.91, 0.91, 0.91), c(0.85, 0.85, 0.85, 0.85))
  expect_identical(choose(one_miss)$interval, "basic")
  # none at the bar on every design: no choice
  expect_null(choose(interval_table(c(0.95, 0.89), c(0.89, 0.95), c(0.89, 0.89))))
  # the highest lowest coverage wins where it is clear of the rest
  clear <- interval_table(c(0.91, 0.91), c(0.95, 0.96), c(0.92, 0.93))
  expect_identical(choose(clear)$interval, "basic")
  # within two standard errors of each other, the simplest in the running
  close <- interval_table(c(0.925, 0.93), c(0.93, 0.94), c(0.935, 0.94))
  expect_identical(choose(close)$interval, "percentile")
  # and a simpler one that is tied but below the bar is not in the running
  tied_out <- interval_table(c(0.899, 0.95), c(0.905, 0.95), c(0.91, 0.95))
  expect_identical(choose(tied_out)$interval, "basic")
  # the bar is the package's
  expect_null(choose(measured, bar = 0.95))
  expect_identical(formals(choose)$bar, quote(recovery_bar[["coverage"]]))
  expect_identical(eval(formals(choose)$order), rownames(peek:::overlap_intervals(0.5, c(0.4, 0.5, 0.6), 0.95)))
})

test_that("the run that chooses the interval is as written", {
  expect_identical(
    peek:::recovery_interval_overlap,
    list(reps = 2000L, seed = 20261124L, check = list(design = "one_two_peaks", resamples = 999L, reps = 1000L))
  )
  expect_true(peek:::recovery_interval_overlap$check$design %in% standard)
})
