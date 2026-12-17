# The events as sets of row numbers, so a test does not depend on how events are numbered.
event_sets <- function(out) unname(split(seq_len(nrow(out)), out$event))

test_that("detections of one taxon closer than the window are one event", {
  x <- seen_at(c("10:00:00", "10:20:00", "11:30:00"))
  out <- pk_events_group(x, window = 30)
  expect_identical(event_sets(out), list(1:2, 3L))
  expect_type(out$event, "integer")
})

test_that("the gap is taken in time order, whatever order the rows come in", {
  x <- seen_at(c("11:30:00", "10:00:00", "10:20:00"))
  out <- pk_events_group(x, window = 30)
  expect_identical(event_sets(out), list(2:3, 1L))
  # rows keep their place, and nothing else about them changes
  expect_identical(out[names(x)], pk_records_check(x))
})

test_that("another taxon seen in between does not split or join an event", {
  x <- rbind(
    seen_at("10:00:00"), seen_at("10:10:00", taxon = "bear"), seen_at("10:20:00"),
    seen_at("10:50:00", taxon = "bear")
  )
  out <- pk_events_group(x, window = 30)
  expect_identical(out$event[1], out$event[3])
  expect_false(out$event[2] == out$event[1])
  # the bear's two sightings are 40 minutes apart: two events, though a deer was seen between
  expect_false(out$event[4] == out$event[2])
  expect_identical(length(unique(out$event)), 3L)
})

test_that("the gap is measured from the previous detection, not from the event's start", {
  x <- seen_at(c("10:00:00", "10:20:00", "10:40:00", "11:00:00"))
  expect_identical(event_sets(pk_events_group(x, window = 30)), list(1:4))
})

test_that("a gap equal to the window starts a new event, and one just under it does not", {
  expect_identical(event_sets(pk_events_group(seen_at(c("10:00:00", "10:30:00")), window = 30)), list(1L, 2L))
  expect_identical(event_sets(pk_events_group(seen_at(c("10:00:00", "10:29:59")), window = 30)), list(1:2))
})

test_that("the window is 30 minutes unless another is given, and other columns are kept", {
  x <- seen_at(c("10:00:00", "10:20:00", "10:55:00"))
  x$camera <- c("c1", "c2", "c3")
  out <- pk_events_group(x)
  expect_identical(event_sets(out), list(1:2, 3L))
  expect_identical(out$camera, c("c1", "c2", "c3"))
  expect_identical(names(out), c(names(pk_records_check(x)), "event"))
})

test_that("the window is in minutes", {
  x <- seen_at(c("10:00:00", "10:45:00"))
  expect_identical(event_sets(pk_events_group(x, window = 60)), list(1:2))
  expect_identical(event_sets(pk_events_group(x, window = 45)), list(1L, 2L))
  y <- seen_at(c("10:00:00", "10:00:20"))
  expect_identical(event_sets(pk_events_group(y, window = 0.5)), list(1:2))
  expect_identical(event_sets(pk_events_group(y, window = 0.25)), list(1L, 2L))
})

test_that("a window of zero makes every detection its own event", {
  # two cameras at one site that saw the deer at the same instant
  x <- rbind(seen_at(c("10:00:00", "10:00:01")), seen_at("10:00:00", visit = "v2"))
  expect_identical(length(unique(pk_events_group(x, window = 0)$event)), 3L)
  expect_identical(length(unique(pk_events_group(x, window = 30)$event)), 1L)
})

test_that("events are grouped by site, across the visits made to it", {
  # a camera swapped at midnight: seen ten minutes before and five minutes after
  x <- rbind(
    rec(visit = "v1", end = utc("2024-06-08 00:00:00"), effort = 5, time = utc("2024-06-07 23:50:00"),
        taxon = "deer", detected = 1L),
    rec(visit = "v2", start = utc("2024-06-08 00:00:00"), effort = 5, time = utc("2024-06-08 00:05:00"),
        taxon = "deer", detected = 1L)
  )
  expect_identical(event_sets(pk_events_group(x, window = 30)), list(1:2))
})

test_that("the same times at another site, or in another survey, are other events", {
  x <- rbind(seen_at("10:00:00"), seen_at("10:05:00", site = "b"), seen_at("10:10:00", survey = "t"))
  expect_identical(length(unique(pk_events_group(x, window = 30)$event)), 3L)
})

