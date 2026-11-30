# data-raw/references_mutate.R
# ---------------------------------------------------------------------------
# Shows data-raw/references_check.R red: one planted defect a run, each on a copy of the record
# (research/references.csv and research/references_sources.csv) in a temporary directory, which the check
# reads through REFERENCES and REFERENCES_SOURCES. The repo's files are not touched and the check writes no
# log. A case passes when the check exits 1 with a FAIL line holding the text expected of that defect; the
# first case is the record as it stands, which must pass. The run ends by holding every `bad(` call of the
# check to the cases, and fails unless each was seen red or is in `unreached` with its reason.
#
# RUN:    Rscript data-raw/references_mutate.R   (from the package root, on a committed tree; needs the PDFs)
# OUTPUT: stdout; keep it as data-raw/logs/references/<yyyymmdd>[_i<N>]_references_check_planted-defects.txt
# ---------------------------------------------------------------------------
options(warn = 1)
if (!file.exists("DESCRIPTION") || !dir.exists("research")) stop("run this from the package root", call. = FALSE)
check <- file.path("data-raw", "references_check.R")
read <- function(path) {
  utils::read.csv(path, colClasses = "character", na.strings = character(), encoding = "UTF-8", check.names = FALSE)
}
rows0 <- read(file.path("research", "references.csv"))
src0 <- read(file.path("research", "references_sources.csv"))
tmp <- tempfile("references_mutate")
dir.create(tmp)
# NA where git fails: an empty answer must not read as a clean tree
git <- function(...) {
  out <- tryCatch(suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE)), error = function(e) NULL)
  if (is.null(out) || length(attr(out, "status"))) NA_character_ else paste(out, collapse = " ")
}
cat("references_mutate ", format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"), "\n", sep = "")
cat(check, " md5 ", unname(tools::md5sum(check)), "; HEAD ", git("rev-parse", "HEAD"), "\n", sep = "")
dirty <- git("status", "--porcelain", "--untracked-files=all")
cat("the working tree is ", if (is.na(dirty)) "of unknown state (git status failed)" else if (nzchar(dirty)) {
  paste0("NOT as committed: ", dirty)
} else {
  "as committed"
}, "\n", sep = "")

# a row of a work in the library with a page and a quote of ten words or more, and one of each other kind
lib <- src0$work[nzchar(src0$attachment)]
long <- which(rows0$work %in% lib & nzchar(rows0$page) & lengths(strsplit(rows0$quote, " ")) >= 10L)[1]
out <- which(rows0$work %in% src0$work[grepl("^(outside the library|a note in the library)", src0$copy)])[1]
# no row is `not read` since #94: the case is planted, by marking the copy of the source outside the library as not read
unread <- out
stopifnot(!is.na(long), !is.na(out), !is.na(unread))
src_of <- function(i) match(rows0$work[i], src0$work)

seen <- character()
n <- 0L
ok <- 0L
run <- function(name, expect = NULL, rows = rows0, src = src0) {
  utils::write.csv(rows, file.path(tmp, "rows.csv"), row.names = FALSE, fileEncoding = "UTF-8")
  utils::write.csv(src, file.path(tmp, "src.csv"), row.names = FALSE, fileEncoding = "UTF-8")
  res <- suppressWarnings(system2("Rscript", c("--vanilla", check), stdout = TRUE, stderr = TRUE,
                                  env = c(paste0("REFERENCES=", file.path(tmp, "rows.csv")),
                                          paste0("REFERENCES_SOURCES=", file.path(tmp, "src.csv")))))
  status <- if (is.null(attr(res, "status"))) 0L else attr(res, "status")
  fails <- grep("^FAIL ", res, value = TRUE)
  last <- utils::tail(res[nzchar(res)], 1)
  good <- if (is.null(expect)) {
    status == 0L && !length(fails) && identical(last, "PASS")
  } else {
    status == 1L && all(vapply(expect, function(e) any(grepl(e, fails, fixed = TRUE)), logical(1)))
  }
  if (!is.null(expect)) n <<- n + 1L
  if (!is.null(expect) && good) ok <<- ok + 1L
  seen <<- c(seen, fails)
  cat(if (good) "as expected" else "NOT AS EXPECTED", " | ", name, ": exit ", status, "; ", length(fails), " FAIL; ",
      last, "\n", sep = "")
  for (f in utils::head(fails, 2)) cat("    ", substr(f, 1L, 200L), "\n", sep = "")
  invisible(good)
}
edit <- function(d, i, col, value) {
  d[i, col] <- value
  d
}

clean_ok <- run("the record as it stands")
run("no row at all", "has no row", rows = rows0[0, ])
run("a source written twice", "is written twice", src = rbind(src0, src0[1, ]))
run("a row written twice", "a row written twice", rows = rbind(rows0, rows0[long, ]))
run("a verdict outside the set", "is not one of the set", rows = edit(rows0, long, "verdict", "agrees"))
run("a row for a work that is no source", "is no source in", rows = edit(rows0, long, "work", "nobody2020"))
run("a row with no claim", ": no claim", rows = edit(rows0, long, "claim", " "))
run("a source no row names", "is named by no row",
    src = rbind(src0, edit(src0[1, ], 1, "work", "unused_etal2000")))
run("a work with no attachment whose copy says nothing of it", "says neither",
    src = edit(src0, src_of(out), "copy", "a copy found somewhere"))
run("a source in the library with no offset", "no whole-number offset", src = edit(src0, src_of(long), "offset", ""))
run("a source in the library with no `ends`", "no whole-number offset", src = edit(src0, src_of(long), "ends", "a few"))
run("an offset that is a number and not whole", "no whole-number offset",
    src = edit(src0, src_of(long), "offset", paste0(src0$offset[src_of(long)], ".9")))
run("a negative `ends`", "no `ends` from 1 to 9", src = edit(src0, src_of(long), "ends", "-1"))
run("an `ends` longer than a page", "no `ends` from 1 to 9", src = edit(src0, src_of(long), "ends", "400"))
run("a source whose PDF is not under the storage directory", "no PDF for",
    src = edit(src0, src_of(long), "attachment", "NOWHERE00/gone.pdf"))
run("a source in the library whose folio is not TRUE or FALSE", "a `folio` that is not TRUE or",
    src = edit(src0, src_of(long), "folio", "yes"))
bda <- match("gelman_etal2013Bayesiandata", src0$work)
run("the book at another offset than the alignment check gives it", "in data-raw/bayesian_alignment_check.R",
    src = edit(src0, bda, "offset", as.character(as.integer(src0$offset[bda]) + 1L)))
run("a work in the library marked not read", "`not read`, and the work is in the library",
    rows = edit(rows0, long, "verdict", "not read"))
run("a work in the library with no quote", "with no quote", rows = edit(rows0, long, "quote", ""))
run("a page that is not a number", "not a whole number", rows = edit(rows0, long, "page", "iv"))
run("a page that is a number and not whole", "not a whole number",
    rows = edit(rows0, long, "page", paste0(rows0$page[long], ".7")))
run("a page past the end of the file", "pdftotext failed", rows = edit(rows0, long, "page", "99999"))
run("a page before the first of the file", "has no page", rows = edit(rows0, long, "page", "1"),
    src = edit(src0, src_of(long), "offset", "-5000"))
run("a source one page off its offset", c("so the offset is not held", "the quote is not on the page"),
    src = edit(src0, src_of(long), "offset", as.character(as.integer(src0$offset[src_of(long)]) + 1L)))
run("a quote with a word changed", "the quote is not on the page",
    rows = edit(rows0, long, "quote", sub("^(\\S+ \\S+ )\\S+", "\\1zebra", rows0$quote[long])))
run("a quote from another page of the same work", "the quote is not on the page",
    rows = edit(rows0, long, "page", as.character(as.integer(rows0$page[long]) + 1L)))
run("a quote with no word in it", "the quote has no word in it", rows = edit(rows0, long, "quote", "... ..."))
run("a quote cut into runs too short to place", "a run of the quote under",
    rows = edit(rows0, long, "quote", sub("^(\\S+ \\S+) ", "\\1 ... ", rows0$quote[long])))
run("a verdict on a work whose copy is not read", "the source's copy is `not read`",
    src = edit(src0, src_of(unread), "copy", "not read: planted by this script"))
run("a work read outside the library marked not read", "the source names a copy that was read",
    rows = edit(rows0, out, "verdict", "not read"))

# every failure the check can report, held to the cases
# Every call of `bad` in the check, from its parse tree, so that a comment naming the function is not one and
# a call is not missed for how its text is bracketed; and the text each writes, from the call's own string
# constants. A call with no text of its own (the reason a page could not be read, or the reasons a page or a
# quote fails) reports through a variable, and is held through `reasons`, each of which must be seen too.
pd <- utils::getParseData(parse(check, keep.source = TRUE), includeText = TRUE)
below <- function(id) {
  out <- integer()
  while (length(id)) {
    id <- pd$id[pd$parent %in% id]
    out <- c(out, id)
  }
  out
}
called <- pd$id[pd$token == "SYMBOL_FUNCTION_CALL" & pd$text == "bad"]
call_ids <- pd$parent[match(pd$parent[match(called, pd$id)], pd$id)]
calls <- vapply(call_ids, function(id) utils::getParseText(pd, id), "")
pieces <- lapply(call_ids, function(id) {
  x <- pd[pd$id %in% below(id) & pd$token == "STR_CONST", "text"]
  x <- vapply(x, function(t) eval(parse(text = t)), "", USE.NAMES = FALSE)
  x[nchar(trimws(x)) >= 6L]
})
# the reasons are read from where they are written: the check's own `reasons`, and every `stop(` of the page
# reader, whose message `page_of()` hands to `bad()`
parsed <- parse(check, keep.source = FALSE)
is_reasons <- vapply(parsed, function(e) {
  is.call(e) && identical(e[[1]], as.name("<-")) && identical(e[[2]], as.name("reasons"))
}, logical(1))
if (sum(is_reasons) != 1L) stop(check, " does not assign `reasons` once", call. = FALSE)
rd <- utils::getParseData(parse(file.path("data-raw", "pages_read.R"), keep.source = TRUE), includeText = TRUE)
stop_calls <- rd$parent[match(rd$parent[rd$token == "SYMBOL_FUNCTION_CALL" & rd$text == "stop"], rd$id)]
# every string of a call, as the calls of `bad` are held: two `stop()`s that open with the same words are two
stops <- lapply(stop_calls, function(id) {
  kids <- integer()
  todo <- id
  while (length(todo)) {
    todo <- rd$id[rd$parent %in% todo]
    kids <- c(kids, todo)
  }
  x <- rd[rd$id %in% kids & rd$token == "STR_CONST", "text"]
  x <- trimws(vapply(x, function(t) eval(parse(text = t)), "", USE.NAMES = FALSE))
  x[nchar(x) >= 6L]
})
if (!length(stops) || any(lengths(stops) == 0L)) {
  stop("a `stop()` of data-raw/pages_read.R has no message to look for", call. = FALSE)
}
reasons <- c(as.list(unname(eval(parsed[[which(is_reasons)]][[3]]))), stops)
unreached <- c(
  "no longer gives" = "needs an edit to data-raw/bayesian_alignment_check.R, which no case makes: read by hand"
)
has <- function(p) any(vapply(seen, function(f) all(vapply(p, grepl, logical(1), x = f, fixed = TRUE)), logical(1)))
by_variable <- lengths(pieces) == 0L
red <- vapply(pieces, function(p) length(p) > 0L && has(p), logical(1))
excused <- vapply(calls, function(x) any(vapply(names(unreached), grepl, logical(1), x = x, fixed = TRUE)), logical(1))
reason_red <- vapply(reasons, has, logical(1))
cat("failures the check can report: ", sum(!by_variable), " `bad()` calls with their own text and ", length(reasons),
    " reasons that reach `bad()` through a variable (", sum(by_variable), " calls); ", sum(red) + sum(reason_red),
    " seen red in a case\n", sep = "")
for (i in which(!red & !by_variable)) {
  cat("    not seen red: ", gsub("\\s+", " ", substr(calls[i], 1L, 110L)),
      if (excused[i]) paste0(" (", unreached[[1]], ")") else " (NO REASON GIVEN)", "\n", sep = "")
}
for (r in reasons[!reason_red]) {
  cat("    not seen red: the reason \"", paste(r, collapse = " ... "), "\" (NO REASON GIVEN)\n", sep = "")
}
all_good <- clean_ok && ok == n && all(red | excused | by_variable) && all(reason_red)
cat(n, " defects, ", ok, " failed as expected; ", if (all_good) "ALL AS EXPECTED" else "NOT AS EXPECTED", "\n",
    sep = "")
unlink(tmp, recursive = TRUE)
if (!all_good) quit(status = 1L)
