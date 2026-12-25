test_that("by visit there is one row per survey unit, however many detections it holds", {
  x <- rbind(
    rec(time = utc(c("2024-06-04 05:00:00", "2024-06-04 05:01:00", "2024-06-05 09:00:00")),
        taxon = c("deer", "deer", "bear"), detected = 1L),
    rec(site = "b", visit = "v9", start = utc("2024-06-03 12:00:00"), end = utc("2024-06-05 00:00:00"),
        effort = 1.5)
  )
  out <- pk_effort_tally(x)
  expect_identical(
    names(out), c("survey", "site", "visit", "replicate", "start", "end", "effort", "effort_unit", "days")
  )
  expect_identical(out$site, c("a", "b"))
  expect_identical(out$effort, c(10, 1.5))
  expect_identical(out$days, c(10, 1.5))
  expect_identical(pk_effort_tally(x, by = "visit"), out)
})

test_that("by visit keeps a unit with no dates, and its effort as the source gave it", {
  x <- rec(replicate = c("1", "2"), start = utc(NA_character_), end = utc(NA_character_), effort = 300,
           effort_unit = "s", taxon = "trout", detected = c(1L, 0L))
  out <- pk_effort_tally(x)
  expect_identical(out$replicate, c("1", "2"))
  expect_identical(out$effort, c(300, 300))
  expect_identical(out$days, c(NA_real_, NA_real_))
})

test_that("by day a unit's time is split at each UTC midnight", {
  out <- pk_effort_tally(out_from("2024-06-03 16:00:00", "2024-06-05 04:00:00"), by = "day")
  expect_identical(names(out), c("survey", "site", "period", "units", "days"))
  expect_s3_class(out$period, "Date")
  expect_identical(out$period, as.Date(c("2024-06-03", "2024-06-04", "2024-06-05")))
  expect_equal(out$days, c(8 / 24, 1, 4 / 24), tolerance = 1e-12)
  expect_identical(out$units, c(1L, 1L, 1L))
})

test_that("a unit that ends at midnight is not out on the day that begins there", {
  out <- pk_effort_tally(out_from("2024-06-03 00:00:00", "2024-06-05 00:00:00"), by = "day")
  expect_identical(out$period, as.Date(c("2024-06-03", "2024-06-04")))
  expect_identical(out$days, c(1, 1))
})

test_that("days and weeks are UTC days and weeks on a machine in any time zone", {
  # Sunday 22:00 to Monday 02:00 UTC, which is Sunday afternoon in Vancouver
  x <- out_from("2024-06-09 22:00:00", "2024-06-10 02:00:00")
  local({
    old <- Sys.getenv("TZ", unset = NA)
    on.exit(if (is.na(old)) Sys.unsetenv("TZ") else Sys.setenv(TZ = old))
    for (tz in c("UTC", "America/Vancouver", "Pacific/Auckland")) {
      Sys.setenv(TZ = tz)
      day <- pk_effort_tally(x, by = "day")
      expect_identical(day$period, as.Date(c("2024-06-09", "2024-06-10")), label = tz)
      expect_equal(day$days, c(2 / 24, 2 / 24), tolerance = 1e-12, label = tz)
      week <- pk_effort_tally(x, by = "week")
      expect_identical(week$period, as.Date(c("2024-06-03", "2024-06-10")), label = tz)
      expect_equal(week$days, c(2 / 24, 2 / 24), tolerance = 1e-12, label = tz)
    }
  })
})

test_that("a week runs Monday to Sunday and is named by its Monday, across a new year", {
  day_of <- function(d) pk_effort_tally(out_from(paste(d, "06:00:00"), paste(d, "18:00:00")), by = "week")$period
  expect_identical(day_of("2024-06-09"), as.Date("2024-06-03"))  # a Sunday
  expect_identical(day_of("2024-06-10"), as.Date("2024-06-10"))  # a Monday
  expect_identical(day_of("2024-12-31"), as.Date("2024-12-30"))
  expect_identical(day_of("2025-01-01"), as.Date("2024-12-30"))
  expect_identical(day_of("2025-01-06"), as.Date("2025-01-06"))
})

test_that("a unit that spans two weeks is one unit in each, its days split between them", {
  # Saturday noon to Tuesday noon
  out <- pk_effort_tally(out_from("2024-06-08 12:00:00", "2024-06-11 12:00:00"), by = "week")
  expect_identical(out$period, as.Date(c("2024-06-03", "2024-06-10")))
  expect_identical(out$units, c(1L, 1L))
  expect_identical(out$days, c(1.5, 1.5))
})

