# The year every unit here is out for, so a detection on any day of 2024 lies inside its unit.
year_start <- utc("2024-01-01 00:00:00")
year_end <- utc("2025-01-01 00:00:00")

# Rows of the table, each its own unit out for all of 2024 (so no two rows of a taxon meet in
# one unit), at site "a" unless said.
row_out <- local({
  made <- 0L
  function(...) {
    r <- rec(start = year_start, end = year_end, effort = 366, ...)
    r$visit <- paste0("u", made + seq_len(nrow(r)))
    made <<- made + nrow(r)
    r
  }
})

# Detections of `taxon` at these instants (text in UTC), one row and one unit each, at `site`.
timed <- function(when, taxon = "deer", site = "a", ...) {
  when <- as.POSIXct(when, tz = "UTC", format = "%Y-%m-%d %H:%M:%S")
  row_out(site = site, time = when, taxon = taxon, detected = 1L, ...)
}

# A sites table: one row per site, at these positions.
at <- function(site = "a", latitude = 49, longitude = -123) {
  data.frame(site = site, latitude = latitude, longitude = longitude, stringsAsFactors = FALSE)
}

# An hour of the clock as radians.
hours <- function(h) h / 24 * 2 * pi

# The circular distance between two times of day, in hours.
apart <- function(a, b) {
  d <- abs(a - b) %% (2 * pi)
  pmin(d, 2 * pi - d) / (2 * pi) * 24
}

test_that("mean solar time is the UTC instant moved by longitude, worked by hand", {
  # given out of time order, so the order of the result is the instants', not the rows'
  x <- rbind(
    # 23:00 UTC at 30 degrees east is 01:00 the next day: it wraps
    timed("2024-06-04 23:00:00", site = "east"),
    # 20:00 UTC at 120 degrees west is 12:00
    timed("2024-06-04 20:00:00", site = "west")
  )
  s <- at(c("west", "east"), latitude = c(50, 50), longitude = c(-120, 30))
  got <- pk_history_times(x, s, time = "mean_solar")
  expect_named(got, "deer")
  # in the order of the instants: west's 20:00 UTC before east's 23:00
  expect_equal(got$deer, c(hours(12), hours(1)))
  expect_true(all(got$deer >= 0 & got$deer < 2 * pi))
})

test_that("a time just before midnight stays below 2 pi, and the date line joins up", {
  x <- rbind(timed("2024-06-04 23:59:59", site = "g"), timed("2024-06-04 12:00:00", site = "w", taxon = "bear"),
             timed("2024-06-04 12:00:00", site = "e", taxon = "elk"))
  s <- at(c("g", "w", "e"), latitude = 10, longitude = c(0, -179.9, 179.9))
  got <- pk_history_times(x, s, time = "mean_solar")
  expect_true(all(unlist(got) >= 0 & unlist(got) < 2 * pi))
  expect_equal(got$deer, hours(24 - 1 / 3600))
  # 179.9 west and 179.9 east are 0.2 degrees apart: 48 seconds, either side of midnight
  expect_lt(got$bear, hours(1))
  expect_gt(got$elk, hours(23))
  expect_equal(apart(got$elk, got$bear), 48 / 3600, tolerance = 1e-9)
})

test_that("sunrise and sunset are NOAA's, held to suntools' to 3 seconds", {
  # suntools 1.1.0's sunriset(), measured 2026-12-01, written in mean solar minutes
  ref <- data.frame(
    date = c("2024-03-20", "2024-06-21", "2024-12-21", "2024-09-01"),
    latitude = c(49, -33.9, 60, -10), longitude = c(-123, 151.2, 10, -70),
    sunrise = c(361.337, 424.978, 542.207, 362.151), sunset = c(1093.960, 1018.691, 894.410, 1077.579)
  )
  got <- peek:::sun_times(as.Date(ref$date), ref$latitude, ref$longitude)
  # 0.003 minutes apart at most, measured 2026-12-01; the sun taken at noon alone, not again at
  # each event, puts the equinox's sunrise at 49 degrees 0.52 minutes off
  expect_lt(max(abs(got$sunrise - ref$sunrise)), 0.05)
  expect_lt(max(abs(got$sunset - ref$sunset)), 0.05)
  # the southern winter's short day, the northern winter's shorter one
  expect_lt(got$sunset[3] - got$sunrise[3], got$sunset[2] - got$sunrise[2])
})

