#' Read a weir's hourly video counts into detection records
#'
#' Reads a file of the fish counted in each hour of video at a salmon weir, and returns the
#' detection-record table: one survey unit per hour counted. An hour the video feed was down has no row, and
#' a species that was not counted in an hour is unknown there, so neither is read as no fish. The
#' checks worth reading before the counts are used come back with it.
#'
#' It reads one layout: that of the counts published for the weir on the Andreafsky River, Alaska. The
#' file has a row for each date, hour and species, in four columns named `Date` (`2015-06-17`), `Hour`
#' (`0100-0159`), `species` and `Count`. Other columns are ignored, and a file without those four is
#' refused, so the counts of another weir are read once they are laid out the same way.
#'
#' @section What a row is:
#' `visit` is the season, the year of the date; `replicate` is the hour the count began, as
#' `MM-DD HH:00` on the weir's clock, so an hour has the same name in each season. `start` and `end` are
#' the hour's own, in UTC, and `effort` is 1 `hour`. `time` is missing: a count belongs to its hour, not
#' to an instant. `taxon` is the species as the file writes it, and any name is read.
#'
#' **Only a counted hour has rows.** A counted hour is one in which at least one species was counted, on any
#' date but the seven that are left out (below). In an hour with none the feed was down, and nobody looked. So
#' a day or a season without a counted hour is not in the table at all.
#'
#' In a counted hour each species the file names has a row: `detected` 1 and the `count` where it is above
#' zero, 0 where it is zero, and `NA` where it was not counted, whether the file writes `NA`, leaves the cell
#' empty or has no row for it. Rows are by hour, then by species in the order the file first names them.
#'
#' @section What an `NA` in the published file means:
#' The dataset's own description says that every species was counted every year, and that `NA` marks an
#' hour the video feed was down. The file says more than that. In some hours every species is `NA`,
#' which fits. But some species are `NA` in all of a season's counted hours, and Chinook is `NA`
#' in nine counted hours of a single day. Those species were not counted then, and a 0 would say that none passed. The checks
#' `id_not_counted` and `id_part_counted` name them.
#'
#' The file's names are codes, which its data dictionary explains: `Chinook_Count`, `Chum_Count`,
#' `Pink_Count`, `Sockeye_Count` and `Coho_Count` are the five salmon; `Humpback_Count`,
#' `Broad_Count` and `Round_Count` are whitefish, and `UnidentifiedWF_Count` is whitefish not told apart;
#' `LNS_Count` is longnose sucker, `NP_Count` northern pike, `Grayling_Count` Arctic grayling,
#' `DV_Count` Dolly Varden and `Burbot_Count` burbot; `Other_Count` is any other species.
#'
#' @section The weir's clock:
#' The file's dates and hours are local, and neither it nor its description says which clock they were
#' read from. The default `utc_offset` of -8 is the local time in Alaska in June and July, daylight time,
#' when the weir was run. Each row carries the offset in `utc_offset`, so the steps that cut time into days
#' ([pk_history_build()], [pk_history_units()], [pk_effort_tally()]) cut it at the weir's midnight. Another
#' offset moves `start` and `end`, and none of those days.
#'
#' An hour is labelled by its first and last minute. Two of the published labels are odd, and are read as
#' the hours the data dictionary gives them: `2400-0059` is 00:00 to 00:59, and `0400-0559` is 04:00 to
#' 04:59. The dictionary does not say which date `2400-0059` belongs to. It is read as the start of the date
#' beside it, since it is the first hour the file lists on each date. `0000-0059` and `0400-0459` are read too.
#'
#' @section Seven dates that are left out:
#' The published file has 2,520 rows dated 2021-02-21 to 2021-02-27, months before that year's season,
#' which the file has from 2021-06-18 to 2021-07-20. They are likely 2021-07-21 to 2021-07-27 with the
#' month mistyped. Only whoever holds the data can say, so the reader moves nothing: it leaves out every
#' row with one of those seven dates, and the check `time_out_of_season` says how many.
#'
#' Ask the data holder. If the dates are confirmed, correct them in a copy of the file and read that: the
#' examples show how. No other date is looked at, so read a file's first and last dates before you
#' use it.
#'
#' @section The checks:
#' `attr(x, "checks")` is a table with one row per check: `id`, `group`, `check`, `value`, `verdict`
#' (`pass`, `found`, something to read before the counts are used, or `info`) and `n`, a count.
#'
#' - `read_rows`: the rows of the file.
#' - `time_out_of_season`: the rows left out for their date (above), with the dates.
#' - `time_utc_offset`: the offset the times were moved by.
#' - `effort_no_count`: of the hours the file lists, the seven dates left out, those with no species counted.
#'   An hour the file does not list is not in this count.
#' - `id_not_counted`: the species that are `NA` in all of a season's counted hours, each with its seasons.
#' - `id_part_counted`: the species that are `NA` in some of a season's counted hours and not in all, each
#'   with its seasons and the number of those hours. `n` adds the hours up over the species and seasons.
#'
#' A season without a counted hour is in neither of the last two.
#'
#' Taking columns from the table, or running [pk_records_check()] on it, drops the attribute.
#'
#' @section Before a history or a fit:
#' One weir is one site, and its seasons are visits. [pk_history_units()] with `by = "visit"` makes each
#' season a unit, and [pk_history_build()] with `visit = 1` then gives days, midnight to midnight on the
#' weir's clock, with a column for each date from that of the first counted hour to that of the last. Leave
#' its `from` as it is: `from = "site"` counts days from each season's first counted hour, which need not be
#' at midnight.
#'
#' A day is 1 if the species has a count above zero in any of its counted hours. If not, the day is unknown
#' where it has no counted hour, or where the species is `NA` in even one; otherwise it is 0. So a day with
#' the feed down for some of its hours is read from the rest.
#'
#' **Hours are not repeat looks at one unchanging state.** Fish pass a weir in a run that starts, peaks and
#' ends, so an hour with none says little about the next, and an occupancy fit that takes hours or days as
#' repeat visits assumes what is not so. Nor are hours removal passes: a fish counted was not taken out of
#' those still to come.
#'
#' With no instant, a count gives [pk_fit_overlap()] no time of day, and [pk_events_group()] makes each
#' hour with the species one event, whatever the number of fish. [pk_history_matrix()] refuses a species that
#' is unknown in a unit, as one not counted in a season is: leave out the species or the season.
#'
#' @section What is refused:
#' The read stops, naming the first case by its row in the file, on: a date not written `YYYY-MM-DD`; an
#' hour label it does not know; a count that is not a whole number from 0 up; a row with no species; and two
#' rows for one date, hour and species. It stops too on a missing column, a file with no rows, one with no
#' counted hour, and a CSV that does not give up every one of its rows. A line
#' with nothing in it is left out.
#'
#' @param path Path to the file, a CSV.
#' @param survey The name of the dataset, written in `survey`. One string.
#' @param site The name of the weir, written in `site`. One string: the file does not name it. This is the
#'   name itself, not a column of the file as in [pk_records_pcr_long()].
#' @param utc_offset The hours the weir's clock was ahead of UTC, negative west of Greenwich. One number from
#'   -12 to 14. Default -8, Alaska daylight time.
#'
#' @return A detection-record table (see [pk_records_check()], which it passes), with a column `utc_offset`
#'   after the table's own and the attribute `checks` described above.
#'
#' @seealso [pk_records_check()], [pk_history_units()], [pk_history_build()], [pk_effort_tally()]
#' @export
#' @examples
#' # two hours of two seasons: burbot was not counted in 2020, and the feed was down for an hour
#' file <- tempfile(fileext = ".csv")
#' writeLines(c(
#'   "Date,Hour,species,Count",
#'   "2020-06-30,2200-2259,Chinook_Count,0", "2020-06-30,2200-2259,Burbot_Count,NA",
#'   "2020-06-30,2300-2359,Chinook_Count,2", "2020-06-30,2300-2359,Burbot_Count,NA",
#'   "2021-02-21,2200-2259,Chinook_Count,5", "2021-02-21,2200-2259,Burbot_Count,0",
#'   "2021-07-20,2200-2259,Chinook_Count,3", "2021-07-20,2200-2259,Burbot_Count,1",
#'   "2021-07-20,2300-2359,Chinook_Count,NA", "2021-07-20,2300-2359,Burbot_Count,NA"
#' ), file)
#' x <- pk_records_weir(file, survey = "counts", site = "weir")
#' x[c("visit", "replicate", "start", "taxon", "detected", "count")]
#'
#' # what was left out, and which species were not counted when
#' attr(x, "checks")[c("id", "value", "n")]
#'
#' # each season's days, for one species, a column for each date: burbot is unknown in 2020, not absent
#' days <- pk_history_build(pk_history_units(x, by = "visit"), taxon = "Burbot_Count", visit = 1)
#' days[, c("2020-06-30", "2021-07-20")]
#'
#' # once the data holder has confirmed that the dates in February are July's: a corrected copy, read again
#' raw <- read.csv(file, colClasses = "character", na.strings = "")
#' raw$Date <- sub("^2021-02-(2[1-7])$", "2021-07-\\1", raw$Date)
#' corrected <- tempfile(fileext = ".csv")
#' write.csv(raw, corrected, row.names = FALSE, na = "")
#' x <- pk_records_weir(corrected, survey = "counts", site = "weir")
#' x[x$visit == "2021", c("replicate", "taxon", "count")]
pk_records_weir <- function(path, survey, site, utc_offset = -8) {
  chk::chk_string(survey, x_name = "`survey`")
  chk::chk_string(site, x_name = "`site`")
  chk::chk_number(utc_offset, x_name = "`utc_offset`")
  if (utc_offset < records_offset_range[1] || utc_offset > records_offset_range[2]) {
    pcr_abort("`utc_offset` must lie from ", records_offset_range[1], " to ", records_offset_range[2],
              " hours, the offsets clocks are set to; it is ", utc_offset, ".")
  }
  d <- weir_read(path)
  codes <- unique(d$species)
  off <- d$date %in% weir_dates_off$written
  kept <- d[!off, ]

  # a row for each code, a column for each hour listed on the dates kept, in time order; an hour with
  # nothing counted is then left out
  hours <- sort(unique(kept$hour))
  count <- matrix(NA_real_, length(codes), length(hours))
  count[cbind(match(kept$species, codes), match(kept$hour, hours))] <- kept$count
  counted <- colSums(!is.na(count)) > 0
  if (!any(counted)) pcr_abort(
    "The file ", basename(path), " has no hour with a count",
    if (any(off)) paste0(" once rows are left out for their date: ", weir_dates_said(d$date, off)), "."
  )
  count <- count[, counted, drop = FALSE]
  local <- as.POSIXct(hours[counted] * 3600, origin = "1970-01-01", tz = "UTC")
  season <- format(local, "%Y")

  each <- function(v) rep(v, each = length(codes))
  n <- length(count)
  x <- data.frame(
    survey = rep(survey, n), site = rep(site, n), visit = each(season), replicate = each(format(local, "%m-%d %H:00")),
    start = each(local - utc_offset * 3600), end = each(local - utc_offset * 3600 + 3600),
    effort = rep(1, n), effort_unit = rep("hour", n), time = rep(as.POSIXct(NA_real_, tz = "UTC"), n),
    taxon = rep(codes, length(local)), detected = as.integer(as.vector(count) > 0), count = as.vector(count),
    utc_offset = rep(as.numeric(utc_offset), n), stringsAsFactors = FALSE
  )
  x <- pk_records_check(x)
  attr(x, "checks") <- weir_checks(d, off, utc_offset, counted, count, codes, season)
  x
}

