# pk_records_dwca() on Darwin Core archives written by hand (helper-dwca.R): every rule of the
# reader has a case whose answer is written below, not computed.

skip_if_not_installed("xml2")

utc <- function(x) as.POSIXct(x, tz = "UTC", format = "%Y-%m-%d %H:%M:%S")
bare <- function(x) {
  for (a in c("checks", "events", "dropped")) attr(x, a) <- NULL
  x
}

test_that("each event says what it found, its records of one fish added up", {
  x <- read_dwca()
  want <- data.frame(
    survey = "dwca", site = c("150_-20", "150_-20", "C", "150_-20.5"), visit = c("A", "A", "C", "B"),
    replicate = NA_character_,
    start = utc(c("2020-03-01 00:00:00", "2020-03-01 00:00:00", "2020-03-01 23:00:00", "2020-03-01 02:00:00")),
    end = utc(c("2020-03-01 00:00:00", "2020-03-01 00:00:00", "2020-03-01 23:00:00", "2020-03-01 02:00:00")),
    effort = c(60, 60, NA, NA), effort_unit = c("minute", "minute", NA, NA), time = utc(NA_character_),
    taxon = c("Carcharhinus limbatus", "Pagrus auratus", NA, NA),
    # the record that names nothing leaves its drop unknown, never empty; the drop with no record is
    detected = c(0L, 1L, NA, 0L), count = c(0, 5, NA, NA), utc_offset = 10, stringsAsFactors = FALSE
  )
  expect_identical(bare(x), want)
  expect_identical(pk_records_check(x), bare(x))
})

test_that("the events come back with what the archive says of each", {
  e <- attr(read_dwca(), "events")
  want <- data.frame(
    visit = c("A", "C", "B"), site = c("150_-20", "C", "150_-20.5"), eventID = c("A", "C", "B"),
    longitude = c(150, NA, 150), latitude = c(-20, NA, -20.5), depth_min_m = c(10, NA, 20.5),
    depth_max_m = c(12, NA, 20.5), locality = c("reef", "sand", NA), sampling_protocol = "baited video",
    start = utc(c("2020-03-01 00:00:00", "2020-03-01 23:00:00", "2020-03-01 02:00:00")),
    end = utc(c("2020-03-01 00:00:00", "2020-03-01 23:00:00", "2020-03-01 02:00:00")),
    utc_offset = 10, n_records = c(3L, 1L, 0L), stringsAsFactors = FALSE
  )
  expect_identical(e, want)
})

test_that("the checks are a table of one shape, one row an id", {
  ch <- attr(read_dwca(), "checks")
  expect_identical(names(ch), c("id", "group", "check", "value", "verdict", "n"))
  expect_identical(ch$id, c(
    "read_rows", "read_extensions", "read_event_time", "time_no_date", "time_utc_offset", "time_offset_longitude",
    "rec_event_other_date", "rec_event_other_id", "rec_event_missing", "rec_event_empty", "rec_event_parent",
    "rec_drop", "rec_no_name", "rec_repeated_id", "rec_absent_merged", "rec_zero_quantity", "rec_count_unknown",
    "rec_added", "rec_effort"
  ))
  expect_true(all(ch$verdict %in% c("pass", "found", "info")))
  expect_identical(ch$n, c(4, 0, 0, 0, 0, 0, 0, 0, 0, 1, 0, 0, 1, 0, 0, 0, 0, 1, 1))
  expect_identical(ch$verdict, c("info", "info", rep("pass", 7), "found", "info",
                                 "info", "found", rep("pass", 4), "info", "info"))
  # the same rows where the core is the occurrences
  expect_identical(attr(read_instants(), "checks")$id, ch$id)
})

test_that("an empty event is no fish seen, or unknown where asked", {
  x <- read_dwca(empty = "unknown")
  expect_identical(x$detected[x$visit == "B"], NA_integer_)
  expect_identical(x$detected[x$visit == "A"], c(0L, 1L))
  expect_match(dwca_check(x, "rec_event_empty")$value, "unknown")
  expect_match(dwca_check(read_dwca(), "rec_event_empty")$value, "nothing seen")
  expect_identical(x$count[x$visit == "B"], NA_real_)
})

test_that("a record whose event row is another campaign's keeps its own date and place, and the row is an empty drop", {
  x <- read_campaigns(utc_offset = 8, drop = "04 - failed:2021-03-10T10:30:30Z")
  want <- data.frame(
    site = c("114.5_-34.1", "114.5_-34.6", "114.5_-34.7", "114.5_-34.2", "114.5_-34.3"),
    visit = c("1:2021-03-09T11:05:05Z", "1:2020-10-02T08:08:08Z", "2:2020-10-01T09:09:09Z", "2:2021-03-09T12:10:10Z",
              "3:2021-03-10T09:20:20Z"),
    # the digits are a clock 8 hours ahead of UTC, whatever the `Z` says
    start = utc(c("2021-03-09 03:05:05", "2020-10-02 00:08:08", "2020-10-01 01:09:09", "2021-03-09 04:10:10",
                  "2021-03-10 01:20:20")),
    detected = c(1L, 1L, 1L, 0L, 0L), count = c(3, 4, 1, NA, NA), utc_offset = 8, stringsAsFactors = FALSE
  )
  expect_identical(bare(x)[names(want)], want)
  n <- function(id) dwca_check(x, id)$n
  expect_identical(n("rec_event_other_date"), 2)
  expect_identical(n("rec_event_missing"), 2)
  expect_identical(n("rec_event_empty"), 2)
  expect_identical(n("rec_drop"), 1)
  expect_identical(n("time_offset_longitude"), 0)
  found <- c("rec_event_other_date", "rec_event_missing", "rec_event_empty")
  expect_identical(vapply(found, function(id) dwca_check(x, id)$verdict, "", USE.NAMES = FALSE), rep("found", 3))
})

test_that("an offset the place cannot have is found", {
  x <- read_campaigns()
  expect_identical(unique(x$utc_offset), 0)
  # 114.5 degrees east is 7.6 hours ahead of UTC, so a `Z` there is not a clock's
  expect_identical(dwca_check(x, "time_offset_longitude")$n, 6)
  expect_identical(dwca_check(x, "time_offset_longitude")$verdict, "found")
  # round the clock: 13 hours ahead at 175 degrees west is 1.3 hours from it
  e <- dwca_set(dwca_events(), 1:3, eventDate = "2020-03-01T10:00+13", decimalLongitude = "-175",
                decimalLatitude = "-21")
  expect_identical(dwca_check(read_dwca(event = e), "time_offset_longitude")$n, 0)
})

test_that("a record and its event row written in two zones are one instant", {
  o <- dwca_set(dwca_fish(), 1:3, eventDate = "2020-03-01T00:00:00Z")
  x <- read_dwca(o)
  expect_identical(x$start[1], utc("2020-03-01 00:00:00"))
  # on the clock of its event row, whose date it is
  expect_identical(x$utc_offset[1], 10)
  expect_identical(dwca_check(x, "rec_event_other_date")$n, 0)
  expect_identical(dwca_check(x, "rec_event_missing")$n, 0)
})

test_that("an event row is one event, however its records write what names it", {
  # one instant written two ways, on some of its records
  e <- dwca_set(dwca_events(), 1, eventDate = "2020-03-01T10:00+10:00")
  o <- dwca_set(dwca_fish(), 1, eventDate = "2020-03-01T10:00:00+10:00")
  x <- pk_records_dwca(dwca_write(o, e), "s", event = c("eventID", "eventDate"))
  expect_identical(x$visit[1:2], rep("A:2020-03-01T10:00+10:00", 2))
  expect_identical(x$count[1:2], c(0, 5))
  o <- dwca_set(dwca_fish(), 1, locality = "Reef")
  e <- dwca_set(dwca_events(), 2, locality = "b")
  x <- pk_records_dwca(dwca_write(o, e), "s", event = c("eventID", "locality"))
  expect_identical(unique(x$visit), c("A:reef", "C:sand", "B:b"))
  # each record with its own instant is still of the one event
  e <- dwca_set(dwca_events(), 1, eventDate = "2020-03-01T10:00+10/2020-03-01T11:00+10")
  o <- dwca_set(dwca_fish(), 1:3, eventDate = sprintf("2020-03-01T10:%d0+10", 1:3))
  x <- pk_records_dwca(dwca_write(o, e), "s", event = c("eventID", "eventDate"), dates = "record")
  expect_identical(nrow(attr(x, "events")), 3L)
  # a record under one event's id that writes another's eventID is the first's, and counted
  e <- dwca_set(dwca_events(), 1:3, eventDate = NA, decimalLatitude = NA)
  x <- read_dwca(dwca_set(dwca_fish(), 1:3, eventID = "B"), e)
  expect_identical(x$visit, c("A", "A", "C", "B"))
  expect_identical(x$detected, c(0L, 1L, NA, 0L))
  expect_identical(dwca_check(x, "rec_event_other_id")$n, 3)
  expect_identical(dwca_check(x, "rec_event_other_id")$verdict, "found")
  # a row that leaves the term empty cannot say which of its records' two names is its own
  o <- dwca_set(dwca_fish(), 1:4, locality = c("p", "q", "q", "r"))
  e <- dwca_set(dwca_events(), 1:3, locality = c(NA, "b", "c"))
  expect_error(pk_records_dwca(dwca_write(o, e), "s", event = "locality"),
               "1 event row has records that `event` gives different names, for example A")
})

