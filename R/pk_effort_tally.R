#' Tally survey effort
#'
#' How much looking was done, where and when. A species not detected means little without it:
#' a site watched for two days and a site watched for sixty are different kinds of zero.
#' `pk_effort_tally()` reads effort off the survey units in a table of detection records,
#' however many detection rows each unit holds.
#'
#' With `by = "visit"` it returns one row per survey unit, with the effort the source gave it.
#' With `by = "day"` or `"week"` it returns one row per site and period that had a unit out,
#' counted from each unit's `start` and `end`:
#' \itemize{
#'   \item Days and weeks begin at midnight on the cameras' clock where the table's column
#'     `utc_offset` gives its hours ahead of UTC, and at midnight UTC in a table with no such
#'     column, as in [pk_history_build()] (see "Whose days" there). So a detection and the effort
#'     around it fall in the same period on every machine.
#'   \item A week runs from Monday to Sunday, and is named by its Monday.
#'   \item `days` is the time units were out within the period, in days, so a camera set at
#'     16:00 adds a third of a day to its first date. Two units out together add up; two that
#'     hand over at one instant count that instant once.
#'   \item A unit that began and ended at one instant, such as an electrofishing pass that was
#'     dated and not timed, is counted in `units` for its date and adds nothing to `days`. Its
#'     effort is in the `effort` column, which `by = "visit"` returns.
#'   \item A period with no unit out has no row: it was not surveyed.
#' }
#'
#' @param x A data frame of detection records: see [pk_records_check()], which is run first.
#' @param by `"visit"` for one row per survey unit, `"day"` or `"week"` for one row per site
#'   and period. Default `"visit"`.
#'
#' @return A data frame. For `by = "visit"`: `survey`, `site`, `visit`, `replicate`, `start`,
#'   `end`, `effort`, `effort_unit` and `days` (from `start` to `end`, `NA` where a unit has no
#'   dates), one row per survey unit. For `"day"` or `"week"`: `survey`, `site`, `period` (a
#'   `Date`: the day, or the week's Monday), `units` (how many units were out) and `days`.
#'
#' @seealso [pk_records_check()], [pk_events_group()], [pk_history_build()]
#' @export
#' @examples
#' x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
#'
#' # one row per camera deployment
#' head(pk_effort_tally(x))
#'
#' # camera days per site and week
#' head(pk_effort_tally(x, by = "week"))
#'
#' # the survey's effort, in camera days
#' sum(pk_effort_tally(x, by = "day")$days)
pk_effort_tally <- function(x, by = "visit") {
  chk::chk_string(by)
  chk::chk_subset(by, c("visit", "day", "week"))
  x <- pk_records_check(x)
  first_row <- !duplicated(records_unit_key(x))
  u <- x[first_row, c("survey", "site", "visit", "replicate", "start", "end", "effort", "effort_unit")]
  begin <- as.numeric(u$start)
  finish <- as.numeric(u$end)
  if (by == "visit") {
    u$days <- (finish - begin) / 86400
    o <- order(text_rank(u$survey), text_rank(u$site), begin, text_rank(u$visit), text_rank(u$replicate),
               method = "radix")
    u <- u[o, ]
    rownames(u) <- NULL
    return(u)
  }
  if (anyNA(begin)) {
    chk::abort_chk(
      "Effort by ", by, " is counted from `start` and `end`, and ", sum(is.na(begin)),
      " of ", nrow(u), " survey units have none. Use `by = \"visit\"`."
    )
  }
  # on the cameras' clock, where the table gives its offset, so a day begins at their midnight
  clock <- records_clock(x)[first_row]
  begin <- begin + clock
  finish <- finish + clock
  # the dates each unit was out on: from its first, to the last it reached before ending
  first <- floor(begin / 86400)
  last <- pmax(first, ceiling(finish / 86400) - 1)
  n <- last - first + 1
  i <- rep(seq_len(nrow(u)), n)
  day <- first[i] + sequence(n) - 1
  out <- data.frame(survey = u$survey[i], site = u$site[i], unit = i, day = day, stringsAsFactors = FALSE)
  out$days <- (pmin(finish[i], (day + 1) * 86400) - pmax(begin[i], day * 86400)) / 86400
  if (by == "week") {
    # 1970-01-01 was a Thursday, so day 4 was a Monday
    out$day <- out$day - (out$day - 4) %% 7
  }
  # by place among the surveys and sites, so one name spelled two ways is one site in any locale
  key <- paste(match(out$survey, unique(out$survey)), match(out$site, unique(out$site)), out$day)
  keep <- !duplicated(key)
  tally <- data.frame(
    survey = out$survey[keep], site = out$site[keep],
    period = as.Date(out$day[keep], origin = "1970-01-01"),
    units = as.integer(tapply(out$unit, key, function(v) length(unique(v)))[key[keep]]),
    days = as.numeric(tapply(out$days, key, sum)[key[keep]]),
    stringsAsFactors = FALSE
  )
  o <- order(text_rank(tally$survey), text_rank(tally$site), as.numeric(tally$period), method = "radix")
  tally <- tally[o, ]
  rownames(tally) <- NULL
  tally
}
