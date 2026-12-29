#' Read several taxa as one species
#'
#' Some surveys cannot always tell two species apart, or write them under one another's names:
#' bull trout and Dolly Varden in electrofishing records, two deer in night pictures. Asked for
#' one of the names, [pk_history_build()] reads a unit that detected only the other as a miss,
#' unless the table says the unit could not tell.
#' `pk_records_pool()` takes the table and gives it back with the names read as one species,
#' under a name of its own, so histories, catches and the species matrix all see that species.
#'
#' Renaming the taxa in the table does not do it. Where a unit detected both at one `time`, or
#' with no `time` as an electrofishing pass does, the table then says one thing twice and
#' [pk_records_check()] refuses it. Where a unit did not detect one and could not say of the
#' other, the table is refused or the unit reads as a miss.
#'
#' @section What a unit says of the pool:
#' What its names say together, each read as [pk_history_build()] reads it: detected where any
#' name was detected; otherwise unknown where any name is unknown; otherwise not detected. So
#' the pool's history is the names' own histories put together, cell by cell, whatever a visit
#' is.
#'
#' Each survey in the table is read by the names it holds. A name in no row of the table is left
#' out with a warning, since it may be misspelt. One that only another survey of the table holds
#' is left out where it is not held, without one.
#'
#' @section The rows that come back:
#' The pool's rows take the place of the names' own, so each detection is in the table once;
#' keep the table you started with for the separate species. A unit with no row for any of the
#' names is left as it is. In any other:
#' \itemize{
#'   \item Where a name was detected, there is one row for each `time` one was detected at. Two
#'     names at one time are one row, with their counts added, or no `count` where one of them has
#'     none.
#'   \item Where none was, there is one row, with `detected` `NA` or 0. The `count` of a row of 0
#'     is 0 where every row it stands for has 0; any other is `NA`.
#'   \item Where every detection has a `time` and a row of one of the names says unknown, one
#'     unknown row is kept beside the detections: a camera that saw one species in its first week
#'     and cannot say of the other does not know what it missed in its second.
#' }
#' A pooled row sits where the first row it stands for was. Columns beyond the table's own, such as
#' a pass's `KEY`, are kept where the rows made into one agree and are `NA` where they differ; a
#' column that is a list or a matrix is `NA` on such a row.
#'
#' @section What it cannot know:
#' \itemize{
#'   \item A joint code, such as `BT/DV` for a char that is either, is a name of its own. Leave it
#'     out of `taxa` and a unit that detected only it is not a detection of the pool: it is
#'     unknown where the table says the code hides the others, as [pk_records_fdis()] writes it,
#'     and a miss where it does not. What was counted under a code left out is not in the count.
#'   \item Where one name was counted and another is unknown, the count is the least that was
#'     caught.
#'   \item Counts at one `time` are added, so one animal given two names in the same second is
#'     counted twice.
#'   \item Pool before [pk_events_group()], which numbers the events of each taxon apart; a
#'     table with its column `event` is refused. One animal given two names is then one event, not
#'     two, which can move the times of day [pk_history_times()] gives for every species a
#'     little, since it takes the survey's average sunrise and sunset over all the events.
#' }
#'
#' @param x A data frame of detection records: see [pk_records_check()], which is run first.
#' @param taxa The taxa to read as one, as the table writes them: one string or more.
#' @param name What the pool is called in `taxon`. One string. It may be one of `taxa`, and is
#'   refused where it names another taxon of the table.
#'
#' @return `x`, checked, with the rows of `taxa` replaced by the pool's and `count` as a decimal
#'   number (a double). It passes [pk_records_check()]. A table that holds none of `taxa` comes
#'   back checked and otherwise as it was. Attributes a reader added are dropped, as
#'   `pk_records_check()` drops them.
#'
#' @seealso [pk_history_build()], [pk_history_matrix()], [pk_records_fdis()],
#'   [pk_records_check()]
#' @export
#' @examples
#' # two electrofishing passes at each of two sites: bull trout (BT) and Dolly Varden (DV),
#' # written for one another
#' no_time <- as.POSIXct(NA, tz = "UTC")
#' x <- data.frame(
#'   survey = "creek", site = c("a", "a", "a", "b", "b"), visit = "2024-08",
#'   replicate = c("1", "1", "2", "1", "2"), start = no_time, end = no_time, effort = 600,
#'   effort_unit = "s", time = no_time, taxon = c("DV", "BT", "BT", "DV", NA),
#'   detected = c(1L, 1L, 1L, 1L, 0L), count = c(2, 1, 1, 3, NA)
#' )
#' # bull trout alone: the first pass at site b reads as a miss
#' pk_history_build(x, "BT", visit = "replicate")
#'
#' char <- pk_records_pool(x, taxa = c("BT", "DV"), name = "char")
#' char[c("site", "replicate", "taxon", "detected", "count")]
#' pk_history_build(char, "char", visit = "replicate")
#'
#' # the catch on each pass, as a removal fit takes it
#' pk_history_build(char, "char", visit = "replicate", count = TRUE)
pk_records_pool <- function(x, taxa, name) {
  taxa <- matrix_taxa(taxa)
  chk::chk_string(name)
  if (suppressWarnings(grepl("^[\\h\\v]*$", name, perl = TRUE))) {
    chk::abort_chk("`name` is empty or white space alone.")
  }
  x <- pk_records_check(x)
  if ("event" %in% names(x)) {
    chk::abort_chk(
      "`x` has a column `event`, whose events were numbered for each taxon apart. Run `pk_records_pool()` before ",
      "`pk_events_group()`."
    )
  }
  if (name %in% setdiff(x$taxon, taxa)) {
    chk::abort_chk("`x` already names a taxon \"", records_text(name), "\", which is not one of `taxa`.")
  }
  if (!nrow(x)) return(x)
  # a unit whose rows give two offsets is refused here, as a history refuses it: with its rows
  # made one, nothing after this could tell
  records_clock(x)
  unseen <- !taxa %in% x$taxon
  if (any(unseen)) {
    warning("No row of `x` names the taxon ", paste0("\"", records_text(taxa[unseen]), "\"", collapse = ", "),
            ", so it adds nothing to \"", records_text(name), "\".", call. = FALSE)
  }
  mine <- x$taxon %in% taxa
  if (!any(mine)) return(x)

  ui <- records_unit_key(x)
  among <- function(rows) seq_len(max(ui)) %in% ui[rows]
  unknown <- pool_unknown(x, ui, taxa)
  seen <- mine & x$detected %in% 1L
  # a unit that detected a name keeps, of its other rows, one that says unknown, which speaks for
  # the time with no detection. Not beside a detection with no `time`: that row says no more than
  # the detection does, and the table check takes the two as one taxon said twice
  beside <- is.na(x$detected) & !among(seen & is.na(x$time))[ui]
  other <- mine & !seen & (!among(seen)[ui] | beside)

  # the rows that become one: a unit's at one time. No unit has here both a detection with no
  # `time` and a row that is not a detection, so its rows with no `time` are all of one kind
  row <- which(seen | other)
  one <- records_key(list(unit = ui[row], time = as.numeric(x$time[row])), c("unit", "time"))
  first <- row[!duplicated(one)]
  count <- as.numeric(tapply(x$count[row], one, sum))
  for (col in setdiff(names(x), records_columns$name)) {
    v <- x[[col]]
    wide <- length(dim(v)) > 1L
    if (!wide) {
      v <- v[row]
      # what tapply() gives is an array of one dimension, and holds one value a row
      dim(v) <- NULL
    }
    differ <- first[tabulate(one) > 1L & !units_agree(v, one)]
    if (!length(differ)) next
    if (wide) x[[col]][differ, ] <- NA else x[[col]][differ] <- NA
  }
  says <- ifelse(seen[first], 1L, ifelse(unknown[ui[first]], NA_integer_, 0L))
  x$taxon[first] <- name
  x$detected[first] <- says
  x$count[first] <- ifelse(is.na(says), NA_real_, count)
  # nothing above can make a table the check refuses: this holds that if the code changes
  pk_records_check(x[!mine | seq_along(mine) %in% first, , drop = FALSE])
}

# For each unit, whether what it says of any of `taxa` where it did not detect it is unknown:
# each name is read by `history_state()`, as its own history would be. A name is asked only of
# the surveys that hold it. In any other it is a name in no row, which would be unknown wherever
# a unit's no-taxon row is, and make unknown what the names held say was not caught.
pool_unknown <- function(x, ui, taxa) {
  survey <- match(x$survey, x$survey)
  of_unit <- survey[!duplicated(ui)]
  says <- lapply(taxa, function(taxon) {
    of_unit %in% survey[x$taxon %in% taxon] & is.na(history_state(x, ui, taxon)$rest)
  })
  Reduce(`|`, says)
}