test_that("a day with no sunrise or no sunset has none, and one just inside has both", {
  got <- peek:::sun_times(as.Date(c("2024-06-21", "2024-12-21", "2024-12-21", "2024-06-21", "2024-06-21")),
                          c(75, 75, -75, -75, 65), 0)
  expect_true(all(is.na(got$sunrise[1:4])))
  expect_true(all(is.na(got$sunset[1:4])))
  expect_identical(got$day, c("polar day", "polar night", "polar day", "polar night", ""))
  expect_false(anyNA(unlist(got[5, c("sunrise", "sunset")])))
})

test_that("anchored times map each day's sunrise and sunset onto their means", {
  # a detection at each day's sunrise and one at its sunset, on days months apart
  s <- at(latitude = 49, longitude = -123)
  days <- as.Date(c("2024-03-01", "2024-06-21", "2024-09-30", "2024-12-21"))
  sun <- peek:::sun_times(days, 49, -123)
  # back from mean solar minutes to UTC instants
  inst <- function(d, m) as.POSIXct(as.numeric(as.POSIXct(d)) + m * 60 + 123 * 240, origin = "1970-01-01", tz = "UTC")
  x <- rbind(
    row_out(time = inst(days, sun$sunrise), taxon = "deer", detected = 1L),
    row_out(time = inst(days, sun$sunset), taxon = "bear", detected = 1L)
  )
  got <- pk_history_times(x, s)
  cmean <- function(a) atan2(mean(sin(a)), mean(cos(a))) %% (2 * pi)
  rise <- cmean(sun$sunrise / 1440 * 2 * pi)
  set <- cmean(sun$sunset / 1440 * 2 * pi)
  expect_equal(got$deer, rep(rise, 4), tolerance = 1e-9)
  expect_equal(got$bear, rep(set, 4), tolerance = 1e-9)
  # halfway through a day is halfway through the mean day
  x2 <- rbind(x, row_out(time = inst(days[2], mean(c(sun$sunrise[2], sun$sunset[2]))), taxon = "elk", detected = 1L))
  # every detection's day sets the means: each day twice (deer and bear), the elk's once more
  rise2 <- cmean(c(sun$sunrise, sun$sunrise, sun$sunrise[2]) / 1440 * 2 * pi)
  set2 <- cmean(c(sun$sunset, sun$sunset, sun$sunset[2]) / 1440 * 2 * pi)
  expect_equal(pk_history_times(x2, s, taxon = "elk")$elk, (rise2 + set2) / 2, tolerance = 1e-9)
})

test_that("choosing a taxon changes none of its times: the means are the survey's", {
  set.seed(5)
  when <- utc("2024-03-01 00:00:00") + sort(runif(40, 0, 300 * 86400))
  x <- row_out(
    site = rep(c("a", "b"), 20), time = when, taxon = rep(c("deer", "bear", "elk", "elk"), 10), detected = 1L
  )
  s <- at(c("a", "b"), latitude = c(49, 55), longitude = c(-123, -127))
  all <- pk_history_times(x, s)
  expect_named(all, c("bear", "deer", "elk"))
  expect_identical(pk_history_times(x, s, taxon = "deer")$deer, all$deer)
  expect_identical(pk_history_times(x, s, taxon = c("elk", "bear")), all[c("elk", "bear")])
})

