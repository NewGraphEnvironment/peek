#' Days out in each visit of a detection history
#'
#' How long each site was looked at in each visit, as a matrix with the rows and columns of the
#' history [pk_history_build()] makes for the same `visit` and `from`. It is a detection
#' covariate: a week a camera was out for two days of detects less than a full one, and
#' `p = ~ log(days)` lets a fit read it for what it is, where `min_share` leaves it out.
#'
#' @section What a cell holds:
#' The days, or part of one, that at least one of the site's units was out in the period, so
#' cameras out together count once. An end is counted to the end of its second, as `min_share`
#' counts it in [pk_history_build()], so a camera taken down at 23:59:59 was out all day. Divide
#' the matrix by `visit` for the share of the period.
#' \itemize{
#'   \item `NA` where the site had no unit out, as in the history.
#'   \item Never 0: a unit that began and ended at one instant holds the rest of that second, so
#'     the log of the days is finite wherever there was a visit.
#'   \item The days whatever the units saw. Where the history is `NA` because a unit cannot say of
#'     the taxon, or because `min_share` left a short visit out, the days are still here; a fit
#'     reads no covariate where the history has no visit.
#' }
#' [pk_effort_tally()] with `by = "day"` counts something else, the time of every unit added up,
#' by date.
#'
#' @param x A data frame of detection records from one survey: see [pk_records_check()], which
#'   is run first. Every survey unit needs a `start` and an `end`.
#' @param visit What one visit is: a whole number of days, 1 or more, as given to
#'   [pk_history_build()].
#' @param from Where the periods begin, `"survey"` or `"site"`, as given to
#'   [pk_history_build()]: see "Where periods begin" there. Default `"survey"`.
#'
#' @return A numeric matrix of days, with one row per site and one column per visit, named as
#'   the history is.
#'
#' @seealso [pk_history_build()], [pk_fit_occupancy()], [pk_effort_tally()]
#' @export
#' @examples
#' # the cameras were out 14 or 28 days, so of three visits of 10 days the last is a short one
#' x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
#' y <- pk_history_build(x, taxon = "Odocoileus hemionus", visit = 10)
#' days <- pk_history_days(x, visit = 10)
#' days
#'
#' if (requireNamespace("unmarked", quietly = TRUE)) {
#'   fit <- pk_fit_occupancy(y, p = ~ log(days), visit = list(days = days), nsim = 0)
#'   fit$coefficients
#' }
#'
#' # weeks from each site's own start: none of these had a break, so only a last week is short
#' wi <- pk_records_wi(system.file("extdata", "wi_example", package = "peek"), survey = "example")
#' round(pk_history_days(wi, visit = 7, from = "site"), 1)
pk_history_days <- function(x, visit, from = "survey") {
  visit <- history_days_length(visit)
  history_from(from)
  x <- pk_records_check(x)
  if (!nrow(x)) return(matrix(numeric(), 0L, 0L))
  history_one_survey(x)
  w <- history_periods(x, records_unit_key(x), visit, from)
  cell <- history_out(w)
  out <- matrix(NA_real_, length(w$rows), length(w$cols), dimnames = list(w$rows, names(w$cols)))
  out[cbind(cell$row, cell$period + 1)] <- cell$seconds / 86400
  out
}
