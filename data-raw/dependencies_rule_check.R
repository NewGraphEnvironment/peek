# Check the rule against research/dependencies.csv, offline, in a second or two (peek#7).
#
#   Rscript data-raw/dependencies_rule_check.R
#
# 1. Recompute the rule from the CSV as written and compare it with the columns the measuring
#    script stored: the rule reads the same from the file as from memory.
# 2. Take every candidate the rule passes clean, write into its row what each read would have
#    written had it failed, and require the clause named for it. A failed read must leave its
#    own clause untested (or fire it); it must never leave the row clean, except where the read
#    feeds no clause, which is stated and checked too. Then a list of known answers, for the
#    clauses today's measurements do not happen to trigger.
# It stops with an error on any mismatch.

source("data-raw/dependencies_rule.R")

tab <- utils::read.csv("research/dependencies.csv", na.strings = "", stringsAsFactors = FALSE)
as_of <- as.Date(unique(stats::na.omit(tab$measured_on)))
stopifnot(length(as_of) == 1)
judged <- tab[!startsWith(tab$package, "own:"), ]
text <- function(x) ifelse(is.na(x), "", x)

# ---- 1. the stored columns are what the rule gives from the file ---------------------------
again <- rule_columns(tab, as_of)
for (col in c("rule_out", "rule_untested", "needs_named")) {
  same <- text(again[[col]]) == text(tab[[col]])
  if (!all(same)) {
    stop(col, " differs from the stored column for: ", paste(tab$package[!same], collapse = ", "))
  }
}
cat("recomputed", nrow(judged), "rows from the CSV: rule_out, rule_untested and needs_named all match\n")

# ---- 2. what each failed read would have written ---------------------------------------------
repo_cols <- c(
  "repo", "visibility", "cran_names_repo", "repo_behind_cran", "fork", "archived", "mirror",
  "description_read", "repo_version", "repo_licence", "repo_system_requirements", "tree_read",
  "has_src", "commits_read", "commits_people", "response_read"
)
set_na <- function(row, cols) {
  row[cols] <- NA
  row
}
failures <- list(
  "the repo read" = function(row) {
    row <- set_na(row, repo_cols)
    row$gh_found <- FALSE
    if (!row$on_cran) row <- set_na(row, c("deps_installed", "deps_unresolved", "system_requirements_deps"))
    row
  },
  "the DESCRIPTION read" = function(row) {
    row <- set_na(row, c("repo_version", "repo_licence", "repo_system_requirements", "repo_behind_cran"))
    row$description_read <- FALSE
    if (!row$on_cran) row <- set_na(row, c("deps_installed", "deps_unresolved", "system_requirements_deps"))
    row
  },
  "the commits read" = function(row) {
    row <- set_na(row, c("commits_people", "response_read"))
    row$commits_read <- FALSE
    row
  },
  "the file listing" = function(row) {
    row <- set_na(row, "has_src")
    row$tree_read <- FALSE
    row
  },
  "CRAN's check results" = function(row) {
    row$cran_checks <- NA
    row$cran_flavors <- 0L
    row
  },
  "the licence" = function(row) set_na(row, c("licence", "repo_licence")),
  "the archived and fork flags" = function(row) set_na(row, c("archived", "fork", "mirror"))
)
# Which clean rows each failure must mark, and with which clause: every label listed must
# appear, so one clause flipping the row cannot hide another that passed. Any other row must
# stay clean.
recent_cran <- function(row) row$on_cran && as.Date(row$cran_published) >= as_of - 730
must_mark <- list(
  "the repo read" = function(row) if (row$gh_found) "the repo could not be read",
  # CRAN supplies the licence and the dependencies of a package it carries.
  "the DESCRIPTION read" = function(row) if (row$gh_found && !row$on_cran) c("licence", "separate installs"),
  # A CRAN release in the last 24 months settles "unmaintained" without the commits.
  "the commits read" = function(row) if (row$gh_found && !recent_cran(row)) "unmaintained",
  # Feeds the "compiled" label in the tables, and no clause.
  "the file listing" = function(row) NULL,
  "CRAN's check results" = function(row) if (row$on_cran) "CRAN checks",
  "the licence" = function(row) "no licence stated",
  "the archived and fork flags" = function(row) if (row$gh_found) "archived, fork or mirror"
)
stopifnot(identical(names(failures), names(must_mark)))

marks <- function(res) unlist(strsplit(c(res$out, res$untested), "; ", fixed = TRUE))
is_clean <- function(res) length(marks(res)) == 0
clean <- judged[text(judged$rule_out) == "" & text(judged$rule_untested) == "", ]
stopifnot(nrow(clean) > 0)
cat("\n", nrow(clean), " of ", nrow(judged), " candidates pass every clause; each read failed in turn:\n", sep = "")
cat(sprintf("%-28s %9s %9s %9s  %s\n", "failed read", "must mark", "marked", "stay", "wrong"))
wrong_all <- character(0)
for (name in names(failures)) {
  expect <- right <- logical(nrow(clean))
  for (i in seq_len(nrow(clean))) {
    row <- as.list(clean[i, , drop = FALSE])
    want <- must_mark[[name]](row)
    got <- rule_apply(failures[[name]](row), as_of)
    expect[i] <- length(want) > 0
    right[i] <- if (expect[i]) all(want %in% marks(got)) else is_clean(got)
  }
  wrong <- clean$package[!right]
  cat(sprintf("%-28s %9d %9d %9d  %s\n", name, sum(expect), sum(expect & right), sum(!expect & right),
              if (length(wrong)) paste(wrong, collapse = ", ") else "none"))
  if (length(wrong)) wrong_all <- c(wrong_all, paste0(name, ": ", paste(wrong, collapse = ", ")))
}
if (length(wrong_all)) stop("the rule mishandles a failed read: ", paste(wrong_all, collapse = "; "))

