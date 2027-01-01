# Where pk_fit_overlap() does not recover the overlap: the hard designs' live runs, 1,000 seeded
# surveys of 200 resamples each. The standard designs are in test-recovery-overlap.R, the designs
# and the rule that makes one standard are tested in test-recovery-overlap-designs.R, and the live
# runner is run_overlap() in helper-recovery.R. The numbers the hard cases assert are from the
# first run of them (2026-11-22), each well inside what is asserted.
# research/recovery_overlap.md has the 2,000-replicate run, which uses another seed.
#
# These take about six minutes (354 s run one file after another on an M4 Max, 2026-12-25).
# They are skipped on CRAN and run everywhere else, CI included.

test_that("with 25 detections of each the estimate is three times as loose, and every fit is flagged", {
  skip_on_cran()
  r <- run_overlap("few")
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
    r <- run_overlap(design)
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
  r <- run_overlap("sharp_peaks")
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
  r <- run_overlap("identical")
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
