# data-raw/references_check.R
# ---------------------------------------------------------------------------
# Holds research/references.csv, the record of every citation read against the page that says it (#60), to
# the PDFs it names. Each row is one place a file attributes something to a published work.
#
# WHAT IT HOLDS, for a work in the Zotero group library (a row of research/references_sources.csv with an
# attachment):
#   - the page is one the PDF has, at the source's offset, and carries its printed number in its first or last
#     `ends` lines. A page that prints none (an article's first page) is held by a neighbour that prints its
#     own; a copy that prints none at all says so (`folio = FALSE`) and is held by the offset alone. A row with
#     a quote and no page is read on the file's first page: a title page, which prints no number;
#   - the quote is on that page: its words, in order, in one run, in either reading of the page (as laid out,
#     and in reading order for a page set in two columns). An ellipsis splits a quote into runs that must
#     follow one another, each of `frag_min` words or more;
#   - the row has a verdict from `verdicts`, and is never `not read`.
# And for the record as a whole:
#   - every row names a source, every source is named by a row, and no row is written twice;
#   - a work outside the library is one of the sources with no attachment, so that list cannot grow unseen;
#     its rows may carry a page and a quote, which nothing here can re-read, and are counted;
#   - a source whose copy is `not read` has only `not read` rows, and no other source has one;
#   - *Bayesian Data Analysis* has the offset data-raw/bayesian_alignment_check.R gives it.
# WHAT IT DOES NOT HOLD. That every line of an article that cites a work, and every entry of a function's
# references, has a row, and that each row's anchor is still in its file: tests/testthat/test-references.R
# holds those, with no PDF, on every run of the tests. A new mention of a work by author and year in a
# function's prose, the README or NEWS has no key to be found by, and is held by nothing. Whether the quote
# carries the claim, and whether the verdict is right: that is the read, and rests on whoever re-reads the
# row. A page or quote of a work outside the library. And the page's number alone does not place a row: a
# small number can sit in the first or last lines of the page beside it in a manuscript (measured at #67's
# review, 4 of the 55 cited pages pass that half one page off), so it is the quote that places such a row.
#
# INPUT:  research/references.csv, research/references_sources.csv, the PDFs under ZOTERO_DIR/storage
#         (default ~/Zotero) by the attachments the sources name
# OUTPUT: data-raw/logs/references/<yyyymmdd>[_i<N>]_references_check.txt (data-raw/log_name.R); exits 1 on
#         any failure
# RUN:    Rscript data-raw/references_check.R   (from the package root; needs pdftotext)
# ---------------------------------------------------------------------------
options(warn = 1)
if (!file.exists("DESCRIPTION") || !dir.exists("research")) stop("run this from the package root", call. = FALSE)
if (!nzchar(Sys.which("pdftotext"))) stop("pdftotext is needed", call. = FALSE)

verdicts <- c("supports", "supports in part", "names the work", "does not say it", "contradicts", "not read")
frag_min <- 4L
# The reasons a page or a quote fails. They are reported through a variable, so they are written once,
# here: the check uses them by name, and data-raw/references_mutate.R reads this vector and must see each red.
reasons <- c(
  unnumbered = "no number on the page or on either neighbour, so the offset is not held",
  no_word = "the quote has no word in it",
  short_run = "a run of the quote under",
  absent = "the quote is not on the page"
)
zot <- path.expand(Sys.getenv("ZOTERO_DIR", "~/Zotero"))
csv_path <- Sys.getenv("REFERENCES", file.path("research", "references.csv"))
src_path <- Sys.getenv("REFERENCES_SOURCES", file.path("research", "references_sources.csv"))
read <- function(path) {
  utils::read.csv(path, colClasses = "character", na.strings = character(), encoding = "UTF-8", check.names = FALSE)
}
rows <- read(csv_path)
src <- read(src_path)

