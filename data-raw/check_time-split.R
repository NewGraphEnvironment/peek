# Did splitting the three slow recovery test files move code and change nothing (peek#151)?
#
# Usage, from the package root:
#   Rscript data-raw/check_time-split.R <base commit> [<base table> <split table>]
#
# CODE: for each model, the parsed top-level expressions of its test file at <base commit> are
# those of its two files here and its functions in helper-recovery.R, as a multiset: every
# test_that() call, loop and definition, with run_design() read as run_<model>(). So no test
# name, seed, repeat count, tolerance or expectation changed. Comments are not compared.
#
# FILTERS, with two tables of data-raw/check_time.R (the tree at <base commit> and this one):
# for each row of data-raw/recovery_mutate.R, the tests its `tests` pattern picks here are the
# tests it picked there, by model family (a file's name less its -hard) and test name.
#
# Exits 1 where either differs.

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% c(1, 3))
base <- args[1]

at_base <- function(path) {
  text <- system2("git", c("show", shQuote(paste0(base, ":", path))), stdout = TRUE)
  stopifnot(is.null(attr(text, "status")))
  text
}
parsed <- function(text) as.list(parse(text = text, keep.source = FALSE, encoding = "UTF-8"))
here <- function(path) parsed(readLines(path, encoding = "UTF-8"))
shown <- function(e) paste(deparse(e, control = "all"), collapse = "\n")

renamed <- function(e, to) {
  if (is.name(e)) return(if (identical(e, quote(run_design))) as.name(to) else e)
  if (is.call(e)) for (i in seq_along(e)) if (!is.null(e[[i]])) e[[i]] <- renamed(e[[i]], to)
  e
}
defines <- function(e) if (is.call(e) && identical(e[[1]], as.name("<-")) && is.name(e[[2]])) as.character(e[[2]]) else ""

same <- TRUE
helper <- here("tests/testthat/helper-recovery.R")
stopifnot(identical(
  sort(vapply(helper, defines, "")), sort(c("run_occupancy", "run_multiscale", "run_overlap", "flag_share"))
))
for (m in c("occupancy", "multiscale", "overlap")) {
  run <- paste0("run_", m)
  old <- lapply(parsed(at_base(sprintf("tests/testthat/test-recovery-%s.R", m))), renamed, to = run)
  new <- c(
    here(sprintf("tests/testthat/test-recovery-%s.R", m)),
    here(sprintf("tests/testthat/test-recovery-%s-hard.R", m)),
    helper[vapply(helper, defines, "") %in% c(run, "flag_share")]
  )
  old <- sort(vapply(old, shown, ""), method = "radix")
  new <- sort(vapply(new, shown, ""), method = "radix")
  if (identical(old, new)) {
    cat("code,", m, ": the same", length(old), "top-level expressions\n")
  } else {
    same <- FALSE
    cat("code,", m, ": differs\n")
    cat(paste("only at the base:\n", setdiff(old, new)), sep = "\n")
    cat(paste("only here:\n", setdiff(new, old)), sep = "\n")
  }
}

if (length(args) == 3) {
  rows <- function(exprs) {
    e <- Filter(function(e) identical(defines(e), "mutations"), exprs)
    stopifnot(length(e) == 1)
    m <- eval(e[[1]][[3]], new.env(parent = baseenv()))
    stats::setNames(vapply(m, function(r) r$tests, ""), vapply(m, function(r) r$id, ""))
  }
  table_of <- function(path) {
    lines <- readLines(path, encoding = "UTF-8")
    x <- utils::read.csv(text = lines[!startsWith(lines, "# ")], encoding = "UTF-8")
    x$stem <- sub("[.][rR]$", "", sub("^test-?", "", x$file))
    x$key <- paste(sub("-hard$", "", x$stem), x$test, x$expectations, x$failed, x$skipped, sep = " | ")
    x
  }
  picks <- function(x, pattern) sort(x$key[grepl(pattern, x$stem)], method = "radix")
  before <- rows(parsed(at_base("data-raw/recovery_mutate.R")))
  after <- rows(here("data-raw/recovery_mutate.R"))
  stopifnot(identical(names(before), names(after)), !anyDuplicated(names(before)))
  old <- table_of(args[2])
  new <- table_of(args[3])
  differs <- names(before)[!vapply(names(before), function(id) {
    identical(picks(old, before[[id]]), picks(new, after[[id]]))
  }, logical(1))]
  changed <- names(before)[before != after]
  cat("filters,", length(before), "rows,", length(changed), "with a changed pattern:", paste(changed, collapse = ", "), "\n")
  if (length(differs)) {
    same <- FALSE
    cat("filters: these rows pick other tests:", paste(differs, collapse = ", "), "\n")
  } else {
    cat("filters: every row picks the same tests, with the same counts, as at the base\n")
  }
}
quit(status = if (same) 0L else 1L)
