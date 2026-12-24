# Cuts at 1 April and 1 October: the season survey's own.
seasons <- c("04-01", "10-01")

# The rows of `got` at the unit whose site is `unit`, in time order.
at_unit <- function(got, unit) {
  got <- got[got$site == unit, , drop = FALSE]
  got[order(as.numeric(got$time), got$taxon, na.last = TRUE, method = "radix"), , drop = FALSE]
}

test_that("`by` names each unit by its site and the column's value, and changes nothing else", {
  x <- rbind(
    camera("P01", "2021-05-01 00:00:00", "2021-06-01 00:00:00", "2021-05-03 10:00:00", visit = "d1"),
    camera("P01", "2022-05-01 00:00:00", "2022-06-01 00:00:00", visit = "d2"),
    camera("P02", "2021-05-01 00:00:00", "2021-06-01 00:00:00", visit = "d3")
  )
  x$event <- c("2021", "2022", "2021")
  # rows out of order, so the result is not in order by chance
  x <- x[c(3, 1, 2), ]
  got <- pk_history_units(x, by = "event")
  expect_identical(got$site, c("P02 / 2021", "P01 / 2021", "P01 / 2022"))
  expect_identical(got$place, c("P02", "P01", "P01"))
  expect_false("period" %in% names(got))
  # every other column as it was
  same <- setdiff(names(got), c("site", "place"))
  expect_identical(got[same], pk_records_check(x)[same])
  expect_identical(pk_records_check(got), got)
})

test_that("`by` reads a number as its digits, and a factor as its labels", {
  x <- rbind(camera("P01", "2021-05-01 00:00:00", "2021-06-01 00:00:00", visit = "d1"),
             camera("P01", "2022-05-01 00:00:00", "2022-06-01 00:00:00", visit = "d2"))
  x$event <- c(2007.01, 1e5)
  expect_identical(pk_history_units(x, by = "event")$site, c("P01 / 2007.01", "P01 / 100000"))
  x$event <- factor(c("b", "a"))
  expect_identical(pk_history_units(x, by = "event")$site, c("P01 / b", "P01 / a"))
})

test_that("`by` refuses an absent column, a missing value, a unit with two values and two units with one name", {
  x <- rbind(camera("P01", "2021-05-01 00:00:00", "2021-06-01 00:00:00", "2021-05-03 10:00:00", visit = "d1"),
             camera("P01", "2022-05-01 00:00:00", "2022-06-01 00:00:00", visit = "d2"))
  expect_error(pk_history_units(x, by = "event"), "no column `event`")
  x$event <- c("2021", NA)
  expect_error(pk_history_units(x, by = "event"), "1 row has no `event`")
  # a number written as text must not turn its missing value into "NA"
  x$event <- c(2021, NA)
  expect_error(pk_history_units(x, by = "event"), "1 row has no `event`")
  x$event <- c(2021L, NA)
  expect_error(pk_history_units(x, by = "event"), "1 row has no `event`")
  x$event <- c(2021, NaN)
  expect_error(pk_history_units(x, by = "event"), "1 row has no `event`")
  # a blank, as a spreadsheet writes "no round", is no value either; white space too
  for (blank in c("", " ", "\u00a0")) {
    x$event <- c("2021", blank)
    expect_error(pk_history_units(x, by = "event"), "1 row has no `event`", label = deparse(blank))
  }
  # the two rows of deployment d1 disagree
  y <- rbind(x[1, ], x)
  y$time[1] <- utc("2021-05-04 10:00:00")
  y$event <- c("2021", "2022", "2022")
  expect_error(pk_history_units(y, by = "event"), "1 survey unit has more than one `event`")
  # site "a / b" in event "c" and site "a" in event "b / c" would both be "a / b / c"
  z <- rbind(camera("a / b", "2021-05-01 00:00:00", "2021-06-01 00:00:00", visit = "d1"),
             camera("a", "2021-05-01 00:00:00", "2021-06-01 00:00:00", visit = "d2"))
  z$event <- c("c", "b / c")
  expect_error(pk_history_units(z, by = "event"), "a / b / c")
  # a list column holds no one value a row
  x$event <- I(list("a", "b"))
  expect_error(pk_history_units(x, by = "event"), "one value a row")
})

