# pk_records_weir() on small files written by hand: every rule of the reader has a case whose
# answer is written here, not computed.

# one check's row, by its id
weir_check <- function(x, id) {
  checks <- attr(x, "checks")
  checks[checks$id == id, ]
}

test_that("an hour is a unit, with a row for each code, every column mapped", {
  x <- read_weir(weir_two())
  want <- data.frame(
    visit = rep(c("2020", "2021"), c(6, 9)),
    replicate = rep(c("06-30 00:00", "06-30 23:00", "07-01 00:00", "07-01 04:00", "07-01 23:00"), each = 3),
    taxon = rep(c("Chinook_Count", "Pink_Count", "Burbot_Count"), 5),
    # not counted is not known, never a 0
    detected = c(0L, 1L, NA, 1L, 0L, NA, NA, 1L, 0L, 0L, 0L, 1L, 1L, 0L, 0L),
    count = c(0, 3, NA, 1, 0, NA, NA, 2, 0, 0, 0, 4, 2, 0, 0),
    stringsAsFactors = FALSE
  )
  expect_identical(x[names(want)], want, ignore_attr = "checks")
  # the weir's clock is eight hours behind UTC, so 23:00 is the next day's 07:00 there
  start <- utc(c("2020-06-30 08:00:00", "2020-07-01 07:00:00", "2021-07-01 08:00:00", "2021-07-01 12:00:00",
                 "2021-07-02 07:00:00"))
  expect_identical(x$start, rep(start, each = 3))
  expect_identical(x$end, x$start + 3600)
  expect_identical(x$survey, rep("counts", 15))
  expect_identical(x$site, rep("weir", 15))
  expect_identical(x$effort, rep(1, 15))
  expect_identical(x$effort_unit, rep("hour", 15))
  expect_true(all(is.na(x$time)))
  expect_identical(x$utc_offset, rep(-8, 15))
  expect_identical(names(x), c(peek:::records_columns$name, "utc_offset"))
  expect_identical(pk_records_check(x), x, ignore_attr = "checks")
})

test_that("any species name is read, and a column beyond the four is ignored", {
  d <- weir_two()
  x <- read_weir(d)
  named <- d
  named$species[named$species == "Pink_Count"] <- "pink salmon"
  y <- read_weir(named)
  expect_identical(y$taxon, ifelse(x$taxon == "Pink_Count", "pink salmon", x$taxon))
  expect_identical(y$count, x$count)
  d$Observer <- rep(c("A", "", "B"), 6)
  expect_identical(read_weir(d), x)
})

test_that("each hour label is its hour, the two odd ones too, and the label HH00-HH59 is always read", {
  x <- read_weir(weir_rows("2020-06-30", weir_labels, list(Pink_Count = 0:23)))
  expect_identical(x$count, as.numeric(0:23))
  expect_identical(x$replicate, sprintf("06-30 %02d:00", 0:23))
  expect_identical(x$start, utc("2020-06-30 08:00:00") + 3600 * 0:23)
  plain <- sprintf("%02d00-%02d59", 0:23, 0:23)
  expect_identical(read_weir(weir_rows("2020-06-30", plain, list(Pink_Count = 0:23))), x)
})

test_that("the offset moves the times and not the local days", {
  x <- read_weir(weir_two())
  east <- read_weir(weir_two(), utc_offset = 5.5)
  expect_identical(east$start[1], utc("2020-06-29 18:30:00"))
  expect_identical(east$utc_offset, rep(5.5, 15))
  expect_identical(weir_check(east, "time_utc_offset")$value, "5.5 hours")
  same <- setdiff(names(x), c("start", "end", "utc_offset"))
  expect_identical(east[same], x[same], ignore_attr = "checks")
  # a whole number typed as one is the same offset
  expect_identical(read_weir(weir_two(), utc_offset = -8L), x)
})