test_that("the same digits with two offsets are one event on a clock not settled, never an empty drop", {
  o <- dwca_set(dwca_fish(), 1:3, eventDate = "2020-03-01T10:00:00Z")
  read <- function(...) pk_records_dwca(dwca_write(o, dwca_events()), "s", event = c("eventID", "eventDate"), ...)
  expect_error(read(), "1 event holds times on more than one clock, for example A:2020")
  for (off in list(10, c("A:2020-03-01T10:00:00+10:00" = 10))) {
    x <- read(utc_offset = off)
    expect_identical(x$visit, rep(c("A:2020-03-01T10:00:00+10:00", "C:2020-03-02T09:00:00+10:00",
                                    "B:2020-03-01T12:00+10:00"), c(2, 1, 1)))
    expect_identical(x$start[1], utc("2020-03-01 00:00:00"))
    expect_identical(x$site[1], "150_-20")
    expect_identical(dwca_check(x, "rec_event_other_date")$n, 0)
  }
  # where the two agree only by their offsets, a clock the caller gives sets both aside
  o <- dwca_set(dwca_fish(), 1:3, eventDate = "2020-03-01T00:00:00Z")
  expect_identical(read()$start[1], utc("2020-03-01 00:00:00"))
  for (off in list(10, c("A:2020-03-01T10:00:00+10:00" = 10))) {
    expect_error(read(utc_offset = off), "3 records and their event rows agree on a time only by the offsets")
  }
  expect_identical(read(utc_offset = c("B:2020-03-01T12:00+10:00" = 9))$start[1], utc("2020-03-01 00:00:00"))
  # by the name the event has, which its records can give where its row leaves a term empty
  reef <- dwca_set(dwca_events(), 1:2, locality = c(NA, "sand"))
  fish <- dwca_set(dwca_fish(), 1:3, eventDate = "2020-03-01T00:00Z", locality = "reef")
  expect_error(
    pk_records_dwca(dwca_write(fish, reef), "s", event = c("eventID", "locality"), utc_offset = c("A:reef" = 8)),
    "3 records and their event rows agree on a time only by the offsets"
  )
  # one time with an offset and one without are two clocks as well
  o <- dwca_set(dwca_fish(), 1:3, eventDate = "2020-03-01T10:00:00")
  expect_error(read(), "more than one clock")
})

test_that("two rows of the event file under one name stop, whatever they agree on", {
  e <- dwca_set(dwca_events(), 1:2, eventID = "one", eventDate = "2020-03-01", locality = "reef")
  e <- dwca_set(e, 2, decimalLatitude = "-20", sampleSizeValue = "60", sampleSizeUnit = "minute")
  for (fish in list(dwca_fish(), dwca_fish()[4, ], dwca_set(dwca_fish(), 2, coreid = "B"))) {
    expect_error(read_dwca(fish, e), "1 name stands for more than one row of the event file, for example one: ")
  }
  expect_error(read_dwca(event = e, drop = "one"), NA)
})

test_that("a record to the minute is its event row's to the second", {
  e <- dwca_set(dwca_events(), 1, eventDate = "2020-03-01T10:20:30+10:00")
  o <- dwca_set(dwca_fish(), 1:3, eventDate = "2020-03-01T10:20+10:00")
  x <- pk_records_dwca(dwca_write(o, e), "s", event = c("eventID", "eventDate"))
  expect_identical(nrow(attr(x, "events")), 3L)
  expect_identical(x$start[1], utc("2020-03-01 00:20:30"))
  x <- read_dwca(o, e, dates = "record")
  expect_identical(nrow(attr(x, "events")), 3L)
  expect_identical(x$time[1], utc("2020-03-01 00:20:30"))
  o <- dwca_set(o, 1, eventDate = "2020-03-01T10:19+10:00")
  expect_error(read_dwca(o, e, dates = "record"), "1 record is dated outside")
  # and one to the second is its event row's to a fraction
  e <- dwca_set(dwca_events(), 1, eventDate = "2020-03-01T10:20:30.5+10:00")
  o <- dwca_set(dwca_fish(), 1:3, eventDate = "2020-03-01T10:20:30+10:00")
  x <- pk_records_dwca(dwca_write(o, e), "s", event = c("eventID", "eventDate"))
  expect_identical(nrow(attr(x, "events")), 3L)
  expect_identical(read_dwca(o, e, dates = "record")$time[1], utc("2020-03-01 00:20:30") + 0.5)
})

test_that("an event dated to the minute holds its records to the second, and is as long as they say", {
  o <- dwca_set(dwca_fish(), 1:3, eventDate = "2020-03-01T10:20:30+10")
  for (to in c("2020-03-01T10:20+10", "2020-03-01T10:00+10/2020-03-01T10:20+10", "2020-03-01T10:20:30+10",
               "2020-03-01T10:20:29+10/2020-03-01T10:20:30+10")) {
    x <- read_dwca(o, dwca_set(dwca_events(), 1, eventDate = to), dates = "record")
    expect_identical(x$time[1], utc("2020-03-01 00:20:30"), info = to)
    expect_identical(x$end[1], utc("2020-03-01 00:20:30"), info = to)
  }
  expect_error(
    read_dwca(o, dwca_set(dwca_events(), 1, eventDate = "2020-03-01T10:00+10"), dates = "record"),
    "in event A, dated 2020-03-01T10:00\\+10\\). An event row with one time is that long"
  )
  for (to in c("2020-03-01T10:19+10", "2020-03-01T10:20:29+10", "2020-03-01T10:20:29.5+10")) {
    expect_error(read_dwca(o, dwca_set(dwca_events(), 1, eventDate = to), dates = "record"), "dated outside", info = to)
  }
})

test_that("one moment written two ways is one event where no event row names it", {
  o <- dwca_set(dwca_instants()[1:3, ], 1:3, eventID = "1",
                eventDate = c("2020-03-01T10:20Z", "2020-03-01T10:20:00Z", "2020-03-02T10:20Z"))
  x <- read_instants(o, event = c("eventID", "eventDate"), dates = "event")
  expect_identical(x$visit, c("1:2020-03-01T10:20Z", "1:2020-03-02T10:20Z"))
  expect_identical(x$count, c(3, 3))
  # and two drops of one moment keep the names their own records write
  o <- dwca_set(o, 2, eventID = "2")
  x <- read_instants(o, event = c("eventID", "eventDate"), dates = "event")
  expect_identical(x$visit, c("1:2020-03-01T10:20Z", "2:2020-03-01T10:20:00Z", "1:2020-03-02T10:20Z"))
})

test_that("an event is missing its row only where no row was read for it, by its id or its name", {
  o <- dwca_set(dwca_fish(), 1:3, coreid = "Q", eventID = "B")
  x <- read_dwca(o)
  expect_identical(x$site[x$visit == "B"][1], "150_-20.5")
  expect_identical(dwca_check(x, "rec_event_missing")$n, 0)
  expect_identical(dwca_check(read_dwca(dwca_set(o, 1:3, eventID = "Z")), "rec_event_missing")$n, 1)
})

