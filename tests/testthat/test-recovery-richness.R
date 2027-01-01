# Does pk_fit_richness() recover the number of species a survey was simulated from, and the
# survey's own sample coverage? Each design is run live, 1,000 seeded surveys, on every check.
# The range that makes a design standard was chosen by a logged run whose rule the owner
# approved before it (data-raw/richness_range.R); the designs were fixed after it and before
# any recovery run of them, but for `repeat_few`, added after the first (under planning/,
# issue 14). The numbers the hard cases assert are from the first run of them (2026-11-23),
# each well inside what is asserted. research/recovery_richness.md has the 2,000-replicate run, which
# uses another seed.
#
# These take about a minute and a quarter (78 s on an M1 Max, 2026-11-23). They are skipped on
# CRAN and run everywhere else, CI included. The designs, the rule and the rule that set the
# range are tested in test-recovery-richness-designs.R, which takes seconds.
skip_if_not_installed("iNEXT", minimum_version = peek:::richness_inext)

run_design <- function(design) {
  peek:::recovery_run("richness", design, reps = 1000, seed = 20261129)
}
flag_share <- function(run, check) {
  out <- run$flags$share[run$flags$check == check]
  if (length(out)) out else 0
}
row_of <- function(run, parameter) run$summary[run$summary$parameter == parameter, ]
standard <- c("six_hundred", "thousand", "two_thousand")

for (design in standard) {
  test_that(paste("the", design, "design recovers richness and coverage to the bar, with no error"), {
    skip_on_cran()
    r <- run_design(design)
    expect_identical(r$errors, 0L)
    s <- r$summary
    expect_identical(s$parameter, c("richness", "coverage"))
    expect_identical(s$scale, c("count", "point"))
    shown <- paste(design, paste(round(s$bias, 4), collapse = " "), round(s$coverage[1], 3))
    # measured on the first run: richness's mean 2.8%, 1.7% and 0.3% above the truth, its
    # interval holding the truth in 0.942, 0.970 and 0.956 of surveys; the coverage estimate
    # within 0.0001 of the surveys' own
    expect_identical(peek:::recovery_meets_bar(s), c(TRUE, TRUE), info = shown)
    # the estimate runs a little above the truth, not below it: it is no lower bound here
    expect_gt(s$bias[1], 0)
    # coverage has no interval, so none covers: it is held to its bias alone
    expect_identical(s$coverage[2], 0)
    # no survey is short of the coverage floor; a few rest on the species seen once alone
    expect_identical(flag_share(r, "coverage"), 0)
    expect_lt(flag_share(r, "seen_twice"), 0.1)
    expect_identical(r$flags$ran[r$flags$check %in% c("coverage", "seen_twice")], c(1000L, 1000L))
    # the rest were not run on any fit, which is not a share of 0
    not_run <- r$flags[r$flags$check %in% c("optimiser", "hessian", "standard_errors", "gof"), ]
    expect_identical(not_run$ran, rep(0L, 4))
    expect_true(all(is.na(not_run$share)))
    expect_false("boundary" %in% r$flags$check)
    expect_null(r$states)
  })
}

test_that("with 60 units the estimate is well short of the community, and few surveys are flagged", {
  skip_on_cran()
  r <- run_design("sixty")
  expect_identical(r$errors, 0L)
  rich <- row_of(r, "richness")
  # measured: 4.41 species below the 30, a Monte Carlo error of 0.32; the interval holds the
  # truth in 0.863
  expect_gt(rich$bias, -6)
  expect_lt(rich$bias, -3)
  expect_false(peek:::recovery_meets_bar(rich))
  expect_gt(rich$coverage, 0.8)
  expect_lt(rich$coverage, 0.92)
  # 16 species are expected observed: the estimate closes about two thirds of the gap to 30
  expect_gt(rich$mean, 22)
  # measured: no species in exactly two units in 0.173 of surveys; none under the coverage floor
  expect_gt(flag_share(r, "seen_twice"), 0.10)
  expect_lt(flag_share(r, "seen_twice"), 0.25)
  expect_identical(flag_share(r, "coverage"), 0)
  # the coverage estimate holds where richness does not: 0.002 below the surveys' own
  expect_lt(abs(row_of(r, "coverage")$bias), 0.01)
})

test_that("below the floor the estimate is close at 150 units and runs high at 400", {
  skip_on_cran()
  # measured at 150: 0.49 above the truth with an error of 0.32, the interval 0.927
  r <- run_design("one_fifty")
  expect_identical(r$errors, 0L)
  rich <- row_of(r, "richness")
  expect_lt(abs(rich$bias), 2)
  expect_gte(rich$coverage, 0.88)
  # measured at 400: 1.06 above with an error of 0.20, the interval 0.956. The size that keeps
  # 150 out of the range: 3.5% high, which two errors put at the bar's 5%
  r <- run_design("four_hundred")
  expect_identical(r$errors, 0L)
  rich <- row_of(r, "richness")
  expect_gt(rich$bias, 0.2)
  expect_lt(rich$bias, 2)
  expect_gte(rich$coverage, 0.92)
  expect_lt(abs(row_of(r, "coverage")$bias), 0.002)
})

