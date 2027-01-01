# Reads archives whose drops are known, each fact written a random way, with `pk_records_dwca()`
# (peek#28). A read must give the truth or stop: a drop split or joined, a count lost, a false empty
# drop or a moved time fails. The hand-written tests type their answers and cover the cases someone
# thought of; this covers their combinations.
#
# Usage, from the package root, a seed and how many archives to draw (1,500 take under a minute):
#   Rscript data-raw/records_dwca_random.R 11 1500
#
# Not drawn, since no reader could tell: a clock's time with no offset beside one in UTC, or a date
# alone beside one in UTC of the day before; and each record's own date as part of an event's name
# where no event row gives it, which by its meaning makes each instant an event.
pkgload::load_all(quiet = TRUE)
source("tests/testthat/helper-dwca.R")
args <- as.integer(commandArgs(TRUE))
stopifnot(length(args) == 2L, !is.na(args))
set.seed(args[1])

one <- function(x) x[[sample.int(length(x), 1L)]]
chance <- function(p) stats::runif(1) < p
stamp <- function(s, form) format(as.POSIXct(s, origin = "1970-01-01", tz = "UTC"), form)
clock <- 10 # hours ahead of UTC

# The seconds `s` of a clock written one way. `zone`: its offset, none, a `Z` that is not true, or UTC.
# `coarse` lets a time be cut to the minute or the day.
spell <- function(s, zone, coarse) {
  end <- c(right = "+10", none = "", z = "Z", utc = "Z")[[zone]]
  v <- if (zone == "utc") s - clock * 3600 else s
  second <- paste0(stamp(v, "%Y-%m-%dT%H:%M:%S"), end)
  minute <- paste0(stamp(v, "%Y-%m-%dT%H:%M"), end)
  one(c(second, paste0(stamp(v, "%Y-%m-%dT%H:%M:%S"), ".0", end), if (coarse || v %% 60 == 0) minute,
        if (coarse) stamp(s, "%Y-%m-%d")))
}
number <- function(v) one(sprintf(c("%.1f", "%.2f"), v))

# One archive and what is true of it, or `NULL` where it is one not drawn.
draw <- function() {
  n <- sample(2:4, 1)
  coarse <- chance(0.4)
  wide <- chance(0.35)
  # drops three days apart, some on a whole minute
  start <- as.numeric(as.POSIXct("2020-03-02", tz = "UTC")) + (seq_len(n) - 1) * 3 * 86400 + sample(40000, n)
  start <- start - ifelse(stats::runif(n) < 0.5, start %% 60, 0)
  end <- start + sample(600:20000, n)
  given <- if (chance(0.4)) clock
  zones <- if (chance(0.5)) "right" else one(c(
    list(c("right", "none"), c("right", "z"), c("none", "z"), "none"),
    if (is.null(given)) list(c("right", "utc"), "utc")
  ))
  if (coarse && "utc" %in% zones) return(NULL)
  id <- if (chance(0.5)) rep("1", n) else as.character(seq_len(n))
  event <- if (!anyDuplicated(id) && chance(0.5)) "eventID" else c("eventID", "eventDate")
  dates <- if (wide) "event" else one(c("event", "record"))
  date <- function(i) {
    ends <- vapply(c(start[i], if (wide) end[i]), spell, "", zone = one(zones), coarse = coarse)
    paste(ends, collapse = "/")
  }

  drop <- rep(seq_len(n), sample(1:3, n, TRUE))
  m <- length(drop)
  lon <- 130 + seq_len(n) / 10
  fish <- data.frame(
    id = paste0("r", drop), occurrenceID = paste0("o", seq_len(m)), scientificName = paste0("sp", seq_len(m)),
    individualCount = as.character(sample(5, m, TRUE)), eventID = id[drop], eventDate = vapply(drop, date, ""),
    decimalLongitude = vapply(lon[drop], number, ""), decimalLatitude = vapply(rep(-12.5, m), number, ""),
    stringsAsFactors = FALSE
  )
  rows <- NULL
  event_rows <- integer()
  if (chance(0.6)) {
    event_rows <- sort(sample(n, sample(n, 1)))
    rows <- data.frame(
      id = paste0("r", event_rows), eventID = id[event_rows], eventDate = vapply(event_rows, date, ""),
      decimalLongitude = vapply(lon[event_rows], number, ""), decimalLatitude = "-12.5", stringsAsFactors = FALSE
    )
    # a record may carry an id that is no row's, or else leave to its row what it lacks
    astray <- stats::runif(m) < 0.15
    fish$id[astray] <- "Q"
    held <- drop %in% event_rows & !astray
    fish$eventDate[held & stats::runif(m) < 0.3] <- NA
    fish$decimalLatitude[held & stats::runif(m) < 0.3] <- NA
  }
  if (dates == "record" && "eventDate" %in% event && !all(fish$id %in% rows$id)) return(NULL)
  list(fish = fish, rows = rows, event = event, dates = dates, given = given, zones = zones, coarse = coarse,
       drop = drop, event_rows = event_rows, start = start, lon = lon)
}

# Whether the table `x` says what is true of the archive `a`.
agrees <- function(x, a) {
  events <- attr(x, "events")
  at <- match(a$fish$scientificName, x$taxon)
  if (nrow(events) != length(unique(c(a$drop, a$event_rows))) || anyNA(at)) return(FALSE)
  if (sum(x$detected %in% 0) != length(setdiff(a$event_rows, a$drop))) return(FALSE)
  visit <- x$visit[at]
  if (nrow(unique(data.frame(visit, a$drop))) != length(unique(a$drop))) return(FALSE)
  if (length(unique(visit)) != length(unique(a$drop))) return(FALSE)
  e <- events[match(visit, events$visit), ]
  off <- ifelse(is.na(e$utc_offset), 0, e$utc_offset)
  # where the clock is known the start is the drop's, as finely as it is written
  known <- !is.null(a$given) || all(a$zones %in% c("right", "utc"))
  moved <- abs(as.numeric(e$start) - (a$start[a$drop] - clock * 3600))
  on_clock <- abs(as.numeric(e$start) + off * 3600 - a$start[a$drop])
  identical(x$count[at], as.numeric(a$fish$individualCount)) &&
    identical(e$site, sprintf("%.15g_-12.5", a$lon[a$drop])) &&
    (!known || all(if (a$coarse) on_clock < 86400 else moved < 1))
}

tally <- c(agree = 0, stop = 0, wrong = 0)
for (i in seq_len(args[2])) {
  a <- draw()
  if (is.null(a)) next
  dir <- dwca_write(a$fish, a$rows)
  x <- tryCatch(
    pk_records_dwca(dir, "s", event = a$event, dates = a$dates, utc_offset = a$given), chk_error = function(e) NULL
  )
  unlink(dir, recursive = TRUE)
  said <- if (is.null(x)) "stop" else if (agrees(x, a)) "agree" else "wrong"
  tally[said] <- tally[said] + 1
  if (said == "wrong" && tally["wrong"] <= 3) {
    message("archive ", i, ": event = ", paste(a$event, collapse = ", "), "; dates = ", a$dates)
    print(a$fish)
    print(a$rows)
    print(attr(x, "events")[c("visit", "site", "start", "end", "utc_offset", "n_records")])
  }
}
cat("records_dwca_random seed", args[1], ":", sum(tally), "archives,", tally["agree"], "read as they are,",
    tally["stop"], "stopped,", tally["wrong"], "wrong\n")
# a run that stops on most of what it draws has shown little
if (tally["wrong"] > 0 || tally["agree"] < sum(tally) / 2) quit(status = 1)
