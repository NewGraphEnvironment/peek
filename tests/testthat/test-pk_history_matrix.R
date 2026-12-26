# Each site's state of one taxon with every visit and replicate read together, as
# `pk_history_build()` reads it: the same table with a visit's replicates and the visits
# themselves made replicates of one visit, so the history has one column.
pooled <- function(x, taxon) {
  x$replicate <- paste(x$visit, x$replicate)
  x$visit <- "all"
  h <- pk_history_build(x, taxon)
  stats::setNames(as.vector(h), rownames(h))
}

# A table drawn at random: sites of one to four visits, each saying detected, not detected,
# unknown or nothing of each taxon, and most with a no-taxon row, a few of them `NA`.
draw_table <- function(n_site, taxa) {
  units <- lapply(seq_len(n_site), function(i) {
    lapply(seq_len(sample.int(4, 1)), function(j) {
      says <- sample(c("1", "0", "unknown", "none"), length(taxa), replace = TRUE, prob = c(0.25, 0.2, 0.02, 0.53))
      row <- says != "none"
      blank <- if (any(row)) sample(c("0", "unknown", "none"), 1, prob = c(0.4, 0.05, 0.55)) else "0"
      taxon <- c(taxa[row], if (blank != "none") NA)
      detected <- c(says[row], if (blank != "none") blank)
      rec(site = sprintf("site%02d", i), visit = paste0("v", j), taxon = taxon,
          detected = c(`1` = 1L, `0` = 0L, unknown = NA)[detected])
    })
  })
  x <- do.call(rbind, unlist(units, recursive = FALSE))
  x[sample.int(nrow(x)), ]
}

test_that("the matrix of a small table is the one worked by hand", {
  x <- rbind(
    # two visits to one site, each with its own species
    rec(site = "site10", visit = "v1", taxon = "deer", detected = 1L),
    rec(site = "site10", visit = "v2", taxon = "bear", detected = 1L),
    # two replicates of one visit, one of which detected deer
    rec(site = "site2", replicate = c("1", "2"), taxon = c(NA, "deer"), detected = c(0L, 1L)),
    # nothing seen
    rec(site = "site3"),
    # looked for and not found, beside a taxon that is not asked for
    rec(site = "site4", taxon = c("elk", "moose"), detected = c(0L, 1L))
  )
  want <- matrix(
    c(0L, 0L, 0L, 0L,
      1L, 1L, 0L, 0L,
      1L, 0L, 0L, 0L),
    nrow = 3, byrow = TRUE,
    dimnames = list(c("elk", "deer", "bear"), c("site10", "site2", "site3", "site4"))
  )
  expect_silent(got <- pk_history_matrix(x, taxa = c("elk", "deer", "bear")))
  expect_identical(got, want)
  # whatever order the table is in, and one taxon or one site still a matrix
  expect_identical(pk_history_matrix(x[c(6, 3, 7, 5, 1, 4, 2), ], taxa = c("elk", "deer", "bear")), want)
  expect_identical(pk_history_matrix(x, taxa = "deer"), want["deer", , drop = FALSE])
  expect_identical(
    pk_history_matrix(x[x$site == "site10", ], taxa = c("deer", "bear")),
    want[c("deer", "bear"), "site10", drop = FALSE]
  )
})

test_that("a cell is unknown where a unit cannot say and none detected the taxon, and refuses the table", {
  x <- rbind(
    rec(site = "a", taxon = "trout", detected = NA),
    # a unit that cannot say of anything
    rec(site = "b", detected = NA),
    # unknown on one visit, detected on the other
    rec(site = "c", visit = "v1", taxon = "trout", detected = NA),
    rec(site = "c", visit = "v2", taxon = "trout", detected = 1L),
    # unknown on one visit, not detected on the other
    rec(site = "d", visit = "v1", taxon = "trout", detected = NA),
    rec(site = "d", visit = "v2", taxon = "trout", detected = 0L),
    rec(site = "e", taxon = "char", detected = 1L)
  )
  both <- c("trout", "char")
  # which sites, how many, and of which taxa: trout at a, b and d, char at b
  expect_error(pk_history_matrix(x, both), "at 3 of 5 sites: \"trout\" at 3, \"char\" at 1\\.")
  expect_error(pk_history_matrix(x, "char"), "at 1 of 5 sites: \"char\" at 1\\.")
  # only a taxon that is unknown somewhere is named
  expect_error(pk_history_matrix(x[x$site != "b", ], both), "at 2 of 4 sites: \"trout\" at 2\\.")
  expect_silent(one <- pk_history_matrix(x[x$site != "b", ], "char"))
  expect_identical(one, matrix(c(0L, 0L, 0L, 1L), 1, dimnames = list("char", c("a", "c", "d", "e"))))
  # left out when asked, and said
  expect_warning(got <- pk_history_matrix(x, both, drop_unknown = TRUE), "3 of 5 sites left out")
  expect_identical(got, matrix(c(1L, 0L, 0L, 1L), 2, dimnames = list(both, c("c", "e"))))
  # no survey is left where every site has one
  expect_error(pk_history_matrix(x[x$site %in% c("a", "b"), ], "trout", drop_unknown = TRUE), "no site is left")
  # and nothing is said where there is none to leave out
  expect_silent(same <- pk_history_matrix(x[x$site == "e", ], "char", drop_unknown = TRUE))
  expect_identical(same, matrix(1L, 1, 1, dimnames = list("char", "e")))
})

