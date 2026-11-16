# The article and research/recovery.md read a bundle written by data-raw/recovery_run.R. If a
# design, the fit behind it or a check has changed since that run, the bundle describes code
# that is no longer here. The bundle carries a short run of every design and every check
# (peek:::recovery_fingerprint()); repeating it must give the same numbers.
test_that("the occupancy bundle was built from the designs, the fit and the checks as they are now", {
  skip_on_cran()
  skip_if_not_installed("unmarked")
  path <- system.file("vignette-data", "recovery_occupancy.rds", package = "peek")
  expect_true(nzchar(path))
  bundle <- readRDS(path)
  designs <- peek:::recovery_designs("occupancy")
  expect_identical(bundle$descriptions, vapply(designs, function(d) d$description, character(1)))
  expect_identical(bundle$bar, peek:::recovery_bar)
  expect_identical(bundle$rule, peek:::recovery_rule_occupancy)
  # the goodness-of-fit scenarios the bundle's table was measured on are the package's
  scenarios <- peek:::recovery_gof_occupancy()
  expect_identical(bundle$gof$scenario, names(scenarios))
  shown <- function(s) paste(format(s$p, trim = TRUE), collapse = ", ")
  expect_identical(bundle$gof$p, unname(vapply(scenarios, shown, "")))
  expect_identical(bundle$gof$turnover, unname(vapply(scenarios, function(s) s$turnover, 0)))
  now <- peek:::recovery_fingerprint("occupancy")
  then <- bundle$fingerprint
  expect_named(then, c("summary", "flags", "diagnostics", "statistic", "gof"))
  # Standard designs only: a hard design's fits sit at psi = 1, where another platform flags a
  # different share with nothing changed. A change of platform moves the last digits here; a
  # change of fit or check moves the first, and a change of design shows in `facts`, below.
  expect_equal(now$summary, then$summary, tolerance = 1e-4)
  expect_equal(now$flags, then$flags, tolerance = 1e-8)
  expect_equal(now$diagnostics, then$diagnostics, tolerance = 1e-4)
  expect_equal(now$gof[c("check", "value", "limit", "pass")], then$gof[c("check", "value", "limit", "pass")],
               tolerance = 1e-8)
  expect_identical(nrow(then$gof), 1L)
  expect_false(is.na(then$gof$value))
  # the statistic itself, since the p-value above is only its rank among 19 simulated surveys
  expect_true(is.numeric(then$statistic) && length(then$statistic) == 1 && is.finite(then$statistic))
  expect_equal(now$statistic, then$statistic, tolerance = 1e-6)
  expect_identical(bundle$facts, lapply(designs, function(d) d$facts))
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