test_that("with 15 units the estimate finds half the community, and half the surveys are flagged", {
  skip_on_cran()
  r <- run_design("few_units")
  expect_identical(r$errors, 0L)
  rich <- row_of(r, "richness")
  # measured: 14.06 below the truth, an error of 0.22; the interval holds the truth in 0.625
  expect_lt(rich$bias, -12)
  expect_lt(rich$coverage, 0.75)
  expect_gt(rich$coverage, 0.5)
  # measured: under the coverage floor in 0.456 of surveys, resting on the species seen once
  # alone in 0.191, one or the other in 0.541
  expect_gt(flag_share(r, "coverage"), 0.35)
  expect_lt(flag_share(r, "coverage"), 0.56)
  expect_gt(flag_share(r, "any"), 0.45)
  expect_lt(flag_share(r, "any"), 0.63)
  # the surveys no check flags are the worse ones: 18.0 below, the interval 0.31
  expect_lt(rich$bias_rest, rich$bias)
  expect_lt(rich$coverage_rest, 0.45)
})

test_that("repeat visits cost the average nothing with many sites, and a fifth of the community with few", {
  skip_on_cran()
  # 60 sites, 10 visits each: 29.5 of the 30 species are at one or more sites. Measured: 0.20
  # above the truth with an error of 0.14, the interval 0.928
  r <- run_design("repeat_visits")
  expect_identical(r$errors, 0L)
  rich <- row_of(r, "richness")
  expect_lt(abs(rich$bias), 1)
  expect_gte(rich$coverage, 0.88)
  # the coverage estimate runs a little high: 0.0015, sixteen of its Monte Carlo errors
  cover <- row_of(r, "coverage")
  expect_gt(cover$bias, 0.0005)
  expect_lt(cover$bias, 0.003)

  # 15 sites, 10 visits each: 23.3 of the 30 are at the sites. Measured: 5.44 below the truth
  # with an error of 0.23, the interval 0.791, and the coverage estimate 0.0124 high
  r <- run_design("repeat_few")
  expect_identical(r$errors, 0L)
  rich <- row_of(r, "richness")
  expect_lt(rich$bias, -4)
  expect_gt(rich$bias, -7)
  expect_lt(rich$coverage, 0.86)
  expect_gt(rich$coverage, 0.72)
  # the estimate sits between the species at the sites and the community
  at_sites <- peek:::richness_expected(peek:::recovery_spread_richness$camera, n_site = 15, n_visit = 10)$at_sites
  expect_gt(rich$mean, at_sites)
  expect_lt(rich$mean, 30)
  cover <- row_of(r, "coverage")
  expect_gt(cover$bias, 0.008)
  expect_lt(cover$bias, 0.017)
  # and little says so: measured, 0.085 of surveys flagged, none for coverage
  expect_lt(flag_share(r, "any"), 0.15)
  expect_identical(flag_share(r, "coverage"), 0)
})

test_that("with many rare species the estimate is half the community at 60 units and too many at 400", {
  skip_on_cran()
  # measured at 60: 14.69 below the truth with an error of 0.16, the interval 0.53; no species
  # in exactly two units in 0.373 of surveys, and estimated coverage 0.98 in every one
  r <- run_design("many_rare")
  expect_identical(r$errors, 0L)
  rich <- row_of(r, "richness")
  expect_lt(rich$bias, -13)
  expect_gt(rich$coverage, 0.42)
  expect_lt(rich$coverage, 0.64)
  expect_gt(flag_share(r, "seen_twice"), 0.28)
  expect_lt(flag_share(r, "seen_twice"), 0.47)
  expect_identical(flag_share(r, "coverage"), 0)
  expect_lt(abs(row_of(r, "coverage")$bias), 0.005)

  # measured at 400: 5.33 above the truth with an error of 0.46, the interval 0.97: the
  # estimate is not a lower bound, and its interval is wide enough to hold the truth anyway
  r <- run_design("many_rare_400")
  expect_identical(r$errors, 0L)
  rich <- row_of(r, "richness")
  expect_gt(rich$bias, 3)
  expect_false(peek:::recovery_meets_bar(rich))
  expect_gte(rich$coverage, 0.93)
  expect_lt(flag_share(r, "any"), 0.12)
})

test_that("a longer tail of rare species needs more units: at 250 the estimate is a ninth low, unflagged", {
  skip_on_cran()
  r <- run_design("second_survey")
  expect_identical(r$errors, 0L)
  rich <- row_of(r, "richness")
  expect_identical(rich$truth, 62)
  # measured: 6.92 below the 62 with an error of 0.54; the interval holds the truth in 0.895
  expect_lt(rich$bias, -4)
  expect_gt(rich$bias, -10)
  expect_false(peek:::recovery_meets_bar(rich))
  expect_gt(rich$coverage, 0.84)
  expect_lt(rich$coverage, 0.94)
  # measured: 0.005 of surveys flagged
  expect_lt(flag_share(r, "any"), 0.03)
})

test_that("with every species detected alike the estimate holds while the coverage check fails", {
  skip_on_cran()
  r <- run_design("even")
  expect_identical(r$errors, 0L)
  rich <- row_of(r, "richness")
  # measured: 1.22 above the truth with an error of 0.16; the interval holds the truth in 0.979
  expect_gt(rich$bias, 0.4)
  expect_lt(rich$bias, 2.1)
  expect_gte(rich$coverage, 0.95)
  # measured: estimated coverage under 0.9 in 0.885 of surveys, and a species in exactly two
  # units in every one
  expect_gt(flag_share(r, "coverage"), 0.82)
  expect_lt(flag_share(r, "coverage"), 0.94)
  expect_identical(flag_share(r, "seen_twice"), 0)
  # the coverage estimate is 0.006 below the surveys' own: inside the bar's 0.02
  expect_lt(abs(row_of(r, "coverage")$bias), 0.02)
})
