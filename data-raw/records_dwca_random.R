# Reads archives whose drops are known, each fact written a random way, with `pk_records_dwca()`
# (peek#28). A read must give the truth or stop: a drop split or joined, a count lost, a false empty
# drop, or a moved start, end or time fails. The hand-written tests type their answers and cover the
# cases someone thought of; this covers their combinations.
#
# Usage, from the package root, a seed and how many archives to draw (1,500 take under a minute):
#   Rscript data-raw/records_dwca_random.R 11 1500
#
# Not drawn: an event row dated by one time with its records later, which the read refuses. Nor, since
# no reader could tell: a clock's time with no offset beside one in UTC, or a date alone beside one in
# UTC of the day before; and each record's own date as part of an event's name where no event row
# gives it, which by its meaning makes each instant an event.
pkgload::load_all(quiet = TRUE)
source("tests/testthat/helper-dwca.R")
args <- as.integer(commandArgs(TRUE))
stopifnot(length(args) == 2L, !is.na(args))
set.seed(args[1])

one <- function(x) x[[sample.int(length(x), 1L)]]
chance <- function(p, n = 1) stats::runif(n) < p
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
  dates <- one(c("event", "record"))
  wide <- chance(0.4)
  # drops three days apart, some on a whole minute
  start <- as.numeric(as.POSIXct("2020-03-02", tz = "UTC")) + (seq_len(n) - 1) * 3 * 86400 + sample(40000, n)
  start <- start - ifelse(chance(0.5, n), start %% 60, 0)
  end <- if (wide) start + sample(600:20000, n) else start
  zones <- if (chance(0.5)) "right" else {
    one(list(c("right", "none"), c("right", "z"), c("none", "z"), "none", c("right", "utc"), "utc"))
  }
  given <- one(c("none", "all", "named"))
  if ("utc" %in% zones && (coarse || given == "all")) return(NULL)
  id <- if (chance(0.5)) rep("1", n) else as.character(seq_len(n))
  event <- if (!anyDuplicated(id) && chance(0.5)) "eventID" else c("eventID", "eventDate")
  # the date of drop `i`, its two ends where it has two, and the zone it is written in
  date <- function(from, to) {
    zone <- one(zones)
    c(paste(unique(c(spell(from, zone, coarse), if (to > from) spell(to, zone, coarse))), collapse = "/"), zone)
  }

  drop <- rep(seq_len(n), sample(1:3, n, TRUE))
  m <- length(drop)
  lon <- 130 + seq_len(n) / 10
  # each record's own instant is one inside its drop
  at <- start[drop] + if (dates == "record") round(stats::runif(m) * (end - start)[drop]) else 0
  said <- vapply(seq_len(m), function(j) date(at[j], if (dates == "event") end[drop[j]] else at[j]), c("", ""))
  fish <- data.frame(
    id = paste0("r", drop), occurrenceID = paste0("o", seq_len(m)), scientificName = paste0("sp", seq_len(m)),
    individualCount = as.character(sample(5, m, TRUE)), eventID = id[drop], eventDate = said[1, ],
    decimalLongitude = vapply(lon[drop], number, ""), decimalLatitude = vapply(rep(-12.5, m), number, ""),
    stringsAsFactors = FALSE
  )
  names_seen <- data.frame(name = paste(fish$eventID, said[1, ], sep = ":"), zone = said[2, ])
  rows <- NULL
  event_rows <- integer()
  if (chance(0.6)) {
    event_rows <- sort(sample(n, sample(n, 1)))
    row_said <- vapply(event_rows, function(i) date(start[i], end[i]), c("", ""))
    rows <- data.frame(
      id = paste0("r", event_rows), eventID = id[event_rows], eventDate = row_said[1, ],
      decimalLongitude = vapply(lon[event_rows], number, ""), decimalLatitude = "-12.5", stringsAsFactors = FALSE
    )
    names_seen <- rbind(
      names_seen, data.frame(name = paste(rows$eventID, rows$eventDate, sep = ":"), zone = row_said[2, ])
    )
    # a record may carry an id that is no row's, or else leave to its row what it lacks
    astray <- chance(0.15, m)
    fish$id[astray] <- "Q"
    held <- drop %in% event_rows & !astray
    bare <- held & chance(0.3, m)
    fish$eventDate[bare] <- NA
    at[bare] <- NA
    fish$decimalLatitude[held & chance(0.3, m)] <- NA
  }
  if (dates == "record" && "eventDate" %in% event && !all(fish$id %in% rows$id)) return(NULL)

  utc_offset <- if (given == "all") clock
  if (given == "named") {
    # the clock each named event's date is written on
    if (identical(event, "eventID")) {
      if ("utc" %in% zones) return(NULL)
      utc_offset <- stats::setNames(rep(clock, n), id)[chance(0.6, n)]
    } else {
      w <- names_seen[!duplicated(names_seen$name) & chance(0.6, nrow(names_seen)), ]
      utc_offset <- stats::setNames(ifelse(w$zone == "utc", 0, clock), w$name)
    }
    if (!length(utc_offset)) utc_offset <- NULL
  }
  list(fish = fish, rows = rows, event = event, dates = dates, utc_offset = utc_offset, zones = zones,
       coarse = coarse, drop = drop, event_rows = event_rows, start = start, end = end, at = at, lon = lon)
}