test_that("a deployment across one cut becomes two units, named by the day each period began", {
  x <- camera("P01", "2021-03-01 00:00:00", "2021-05-01 00:00:00",
              c("2021-03-10 06:00:00", "2021-04-20 06:00:00"))
  got <- pk_history_units(x, cuts = seasons)
  expect_identical(got$site, c("P01 / 2020-10-01", "P01 / 2021-04-01"))
  expect_identical(got$period, as.Date(c("2020-10-01", "2021-04-01")))
  expect_identical(got$place, c("P01", "P01"))
  expect_identical(got$start, utc(c("2021-03-01 00:00:00", "2021-04-01 00:00:00")))
  expect_identical(got$end, utc(c("2021-04-01 00:00:00", "2021-05-01 00:00:00")))
  expect_identical(got$visit, c("P01-1", "P01-1"))
  expect_identical(pk_records_check(got), got)
})

test_that("a deployment across two cuts becomes three units, and its effort is shared by time", {
  x <- camera("P01", "2021-03-01 00:00:00", "2022-01-01 00:00:00", "2021-12-25 00:00:00")
  x$effort <- 306
  got <- pk_history_units(x, cuts = seasons)
  got <- got[order(got$start), ]
  expect_identical(got$site, c("P01 / 2020-10-01", "P01 / 2021-04-01", "P01 / 2021-10-01"))
  days <- as.numeric(difftime(got$end, got$start, units = "days"))
  expect_equal(days, c(31, 183, 92))
  expect_equal(got$effort, 306 * days / 306)
  expect_equal(sum(got$effort), 306)
  # the first two periods saw nothing, and say so
  expect_identical(got$taxon, c(NA, NA, "deer"))
  expect_identical(got$detected, c(0L, 0L, 1L))
})

test_that("cuts sort, and a deployment that starts on a cut is in the period that cut begins", {
  x <- camera("P01", "2021-10-01 00:00:00", "2021-11-01 00:00:00")
  got <- pk_history_units(x, cuts = rev(seasons))
  expect_identical(got$site, "P01 / 2021-10-01")
  expect_identical(got$start, x$start)
})

test_that("a detection on a cut goes to the later unit, and one on the unit's end stays in its last", {
  x <- camera("P01", "2021-03-01 00:00:00", "2021-10-01 00:00:00",
              c("2021-04-01 00:00:00", "2021-10-01 00:00:00", "2021-03-31 23:59:59"))
  got <- pk_history_units(x, cuts = seasons)
  # the end falls on the next cut, and makes no unit of no length there
  expect_setequal(got$site, c("P01 / 2020-10-01", "P01 / 2021-04-01"))
  early <- at_unit(got, "P01 / 2020-10-01")
  late <- at_unit(got, "P01 / 2021-04-01")
  expect_identical(early$time, utc("2021-03-31 23:59:59"))
  expect_identical(late$time, utc(c("2021-04-01 00:00:00", "2021-10-01 00:00:00")))
})

test_that("an end at 23:59:59 the day before a cut makes no extra unit", {
  x <- camera("P01", "2021-04-01 00:00:00", "2021-09-30 23:59:59", "2021-09-30 23:59:59")
  got <- pk_history_units(x, cuts = seasons)
  expect_identical(got$site, "P01 / 2021-04-01")
})

test_that("a detection with no time is kept in a unit the cuts do not reach, and refused in one they do", {
  untimed <- function(start, end) {
    rbind(camera("P01", start, end, "2021-05-02 00:00:00"),
          rec(site = "P01", visit = "P01-1", start = utc(start), end = utc(end), taxon = "elk", detected = 1L))
  }
  got <- pk_history_units(untimed("2021-05-01 00:00:00", "2021-06-01 00:00:00"), cuts = seasons)
  expect_identical(got$site, rep("P01 / 2021-04-01", 2))
  expect_error(
    pk_history_units(untimed("2021-03-01 00:00:00", "2021-06-01 00:00:00"), cuts = seasons),
    "1 detection has no `time`, in a survey unit the cuts divide"
  )
})

