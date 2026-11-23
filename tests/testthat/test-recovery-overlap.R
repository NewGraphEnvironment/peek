# Does pk_fit_overlap() recover the overlap two activity patterns were simulated with? Each
# design is run live, 1,000 seeded surveys of 200 resamples each, on every check. The rule that
# makes a design standard was written at peek#13's plan gate but for its detections floor,
# which the smoothing run set by a rule written before that run; the designs were fixed after
# it and before any recovery run of the package's code (under planning/archive/). The numbers
# the hard cases assert are from the first run of them (2026-11-22), each well inside what is
# asserted. research/recovery.md has the 2,000-replicate run, which uses another seed.
#
# These take about twelve minutes (712 s on an M1 Max, 2026-11-22). They are skipped on CRAN and
# run everywhere else, CI included. The designs, the rule and the rule that set the smoothing are
# tested in test-recovery-overlap-designs.R, which takes seconds.
run_design <- function(design) {
  peek:::recovery_run("overlap", design, reps = 1000, seed = 20261123)
}
flag_share <- function(run, check) {
  out <- run$flags$share[run$flags$check == check]
  if (length(out)) out else 0
}
standard <- c("one_two_peaks", "shifted", "unequal", "high_end")
hard <- c("few", "hundred", "two_hundred", "sharp_peaks", "identical")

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
    # measured: 0.0414 below the truth at 100 detections (coverage 0.872), 13 Monte Carlo errors
    # past the bar, and 0.0248 below at 200 (coverage 0.901), 4.0 past it
    expect_lt(s$bias, -0.02 - 2 * s$mcse)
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

test_that("a true overlap of 1 is estimated low, its interval almost never holds it, and no check sees it", {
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