log <- character()
say <- function(...) {
  x <- paste0(...)
  cat(x, "\n", sep = "")
  log <<- c(log, x)
}
fail <- 0L
bad <- function(...) {
  say("FAIL ", ...)
  fail <<- fail + 1L
}
git <- function(...) {
  out <- tryCatch(suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE)), error = function(e) NULL)
  if (is.null(out) || length(attr(out, "status"))) NA_character_ else paste(out, collapse = " ")
}
say("references_check ", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"))
say("commit ", git("rev-parse", "HEAD"), "; ", csv_path, " md5 ", unname(tools::md5sum(csv_path)), "; ", src_path,
    " md5 ", unname(tools::md5sum(src_path)))
dirty <- git("status", "--porcelain", "--untracked-files=all")
say("the working tree is ", if (is.na(dirty)) "of unknown state (git status failed)" else if (nzchar(dirty)) {
  paste0("NOT as committed: ", dirty)
} else {
  "as committed"
})
say(R.version.string, "; ", suppressWarnings(system2("pdftotext", "-v", stdout = TRUE, stderr = TRUE))[1])

# ---- the two files' shape
want_rows <- c("file", "anchor", "work", "claim", "page", "quote", "verdict", "note")
want_src <- c("work", "key", "doi", "attachment", "offset", "ends", "folio", "copy")
if (!identical(names(rows), want_rows)) {
  stop(csv_path, " does not have the columns ", toString(want_rows), call. = FALSE)
}
if (!identical(names(src), want_src)) stop(src_path, " does not have the columns ", toString(want_src), call. = FALSE)
if (!nrow(rows)) bad(csv_path, " has no row: nothing was read")
for (w in unique(src$work[duplicated(src$work)])) bad("the source ", w, " is written twice")
where <- paste0(rows$file, " [", rows$work, "] ", substr(rows$anchor, 1L, 40L))
for (i in which(duplicated(rows[c("file", "anchor", "work", "claim")]))) bad("a row written twice: ", where[i])
for (i in which(!rows$verdict %in% verdicts)) {
  bad(where[i], ": the verdict \"", rows$verdict[i], "\" is not one of the set")
}
for (i in which(!rows$work %in% src$work)) bad(where[i], ": the work is no source in ", src_path)
for (i in which(!nzchar(trimws(rows$claim)))) bad(where[i], ": no claim")
for (w in setdiff(src$work, rows$work)) bad("the source ", w, " is named by no row")

in_library <- nzchar(src$attachment)
not_read <- !in_library & grepl("^not read", src$copy)
outside <- !in_library & !not_read
for (w in src$work[!in_library & !grepl("^(not read|outside the library)", src$copy)]) {
  bad("the source ", w, " has no attachment, and its copy says neither \"outside the library\" nor \"not read\"")
}
# read as text: `as.integer()` cuts "-299.9" to -299 and "306.7" to 306 with no warning. `ends` is a few lines:
# a negative one, or one past the page's length, would hand the whole page to the search for its number.
whole <- function(x) grepl("^-?[0-9]+$", x)
malformed <- in_library & !(whole(src$offset) & grepl("^[1-9]$", src$ends) & src$folio %in% c("TRUE", "FALSE"))
for (w in src$work[malformed]) {
  bad("the source ", w, " has an attachment and no whole-number offset, no `ends` from 1 to 9, or a `folio` that ",
      "is not TRUE or FALSE")
}

# ---- the pages, read by the reader both checks share
books <- lapply(which(in_library), function(i) {
  list(file = src$attachment[i], offset = as.integer(src$offset[i]), ends = as.integer(src$ends[i]),
       folio = !identical(src$folio[i], "FALSE"))
})
names(books) <- src$work[in_library]
source(file.path("data-raw", "pages_read.R"))

# one fact in two scripts: the alignment check gives *Bayesian Data Analysis* its offset too
bda <- "gelman_etal2013Bayesiandata"
theirs <- regmatches(readLines(file.path("data-raw", "bayesian_alignment_check.R"), warn = FALSE),
                     regexec(paste0("^\\s*", bda, " = list\\(file = \"([^\"]+)\", offset = (-?[0-9]+)L\\)"),
                             readLines(file.path("data-raw", "bayesian_alignment_check.R"), warn = FALSE)))
theirs <- theirs[lengths(theirs) == 3L]
if (bda %in% names(books)) {
  if (length(theirs) != 1L) {
    bad("data-raw/bayesian_alignment_check.R no longer gives ", bda, " a file and an offset on one line")
  } else if (!identical(theirs[[1]][2:3], c(books[[bda]]$file, as.character(books[[bda]]$offset)))) {
    bad(bda, " is ", books[[bda]]$file, " at offset ", books[[bda]]$offset, " here and ", theirs[[1]][2], " at ",
        theirs[[1]][3], " in data-raw/bayesian_alignment_check.R")
  }
}

# `page_text()`, `clean()`, `tokens()`, `page_tokens()` and `seq_at()` are the sourced reader's, so the linter
# sees no definition for them here.
# nolint start: object_usage_linter.
pages <- new.env()
page_of <- function(work, p) {
  id <- paste(work, p)
  if (is.null(pages[[id]])) {
    pages[[id]] <- tryCatch(page_text(work, p, columns = TRUE), error = function(e) conditionMessage(e))
  }
  pages[[id]]
}
# the page prints its number, or prints none and a neighbour prints its own, or the copy prints none at all
numbered <- function(work, p) {
  x <- page_of(work, p)
  if (is.na(x$folio)) return("the copy prints no page number")
  if (x$folio) return("its number")
  for (q in c(p + 1L, p - 1L)) {
    y <- page_of(work, q)
    if (is.list(y) && isTRUE(y$folio)) return(paste0("p. ", q, "'s number, having none of its own"))
  }
  NA_character_
}
on_page <- function(quote, x) {
  frags <- lapply(strsplit(clean(quote), "…|\\.\\.\\.")[[1]], tokens)
  frags <- frags[lengths(frags) > 0L]
  if (!length(frags)) return(reasons[["no_word"]])
  if (any(lengths(frags) < frag_min)) return(paste0(reasons[["short_run"]], " ", frag_min, " words"))
  found <- any(vapply(c(page_tokens(x$txt), page_tokens(x$columns)), function(h) {
    at <- 1L
    for (f in frags) {
      j <- seq_at(f, h, at)
      if (is.na(j)) return(FALSE)
      at <- j + length(f)
    }
    TRUE
  }, logical(1)))
  if (found) NA_character_ else reasons[["absent"]]
}
# nolint end

held <- 0L
for (i in which(rows$work %in% src$work[in_library & !malformed] & rows$verdict %in% verdicts)) {
  work <- rows$work[i]
  if (rows$verdict[i] == "not read") {
    bad(where[i], ": `not read`, and the work is in the library")
    next
  }
  title_page <- !nzchar(trimws(rows$page[i]))
  p <- if (title_page) {
    1L - books[[work]]$offset
  } else if (grepl("^[0-9]+$", trimws(rows$page[i]))) {
    as.integer(rows$page[i])
  } else {
    NA_integer_
  }
  if (is.na(p) || !nzchar(trimws(rows$quote[i]))) {
    bad(where[i], ": a work in the library with no quote, or a page that is not a whole number")
    next
  }
  x <- page_of(work, p)
  if (!is.list(x)) {
    bad(where[i], ": p. ", p, ": ", x)
    next
  }
  by <- if (title_page) "the file's first page, which a row with no page is read on" else numbered(work, p)
  why <- c(if (is.na(by)) reasons[["unnumbered"]], on_page(rows$quote[i], x))
  why <- why[!is.na(why)]
  if (length(why)) {
    bad(where[i], ": p. ", p, ": ", paste(why, collapse = "; "))
  } else {
    held <- held + 1L
    say("ok   ", work, if (title_page) " title page" else paste0(" p. ", p), " (", by, "): ", rows$file[i], ": ",
        substr(rows$anchor[i], 1L, 50L))
  }
}

# ---- works the library does not hold
for (i in which(rows$work %in% src$work[not_read] & rows$verdict != "not read")) {
  bad(where[i], ": the source's copy is `not read` and the row's verdict is \"", rows$verdict[i], "\"")
}
for (i in which(rows$work %in% src$work[outside] & rows$verdict == "not read")) {
  bad(where[i], ": `not read`, and the source names a copy that was read")
}
say("rows: ", nrow(rows), "; held to a page and a quote: ", held, " of ", sum(rows$work %in% src$work[in_library]),
    " in ", sum(in_library), " works of the library")
say("outside the library, read and held by nothing here: ", sum(rows$work %in% src$work[outside]), " rows in ",
    sum(outside), " works (", paste(src$work[outside], collapse = ", "), ")")
say("not read: ", sum(rows$verdict == "not read"), " rows in ", sum(not_read), " works (",
    paste(src$work[not_read], collapse = ", "), ")")
tab <- table(factor(rows$verdict, levels = verdicts))
say("verdicts: ", paste(sprintf("%s %d", names(tab), tab), collapse = "; "))

say(if (fail) paste0("FAILED: ", fail, " problems") else "PASS")

if (!nzchar(Sys.getenv("REFERENCES")) && !nzchar(Sys.getenv("REFERENCES_SOURCES"))) {
  source(file.path("data-raw", "log_name.R"))
  out <- log_path("references", "references_check")
  if (is.na(out)) {
    cat("no log written: ", attr(out, "why"), "\n", sep = "")
  } else {
    dir.create(dirname(out), recursive = TRUE, showWarnings = FALSE)
    writeLines(log, out)
    cat("log: ", out, "\n", sep = "")
  }
}
if (fail) quit(status = 1L)
