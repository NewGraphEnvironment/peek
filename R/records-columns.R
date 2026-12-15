# The detection-record table's columns, written once (peek#2). `pk_records_check()` checks a
# table against them, its documentation prints them, and `research/records.md` is held to
# them by a test. They move to crate when the schema is registered there.
#
# `type` is one of: text (character), time (POSIXct in UTC), number (numeric), detected
# (0, 1 or NA). `na_ok` says whether a value may be missing; every column must be present.
records_columns <- data.frame(
  name = c(
    "survey", "site", "visit", "replicate", "start", "end", "effort", "effort_unit", "time", "taxon",
    "detected", "count"
  ),
  type = c(
    "text", "text", "text", "text", "time", "time", "number", "text", "time", "text", "detected", "number"
  ),
  na_ok = c(FALSE, FALSE, FALSE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE, TRUE),
  meaning = c(
    "The dataset the unit belongs to.",
    "The place whose state is asked about.",
    "One occasion at the site: a deployment, a site visit, a water sample.",
    "A repeat within the visit: a pass, a PCR replicate, an hour.",
    "When the unit began, in UTC.",
    "When the unit ended, in UTC.",
    "How much looking the unit holds, in `effort_unit`.",
    "The unit of `effort`: `day`, `s`, `hour`.",
    "The instant of the detection, in UTC, where the source has one.",
    "The name as the source wrote it. `NA` on a unit's no-taxon row.",
    "Whether the unit detected the taxon.",
    "How many were recorded."
  ),
  stringsAsFactors = FALSE
)

# How each type reads in a sentence.
records_types <- c(
  text = "text", time = "a time (`POSIXct`, time zone UTC)", number = "a number", detected = "0, 1 or `NA`"
)

# The columns as an Rd table, for the documentation of `pk_records_check()`.
records_columns_rd <- function() {
  code <- function(x) gsub("`([^`]*)`", "\\\\code{\\1}", x)
  rows <- paste0(
    "\\code{", records_columns$name, "} \\tab ", code(records_types[records_columns$type]),
    " \\tab ", ifelse(records_columns$na_ok, "yes", "no"), " \\tab ", code(records_columns$meaning)
  )
  head <- paste0("\\strong{", c("column", "holds", "may be missing", "meaning"), "}", collapse = " \\tab ")
  paste0("\\tabular{llll}{\n", head, " \\cr\n", paste(rows, collapse = " \\cr\n"), "\n}")
}

# One key per survey unit: survey, site, visit and replicate. A unit with no replicate is one
# unit; it cannot meet a replicate named "NA" in its visit, since a visit has a replicate on
# every row or on none.
records_unit_key <- function(x) {
  paste(x$survey, x$site, x$visit, x$replicate, sep = "\002")
}

# A unit's key as a reader would name it, for a message.
records_unit_label <- function(key) {
  gsub("\002", " / ", key, fixed = TRUE)
}

# The readers: each turns one source's files on disk into the table. No reader is on a fit's
# path, so none is in a model's list of recovery sources (`recovery_sources`, R/recovery.R),
# and they are listed here rather than in `recovery_sources_none`: that list sits in
# R/recovery.R, which every model's code digest reads, so adding a reader there would call for
# every logged recovery run again. `tests/testthat/test-recovery-bundle.R` reads both lists.
# Unlike the columns above, it stays here when the schema moves to crate: it is peek's own.
records_readers <- c("R/pk_records_fdis.R", "R/pk_records_wi.R", "R/records-wi.R", "R/records-wi-checks.R")

# The steps after the read that were added once every model had a logged run, and are on no
# fit's path: each turns the table into an estimator's input, which a caller then passes to
# the fit, or into a table the steps before a fit take, as `pk_history_units()` does. Like the
# readers they are listed here, outside `recovery_sources_none` in
# R/recovery.R, so adding one moves no model's code digest and calls for no logged run.
# `tests/testthat/test-recovery-bundle.R` reads this list too.
records_steps <- c("R/pk_history_times.R", "R/pk_history_units.R")
