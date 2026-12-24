test_that("a sound table comes back typed, its columns first and in order", {
  x <- rbind(
    rec(),
    rec(site = "b", time = utc("2024-06-04 05:00:00"), taxon = "deer", detected = 1, count = 2)
  )
  x$camera <- c("c1", "c2")
  x <- x[rev(names(x))]
  rownames(x) <- c("second", "first")
  out <- pk_records_check(x)
  expect_identical(rownames(out), c("1", "2"))
  expect_identical(names(out), c(peek:::records_columns$name, "camera"))
  expect_type(out$detected, "integer")
  expect_identical(out$detected, c(0L, 1L))
  expect_identical(out$camera, c("c1", "c2"))
  expect_s3_class(out, "data.frame", exact = TRUE)
})

test_that("a table with no rows is a table", {
  none <- rec(detected = 0)[0, ]
  out <- pk_records_check(none[rev(names(none))])
  expect_identical(nrow(out), 0L)
  expect_identical(names(out), peek:::records_columns$name)
  expect_type(out$detected, "integer")
})

test_that("a tibble-like data frame comes back a plain data frame", {
  x <- rec()
  class(x) <- c("tbl_df", "tbl", "data.frame")
  expect_s3_class(pk_records_check(x), "data.frame", exact = TRUE)
})

test_that("what is not a data frame, or lacks a column, is refused by name", {
  expect_error(pk_records_check(list(site = "a")), "must be a data frame")
  x <- rec()
  x$taxon <- NULL
  x$count <- NULL
  expect_error(pk_records_check(x), "It lacks `taxon`, `count`.", fixed = TRUE)
  # a missing column and a column of the wrong type are reported together
  x$effort <- "10"
  e <- tryCatch(pk_records_check(x), error = conditionMessage)
  expect_match(e, "It lacks `taxon`, `count`.", fixed = TRUE)
  expect_match(e, "`effort` must be a number", fixed = TRUE)
})

test_that("a column of the wrong type is refused, and every one is named", {
  x <- rec()
  x$site <- factor(x$site)
  x$effort <- "10"
  x$start <- as.POSIXct("2024-06-03 00:00:00", tz = "America/Vancouver")
  e <- tryCatch(pk_records_check(x), error = conditionMessage)
  expect_match(e, "`site` must be text", fixed = TRUE)
  expect_match(e, "`effort` must be a number", fixed = TRUE)
  expect_match(e, "`start` must be a time (`POSIXct`, time zone UTC)", fixed = TRUE)
  expect_no_match(e, "`visit`", fixed = TRUE)

  x <- rec()
  x$time <- as.Date(NA)
  expect_error(pk_records_check(x), "`time` must be a time", fixed = TRUE)
  x <- rec()
  x$detected <- "0"
  expect_error(pk_records_check(x), "`detected` must be 0, 1 or `NA`", fixed = TRUE)
  x <- rec()
  x$detected <- NA
  expect_identical(pk_records_check(x)$detected, NA_integer_)
})