# Two records of one drop that no event row names, their dates written every way: one event, or a stop,
# unless the two are two times.
test_that("no way of writing a date splits a drop that no event row names", {
  forms <- c("2020-03-01", "2020-03-01T10:20", "2020-03-01T10:20Z", "2020-03-01T10:20:00Z", "2020-03-01T10:20+10",
             "2020-03-01T00:20Z", "2020-03-01T10:20:30Z", "2020-03-01T10:20:30.5Z", "2020-03-01T10:20:31Z",
             "2020-03-01T10:00Z/2020-03-01T11:00Z", "2020-03-01T10:00:00Z/2020-03-01T11:00Z",
             "2020-03-01T10:30Z/2020-03-01T11:30Z", "2020-03-02", "2020-03-01T10:00:30Z/2020-03-01T11:00:15Z",
             "2020-03-01/2020-03-01", "2020-03-01T10:00Z/2020-03-01T11:00:15Z",
             "2020-03-01T10:00Z/2020-03-01T12:00Z")
  # by their places above: pairs that are two times, by the digits and by the offsets
  two <- c("4 6", "3 6", "2 6", "4 7", "4 8", "4 9", "6 7", "6 8", "6 9", "7 9", "8 9",
           "6 10", "6 11", "6 12", "2 12", "3 12", "4 12", "5 12", "7 12", "8 12", "9 12", "10 12", "11 12",
           paste(1:12, 13), "6 14", "12 14", "13 14", "13 15", "6 16", "12 16", "13 16", "11 14",
           paste(c(6, 10:14, 16), 17))
  # and two times once an offset is given, which sets those written aside
  two_given <- c(two, "5 6")
  # and those that no offset given can settle
  one <- c("2 3", "2 4", "3 4", "2 5", "3 5", "4 5", "10 11")
  later <- "2020-03-20T10:20Z"
  for (i in seq_along(forms)) for (j in seq_along(forms)) {
    o <- dwca_set(dwca_instants()[1:3, ], 1:3, eventID = "1", eventDate = c(forms[i], forms[j], later))
    o$scientificName <- c("Aa", "Bb", "Cc")
    info <- paste(forms[i], "/", forms[j])
    pair <- paste(min(i, j), max(i, j))
    for (given in list(NULL, 10)) {
      x <- tryCatch(read_instants(o, event = c("eventID", "eventDate"), dates = "event", utc_offset = given),
                    error = function(err) conditionMessage(err))
      if (pair %in% (if (is.null(given)) two else two_given)) {
        expect_identical(if (is.character(x)) x else nrow(attr(x, "events")), 3L, info = info)
      } else if (!is.character(x)) {
        expect_identical(nrow(attr(x, "events")), 2L, info = info)
      }
      if (i == j || (pair %in% one && !is.null(given))) expect_false(is.character(x), info = info)
    }
  }
  # the same of another campaign's records, whose event row has another date
  o <- dwca_set(dwca_fish(), 1:2, eventDate = c("2020-05-01T10:20Z", "2020-05-01T10:20"))
  read <- function(...) pk_records_dwca(dwca_write(o, dwca_events()), "s", event = c("eventID", "eventDate"), ...)
  expect_error(read(), "more than one clock")
  expect_identical(dwca_check(read(utc_offset = 10), "rec_event_missing")$n, 1)
  o <- dwca_set(o, 2, eventDate = "2020-05-01T10:20:30Z")
  expect_error(read(), "Two names may be one event, A, dated 2020-05-01T10:20Z and 2020-05-01T10:20:30Z")
  # with each record's own date they are two instants
  o <- dwca_set(dwca_instants()[1:2, ], 1:2, eventID = "1", eventDate = c("2020-03-01T10:20Z", "2020-03-01T10:20:30Z"))
  expect_identical(nrow(attr(read_instants(o, event = c("eventID", "eventDate"), dates = "record"), "events")), 2L)
  # and one instant in two zones is one event, its clock not settled
  o <- dwca_set(o, 1:2, eventDate = c("2020-03-01T10:20+10", "2020-03-01T00:20Z"))
  expect_error(read_instants(o, event = c("eventID", "eventDate"), dates = "record"), "more than one clock")
  # two times that only their offsets bring together
  o <- dwca_set(o, 2, eventDate = "2020-03-01T00:20:30Z")
  expect_error(read_instants(o, event = c("eventID", "eventDate"), dates = "event"), "Two names may be one event")
  # unless the caller gives the offset: the digits are then the clock's, and they are two
  o <- dwca_set(o, 1:2, eventDate = c("2020-03-01T10:20+10", "2020-03-01T00:20Z"))
  for (off in list(10, c("1:2020-03-01T10:20+10" = 10, "1:2020-03-01T00:20Z" = 10))) {
    a <- attr(read_instants(o, event = c("eventID", "eventDate"), dates = "record", utc_offset = off), "events")
    expect_identical(a$start, a$end)
    expect_identical(sort(a$start), utc(c("2020-02-29 14:20:00", "2020-03-01 00:20:00")))
  }
  # given for one of two names that are one time by their offsets, it would split or stretch the event
  for (d in c("event", "record")) for (at in c("2020-03-01T00:20Z", "2020-03-01T00:20:30Z")) {
    o <- dwca_set(o, 2, eventDate = at)
    read <- function(...) read_instants(o, event = c("eventID", "eventDate"), dates = d, utc_offset = c(...))
    if (d == "record" && at == "2020-03-01T00:20:30Z") next
    for (off in list(c("1:2020-03-01T10:20+10" = 10), stats::setNames(0, paste0("1:", at)))) {
      expect_error(read(off), "One event, 1, is dated|Two names may be one event, 1", info = paste(d, at))
    }
  }
  o <- dwca_set(dwca_fish(), 1, coreid = "Q", eventID = "B", eventDate = "2020-03-01T02:00Z")
  o <- dwca_set(o, 2:4, eventDate = c("2020-03-01T10:00+10", "2020-03-01T10:00+10", "2020-03-02T09:00+10"))
  for (d in c("event", "record")) {
    expect_error(
      pk_records_dwca(dwca_write(o, dwca_events()), "s", event = c("eventID", "eventDate"), dates = d,
                      utc_offset = c("B:2020-03-01T12:00+10:00" = 10)),
      "One event, B, is dated", info = d
    )
  }
  # two rows of an event file are two events, however near
  e <- dwca_set(dwca_events(), 1:2, eventID = "1", eventDate = c("2020-03-01T10:20Z", "2020-03-01T10:20:30Z"))
  x <- pk_records_dwca(dwca_write(dwca_fish(), e), "s", event = c("eventID", "eventDate"))
  expect_identical(nrow(attr(x, "events")), 3L)
})

test_that("each end of an interval is as wide as it is itself written", {
  e <- dwca_set(dwca_events(), 1, eventDate = "2020-03-01T10:00+10/2020-03-01T11:00:30+10")
  o <- dwca_set(dwca_fish(), 1:3, eventDate = "2020-03-01T11:00:30+10")
  expect_identical(read_dwca(o, e, dates = "record")$end[1], utc("2020-03-01 01:00:30"))
  o <- dwca_set(o, 1, eventDate = "2020-03-01T11:00:31+10")
  expect_error(read_dwca(o, e, dates = "record"), "1 record is dated outside")
  o <- dwca_set(o, 1:3, eventDate = "2020-03-01T10:00:20+10/2020-03-01T11:00:30+10")
  expect_identical(read_dwca(o, e)$visit[1], "A")
  o <- dwca_set(o, 1, eventDate = "2020-03-01T10:00+10/2020-03-01T11:00:55+10")
  expect_error(read_dwca(o, e), "1 record is dated inside")
})

test_that("a record of no row stops beside a row of its name and nearly its date, whichever dates are read", {
  e <- dwca_set(dwca_events(), 2, eventDate = "2020-03-01T10:20:30+10")
  o <- dwca_set(dwca_fish(), 1, coreid = "Q", eventID = "B", eventDate = "2020-03-01T10:20+10")
  o <- dwca_set(o, 2:4, eventDate = c("2020-03-01T10:00+10", "2020-03-01T10:00+10", "2020-03-02T09:00+10"))
  for (d in c("event", "record")) {
    read <- function(e) pk_records_dwca(dwca_write(o, e), "s", event = c("eventID", "eventDate"), dates = d)
    expect_error(read(e), "Two names may be one event, B", info = d)
    wide <- dwca_set(e, 2, eventDate = "2020-03-01T10:00+10/2020-03-01T11:00+10")
    expect_error(read(wide), "Two names may be one event, B", info = d)
    expect_identical(nrow(attr(read(dwca_set(e, 2, eventDate = "2020-03-01T10:21+10")), "events")), 4L, info = d)
  }
})