# Whether the table `x` says what is true of the archive `a`.
agrees <- function(x, a) {
  events <- attr(x, "events")
  found <- match(a$fish$scientificName, x$taxon)
  drops <- sort(unique(c(a$drop, a$event_rows)))
  if (nrow(events) != length(drops) || anyNA(found)) return(FALSE)
  if (nrow(x) != length(found) + sum(!drops %in% a$drop)) return(FALSE)
  # the drops are days apart, each at a place of its own, so a visit's place says which drop it is
  of <- match(events$site, sprintf("%.15g_-12.5", a$lon))
  if (!setequal(of, drops) || !identical(of[match(x$visit[found], events$visit)], a$drop)) return(FALSE)
  silent <- x[-found, ]
  if (!setequal(of[match(silent$visit, events$visit)], setdiff(drops, a$drop))) return(FALSE)
  if (any(silent$detected != 0)) return(FALSE)
  if (!identical(x$count[found], as.numeric(a$fish$individualCount))) return(FALSE)
  if (!identical(events$n_records, tabulate(a$drop, length(a$start))[of])) return(FALSE)

  # where the clock is known, to the second where no time was cut short
  known <- all(a$zones %in% c("right", "utc")) | (!is.null(a$utc_offset) & is.null(names(a$utc_offset))) |
    events$visit %in% names(a$utc_offset)
  hours <- ifelse(is.na(events$utc_offset), if (a$coarse) 0 else NA, events$utc_offset)
  near <- function(time, true) all(abs(as.numeric(time) - (true - clock * 3600))[known] < 1, na.rm = TRUE)
  if (a$coarse) return(all(abs(as.numeric(events$start) + hours * 3600 - a$start[of])[known] < 86400))
  if (anyNA(hours[known])) return(FALSE)
  by_row <- of %in% a$event_rows
  edge <- function(v, f) {
    vapply(of, function(i) if (any(a$drop == i & !is.na(v))) f(v[a$drop == i], na.rm = TRUE) else NA_real_, 0)
  }
  start <- if (a$dates == "event") a$start[of] else ifelse(by_row, a$start[of], edge(a$at, min))
  end <- if (a$dates == "event") a$end[of] else ifelse(by_row, a$end[of], edge(a$at, max))
  known_fish <- known[match(x$visit[found], events$visit)]
  time <- as.numeric(x$time[found])
  true <- if (a$dates == "event") rep(NA_real_, length(time)) else a$at - clock * 3600
  near(events$start, start) && near(events$end, end) && identical(is.na(time), is.na(true)) &&
    all(abs(time - true)[known_fish] < 1, na.rm = TRUE)
}

tally <- c(agree = 0, stop = 0, wrong = 0)
for (i in seq_len(args[2])) {
  a <- draw()
  if (is.null(a)) next
  dir <- dwca_write(a$fish, a$rows)
  x <- tryCatch(
    pk_records_dwca(dir, "s", event = a$event, dates = a$dates, utc_offset = a$utc_offset),
    chk_error = function(e) conditionMessage(e)
  )
  unlink(dir, recursive = TRUE)
  # a table of the reader's that the table's own check refuses is the reader's fault, not a stop
  refused <- is.character(x) && grepl("is not a detection-record table", x, fixed = TRUE)
  said <- if (refused) "wrong" else if (is.character(x)) "stop" else if (agrees(x, a)) "agree" else "wrong"
  tally[said] <- tally[said] + 1
  if (said == "wrong" && tally["wrong"] <= 3) {
    message("archive ", i, ": event = ", paste(a$event, collapse = ", "), "; dates = ", a$dates)
    print(a$utc_offset)
    print(a$fish)
    print(a$rows)
    print(if (refused) x else attr(x, "events")[c("visit", "site", "start", "end", "utc_offset", "n_records")])
  }
}
cat("records_dwca_random seed", args[1], ":", sum(tally), "archives,", tally["agree"], "read as they are,",
    tally["stop"], "stopped,", tally["wrong"], "wrong\n")
# a run that stops on most of what it draws has shown little
if (tally["wrong"] > 0 || tally["agree"] < sum(tally) / 2) quit(status = 1)
