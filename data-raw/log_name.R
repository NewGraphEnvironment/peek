# data-raw/log_name.R
# ---------------------------------------------------------------------------
# The name a check's log takes from the branch it runs on (#54), written once for
# data-raw/bayesian_alignment_check.R and data-raw/references_check.R.
#
# `log_path("<directory under data-raw/logs>", "<stem>")` gives
#   data-raw/logs/<directory>/<yyyymmdd>_<stem>.txt        on the default branch
#   data-raw/logs/<directory>/<yyyymmdd>_i<N>_<stem>.txt   on a branch named <N>-...
# and NA, with the reason as its `why`, on a detached HEAD, where git does not answer, or on a branch whose name
# starts with no issue number:
# no name is then safe from another run's, so the caller writes no log. The date is UTC. A branch whose name
# starts with digits and a dash is read as that issue's, whatever the digits mean: the repo names a feature
# branch `<N>-slug`.
#
# The issue number is read before the default branch: in a clone of a checkout that sits on a feature branch,
# `origin/HEAD` names that branch, and the other order would give its run the default branch's name.
# ---------------------------------------------------------------------------
log_path <- function(directory, stem) {
  git <- function(...) {
    out <- tryCatch(suppressWarnings(system2("git", c(...), stdout = TRUE, stderr = FALSE)), error = function(e) NULL)
    if (is.null(out) || length(attr(out, "status")) || !length(out)) NA_character_ else out[[1]]
  }
  branch <- git("symbolic-ref", "--short", "-q", "HEAD")
  default <- sub("^origin/", "", git("symbolic-ref", "--short", "-q", "refs/remotes/origin/HEAD"))
  if (is.na(default) || !nzchar(default)) default <- "main"
  if (is.na(branch)) {
    # no branch: HEAD is detached, or git could not answer at all, which the same call cannot tell apart
    inside <- git("rev-parse", "--is-inside-work-tree")
    why <- if (identical(inside, "true")) "HEAD is detached" else "git did not answer here"
    return(structure(NA_character_, why = why))
  }
  segment <- if (grepl("^[0-9]+-", branch)) {
    paste0("_i", sub("-.*$", "", branch))
  } else if (identical(branch, default)) {
    ""
  } else {
    return(structure(NA_character_, why = paste0("the branch ", branch, " is not ", default,
                                                 " and its name starts with no issue number")))
  }
  day <- format(Sys.time(), "%Y%m%d", tz = "UTC")
  file.path("data-raw", "logs", directory, paste0(day, segment, "_", stem, ".txt"))
}
