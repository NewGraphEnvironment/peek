# A time in UTC from its text.
utc <- function(x) as.POSIXct(x, tz = "UTC", format = "%Y-%m-%d %H:%M:%S")

# Rows of a detection-record table, every column given a default: one camera at site "a",
# out for ten days, that recorded nothing. Arguments recycle as in data.frame().
rec <- function(site = "a", visit = "v1", replicate = NA_character_, start = utc("2024-06-03 00:00:00"),
                end = utc("2024-06-13 00:00:00"), effort = 10, effort_unit = "day",
                time = utc(NA_character_), taxon = NA_character_, detected = 0L, count = NA_real_,
                survey = "s") {
  data.frame(
    survey = survey, site = site, visit = visit, replicate = replicate, start = start, end = end,
    effort = effort, effort_unit = effort_unit, time = time, taxon = taxon, detected = detected,
    count = count, stringsAsFactors = FALSE
  )
}

# A sites x visits history written out as detection records, so the steps after the read
# have a known answer. Visit j is one day, labelled "j" (so "10" sorts before "2" as text),
# starting j - 1 days after `origin`. A cell that is `NA` gets no row: it was not surveyed.
# A 1 becomes one to three timed detections of `taxon`. A 0 is a unit that recorded nothing
# (a no-taxon row), or one that recorded only `other`. Rows come back shuffled.
records_from_history <- function(y, taxon = "deer", other = "bear", origin = utc("2024-06-03 00:00:00")) {
  out <- list()
  for (i in seq_len(nrow(y))) {
    for (j in seq_len(ncol(y))) {
      if (is.na(y[i, j])) next
      start <- origin + (j - 1) * 86400
      unit <- function(...) {
        rec(site = sprintf("site%03d", i), visit = as.character(j), start = start, end = start + 86400,
            effort = 1, ...)
      }
      n <- 1 + (i + j) %% 3
      out[[length(out) + 1]] <- if (y[i, j] == 1) {
        unit(time = start + 3600 * seq_len(n), taxon = taxon, detected = 1L, count = 1)
      } else if ((i + j) %% 2 == 0) {
        unit()
      } else {
        unit(time = start + 7200, taxon = other, detected = 1L, count = 2)
      }
    }
  }
  x <- do.call(rbind, out)
  x <- x[sample.int(nrow(x)), ]
  rownames(x) <- NULL
  x
}

# Detections of `taxon` at site "a" at these clock times on 2024-06-04, one row each.
seen_at <- function(clock, taxon = "deer", ...) {
  rec(time = utc(paste("2024-06-04", clock)), taxon = taxon, detected = 1L, ...)
}

# One unit at site "a" from `start` to `end`, given as text in UTC.
out_from <- function(start, end, ...) rec(start = utc(start), end = utc(end), effort = 1, ...)

# One electrofishing pass at site "a": dated, not timed.
pass <- function(replicate, ..., visit = "v1") {
  rec(visit = visit, replicate = replicate, end = utc("2024-06-03 00:00:00"), effort = 300, effort_unit = "s", ...)
}

# One camera at a site, out from `start` to `end`, with `taxon` seen at `times`.
camera <- function(site, start, end, times = character(), taxon = "deer", visit = paste0(site, "-1")) {
  if (!length(times)) {
    return(rec(site = site, visit = visit, start = utc(start), end = utc(end)))
  }
  rec(site = site, visit = visit, start = utc(start), end = utc(end), time = utc(times), taxon = taxon,
      detected = 1L)
}

# A sites x samples x replicates survey written out as detection records, as an eDNA reader
# would: the site, the water sample as the visit ("1", "2", ...: so "10" sorts before "2" as
# text) and the PCR as the replicate, with no dates. A cell that is `NA` gets no row: the
# replicate was not run. A 1 is a row for `taxon` with `detected` 1. A 0 is a row for it with
# `detected` 0, or a unit that recorded nothing (a no-taxon row). Rows come back shuffled.
records_from_array <- function(y, taxon = "goby") {
  cell <- which(!is.na(y), arr.ind = TRUE)
  value <- y[cell]
  named <- value == 1 | rowSums(cell) %% 2 == 0
  x <- rec(
    site = sprintf("site%03d", cell[, 1]), visit = as.character(cell[, 2]), replicate = as.character(cell[, 3]),
    start = utc(NA_character_), end = utc(NA_character_), effort = NA_real_, effort_unit = NA_character_,
    taxon = ifelse(named, taxon, NA_character_), detected = as.integer(value)
  )
  x <- x[sample.int(nrow(x)), ]
  rownames(x) <- NULL
  x
}