test_that("a place, a depth range and a sample size are each from one source, whoever asks for them", {
  e <- dwca_set(dwca_events(), 1, minimumDepthInMeters = "10", maximumDepthInMeters = "12")
  o <- dwca_set(dwca_fish(), 1:3, minimumDepthInMeters = "30", decimalLongitude = "151")
  a <- attr(read_dwca(o, e), "events")[1, ]
  expect_identical(c(a$depth_min_m, a$depth_max_m), c(10, 12))
  cols_place <- c("decimalLongitude", "decimalLatitude")
  expect_identical(read_dwca(o, e, site = cols_place)$site[1], sub("_", ":", read_dwca(o, e)$site[1]))
  a <- attr(read_dwca(dwca_set(o, 1:3, maximumDepthInMeters = "31"), e), "events")[1, ]
  expect_identical(c(a$depth_min_m, a$depth_max_m), c(30, 31))
  # a name takes its event row's, or the record's whole where the row has half
  e <- dwca_set(dwca_events(), 1:3, decimalLongitude = c("150", "1", "2"), decimalLatitude = c(NA, "1", "2"))
  o <- dwca_set(dwca_fish(), 1:4, decimalLongitude = c(rep("151", 3), NA), decimalLatitude = c(rep("-21", 3), NA))
  x <- pk_records_dwca(dwca_write(o, e), "s", event = cols_place)
  expect_identical(x$visit[1], "151:-21")
  expect_identical(x$site[1], "151_-21")
  # and one number is one name, however it is written
  o <- dwca_set(dwca_instants()[1:2, ], 1:2, decimalLongitude = c("150", "150.0"), decimalLatitude = c("-20.0", "-20"),
                eventDate = "2020-03-01")
  x <- read_instants(o, event = c(cols_place, "eventDate"), site = cols_place, dates = "event")
  expect_identical(unique(x$visit), "150:-20:2020-03-01")
  expect_identical(unique(x$site), "150:-20")
  o <- dwca_set(o, 1:2, month = c("3", "03"), day = "1st")
  expect_identical(unique(read_instants(o, event = c("month", "day"), dates = "event")$visit), "3:1st")
})

# Every way a record and its event row can each write one drop's date, read each way: the answer is
# worked out from the digits and offsets typed here, and a read may stop but never give another.
test_that("no way of writing a drop's date twice splits it, empties it or moves it", {
  day <- as.numeric(utc("2020-03-01 00:00:00"))
  forms <- data.frame(
    text = c(NA, "2020-03-01", "2020-03-01T10:20", "2020-03-01T10:20Z", "2020-03-01T10:20:00+10:00",
             "2020-03-01T10:20:30+10", "2020-03-01T00:20:00Z", "2020-03-01T10:00+10/2020-03-01T11:00+10",
             "2020-03-01T10:20:30.5+10", "2021-01-01T10:20Z"),
    at = c(NA, day, day + c(37200, 37200, 37200, 37230, 1200, 36000, 37230.5), day + 306 * 86400 + 37200),
    offset = c(NA, NA, NA, 0, 10, 10, 0, 10, 10, 0), stringsAsFactors = FALSE
  )
  far <- nrow(forms)
  # the pairs that are two moments whichever way they are read, by their rows above
  two <- c("5 6", "6 7", "3 7", "4 7", "5 9", "7 9", paste(2:9, far))
  grid <- expand.grid(row = seq_len(far), record = seq_len(far), key = 1:2, given = c(FALSE, TRUE))
  # with a date in its name an event needs one
  grid <- grid[!(grid$key == 2 & is.na(forms$text[grid$row]) & is.na(forms$text[grid$record])), ]
  ran <- 0
  for (i in seq_len(nrow(grid))) {
    g <- grid[i, ]
    e <- dwca_set(dwca_events(), 1, eventDate = forms$text[g$row])
    o <- dwca_set(dwca_fish(), 1, eventDate = forms$text[g$record])
    x <- tryCatch(
      pk_records_dwca(dwca_write(o, e), "s", event = c("eventID", "eventDate")[seq_len(g$key)],
                      utc_offset = if (g$given) 10),
      error = function(err) conditionMessage(err)
    )
    info <- paste(forms$text[g$row], "/", forms$text[g$record], "/ key", g$key, "/ given", g$given)
    if (is.character(x)) next
    ran <- ran + 1
    a <- attr(x, "events")
    a <- a[a$eventID == "A", ]
    held <- a[a$n_records > 0, ]
    expect_identical(sum(x$count[x$taxon %in% "Pagrus auratus"]), 5, info = info)
    if (paste(min(g$row, g$record), max(g$row, g$record)) %in% two) {
      # the record is of a drop of its own, and the event row keeps its other two
      expect_identical(sort(a$n_records), 1:2, info = info)
      next
    }
    expect_identical(nrow(a), 1L, info = info)
    expect_identical(held$n_records, 3L, info = info)
    from <- if (is.na(forms$text[g$row])) g$record else g$row
    off <- if (g$given) 10 else forms$offset[from]
    want <- forms$at[from] - if (is.na(off)) 0 else off * 3600
    expect_identical(as.numeric(held$start), want, info = info)
  }
  # the two ends agree, or one is empty: reads that must not stop, for each key and offset
  expect_gt(ran, 4 * far)
})

test_that("one name for two events stops, saying which and what to do", {
  expect_error(
    pk_records_dwca(dwca_write(dwca_campaigns_fish(), dwca_campaigns()), "s"),
    "2 events hold more than one `eventDate`.* 1 \\(2021-03-09T11:05:05Z and 2020-10-02T08:08:08Z\\).*`event`"
  )
  # one record alone, its event row of another day under the same name
  o <- dwca_set(dwca_fish(), 4, eventDate = "2020-04-01T09:00:00+10:00", scientificName = "Pagrus auratus")
  expect_error(read_dwca(o), "1 event holds more than one `eventDate`, for example C")
})

test_that("each record's own instant is its time, on its drop's clock", {
  x <- read_instants()
  want <- data.frame(
    site = c("130.9_-12.5", "130.9_-12.5", "130.9_-12.5", "146.66732_-18.84581"),
    visit = c("7_1", "7_1", "7_1", "SR_D18_2"),
    start = utc(c("2004-04-26 23:57:38", "2004-04-26 23:57:38", "2004-04-26 23:57:38", "2005-01-02 07:00:00")),
    end = utc(c("2004-04-27 00:20:00", "2004-04-27 00:20:00", "2004-04-27 00:20:00", "2005-01-02 07:00:00")),
    time = utc(c("2004-04-26 23:57:38", "2004-04-27 00:13:02", "2004-04-27 00:20:00", "2005-01-02 07:00:00")),
    taxon = c("Echeneis naucrates", "Echeneis naucrates", "Decapterus russelli", "Decapterus russelli"),
    # the two records of one second are two sets of fish
    detected = 1L, count = c(2, 4, 4, 5), utc_offset = c(9.5, 9.5, 9.5, NA), stringsAsFactors = FALSE
  )
  expect_identical(bare(x)[names(want)], want)
  expect_identical(dwca_check(x, "rec_added")$n, 1)
  # one of the two drops is on a clock no offset places in UTC, with one record
  ch <- dwca_check(x, "time_utc_offset")
  expect_identical(ch$n, 1)
  expect_identical(ch$verdict, "found")
  expect_match(ch$value, "1 of 2 events, 1 records")
  # no event file, so a drop that found nothing is not in the archive at all
  expect_identical(dwca_check(x, "rec_event_empty")$verdict, "found")
  expect_match(dwca_check(x, "rec_event_empty")$value, "no event file")
  # and no event row is missing where there is no file to hold one
  expect_identical(dwca_check(x, "rec_event_missing")$n, 0)
  expect_identical(dwca_check(x, "rec_event_missing")$verdict, "info")
  # and the eventID the archive lacks is not made up
  expect_identical(attr(x, "events")$eventID, c(NA_character_, NA_character_))
  expect_identical(attr(x, "events")$n_records, c(4L, 1L))
})

test_that("an offset given for some events leaves the others the file's", {
  x <- read_instants(utc_offset = c(SR_D18_2 = 10))
  expect_identical(x$utc_offset, c(9.5, 9.5, 9.5, 10))
  expect_identical(x$time[4], utc("2005-01-01 21:00:00"))
  x <- read_instants(utc_offset = -8)
  expect_identical(unique(x$utc_offset), -8)
  expect_identical(x$time[4], utc("2005-01-02 15:00:00"))
  # the records keep their order and days on the clock they were written on
  expect_identical(format(x$time - 8 * 3600, "%Y-%m-%d"), c(rep("2004-04-27", 3), "2005-01-02"))
})

test_that("the history of an archive holds typed values, its days cut on the drop's clock", {
  # A and B are on 1 March on their own clock, and C on the 2nd, which is the 1st in UTC
  history <- function(taxon, ...) {
    h <- pk_history_build(read_dwca(site = "locality", ...), taxon = taxon, visit = 1)
    h[c("reef", "B", "sand"), , drop = FALSE]
  }
  days <- c("2020-03-01", "2020-03-02")
  want <- matrix(c(1L, 0L, NA, NA, NA, NA), 3, dimnames = list(c("reef", "B", "sand"), days))
  expect_identical(history("Pagrus auratus"), want)
  want[1, 1] <- 0L
  expect_identical(history("Carcharhinus limbatus"), want)
  # where an empty drop says nothing, its visit is not a 0
  want[, 1] <- c(1L, NA, NA)
  expect_identical(history("Pagrus auratus", empty = "unknown"), want)
  # once the drop's record has a name, its day is a visit, in the second column
  named <- dwca_set(dwca_fish(), 4, scientificName = "Pagrus auratus")
  want <- matrix(c(1L, 0L, NA, NA, NA, 1L), 3, dimnames = list(c("reef", "B", "sand"), days))
  expect_identical(history("Pagrus auratus", occurrence = named), want)
})

