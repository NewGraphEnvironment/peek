#' Survey units larger than a deployment
#'
#' Renames each row's `site` as the unit a detection history is to have as its row, so
#' [pk_history_build()], [pk_effort_tally()] and the steps after them take the units as they
#' take sites. Here a *unit* is a history's row, and a *survey unit* is the table's own: one
#' stretch of looking, such as a camera deployment (see [pk_records_check()]). A camera survey
#' reads each deployment as one visit at its place, and a history has one row per place. Two
#' kinds of unit are larger than a deployment and smaller than a place's whole survey:
#' \itemize{
#'   \item `by`: a place in one round of the survey, such as one sampling year, named by a
#'     column of the table. The unit is `site / value`.
#'   \item `cuts`: a place in one period of each year, such as summer from 1 April and winter
#'     from 1 October. A deployment that runs across a cut is cut there, and the unit is
#'     `site / date`, the date its period began, such as `P01 / 2021-04-01`. The labels sort
#'     in time.
#' }
#' The site as it was is kept in a new column, `place`, and with `cuts` the date the period
#' began in another, `period`. A table that already has `place` is refused, so a place is never
#' lost: the two kinds cannot be stacked.
#'
#' @section What a cut does to a row:
#' A cut falls at midnight on its day of each year: the cameras' midnight where the table's
#' column `utc_offset` gives its hours ahead of UTC, and midnight UTC in a table with no such
#' column (see "Whose days" in [pk_history_build()]). The times of the pieces are in UTC, as the
#' table's are. A deployment out across one becomes one survey unit on each side, each with its own `start`
#' and `end` and a share of the `effort` by time. Its rows go to the pieces as follows:
#' \itemize{
#'   \item A detection goes to the piece its `time` falls in, and one on the instant of a cut
#'     to the later piece, unless the deployment ended at that instant.
#'   \item A detection with no `time`, in a deployment a cut divides, cannot be placed, and is
#'     refused.
#'   \item A row that is not a detection, of a taxon (`detected` 0 or `NA`) or with no taxon,
#'     goes to every piece: what the deployment said of the whole, it says of each part.
#'   \item A piece left with no row gets one with no taxon and `detected` 0, since it was
#'     surveyed and saw nothing. A column beyond the table's own is carried onto it where every
#'     row of the deployment holds one value, such as a camera's id, and is `NA` otherwise; so
#'     a column that is a detection's own, such as an image's id, reaches it from a deployment
#'     with one row. The `event` that [pk_events_group()] adds is a detection's own, and is
#'     never carried.
#' }
#' So no detection is lost or counted twice, and the days out add up as before. A deployment
#' that starts on a cut, or ends on one, is not cut there.
#'
#' @param x A data frame of detection records: see [pk_records_check()], which is run first.
#'   It must not have a column `place`, nor with `cuts` one named `period`.
#' @param by The name of a column of `x` that names the round each row belongs to, such as
#'   an event name. Every row needs a value, and the rows of a survey unit one value: a value
#'   that is missing, blank or white space alone is refused. A number is written with its
#'   digits, so `1e5` is `100000`.
#' @param cuts The days of the year a period begins, as `"MM-DD"`, such as
#'   `c("04-01", "10-01")`. A day not in every year (`"02-29"`) is refused, and so is a survey
#'   unit with no `start`.
#'
#'   Give exactly one of `by` and `cuts`.
#'
#' @return `x`, checked, with each `site` replaced by its unit and the column `place` added;
#'   with `cuts`, also `period` (a `Date`), and a row for each piece of a deployment a cut
#'   divides. It passes [pk_records_check()].
#'
#' @seealso [pk_history_build()], [pk_effort_tally()], [pk_records_wi()]
#' @export
#' @examples
#' x <- pk_records_wi(system.file("extdata", "wi_example", package = "peek"), survey = "example")
#'
#' # each place in summer from 1 April and winter from 1 October: these places' cameras ran
#' # from March into May, so each place is cut at the cameras' midnight on 1 April
#' seasons <- pk_history_units(x, cuts = c("04-01", "10-01"))
#' unique(seasons[c("site", "place", "period")])
#' pk_history_build(seasons, taxon = "Odocoileus virginianus", visit = 7)
#'
#' # each place in one round of the survey, named by a column. A bundle names each
#' # deployment's round in its event name (this one leaves it empty), joined by deployment:
#' dep <- attr(x, "deployments")
#' x$event_name <- dep$event_name[match(x$visit, dep$deployment_id)]
#' x$round <- ifelse(x$start < as.POSIXct("2021-03-03", tz = "UTC"), "first", "second")
#' rounds <- pk_history_units(x, by = "round")
#' unique(rounds$site)
pk_history_units <- function(x, by = NULL, cuts = NULL) {
  if (is.null(by) == is.null(cuts)) {
    chk::abort_chk("Give exactly one of `by` and `cuts`.")
  }
  if (!is.null(by)) chk::chk_string(by)
  if (!is.null(cuts)) cuts <- units_cuts(cuts)
  x <- pk_records_check(x)
  adds <- c("place", if (!is.null(cuts)) "period")
  taken <- intersect(adds, names(x))
  if (length(taken)) {
    chk::abort_chk(
      "`x` already has a column ", paste0("`", taken, "`", collapse = " and "), ", which `pk_history_units()` ",
      "adds. Has it been run on this table before?"
    )
  }
  if (!is.null(by)) units_by(x, by) else units_cut(x, cuts)
}

