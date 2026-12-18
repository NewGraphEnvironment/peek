#' Group detections into independent events
#'
#' A camera that sees one deer walk past can take ten pictures of it. Counted as ten
#' detections they say more about how long the deer stood there than about how often deer
#' come by. `pk_events_group()` numbers the detections so that pictures close together in time
#' are one event.
#'
#' Detections are taken one taxon at one site at a time, in time order. A detection starts a
#' new event when `window` minutes or more have passed since the detection before it; otherwise
#' it joins that detection's event. The gap is measured from the previous detection, not from
#' the start of the event, so an animal that stays in view keeps one event however long it
#' stays. A `window` of 0 makes every detection its own event.
#'
#' Events are grouped by site, not by visit, so a detection just before a camera was swapped
#' and one just after it can be one event. A detection with no `time` cannot be placed, and is
#' its own event. A row that is not a detection (`detected` 0 or `NA`) has no event.
#'
#' The window is a choice, and the result depends on it: 30 minutes is the window O'Brien et
#' al. (2003) used for camera traps, and no value is right for every species. State the one
#' you used.
#'
#' @param x A data frame of detection records: see [pk_records_check()], which is run first.
#' @param window The gap, in minutes, at which a detection starts a new event. One number, 0
#'   or more. Default 30.
#'
#' @return `x`, checked, with one more column: `event`, an integer that is the same for the
#'   detections of one event and `NA` on a row that is not a detection. Rows keep their order.
#'   A column of `x` already called `event` is replaced.
#'
#' @references
#' O'Brien, T. G., Kinnaird, M. F. and Wibisono, H. T. (2003). Crouching tigers, hidden prey:
#' Sumatran tiger and prey populations in a tropical forest landscape. *Animal Conservation*
#' 6, 131-139. \doi{10.1017/S1367943003003172}
#'
#' @seealso [pk_records_check()], [pk_effort_tally()], [pk_history_build()]
#' @export
#' @examples
#' x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
#' events <- pk_events_group(x, window = 30)
#'
#' # pictures of deer, and the events they make
#' deer <- events[events$taxon %in% "Odocoileus hemionus", ]
#' c(pictures = nrow(deer), events = length(unique(deer$event)))
#'
#' # a shorter window splits more of them
#' length(unique(pk_events_group(x, window = 2)$event[x$taxon %in% "Odocoileus hemionus"]))
pk_events_group <- function(x, window = 30) {
  chk::chk_number(window)
  chk::chk_gte(window)
  x <- pk_records_check(x)
  x$event <- rep(NA_integer_, nrow(x))
  det <- which(x$detected %in% 1L)
  if (!length(det)) {
    return(x)
  }
  seconds <- as.numeric(x$time[det])
  # by survey, site and taxon, then time: a gap is between two detections of one taxon at one
  # site, whatever else was seen between them
  # the keys are ranks, so a name spelled two ways is one in the sort and in the group alike
  survey <- text_rank(x$survey[det])
  site <- text_rank(x$site[det])
  taxon <- text_rank(x$taxon[det])
  o <- order(survey, site, taxon, seconds, method = "radix")
  det <- det[o]
  seconds <- seconds[o]
  group <- paste(survey[o], site[o], taxon[o], sep = "\002")
  n <- length(det)
  first <- c(TRUE, group[-1L] != group[-n])
  gap <- c(NA_real_, diff(seconds)) / 60
  starts <- first | is.na(gap) | gap >= window
  x$event[det] <- cumsum(starts)
  x
}