test_that("a site is the coordinates in full, other terms where named, or the event itself", {
  expect_identical(unique(read_dwca(site = "locality")$site), c("reef", "sand", "B"))
  x <- read_dwca(site = c("locality", "eventID"))
  # the text NA is no locality
  expect_identical(unique(x$site), c("reef:A", "sand:C", "B"))
  # one point written two ways is one place
  o <- dwca_set(dwca_instants(), 2, decimalLatitude = "-12.50")
  expect_identical(read_instants(o)$site[1], "130.9_-12.5")
  # a record with no coordinates is where the rest of its event is
  o <- dwca_set(dwca_instants(), 2, decimalLatitude = NA, decimalLongitude = NA)
  expect_identical(unique(read_instants(o)$site[1:3]), "130.9_-12.5")
  # half a position is none
  o <- dwca_set(dwca_instants(), 5, decimalLatitude = NA)
  expect_identical(read_instants(o)$site[4], "SR_D18_2")
  # and where the event row has a whole one, it is that, never half of each
  o <- dwca_set(dwca_fish(), 1:3, decimalLongitude = "151")
  expect_identical(unique(read_dwca(o)$site), c("150_-20", "C", "150_-20.5"))
  e <- dwca_set(dwca_events(), 1, locality = "B")
  expect_error(read_dwca(event = e, site = "locality"), "B has no `locality`.*another event's place")
})

test_that("two places or two clocks in one event stop", {
  e <- dwca_set(dwca_events(), 1:3, locality = c("a:b", "a", "c"), locationID = c("c", "b:c", "d"))
  expect_error(read_dwca(event = e, site = c("locality", "locationID")), "`site` gives two places one name.*: a:b:c")
  o <- dwca_set(dwca_instants(), 2, decimalLatitude = "-12.6")
  expect_error(read_instants(o), "1 event holds more than one place, for example 7_1 \\(130.9_-12.5 and 130.9_-12.6\\)")
  # a clock with no offset beside one with an offset is another clock
  o <- dwca_set(dwca_instants(), 2, eventDate = "2004-04-27T09:27:38")
  expect_error(read_instants(o), "1 event holds times on more than one clock, for example 7_1.*`utc_offset`")
  expect_identical(read_instants(o, utc_offset = c("7_1" = 9.5))$utc_offset, c(9.5, 9.5, 9.5, NA))
  e <- dwca_set(dwca_events(), 1, eventDate = "2020-03-01T10:00+10/2020-03-01T11:00")
  expect_error(read_dwca(event = e), "1 event holds times on more than one clock, for example A")
})

test_that("every form of date read is read, and no other", {
  read <- function(date) {
    e <- dwca_set(dwca_events(), 1:3, eventDate = date)
    x <- read_dwca(event = e)
    list(format(c(x$start[1], x$end[1]), "%Y-%m-%d %H:%M:%OS1"), x$utc_offset[1])
  }
  # a date alone runs to its last second, on a clock that is not known
  expect_identical(read("2020-03-01"), list(c("2020-03-01 00:00:00.0", "2020-03-01 23:59:59.0"), NA_real_))
  expect_identical(read("2020-03-01/2020-03-03"), list(c("2020-03-01 00:00:00.0", "2020-03-03 23:59:59.0"), NA_real_))
  expect_identical(read("2020-03-01T10:20"), list(rep("2020-03-01 10:20:00.0", 2), NA_real_))
  expect_identical(read("2020-03-01T10:20:30"), list(rep("2020-03-01 10:20:30.0", 2), NA_real_))
  expect_identical(read("2020-03-01T10:20:30.5Z"), list(rep("2020-03-01 10:20:30.5", 2), 0))
  expect_identical(read("2020-03-01T10:20+9:30"), list(rep("2020-03-01 00:50:00.0", 2), 9.5))
  expect_identical(read("2020-03-01T10:20+09:30"), list(rep("2020-03-01 00:50:00.0", 2), 9.5))
  expect_identical(read("2020-03-01T10:20+0930"), list(rep("2020-03-01 00:50:00.0", 2), 9.5))
  expect_identical(read("2020-03-01T10:20-8"), list(rep("2020-03-01 18:20:00.0", 2), -8))
  expect_identical(read("2020-03-01T10:20-03:30"), list(rep("2020-03-01 13:50:00.0", 2), -3.5))
  expect_identical(read("2020-03-01T10:20:00-08/2020-03-02T11:00:00-08"),
                   list(c("2020-03-01 18:20:00.0", "2020-03-02 19:00:00.0"), -8))
  for (date in c("2020", "2020-03", "2020-01-01/03", "2020-13-01", "2020-02-30", "2020-03-01T24:00", "2020-03-01T10",
                 "2020-03-01T10:60", "2020-03-01 10:20", "2020-03-01T10:20+15", "2020-03-01T10:20+10:75",
                 "2020-03-01T10:20 +10", "2020-03-01T10:20Z and after", "2020-03-01+10:00", "01/03/2020",
                 "2020-03-01/", "2020-03-01/2020-03-02/2020-03-03", "2020-03-01T10:20Z\u00a0x")) {
    expect_error(read(date), "3 values of `eventDate` are not a date", info = date)
  }
  expect_error(read("2020-03-03/2020-03-01"), "3 values of `eventDate` end before they start")
})

test_that("a date with no clock time has no offset to differ by, and takes its event's", {
  e <- dwca_set(dwca_events(), 1, eventDate = "2020-03-01")
  o <- dwca_set(dwca_fish(), 1:3, eventDate = c("2020-03-01T10:00:00+10:00", "2020-03-01T11:00:00+10:00", NA))
  x <- read_dwca(o, e, dates = "record")
  a <- x[x$visit == "A", ]
  expect_identical(a$time, utc(c("2020-03-01 00:00:00", "2020-03-01 01:00:00", NA)))
  expect_identical(a$start, utc(rep("2020-02-29 14:00:00", 3)))
  expect_identical(a$end, utc(rep("2020-03-01 13:59:59", 3)))
  expect_identical(a$utc_offset, c(10, 10, 10))
})

test_that("with each record's own date, a date alone is no instant and an interval is refused", {
  o <- dwca_set(dwca_instants(), 5, eventDate = "2005-01-02")
  x <- read_instants(o)
  expect_identical(x$time[4], utc(NA_character_))
  expect_identical(x$detected[4], 1L)
  expect_identical(x$end[4], utc("2005-01-02 23:59:59"))
  # a drop whose records have no date has no start
  x <- read_instants(dwca_set(dwca_instants(), 5, eventDate = NA))
  expect_identical(x$start[4], utc(NA_character_))
  expect_identical(dwca_check(x, "time_no_date")$n, 1)
  expect_identical(dwca_check(x, "time_no_date")$verdict, "found")
  o <- dwca_set(dwca_instants(), 5, eventDate = "2005-01-02T07:00/2005-01-02T08:00")
  expect_error(read_instants(o), "1 record is dated by an interval, for example SR_D18_2_1")
})

test_that("a record outside its event's dates stops, where each record has its own", {
  e <- dwca_set(dwca_events(), 1, eventDate = "2020-03-01T10:00:00+10:00/2020-03-01T11:00:00+10:00")
  o <- dwca_set(dwca_fish(), 1:3, eventDate = "2020-03-01T11:00:00+10:00")
  expect_identical(unique(read_dwca(o, e, dates = "record")$end[1:2]), utc("2020-03-01 01:00:00"))
  o <- dwca_set(o, 2, eventDate = "2020-03-01T11:00:01+10:00")
  expect_error(read_dwca(o, e, dates = "record"), "1 record is dated outside its event's `eventDate`, for example o2")
  # a record with no occurrenceID is named by its row
  expect_error(read_dwca(dwca_set(o, 2, occurrenceID = NA), e, dates = "record"), "for example row 2 ")
  # read by the event's date, a record dated inside its event's is not that event's date
  expect_error(read_dwca(o, e), "dated inside their event's `eventDate` or across it.*`dates = \"record\"`")
})