# The cuts, checked: day-of-year text, each once.
units_cuts <- function(cuts) {
  chk::chk_character(cuts)
  chk::chk_not_empty(cuts)
  chk::chk_not_any_na(cuts)
  form <- !grepl("^[0-9]{2}-[0-9]{2}$", cuts)
  if (any(form)) {
    chk::abort_chk("`cuts` are days of the year, written \"MM-DD\" such as \"04-01\": not ",
                   paste0("\"", cuts[form], "\"", collapse = ", "), ".")
  }
  # a day of a year that is not a leap year is a day of every year
  day <- as.Date(paste0("2001-", cuts), format = "%Y-%m-%d")
  off <- is.na(day)
  if (any(off)) {
    chk::abort_chk("`cuts` must be days of every year, and ", paste0("\"", cuts[off], "\"", collapse = ", "),
                   if (sum(off) == 1L) " is not." else " are not.")
  }
  if (anyDuplicated(cuts)) {
    chk::abort_chk("`cuts` gives ", paste0("\"", unique(cuts[duplicated(cuts)]), "\"", collapse = ", "),
                   " more than once.")
  }
  cuts
}

# Units named by a column.
units_by <- function(x, by) {
  if (!by %in% names(x)) chk::abort_chk("`x` has no column `", by, "`.")
  v <- x[[by]]
  if (!is.atomic(v) || !is.null(dim(v))) {
    chk::abort_chk("`", by, "` must hold one value a row, to name a unit by.")
  }
  # a number with its own digits: format() of a whole vector pads them to one width
  value <- if (is.numeric(v)) {
    vapply(v, function(n) format(n, scientific = FALSE, trim = TRUE, digits = 15), character(1))
  } else {
    as.character(v)
  }
  # no value: missing (which format() writes as the text "NA" for a number), blank or white
  # space alone, as the readers take it
  value[is.na(v) | !grepl("[^\\h\\v]", value, perl = TRUE)] <- NA_character_
  if (anyNA(value)) {
    n <- sum(is.na(value))
    chk::abort_chk(n, if (n == 1L) " row has" else " rows have", " no `", by, "`, so no unit to be in.")
  }
  unit <- records_unit_key(x)
  pair <- unique(data.frame(unit, value, stringsAsFactors = FALSE))
  two <- unique(pair$unit[duplicated(pair$unit)])
  if (length(two)) {
    chk::abort_chk(
      length(two), if (length(two) == 1L) " survey unit has" else " survey units have", " more than one `", by,
      "`, so its rows would be in different units, for example ", records_unit_label(x, match(two[1], unit)), "."
    )
  }
  x$place <- x$site
  x$site <- units_label(x$site, value)
  x
}

# A unit's name, refusing two places and values that would share one. A name the table spells
# two ways is written from its first spelling, in UTF-8 where that is Latin-1, so a unit has one.
units_label <- function(site, value) {
  label <- paste(records_first(site), records_first(value), sep = " / ")
  pair <- unique(data.frame(site, value, label, stringsAsFactors = FALSE))
  clash <- unique(pair$label[duplicated(pair$label)])
  if (length(clash)) {
    chk::abort_chk(
      length(clash), if (length(clash) == 1L) " unit name stands" else " unit names stand",
      " for more than one place and value, for example \"", clash[1], "\"."
    )
  }
  label
}

