# The survey Get started is built on (#47): inst/extdata/records_start.rds, written by
# data-raw/records_start.R from the facts of occupancy's `long_weak` design.

start_survey <- function() readRDS(system.file("extdata", "records_start.rds", package = "peek"))
start_facts <- function() recovery_designs_occupancy()$long_weak$facts

test_that("the Get started survey is a detection-record table drawn from the long_weak design", {
  records <- start_survey()
  truth <- attr(records, "truth")
  facts <- start_facts()
  checked <- pk_records_check(records)
  attr(records, "truth") <- NULL
  expect_identical(checked, records)
  expect_named(truth, c("psi", "p", "z"))
  expect_identical(truth$psi, facts$psi)
  expect_identical(truth$p, facts$p)
  sites <- sort(unique(records$site), method = "radix")
  expect_length(sites, facts$sites)
  expect_identical(names(truth$z), sites)
  expect_true(all(truth$z %in% c(0L, 1L)))
  # both kinds of site, so "seen at some" and "missed at some" can each be said
  expect_setequal(truth$z, c(0L, 1L))
  expect_equal(as.numeric(difftime(max(records$end), min(records$start), units = "days")), 7 * facts$visits)
})

test_that("the Get started survey detects deer only where it holds them, in the design's weeks", {
  records <- start_survey()
  truth <- attr(records, "truth")
  history <- pk_history_build(records, taxon = "Odocoileus hemionus", visit = 7)
  expect_identical(unique(stats::na.omit(records$taxon)), "Odocoileus hemionus", ignore_attr = TRUE)
  expect_identical(dim(history), as.integer(c(start_facts()$sites, start_facts()$visits)))
  seen <- rowSums(history, na.rm = TRUE) > 0
  expect_gt(sum(seen), 0)
  expect_true(all(truth$z[names(seen)[seen]] == 1L))
})

test_that("the Get started survey holds the three states the article names, among the sites it draws", {
  records <- start_survey()
  facts <- start_facts()
  drawn <- sort(unique(records$site), method = "radix")[1:20]
  blank <- is.na(records$taxon)
  # not surveyed: the cameras that came in early, each site's last end before the survey's
  out_to <- tapply(as.numeric(records$end), records$site, max)
  early <- names(out_to)[out_to < max(out_to)]
  expect_length(early, 3)
  expect_gt(sum(early %in% drawn), 0)
  # surveyed, and cannot say: one unit, at a site whose other unit can
  failed <- records$site[is.na(records$detected)]
  expect_length(failed, 1)
  expect_true(blank[is.na(records$detected)])
  expect_true(failed %in% drawn)
  expect_false(failed %in% early)
  expect_false(anyNA(records$detected[records$site == failed & !grepl("-b$", records$visit)]))
  # surveyed, nothing detected
  expect_gt(sum(blank & records$detected %in% 0L), 0)
  # those four sites lose whole fortnights, and keep enough weeks to stay inside the design's rule
  history <- pk_history_build(records, taxon = "Odocoileus hemionus", visit = 7)
  made <- rowSums(!is.na(history))
  expect_setequal(names(made)[made < facts$visits], c(early, failed))
  expect_true(all(made %% 2 == 0))
  expect_true(all(1 - (1 - facts$p)^made >= recovery_rule_occupancy[["detected"]]))
})