test_that("a detection's day is its site's mean-solar date, not the UTC date", {
  # 03:00 UTC on 5 June at 120 west is 19:00 on 4 June there
  x <- rbind(timed("2024-06-05 03:00:00"), timed("2024-01-15 18:00:00", taxon = "bear"))
  s <- at(latitude = 60, longitude = -120)
  got <- pk_history_times(x, s, taxon = "deer")$deer
  anchored <- function(day) {
    sun <- peek:::sun_times(as.Date(c(day, "2024-01-15")), 60, -120)
    dat <- hours(c(19, 10))
    peek:::anchor_average(dat, cbind(sun$sunrise, sun$sunset) / 1440 * 2 * pi)[1]
  }
  expect_equal(got, anchored("2024-06-04"), tolerance = 1e-12)
  expect_false(isTRUE(all.equal(got, anchored("2024-06-05"), tolerance = 1e-12)))
})

test_that("the times do not depend on the session's time zone", {
  set.seed(6)
  x <- row_out(time = utc("2024-03-05 00:00:00") + sort(runif(30, 0, 30 * 86400)), taxon = "deer", detected = 1L)
  s <- at()
  ref <- pk_history_times(x, s)
  old <- Sys.getenv("TZ", unset = NA)
  on.exit(if (is.na(old)) Sys.unsetenv("TZ") else Sys.setenv(TZ = old), add = TRUE)
  for (tz in c("America/Vancouver", "Pacific/Auckland", "Asia/Kolkata")) {
    Sys.setenv(TZ = tz)
    expect_identical(pk_history_times(x, s), ref)
  }
})

test_that("detections with no time, or on a day with no sunrise, are left out and counted", {
  x <- rbind(
    timed("2024-06-04 10:00:00", site = "south"),
    row_out(site = "south", taxon = "deer", detected = 1L),
    timed(c("2024-06-21 10:00:00", "2024-12-21 10:00:00"), site = "north"),
    timed("2024-03-20 10:00:00", site = "north")
  )
  s <- at(c("south", "north"), latitude = c(49, 78), longitude = c(-123, 15))
  expect_warning(
    got <- pk_history_times(x, s),
    "3 of 5 detections are left out: 1 with no `time`, 2 on a day with no sunrise or no sunset at their site"
  )
  expect_length(got$deer, 2)
  # mean solar time needs no sunrise
  expect_warning(got <- pk_history_times(x, s, time = "mean_solar"), "1 of 5 detections are left out: 1 with no `time`")
  expect_length(got$deer, 4)
})

test_that("with events, each event gives the time of its earliest detection", {
  x <- rbind(
    timed(c("2024-06-04 10:20:00", "2024-06-04 10:00:00", "2024-06-04 10:10:00")),
    timed("2024-06-04 18:00:00"),
    timed(c("2024-06-04 20:00:00", "2024-06-04 22:00:00"))
  )
  # two detections with no event: each its own
  x$event <- c(1L, 1L, 1L, 2L, NA, NA)
  s <- at()
  got <- pk_history_times(x, s, time = "mean_solar")$deer
  ms <- function(h) hours((h - 123 / 15) %% 24)
  expect_equal(sort(got), sort(ms(c(10, 18, 20, 22))))
  # pk_events_group() numbers them so
  g <- pk_events_group(x[names(x) != "event"], window = 30)
  expect_equal(sort(pk_history_times(g, s, time = "mean_solar")$deer), sort(ms(c(10, 18, 20, 22))))
  # without events, every detection
  expect_length(pk_history_times(x[names(x) != "event"], s, time = "mean_solar")$deer, 6)
})

test_that("an event with no timed detection is left out and counted as one", {
  untimed <- function() row_out(taxon = "deer", detected = 1L)
  x <- rbind(timed("2024-06-04 10:00:00"), untimed(), untimed())
  x$event <- c(1L, 2L, 2L)
  expect_warning(got <- pk_history_times(x, at()), "1 of 2 detections are left out: 1 with no `time`")
  expect_length(got$deer, 1)
})

test_that("rows that are not detections give no time", {
  x <- rbind(
    timed("2024-06-04 10:00:00"),
    row_out(taxon = "deer", detected = 0L),
    row_out(taxon = "deer", detected = NA),
    rec()
  )
  # and are not counted as left out
  expect_no_warning(got <- pk_history_times(x, at()))
  expect_length(got$deer, 1)
})

