# Does pk_fit_overlap() recover the overlap two activity patterns were simulated with? Each
# design is run live, 1,000 seeded surveys of 200 resamples each, on every check. The rule that
# makes a design standard was written at peek#13's plan gate but for its detections floor,
# which the smoothing run set by a rule written before that run; the designs were fixed after
# it and before any recovery run of the package's code (under planning/archive/).
# research/recovery_overlap.md has the 2,000-replicate run, which uses another seed.
#
# This file has the standard designs' live runs; test-recovery-overlap-hard.R has the hard
# designs', apart so that parallel test processes can take one each (peek#151). The live runner
# is run_overlap() in helper-recovery.R. The designs, the rule and the rule that set the
# smoothing are tested in test-recovery-overlap-designs.R, which takes seconds.
#
# These take about four minutes (265 s run one file after another on an M4 Max, 2026-12-25).
# They are skipped on CRAN and run everywhere else, CI included.
standard <- c("one_two_peaks", "shifted", "unequal", "high_end")
hard <- c("few", "hundred", "two_hundred", "sharp_peaks", "identical")

for (design in standard) {
  test_that(paste("the", design, "design recovers the overlap to the bar, with no error and no flag"), {
    skip_on_cran()
    r <- run_overlap(design)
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
