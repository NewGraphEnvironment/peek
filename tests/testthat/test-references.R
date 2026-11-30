# research/references.csv is the record of the citations read against the page that says it
# (peek#60). `data-raw/references_check.R` holds the page and quote of each row for a work in
# the group library to its PDF, on a machine that has the PDFs. This file holds the half that
# needs none, on every run of the tests from a source tree. A built package has no research/,
# so there the tests are skipped.
#
# What it holds: each row's anchor is on one line of its file and no other; each line of an
# article that cites a work by its key, each entry of a function's `@references` and each
# literature entry of a `.bib` has a row; and the record names, for each work, the library item the .bib is written from.
#
# It finds a citation by a key the package's reader returns from an article (its prose, and in a chunk
# what the comment above `cited_keys()` in R/utils.R says), by an entry of a `@references` block and by an
# entry of a `.bib`, and holds a row to the one line its anchor is on. So there are
# citations it does not find and changes it does not see, and such a row is read again, or
# added, by hand. Those met so far (peek#67's review planted each, and all stayed green, but the second,
# which follows from what the reader reads, peek#76):
#   - a work named by author and year in prose (an article's, a function's, the README's or
#     NEWS's), which has no key;
#   - a key in a chunk the reader does not return: one built in code or read from a bundle, and one it
#     misses on a line that starts inside a string opened on an earlier line (the comment above
#     `cited_keys()` says exactly what it reads);
#   - a change beside an anchor: a second claim put on a line that already cites the work, a
#     sentence reworded above a line that holds only its citation, the later lines of a
#     reference entry, and a `.bib` entry's fields other than its title;
#   - two entries of a `@references` block with no blank line between them, which read as one.

references <- function() {
  root <- testthat::test_path("..", "..")
  path <- file.path(root, "research", "references.csv")
  testthat::skip_if_not(file.exists(path), "not run from a source tree")
  read <- function(p) {
    utils::read.csv(p, colClasses = "character", na.strings = character(), encoding = "UTF-8", check.names = FALSE)
  }
  # the keys that are literature are the `work` of the record's sources, which are the library's citation
  # keys (peek#73). Every other key an article cites is a package's own citation.
  dcf <- read.dcf(file.path(root, "DESCRIPTION"), fields = c("Package", "Imports", "Suggests"))
  packages <- trimws(sub("\\(.*$", "", unlist(strsplit(dcf[!is.na(dcf)], ","))))
  src <- read(file.path(root, "research", "references_sources.csv"))
  list(root = root, rows = read(path), src = src, literature = stats::setNames(src$doi, src$work), packages = packages)
}

test_that("every row of the references record names a source and is anchored on one line of its file", {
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
    on <- vapply(anchors, function(a) sum(grepl(a, lines, fixed = TRUE)), integer(1))
    expect_identical(unname(anchors[on == 0L]), character(0),
                     info = paste0(file, ": a row is anchored to words the file no longer has"))
    # an anchor on two lines cannot say which line its row read: a second line that ends as a cited one does
    # would otherwise pass as that line's row
    expect_identical(unname(anchors[on > 1L]), character(0),
                     info = paste0(file, ": a row's anchor is on more than one line of the file"))
  }
})

# the keys line `i` of an article cites, read by the package's own reader with every other line blanked but
# the fences and the YAML header's rules. A fence other than line `i` is kept as a bare fence: a chunk's
# header can hold a caption, whose key the reader returns (peek#76), and kept whole it would be read as
# cited on every line. So line `i` is read as prose, or as a line of a chunk, as it stands in the article.
keys_on_line <- function(lines, i) {
  fence <- grepl("^```", lines)
  out <- ifelse(fence, "```", ifelse(lines == "---", "---", ""))
  out[i] <- lines[i]
  cited_keys(out)
}
anchored_on <- function(anchors, text) any(vapply(anchors, grepl, logical(1), x = text, fixed = TRUE))

