# Does pk_fit_overlap() recover the overlap two activity patterns were simulated with? Each
# design is run live, 1,000 seeded surveys of 200 resamples each, on every check. The rule that
# makes a design standard was written at peek#13's plan gate but for its detections floor,
# which the smoothing run set by a rule written before that run; the designs were fixed after
# it and before any recovery run of the package's code (under planning/archive/). The numbers
# the hard cases assert are from the first run of them (2026-11-22), each well inside what is
# asserted. research/recovery.md has the 2,000-replicate run, which uses another seed.
#
# These take about ten minutes. They are skipped on CRAN and run everywhere else, CI included.
run_design <- function(design) {
  peek:::recovery_run("overlap", design, reps = 1000, seed = 20261123)
}
flag_share <- function(run, check) {
  out <- run$flags$share[run$flags$check == check]
  if (length(out)) out else 0
}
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

for (design in standard) {
  test_that(paste("the", design, "design recovers the overlap to the bar, with no error and no flag"), {
    skip_on_cran()
    r <- run_design(design)
    expect_identical(r$errors, 0L)
    s <- r$summary
    expect_identical(s$parameter, "overlap")
    shown <- paste(design, round(s$bias, 4), round(s$coverage, 3))
    # measured on the first run: the mean 0.0116, 0.0066 and 0.0106 above the truth and, at the
    # top of the range, 0.0143 below it; coverage 0.917, 0.928, 0.923 and 0.921
    expect_true(peek:::recovery_meets_bar(s), info = shown)
    # the checks that ran are the two counts of detections, and neither failed on any survey;
    # the rest were not run on any fit, which is not a share of 0
    expect_identical(flag_share(r, "any"), 0)
    expect_identical(r$flags$ran[r$flags$check %in% c("detections_a", "detections_b")], c(1000L, 1000L))
    not_run <- r$flags[r$flags$check %in% c("optimiser", "hessian", "standard_errors", "gof"), ]
    expect_identical(not_run$ran, rep(0L, 4))
    expect_true(all(is.na(not_run$share)))
    expect_null(r$states)
  })
}

test_that("with 25 detections of each the estimate is three times as loose, and every fit is flagged", {
  skip_on_cran()
  r <- run_design("few")
  expect_identical(r$errors, 0L)
  # the sample check fails for both species on every survey
  expect_identical(flag_share(r, "detections_a"), 1)
  expect_identical(flag_share(r, "detections_b"), 1)
  expect_identical(flag_share(r, "any"), 1)
  s <- r$summary
  expect_identical(s$n_rest, 0L)
  # measured: the mean 0.0189 above the truth, with a Monte Carlo error of 0.0031, so within
  # the bar's distance and not told from its edge; coverage 0.916
  expect_lt(abs(s$bias), 0.03)
  expect_gte(s$coverage, 0.88)
  # the estimates' own spread is 0.098, against 0.028 at 400 detections of the same patterns
  expect_gt(s$mcse * sqrt(s$n), 0.08)
})

test_that("below the floor, near the top of the range, the estimate runs low and no check says so", {
  skip_on_cran()
  # the pair that keeps 200 detections out of the standard range, at 100 and at 200
  for (design in c("hundred", "two_hundred")) {
    r <- run_design(design)
    expect_identical(r$errors, 0L, info = design)
    s <- r$summary
    # measured: 0.0414 below the truth at 100 detections (coverage 0.872) and 0.0248 below at
    # 200 (coverage 0.901), each more than 4 Monte Carlo errors past the bar
    expect_lt(s$bias, -0.02 - 4 * s$mcse)
    expect_false(peek:::recovery_meets_bar(s), info = design)
    expect_identical(flag_share(r, "any"), 0, info = design)
  }
})

test_that("sharp peaks outside the range are recovered about as well as inside it", {
  skip_on_cran()
  r <- run_design("sharp_peaks")
  expect_identical(r$errors, 0L)
  s <- r$summary
  # measured: the mean 0.0085 above a truth of 0.221, coverage 0.914. The kernel is as sharp
  # as the peaks need: nothing in the estimate breaks, though the design is outside the rule
  expect_gt(s$bias, 0)
  expect_lt(s$bias, 0.015)
  expect_gte(s$coverage, 0.88)
  expect_identical(flag_share(r, "any"), 0)
})

test_that("a true overlap of 1 is estimated low, its interval never reaches it, and no check sees it", {
  skip_on_cran()
  r <- run_design("identical")
  expect_identical(r$errors, 0L)
  s <- r$summary
  expect_identical(s$truth, 1)
  # measured: the estimates average 0.934 where the truth is 1, and 6 of 1,000 intervals cover it.
  # The truth is at the edge, not the estimate, so no check on the estimate can fire
  expect_lt(s$bias, -0.05)
  expect_gt(s$bias, -0.09)
  expect_lt(s$coverage, 0.05)
  expect_identical(flag_share(r, "any"), 0)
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
