# research/references.csv is the record of every citation read against the page that says it
# (peek#60). `data-raw/references_check.R` holds each row's page and quote to the PDF, on a
# machine that has the PDFs. This file holds the half that needs none, on every run of the
# tests from a source tree: that every line of an article that cites a work, and every entry
# of a function's references, has a row anchored on it, and that the words each row is anchored
# to are still in its file. What it cannot see: a new mention of a work by author and year in
# a function's prose, the README or NEWS, which carries no key to find it by. A built package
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

# the keys line `i` of an article cites in its prose, read by the package's own reader with every other
# line blanked but the fences and the YAML header's rules, so a key in a chunk or the header is not one
keys_on_line <- function(lines, i) {
  keep <- grepl("^```", lines) | lines == "---"
  keep[i] <- TRUE
  cited_keys(ifelse(keep, lines, ""))
}
anchored_on <- function(anchors, text) any(vapply(anchors, grepl, logical(1), x = text, fixed = TRUE))

test_that("every line of an article that cites a work has a row anchored on it", {
  ref <- references()
  articles <- list.files(file.path(ref$root, "vignettes"), pattern = "[.]Rmd$")
  expect_gt(length(articles), 0)
  citing <- 0L
  for (rmd in articles) {
    lines <- readLines(file.path(ref$root, "vignettes", rmd), warn = FALSE)
    keys <- cited_keys(lines)
    # a key that names an installed package is that package's own citation, as data-raw/vignette_bib.R reads it
    cited <- keys[!vapply(keys, function(k) nzchar(system.file(package = k)), logical(1))]
    here <- ref$rows[ref$rows$file == file.path("vignettes", rmd), ]
    row_keys <- ref$src$key[match(here$work, ref$src$work)]
    expect_identical(setdiff(cited, row_keys), character(0), info = paste0(rmd, ": cited, with no row"))
    expect_identical(setdiff(row_keys[nzchar(row_keys)], cited), character(0),
                     info = paste0(rmd, ": a row for a key it does not cite"))
    # and line by line: a second sentence citing a work the article already cites needs its own row
    for (i in grep("@", lines, fixed = TRUE)) {
      for (key in intersect(keys_on_line(lines, i), cited)) {
        citing <- citing + 1L
        expect_true(anchored_on(here$anchor[row_keys == key], lines[i]),
                    info = paste0(rmd, " line ", i, " cites ", key, " and no row for it is anchored on that line"))
      }
    }
  }
  expect_gt(citing, 0)
})

test_that("every entry of a function's references has a row anchored on it", {
  ref <- references()
  files <- list.files(file.path(ref$root, "R"), pattern = "[.]R$")
  found <- 0L
  for (f in files) {
    lines <- readLines(file.path(ref$root, "R", f), warn = FALSE)
    here <- ref$rows[ref$rows$file == file.path("R", f), ]
    for (j in grep("^#'.*\\\\doi\\{", lines)) {
      doi <- regmatches(lines[j], regexpr("(?<=\\\\doi\\{)[^}]+(?=\\})", lines[j], perl = TRUE))
      found <- found + 1L
      work <- ref$src$work[match(tolower(doi), tolower(ref$src$doi))]
      expect_false(is.na(work), info = paste0(f, ": ", doi, " is no source in research/references_sources.csv"))
      # the entry: the roxygen lines from the one after the last blank or `@references` line to its DOI
      breaks <- grep("^#'\\s*$|@references", lines[seq_len(j)])
      entry <- paste(lines[seq(max(c(0L, breaks)) + 1L, j)], collapse = "\n")
      expect_true(!is.na(work) && anchored_on(here$anchor[here$work == work], entry),
                  info = paste0(f, " line ", j, ": the reference entry for ", doi, " has no row anchored on it"))
    }
  }
  expect_gt(found, 0)
})