test_that("each row is the history of its taxon with a site's visits read together", {
  agrees <- function(x, taxa) {
    want <- t(vapply(taxa, function(taxon) pooled(x, taxon), integer(length(unique(x$site)))))
    known <- !is.na(colSums(want))
    got <- suppressWarnings(pk_history_matrix(x, taxa, drop_unknown = TRUE))
    expect_identical(got, want[, known, drop = FALSE])
    c(sites = ncol(want), kept = sum(known), rows = nrow(unique(want)))
  }
  example <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
  agrees(example, setdiff(unique(example$taxon), NA))
  bundle <- pk_records_wi(system.file("extdata", "wi_example", package = "peek"), survey = "example")
  agrees(bundle, setdiff(unique(bundle$taxon), NA))
  # and on tables whose taxa have different rows, some of whose cells are unknown
  set.seed(131)
  taxa <- c("e", "b", "a", "d", "c")
  for (i in 1:5) {
    n <- agrees(draw_table(30, taxa), taxa)
    expect_identical(n[["rows"]], length(taxa))
    expect_lt(n[["kept"]], n[["sites"]])
    expect_gt(n[["kept"]], 5)
  }
})

test_that("a name the table never holds is a row of zeros with a warning, and makes no cell unknown", {
  # a unit that cannot say of anything, at a site where another unit detected char
  x <- rbind(
    rec(site = "a", visit = "v1", taxon = "char", detected = 1L),
    rec(site = "a", visit = "v2", detected = NA),
    rec(site = "b")
  )
  want <- matrix(c(1L, 0L, 0L, 0L), 2, dimnames = list(c("char", "chra"), c("a", "b")))
  for (drop in c(FALSE, TRUE)) {
    said <- testthat::capture_warnings(got <- pk_history_matrix(x, c("char", "chra"), drop_unknown = drop))
    expect_identical(got, want)
    expect_length(said, 1)
    expect_match(said, "No row of `x` names the taxon \"chra\"", fixed = TRUE)
  }
})

test_that("a unit is a site, a visit or a season, by what the table's `site` is made first", {
  x <- rbind(
    camera("P01", "2021-03-01 00:00:00", "2021-03-20 00:00:00", "2021-03-02 00:00:00", "deer", visit = "d1"),
    camera("P01", "2021-04-05 00:00:00", "2021-05-01 00:00:00", "2021-04-06 00:00:00", "bear", visit = "d2"),
    camera("P02", "2021-03-10 00:00:00", "2021-05-01 00:00:00", "2021-04-20 00:00:00", "deer", visit = "d3")
  )
  taxa <- c("deer", "bear")
  shape <- function(units, deer, bear) matrix(c(deer, bear), 2, byrow = TRUE, dimnames = list(taxa, units))
  expect_identical(pk_history_matrix(x, taxa), shape(c("P01", "P02"), c(1L, 1L), c(1L, 0L)))
  expect_identical(
    pk_history_matrix(pk_history_units(x, by = "visit"), taxa),
    shape(c("P01 / d1", "P01 / d2", "P02 / d3"), c(1L, 0L, 1L), c(0L, 1L, 0L))
  )
  expect_identical(
    pk_history_matrix(pk_history_units(x, cuts = c("04-01", "10-01")), taxa),
    shape(c("P01 / 2020-10-01", "P01 / 2021-04-01", "P02 / 2020-10-01", "P02 / 2021-04-01"),
          c(1L, 0L, 0L, 1L), c(0L, 1L, 0L, 0L))
  )
})

