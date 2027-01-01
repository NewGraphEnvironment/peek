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
  expect_setequal(truth$z, c(0L, 1L))  # some sites held deer and some did not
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
  # and some site that held them never showed one, which is what the article is about
  expect_gt(sum(truth$z[names(seen)[!seen]]), 0)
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
  expect_gt(sum(blank & records$detected %in% 0L & records$site %in% drawn), 0)
  # those four sites keep whole fortnights, and enough weeks to stay inside the design's rule
  history <- pk_history_build(records, taxon = "Odocoileus hemionus", visit = 7)
  made <- rowSums(!is.na(history))
  expect_setequal(names(made)[made < facts$visits], c(early, failed))
  expect_true(all(made[c(early, failed)] %% 2 == 0))
  expect_true(all(1 - (1 - facts$p)^made >= recovery_rule_occupancy[["detected"]]))
})

# The code of an article's chunks that a reader sees, in order: those whose header sets neither
# `echo = FALSE` nor `include = FALSE`. `knitr::purl()` keeps the hidden ones, so it cannot say
# whether what is on the page runs without them.
visible_code <- function(lines) {
  open <- grep("^```\\{r", lines)
  shut <- vapply(open, function(i) i + which(lines[-seq_len(i)] == "```")[1], integer(1))
  seen <- !grepl("(echo|include) *= *FALSE", lines[open])
  unlist(Map(function(i, j) lines[seq_len(j - i - 1L) + i], open[seen], shut[seen]))
}

test_that("a reader can run every line Get started shows, without the chunks it hides", {
  skip_if_not_installed("unmarked")
  # the source tree's article, or the installed one under R CMD check
  path <- testthat::test_path("..", "..", "vignettes", "peek.Rmd")
  if (!file.exists(path)) path <- system.file("doc", "peek.Rmd", package = "peek")
  skip_if_not(file.exists(path), "the article is neither in a source tree nor installed")
  code <- visible_code(readLines(path, encoding = "UTF-8"))
  # globalenv() and not baseenv(): under load_all() the system.file() that finds the source
  # tree's files is on the search path
  page <- new.env(parent = globalenv())
  for (line in parse(text = code)) eval(line, page)
  history <- pk_history_build(start_survey(), taxon = "Odocoileus hemionus", visit = 7)
  expect_identical(page$history, history)
  expect_equal(page$fit$estimates, pk_fit_occupancy(history, nsim = 0)$estimates)
})
