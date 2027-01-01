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

# One number per row for the place its values hold in `cols`, in order of first appearance. A
# column's values are told apart by `match()`, which holds a name spelled in Latin-1 and in UTF-8
# as one name in every locale, where pasting the text holds them apart in a C locale (peek#140);
# the codes are then pasted, so no name's characters can join another's. A missing value is a
# value, so a unit with no replicate is one unit.
records_key <- function(x, cols) {
  k <- do.call(paste, c(lapply(x[cols], function(v) match(v, unique(v))), sep = " "))
  match(k, unique(k))
}

# One key per survey unit: survey, site, visit and replicate. A unit with no replicate is one
# unit; a unit with the text "NA" for its replicate is another, and a visit that has both is
# refused by `pk_records_check()`, which reads a visit with a replicate on some rows and not
# others as a table it cannot read.
records_unit_key <- function(x) {
  records_key(x, c("survey", "site", "visit", "replicate"))
}

# A string as UTF-8 text where it is declared Latin-1, and as given otherwise: `paste()` of
# Latin-1 text in a C locale writes its bytes as the escapes `<e8>`, and `enc2utf8()` of text
# of unknown encoding would do the same.
records_text <- function(v) {
  v <- as.character(v)
  l <- !is.na(v) & Encoding(v) == "latin1"
  if (any(l)) v[l] <- enc2utf8(v[l])
  v
}

# Each string as the first spelling of its name, in UTF-8 where it is declared Latin-1: a name
# the table spells two ways is then one string, as `match()` holds it.
records_first <- function(v) {
  u <- unique(v)
  records_text(u[match(v, u)])
}

# The offsets from UTC a clock is set to, in hours: the least and the most.
records_offset_range <- c(-12, 14)

# The seconds to add to each row's times to read them on its cameras' clock (peek#125): the hours
# in `utc_offset`, the clock's lead on UTC. Every step that cuts time into days adds this before
# it cuts, so a day begins at the cameras' midnight. It is 0 in a table with no such column,
# whose days are UTC days, and where the offset is `NA`, since those times are a camera's clock
# as written, so their midnight is the cameras' already. `NA` typed by hand and a blank column of
# a CSV are logical, so a column of nothing but `NA` is read whatever its type.
records_clock <- function(x) {
  h <- x[["utc_offset"]]
  if (is.null(h) || all(is.na(h))) return(rep(0, nrow(x)))
  if (!is.numeric(h) || !is.null(dim(h))) {
    chk::abort_chk("`utc_offset` must be a number, the hours the cameras' clock was ahead of UTC, or `NA`.")
  }
  # `NaN` is a missing number too, and `match()` would hold it apart from `NA`
  h[is.na(h)] <- NA
  off <- h[!is.na(h) & (h < records_offset_range[1] | h > records_offset_range[2])]
  if (length(off)) {
    chk::abort_chk("`utc_offset` must lie from ", records_offset_range[1], " to ", records_offset_range[2],
                   " hours, the offsets clocks are set to; it holds ", off[1], ".")
  }
  unit <- records_unit_key(x)
  pair <- !duplicated(data.frame(unit, match(h, unique(h))))
  two <- unique(unit[pair][duplicated(unit[pair])])
  if (length(two)) {
    chk::abort_chk(
      length(two), if (length(two) == 1L) " survey unit has" else " survey units have", " more than one ",
      "`utc_offset`, so its times are on no one clock, for example ", records_unit_label(x, match(two[1], unit)), "."
    )
  }
  ifelse(is.na(h), 0, h) * 3600
}

# A unit as a reader would name it, for a message, from the characters of row `row` of the
# table: its first row's own text. A missing replicate reads `NA`, as it does in the table.
records_unit_label <- function(x, row, cols = c("survey", "site", "visit", "replicate")) {
  paste(vapply(cols, function(col) records_text(x[[col]][row]), character(1), USE.NAMES = FALSE), collapse = " / ")
}

# The readers: each turns one source's files on disk into the table. No reader is on a fit's
# path, so none is in a model's list of recovery sources (`recovery_sources`, R/recovery.R),
# and they are listed here rather than in `recovery_sources_none`: that list sits in
# R/recovery.R, which every model's code digest reads, so adding a reader there would call for
# every logged recovery run again. `tests/testthat/test-recovery-bundle.R` reads both lists.
# Unlike the columns above, it stays here when the schema moves to crate: it is peek's own.
records_readers <- c(
  "R/pk_records_fdis.R", "R/pk_records_wi.R", "R/records-wi.R", "R/records-wi-checks.R", "R/pk_records_pcr_long.R",
  "R/pk_records_pcr_wide.R", "R/records-pcr.R", "R/pk_records_dwca.R", "R/records-dwca.R"
)

# The steps after the read that were added once every model had a logged run, and are on no
# fit's path: each turns the table into an estimator's input, which a caller then passes to
# the fit (`pk_history_days()`'s is a covariate), or into a table the steps before a fit take, as
# `pk_history_units()` and `pk_records_pool()` do. Like the
# readers they are listed here, outside `recovery_sources_none` in
# R/recovery.R, so adding one moves no model's code digest and calls for no logged run.
# `tests/testthat/test-recovery-bundle.R` reads this list too.
records_steps <- c(
  "R/pk_history_times.R", "R/pk_history_units.R", "R/pk_history_days.R", "R/pk_history_matrix.R",
  "R/pk_records_pool.R"
)