# The dates of the published file that fall months before their season, and what they are likely to
# mean (owner, 2026-11-27, peek#193): only these are left out, and nothing is moved.
weir_dates_off <- data.frame(
  written = sprintf("2021-02-%d", 21:27), likely = sprintf("2021-07-%d", 21:27), stringsAsFactors = FALSE
)

# The hour each label begins at: `HH00-HH59`, and the published file's two odd ones, by its data
# dictionary.
weir_hours <- c(
  stats::setNames(0:23, sprintf("%02d00-%02d59", 0:23, 0:23)), "2400-0059" = 0L, "0400-0559" = 4L
)

# The file's rows, checked: a data frame of `date`, as written, `hour`, the hours from 1970 to the
# row's own on the weir's clock, `species` and `count`, missing where not counted. "NA" and an empty cell
# are missing in every column.
weir_read <- function(path) {
  chk::chk_string(path, x_name = "`path`")
  if (!file.exists(path)) pcr_abort("`path` names no file: ", path, ".")
  x <- wi_csv_read(path, whose = "The file", by_hand = TRUE)
  what <- paste("The file", basename(path))
  lacks <- setdiff(c("Date", "Hour", "species", "Count"), names(x))
  if (length(lacks)) {
    pcr_abort(what, " has no column ", paste0("`", lacks, "`", collapse = " or "), ". It has: ",
              paste(names(x)[nzchar(names(x))], collapse = ", "), ".")
  }
  row <- attr(x, "row")
  x[] <- lapply(x, wi_trim)
  some <- rowSums(!is.na(x)) > 0
  if (!any(some)) pcr_abort(what, " holds no rows.")
  x <- x[some, , drop = FALSE]
  row <- row[some]
  value <- function(col) replace(x[[col]], x[[col]] %in% "NA", NA)
  refuse <- function(bad, v, col, is) {
    if (!any(bad)) return(invisible())
    first <- if (is.na(v[bad][1])) "an empty cell" else paste0("\"", v[bad][1], "\"")
    pcr_abort(
      "The column `", col, "` holds ", pcr_count(sum(bad), "value that is", "values that are"), " not ", is,
      ", the first ", first, " in ", pcr_at(row[bad][1]), "."
    )
  }

  date <- value("Date")
  day <- as.Date(date, format = "%Y-%m-%d")
  refuse(is.na(day) | !grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", date), date, "Date", "a date written YYYY-MM-DD")
  label <- value("Hour")
  refuse(!label %in% names(weir_hours), label, "Hour", "an hour written as 0100-0159 is")
  species <- value("species")
  refuse(is.na(species), species, "species", "a name")
  number <- value("Count")
  refuse(!is.na(number) & !grepl("^[0-9]+$", number), number, "Count", "a whole number from 0 up or `NA`")

  out <- data.frame(
    date = date, hour = as.numeric(day) * 24 + unname(weir_hours[label]), species = species,
    count = as.numeric(number), stringsAsFactors = FALSE
  )
  again <- duplicated(records_key(out, c("hour", "species")))
  if (any(again)) {
    pcr_abort(what, " repeats a count: ", pcr_count(sum(again), "row has", "rows have"),
              " the date, hour and species of a row before it, the first ", pcr_at(row[again][1]), ".")
  }
  out
}

# The checks. `d` is the file's rows, `off` which of them were left out for their date, `counted`
# which of the hours listed on the dates kept have a count, `count` those hours' counts, a row for
# each of `codes`, and `season` their years.
weir_checks <- function(d, off, utc_offset, counted, count, codes, season) {
  rows <- list()
  add <- function(id, group, check, value, verdict, n) {
    rows[[length(rows) + 1L]] <<- data.frame(
      id = id, group = group, check = check, value = value, verdict = verdict, n = as.numeric(n),
      stringsAsFactors = FALSE
    )
  }
  seen <- function(n) if (n > 0) "found" else "pass"

  add("read_rows", "read", "rows in the file", wi_f0(nrow(d)), "info", nrow(d))
  add("time_out_of_season", "time", "rows left out, dated months before their season",
      weir_dates_said(d$date, off), seen(sum(off)), sum(off))
  add("time_utc_offset", "time", "hours the weir's clock was ahead of UTC, which the times were moved by",
      paste(utc_offset, "hours"), "info", NA)
  add("effort_no_count", "effort", "hours listed on the dates kept with no species counted, which have no row",
      paste(wi_f0(sum(!counted)), "of", wi_f0(length(counted)), "hours"), "info", sum(!counted))

  # by code and season, the hours with a count of anything, and those with none of the code
  years <- unique(season)
  of <- tabulate(match(season, years), length(years))
  none <- vapply(years, function(y) rowSums(is.na(count[, season == y, drop = FALSE])), numeric(length(codes)))
  none <- matrix(none, length(codes), length(years))
  whole <- none == rep(of, each = length(codes))
  part <- none > 0 & !whole
  named <- function(which, label) {
    said <- lapply(seq_along(codes), function(i) {
      if (any(which[i, ])) paste(codes[i], paste(label[i, which[i, ]], collapse = ", "))
    })
    paste(unlist(said), collapse = "; ")
  }
  year <- matrix(years, length(codes), length(years), byrow = TRUE)
  add("id_not_counted", "identifications", "species and seasons not counted in any hour that others were",
      if (any(whole)) paste0(sum(whole), " of ", length(whole), ": ", named(whole, year)) else "none",
      seen(sum(whole)), sum(whole))
  hours <- matrix(paste0(year, " (", wi_f0(none), ")"), length(codes), length(years))
  add("id_part_counted", "identifications",
      "hours others were counted and a species was not, in a season it was counted in",
      if (any(part)) paste0(wi_f0(sum(none[part])), ": ", named(part, hours)) else "none",
      seen(sum(part)), sum(none[part]))
  do.call(rbind, rows)
}

# What the check says of the rows left out for their date.
weir_dates_said <- function(date, off) {
  if (!any(off)) return("none")
  span <- function(v) paste(unique(range(v)), collapse = " to ")
  rest <- date[!off & substr(date, 1, 4) == "2021"]
  paste0(
    wi_f0(sum(off)), if (sum(off) == 1) " row" else " rows", " dated ", span(date[off]), "; the file has ",
    if (length(rest)) paste("its other 2021 rows from", span(rest)) else "no other row in 2021", "; ",
    span(weir_dates_off$likely[weir_dates_off$written %in% date[off]]), " is likely meant"
  )
}