test_that("a simulated survey written out as records comes back, by visit as drawn and by site pooled", {
  set.seed(14)
  y <- pk_sim_richness(8, n_site = 12, n_visit = 10, psi = c(rep(0.4, 7), 0), p = 0.2)
  drawn <- matrix(as.vector(y), nrow(y))
  expect_identical(sum(drawn[8, ]), 0L)
  x <- records_from_richness(y, n_visit = 10)
  taxa <- sprintf("sp%02d", 1:8)
  sites <- sprintf("site%02d", 1:12)
  by_site <- pk_history_matrix(x, taxa)
  want <- vapply(1:12, function(i) as.integer(rowSums(drawn[, (i - 1) * 10 + 1:10]) > 0), integer(8))
  expect_true(any(want == 0L & rowSums(want) > 0))
  expect_identical(by_site, matrix(want, 8, dimnames = list(taxa, sites)))
  by_visit <- pk_history_matrix(pk_history_units(x, by = "visit"), taxa)
  # units are in text order, so visit 10 comes before visit 2
  expect_identical(colnames(by_visit)[1:3], paste("site01 /", c(1, 10, 2)))
  units <- paste(rep(sites, each = 10), 1:10, sep = " / ")
  expect_setequal(colnames(by_visit), units)
  expect_identical(unname(by_visit[taxa, units]), drawn)
  # and it is the matrix the fit takes
  skip_if_not_installed("iNEXT", minimum_version = peek:::richness_inext)
  expect_identical(pk_fit_richness(by_site)$estimates, pk_fit_richness(want)$estimates)
  expect_identical(pk_fit_richness(by_visit)$estimates, pk_fit_richness(y)$estimates)
})

test_that("a taxon given twice is one row, in either spelling of its name", {
  x <- rbind(rec(site = "a", taxon = "deer", detected = 1L), rec(site = "b", taxon = river_latin1(), detected = 1L))
  expect_identical(rownames(pk_history_matrix(x, c("deer", "deer"))), "deer")
  check <- function() {
    got <- pk_history_matrix(x, c(river_utf8(), "deer", river_latin1()))
    expect_identical(unname(got), matrix(c(0L, 1L, 1L, 0L), 2))
    expect_identical(hex_of(rownames(got)), hex_of(c(river_utf8(), "deer")))
  }
  in_both_locales(check)
  # and a site spelled two ways is one column
  y <- rbind(
    rec(site = river_latin1(), visit = "v1", taxon = "deer", detected = 1L), rec(site = river_utf8(), visit = "v2")
  )
  in_both_locales(function() expect_identical(unname(pk_history_matrix(y, "deer")), matrix(1L)))
})

test_that("the refusal of an unknown cell names a taxon by its own characters, in a C locale too", {
  x <- rec(site = "a", taxon = river_latin1(), detected = NA)
  in_both_locales(function() {
    said <- tryCatch(pk_history_matrix(x, river_latin1()), error = conditionMessage)
    expect_true(grepl(hex_of(river_utf8()), hex_of(said), fixed = TRUE))
  })
})

test_that("taxa that name nothing are refused", {
  x <- rec(taxon = "deer", detected = 1L)
  expect_error(pk_history_matrix(x), "taxa")
  for (bad in list(NULL, character(), factor("deer"), 1, NA, NA_character_, c("deer", NA))) {
    expect_error(pk_history_matrix(x, bad), "`taxa` must", label = deparse(bad))
  }
  for (blank in c("", " ", "\t", "\u00a0")) {
    expect_error(pk_history_matrix(x, c("deer", blank)), "white space alone", label = deparse(blank))
  }
  # a name whose bytes are not valid text here is a name all the same
  odd <- unmarked("Rivi\xe8re")
  expect_silent(got <- pk_history_matrix(rec(taxon = odd, detected = 1L), odd))
  expect_identical(unname(got), matrix(1L))
  expect_error(pk_history_matrix(x, "deer", drop_unknown = NA), "drop_unknown")
})

test_that("the table is checked, holds one survey, and with no rows gives no units", {
  x <- rec(taxon = "deer", detected = 1L)
  expect_error(pk_history_matrix(x[setdiff(names(x), "effort")], "deer"), "not a detection-record table")
  expect_error(pk_history_matrix(rbind(x, rec(survey = "t")), "deer"), "2 surveys")
  expect_silent(none <- pk_history_matrix(x[0, ], c("deer", "bear")))
  expect_identical(none, matrix(integer(), 2, 0, dimnames = list(c("deer", "bear"), NULL)))
})