# One defect at a time: each is refused, with its own sentence.
seen <- utc("2024-06-04 05:00:00")
defects <- list(
  list("no site", rec(site = NA_character_), "1 row with no `site`."),
  list("no survey", rec(survey = NA_character_), "1 row with no `survey`."),
  list("no visit", rec(visit = NA_character_), "1 row with no `visit`."),
  list("detected 2", rec(taxon = "deer", detected = 2), "where `detected` is not 0, 1 or `NA`."),
  list("start without end", rec(end = utc(NA_character_)), "with a `start` and no `end`"),
  list("end without start", rec(start = utc(NA_character_)), "with a `start` and no `end`"),
  list("end before start", rec(end = utc("2024-06-01 00:00:00")), "where `end` is before `start`."),
  list("an end that never comes", rec(end = as.POSIXct(Inf, origin = "1970-01-01", tz = "UTC")),
       "1 row with an infinite `start`, `end`, `time`, `effort` or `count`."),
  list("a start before time began", rec(start = as.POSIXct(-Inf, origin = "1970-01-01", tz = "UTC")),
       "1 row with an infinite `start`, `end`, `time`, `effort` or `count`."),
  list("a detection at no time, in a unit with no dates",
       rec(start = utc(NA_character_), end = utc(NA_character_), taxon = "deer", detected = 1,
           time = as.POSIXct(Inf, origin = "1970-01-01", tz = "UTC")),
       "1 row with an infinite `start`, `end`, `time`, `effort` or `count`."),
  list("endless effort", rec(effort = Inf), "with an infinite `start`, `end`, `time`, `effort` or `count`."),
  list("an endless count", rec(taxon = "deer", detected = 1, count = Inf),
       "with an infinite `start`, `end`, `time`, `effort` or `count`."),
  list("a time on a row not detected", rec(time = seen, taxon = "deer", detected = 0),
       "with a `time` where `detected` is not 1."),
  list("a time on a row of unknown", rec(time = seen, taxon = "deer", detected = NA),
       "with a `time` where `detected` is not 1."),
  list("a time after the unit ended", rec(time = utc("2024-06-13 00:00:01"), taxon = "deer", detected = 1),
       "with a `time` outside the unit's `start` and `end`."),
  list("a time before the unit began", rec(time = utc("2024-06-02 23:59:59"), taxon = "deer", detected = 1),
       "with a `time` outside the unit's `start` and `end`."),
  list("negative effort", rec(effort = -1), "where `effort` is negative."),
  list("effort with no unit", rec(effort_unit = NA_character_), "with an `effort` and no `effort_unit`"),
  list("a unit with no effort", rec(effort = NA_real_), "with an `effort` and no `effort_unit`"),
  list("negative count", rec(taxon = "deer", detected = 1, count = -1), "where `count` is negative."),
  list("a count where not detected", rec(taxon = "deer", detected = 0, count = 3),
       "with a `count` above zero where `detected` is 0."),
  list("detected with no taxon", rec(detected = 1), "with `detected` 1 and no `taxon`."),
  list("rows of a unit disagree on start",
       rbind(rec(taxon = "deer", detected = 1),
             rec(taxon = "bear", detected = 1, start = utc("2024-06-04 00:00:00"))),
       paste("1 survey unit with rows that disagree on `start`, `end`, `effort` or `effort_unit`,",
             "for example s / a / v1 / NA.")),
  list("rows of a unit disagree on end",
       rbind(rec(taxon = "deer", detected = 1), rec(taxon = "bear", detected = 1, end = utc("2024-06-14 00:00:00"))),
       "with rows that disagree on"),
  list("rows of a unit disagree on effort",
       rbind(rec(taxon = "deer", detected = 1), rec(taxon = "bear", detected = 1, effort = 9)),
       "with rows that disagree on"),
  list("rows of a unit disagree on effort by less than a number prints",
       rbind(rec(taxon = "deer", detected = 1, effort = 0.3), rec(taxon = "bear", detected = 1, effort = 0.1 + 0.2)),
       "with rows that disagree on"),
  list("rows of a unit disagree on the effort's unit",
       rbind(rec(taxon = "deer", detected = 1), rec(taxon = "bear", detected = 1, effort_unit = "hour")),
       "with rows that disagree on"),
  list("one row of a unit lacks its start",
       rbind(rec(taxon = "deer", detected = 1),
             rec(taxon = "bear", detected = 1, start = utc(NA_character_), end = utc(NA_character_))),
       "with rows that disagree on"),
  list("two no-taxon rows", rbind(rec(), rec(detected = NA)), "1 survey unit with more than one no-taxon row"),
  list("a taxon twice at one time",
       rbind(rec(time = seen, taxon = "deer", detected = 1), rec(time = seen, taxon = "deer", detected = 1)),
       "1 survey unit that repeat a taxon at one `time`"),
  list("a taxon twice with no time",
       rbind(rec(taxon = "deer", detected = 0), rec(taxon = "deer", detected = NA)),
       "that repeat a taxon at one `time`"),
  list("a taxon detected and not",
       rbind(rec(time = seen, taxon = "deer", detected = 1), rec(taxon = "deer", detected = 0)),
       "1 survey unit that say a taxon was both detected and not, for example s / a / v1 / NA."),
  list("a replicate on some rows of a visit",
       rbind(rec(replicate = "1"), rec()),
       "1 visit with a `replicate` on some rows and not others, for example s / a / v1.")
)

test_that("each defect alone is refused with its own sentence", {
  for (d in defects) {
    e <- tryCatch(pk_records_check(d[[2]]), error = conditionMessage)
    expect_true(is.character(e), label = paste0("refused: ", d[[1]]))
    expect_match(e, d[[3]], fixed = TRUE, label = d[[1]])
    expect_match(e, "is not a detection-record table", fixed = TRUE, label = d[[1]])
    # and nothing else is reported with it
    expect_identical(lengths(regmatches(e, gregexpr("\n* ", e, fixed = TRUE))), 1L, label = d[[1]])
  }
})

test_that("every problem is listed in one error", {
  x <- rbind(
    rec(site = NA_character_),
    rec(site = "b", end = utc("2024-06-01 00:00:00")),
    rec(site = "c", effort = -1),
    rec(site = "d", detected = 1)
  )
  e <- tryCatch(pk_records_check(x), error = conditionMessage)
  for (part in c("1 row with no `site`.", "where `end` is before `start`.", "where `effort` is negative.",
                 "with `detected` 1 and no `taxon`.")) {
    expect_match(e, part, fixed = TRUE)
  }
  expect_identical(lengths(regmatches(e, gregexpr("\n* ", e, fixed = TRUE))), 4L)
})