test_that("a row that is not a detection reaches every unit a deployment is cut into", {
  start <- utc("2021-03-01 00:00:00")
  end <- utc("2021-05-01 00:00:00")
  x <- rbind(
    camera("P01", "2021-03-01 00:00:00", "2021-05-01 00:00:00", "2021-03-05 00:00:00"),
    rec(site = "P01", visit = "P01-1", start = start, end = end, taxon = "lynx", detected = NA_integer_),
    rec(site = "P01", visit = "P01-1", start = start, end = end, taxon = "wolf", detected = 0L),
    rec(site = "P01", visit = "P01-1", start = start, end = end, taxon = NA_character_, detected = NA_integer_)
  )
  got <- pk_history_units(x, cuts = seasons)
  late <- at_unit(got, "P01 / 2021-04-01")
  expect_identical(late$taxon, c("lynx", "wolf", NA))
  expect_identical(late$detected, c(NA, 0L, NA))
  # the no-taxon row was the unit's, so no second is added
  early <- at_unit(got, "P01 / 2020-10-01")
  expect_identical(early$taxon, c("deer", "lynx", "wolf", NA))
  # lynx is unknown in both units, and so is deer where it was not seen: the no-taxon row says
  # `NA`
  y <- pk_history_build(got, taxon = "lynx")
  expect_identical(unname(y[, 1]), c(NA_integer_, NA_integer_))
  expect_identical(unname(pk_history_build(got, taxon = "deer")[, 1]), c(1L, NA))
})

test_that("a unit the cuts leave with no row is surveyed, not missing, and keeps what its deployment shared", {
  x <- camera("P01", "2021-03-01 00:00:00", "2021-05-01 00:00:00", c("2021-04-05 00:00:00", "2021-04-06 00:00:00"))
  x$camera_id <- "C7"
  x$image <- c("img1", "img2")
  got <- pk_history_units(x, cuts = seasons)
  early <- at_unit(got, "P01 / 2020-10-01")
  expect_identical(nrow(early), 1L)
  expect_identical(early$taxon, NA_character_)
  expect_identical(early$detected, 0L)
  expect_identical(early$time, utc(NA_character_))
  expect_identical(early$count, NA_real_)
  # a column the deployment's rows agree on is carried; one that is a row's own is not
  expect_identical(early$camera_id, "C7")
  expect_identical(early$image, NA_character_)
  # a made row keeps the type of `count`
  x$count <- c(1L, 2L)
  expect_type(pk_history_units(x, cuts = seasons)$count, "integer")
  y <- pk_history_build(got, taxon = "deer")
  expect_identical(unname(y[, 1]), c(0L, 1L))
})

test_that("two cameras at one place in one period are two visits of one unit", {
  x <- rbind(
    camera("P01", "2021-05-01 00:00:00", "2021-06-01 00:00:00", "2021-05-10 00:00:00", visit = "cam1"),
    camera("P01", "2021-05-03 00:00:00", "2021-11-01 00:00:00", "2021-10-20 00:00:00", visit = "cam2")
  )
  got <- pk_history_units(x, cuts = seasons)
  summer <- at_unit(got, "P01 / 2021-04-01")
  expect_identical(summer$visit, c("cam1", "cam2"))
  expect_identical(at_unit(got, "P01 / 2021-10-01")$visit, "cam2")
  # rows summer and winter, columns the two cameras
  expect_identical(unname(pk_history_build(got, taxon = "deer", visit = "visit")),
                   matrix(c(1L, NA, 0L, 1L), 2, 2))
})

test_that("the units go through the later steps, and a cut changes no day out", {
  x <- rbind(
    camera("P01", "2021-03-01 12:00:00", "2021-10-15 00:00:00",
           c("2021-03-02 00:00:00", "2021-06-01 00:00:00", "2021-10-01 00:00:00")),
    camera("P02", "2021-09-01 00:00:00", "2022-05-01 00:00:00", "2022-04-30 00:00:00")
  )
  got <- pk_history_units(x, cuts = seasons)
  expect_equal(sum(pk_effort_tally(got, by = "day")$days), sum(pk_effort_tally(x, by = "day")$days))
  expect_equal(sum(pk_effort_tally(got)$days), sum(pk_effort_tally(x)$days))
  expect_identical(sort(unique(pk_effort_tally(got)$site)), sort(unique(got$site)))
  y <- pk_history_build(got, taxon = "deer", visit = 7)
  expect_identical(rownames(y), c("P01 / 2020-10-01", "P01 / 2021-04-01", "P01 / 2021-10-01",
                                  "P02 / 2021-04-01", "P02 / 2021-10-01", "P02 / 2022-04-01"))
  # every detection is kept
  expect_identical(sum(got$detected %in% 1L), sum(x$detected %in% 1L))
  expect_identical(sum(y, na.rm = TRUE), 4L)
})