test_that("a detection with no time is its own event, and a row that is not a detection has none", {
  pass <- function(replicate, ...) {
    rec(replicate = replicate, end = utc("2024-06-03 00:00:00"), effort = 300, effort_unit = "s", ...)
  }
  x <- rbind(
    pass("1", taxon = "trout", detected = 1L), pass("2", taxon = "trout", detected = 1L),
    pass("3", taxon = "trout", detected = 0L), pass("4", taxon = "trout", detected = NA), pass("5")
  )
  out <- pk_events_group(x, window = 30)
  expect_false(anyNA(out$event[1:2]))
  expect_false(out$event[1] == out$event[2])
  expect_identical(out$event[3:5], rep(NA_integer_, 3))
  # beside timed detections at the site, an untimed one still stands alone
  mixed <- rbind(seen_at(c("10:00:00", "10:05:00")), rec(visit = "v2", taxon = "deer", detected = 1L))
  expect_identical(event_sets(pk_events_group(mixed, window = 30)), list(1:2, 3L))
  # a column already called `event` is replaced
  mixed$event <- "old"
  expect_type(pk_events_group(mixed)$event, "integer")
})

test_that("one detection is one event, and a table with none has an empty integer column", {
  expect_identical(pk_events_group(seen_at("10:00:00"))$event, 1L)
  expect_identical(pk_events_group(rec())$event, NA_integer_)
  none <- pk_events_group(rec()[0, ])
  expect_identical(none$event, integer())
})

test_that("events are numbered from one with no gaps", {
  set.seed(4)
  x <- records_from_history(pk_sim_occupancy(20, 6, psi = 0.7, p = 0.5))
  out <- pk_events_group(x, window = 30)
  ids <- sort(unique(out$event))
  expect_identical(ids, seq_along(ids))
  expect_identical(is.na(out$event), !out$detected %in% 1L)
  # an event holds one taxon at one site
  per <- unique(out[!is.na(out$event), c("event", "site", "taxon")])
  expect_identical(anyDuplicated(per$event), 0L)
})

test_that("the table is checked first, and the window must be one number, zero or more", {
  expect_error(pk_events_group(rec(site = NA_character_)), "is not a detection-record table")
  expect_error(pk_events_group(rec(), window = -1), "window")
  expect_error(pk_events_group(rec(), window = NA_real_), "window")
  expect_error(pk_events_group(rec(), window = c(10, 30)), "window")
  expect_error(pk_events_group(rec(), window = "30"), "window")
})

test_that("text of unknown encoding, as read.csv() gives it, is grouped as given, in any locale", {
  survey <- unmarked("\u00c9t\u00e9")
  river <- unmarked("Rivi\u00e8re")
  elan <- unmarked("\u00e9lan")
  # the survey beyond ASCII comes first, on a detection, where a radix sort checks it
  x <- rbind(
    seen_at("10:00:00", taxon = elan, site = river, survey = survey),
    seen_at("10:10:00", taxon = elan, site = river, survey = survey),
    seen_at("10:00:00", survey = "s"),
    seen_at("12:00:00", taxon = elan, site = river, survey = survey),
    seen_at("10:20:00", survey = "s")
  )
  # survey "s" sorts before the other by its bytes, so its event is the first
  in_both_locales(function() expect_identical(pk_events_group(x)$event, c(2L, 2L, 1L, 3L, 1L)))
})

test_that("one name spelled in Latin-1 and in UTF-8 is one site, whichever it is spelled first", {
  latin1 <- "Rivi\xe8re"
  Encoding(latin1) <- "latin1"
  utf8 <- "Rivi\u00e8re"
  hourly <- rbind(
    seen_at("10:00:00", site = latin1), seen_at("11:00:00", site = utf8), seen_at("12:00:00", site = latin1)
  )
  # close together they are one event, and an hour apart three
  close <- rbind(
    seen_at("10:00:00", site = latin1), seen_at("10:10:00", site = utf8), seen_at("10:20:00", site = latin1)
  )
  check <- function() {
    expect_identical(pk_events_group(hourly)$event, c(1L, 2L, 3L))
    expect_identical(pk_events_group(close)$event, c(1L, 1L, 1L))
  }
  in_both_locales(check)
})