# ---- 2b. known answers, for what today's measurements do not happen to contain ----------------
# Each case edits one passing row that is on CRAN with a repo read, and names the result.
base <- as.list(clean[clean$on_cran & clean$gh_found, , drop = FALSE][1, ])
old <- as.character(as_of - 800)
cases <- list(
  list("unchanged", list(), out = "", untested = ""),
  list("no commit by a person, old CRAN release", list(cran_published = old, commits_people = 0L),
       out = "unmaintained", untested = ""),
  list("commits by people, old CRAN release", list(cran_published = old, commits_people = 5L),
       out = "", untested = ""),
  list("no commit by a person, recent CRAN release", list(commits_people = 0L), out = "", untested = ""),
  list("no commits, old release, but the repo is behind CRAN",
       list(cran_published = old, commits_people = 0L, repo_behind_cran = TRUE),
       out = "", untested = "unmaintained"),
  list("archived", list(archived = TRUE), out = "archived", untested = ""),
  list("a mirror", list(mirror = TRUE), out = "a fork or mirror", untested = ""),
  list("a fork CRAN does not name", list(fork = TRUE, cran_names_repo = FALSE),
       out = "a fork or mirror", untested = ""),
  list("a fork, with no word from CRAN", list(fork = TRUE, cran_names_repo = NA),
       out = "a fork or mirror", untested = ""),
  list("a fork CRAN names as the home", list(fork = TRUE, cran_names_repo = TRUE), out = "", untested = ""),
  list("a check ERROR", list(cran_checks = "OK 11, ERROR 2"), out = "CRAN check error", untested = ""),
  list("licence None.", list(licence = "None."), out = "no licence stated", untested = ""),
  list("a non-commercial licence", list(licence = "CC BY-NC 4.0"),
       out = "licence bars commercial use or redistribution", untested = ""),
  list("only a licence file named", list(licence = "file LICENSE"), out = "",
       untested = "licence terms (only a licence file is named)"),
  list("a licence with a file beside it", list(licence = "MIT + file LICENSE"), out = "", untested = ""),
  list("requires Python", list(system_requirements = "Python (>= 3.8)"), out = "needs Python", untested = ""),
  list("Python, optional", list(system_requirements = "Python (>= 3.8) (optional; one function)"),
       out = "", untested = ""),
  list("an import brings JAGS",
       list(system_requirements_deps = paste0("xml2 (libxml2)", dep_sep, "rjags (JAGS 4.x.y)")),
       out = "needs JAGS", untested = ""),
  list("an import nobody could follow is cmdstanr", list(deps_unresolved = paste0("timer", dep_sep, "cmdstanr")),
       out = "needs Stan", untested = ""),
  list("an import brings GDAL", list(system_requirements_deps = "sf (GDAL (>= 2.0.1), GEOS, PROJ)"),
       out = "", untested = ""),
  list("not on CRAN, not ours", list(on_cran = FALSE), out = "not on CRAN", untested = ""),
  list("not on CRAN, ours", list(on_cran = FALSE, role = "our own"), out = "", untested = ""),
  list("no source at all", list(on_cran = FALSE, gh_found = FALSE, repo_named = NA),
       out = "no public source read; not on CRAN", untested = "")
)
cat("\nknown answers, edits to ", base$package, ":\n", sep = "")
bad <- character(0)
for (case in cases) {
  row <- base
  for (col in names(case[[2]])) row[[col]] <- case[[2]][[col]]
  got <- rule_apply(row, as_of)
  ok <- identical(got$out, case$out) && identical(got$untested, case$untested)
  cat(sprintf("  %-4s %s\n", if (ok) "ok" else "BAD", case[[1]]))
  if (!ok) bad <- c(bad, sprintf("%s: got out '%s', untested '%s'", case[[1]], got$out, got$untested))
}
if (length(bad)) stop("the rule gives a wrong answer: ", paste(bad, collapse = " | "))

# ---- 3. the clause that matches words ---------------------------------------------------------
# Every requirement that names something from `separate_install` and is marked optional, so is
# left out of the clause: listed for a person to read, since "optional" is the word trusted.
cat("\nrequirements naming a separate install but marked optional (left out of the clause):\n")
shown <- 0
for (i in seq_len(nrow(judged))) {
  row <- as.list(judged[i, , drop = FALSE])
  entries <- c(row$system_requirements, row$repo_system_requirements,
               unlist(strsplit(text(row$system_requirements_deps), dep_sep, fixed = TRUE)))
  entries <- entries[!is.na(entries) & nzchar(entries)]
  hit <- entries[grepl("optional", entries, ignore.case = TRUE) &
                   grepl(paste(separate_install, collapse = "|"), entries)]
  for (e in unique(hit)) {
    cat("  ", row$package, ": ", substr(e, 1, 110), "\n", sep = "")
    shown <- shown + 1
  }
}
if (shown == 0) cat("  none\n")
cat("\nrule check passed\n")