test_that("the cuts are refused unless each is a day of every year, given once", {
  x <- camera("P01", "2021-03-01 00:00:00", "2021-05-01 00:00:00")
  expect_error(pk_history_units(x, cuts = "02-29"), "02-29")
  expect_error(pk_history_units(x, cuts = "04-31"), "04-31")
  expect_error(pk_history_units(x, cuts = "4-1"), "4-1")
  expect_error(pk_history_units(x, cuts = "04-01\n"), "MM-DD")
  expect_error(pk_history_units(x, cuts = c("04-01", "04-01")), "more than once")
  expect_error(pk_history_units(x, cuts = NA_character_))
  expect_error(pk_history_units(x, cuts = character()))
  expect_error(pk_history_units(x, cuts = 401))
})

test_that("cuts refuse a unit with no `start`", {
  x <- pass("1")
  x$start <- utc(NA_character_)
  x$end <- utc(NA_character_)
  expect_error(pk_history_units(x, cuts = seasons), "1 survey unit has no `start`")
})

test_that("exactly one of `by` and `cuts`, and no column it would add", {
  x <- camera("P01", "2021-03-01 00:00:00", "2021-05-01 00:00:00")
  x$event <- "e"
  expect_error(pk_history_units(x), "one of `by` and `cuts`")
  expect_error(pk_history_units(x, by = "event", cuts = seasons), "one of `by` and `cuts`")
  expect_error(pk_history_units(x, by = c("event", "visit")))
  y <- pk_history_units(x, by = "event")
  expect_error(pk_history_units(y, by = "event"), "already has a column `place`")
  x$period <- 1
  expect_error(pk_history_units(x, cuts = seasons), "already has a column `period`")
  expect_error(pk_history_units(data.frame(a = 1), by = "a"), "detection-record table")
})

test_that("an empty table comes back empty, with the columns it would add", {
  x <- camera("P01", "2021-03-01 00:00:00", "2021-05-01 00:00:00")[0, ]
  got <- pk_history_units(x, cuts = seasons)
  expect_identical(nrow(got), 0L)
  expect_identical(names(got), c(records_columns$name, "place", "period"))
  expect_s3_class(got$period, "Date")
  x$event <- character()
  got <- pk_history_units(x, by = "event")
  expect_identical(names(got), c(records_columns$name, "event", "place"))
})

test_that("cuts keep the units of several surveys and sites apart, whatever the order of the rows", {
  x <- rbind(
    camera("P01", "2021-03-01 00:00:00", "2021-05-01 00:00:00", "2021-04-02 00:00:00"),
    camera("P01", "2021-03-01 00:00:00", "2021-05-01 00:00:00", "2021-03-02 00:00:00"),
    camera("P02", "2021-03-01 00:00:00", "2021-05-01 00:00:00")
  )
  x$survey <- c("s", "t", "s")
  got <- pk_history_units(x[3:1, ], cuts = seasons)
  key <- paste(got$survey, got$site, got$taxon)
  expect_setequal(key, c("s P01 / 2020-10-01 NA", "s P01 / 2021-04-01 deer", "t P01 / 2020-10-01 deer",
                         "t P01 / 2021-04-01 NA", "s P02 / 2020-10-01 NA", "s P02 / 2021-04-01 NA"))
  expect_identical(pk_records_check(got), got)
})

