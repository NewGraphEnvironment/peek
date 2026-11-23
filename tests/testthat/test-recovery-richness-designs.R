# The surveys pk_fit_richness() is measured on, without running them: the spreads, the run
# that set the standard range and its rule, as the owner approved them before that run (under
# planning/, issue 14), and what a design's facts say a survey is expected to hold. The run
# itself is data-raw/richness_range.R.
facts <- peek:::recovery_range_richness
camera <- facts$spreads$camera

test_that("the spreads are the ones the rule names, and one of them chooses", {
  expect_named(facts, c("spreads", "chooses", "sizes", "reps", "seed"))
  expect_named(facts$spreads, c("camera", "camera_62", "many_rare", "even"))
  expect_identical(facts$chooses, "camera")
  expect_identical(lengths(facts$spreads), c(camera = 30L, camera_62 = 62L, many_rare = 30L, even = 30L))
  # a share is the share of units a species is detected in: above 0, at most 1, largest first
  for (k in names(facts$spreads)) {
    s <- facts$spreads[[k]]
    expect_true(all(s > 0 & s <= 1), info = k)
    expect_identical(s, sort(s, decreasing = TRUE), info = k)
  }
  # the camera survey's 30 shares: six common species, and six detected in 1 unit of 565
  expect_identical(camera[1:6], c(0.504, 0.308, 0.281, 0.280, 0.271, 0.267))
  expect_identical(sum(camera == 0.002), 6L)
  expect_equal(sum(camera), 2.343, tolerance = 1e-12)
  # the second survey's tail is rarer and longer: 20 species detected in 1 unit of 1,255
  expect_identical(facts$spreads$camera_62[1], 0.718)
  expect_identical(sum(facts$spreads$camera_62 == 0.001), 20L)
  expect_equal(sum(facts$spreads$camera_62), 2.81, tolerance = 1e-12)
  # ten common species and twenty at the smallest share; and thirty all alike
  expect_identical(facts$spreads$many_rare, c(camera[1:10], rep(0.002, 20)))
  expect_identical(facts$spreads$even, rep(0.03, 30))
  expect_identical(facts$sizes, c(60, 100, 150, 250, 400, 600, 1000, 2000))
  expect_identical(facts$reps, 2000L)
  expect_identical(facts$seed, 20261127L)
})

test_that("a survey of a spread splits each share evenly between presence and detection", {
  set.seed(1)
  y <- peek:::richness_survey(c(0.49, 0.04), n_site = 8, n_visit = 3)
  expect_identical(dim(y), c(2L, 24L))
  truth <- attr(y, "truth")
  expect_identical(truth$psi, c(0.7, 0.2))
  expect_identical(truth$p, c(0.7, 0.2))
  expect_identical(truth$richness, 2L)
  # one visit a site by default, so a species is detected in its share of the units
  set.seed(2)
  y <- peek:::richness_survey(c(0.3, 0.05), n_site = 5000)
  expect_identical(ncol(y), 5000L)
  expect_true(all(abs(rowMeans(y) - c(0.3, 0.05)) < 4 * sqrt(c(0.21, 0.0475) / 5000)))
})

test_that("what a design's facts say a survey holds is what its surveys hold on average", {
  expected <- peek:::richness_expected
  # by hand: two species at 0.5 and 0.1 over 2 units, one visit a site
  by_hand <- expected(c(0.5, 0.1), n_site = 2)
  seen <- 1 - c(0.5, 0.9)^2
  expect_equal(by_hand$observed, sum(seen), tolerance = 1e-12)
  expect_equal(by_hand$coverage, sum(c(0.5, 0.1) * seen) / 0.6, tolerance = 1e-12)
  # at the sites: present with the square root of the share, at each of two sites
  expect_equal(by_hand$at_sites, sum(1 - (1 - sqrt(c(0.5, 0.1)))^2), tolerance = 1e-12)
  expect_named(by_hand, c("coverage", "observed", "at_sites"))
  # against surveys drawn: one visit a site, and the same sites visited again
  for (visits in c(1, 4)) {
    set.seed(3)
    drawn <- t(vapply(seq_len(3000), function(i) {
      y <- peek:::richness_survey(camera, n_site = 20, n_visit = visits)
      truth <- attr(y, "truth")
      c(truth$coverage, sum(rowSums(y) > 0), truth$richness_sites)
    }, numeric(3)))
    e <- expected(camera, n_site = 20, n_visit = visits)
    se <- apply(drawn, 2, stats::sd) / sqrt(3000)
    expect_true(all(abs(colMeans(drawn) - unlist(e)) < 4 * se), info = visits)
  }
  # more visits to the same sites find more of what is there, and nothing that is not
  once <- expected(camera, n_site = 15)
  again <- expected(camera, n_site = 15, n_visit = 10)
  expect_gt(again$observed, once$observed)
  expect_identical(again$at_sites, once$at_sites)
  expect_lt(again$observed, again$at_sites)
})

