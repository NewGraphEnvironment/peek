# Check the rule against research/dependencies.csv, offline, in a second or two (peek#7).
#
#   Rscript data-raw/dependencies_rule_check.R
#
# 1. Recompute the rule from the CSV as written and compare it with the columns the measuring
#    script stored: the rule reads the same from the file as from memory.
# 2. Take every candidate the rule passes clean, write into its row what each read would have
#    written had it failed, and require the result the table below states. A failed read must
#    leave a clause untested (or fire one); it must never leave the row clean, except where the
#    read feeds no clause, which is stated and checked too.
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
# Which clean rows each failure must take out of "clean". Anything else must stay clean.
recent_cran <- function(row) row$on_cran && as.Date(row$cran_published) >= as_of - 730
must_flip <- list(
  "the repo read" = function(row) row$gh_found,
  # CRAN supplies the licence and the dependencies of a package it carries.
  "the DESCRIPTION read" = function(row) row$gh_found && !row$on_cran,
  # A CRAN release in the last 24 months settles "unmaintained" without the commits.
  "the commits read" = function(row) row$gh_found && !recent_cran(row),
  # Feeds the "compiled" label in the tables, and no clause.
  "the file listing" = function(row) FALSE,
  "CRAN's check results" = function(row) row$on_cran,
  "the licence" = function(row) TRUE,
  "the archived and fork flags" = function(row) row$gh_found
)
stopifnot(identical(names(failures), names(must_flip)))

is_clean <- function(res) !nzchar(res$out) && !nzchar(res$untested)
clean <- judged[text(judged$rule_out) == "" & text(judged$rule_untested) == "", ]
stopifnot(nrow(clean) > 0)
cat("\n", nrow(clean), " of ", nrow(judged), " candidates pass every clause; each read failed in turn:\n", sep = "")
cat(sprintf("%-28s %9s %9s %9s  %s\n", "failed read", "must flip", "flipped", "stay", "wrong"))
wrong_all <- character(0)
for (name in names(failures)) {
  expect <- flipped <- logical(nrow(clean))
  for (i in seq_len(nrow(clean))) {
    row <- as.list(clean[i, , drop = FALSE])
    expect[i] <- isTRUE(must_flip[[name]](row))
    flipped[i] <- !is_clean(rule_apply(failures[[name]](row), as_of))
  }
  wrong <- clean$package[expect != flipped]
  cat(sprintf("%-28s %9d %9d %9d  %s\n", name, sum(expect), sum(flipped), sum(!flipped),
              if (length(wrong)) paste(wrong, collapse = ", ") else "none"))
  wrong_all <- c(wrong_all, paste(name, wrong, sep = ": ")[seq_along(wrong)])
  # A failure that flips nothing at all proves nothing, unless that is the stated expectation.
  if (any(expect) && !any(flipped)) wrong_all <- c(wrong_all, paste(name, "flipped no row"))
}
if (length(wrong_all)) stop("the rule mishandles a failed read: ", paste(wrong_all, collapse = "; "))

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