test_that("a count that is NA, empty or not in the file is not known where another code was counted", {
  d <- weir_two()
  x <- read_weir(d)
  gap <- is.na(d$Count)
  said <- d
  said$Count <- ifelse(gap, "NA", d$Count)
  expect_identical(read_weir(said), x)
  blank <- d
  blank$Count <- ifelse(gap, "  ", d$Count)
  expect_identical(read_weir(blank), x)
  # with the rows left out only the count of rows and of listed hours can differ: the feed's hour is
  # not listed at all
  absent <- read_weir(d[!gap, ])
  expect_identical(absent[order(absent$start, absent$taxon), ], x[order(x$start, x$taxon), ], ignore_attr = TRUE)
  expect_identical(weir_check(absent, "read_rows")$n, as.numeric(sum(!gap)))
  expect_identical(weir_check(absent, "effort_no_count")$n, 0)
})

test_that("rows are by hour then by code in the file's first order, whatever order the file is in", {
  d <- weir_two()
  x <- read_weir(d)
  # the hours turned round, each hour's codes left as they were
  hour <- rep(1:6, each = 3)
  expect_identical(read_weir(d[order(-hour), ]), x)
  turned <- read_weir(d[18:1, ])
  expect_identical(turned$taxon[1:3], c("Burbot_Count", "Pink_Count", "Chinook_Count"))
  expect_identical(turned$start, x$start)
})

test_that("the seven dates are left out and named, and the help's lines put them back", {
  season <- c("2021-07-19", "2021-07-20")
  days <- sprintf("2021-07-%d", 21:27)
  counts <- list(Chinook_Count = 0:6, Pink_Count = c(NA, 1:4), Burbot_Count = NA)
  right <- weir_rows(c(season, days), c("2200-2259", "2300-2359"), counts)
  planted <- right
  planted$Date <- sub("2021-07-(2[1-7])", "2021-02-\\1", planted$Date)
  # as a file sorted by its dates has them, before the season
  planted <- planted[order(planted$Date), ]
  expect_identical(planted$Date[1], "2021-02-21")

  x <- read_weir(planted)
  expect_identical(x, read_weir(right[right$Date %in% season, ]), ignore_attr = "checks")
  out <- weir_check(x, "time_out_of_season")
  expect_identical(out$group, "time")
  expect_identical(out$verdict, "found")
  expect_identical(out$n, 42)
  expect_identical(
    out$value,
    paste("42 rows dated 2021-02-21 to 2021-02-27; the file has its other 2021 rows from 2021-07-19 to 2021-07-20;",
          "2021-07-21 to 2021-07-27 is likely meant")
  )
  expect_identical(weir_check(x, "read_rows")$n, as.numeric(nrow(planted)))

  # a species named on those dates alone is one the file names, so it is unknown in the hours kept
  alone <- rbind(weir_rows("2021-02-21", "0100-0159", list(Coho_Count = 1)),
                 weir_rows(season, "0100-0159", list(Pink_Count = 1)))
  alone <- read_weir(alone)
  expect_identical(alone$taxon, rep(c("Coho_Count", "Pink_Count"), 2))
  expect_identical(alone$detected, c(NA, 1L, NA, 1L))
  expect_identical(weir_check(alone, "id_not_counted")$value, "1 of 2: Coho_Count 2021")

  # an hour with the feed down on a date left out is not among the hours the checks count
  down <- rbind(weir_rows("2021-02-21", "0100-0159", list(Pink_Count = NA)),
                weir_rows(season, "0100-0159", list(Pink_Count = 1)))
  expect_identical(weir_check(read_weir(down), "effort_no_count")$value, "0 of 2 hours")

  # corrected, it is the file that was right, its checks too
  expect_identical(read_weir(weir_corrected(pcr_csv(planted))), read_weir(right))
  expect_identical(weir_check(read_weir(right), "time_out_of_season")[c("value", "verdict", "n")],
                   data.frame(value = "none", verdict = "pass", n = 0), ignore_attr = "row.names")

  # one of the dates alone is one of the seven; the value names the dates the file has
  one <- planted[planted$Date %in% c("2021-02-23", season[1]), ]
  expect_identical(
    weir_check(read_weir(one), "time_out_of_season")$value,
    "6 rows dated 2021-02-23; the file has its other 2021 rows from 2021-07-19; 2021-07-23 is likely meant"
  )
})

