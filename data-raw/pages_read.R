# data-raw/pages_read.R
# ---------------------------------------------------------------------------
# One printed page of a PDF as text, and whether a passage is on it. Sourced by
# data-raw/bayesian_alignment_check.R and data-raw/references_check.R, so the reading is written once (#67).
# It was written inside the alignment check (#18), and that half is kept as it was written there.
#
# NEEDS, set by the script that sources it before any call:
#   `books`: a named list, one entry a source, each `list(file = "<attachment key>/<file>.pdf", offset = <n>)`,
#            where the printed page p is page p + offset of the file. Optional: `ends`, `folio` (below).
#   `zot`:   the Zotero data directory; a source's PDF is <zot>/storage/<file>.
# ---------------------------------------------------------------------------
# `books` and `zot` are the sourcing script's, so the linter sees no binding for them here.
# nolint start: semicolon_linter, quotes_linter, object_usage_linter.
# ---- text, cleaned as the script this half was copied from cleans it
clean <- function(x) {
  x <- chartr("‘’‚′`“”„″", "''''\"\"\"\"\"", x)
  x <- gsub("[‐-―−]", "-", x)
  x <- gsub("[­​-‍﻿]", "", x)
  x <- gsub("ﬀ", "ff", x); x <- gsub("ﬁ", "fi", x); x <- gsub("ﬂ", "fl", x)
  x <- gsub("ﬃ", "ffi", x); x <- gsub("ﬄ", "ffl", x)
  tolower(x)
}
tokens <- function(x) regmatches(x, gregexpr("[0-9]+(?:[.,][0-9]+)*|[[:alpha:]]+", x, perl = TRUE))[[1]]
# the page's tokens in two readings: line-end hyphens between letters joined, and kept
page_tokens <- function(txt) {
  x <- clean(paste(txt, collapse = "\n"))
  list(tokens(gsub("([[:alpha:]])-[ \t]*\n[ \t]*([[:alpha:]])", "\\1\\2", x, perl = TRUE)), tokens(x))
}
# where `q` sits contiguous in `p` at or after position `from`, or NA
seq_at <- function(q, p, from = 1L) {
  n <- length(q)
  if (!n || length(p) < n) return(NA_integer_)
  for (i in which(p == q[1])) {
    if (i < from || i + n - 1L > length(p)) next
    if (identical(p[i:(i + n - 1L)], q)) return(i)
  }
  NA_integer_
}
page_text <- function(key, p, columns = FALSE) {
  b <- books[[key]]
  pdf <- file.path(zot, "storage", b$file)
  if (!file.exists(pdf)) stop("no PDF for ", key, " under ZOTERO_DIR/storage", call. = FALSE)
  pp <- p + b$offset
  # pdftotext prints the whole file, with status 0, for a page below 1. A page past the end it refuses with
  # status 99 (pdftotext 26.08.0), which the status test below stops on. Only stdout is read: a warning
  # pdftotext writes to stderr must not become lines of the page.
  if (pp < 1L) stop(key, " has no page ", p, ": it would be page ", pp, " of the file", call. = FALSE)
  read <- function(...) {
    out <- system2("pdftotext", c(..., "-enc", "UTF-8", "-f", pp, "-l", pp, shQuote(pdf), "-"), stdout = TRUE)
    if (!is.null(attr(out, "status"))) stop("pdftotext failed on ", key, " page ", p, call. = FALSE)
    gsub("\f", "", out, fixed = TRUE)   # the page break pdftotext ends a page with
  }
  txt <- read("-layout")
  # the folio, in the running head or at the foot, past BDA3's one-line notice of its free electronic edition.
  # A source may say how many lines at each end to read (`ends`, 1 unless given: a journal's downloaded copy
  # prints a notice above its running head), or that its copy prints no page number at all (`folio = FALSE`).
  lines <- grep("electronic edition", txt[nzchar(trimws(txt))], value = TRUE, invert = TRUE)
  n_ends <- if (is.null(b$ends)) 1L else b$ends
  ends <- trimws(c(utils::head(lines, n_ends), utils::tail(lines, n_ends)))
  folio <- if (isFALSE(b$folio)) NA else any(grepl(paste0("(^|\\s)", p, "(\\s|$)"), ends))
  # `columns`: the page again in reading order, for a page set in two columns, where `-layout` puts both
  # columns' words on one line and a passage that runs over a line end is no longer one run of words
  list(txt = txt, folio = folio, columns = if (columns) read() else NULL)
}
# nolint end