test_that("taxa are chosen by name, and a name the table never gives warns", {
  x <- rbind(timed("2024-06-04 10:00:00"), row_out(taxon = "bear", detected = 0L))
  s <- at()
  expect_named(pk_history_times(x, s), "deer")
  # named, but never detected
  expect_identical(pk_history_times(x, s, taxon = "bear"), list(bear = numeric(0)))
  expect_warning(got <- pk_history_times(x, s, taxon = c("deer", "dear")), "\"dear\"")
  expect_identical(got$dear, numeric(0))
  expect_length(got$deer, 1)
})

test_that("an empty table, or one with no detection, gives an empty list", {
  expect_identical(pk_history_times(rec()[0, ], at()), setNames(list(), character(0)))
  expect_identical(pk_history_times(rec(), at()), setNames(list(), character(0)))
})

test_that("a site with a detection needs one position, and a position must be one", {
  x <- rbind(timed("2024-06-04 10:00:00"), timed("2024-06-04 11:00:00", site = "b", taxon = "bear"))
  # a site with only non-detections needs none
  y <- rbind(timed("2024-06-04 10:00:00"), rec(site = "c"))
  expect_length(pk_history_times(y, at())$deer, 1)
  # b has none, though only bear was seen there: every detection sets the means
  expect_error(pk_history_times(x, at(), taxon = "deer"), "1 site with a detection has no row in `sites`: b")
  expect_error(pk_history_times(x, at(c("a", "b"), latitude = c(49, NA))), "no `latitude`")
  expect_error(pk_history_times(x, at(c("a", "b"), longitude = c(-123, -190))), "longitude")
  expect_error(pk_history_times(x, at(c("a", "b"), latitude = c(91, 49))), "latitude")
  expect_error(pk_history_times(x, at(c("a", "b", "b"), longitude = c(-123, -120, -121))), "2 positions")
  # the same position twice is one
  expect_length(pk_history_times(x, at(c("a", "b", "b"), longitude = c(-123, -120, -120)))$deer, 1)
  expect_error(pk_history_times(x, data.frame(site = "a", lat = 49, lon = -123)), "latitude")
  # a site code a CSV reader took as a number still names its site
  n <- timed("2024-06-04 10:00:00", site = "100000")
  expect_length(pk_history_times(n, at(100000))$deer, 1)
  expect_length(pk_history_times(n, at(100000L))$deer, 1)
})

test_that("text of unknown encoding, as read.csv() gives it, is read as given, in any locale", {
  river <- "Rivi\u00e8re"
  elk <- "\u00e9lan"
  Encoding(river) <- "unknown"
  Encoding(elk) <- "unknown"
  # the text beyond ASCII comes first, where a radix sort checks it
  x <- rbind(timed("2024-06-04 10:00:00", site = river, taxon = elk),
             timed("2024-06-04 11:00:00", site = river, taxon = "deer"))
  x$event <- c(elk, "row1")
  s <- at(river)
  bytes <- function(v) lapply(v, charToRaw)
  check <- function() {
    got <- pk_history_times(x, s)
    expect_length(got, 2)
    # in byte order, and the name as given
    expect_identical(bytes(names(got)), bytes(c("deer", elk)))
    expect_length(pk_history_times(x, s, taxon = elk)[[1]], 1)
    # a site with no row, or no position, is named, not refused for its encoding
    expect_error(pk_history_times(x, at("a")), "no row in `sites`")
    s$latitude <- NA
    expect_error(pk_history_times(x, s), "no `latitude`")
  }
  check()
  old <- Sys.getlocale("LC_CTYPE")
  on.exit(Sys.setlocale("LC_CTYPE", old), add = TRUE)
  Sys.setlocale("LC_CTYPE", "C")
  check()
})

test_that("text ranks hold one name spelled in Latin-1 and in UTF-8 as one, whichever comes first", {
  latin1 <- "\xe0x"
  Encoding(latin1) <- "latin1"
  utf8 <- "\u00e0x"
  other <- "\u0142x"
  check <- function() {
    got <- text_rank(c(latin1, utf8, other))
    expect_identical(got, c(1L, 1L, 2L))
    expect_identical(text_rank(c(other, utf8, latin1)), c(2L, 1L, 1L))
    expect_identical(text_rank(c("b", NA, "a", "b")), c(2L, 3L, 1L, 2L))
  }
  in_both_locales(check)
})