# Units cut at days of the year.
units_cut <- function(x, cuts) {
  if (!nrow(x)) {
    x$place <- character()
    x$period <- as.Date(character())
    return(x)
  }
  ui <- records_unit_key(x)
  first_row <- !duplicated(ui)
  # on the cameras' clock, where the table gives its offset, so a cut falls at their midnight; the
  # pieces' times go back to UTC below
  clock <- records_clock(x)
  begin <- as.numeric(x$start[first_row]) + clock[first_row]
  finish <- as.numeric(x$end[first_row]) + clock[first_row]
  if (anyNA(begin)) {
    n <- sum(is.na(begin))
    chk::abort_chk(
      n, if (n == 1L) " survey unit has" else " survey units have", " no `start`, so no cut can be placed in ",
      if (n == 1L) "it" else "them", ", for example ", records_unit_label(x, which(first_row)[is.na(begin)][1]), "."
    )
  }
  # every cut from the year before the first start to the year after the last end
  years <- seq(as.POSIXlt(min(begin), origin = "1970-01-01", tz = "UTC")$year + 1899,
               as.POSIXlt(max(finish), origin = "1970-01-01", tz = "UTC")$year + 1901)
  at <- sort(as.numeric(as.POSIXct(paste0(rep(years, each = length(cuts)), "-", cuts), tz = "UTC",
                                   format = "%Y-%m-%d")))
  # each unit's pieces: from the period its start is in, to the last that begins before its end
  first <- findInterval(begin, at)
  last <- pmax(first, findInterval(finish, at, left.open = TRUE))
  n <- last - first + 1L

  # each row's piece: a detection the one its time is in, any other row every piece
  d <- x$detected %in% 1L
  untimed <- d & is.na(x$time) & n[ui] > 1L
  if (any(untimed)) {
    m <- sum(untimed)
    chk::abort_chk(
      m, if (m == 1L) " detection has" else " detections have", " no `time`, in a survey unit the cuts divide, ",
      "so it cannot be placed in one part, for example ", records_unit_label(x, which(untimed)[1]), "."
    )
  }
  piece <- ifelse(d & !is.na(x$time), findInterval(as.numeric(x$time) + clock, at), NA_integer_)
  piece <- pmin(pmax(piece, first[ui]), last[ui])
  spread <- is.na(piece)
  row <- c(which(!spread), rep(which(spread), n[ui[spread]]))
  k <- c(piece[!spread], rep(first[ui[spread]], n[ui[spread]]) + sequence(n[ui[spread]]) - 1L)

  # a piece with no row gets a no-taxon row with 0
  all_k <- rep(seq_along(n), n)
  all_k <- cbind(unit = all_k, k = first[all_k] + sequence(n) - 1L)
  has <- paste(all_k[, "unit"], all_k[, "k"]) %in% paste(ui[row], k)
  empty <- all_k[!has, , drop = FALSE]
  out <- x[row, , drop = FALSE]
  if (nrow(empty)) {
    blank <- x[which(first_row)[empty[, "unit"]], , drop = FALSE]
    blank$time[] <- NA
    blank$taxon <- NA_character_
    blank$detected <- 0L
    blank$count[] <- NA
    # a column the deployment's rows agree on, such as a camera's id, is carried; `event` is a
    # detection's own (pk_events_group()), and is not
    for (col in setdiff(names(x), records_columns$name)) {
      keep <- col != "event" & units_agree(x[[col]], ui)[empty[, "unit"]]
      blank[[col]][!keep] <- NA
    }
    out <- rbind(out, blank)
    row <- c(row, which(first_row)[empty[, "unit"]])
    k <- c(k, empty[, "k"])
  }

  # each piece's own times, effort and name; a time no cut made stays as the table has it
  u <- ui[row]
  piece_start <- pmax(begin[u], at[k])
  piece_end <- pmin(finish[u], c(at, Inf)[k + 1L])
  length_all <- finish[u] - begin[u]
  from_cut <- piece_start > begin[u]
  to_cut <- piece_end < finish[u]
  in_utc <- function(t, i) as.POSIXct(t[i] - clock[first_row][u][i], origin = "1970-01-01", tz = "UTC")
  out$start[from_cut] <- in_utc(piece_start, from_cut)
  out$end[to_cut] <- in_utc(piece_end, to_cut)
  cut_here <- n[u] > 1L
  out$effort[cut_here] <- out$effort[cut_here] * (piece_end - piece_start)[cut_here] / length_all[cut_here]
  period <- as.Date(floor(at[k] / 86400), origin = "1970-01-01")
  out$place <- out$site
  out$site <- paste(records_first(out$site), format(period), sep = " / ")
  out$period <- period
  out <- out[order(row, piece_start, method = "radix"), , drop = FALSE]
  pk_records_check(out)
}

# Whether every row of each unit holds one value of `v`, a logical per unit.
units_agree <- function(v, ui) {
  if (!is.atomic(v) || !is.null(dim(v))) return(rep(FALSE, max(ui)))
  pair <- !duplicated(data.frame(ui, match(v, unique(v))))
  tabulate(ui[pair], max(ui)) == 1L
}