test_that("rows spread over the pieces of deployments that begin in different periods each reach their own", {
  # three rows that are not detections, in deployments whose first periods differ, so a piece's
  # number taken from the wrong deployment lands outside its dates
  x <- rbind(
    camera("P01", "2021-03-01 00:00:00", "2021-05-01 00:00:00"),
    camera("P02", "2021-09-01 00:00:00", "2022-05-01 00:00:00"),
    rec(site = "P02", visit = "P02-1", start = utc("2021-09-01 00:00:00"), end = utc("2022-05-01 00:00:00"),
        taxon = "wolf", detected = 0L)
  )
  got <- pk_history_units(x, cuts = seasons)
  expect_identical(pk_records_check(got), got)
  p02 <- c("P02 / 2021-04-01", "P02 / 2021-10-01", "P02 / 2022-04-01")
  want <- table(c("P01 / 2020-10-01", "P01 / 2021-04-01", rep(p02, 2)))
  expect_identical(table(got$site)[names(want)], want)
  expect_identical(nrow(got), 8L)
})

test_that("a deployment no cut divides keeps its effort as it was, one of no length included", {
  x <- rbind(camera("P01", "2021-05-01 00:00:00", "2021-06-01 00:00:00"),
             camera("P02", "2021-04-01 00:00:00", "2021-04-01 00:00:00"),
             camera("P03", "2021-03-01 00:00:00", "2021-05-01 00:00:00"))
  x$effort <- c(31 / 3, 0, 61)
  got <- pk_history_units(x, cuts = seasons)
  expect_identical(got$effort[got$place == "P01"], 31 / 3)
  # no length, on a cut: in the period the cut begins
  expect_identical(got$site[got$place == "P02"], "P02 / 2021-04-01")
  expect_identical(got$effort[got$place == "P02"], 0)
  expect_identical(pk_records_check(got), got)
})

test_that("a made row never takes a detection's event", {
  x <- camera("P01", "2021-03-01 00:00:00", "2021-05-01 00:00:00", "2021-04-05 00:00:00")
  x$camera_id <- "C7"
  x <- pk_events_group(x, window = 60)
  got <- pk_history_units(x, cuts = seasons)
  early <- at_unit(got, "P01 / 2020-10-01")
  expect_identical(early$event, NA_integer_)
  expect_identical(early$camera_id, "C7")
  expect_identical(at_unit(got, "P01 / 2021-04-01")$event, 1L)
})

test_that("one name spelled in Latin-1 and in UTF-8 gives one unit one name, in a C locale", {
  river <- river_latin1()
  utf8 <- river_utf8()
  deployments <- function(site) {
    rbind(camera(site[1], "2021-05-01 00:00:00", "2021-06-01 00:00:00", visit = "d1"),
          camera(site[2], "2021-05-01 00:00:00", "2021-06-01 00:00:00", visit = "d2"))
  }
  check <- function() {
    # a site in both spellings, one round
    x <- deployments(c(river, utf8))
    x$event <- c("2021", "2021")
    expect_identical(hex_of(pk_history_units(x, by = "event")$site), hex_of(rep("Rivi\u00e8re / 2021", 2)))
    # a round named in both spellings, one site
    y <- deployments(c("P01", "P01"))
    y$event <- c(river, utf8)
    expect_identical(hex_of(pk_history_units(y, by = "event")$site), hex_of(rep("P01 / Rivi\u00e8re", 2)))
    # a deployment's pieces across a cut: a place's name is one, whichever spelling the row has
    z <- rbind(camera(river, "2021-03-01 00:00:00", "2021-05-01 00:00:00", "2021-03-10 06:00:00", visit = "d1"),
               camera(utf8, "2021-03-01 00:00:00", "2021-05-01 00:00:00", visit = "d2"))
    got <- pk_history_units(z, cuts = c("04-01", "10-01"))
    expect_setequal(hex_of(unique(got$site)), hex_of(c("Rivi\u00e8re / 2020-10-01", "Rivi\u00e8re / 2021-04-01")))
    expect_identical(length(unique(hex_of(got$site))), 2L)
    # a unit with two values is still refused, and a message names it by its characters
    w <- rbind(camera(river, "2021-05-01 00:00:00", "2021-06-01 00:00:00", "2021-05-03 10:00:00", visit = "d1"),
               camera(utf8, "2021-05-01 00:00:00", "2021-06-01 00:00:00", "2021-05-04 10:00:00", visit = "d1"))
    w$event <- c("2021", "2022")
    msg <- tryCatch({
      pk_history_units(w, by = "event")
      NA_character_
    }, error = conditionMessage)
    expect_true(grepl("1 survey unit has more than one `event`", msg, fixed = TRUE, useBytes = TRUE))
    expect_true(grepl("for example s / Rivi\u00e8re / d1 / NA.", msg, fixed = TRUE, useBytes = TRUE))
  }
  in_both_locales(check)
})