# The array `pk_history_build(replicate = TRUE)` gives, laid out again by the labels its two
# attributes hold: a column for each of `visits` and a slice for each of `replicates`, in the order
# given, with no names. A cell whose label is `NA` is no unit, and is left `NA`.
array_by_label <- function(h, visits, replicates) {
  out <- array(NA_integer_, c(nrow(h), length(visits), length(replicates)))
  at <- which(!is.na(attr(h, "replicates")), arr.ind = TRUE, useNames = FALSE)
  visit <- attr(h, "visits")[at[, 1:2, drop = FALSE]]
  out[cbind(at[, 1], match(visit, visits), match(attr(h, "replicates")[at], replicates))] <- h[at]
  out
}

# A sites x passes removal survey written out as electrofishing records: the site, one visit
# "v1", the pass as the replicate ("1", "2", ...: "10" sorts before "2" as text), and the catch
# as the count. A catch above 0 is a row for `taxon` with `detected` 1 and the catch; a catch of
# 0 is a row for it with `detected` 0, or a pass that caught nothing at all (a no-taxon row).
# Rows come back shuffled.
records_from_catches <- function(y, taxon = "coho") {
  cell <- which(!is.na(y), arr.ind = TRUE)
  catch <- y[cell]
  named <- catch > 0 | rowSums(cell) %% 2 == 0
  x <- rec(
    site = sprintf("site%03d", cell[, 1]), visit = "v1", replicate = as.character(cell[, 2]),
    start = utc(NA_character_), end = utc(NA_character_), effort = 300, effort_unit = "s",
    taxon = ifelse(named, taxon, NA_character_), detected = as.integer(catch > 0),
    count = ifelse(catch > 0, catch, NA_real_)
  )
  x <- x[sample.int(nrow(x)), ]
  rownames(x) <- NULL
  x
}

# A many-species survey from `pk_sim_richness()` written out as detection records: species
# "sp01", "sp02", ... over sites "site01", ... each visited `n_visit` times, visit "1", "2", ...
# a day apart, so "10" sorts before "2" as text. A detection is a row with `detected` 1. A species
# no unit detected is a row with `detected` 0 on each site's first visit, so the table names it. A
# unit with neither has a no-taxon row. Rows come back shuffled.
records_from_richness <- function(y, n_visit = 1) {
  species <- sprintf("sp%02d", seq_len(nrow(y)))
  never <- species[rowSums(y) == 0]
  out <- lapply(seq_len(ncol(y)), function(k) {
    j <- (k - 1) %% n_visit + 1
    seen <- species[y[, k] == 1]
    zero <- if (j == 1) never
    taxon <- c(seen, zero)
    start <- utc("2024-06-03 00:00:00") + (j - 1) * 86400
    rec(site = sprintf("site%02d", (k - 1) %/% n_visit + 1), visit = as.character(j), start = start,
        end = start + 86400, effort = 1, taxon = if (length(taxon)) taxon else NA_character_,
        detected = if (length(taxon)) rep(c(1L, 0L), c(length(seen), length(zero))) else 0L)
  })
  x <- do.call(rbind, out)
  x <- x[sample.int(nrow(x)), ]
  rownames(x) <- NULL
  x
}

# A string with its encoding marked unknown, as read.csv() returns text beyond ASCII.
unmarked <- function(s) {
  Encoding(s) <- "unknown"
  s
}

# The bytes of each string, to compare names and their order whatever mark they carry.
bytes_of <- function(v) lapply(v, charToRaw)

# Runs `f` in the session's locale, then with the character type set to C, where text of
# unknown encoding is not read as UTF-8.
in_both_locales <- function(f) {
  f()
  old <- Sys.getlocale("LC_CTYPE")
  on.exit(Sys.setlocale("LC_CTYPE", old), add = TRUE)
  Sys.setlocale("LC_CTYPE", "C")
  f()
}

# A string declared Latin-1, from its bytes: how a Latin-1 file's text reads once it is marked.
as_latin1 <- function(s) {
  Encoding(s) <- "latin1"
  s
}

# One name in its two spellings, "Rivi\u00e8re": declared Latin-1, and in UTF-8. A step that
# keys text by pasting it holds them apart in a C locale, where `match()` holds them as one.
river_latin1 <- function() as_latin1("Rivi\xe8re")
river_utf8 <- function() "Rivi\u00e8re"

# The bytes of each string as hex text, to compare strings whatever mark they carry.
hex_of <- function(v) vapply(v, function(s) paste(charToRaw(s), collapse = ""), character(1), USE.NAMES = FALSE)

# The example Wildlife Insights bundle read twice: on the cameras' clock, with no offset given,
# and moved to UTC by the offset its cameras keep.
example_clocks <- function() {
  dir <- system.file("extdata", "wi_example", package = "peek")
  list(camera = pk_records_wi(dir, survey = "example"), utc = pk_records_wi(dir, survey = "example", utc_offset = -6))
}