test_that("a taxon found at one instant and absent at another is found", {
  o <- dwca_set(dwca_instants(), 2, occurrenceStatus = "Absent", organismQuantity = "0")
  x <- read_instants(o)
  expect_identical(x$count[x$visit == "7_1"], c(4, 4))
  expect_identical(dwca_check(x, "rec_absent_merged")$n, 1)
  expect_identical(dwca_check(x, "rec_absent_merged")$verdict, "found")
  # the absence still dates the drop
  expect_identical(x$start[1], utc("2004-04-26 23:57:38"))
  # absent throughout: one row, at no instant
  o <- dwca_set(dwca_instants(), 1:3, occurrenceStatus = NA, organismQuantity = "0")
  x <- read_instants(o)
  fish <- x[x$taxon == "Echeneis naucrates", ]
  expect_identical(nrow(fish), 1L)
  expect_identical(fish$detected, 0L)
  expect_identical(fish$time, utc(NA_character_))
  expect_identical(dwca_check(x, "rec_added")$n, 2)
  expect_identical(dwca_check(x, "rec_absent_merged")$n, 0)
  # and by the event's date
  o <- dwca_set(dwca_fish(), 2, occurrenceStatus = "ABSENT", organismQuantity = NA)
  x <- read_dwca(o)
  expect_identical(x$count[x$taxon %in% "Pagrus auratus"], 2)
  expect_identical(dwca_check(x, "rec_absent_merged")$n, 1)
})

test_that("a status that is neither, and an absence with a count, stop", {
  expect_error(read_dwca(dwca_set(dwca_fish(), 1, occurrenceStatus = "common")),
               "1 record has an `occurrenceStatus`.*common")
  # NA written out is not an empty status: it may be a status not known
  expect_error(read_dwca(dwca_set(dwca_fish(), 1, occurrenceStatus = "NA")), "`occurrenceStatus`.*NA")
  expect_error(read_dwca(dwca_set(dwca_fish(), 3, individualCount = "2")),
               "1 record is absent with a count above 0.*o3")
})

test_that("a count of something else is not a count, and one unknown makes the sum unknown", {
  o <- dwca_set(dwca_fish(), 2, organismQuantityType = "% biomass")
  x <- read_dwca(o)
  expect_identical(x$count[2], NA_real_)
  expect_identical(x$detected[2], 1L)
  expect_identical(dwca_check(x, "rec_count_unknown")$n, 1)
  expect_identical(dwca_check(x, "rec_count_unknown")$verdict, "found")
  # a 0 of something else may be an absence, and no status says
  o <- dwca_set(dwca_fish(), 1:2, organismQuantity = c(NA, "0"), organismQuantityType = "% cover")
  expect_identical(dwca_check(read_dwca(o), "rec_zero_quantity")$n, 1)
  expect_identical(dwca_check(read_dwca(o), "rec_zero_quantity")$verdict, "found")
  o <- dwca_set(o, 2, occurrenceStatus = "present")
  expect_identical(dwca_check(read_dwca(o), "rec_zero_quantity")$n, 0)
  # two counts of one record that disagree on whether there was any
  for (v in list(c("0", "5"), c("5", "0"))) {
    o <- dwca_set(dwca_fish(), 1, individualCount = v[1], organismQuantity = v[2], organismQuantityType = "individuals")
    expect_error(read_dwca(o), "1 record has an `individualCount` and an `organismQuantity`.*for example o1")
  }
  o <- dwca_set(dwca_fish(), 2, organismQuantityType = "Individuals")
  expect_identical(read_dwca(o)$count[2], 5)
  # individualCount is read first
  o <- dwca_set(dwca_fish(), 2, individualCount = "7")
  expect_identical(read_dwca(o)$count[2], 9)
})

test_that("a record that names nothing is left out and listed", {
  d <- attr(read_dwca(), "dropped")
  expect_identical(d, data.frame(visit = "C", occurrenceID = "o4", taxon = NA_character_, count = 1,
                                 reason = "no_name", stringsAsFactors = FALSE))
  # beside a named one, it leaves the event what the named one says
  o <- dwca_set(dwca_fish(), 4, coreid = "A")
  x <- read_dwca(o)
  expect_identical(x$detected[x$visit == "A"], c(0L, 1L))
  expect_identical(x$detected[x$visit == "C"], 0L)
  expect_identical(nrow(attr(read_instants(), "dropped")), 0L)
  expect_identical(names(attr(read_instants(), "dropped")), names(d))
})

test_that("an event left out takes its records with it, and they are listed", {
  x <- read_dwca(drop = c("A", "B"))
  expect_identical(x$visit, "C")
  d <- attr(x, "dropped")
  expect_identical(d$occurrenceID, c("o1", "o2", "o3", "o4"))
  expect_identical(d$reason, c("drop", "drop", "drop", "no_name"))
  expect_identical(d$taxon[1:3], c("Pagrus auratus", "Pagrus auratus", "Carcharhinus limbatus"))
  expect_identical(d$count[1:3], c(2, 3, NA))
  expect_identical(dwca_check(x, "rec_drop")$n, 2)
  expect_identical(attr(x, "events")$visit, "C")
  # an event that would stop the read is one a caller can leave out
  o <- dwca_set(dwca_instants(), 2, decimalLatitude = "-12.6")
  expect_identical(read_instants(o, drop = "7_1")$visit, "SR_D18_2")
  expect_error(read_dwca(drop = c("A", "Z")), "`drop` names an event the archive lacks: Z")
  expect_error(read_dwca(drop = c("A", "B", "C")), "no event left")
})

test_that("a parent event with no record of its own is not a visit; one with records is", {
  e <- dwca_set(dwca_events(), 1:2, parentEventID = "C")
  o <- dwca_set(dwca_fish(), 4, coreid = "A")
  x <- read_dwca(o, e)
  expect_identical(unique(x$visit), c("A", "B"))
  expect_identical(dwca_check(x, "rec_event_parent")$n, 1)
  x <- read_dwca(dwca_fish(), e)
  expect_identical(unique(x$visit), c("A", "C", "B"))
  expect_identical(dwca_check(x, "rec_event_parent")$n, 0)
  # a parent's own date is not read, so it may be a year; with records it is a visit's, and stops
  e <- dwca_set(e, 3, eventDate = "2020")
  expect_identical(unique(read_dwca(o, e)$visit), c("A", "B"))
  expect_error(read_dwca(dwca_fish(), e), "not a date the reader reads")
  # an event that names itself its parent has no child
  x <- read_dwca(o, dwca_set(dwca_events(), 2, parentEventID = "B"))
  expect_true("B" %in% x$visit)
})

test_that("an occurrence with only its core id takes its event's values, and its own come first", {
  o <- dwca_set(dwca_fish(), 1, decimalLatitude = "-21", decimalLongitude = "151", locality = "wall")
  o <- dwca_set(o, 2:3, decimalLatitude = "-21", decimalLongitude = "151")
  e <- attr(read_dwca(o), "events")
  expect_identical(e$site[1], "151_-21")
  expect_identical(e$depth_min_m[1], 10)
  # a locality its records disagree on is not one
  expect_identical(e$locality[1], NA_character_)
  # an occurrence whose core id is no event's is an event of its own, with no event row
  x <- read_dwca(dwca_set(dwca_fish(), 1, coreid = "Q"))
  expect_true("Q" %in% x$visit)
  expect_identical(dwca_check(x, "rec_event_missing")$n, 1)
  expect_identical(dwca_check(x, "rec_event_other_date")$n, 0)
  expect_identical(x$start[x$visit == "Q"], utc(NA_character_))
})

test_that("effort is the sample size where both its parts are filled", {
  e <- dwca_set(dwca_events(), 2:3, sampleSizeValue = c("30", NA), sampleSizeUnit = c(NA, "minute"))
  x <- read_dwca(event = e)
  expect_identical(attr(x, "events")$visit, c("A", "C", "B"))
  expect_identical(x$effort, c(60, 60, NA, NA))
  expect_identical(x$effort_unit, c("minute", "minute", NA, NA))
  expect_identical(dwca_check(x, "rec_effort")$verdict, "found")
  expect_match(dwca_check(x, "rec_effort")$value, "1 of 3 events; 2 with")
  # half a record's size is not joined to its event row's
  o <- dwca_set(dwca_fish(), 1:3, sampleSizeValue = "1")
  expect_identical(unique(read_dwca(o)$effort[1:2]), 60)
  o <- dwca_set(dwca_fish(), 1:3, sampleSizeValue = "2", sampleSizeUnit = "hour")
  expect_identical(unique(read_dwca(o)$effort_unit[1:2]), "hour")
  o <- dwca_set(dwca_instants(), 1:4, sampleSizeValue = c("60", "30", "60", "60"), sampleSizeUnit = "minute")
  expect_error(read_instants(o),
               "1 event holds more than one sample size, for example 7_1 \\(60 minute and 30 minute\\)")
})

