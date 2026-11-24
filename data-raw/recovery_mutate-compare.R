# Compare two logs of data-raw/recovery_mutate.R row by row, and say whether they found the
# same thing (peek#63): the run with no mutation, and for every row its verdict, the tests it
# named, its counts and its red tests, then the noticed count and the tests no row turned red.
#
# Usage, from the package root:
#   Rscript data-raw/recovery_mutate-compare.R <log a> <log b>
#
# What a run's timing changes is left out: the header (the commit, the workers), the line
# printed as each row ends, every stamp and every row's seconds. So a run with rows side by
# side can be held to a run of the same commit with rows one after another.
#
# Exit status 1 if the logs differ in anything compared, or if either holds no rows.

mutate_log_read <- function(path) {
  x <- readLines(path, warn = FALSE)
  row_at <- grep("^[^ ]+ +(NOTICED|UNNOTICED) ", x)
  # a row is its verdict line, its tests line and its red lines, up to the next row
  ends <- c(row_at[-1] - 1L, length(x))
  rows <- lapply(seq_along(row_at), function(j) {
    block <- x[row_at[j]:ends[j]]
    tests <- block[2]
    if (!grepl("^   tests: ", tests)) stop(path, ": no tests line after the row at line ", row_at[j])
    list(
      id = sub(" .*", "", block[1]),
      verdict = sub("^[^ ]+ +([A-Z]+) .*", "\\1", block[1]),
      # the filter and the counts, less the stamp and the seconds in parentheses at the end
      tests = sub("  [(][^()]*[)]$", "", sub("^   tests: ", "", tests)),
      red = sort(sub("^      red: ", "", grep("^      red: ", block, value = TRUE)))
    )
  })
  names(rows) <- vapply(rows, function(r) r$id, "")
  never_at <- grep("tests turned red under at least one mutation", x)
  finished <- grep("^finished ", x)
  never <- if (length(never_at) == 1 && length(finished) == 1 && finished > never_at + 1) {
    sort(trimws(x[(never_at + 1):(finished - 1)]))
  } else {
    character()
  }
  list(
    rows = rows,
    base = sub("  [(][^()]*[)]$", "", grep("^no mutation: ", x, value = TRUE)),
    noticed = grep("mutations noticed$", x, value = TRUE),
    reddened = if (length(never_at)) x[never_at] else character(),
    never = never
  )
}

mutate_log_compare <- function(a, b) {
  found <- character()
  note <- function(...) found <<- c(found, paste0(...))
  if (!length(a$rows) || !length(b$rows)) note("a log holds no rows")
  if (!identical(names(a$rows), names(b$rows))) {
    note("the rows differ: only in a: ", paste(setdiff(names(a$rows), names(b$rows)), collapse = ", "),
         "; only in b: ", paste(setdiff(names(b$rows), names(a$rows)), collapse = ", "),
         if (setequal(names(a$rows), names(b$rows))) "; the same rows in another order" else "")
  }
  for (id in intersect(names(a$rows), names(b$rows))) {
    ra <- a$rows[[id]]
    rb <- b$rows[[id]]
    for (k in c("verdict", "tests")) {
      if (!identical(ra[[k]], rb[[k]])) note(id, ": ", k, " '", ra[[k]], "' against '", rb[[k]], "'")
    }
    if (!identical(ra$red, rb$red)) {
      note(id, ": red only in a: ", paste(setdiff(ra$red, rb$red), collapse = " | "),
           "; red only in b: ", paste(setdiff(rb$red, ra$red), collapse = " | "))
    }
  }
  for (k in c("base", "noticed", "reddened")) {
    if (!identical(a[[k]], b[[k]])) {
      note(k, ": '", paste(a[[k]], collapse = " "), "' against '", paste(b[[k]], collapse = " "), "'")
    }
  }
  if (!identical(a$never, b$never)) {
    note("no row turned red, only in a: ", paste(setdiff(a$never, b$never), collapse = " | "),
         "; only in b: ", paste(setdiff(b$never, a$never), collapse = " | "))
  }
  found
}

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2) stop("give two logs: Rscript data-raw/recovery_mutate-compare.R <log a> <log b>")
a <- mutate_log_read(args[1])
b <- mutate_log_read(args[2])
found <- mutate_log_compare(a, b)
cat("a:", args[1], "\nb:", args[2], "\n")
cat(sprintf("%d rows in a, %d in b; %d tests no row turned red in a, %d in b\n",
            length(a$rows), length(b$rows), length(a$never), length(b$never)))
if (length(found)) {
  cat(paste0("DIFFERENT: ", found), sep = "\n")
  quit(status = 1)
}
cat("SAME: every row's verdict, tests, counts and red tests, the run with no mutation,",
    "the noticed count and the tests no row turned red\n")