test_that("a caption's key is read on its own line, and on no other (peek#76)", {
  lines <- c(
    "---", "title: x", "---", "Prose citing [@prose2020].",
    "```{r f, fig.cap = \"Sites, after @header2021.\"}", "x <- 1", "cap <- \"From @body2022\"", "```",
    "More prose."
  )
  expect_identical(keys_on_line(lines, 4), "prose2020")
  expect_identical(keys_on_line(lines, 5), "header2021")
  expect_identical(keys_on_line(lines, 6), character(0))
  expect_identical(keys_on_line(lines, 7), "body2022")
  expect_identical(keys_on_line(lines, 9), character(0))
})

test_that("every line of an article that cites a work has a row anchored on it", {
  ref <- references()
  articles <- list.files(file.path(ref$root, "vignettes"), pattern = "[.]Rmd$")
  expect_gt(length(articles), 0)
  citing <- 0L
  for (rmd in articles) {
    lines <- readLines(file.path(ref$root, "vignettes", rmd), warn = FALSE)
    keys <- cited_keys(lines)
    cited <- intersect(keys, names(ref$literature))
    expect_identical(setdiff(keys, c(cited, ref$packages)), character(0),
                     info = paste0(rmd, ": a key that is neither a work of the record's sources nor a package DESCRIPTION names"))
    # a cited work is a library item: the script that writes the .bib reads it by that item
    expect_false(any(!nzchar(ref$src$item[match(cited, ref$src$work)])),
                 info = paste0(rmd, ": a cited work with no library item in the record's sources"))
    here <- ref$rows[ref$rows$file == file.path("vignettes", rmd), ]
    row_keys <- here$work
    expect_identical(setdiff(cited, row_keys), character(0), info = paste0(rmd, ": cited, with no row"))
    expect_identical(setdiff(row_keys[nzchar(row_keys)], cited), character(0),
                     info = paste0(rmd, ": a row for a key it does not cite"))
    # and line by line: a second line citing a work the article already cites needs its own row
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

# the entries of a file's `@references` blocks: what follows the tag on its own line and the roxygen lines
# after it, up to the next tag or the end of the block, cut into entries at each blank roxygen line
reference_entries <- function(lines) {
  entries <- list()
  for (at in grep("^#'\\s*@references\\b", lines)) {
    rest <- lines[seq_len(length(lines) - at) + at]
    stop_at <- which(!grepl("^#'", rest) | grepl("^#'\\s*@", rest))
    rest <- rest[seq_len(if (length(stop_at)) stop_at[1] - 1L else length(rest))]
    block <- sub("^#' ?", "", c(sub("@references\\b", "", lines[at]), rest))
    filled <- nzchar(trimws(block))
    entries <- c(entries, unname(lapply(split(block[filled], cumsum(!filled)[filled]), paste, collapse = "\n")))
  }
  entries
}

test_that("every entry of a function's references has a row anchored on it", {
  ref <- references()
  files <- list.files(file.path(ref$root, "R"), pattern = "[.]R$")
  found <- 0L
  for (f in files) {
    here <- ref$rows[ref$rows$file == file.path("R", f), ]
    for (entry in reference_entries(readLines(file.path(ref$root, "R", f), warn = FALSE))) {
      found <- found + 1L
      what <- paste0(f, ": the reference entry \"", substr(entry, 1L, 40L), "\"")
      mine <- here[vapply(here$anchor, grepl, logical(1), x = entry, fixed = TRUE), ]
      expect_true(nrow(mine) > 0L, info = paste0(what, " has no row anchored on it"))
      # an entry with a DOI is the work of that DOI, and its row must be that work's
      doi <- unlist(regmatches(entry, gregexpr("(?<=\\\\doi\\{)[^}]+(?=\\})", entry, perl = TRUE)))
      work <- ref$src$work[match(tolower(doi), tolower(ref$src$doi))]
      expect_false(anyNA(work), info = paste0(what, " has a DOI that is no source in research/references_sources.csv"))
      expect_identical(setdiff(work[!is.na(work)], mine$work), character(0),
                       info = paste0(what, " has no row for the work its DOI names"))
    }
  }
  expect_gt(found, 0)
})

# the entries of a .bib file, each from its `@type{key,` line to the line before the next entry or the end
bib_entries <- function(lines) {
  at <- grep("^@", lines)
  text <- mapply(function(from, to) paste(trimws(lines[from:to])[nzchar(trimws(lines[from:to]))], collapse = "\n"),
                 at, c(at[-1] - 1L, length(lines)))
  stats::setNames(text, sub("^@[A-Za-z]+\\{([^,]+),.*$", "\\1", lines[at]))
}

test_that("every literature entry of a .bib file has a row, and is one text in every file that holds it", {
  ref <- references()
  bibs <- list.files(file.path(ref$root, "vignettes"), pattern = "[.]bib$")
  expect_gt(length(bibs), 0)
  entries <- unlist(lapply(bibs, function(bib) {
    bib_entries(readLines(file.path(ref$root, "vignettes", bib), warn = FALSE, encoding = "UTF-8"))
  }))
  entries <- entries[names(entries) %in% names(ref$literature)]
  expect_gt(length(entries), 0)
  # the record has one row for each distinct entry, in one of the files that hold it, so the copies of an
  # entry must be one text: a copy that differs from the one its row read has no row of its own
  differing <- names(which(vapply(split(unname(entries), names(entries)), function(x) length(unique(x)) > 1L, NA)))
  expect_identical(differing, character(0), info = "a key whose entry differs between two .bib files")
  entered <- unique(names(entries))
  rows <- ref$rows[grepl("[.]bib$", ref$rows$file), ]
  row_keys <- rows$work
  expect_identical(setdiff(entered, row_keys), character(0), info = "a .bib entry with no row")
  expect_identical(setdiff(row_keys, entered), character(0), info = "a row for a .bib entry that is in no file")
})

# peek#73: the .bib files are written from the group library by data-raw/vignette_bib.R, which reads each work by
# the Zotero item the record names. What the record must hold for that, and what a written file must look like.
test_that("each work of the record is a library item with a well-formed key, or is named as outside the library", {
  ref <- references()
  expect_identical(anyDuplicated(ref$src$item[nzchar(ref$src$item)]), 0L)
  expect_true(all(grepl("^[0-9A-Z]{8}$", ref$src$item[nzchar(ref$src$item)])),
              info = "a library item key is 8 capitals and digits")
  # a work with no item is outside the library, and says so: it has no PDF either, and no article cites it
  outside <- ref$src[!nzchar(ref$src$item), ]
  expect_true(all(!nzchar(outside$attachment) & grepl("^outside the library", outside$copy)),
              info = "a work with no library item must have no attachment and a copy that says it is outside the library")
  # a work with an item and no PDF is read from the item's note, and says so
  noted <- ref$src[nzchar(ref$src$item) & !nzchar(ref$src$attachment), ]
  expect_true(all(grepl("^a note in the library", noted$copy)),
              info = "a library item with no PDF must have a copy that says it is read from a note")
  # and a key is the library's, which is what the script checks against the item it returns: a work key is
  # author, "etal" or a second author, the year and the title's first words, or a single author and a year
  expect_true(all(grepl("^[a-z][A-Za-z_-]*[0-9]{4}[A-Za-z]*$", ref$src$work)), info = "a work key of the wrong shape")
})

test_that("no .bib author is written with a suffix inside the family name", {
  ref <- references()
  for (bib in list.files(file.path(ref$root, "vignettes"), pattern = "[.]bib$", full.names = TRUE)) {
    authors <- grep("^\\s*author = ", readLines(bib, warn = FALSE, encoding = "UTF-8"), value = TRUE)
    # BibTeX reads "Family, Suffix, Given"; "Family Jr., Given" is a family name that ends in Jr.
    expect_identical(grep("[[:alpha:]] (Jr|Sr|II|III|IV)\\.?,", authors, value = TRUE), character(0), info = bib)
  }
})