test_that("an eventTime is not read, and an occurrenceID used twice is found", {
  x <- read_dwca(dwca_set(dwca_fish(), 1:2, eventTime = "10:00", occurrenceID = "o9"))
  expect_identical(dwca_check(x, "read_event_time")$n, 2)
  expect_identical(dwca_check(x, "read_event_time")$verdict, "found")
  expect_identical(dwca_check(x, "rec_repeated_id")$n, 1)
  expect_identical(dwca_check(x, "rec_repeated_id")$verdict, "found")
})

test_that("meta.xml says what each file holds: its separator, quotes, encoding, order and constants", {
  want <- bare(read_dwca())
  fish <- dwca_fish()
  expect_identical(bare(read_dwca(write = list(sep = ",", quote = "\""))), want)
  expect_identical(bare(read_dwca(write = list(sep = "|"))), want)
  expect_identical(bare(read_dwca(write = list(header = 0))), want)
  expect_identical(bare(read_dwca(fish[c(1, 7:2)])), want)
  # a term with a value and no column holds it on every row; one with both fills the empty cells
  x <- read_dwca(fish[1:3], write = list(constant = c(occurrenceStatus = "absent")))
  expect_identical(x$detected[x$visit == "A"], c(0L, 0L))
  x <- read_dwca(fish, write = list(default = c(scientificName = "Animalia")))
  expect_identical(x$taxon[x$visit == "C"], "Animalia")
  # quoted fields hold separators, quotes and line ends
  fish$scientificName[1:2] <- "Pagrus \"auratus\",\nForster"
  x <- read_dwca(fish, write = list(sep = ",", quote = "\""))
  expect_identical(x$taxon[2], "Pagrus \"auratus\",\nForster")
  expect_identical(x$count[2], 5)
  # and where the file has no quotes, one is text
  fish$scientificName[1:2] <- "Pagrus \"auratus"
  expect_identical(read_dwca(fish)$taxon[2], "Pagrus \"auratus")
})

test_that("what meta.xml leaves out has the value the standard gives it", {
  want <- bare(read_dwca())
  strip <- function(m) {
    for (a in c("encoding", "fieldsTerminatedBy", "linesTerminatedBy", "fieldsEnclosedBy")) {
      m <- gsub(paste0(" ", a, "=\"[^\"]*\""), "", m)
    }
    m
  }
  expect_identical(bare(read_dwca(write = list(sep = ",", quote = "\"", meta = strip))), want)
  # the lines passed over may be a title and need not have the records' shape
  title <- list(header = 1, lines = function(v) c("A title, and \"more", v),
                meta = function(m) gsub("=\"1\"( rowType=\"[^\"]*Occ)", "=\"2\"\\1", m))
  expect_identical(bare(read_dwca(write = title)), want)
  # no header is passed over unless it says so: the first drop's own line is read
  none <- list(sep = ",", quote = "\"", header = 0, meta = function(m) gsub(" ignoreHeaderLines=\"0\"", "", m))
  expect_identical(bare(read_dwca(write = none)), want)
})

test_that("a term two vocabularies share is Darwin Core's, and one given twice stops", {
  field <- function(uri) {
    list(meta = function(m) sub("</extension>", paste0("<field index=\"1\" term=\"", uri, "\"/></extension>"), m))
  }
  other <- field("http://example.org/terms/scientificName")
  expect_identical(bare(read_dwca(write = other)), bare(read_dwca()))
  expect_error(read_dwca(write = field("http://rs.tdwg.org/dwc/terms/scientificName")), "a term twice.*scientificName")
  # alone, it is still not Darwin Core's
  count <- list(meta = function(m) sub("http://rs.tdwg.org/dwc/terms/individualC", "http://example.org/individualC", m))
  expect_identical(read_dwca(write = count)$count[2], NA_real_)
})

test_that("a table in several files is their rows in order", {
  dir <- dwca_write(dwca_fish(), dwca_events())
  path <- file.path(dir, "occurrence.txt")
  v <- readLines(path)
  writeLines(v[c(1, 4, 5)], file.path(dir, "more.txt"))
  writeLines(v[1:3], path)
  meta <- file.path(dir, "meta.xml")
  two <- "<location>occurrence.txt</location><location>more.txt</location>"
  writeLines(sub("<location>occurrence.txt</location>", two, readLines(meta), fixed = TRUE), meta)
  expect_identical(bare(pk_records_dwca(dir, "dwca")), bare(read_dwca()))
})

test_that("line ends and a byte-order mark are no part of a value, and a NUL byte stops", {
  want <- bare(read_dwca())
  rewrite <- function(f, meta = identity, ...) {
    dir <- dwca_write(dwca_fish(), dwca_events(), ...)
    for (n in c("event.txt", "occurrence.txt")) {
      path <- file.path(dir, n)
      writeBin(f(readBin(path, "raw", file.size(path))), path)
    }
    m <- file.path(dir, "meta.xml")
    writeLines(meta(readLines(m)), m)
    pk_records_dwca(dir, "dwca")
  }
  text <- function(f) function(b) charToRaw(f(rawToChar(b)))
  crlf <- text(function(v) gsub("\n", "\r\n", v))
  expect_identical(bare(rewrite(crlf)), want)
  expect_identical(bare(rewrite(crlf, sep = ",", quote = "\"")), want)
  cr <- function(m) gsub("linesTerminatedBy=\"\\\\n\"", "linesTerminatedBy=\"\\\\r\"", m)
  expect_identical(bare(rewrite(text(function(v) gsub("\n", "\r", v)), cr)), want)
  # a line end of the other kind would leave a file all header, and every event empty
  lf_as_cr <- text(function(v) gsub("\n", "\r", v))
  expect_error(rewrite(lf_as_cr), "its lines do not end as meta.xml says")
  expect_error(rewrite(identity, cr), "its lines do not end as meta.xml says")
  expect_error(rewrite(text(function(v) sub("\n$", "\rx\n", v))), "its lines do not end as meta.xml says")
  # inside quotes one is text, which R reads as the other
  fish <- dwca_set(dwca_fish(), 1:2, scientificName = "Pagrus\rauratus")
  expect_identical(read_dwca(fish, write = list(sep = ",", quote = "\""))$taxon[2], "Pagrus\nauratus")
  # with no header to hide it, the mark would be the first id's, and before a quote a stray one
  for (quote in c("", "\"")) {
    dir <- dwca_write(dwca_fish(), dwca_events(), sep = ",", quote = quote, header = 0)
    path <- file.path(dir, "event.txt")
    writeBin(c(as.raw(c(0xef, 0xbb, 0xbf)), readBin(path, "raw", file.size(path))), path)
    x <- pk_records_dwca(dir, "dwca")
    expect_identical(bare(x), want)
    expect_identical(dwca_check(x, "rec_event_missing")$n, 0)
  }
  expect_error(rewrite(function(b) c(b, as.raw(0L))), "NUL byte")
})

test_that("a name is read in the file's encoding, and a file not in it stops", {
  fish <- dwca_set(dwca_fish(), 1:2, scientificName = "Decapterus russelli (R\u00fcppell, 1830)")
  for (encoding in c("UTF-8", "latin1", "ISO-8859-1")) {
    x <- read_dwca(fish, write = list(encoding = encoding))
    expect_identical(charToRaw(x$taxon[2]), charToRaw("Decapterus russelli (R\u00fcppell, 1830)"), info = encoding)
  }
  dir <- dwca_write(fish, dwca_events(), encoding = "latin1")
  meta <- readLines(file.path(dir, "meta.xml"))
  writeLines(gsub("latin1", "UTF-8", meta), file.path(dir, "meta.xml"))
  expect_error(pk_records_dwca(dir, "s"), "occurrence.txt could not be read: .*UTF-8")
  expect_error(read_dwca(write = list(meta = function(m) gsub("UTF-8", "no-such", m))), "could not be read: .*no-such")
})

test_that("surrounding spaces are no part of a value, and spaces alone are none", {
  fish <- dwca_set(dwca_fish(), 1, scientificName = " Pagrus auratus ", occurrenceStatus = " present")
  fish <- dwca_set(fish, 4, scientificName = "  ")
  expect_identical(bare(read_dwca(fish)), bare(read_dwca()))
})