test_that("no other date is left out, and the seven are where the file has no other date in 2021", {
  hours <- "1200-1259"
  kept <- c("2020-02-21", "2021-02-20", "2021-02-28", "2021-06-18", "2021-10-05")
  x <- read_weir(weir_rows(kept, hours, list(Pink_Count = 1:5)))
  expect_identical(x$count, as.numeric(1:5))
  expect_identical(weir_check(x, "time_out_of_season")$verdict, "pass")

  alone <- read_weir(weir_rows(c("2020-06-30", "2021-02-21"), hours, list(Pink_Count = 1:2)))
  expect_identical(alone$visit, "2020")
  expect_identical(
    weir_check(alone, "time_out_of_season")$value,
    "1 row dated 2021-02-21; the file has no other row in 2021; 2021-07-21 is likely meant"
  )
  expect_error(
    read_weir(weir_rows("2021-02-21", hours, list(Pink_Count = 1))),
    paste("has no hour with a count once rows are left out for their date: 1 row dated 2021-02-21; the file has",
          "no other row in 2021; 2021-07-21 is likely meant."), fixed = TRUE
  )
})

test_that("each check has its row, on a file with a case of each and on one with none", {
  x <- attr(read_weir(weir_two()), "checks")
  expect_identical(names(x), c("id", "group", "check", "value", "verdict", "n"))
  expect_identical(
    x[c("id", "group", "value", "verdict", "n")],
    data.frame(
      id = c("read_rows", "time_out_of_season", "time_utc_offset", "effort_no_count", "id_not_counted",
             "id_part_counted"),
      group = c("read", "time", "time", "effort", "identifications", "identifications"),
      value = c("18", "none", "-8 hours", "1 of 6 hours", "1 of 6: Burbot_Count 2020", "1: Chinook_Count 2021 (1)"),
      verdict = c("info", "pass", "info", "info", "found", "found"),
      n = c(18, 0, NA, 1, 1, 1),
      stringsAsFactors = FALSE
    )
  )
  none <- attr(read_weir(weir_rows("2020-06-30", weir_labels, list(Pink_Count = 0, Chum_Count = 1))), "checks")
  expect_identical(none$id, x$id)
  expect_identical(none$value, c("48", "none", "-8 hours", "0 of 24 hours", "none", "none"))
  expect_identical(none$verdict, c("info", "pass", "info", "info", "pass", "pass"))
  expect_identical(none$n, c(48, 0, NA, 0, 0, 0))

  # several of each: a code's seasons together, codes in the file's order
  many <- rbind(
    weir_rows(c("2019-06-30", "2020-06-30"), c("0100-0159", "0200-0259", "0300-0359"),
              list(Pink_Count = 1, Chum_Count = NA, Coho_Count = c(1, NA, NA), Burbot_Count = NA)),
    weir_rows("2021-06-30", "0100-0159", list(Pink_Count = 1, Chum_Count = 0, Coho_Count = 0, Burbot_Count = NA))
  )
  many <- read_weir(many)
  expect_identical(weir_check(many, "id_not_counted")$value,
                   "5 of 12: Chum_Count 2019, 2020; Burbot_Count 2019, 2020, 2021")
  expect_identical(weir_check(many, "id_not_counted")$n, 5)
  expect_identical(weir_check(many, "id_part_counted")$value, "4: Coho_Count 2019 (2), 2020 (2)")
  expect_identical(weir_check(many, "id_part_counted")$n, 4)
})