test_that("what the table allows is not refused", {
  # a detection on the instant its unit began, and on the instant it ended
  edge <- rbind(
    rec(time = utc("2024-06-03 00:00:00"), taxon = "deer", detected = 1),
    rec(time = utc("2024-06-13 00:00:00"), taxon = "deer", detected = 1)
  )
  expect_identical(nrow(pk_records_check(edge)), 2L)
  # one taxon detected at two times, beside a taxon the unit could not assess and a no-taxon row
  mixed <- rbind(
    rec(time = seen, taxon = "deer", detected = 1),
    rec(time = seen + 60, taxon = "deer", detected = 1),
    rec(taxon = "bear", detected = NA),
    rec(detected = NA)
  )
  expect_identical(nrow(pk_records_check(mixed)), 4L)
  # a unit with no dates and no effort (a PCR replicate from a sheet that holds neither)
  bare <- rec(replicate = c("1", "2"), start = utc(NA_character_), end = utc(NA_character_),
              effort = NA_real_, effort_unit = NA_character_, taxon = "goby", detected = c(1, 0))
  expect_identical(pk_records_check(bare)$detected, c(1L, 0L))
  # a unit that began and ended at one instant (a pass dated, not timed)
  expect_identical(nrow(pk_records_check(rec(end = utc("2024-06-03 00:00:00"), effort = 300, effort_unit = "s"))), 1L)
  # two units at one site that share a handover instant
  swap <- rbind(rec(), rec(visit = "v2", start = utc("2024-06-13 00:00:00"), end = utc("2024-06-20 00:00:00")))
  expect_identical(nrow(pk_records_check(swap)), 2L)
})

test_that("the columns in research/records.md are the ones the check reads", {
  path <- testthat::test_path("..", "..", "research", "records.md")
  skip_if_not(file.exists(path), "not run from a source tree")
  lines <- readLines(path)
  from <- which(lines == "## The columns")
  to <- which(lines == "## How each source fills them")
  expect_length(from, 1)
  expect_length(to, 1)
  rows <- grep("^\\| `", lines[from:to], value = TRUE)
  cells <- lapply(strsplit(rows, "|", fixed = TRUE), function(r) trimws(r[-1]))
  cols <- peek:::records_columns
  expect_identical(vapply(cells, function(r) gsub("`", "", r[1]), ""), cols$name)
  shown <- c(text = "text", time = "time", number = "number", detected = "0, 1 or `NA`")
  expect_identical(vapply(cells, `[`, "", 2), unname(shown[cols$type]))
  expect_identical(vapply(cells, `[`, "", 3), ifelse(cols$na_ok, "yes", "no"))
  expect_identical(vapply(cells, `[`, "", 4), cols$meaning)
})

test_that("one unit spelled in Latin-1 and in UTF-8 is one unit, and a message names it by its characters", {
  river <- river_latin1()
  utf8 <- river_utf8()
  at <- utc("2024-06-04 10:00:00")
  # the first row's own text, in UTF-8: the bytes of the characters, not the escape a paste writes
  named <- "for example s / Rivi\u00e8re / v1 / NA."
  refused <- function(x) {
    e <- tryCatch(pk_records_check(x), error = identity)
    if (inherits(e, "error")) conditionMessage(e) else NA_character_
  }
  says <- function(x, what) grepl(what, refused(x), fixed = TRUE, useBytes = TRUE)
  check <- function() {
    # one unit's rows, the second in the other spelling
    again <- rbind(rec(site = river, time = at, taxon = "deer", detected = 1L),
                   rec(site = utf8, time = at, taxon = "deer", detected = 1L))
    expect_true(says(again, paste0("1 survey unit that repeat a taxon at one `time`, ", named)))
    differ <- rbind(rec(site = river, effort = 10), rec(site = utf8, effort = 20))
    expect_true(says(differ, paste0("disagree on `start`, `end`, `effort` or `effort_unit`, ", named)))
    both <- rbind(rec(site = river, taxon = "deer", detected = 1L), rec(site = utf8, taxon = "deer", detected = 0L))
    expect_true(says(both, paste0("that say a taxon was both detected and not, ", named)))
    # a taxon spelled two ways in one unit is one taxon
    taxa <- rbind(rec(taxon = river, detected = 1L), rec(taxon = utf8, detected = 0L))
    expect_true(says(taxa, "that say a taxon was both detected and not, for example s / a / v1 / NA."))
    twice <- rbind(rec(site = river), rec(site = utf8))
    expect_true(says(twice, paste0("with more than one no-taxon row, ", named)))
    # a visit with a replicate on some rows only
    mixed <- rbind(rec(site = river, replicate = "1"), rec(site = utf8))
    expect_true(says(mixed, "with a `replicate` on some rows and not others, for example s / Rivi\u00e8re / v1."))
    # and a table of one unit each way is still sound
    expect_s3_class(pk_records_check(rbind(rec(site = river, visit = "v1"), rec(site = utf8, visit = "v2"))),
                    "data.frame")
  }
  in_both_locales(check)
})