# A table of the run's cells, made up: every size of two spreads, all well inside.
cells <- function(sizes = c(60, 100, 150, 250), spreads = c("camera", "other")) {
  out <- expand.grid(size = sizes, spread = spreads, stringsAsFactors = FALSE)[c("spread", "size")]
  out$off <- 0.01
  out$off_mcse <- 0.005
  out$cover <- 0.95
  out$cover_mcse <- 0.005
  out$gap <- 0.001
  out$gap_mcse <- 0.0005
  out
}
set_cell <- function(table, size, ..., spread = "camera") {
  values <- list(...)
  row <- table$spread == spread & table$size == size
  for (k in names(values)) table[[k]][row] <- values[[k]]
  table
}

test_that("a size is inside where richness, its interval and coverage each clear the bar by two errors", {
  inside <- peek:::recovery_range_inside
  one <- cells(60, "camera")
  expect_identical(inside(one), TRUE)
  # richness's mean, as a share of the truth: 5%, less two errors
  expect_identical(inside(set_cell(one, 60, off = 0.04, off_mcse = 0.005)), TRUE)
  expect_identical(inside(set_cell(one, 60, off = 0.0401, off_mcse = 0.005)), FALSE)
  expect_identical(inside(set_cell(one, 60, off = 0.049, off_mcse = 0)), TRUE)
  expect_identical(inside(set_cell(one, 60, off = 0.051, off_mcse = 0)), FALSE)
  # the interval: 90%, plus two errors
  expect_identical(inside(set_cell(one, 60, cover = 0.91, cover_mcse = 0.005)), TRUE)
  expect_identical(inside(set_cell(one, 60, cover = 0.9099, cover_mcse = 0.005)), FALSE)
  expect_identical(inside(set_cell(one, 60, cover = 0.899, cover_mcse = 0)), FALSE)
  # coverage's mean: 0.02, less two errors
  expect_identical(inside(set_cell(one, 60, gap = 0.019, gap_mcse = 0.0005)), TRUE)
  expect_identical(inside(set_cell(one, 60, gap = 0.0191, gap_mcse = 0.0005)), FALSE)
  # a cell with no number is not inside
  expect_identical(inside(set_cell(one, 60, cover = NA_real_)), FALSE)
  expect_identical(inside(set_cell(one, 60, off_mcse = NA_real_)), FALSE)
  # the limits are the bar's
  expect_identical(inside(set_cell(one, 60, off = 0.04), count = 0.03), FALSE)
  expect_identical(inside(set_cell(one, 60, cover = 0.93), bar = c(bias = 0.02, coverage = 0.95)), FALSE)
})

test_that("the floor is the smallest size inside at that size and at every larger one", {
  choose <- peek:::recovery_range_choose
  all_in <- cells()
  choice <- choose(all_in)
  expect_named(choice, c("floor", "ceiling", "margin", "scores"))
  expect_identical(choice$floor, 60)
  expect_identical(choice$ceiling, 250)
  # how far inside the floor's cell is, in its own Monte Carlo errors: (0.05 - 0.01) / 0.005,
  # (0.95 - 0.90) / 0.005 and (0.02 - 0.001) / 0.0005
  expect_equal(choice$margin, c(richness = 8, interval = 10, coverage = 38), tolerance = 1e-10)
  expect_identical(choice$scores$size, c(60, 100, 150, 250))
  expect_identical(choice$scores$inside, rep(TRUE, 4))
  expect_false("spread" %in% names(choice$scores))
  # the smallest size outside: the floor is the next
  expect_identical(choose(set_cell(all_in, 60, off = 0.2))$floor, 100)
  # a size outside in the middle: the sizes below it do not count, however good they are
  middle <- choose(set_cell(all_in, 150, cover = 0.85))
  expect_identical(middle$floor, 250)
  expect_identical(middle$scores$inside, c(TRUE, TRUE, FALSE, TRUE))
  # the largest size outside: no floor, and the table goes to the owner
  expect_null(choose(set_cell(all_in, 250, gap = 0.05)))
  expect_null(choose(set_cell(set_cell(all_in, 250, off = 0.2), 60, off = 0.2)))
  # the rows can come in any order
  expect_identical(choose(all_in[rev(seq_len(nrow(all_in))), ])$floor, 60)
  expect_identical(choose(set_cell(all_in, 100, off = 0.2)[sample(nrow(all_in)), ])$floor, 150)
})

test_that("only the spread named chooses: the others are reported", {
  choose <- peek:::recovery_range_choose
  all_in <- cells()
  # the other spread outside everywhere moves nothing
  bad_other <- all_in
  bad_other$off[bad_other$spread == "other"] <- 0.5
  expect_identical(choose(bad_other), choose(all_in))
  # and the other spread inside does not rescue the one that chooses
  bad_camera <- all_in
  bad_camera$off[bad_camera$spread == "camera"] <- 0.5
  expect_null(choose(bad_camera))
  expect_identical(choose(bad_camera, chooses = "other")$floor, 60)
  # a spread the table does not hold is refused
  expect_error(choose(all_in, chooses = "nonesuch"), "nonesuch", fixed = TRUE)
})