test_that("two units that hand over at one instant count it once", {
  noon <- rbind(
    out_from("2024-06-03 00:00:00", "2024-06-04 12:00:00", visit = "v1"),
    out_from("2024-06-04 12:00:00", "2024-06-06 00:00:00", visit = "v2")
  )
  out <- pk_effort_tally(noon, by = "day")
  expect_identical(out$days, c(1, 1, 1))
  expect_identical(out$units, c(1L, 2L, 1L))
  midnight <- rbind(
    out_from("2024-06-03 00:00:00", "2024-06-04 00:00:00", visit = "v1"),
    out_from("2024-06-04 00:00:00", "2024-06-05 00:00:00", visit = "v2")
  )
  out <- pk_effort_tally(midnight, by = "day")
  expect_identical(out$days, c(1, 1))
  expect_identical(out$units, c(1L, 1L))
})

test_that("two units out together at one site add up", {
  x <- rbind(
    out_from("2024-06-03 00:00:00", "2024-06-05 00:00:00", visit = "v1"),
    out_from("2024-06-03 12:00:00", "2024-06-04 12:00:00", visit = "v2")
  )
  out <- pk_effort_tally(x, by = "day")
  expect_identical(out$days, c(1.5, 1.5))
  expect_identical(out$units, c(2L, 2L))
  expect_identical(pk_effort_tally(x, by = "week")$units, 2L)
  expect_identical(pk_effort_tally(x, by = "week")$days, 3)
})

test_that("a unit that began and ended at one instant is counted, and adds no days", {
  passes <- rec(replicate = c("1", "2", "3"), start = utc("2024-06-03 00:00:00"), end = utc("2024-06-03 00:00:00"),
                effort = c(310, 295, 280), effort_unit = "s")
  out <- pk_effort_tally(passes, by = "day")
  expect_identical(out$period, as.Date("2024-06-03"))
  expect_identical(out$units, 3L)
  expect_identical(out$days, 0)
  # its effort is where the source put it
  expect_identical(sum(pk_effort_tally(passes)$effort), 885)
  # dated just before midnight, it is on that date and not the next
  late <- rec(start = utc("2024-06-03 23:59:59"), end = utc("2024-06-03 23:59:59"))
  expect_identical(pk_effort_tally(late, by = "day")$period, as.Date("2024-06-03"))
})

test_that("a period with no unit out has no row, and sites and surveys are kept apart", {
  x <- rbind(
    out_from("2024-06-03 00:00:00", "2024-06-04 00:00:00", visit = "v1"),
    out_from("2024-06-20 00:00:00", "2024-06-21 00:00:00", visit = "v2"),
    out_from("2024-06-03 00:00:00", "2024-06-04 00:00:00", site = "b"),
    out_from("2024-06-03 00:00:00", "2024-06-04 00:00:00", survey = "t")
  )
  out <- pk_effort_tally(x, by = "day")
  expect_identical(out$survey, c("s", "s", "s", "t"))
  expect_identical(out$site, c("a", "a", "b", "a"))
  expect_identical(out$period, as.Date(c("2024-06-03", "2024-06-20", "2024-06-03", "2024-06-03")))
  expect_identical(out$days, c(1, 1, 1, 1))
})

test_that("the days tallied are the time the units were out, whatever the split", {
  set.seed(8)
  n <- 40
  begin <- utc("2024-03-01 00:00:00") + round(stats::runif(n, 0, 200 * 86400))
  x <- rec(site = sample(c("a", "b", "c"), n, replace = TRUE), visit = paste0("v", seq_len(n)), start = begin,
           end = begin + round(stats::runif(n, 0, 30 * 86400)))
  x <- x[sample.int(n), ]
  total <- tapply(as.numeric(x$end) - as.numeric(x$start), x$site, sum) / 86400
  # whatever order the table is in, units come back by site, then by when they began
  by_visit <- pk_effort_tally(x)
  expect_identical(by_visit$visit, x$visit[order(x$site, as.numeric(x$start), x$visit, method = "radix")])
  for (by in c("day", "week")) {
    out <- pk_effort_tally(x, by = by)
    expect_identical(order(out$site, as.numeric(out$period), method = "radix"), seq_len(nrow(out)), label = by)
    expect_equal(c(tapply(out$days, out$site, sum)), c(total), tolerance = 1e-9, label = by)
    expect_true(all(out$days >= 0 & out$days <= out$units * if (by == "day") 1 else 7), label = by)
    expect_identical(anyDuplicated(out[c("survey", "site", "period")]), 0L, label = by)
  }
  expect_true(all(as.POSIXlt(pk_effort_tally(x, by = "week")$period)$wday == 1L))
})

test_that("a table with no rows gives a tally with none", {
  none <- rec()[0, ]
  expect_identical(nrow(pk_effort_tally(none)), 0L)
  for (by in c("day", "week")) {
    out <- pk_effort_tally(none, by = by)
    expect_identical(names(out), c("survey", "site", "period", "units", "days"))
    expect_identical(nrow(out), 0L)
    expect_s3_class(out$period, "Date")
  }
})

