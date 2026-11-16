# The article and research/recovery.md read a bundle written by data-raw/recovery_run.R. If a
# design, or the fit behind it, has changed since that run, the bundle describes code that is
# no longer here. The bundle carries a short run of every design; repeating it must give the
# same numbers.
test_that("the occupancy bundle was built from the designs and the fit as they are now", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  path <- system.file("vignette-data", "recovery_occupancy.rds", package = "peek")
  expect_true(nzchar(path))
  bundle <- readRDS(path)
  designs <- peek:::recovery_designs("occupancy")
  expect_identical(bundle$descriptions, vapply(designs, function(d) d$description, character(1)))
  expect_identical(bundle$bar, peek:::recovery_bar)
  now <- do.call(rbind, lapply(names(designs), function(d) {
    short <- peek:::recovery_run("occupancy", d, reps = 20, seed = 1)$summary
    cbind(design = d, short[c("parameter", "mean", "coverage")])
  }))
  expect_identical(now[c("design", "parameter")], bundle$fingerprint[c("design", "parameter")])
  # a change of platform moves the last digits; a change of design or fit moves the first
  expect_equal(now$mean, bundle$fingerprint$mean, tolerance = 1e-4)
  expect_equal(now$coverage, bundle$fingerprint$coverage, tolerance = 1e-8)
})

test_that("the bundle says where it came from, and every standard design in it meets the bar", {
  path <- system.file("vignette-data", "recovery_occupancy.rds", package = "peek")
  skip_if(!nzchar(path), "no bundle installed")
  bundle <- readRDS(path)
  expect_match(bundle$built$commit, "^[0-9a-f]{40}$")
  expect_match(bundle$built$date, "^[0-9]{4}-[0-9]{2}-[0-9]{2}T")
  expect_gte(bundle$built$reps, 2000)
  s <- bundle$summary
  expect_gt(sum(s$kind == "standard"), 0)
  expect_true(all(s$meets_bar[s$kind == "standard"]))
  expect_identical(s$meets_bar, peek:::recovery_meets_bar(s))
})
