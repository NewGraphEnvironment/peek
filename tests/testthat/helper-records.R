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