# A table with its cameras' offset, hours ahead of UTC, and its times, given on that clock,
# moved to UTC.
on_clock <- function(x, hours) {
  for (col in c("start", "end", "time")) x[[col]] <- x[[col]] - hours * 3600
  x$utc_offset <- hours
  x
}

# Each `utc_offset` that no step can read, over the rows of a table of one unit of two rows, with
# what the refusal says.
bad_offsets <- list(
  list(offset = c("-6", "-6"), says = "must be a number"),
  list(offset = c(Inf, Inf), says = "from -12 to 14"),
  list(offset = c(-12.25, -12.25), says = "from -12 to 14"),
  list(offset = c(15, 15), says = "from -12 to 14"),
  list(offset = c(-6, -5), says = "1 survey unit has more than one `utc_offset`"),
  list(offset = c(-6, NA), says = "1 survey unit has more than one `utc_offset`")
)

# A data frame of PCR results written to a CSV of its own, as text, a missing cell empty: what the
# two PCR readers read. `bytes` writes those bytes in its place.
pcr_csv <- function(x = NULL, bytes = NULL) {
  f <- tempfile(fileext = ".csv")
  if (is.null(bytes)) utils::write.csv(x, f, row.names = FALSE, na = "", quote = FALSE) else writeBin(bytes, f)
  f
}

# Two ponds' samples, one row per PCR: two fish at Otter on two dates, and only one of them assayed
# at Heron.
pcr_long <- function() {
  data.frame(
    pond = c("Otter", "Otter", "Otter", "Otter", "Otter", "Otter", "Heron", "Heron"),
    day = c("2026-06-01", "2026-06-01", "2026-06-01", "2026-06-01", "2026-06-15", "2026-06-15", "2026-06-01",
            "2026-06-01"),
    well = c("A", "B", "A", "B", "A", "B", "A", "B"),
    fish = c("pike", "pike", "char", "char", "pike", "pike", "char", "char"),
    pcr = c("0", "1", "0", "0", "0", "0", "1", "1"),
    stringsAsFactors = FALSE
  )
}

# The long reader on a file of `pcr_long()`'s columns.
read_long <- function(x, ..., site = "pond", visit = "day", replicate = "well", result = "pcr", taxon = "fish") {
  if (!is.character(x)) x <- pcr_csv(x)
  pk_records_pcr_long(x, survey = "ponds", site = site, visit = visit, replicate = replicate, result = result,
                      taxon = taxon, ...)
}

# The published weir file's 24 hour labels, its two odd ones as it writes them: 00:00 and 04:00.
weir_labels <- replace(sprintf("%02d00-%02d59", 0:23, 0:23), c(1, 5), c("2400-0059", "0400-0559"))

# Rows of a weir's file of hourly counts: a row for each date, hour label and code, in that order.
# `counts` is a list named by code, of each code's counts over the hours of the dates, repeated to
# fill them; `NA` is not counted.
weir_rows <- function(dates, hours, counts) {
  n <- length(dates) * length(hours)
  data.frame(
    Date = rep(dates, each = length(hours) * length(counts)),
    Hour = rep(rep(hours, each = length(counts)), length(dates)),
    species = rep(names(counts), n),
    Count = as.vector(do.call(rbind, lapply(counts, rep_len, n))),
    stringsAsFactors = FALSE
  )
}

# Two seasons of a day each, three hours a day, three codes, with a case of each kind: the feed down
# at 04:00 in 2020, Burbot not counted in 2020, and Chinook not counted at 00:00 in 2021.
weir_two <- function() {
  hours <- c("2400-0059", "0400-0559", "2300-2359")
  rbind(
    weir_rows("2020-06-30", hours, list(Chinook_Count = c(0, NA, 1), Pink_Count = c(3, NA, 0), Burbot_Count = NA)),
    weir_rows("2021-07-01", hours, list(Chinook_Count = c(NA, 0, 2), Pink_Count = c(2, 0, 0),
                                        Burbot_Count = c(0, 4, 0)))
  )
}

# The weir's reader on rows, or on a file by its path.
read_weir <- function(x, ..., survey = "counts", site = "weir") {
  if (!is.character(x)) x <- pcr_csv(x)
  pk_records_weir(x, survey = survey, site = site, ...)
}

# The help page's correction of the seven dates, by its own lines: change them here and there together.
weir_corrected <- function(file) {
  raw <- read.csv(file, colClasses = "character", na.strings = "")
  raw$Date <- sub("^2021-02-(2[1-7])$", "2021-07-\\1", raw$Date)
  corrected <- tempfile(fileext = ".csv")
  write.csv(raw, corrected, row.names = FALSE, na = "")
  corrected
}