test_that("a detection with no event is its own, whatever the events are called", {
  x <- timed(c("2024-06-04 10:00:00", "2024-06-04 12:00:00", "2024-06-04 14:00:00"))
  x$event <- c(NA, "row1", "zzz")
  expect_length(pk_history_times(x, at(), time = "mean_solar")$deer, 3)
})

test_that("one survey at a time, and the arguments are checked", {
  x <- rbind(timed("2024-06-04 10:00:00"), timed("2024-06-04 10:00:00", survey = "t"))
  expect_error(pk_history_times(x, at()), "2 surveys")
  y <- timed("2024-06-04 10:00:00")
  expect_error(pk_history_times(y, at(), time = "clock"))
  expect_error(pk_history_times(y, at(), taxon = 1))
  expect_error(pk_history_times(y, "a"))
  expect_error(pk_history_times(y[names(y) != "time"], at()))
})

test_that("the anchoring is activity's average anchoring, given the same anchors", {
  skip_if_not_installed("activity")
  set.seed(7)
  dat <- runif(200, 0, 2 * pi)
  rise <- runif(200, hours(4), hours(8))
  set <- runif(200, hours(16), hours(21))
  anchor <- cbind(rise, set)
  expect_equal(peek:::anchor_average(dat, anchor), activity::transtime(dat, anchor, type = "average"),
               tolerance = 1e-12)
})

test_that("our sunrise is activity's coarser one, to within minutes", {
  skip_if_not_installed("activity")
  days <- as.Date("2024-01-01") + seq(0, 360, by = 15)
  for (lat in c(-50, -20, 0, 30, 55)) {
    ours <- peek:::sun_times(days, lat, 0)
    theirs <- activity:::get_suntimes(as.POSIXct(days) + 43200, lat, 0, 0)
    # activity's fixed obliquity and two-term equation of time: under 10 minutes apart on these
    # days and latitudes (9.6 at most, measured 2026-12-01)
    expect_lt(max(abs(ours$sunrise - theirs$sunrise * 60)), 15)
    expect_lt(max(abs(ours$sunset - theirs$sunset * 60)), 15)
  }
})

test_that("one site spelled in Latin-1 and in UTF-8 is one place to an event, in a C locale", {
  # a detection at the site with an event's name is the same event wherever it was spelled
  x <- rbind(timed("2024-06-04 10:00:00", site = river_latin1()), timed("2024-06-04 14:00:00", site = river_utf8()))
  x$event <- c("e1", "e1")
  check <- function() {
    expect_length(pk_history_times(x, at(river_utf8()))$deer, 1)
    x$event <- c("e1", "e2")
    expect_length(pk_history_times(x, at(river_utf8()))$deer, 2)
  }
  in_both_locales(check)
})

test_that("a Latin-1 session reads text of unknown encoding as Latin-1, so a name sorts as its characters", {
  # the same "\u00e0x" three ways: bytes of unknown encoding (a Latin-1 file read by read.csv()), UTF-8 and
  # UTF-8 beyond Latin-1, which is the one that moves the order
  raw_a <- unmarked(rawToChar(as.raw(c(0xe0, 0x78))))
  utf8 <- "\u00e0x"
  other <- "\u0142x"
  check <- function(...) {
    expect_identical(text_order(c(raw_a, utf8, other), ...), c(1L, 2L, 3L))
    expect_identical(text_order(c(other, utf8, raw_a), ...), c(2L, 3L, 1L))
  }
  check(native_latin1 = TRUE)
  # nothing to sort is nothing, in a Latin-1 session too (times_positions() sorts an empty set)
  expect_identical(text_order(character(0), native_latin1 = TRUE), integer(0))
  expect_identical(text_order(c("b", "a"), native_latin1 = TRUE), c(2L, 1L))
  old <- Sys.getlocale("LC_CTYPE")
  on.exit(Sys.setlocale("LC_CTYPE", old), add = TRUE)
  skip_if(identical(Sys.setlocale("LC_CTYPE", "en_US.ISO8859-1"), ""), "no Latin-1 locale here")
  # the session's own flag, through the rank every step reads
  raw_a <- unmarked(rawToChar(as.raw(c(0xe0, 0x78))))
  expect_identical(text_rank(c(raw_a, utf8, other)), c(1L, 1L, 2L))
  expect_identical(text_rank(c(other, utf8, raw_a)), c(2L, 1L, 1L))
})

