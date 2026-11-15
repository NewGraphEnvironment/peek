# The rule that bars a candidate from *use* (research/dependencies.md, "The three verdicts"),
# as a function of one row of research/dependencies.csv. Sourced by
# data-raw/dependencies_measure.R, which writes its result into the CSV, and by
# data-raw/dependencies_rule_check.R, which recomputes it from the CSV and proves that a read
# that failed leaves a clause marked untested, never passed.
#
# A clause either fires (`out`), cannot be tested from what was read (`untested`), or passes.

# What a user installs apart from R packages even where CRAN ships binaries, matched by name in
# a requirement that is not marked optional, or as a package the candidate brings.
separate_install <- c(JAGS = "JAGS|rjags|jagsUI", Stan = "rstan|StanHeaders|cmdstanr",
                      ExifTool = "ExifTool", Python = "Python")
# Named in the tables beside them, and never a clause: CRAN's binaries carry these.
bundled <- c(GDAL = "GDAL", ImageMagick = "ImageMagick")
# Licence names that bar commercial use or redistribution.
restrictive <- "(^|[^A-Za-z])NC([^A-Za-z]|$)|non-?commercial|\\bACM\\b|no redistribution"
dep_sep <- " || " # between the entries of system_requirements_deps and deps_unresolved

blank <- function(x) is.null(x) || length(x) == 0 || is.na(x) || identical(as.character(x), "")
yes <- function(x) !blank(x) && isTRUE(as.logical(x))
no <- function(x) !blank(x) && isFALSE(as.logical(x))

# Every requirement the candidate carries, one entry each, without those marked optional.
requirements <- function(row) {
  own <- c(row$system_requirements, row$repo_system_requirements)
  brought <- unlist(strsplit(c(row$system_requirements_deps, row$deps_unresolved), dep_sep, fixed = TRUE))
  entries <- c(own, brought)
  entries <- entries[!is.na(entries) & nzchar(entries)]
  entries[!grepl("optional", entries, ignore.case = TRUE)]
}
needs_named <- function(row) {
  entries <- paste(requirements(row), collapse = dep_sep)
  labels <- c(separate_install, bundled)
  names(labels)[vapply(labels, grepl, logical(1), x = entries)]
}

rule_apply <- function(row, as_of) {
  out <- character(0)
  untested <- character(0)
  on_cran <- yes(row$on_cran)
  found <- yes(row$gh_found)
  ours <- identical(as.character(row$role), "our own")
  # The repo is the package's home unless its version is behind CRAN's.
  home <- found && !yes(row$repo_behind_cran)

  if (!on_cran && !found) out <- c(out, "no public source read")
  if (!blank(row$repo_named) && !found) untested <- c(untested, "the repo could not be read")

  if (on_cran || found) {
    licence <- if (on_cran) row$licence else row$repo_licence
    if (blank(licence)) {
      if (on_cran || yes(row$description_read)) {
        out <- c(out, "no licence stated")
      } else {
        untested <- c(untested, "licence")
      }
    } else if (grepl("^none", licence, ignore.case = TRUE)) {
      out <- c(out, "no licence stated")
    } else if (grepl(restrictive, licence, ignore.case = TRUE)) {
      out <- c(out, "licence bars commercial use or redistribution")
    } else if (grepl("^file LICEN[CS]E$", trimws(licence))) {
      untested <- c(untested, "licence terms (only a licence file is named)")
    }
  }

  if (found) {
    if (blank(row$archived) || blank(row$fork) || blank(row$mirror)) {
      untested <- c(untested, "archived, fork or mirror")
    } else {
      if (yes(row$archived)) out <- c(out, "archived")
      if (yes(row$mirror) || (yes(row$fork) && !yes(row$cran_names_repo))) out <- c(out, "a fork or mirror")
    }
  }

  if (on_cran) {
    if (blank(row$cran_checks) || blank(row$cran_flavors) || as.integer(row$cran_flavors) == 0) {
      untested <- c(untested, "CRAN checks")
    } else if (grepl("ERROR|FAILURE", row$cran_checks)) {
      out <- c(out, "CRAN check error")
    }
  }

  # No commit by a person in 12 months and no CRAN publication in 24. A recent CRAN release
  # settles it; otherwise it needs commits read from the package's home.
  old_cran <- !on_cran || blank(row$cran_published) || as.Date(row$cran_published) < as_of - 730
  if (old_cran && (on_cran || found)) {
    if (home && yes(row$commits_read) && !blank(row$commits_people)) {
      if (as.integer(row$commits_people) == 0) out <- c(out, "unmaintained")
    } else {
      untested <- c(untested, "unmaintained")
    }
  }

  if (on_cran || found) {
    if (blank(row$deps_installed)) {
      untested <- c(untested, "separate installs")
    } else {
      separate <- intersect(needs_named(row), names(separate_install))
      if (length(separate)) out <- c(out, paste("needs", paste(separate, collapse = " and ")))
    }
  }

  if (!on_cran && !ours) out <- c(out, "not on CRAN")
  list(out = paste(out, collapse = "; "), untested = paste(untested, collapse = "; "))
}

# Add the rule's three columns to a table of candidates. `own:` rows have nothing to judge.
rule_columns <- function(tab, as_of) {
  judged <- !startsWith(tab$package, "own:")
  res <- lapply(which(judged), function(i) rule_apply(as.list(tab[i, , drop = FALSE]), as_of))
  tab$needs_named <- tab$rule_out <- tab$rule_untested <- NA_character_
  tab$needs_named[judged] <- vapply(which(judged), function(i) {
    paste(needs_named(as.list(tab[i, , drop = FALSE])), collapse = "; ")
  }, character(1))
  tab$rule_out[judged] <- vapply(res, `[[`, character(1), "out")
  tab$rule_untested[judged] <- vapply(res, `[[`, character(1), "untested")
  tab
}