test_that("an extension that is not read is named", {
  # nor need it be one the reader could read
  other <- paste0(
    "<extension fieldsTerminatedBy=\"||\" dateFormat=\"DD/MM/YYYY\" ",
    "rowType=\"http://rs.iobis.org/obis/terms/ExtendedMeasurementOrFact\">",
    "<files><location>measurement.txt</location></files><coreid index=\"0\"/></extension>"
  )
  x <- read_dwca(write = list(others = other))
  expect_identical(dwca_check(x, "read_extensions")$n, 1)
  expect_match(dwca_check(x, "read_extensions")$value, "measurement.txt")
  expect_identical(bare(x), bare(read_dwca()))
})

test_that("an archive that is not one stops, by name", {
  edit <- function(from, to) list(meta = function(m) sub(from, to, m, fixed = TRUE))
  dir <- dwca_write(dwca_fish(), dwca_events())
  unlink(file.path(dir, "meta.xml"))
  expect_error(pk_records_dwca(dir, "s"), "no meta.xml")
  expect_error(pk_records_dwca(file.path(dir, "none"), "s"), "names no directory.*unzipped")
  expect_error(read_dwca(write = list(meta = function(m) sub("</archive>", "", m))), "meta.xml could not be read")
  expect_error(read_dwca(write = edit("dwc/terms/Event", "dwc/terms/Taxon")), "core is Taxon")
  expect_error(read_dwca(write = edit("dwc/terms/Occurrence", "dwc/terms/Taxon")), "no table of occurrences")
  expect_error(read_dwca(write = edit("occurrence.txt", "gone.txt")), "has no gone.txt")
  expect_error(read_dwca(write = edit("occurrence.txt", "../gone.txt")), "outside the archive")
  expect_error(read_dwca(write = edit("index=\"3\"", "index=\"30\"")), "names column 31")
  expect_error(read_dwca(write = edit("fieldsTerminatedBy=\"\\t\"", "fieldsTerminatedBy=\"ab\"")), "fieldsTerminatedBy")
  expect_error(read_dwca(write = edit("fieldsEnclosedBy=\"\"", "fieldsEnclosedBy=\"ab\"")), "fieldsEnclosedBy")
  expect_error(read_dwca(write = edit("linesTerminatedBy=\"\\n\"", "linesTerminatedBy=\"x\"")), "linesTerminatedBy")
  expect_error(read_dwca(write = edit("ignoreHeaderLines=\"1\"", "ignoreHeaderLines=\"one\"")), "ignoreHeaderLines")
  expect_error(read_dwca(write = edit("index=\"3\"", "index=\"three\"")), "an index is not a whole number")
  expect_error(read_dwca(write = edit(" term=\"", " name=\"")), "a field names no term")
  expect_error(read_dwca(write = edit("<id index=\"0\"/>", "")), "which column holds the id of its events,")
  expect_error(read_dwca(write = edit("<coreid index=\"0\"/>", "")), "the id of its occurrences' events")
  expect_error(read_dwca(write = edit("<core ", "<core dateFormat=\"YYYY-DD-MM\" ")), "writes dates as YYYY-DD-MM")
  expect_error(read_dwca(write = edit("<core ", "<core dateFormat=\"yyyy-mm-dd\" ")), NA)
  expect_error(read_dwca(write = list(others = "<core rowType=\"x\"/>")), "it has 2 cores")
  expect_error(read_dwca(write = edit("<location>event.txt</location>", "")), "names no file for its Event table")
  expect_error(read_dwca(dwca_fish()[-3]), "no `scientificName`")
  twice <- dwca_set(dwca_events(), 2, id = "A")
  expect_error(read_dwca(event = twice), "1 id of its events is used more than once: A")
})

test_that("a row with too many fields or too few stops, as a quote that closes nothing does", {
  cut <- function(f) list(lines = function(v) c(v[-length(v)], f(v[length(v)])))
  expect_error(read_dwca(write = cut(function(v) sub("\t[^\t]*$", "", v))), "1 record has a different number of fields")
  expect_error(read_dwca(write = cut(function(v) paste0(v, "\tx"))), "1 record has a different number of fields")
  expect_error(read_dwca(write = list(lines = function(v) c(v, ""))), "1 record has a different number of fields")
  expect_error(read_dwca(write = c(list(sep = ",", quote = "\""), cut(function(v) sub("\"", "", v)))), "quote")
  expect_error(read_dwca(write = list(lines = function(v) character())), "occurrence.txt could not be read: .*empty")
})

test_that("a number that does not parse stops", {
  expect_error(read_dwca(dwca_set(dwca_fish(), 1, individualCount = "two")),
               "1 value of `individualCount` is not a number.*two")
  expect_error(read_dwca(dwca_set(dwca_fish(), 1, individualCount = "-2")), "`individualCount` is below 0")
  expect_error(read_dwca(dwca_set(dwca_fish(), 2, organismQuantity = "Inf")), "`organismQuantity` is not a number")
  expect_error(read_dwca(event = dwca_set(dwca_events(), 1, decimalLatitude = "20S")),
               "`decimalLatitude` is not a number")
  expect_error(read_dwca(event = dwca_set(dwca_events(), 1, sampleSizeValue = "1 h")),
               "`sampleSizeValue` is not a number")
  # a quantity of something else may be written in words
  o <- dwca_set(dwca_fish(), 2, organismQuantity = "many", organismQuantityType = "SACFOR scale")
  expect_identical(read_dwca(o)$count[2], NA_real_)
})

test_that("`event` names terms both files hold, or for occurrences alone is a function", {
  expect_error(read_dwca(event = dwca_events()[-2]), NA)
  expect_error(pk_records_dwca(dwca_write(dwca_fish(), dwca_events()), "s", event = "occurrenceID"),
               "no `occurrenceID` in its event file")
  expect_error(pk_records_dwca(dwca_write(dwca_fish(), dwca_events()), "s", event = dwca_drop), "function.*event file")
  expect_error(read_instants(event = "eventID"), "occurrences have no `eventID`.*`event`")
  expect_error(read_instants(event = "recordedBy"), "occurrences have no `recordedBy`")
  expect_error(read_instants(dwca_set(dwca_instants(), 1, recordedBy = "me"), event = "recordedBy"),
               "4 records have no `recordedBy`.*`event`")
  expect_error(read_instants(event = function(o) "one"), "one name for each of the 5 records")
  expect_error(read_instants(event = function(o) o$noSuchTerm), "one name for each of the 5 records")
  expect_error(read_instants(event = function(o) c(NA, o$id[-1])), "one name for each of the 5 records")
  expect_error(read_instants(event = function(o) seq_len(nrow(o))), "one name for each of the 5 records")
  # two events whose names join to one
  o <- dwca_set(dwca_instants(), 1:5, recordedBy = c("a:b", "a", "a", "a", "a"),
                locality = c("c", "b:c", "d", "e", "f"))
  expect_error(read_instants(o, event = c("recordedBy", "locality")), "one name.*a:b:c")
})

test_that("the arguments are checked", {
  expect_error(read_dwca(dates = "both"), "dates")
  expect_error(read_dwca(empty = "zero"), "empty")
  expect_error(read_dwca(site = "nowhere"), "no `nowhere`")
  expect_error(read_dwca(site = 3), "site")
  expect_error(read_dwca(site = character()), "`site` must not be empty")
  expect_error(read_dwca(utc_offset = 15), "-12 to 14")
  expect_error(read_dwca(utc_offset = "8"), "must be hours from UTC")
  expect_error(read_dwca(utc_offset = NA_real_), "must be hours from UTC")
  expect_error(read_dwca(utc_offset = c(8, 9)), "no names")
  expect_error(read_dwca(utc_offset = c(A = 8, A = 9)), "twice")
  expect_error(read_dwca(utc_offset = c(Z = 8)), "`utc_offset` names an event the archive lacks: Z")
  # an event left out may be named
  expect_error(read_dwca(utc_offset = c(A = 8), drop = "A"), NA)
})

test_that("an archive with no occurrence rows holds empty events; one with no events either stops", {
  x <- read_dwca(dwca_fish()[0, ])
  expect_identical(x$visit, c("A", "B", "C"))
  expect_identical(x$detected, c(0L, 0L, 0L))
  expect_identical(nrow(attr(x, "dropped")), 0L)
  expect_error(read_dwca(dwca_fish()[0, ], dwca_events()[0, ]), "no event")
  expect_error(read_instants(dwca_instants()[0, ]), "no event")
  # no event row at all, and occurrences
  x <- read_dwca(event = dwca_events()[0, ])
  expect_identical(unique(x$visit), c("A", "C"))
})

test_that("without xml2 the read says what to install", {
  local_mocked_bindings(dwca_xml2_installed = function() FALSE)
  expect_error(read_dwca(), "install.packages\\(\"xml2\"\\)")
})