## The cameras' clock (peek#121) ------------------------------------------------------------

test_that("a timed detection whose clock's offset is not known stops, for either time of day", {
  x <- rbind(timed("2024-06-04 20:00:00"), timed("2024-06-05 21:00:00"))
  x$utc_offset <- NA_real_
  for (tm in c("sun", "mean_solar")) {
    expect_error(pk_history_times(x, at(), time = tm), "Read the source again with its reader's `utc_offset`", info = tm)
  }
  expect_error(pk_history_times(pk_events_group(x), at()), "Read the source again with its reader's `utc_offset`")
  # one missing among offsets given is enough
  x$utc_offset <- c(0, NA)
  expect_error(pk_history_times(x, at()), "1 timed detection")
  # the positions are not read first: a table with no site row still says what it lacks
  expect_error(pk_history_times(x, at("elsewhere")), "Read the source again with its reader's `utc_offset`")
})

test_that("an offset missing only where there is no time, or no detection, stops nothing", {
  x <- rbind(
    timed("2024-06-04 20:00:00"),
    row_out(site = "a", time = utc(NA_character_), taxon = "deer", detected = 1L),
    # a row that is not a detection has no time (pk_records_check())
    row_out(site = "a")
  )
  x$utc_offset <- c(0, NA, NA)
  expect_warning(pk_history_times(x, at(), time = "mean_solar"), "1 of 2")
  # a table with no column is read as UTC, as before
  plain <- suppressWarnings(pk_history_times(x[setdiff(names(x), "utc_offset")], at(), time = "mean_solar"))
  expect_identical(suppressWarnings(pk_history_times(x, at(), time = "mean_solar")), plain)
  expect_equal(plain$deer, hours(20 - 123 / 15))
})

test_that("the example bundle stops without its offset, and with it gives the deer back by the sun", {
  dir <- system.file("extdata", "wi_example", package = "peek")
  x <- pk_records_wi(dir, survey = "example")
  d <- attr(x, "deployments")
  sites <- d[!duplicated(d$site), c("site", "latitude", "longitude")]
  one <- x[which(x$taxon == "Odocoileus virginianus")[1], ]
  expect_identical(format(one$time, "%H:%M:%S"), "00:41:53")
  expect_error(pk_history_times(one, sites, time = "mean_solar"), "Read the source again with its reader's `utc_offset`")

  y <- pk_records_wi(dir, survey = "example", utc_offset = -6)
  first <- y[which(y$taxon == "Odocoileus virginianus")[1], ]
  got <- pk_history_times(first, sites, time = "mean_solar")[[1]]
  # 00:41:53 on a clock six hours behind UTC, at the site's longitude: the clock keeps the
  # time of 90 degrees west, and the site is about 6 degrees east of it, 24 minutes ahead
  lon <- sites$longitude[sites$site == first$site]
  want <- (0 + 41 / 60 + 53 / 3600) + 6 + lon / 15
  expect_equal(got, hours(want))
  expect_lt(abs(want - (0 + 41 / 60 + 53 / 3600) - 24 / 60), 1 / 60)
})

test_that("an empty table, or one with no detection, marked NA, gives an empty list", {
  x <- rec()
  x$utc_offset <- NA_real_
  expect_identical(pk_history_times(x[0, ], at()), setNames(list(), character(0)))
  expect_identical(pk_history_times(x, at()), setNames(list(), character(0)))
})