test_that("a history by local day has an outage and an uncounted species unknown, never 0", {
  days <- c("2020-06-30", "2020-07-01", "2020-07-02")
  first <- weir_rows(days, weir_labels, list(Pink_Count = 0, Burbot_Count = NA, Chinook_Count = 0))
  # the feed down for the first nine hours, so the season's first row is not at midnight; fish in the first
  # day's last hour and the third's 02:00; the feed down all the second day; Chinook not counted in one hour
  # of the third
  first$Count[first$Date == days[1] & first$Hour %in% weir_labels[1:9]] <- NA
  first$Count[first$Date == days[3] & first$Hour == "0200-0259" & first$species == "Pink_Count"] <- 2
  first$Count[first$Date == days[1] & first$Hour == "2300-2359" & first$species == "Pink_Count"] <- 7
  first$Count[first$Date == days[2]] <- NA
  first$Count[first$Date == days[3] & first$Hour == "0900-0959" & first$species == "Chinook_Count"] <- NA
  x <- read_weir(rbind(first, weir_rows("2021-06-30", weir_labels, list(Burbot_Count = c(1, rep(0, 23))))))

  seasons <- pk_history_units(x, by = "visit")
  by_day <- function(taxon) pk_history_build(seasons, taxon = taxon, visit = 1)[, c(days, "2021-06-30")]
  pink <- by_day("Pink_Count")
  expect_identical(rownames(pink), c("weir / 2020", "weir / 2021"))
  expect_identical(unname(pink), rbind(c(1L, NA, 1L, NA), rep(NA, 4)))
  expect_identical(unname(by_day("Burbot_Count")), rbind(rep(NA, 4), c(NA, NA, NA, 1L)))
  expect_identical(unname(by_day("Chinook_Count")[1, ]), c(0L, NA, NA, NA))

  # the counts, an hour of each season in one column
  hourly <- pk_history_build(x, taxon = "Pink_Count", visit = "replicate", count = TRUE)
  expect_identical(dim(hourly), c(2L, 48L))
  expect_identical(hourly[["weir / 2020", "06-30 23:00"]], 7L)
  expect_identical(hourly[["weir / 2020", "07-02 23:00"]], 0L)
  expect_true(is.na(hourly[["weir / 2021", "06-30 23:00"]]))

  # a day's units are its hours with a row, and the day with the feed down is not there
  tally <- pk_effort_tally(x, by = "day")
  expect_identical(tally$period, as.Date(c("2020-06-30", "2020-07-02", "2021-06-30")))
  expect_identical(tally$units, c(15L, 24L, 24L))
  expect_equal(tally$days, c(15 / 24, 1, 1), tolerance = 1e-9)

  expect_error(pk_history_matrix(seasons, taxa = c("Pink_Count", "Burbot_Count")),
               "\"Pink_Count\" at 1, \"Burbot_Count\" at 1", fixed = TRUE)
  expect_identical(unname(pk_history_matrix(pk_history_units(read_weir(weir_two()), by = "visit"), "Pink_Count")),
                   matrix(1L, 1, 2))
})

test_that("each hour with fish is an event", {
  x <- pk_events_group(read_weir(weir_rows("2020-06-30", weir_labels, list(Pink_Count = c(5, 5, 0)))), window = 600)
  expect_identical(length(unique(x$event[!is.na(x$event)])), 16L)
  expect_identical(sum(x$detected), 16L)
})

