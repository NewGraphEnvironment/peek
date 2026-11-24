# research/references.csv is the record of every citation read against the page that says it
# (peek#60). `data-raw/references_check.R` holds each row's page and quote to the PDF, on a
# machine that has the PDFs. This file holds the half that needs none, on every run of the
# tests from a source tree: that a citation added to an article or to a function's references
# has a row, and that the words each row is anchored to are still in its file. A built package
# has no research/, so there the tests are skipped.

references <- function() {
  root <- testthat::test_path("..", "..")
  path <- file.path(root, "research", "references.csv")
  testthat::skip_if_not(file.exists(path), "not run from a source tree")
  read <- function(p) {
    utils::read.csv(p, colClasses = "character", na.strings = character(), encoding = "UTF-8", check.names = FALSE)
  }
  list(root = root, rows = read(path), src = read(file.path(root, "research", "references_sources.csv")))
}

test_that("every row of the references record names a source and is anchored in its file", {
  ref <- references()
  expect_gt(nrow(ref$rows), 0)
  expect_identical(setdiff(ref$rows$work, ref$src$work), character(0))
  expect_identical(anyDuplicated(ref$src$work), 0L)
  for (file in unique(ref$rows$file)) {
    path <- file.path(ref$root, file)
    expect_true(file.exists(path), info = file)
    lines <- if (file.exists(path)) readLines(path, warn = FALSE, encoding = "UTF-8") else character()
    anchors <- unique(ref$rows$anchor[ref$rows$file == file])
    expect_true(all(nzchar(trimws(anchors))), info = file)
    gone <- anchors[!vapply(anchors, function(a) any(grepl(a, lines, fixed = TRUE)), logical(1))]
    expect_identical(gone, character(0), info = paste0(file, ": a row is anchored to words the file no longer has"))
  }
})

test_that("every work an article cites has a row, and no row is for a citation that is gone", {
  ref <- references()
  articles <- list.files(file.path(ref$root, "vignettes"), pattern = "[.]Rmd$")
  expect_gt(length(articles), 0)
  cited_somewhere <- 0L
  for (rmd in articles) {
    keys <- cited_keys(readLines(file.path(ref$root, "vignettes", rmd), warn = FALSE))
    # a key that names an installed package is that package's own citation, as data-raw/vignette_bib.R reads it
    cited <- keys[!vapply(keys, function(k) nzchar(system.file(package = k)), logical(1))]
    cited_somewhere <- cited_somewhere + length(cited)
    row_keys <- ref$src$key[match(ref$rows$work[ref$rows$file == file.path("vignettes", rmd)], ref$src$work)]
    row_keys <- unique(row_keys[nzchar(row_keys)])
    expect_identical(setdiff(cited, row_keys), character(0), info = paste0(rmd, ": cited, with no row"))
    expect_identical(setdiff(row_keys, cited), character(0), info = paste0(rmd, ": a row for a key it does not cite"))
  }
  expect_gt(cited_somewhere, 0)
})

test_that("every DOI in a function's references has a row for its file", {
  ref <- references()
  files <- list.files(file.path(ref$root, "R"), pattern = "[.]R$")
  found <- 0L
  for (f in files) {
    lines <- grep("^#'", readLines(file.path(ref$root, "R", f), warn = FALSE), value = TRUE)
    dois <- unlist(regmatches(lines, gregexpr("(?<=\\\\doi\\{)[^}]+(?=\\})", lines, perl = TRUE)))
    found <- found + length(dois)
    works <- ref$src$work[match(tolower(dois), tolower(ref$src$doi))]
    expect_false(anyNA(works), info = paste0(f, ": a DOI that is no source in research/references_sources.csv"))
    expect_identical(setdiff(works[!is.na(works)], ref$rows$work[ref$rows$file == file.path("R", f)]), character(0),
                     info = paste0(f, ": a reference with no row"))
  }
  expect_gt(found, 0)
})
