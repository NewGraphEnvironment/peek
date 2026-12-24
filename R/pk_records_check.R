#' Check a table of detection records
#'
#' Every survey reaches peek as one table: what each stretch of looking found, for each
#' taxon. `pk_records_check()` says whether a data frame is that table. It stops with every
#' problem it found in one message, so a table is not fixed one problem at a time: first every
#' column that is missing or holds the wrong type, and once the columns are right, everything
#' wrong with the rows. The
#' steps after it ([pk_events_group()], [pk_effort_tally()], [pk_history_build()]) run it
#' first, so they never work on a table that would mislead them.
#'
#' @section What a row is:
#' A *survey unit* is one stretch of looking: a camera deployment, an electrofishing pass, a
#' PCR replicate. It is named by `survey`, `site`, `visit` and `replicate`, and every row of a
#' unit carries the same `start`, `end`, `effort` and `effort_unit`.
#'
#' A row says what one unit found for one taxon. Where the source records the instant of a
#' detection, the row carries it in `time`, and a unit then has one row per detection. A unit
#' that recorded nothing keeps one row with no taxon, so a place that was surveyed and came
#' up empty is still in the table.
#'
#' That gives three states, which a detection history keeps apart:
#' \itemize{
#'   \item \strong{Not surveyed:} the unit has no row.
#'   \item \strong{Surveyed, not detected:} the unit has rows and none for the taxon, or a row
#'     for it with `detected` 0.
#'   \item \strong{Surveyed, unknown:} a row for the taxon with `detected` `NA`, or no row for
#'     it in a unit whose no-taxon row is `NA`.
#' }
#'
#' @section The columns:
#' Every column must be present. Columns beyond these are kept and passed through.
#'
#' `r records_columns_rd()`
#'
#' @section What is checked:
#' \itemize{
#'   \item Every column is present and holds its type.
#'   \item `survey`, `site` and `visit` are never missing.
#'   \item `detected` is 0, 1 or `NA`.
#'   \item `start` and `end` are both given or both missing, and `end` is not before `start`.
#'   \item No `start`, `end`, `time`, `effort` or `count` is infinite.
#'   \item A `time` is on a row with `detected` 1, and falls between its unit's `start` and `end`.
#'   \item The rows of a unit agree on `start`, `end`, `effort` and `effort_unit`.
#'   \item `effort` is not negative, and has an `effort_unit` (and the reverse).
#'   \item `count` is not negative, and is not above zero on a row with `detected` 0.
#'   \item A unit has at most one no-taxon row, and it does not say `detected` 1.
#'   \item No unit repeats a taxon at one `time`, or says a taxon was both detected and not.
#'   \item Within a visit, `replicate` is given on every row or on none.
#' }
#'
#' @param x A data frame of detection records.
#'
#' @return `x` as a plain data frame: the table's columns first, in order, then any others;
#'   `detected` as an integer. It stops if `x` is not a detection-record table.
#'
#' @seealso [pk_events_group()], [pk_effort_tally()], [pk_history_build()]
#' @export
#' @examples
#' x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
#' head(pk_records_check(x))
#'
#' # a detection timed after its camera was taken down
#' seen <- which(x$detected == 1)[1]
#' x$time[seen] <- x$end[seen] + 3600
#' try(pk_records_check(x))
pk_records_check <- function(x) {
  if (!is.data.frame(x)) chk::abort_chk("`x` must be a data frame of detection records.")
  x <- as.data.frame(x, stringsAsFactors = FALSE)
  cols <- records_columns
  present <- cols$name %in% names(x)
  holds <- list(
    text = is.character,
    time = function(v) inherits(v, "POSIXct") && identical(attr(v, "tzone"), "UTC"),
    number = is.numeric,
    detected = function(v) is.numeric(v) || (is.logical(v) && all(is.na(v)))
  )
  wrong <- present
  wrong[present] <- !vapply(which(present), function(i) holds[[cols$type[i]]](x[[cols$name[i]]]), logical(1))
  columns <- c(
    if (!all(present)) paste0("It lacks ", paste0("`", cols$name[!present], "`", collapse = ", "), "."),
    if (any(wrong)) paste0("`", cols$name[wrong], "` must be ", records_types[cols$type[wrong]], ".")
  )
  if (length(columns)) records_abort(columns)

  bad <- character()
  say <- function(n, ...) if (n > 0) bad <<- c(bad, paste0(n, if (n == 1) " row " else " rows ", ...))
  is_na <- function(col) is.na(x[[col]])

  for (col in cols$name[!cols$na_ok]) say(sum(is_na(col)), "with no `", col, "`.")
  say(sum(!x$detected %in% c(0, 1, NA)), "where `detected` is not 0, 1 or `NA`.")
  say(sum(is_na("start") != is_na("end")), "with a `start` and no `end`, or an `end` and no `start`.")
  say(sum(x$end < x$start, na.rm = TRUE), "where `end` is before `start`.")
  endless <- lapply(x[c("start", "end", "time", "effort", "count")], function(v) is.infinite(as.numeric(v)))
  say(sum(Reduce(`|`, endless)), "with an infinite `start`, `end`, `time`, `effort` or `count`.")
  say(sum(!is_na("time") & !x$detected %in% 1), "with a `time` where `detected` is not 1.")
  say(sum(x$time < x$start | x$time > x$end, na.rm = TRUE), "with a `time` outside the unit's `start` and `end`.")
  say(sum(x$effort < 0, na.rm = TRUE), "where `effort` is negative.")
  say(sum(is_na("effort") != is_na("effort_unit")), "with an `effort` and no `effort_unit`, or the reverse.")
  say(sum(x$count < 0, na.rm = TRUE), "where `count` is negative.")
  say(sum(x$count > 0 & x$detected %in% 0, na.rm = TRUE), "with a `count` above zero where `detected` is 0.")
  say(sum(is_na("taxon") & x$detected %in% 1), "with `detected` 1 and no `taxon`.")

  # a unit is a number, so a name spelled in Latin-1 and in UTF-8 is one unit in any locale; a
  # message names it by its first row
  unit <- records_unit_key(x)
  units <- function(keys, ...) {
    keys <- unique(keys)
    if (length(keys)) {
      bad <<- c(bad, paste0(
        length(keys), if (length(keys) == 1) " survey unit " else " survey units ", ...,
        ", for example ", records_unit_label(x, match(keys[1], unit)), "."
      ))
    }
  }
  differ <- function(col) {
    v <- match(x[[col]], unique(x[[col]]))
    as.integer(names(which(tapply(v, unit, function(u) length(unique(u)) > 1))))
  }
  units(unlist(lapply(c("start", "end", "effort", "effort_unit"), differ)),
        "with rows that disagree on `start`, `end`, `effort` or `effort_unit`")
  blank <- is_na("taxon")
  units(unit[blank][duplicated(unit[blank])], "with more than one no-taxon row")
  named <- !blank
  repeated <- duplicated(data.frame(unit, x$taxon, as.numeric(x$time))[named, , drop = FALSE])
  units(unit[named][repeated], "that repeat a taxon at one `time`")
  pair <- records_key(data.frame(unit = unit, taxon = x$taxon), c("unit", "taxon"))
  both <- intersect(pair[named & x$detected %in% 1], pair[named & x$detected %in% 0])
  units(unit[match(both, pair)], "that say a taxon was both detected and not")

  visit <- records_key(x, c("survey", "site", "visit"))
  mixed <- as.integer(names(which(tapply(is_na("replicate"), visit, function(v) any(v) && !all(v)))))
  if (length(mixed)) {
    bad <- c(bad, paste0(
      length(mixed), if (length(mixed) == 1) " visit " else " visits ",
      "with a `replicate` on some rows and not others, for example ",
      records_unit_label(x, match(mixed[1], visit), c("survey", "site", "visit")), "."
    ))
  }
  if (length(bad)) records_abort(bad)

  x$detected <- as.integer(x$detected)
  x <- x[c(cols$name, setdiff(names(x), cols$name))]
  rownames(x) <- NULL
  x
}

# Stop, listing every problem found.
records_abort <- function(problems) {
  chk::abort_chk(
    "`x` is not a detection-record table:\n", paste0("* ", problems, collapse = "\n"),
    tidy = FALSE
  )
}