test_that("what would make the table wrong is refused, by the file's own row", {
  d <- weir_two()
  with <- function(row, col, value) {
    d[[col]] <- as.character(d[[col]])
    d[row, col] <- value
    d
  }
  says <- function(x, ...) expect_error(read_weir(x), paste0(...), fixed = TRUE)
  says(d[c("Date", "species")], "has no column `Hour` or `Count`. It has: Date, species.")
  says(d[0, ], "holds no rows")
  says(with(5, "Date", "06/30/2020"),
       "The column `Date` holds 1 value that is not a date written YYYY-MM-DD, the first \"06/30/2020\" in row 5 ",
       "below the header.")
  says(with(5:6, "Date", "2021-02-30"),
       "holds 2 values that are not a date written YYYY-MM-DD, the first \"2021-02-30\"")
  says(with(5, "Date", "2020-06-30x"), "the first \"2020-06-30x\" in row 5 ")
  says(with(5, "Date", ""), "the first an empty cell in row 5 ")
  for (label in c("2400-2459", "0400-0659", "04:00", "4", "0000-0059x")) {
    says(with(4, "Hour", label), "The column `Hour` holds 1 value that is not an hour written as 0100-0159 is, ",
         "the first \"", label, "\" in row 4 ")
  }
  says(with(4, "Hour", "NA"), "the first an empty cell in row 4 ")
  for (count in c("-1", "1.5", "two", "Inf", "1e3", "0x10")) {
    says(with(2, "Count", count), "The column `Count` holds 1 value that is not a whole number from 0 up or `NA`, ",
         "the first \"", count, "\" in row 2 ")
  }
  for (none in c("", " ", "NA")) {
    says(with(3, "species", none), "The column `species` holds 1 value that is not a name, the first an empty ",
         "cell in row 3 ")
  }
  says(rbind(d, d[7, ]), "repeats a count: 1 row has the date, hour and species of a row before it, the first row 19 ")
  # one hour by its two labels
  says(rbind(d, replace(d[10, ], "Hour", "0000-0059")), "1 row has the date, hour and species of a row before it")
  says(rbind(d, replace(d[13, ], "Hour", "0400-0459")), "1 row has the date, hour and species of a row before it")
  none <- d
  none$Count <- NA
  says(none, "has no hour with a count.")
})

test_that("a file is read whatever its line ends, its mark and its empty lines, or is refused", {
  d <- weir_two()
  x <- read_weir(d)
  lines <- readLines(pcr_csv(d))
  bytes <- function(text) pcr_csv(bytes = text)
  expect_identical(read_weir(bytes(charToRaw(paste0(lines, "\r\n", collapse = "")))), x)
  expect_identical(read_weir(bytes(c(as.raw(c(0xef, 0xbb, 0xbf)), charToRaw(paste0(lines, "\n", collapse = ""))))), x)
  expect_identical(read_weir(bytes(charToRaw(paste(lines, collapse = "\n")))), x)
  padded <- d
  padded[] <- lapply(d, function(v) ifelse(is.na(v), " ", paste0(" ", v, "\u00a0")))
  expect_identical(read_weir(padded), x)

  # a line of commas and an empty line hold nothing, and a later message still counts them
  gaps <- append(append(lines, ",,,", after = 4), "", after = 2)
  expect_identical(read_weir(bytes(charToRaw(paste0(gaps, "\n", collapse = "")))), x)
  # "2020-06-30,2300-2359,Chinook_Count,1", the seventh row of the file without them
  expect_identical(gaps[10], lines[8])
  gaps[10] <- sub("1$", "x", gaps[10])
  expect_error(read_weir(bytes(charToRaw(paste0(gaps, "\n", collapse = "")))),
               "the first \"x\" in row 9 below the header")

  expect_error(read_weir("none.csv"), "`path` names no file: none.csv", fixed = TRUE)
  expect_error(read_weir(bytes(charToRaw(paste0(c(lines, "2021-07-01,2300"), "\n", collapse = "")))),
               "The file .* could not be read: 1 records have a different number of fields from the header")
  expect_error(pk_records_weir(1, "counts", "weir"), "`path`")
})

test_that("the survey, the site and the offset are checked", {
  f <- pcr_csv(weir_two())
  for (bad in list(1, NA_character_, c("a", "b"), NULL)) {
    expect_error(pk_records_weir(f, survey = bad, site = "weir"), "`survey`")
    expect_error(pk_records_weir(f, survey = "counts", site = bad), "`site`")
  }
  for (bad in list("-8", NA_real_, c(-8, -9), NULL, NaN)) {
    expect_error(pk_records_weir(f, "counts", "weir", utc_offset = bad), "`utc_offset`")
  }
  for (bad in c(-12.5, 14.5, Inf, -480)) {
    expect_error(pk_records_weir(f, "counts", "weir", utc_offset = bad), "`utc_offset` must lie from -12 to 14 hours")
  }
  expect_identical(pk_records_weir(f, "counts", "weir", utc_offset = 14)$utc_offset[1], 14)
  expect_identical(pk_records_weir(f, "counts", "weir", utc_offset = -12)$utc_offset[1], -12)
})