test_that("effort by day needs dates, and says how many units have none", {
  x <- rbind(rec(), rec(site = "b", start = utc(NA_character_), end = utc(NA_character_)))
  expect_error(pk_effort_tally(x, by = "day"), "1 of 2 survey units have none", fixed = TRUE)
  expect_error(pk_effort_tally(x, by = "week"), "Effort by week is counted from `start` and `end`", fixed = TRUE)
  expect_identical(nrow(pk_effort_tally(x)), 2L)
})

test_that("the table is checked first, and `by` is one of the three", {
  expect_error(pk_effort_tally(rec(site = NA_character_)), "is not a detection-record table")
  expect_error(pk_effort_tally(rec(), by = "month"), "by")
  expect_error(pk_effort_tally(rec(), by = c("day", "week")), "by")
})

test_that("text of unknown encoding, as read.csv() gives it, is tallied as given, in any locale", {
  survey <- unmarked("\u00c9t\u00e9")
  # the survey beyond ASCII comes first, where a radix sort checks it
  x <- rbind(
    out_from("2024-06-03 00:00:00", "2024-06-04 00:00:00", survey = survey),
    out_from("2024-06-03 00:00:00", "2024-06-04 00:00:00", survey = "zz"),
    out_from("2024-06-03 00:00:00", "2024-06-04 00:00:00", survey = "s")
  )
  check <- function() {
    for (by in c("visit", "day", "week")) {
      got <- pk_effort_tally(x, by = by)
      expect_identical(bytes_of(got$survey), bytes_of(c("s", "zz", survey)))
      expect_identical(got$days, rep(1, 3))
    }
  }
  in_both_locales(check)
})

test_that("one name spelled in Latin-1 and in UTF-8 is one site, whichever it is spelled first", {
  latin1 <- "Rivi\xe8re"
  Encoding(latin1) <- "latin1"
  utf8 <- "Rivi\u00e8re"
  start <- utc(c("2024-06-05 00:00:00", "2024-06-07 00:00:00", "2024-06-03 00:00:00"))
  x <- rec(site = c(latin1, utf8, latin1), visit = c("v2", "v3", "v1"), start = start, end = start + 86400,
           effort = 1)
  in_both_locales(function() expect_identical(pk_effort_tally(x)$visit, c("v1", "v2", "v3")))
})

test_that("one site spelled in Latin-1 and in UTF-8 is one site on each day and week, in a C locale", {
  # two units of one place, out on the same ten days, each spelled its own way
  x <- rbind(rec(site = river_latin1(), visit = "v1"), rec(site = river_utf8(), visit = "v2"))
  check <- function() {
    by_day <- pk_effort_tally(x, by = "day")
    expect_identical(nrow(by_day), 10L)
    expect_identical(by_day$units, rep(2L, 10))
    expect_identical(by_day$days, rep(2, 10))
    by_week <- pk_effort_tally(x, by = "week")
    expect_identical(nrow(by_week), 2L)
    expect_identical(by_week$units, c(2L, 2L))
    expect_identical(sum(by_week$days), 20)
  }
  in_both_locales(check)
})

test_that("a table moved to UTC with its offset gives the days and weeks the cameras' clock gives", {
  x <- example_clocks()
  for (by in c("day", "week")) {
    expect_identical(pk_effort_tally(x$utc, by = by), pk_effort_tally(x$camera, by = by))
  }
  # by visit nothing is cut into days, and the times are the table's own
  visits <- pk_effort_tally(x$utc)
  expect_identical(visits$start, pk_effort_tally(x$camera)$start + 6 * 3600)
  # with no column the days are UTC days
  bare <- pk_effort_tally(x$utc[setdiff(names(x$utc), "utc_offset")], by = "day")
  expect_gt(nrow(bare), nrow(pk_effort_tally(x$utc, by = "day")))
})

test_that("each camera's days are its own clock's, on one calendar of dates", {
  own <- function(site) camera(site, "2024-06-03 16:00:00", "2024-06-04 06:00:00")
  x <- rbind(on_clock(own("west"), -6), on_clock(own("east"), 10))
  out <- pk_effort_tally(x, by = "day")
  expect_identical(out$site, c("east", "east", "west", "west"))
  expect_identical(out$period, as.Date(rep(c("2024-06-03", "2024-06-04"), 2)))
  expect_equal(out$days, rep(c(8, 6) / 24, 2), tolerance = 1e-12)
  # a missing offset is the clock as written
  x <- own("a")
  want <- pk_effort_tally(x, by = "day")
  x$utc_offset <- NA
  expect_identical(pk_effort_tally(x, by = "day"), want)
})

test_that("effort by day refuses an offset it cannot read", {
  x <- camera("a", "2024-06-03 00:00:00", "2024-06-05 00:00:00", c("2024-06-03 05:00:00", "2024-06-04 05:00:00"))
  for (bad in bad_offsets) {
    x$utc_offset <- bad$offset
    expect_error(pk_effort_tally(x, by = "day"), bad$says, fixed = TRUE)
  }
  x$utc_offset <- -6
  expect_identical(nrow(pk_effort_tally(x[0, ], by = "week")), 0L)
})