test_that("a site of unknown encoding names its unit as it was read, in any locale", {
  river <- unmarked("Rivi\u00e8re")
  x <- camera(river, "2021-05-01 00:00:00", "2021-06-01 00:00:00", visit = "d1")
  x$event <- "2021"
  check <- function() {
    expect_identical(hex_of(pk_history_units(x, by = "event")$site), paste0(hex_of(river), hex_of(" / 2021")))
  }
  in_both_locales(check)
})

test_that("a table moved to UTC with its offset is cut at the cameras' midnight, its times in UTC", {
  x <- example_clocks()
  got <- pk_history_units(x$utc, cuts = seasons)
  want <- pk_history_units(x$camera, cuts = seasons)
  # the cut divides deployments, or the test would hold nothing
  expect_gt(nrow(unique(want[c("site", "visit")])), length(unique(x$camera$visit)))
  same <- setdiff(names(want), c("start", "end", "time", "utc_offset"))
  expect_identical(got[same], want[same])
  for (col in c("start", "end", "time")) expect_identical(got[[col]], want[[col]] + 6 * 3600)
  expect_true(all(got$utc_offset == -6))
  expect_equal(sum(pk_effort_tally(got)$days), sum(pk_effort_tally(x$utc)$days), tolerance = 1e-12)
  # and the steps after read the units on the same clock
  expect_identical(pk_history_build(got, taxon = "Odocoileus virginianus", visit = 7),
                   pk_history_build(want, taxon = "Odocoileus virginianus", visit = 7))
})

test_that("each deployment is cut at its own cameras' midnight, and a detection goes by its own clock", {
  own <- function(site) {
    camera(site, "2021-03-31 12:00:00", "2021-04-01 12:00:00", c("2021-03-31 23:59:59", "2021-04-01 00:00:00"))
  }
  x <- rbind(on_clock(own("west"), -6), on_clock(own("east"), 10))
  got <- pk_history_units(x, cuts = "04-01")
  expect_identical(got$site, c("west / 2020-04-01", "west / 2021-04-01", "east / 2020-04-01", "east / 2021-04-01"))
  expect_identical(got$period, as.Date(rep(c("2020-04-01", "2021-04-01"), 2)))
  expect_identical(got$end[c(1, 3)], utc(c("2021-04-01 06:00:00", "2021-03-31 14:00:00")))
  expect_identical(got$start[c(2, 4)], got$end[c(1, 3)])
  expect_identical(got$time, x$time)
})

test_that("cuts leave a time they did not make as it was, and an offset in parts of an hour is read", {
  # an hour's thirds are not exact in binary
  x <- on_clock(camera("a", "2021-03-01 07:00:00", "2021-05-01 09:00:00", "2021-04-01 00:00:00"), 9 + 2 / 3)
  got <- pk_history_units(x, cuts = "04-01")
  expect_identical(got$site, c("a / 2020-04-01", "a / 2021-04-01"))
  expect_identical(got$start[1], x$start)
  expect_identical(got$end[2], x$end)
  # the detection on the cut is in the later unit, at its first instant
  expect_identical(got$time[2], got$start[2])
  # a missing offset is the clock as written
  y <- camera("a", "2021-03-01 07:00:00", "2021-05-01 09:00:00", "2021-04-01 00:00:00")
  want <- pk_history_units(y, cuts = "04-01")
  y$utc_offset <- NA
  expect_identical(pk_history_units(y, cuts = "04-01")[names(want)], want)
})

test_that("cuts refuse an offset they cannot read", {
  x <- camera("a", "2021-03-01 00:00:00", "2021-05-01 00:00:00", c("2021-03-03 05:00:00", "2021-04-04 05:00:00"))
  for (bad in bad_offsets) {
    x$utc_offset <- bad$offset
    expect_error(pk_history_units(x, cuts = seasons), bad$says, fixed = TRUE)
  }
})
