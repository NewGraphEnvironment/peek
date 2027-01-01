#' Read a Darwin Core archive into detection records
#'
#' Reads a survey published as a Darwin Core archive, the form biodiversity networks share
#' records in, and returns the detection-record table: one survey unit per event (a baited
#' camera's drop, a trawl, a visit), and one row for each taxon it found. What the archive leaves
#' in doubt comes back with it, as checks to read before a fit.
#'
#' An archive is a directory of text files and a `meta.xml` that says what each holds. Give the
#' directory, unzipped. Two forms are read: an archive of events with its occurrences beside them,
#' and an archive of occurrences alone. Reading `meta.xml` needs the package xml2.
#'
#' @section What an event is:
#' An event is a visit, named by its `eventID`. Archives do not always use it so, and `event`
#' says what does name one:
#' - other terms, such as `c("eventID", "eventDate")` where several campaigns numbered their
#'   drops alike: their values are joined by `:`, and with an event file each must be in it. A date
#'   written two ways (`10:20Z` and `10:20:00Z`) is one name, its first spelling, and so is the number
#'   of a place, a depth, a sample size, a year, a month or a day (`150.0` is `150`);
#' - a function, for an archive of occurrences alone: it is given the occurrences as a data frame,
#'   one text column a term (Darwin Core's by its short name, another's by its whole address), and
#'   returns the name of each row's event.
#'
#' An event has one date, one place, one clock and one sample size. The read stops where the
#' records under one name have two, naming it, since that is two events under one name.
#'
#' An occurrence belongs to the event row whose id it carries. That row names its event and dates
#' it, whatever `eventID` the occurrence writes (`rec_event_other_id` counts those that differ), and
#' fills what the occurrence leaves empty; a place, depth range or sample size the occurrence gives in
#' full is read over the row's. An occurrence whose id is no row's is of the event its `event` terms
#' name. Where `dates = "event"` and the two are of different dates, the row is another event's
#' with the same id: nothing is taken from it, and `rec_event_other_date` counts the records. Two rows
#' of the event file under one name are two events, and stop the read.
#'
#' @section Events that found nothing:
#' An event the archive lists with no occurrence is a visit that found nothing, one row with no
#' taxon and `detected` 0. With `empty = "unknown"` it is `NA`. The check `rec_event_empty` counts
#' them: read it before a fit, since a list of events that has lost rows, or occurrences, makes
#' some of them missing data and not empty water. **An archive of occurrences alone cannot say
#' what found nothing**, so its table holds only events with a record, and a share of sites
#' occupied read from it is too high. An event with no occurrence that is only the
#' `parentEventID` of others is left out. An event takes nothing from its parent.
#'
#' @section What a row is:
#' The `taxon` is the `scientificName` as written, its author included: [pk_records_pool()] joins
#' spellings. A record with none is left out and listed, and an event left with no other is
#' unknown (`detected` `NA`), never empty.
#'
#' A record is an absence where its `occurrenceStatus` is `absent` or its count is 0, and a
#' detection otherwise. In an event with both for one taxon, the detections are kept. `count`
#' is the `individualCount`, or the `organismQuantity` where its type is `individuals`. An event's
#' records of one taxon are different animals, as Darwin Core has them, so their counts are added
#' up, and one unknown count leaves the sum `NA`. A quantity of another type, such as a cover or a
#' density, is not read, and `rec_zero_quantity` counts those of 0 that no status explains, which are
#' read as detections.
#'
#' `site` is the event's coordinates in full, as `longitude_latitude`, or the terms in `site`,
#' joined by `:`. An event with none is its own site, named by its visit. Drops a few metres
#' apart are different sites: give them one name in `site`'s column first if they are one place.
#' `effort` is `sampleSizeValue` in `sampleSizeUnit`, where both are filled.
#'
#' @section Dates and clocks:
#' `eventDate` is read as a full date, a date and time, or an interval of two joined by `/`, each
#' time with or without its offset from UTC. Any other form, such as a year alone, stops the read.
#' A date with no time runs from its first second to its last.
#'
#' With `dates = "event"` the date is the event's: `start` and `end`, and no detection has a
#' `time`. With `dates = "record"` each record's `eventDate` is the instant it was seen, its
#' `time`; `start` and `end` are then the event row's, or where no row dates the event the first
#' and last of its records, so the event ran for that long at least. A time is as wide as it is
#' written: a record at 10:20:30 is in an event that ended at 10:20, whose `end` it then is. An event
#' row that gives only when its event began is read as the whole event, so a later record of it stops
#' the read: nothing tells it from another event's record under the same id.
#'
#' Times are moved to UTC by the offset each is written with. **Some archives write `Z`, which says
#' UTC, on a local clock's time.** The check `time_offset_longitude` finds events whose offset is
#' more than 4 hours from their longitude's; `utc_offset` then gives the hours the clock was ahead
#' of UTC, whatever the archive says. Where no offset is written or given, the times are left on
#' the clock they were written on and `utc_offset` is `NA`: days are cut at that clock's
#' midnight either way, and [pk_history_times()] stops on them.
#'
#' @section What comes back with the table:
#' Three attributes, read from the result as it comes back, since taking columns from the table
#' drops them:
#' - `attr(x, "checks")`, a row a check: `id`, `group` (`read`, `time`, `records`), `check`,
#'   `value`, `verdict` (`pass`, `found` or `info`) and `n`, the count `value` states first. A
#'   `found` row is worth reading before a fit.
#' - `attr(x, "events")`, a row a visit: its `site`, `eventID`, `longitude`, `latitude`,
#'   `depth_min_m`, `depth_max_m`, `locality`, `sampling_protocol`, `start`, `end`, `utc_offset` and
#'   `n_records`, for covariates and for [pk_history_units()]. A value an event's records disagree
#'   on is `NA`.
#' - `attr(x, "dropped")`, a row a record left out: its `visit`, `occurrenceID`, `taxon`, `count`
#'   and `reason`, `no_name` or `drop`.
#'
#' @section What stops the read:
#' What would make the table wrong, or might:
#' - the files: no `meta.xml`, or a file that is not what it says (one missing, text in another
#'   encoding, another line end, a stray quote, a record with more or fewer fields than the rest); a
#'   `dateFormat` other than year, month and day; a core that is neither events nor occurrences, or
#'   no occurrences; an event file whose ids `meta.xml` does not place, or an id used twice; a date or
#'   number that does not parse;
#' - the names: a record or event that `event` does not name, a name that stands for two events, or two
#'   names that may be one event, their dates one time written more and less finely;
#' - the dates: times of one event on two clocks, or a record and its event row that agree only by
#'   offsets which `utc_offset` sets aside; with `dates = "event"`, a record dated inside its event's
#'   interval, or across it; with `dates = "record"`, one dated by an interval or outside its event's;
#' - the finds: an `occurrenceStatus` other than `present` and `absent`, an absence with a count above
#'   0, or a record with two counts, one 0 and one above.
#'
#' Other extensions, such as measurements, are not read, nor is `eventTime`; the checks say so.
#'
#' @param dir The directory of the archive, as unzipped.
#' @param survey The name of the dataset, written in `survey`. One string.
#' @param event What names an event: terms of the archive, or for an archive of occurrences alone
#'   a function of them. `"eventID"` by default. See "What an event is".
#' @param site The terms that name a site, such as `"locality"` or `"locationID"`. `NULL`, the
#'   default, names it by its coordinates.
#' @param dates Whose date `eventDate` is: the `"event"`'s, the default, or each `"record"`'s own.
#' @param empty What an event with no occurrence says: `"none"`, the default, that nothing was
#'   seen, or `"unknown"`.
#' @param drop Events to leave out, by the name they have in `visit`, such as a drop that failed.
#' @param utc_offset The hours the clock the times are written on was ahead of UTC, negative west,
#'   whatever the archive says: one number, or a numeric vector named by `visit` for those events
#'   alone. `NULL`, the default, takes the archive's own.
#'
#' @return A detection-record table (see [pk_records_check()], which it passes), with a column
#'   `utc_offset` after the table's own, and the attributes `checks`, `events` and `dropped`.
#'
#' @seealso [pk_records_check()], [pk_records_pool()], [pk_history_build()], [pk_history_units()]
#' @export
#' @examplesIf requireNamespace("xml2", quietly = TRUE)
#' # a small archive, written here: three drops of a baited camera and the fish seen on them
#' dir <- file.path(tempdir(), "dwca")
#' dir.create(dir)
#' term <- "http://rs.tdwg.org/dwc/terms/"
#' writeLines(c(
#'   "id,eventID,eventDate,decimalLongitude,decimalLatitude",
#'   "d1,d1,2024-03-01T10:00+10:00,150.1,-20.1",
#'   "d2,d2,2024-03-01T12:30+10:00,150.2,-20.1",
#'   "d3,d3,2024-03-02T09:15+10:00,150.3,-20.2"
#' ), file.path(dir, "event.txt"))
#' writeLines(c(
#'   "id,occurrenceID,scientificName,individualCount",
#'   "d1,o1,Pagrus auratus,2",
#'   "d1,o2,Pagrus auratus,1",
#'   "d3,o3,Echeneis naucrates,1"
#' ), file.path(dir, "occurrence.txt"))
#' field <- function(name, index) sprintf('<field index="%d" term="%s%s"/>', index, term, name)
#' writeLines(c(
#'   '<archive xmlns="http://rs.tdwg.org/dwc/text/">',
#'   sprintf('<core rowType="%sEvent" ignoreHeaderLines="1">', term),
#'   "<files><location>event.txt</location></files>", '<id index="0"/>',
#'   field(c("eventID", "eventDate", "decimalLongitude", "decimalLatitude"), 1:4), "</core>",
#'   sprintf('<extension rowType="%sOccurrence" ignoreHeaderLines="1">', term),
#'   "<files><location>occurrence.txt</location></files>", '<coreid index="0"/>',
#'   field(c("occurrenceID", "scientificName", "individualCount"), 1:3), "</extension>", "</archive>"
#' ), file.path(dir, "meta.xml"))
#'
#' x <- pk_records_dwca(dir, survey = "example")
#' x[c("site", "visit", "start", "taxon", "detected", "count")]
#'
#' # what is worth reading before a fit: the drop that found nothing
#' checks <- attr(x, "checks")
#' checks[checks$verdict == "found", c("id", "value")]
#'
#' # each drop a site, and whether the fish was seen there
#' pk_history_build(x, taxon = "Pagrus auratus", visit = 1)
#'
#' unlink(dir, recursive = TRUE)
pk_records_dwca <- function(dir, survey, event = "eventID", site = NULL, dates = c("event", "record"),
                            empty = c("none", "unknown"), drop = NULL, utc_offset = NULL) {
  chk::chk_string(dir)
  if (!dir.exists(dir)) dwca_abort("`dir` names no directory: ", dir, ". Give the archive unzipped.")
  chk::chk_string(survey)
  if (missing(dates)) dates <- "event"
  chk::chk_string(dates)
  chk::chk_subset(dates, c("event", "record"))
  if (missing(empty)) empty <- "none"
  chk::chk_string(empty)
  chk::chk_subset(empty, c("none", "unknown"))
  if (!is.function(event)) {
    chk::chk_character(event)
    chk::chk_not_empty(event)
    chk::chk_not_any_na(event)
  }
  if (!is.null(site)) chk::chk_not_empty(site)
  for (v in list(site, drop)) {
    if (!is.null(v)) {
      chk::chk_character(v, x_name = if (identical(v, site)) "`site`" else "`drop`")
      chk::chk_not_any_na(v)
    }
  }

  a <- dwca_read(dir)
  l <- dwca_lines(a, event, site, dates, utc_offset)
  known <- unique(l$line$visit)
  odd <- setdiff(drop, known)
  if (length(odd)) dwca_abort("`drop` names an event the archive lacks: ", odd[1], ".")
  out <- l$line$visit %in% drop
  lost <- l$line[out & l$line$record, , drop = FALSE]
  line <- l$line[!out, , drop = FALSE]
  if (!nrow(line)) {
    dwca_abort("The archive has no event", if (length(known)) " left once `drop` is out",
               ", so no survey unit to read.")
  }

  visit <- unique(line$visit)
  n <- length(visit)
  k <- match(line$visit, visit)
  two <- dwca_one(line$event_row, k, n)$two
  if (length(two)) {
    dwca_abort(dwca_n(length(two), "name stands", "names stand"), " for more than one row of the event file, for ",
               "example ", visit[two[1]], ": name an event by more terms, or by others, in `event`.")
  }
  offset <- dwca_offset_read(utc_offset, known, visit)
  when <- dwca_when(line, k, visit, dates, offset)
  where <- dwca_where(line, k, visit, site)
  effort <- dwca_effort(line, k, visit)

  r <- line[line$record, , drop = FALSE]
  r$k <- k[line$record]
  r$time <- when$time[line$record]
  lost$reason <- rep("drop", nrow(lost))
  nameless <- r[is.na(r$taxon), , drop = FALSE]
  nameless$reason <- rep("no_name", nrow(nameless))
  r <- r[!is.na(r$taxon), , drop = FALSE]

  # an event's word on a taxon is settled before its rows are added: found where any record says so
  pair <- paste(r$k, match(r$taxon, unique(r$taxon)))
  seen <- pair %in% pair[!r$absent]
  absent <- r[!seen & !duplicated(pair), , drop = FALSE]
  found <- r[!r$absent, , drop = FALSE]
  key <- paste(pair[!r$absent], match(found$time, unique(found$time)))
  total <- if (nrow(found)) rowsum(found$count, match(key, unique(key)))
  one <- found[!duplicated(key), , drop = FALSE]
  silent <- setdiff(seq_len(n), r$k)
  none <- setdiff(silent, nameless$k)
  rows <- data.frame(
    k = c(one$k, absent$k, silent), time = c(one$time, rep(NA_real_, nrow(absent) + length(silent))),
    taxon = c(one$taxon, absent$taxon, rep(NA_character_, length(silent))),
    detected = c(rep(1L, nrow(one)), rep(0L, nrow(absent)),
                 ifelse(silent %in% none & empty == "none", 0L, rep(NA_integer_, length(silent)))),
    count = c(as.numeric(total), rep(0, nrow(absent)), rep(NA_real_, length(silent))), stringsAsFactors = FALSE
  )
  rows <- rows[order(rows$k, rows$time, rows$taxon, method = "radix", na.last = TRUE), , drop = FALSE]

  # the move to UTC: where no offset is known, the clock's own times
  utc <- function(secs, off) as.POSIXct(secs - ifelse(is.na(off), 0, off) * 3600, origin = "1970-01-01", tz = "UTC")
  i <- rows$k
  x <- data.frame(
    survey = rep(survey, nrow(rows)), site = where$site[i], visit = visit[i],
    replicate = rep(NA_character_, nrow(rows)), start = utc(when$start, when$offset)[i],
    end = utc(when$end, when$offset)[i], effort = effort$value[i], effort_unit = effort$unit[i],
    time = utc(rows$time, when$offset[i]), taxon = rows$taxon, detected = rows$detected, count = rows$count,
    utc_offset = when$offset[i], stringsAsFactors = FALSE
  )
  x <- pk_records_check(x)

  agreed <- function(v) {
    o <- dwca_one(v, k, n)
    o$value[o$two] <- NA
    o$value
  }
  events <- data.frame(
    visit = visit, site = where$site, eventID = agreed(line$eventID), longitude = agreed(line$longitude),
    latitude = agreed(line$latitude), depth_min_m = agreed(line$depth_min_m), depth_max_m = agreed(line$depth_max_m),
    locality = agreed(line$locality), sampling_protocol = agreed(line$sampling_protocol),
    start = utc(when$start, when$offset), end = utc(when$end, when$offset), utc_offset = when$offset,
    n_records = tabulate(k[line$record], n), stringsAsFactors = FALSE
  )
  held <- unique(k[!is.na(line$event_row)])
  attr(x, "checks") <- dwca_checks(list(
    core_event = !is.null(a$event), rows_event = nrow(a$event$data), rows_occurrence = nrow(a$occurrence$data),
    others = a$others, event_time = l$event_time, events = events, clock = when$clock,
    other_date = sum(line$other_date), other_id = sum(line$other_id),
    missing = visit[setdiff(unique(k[line$record]), held)], empty = empty,
    none = visit[none], parent = l$parent, drop = unique(drop), no_name = nrow(nameless),
    repeated = sum(duplicated(line$occurrenceID[line$record & !is.na(line$occurrenceID)])),
    absent_merged = sum(r$absent & seen), zero = sum(r$zero), count_unknown = sum(is.na(found$count)),
    added = nrow(found) - nrow(one) + sum(r$absent & !seen) - nrow(absent), effort = effort$value,
    effort_half = effort$half
  ))
  attr(x, "events") <- events
  dropped <- rbind(lost, nameless[names(lost)])
  dropped <- dropped[order(dropped$row), c("visit", "occurrenceID", "taxon", "count", "reason"), drop = FALSE]
  rownames(dropped) <- NULL
  attr(x, "dropped") <- dropped
  x
}

# One line for each record and, after them, one for each event row no record belongs to: what
# each says of its event, a record's own values first and then its event row's. `event_row`
# says which event row that is, `own` is the record's own `eventDate` and `frame` its event row's. With
# them, the parents left out and how many cells of `eventTime` are filled.
#
# A record and its event row can each say when, where and what an event was, so each of those is
# settled here once: its name and date are the row's, where it has them, and its place, depths and
# sample size the record's, each taken whole.
dwca_lines <- function(a, event, site, dates, utc_offset) {
  occ <- a$occurrence$data
  n <- nrow(occ)
  ev <- a$event$data
  with_events <- !is.null(ev)
  if (!"scientificName" %in% names(occ)) dwca_abort("The archive's occurrences have no `scientificName`, so no taxon.")
  if (is.function(event) && with_events) {
    dwca_abort("`event` is a function, and this archive has an event file, whose events it cannot name: give the ",
               "terms that name one.")
  }
  of_events <- function(term) if (with_events) dwca_value(ev, term) else character()
  m <- length(of_events("eventID"))
  # an event file's own id stands for an eventID it leaves out
  ev_id <- of_events("eventID")
  if (with_events) {
    ev_id[is.na(ev_id)] <- a$event$id[is.na(ev_id)]
    ev$eventID <- ev_id
  }
  link <- if (with_events) match(a$occurrence$id, a$event$id, incomparables = NA) else rep(NA_integer_, n)
  # a parent with no record is no visit, so nothing else it says is read: its date may be a year
  parent <- of_events("parentEventID")
  parents <- parent[!is.na(parent) & !(parent == ev_id) %in% TRUE]
  if (with_events) {
    alone <- !seq_len(m) %in% link & ev_id %in% parents
    ev[alone, setdiff(names(ev), c("eventID", "parentEventID"))] <- NA_character_
  }

  own <- dwca_value(occ, "eventDate")
  frame <- of_events("eventDate")
  other <- rep(FALSE, n)
  clocks <- rep(FALSE, n)
  by_offset <- rep(FALSE, n)
  if (with_events && dates == "event") {
    d <- dwca_dates(own)
    e <- dwca_dates(frame)[link, , drop = FALSE]
    # a time is read against one written more finely at its own precision
    for (end in c("start", "end")) {
      unit <- pmax(d[[paste0(end, "_unit")]], e[[paste0(end, "_unit")]])
      d[[end]] <- dwca_floor(d[[end]], unit)
      e[[end]] <- dwca_floor(e[[end]], unit)
    }
    # by the digits, and in UTC where both say their offset: an offset can be wrong, so the two are
    # one date where either way says so, and another's only where neither lets them meet
    utc <- function(v, off) v - off * 3600
    meet <- function(from, to, e_from, e_to) (from <= e_to & to >= e_from) %in% TRUE
    match_up <- function(from, to, e_from, e_to) (from == e_from & to == e_to) %in% TRUE
    digits <- list(d$start, d$end, e$start, e$end)
    instants <- list(utc(d$start, d$offset), utc(d$end, d$offset), utc(e$start, e$offset), utc(e$end, e$offset))
    near <- do.call(meet, digits) | do.call(meet, instants)
    same <- do.call(match_up, digits) | do.call(match_up, instants)
    by_offset <- same & !do.call(match_up, digits)
    other <- !is.na(d$start) & !is.na(e$start) & !near
    across <- near & !same
    # the same digits said to be on two clocks
    clocks <- same & !do.call(match_up, instants) & (d$clock & e$clock) %in% TRUE &
      !(is.na(d$offset) & is.na(e$offset))
    if (any(across)) {
      dwca_abort(
        dwca_n(sum(across), "record is", "records are"), " dated inside their event's `eventDate` or across it, for ",
        "example ", dwca_record(occ, across), " (", own[across][1], " in ", frame[link][across][1],
        "). Where each record has its own date, read it with `dates = \"record\"`."
      )
    }
  }
  used <- link
  used[other] <- NA
  # each record's value of a term, from itself or from its event row, whichever is `first`, or else
  # the other, then the event rows' with no record. Terms that say one thing between them (a place, a
  # depth, a sample size) come from one of the two, so that no half is joined to another's half
  settle <- function(term, first) {
    from <- list(record = function(term) dwca_value(occ, term), row = function(term) of_events(term)[used])
    second <- from[[setdiff(names(from), first)]]
    first <- from[[first]]
    with <- c(Filter(function(p) term %in% p, dwca_pairs), term)[[1]]
    whole <- Reduce(`&`, lapply(with, function(w) !is.na(first(w))))
    some <- Reduce(`|`, lapply(with, function(w) !is.na(second(w))))
    c(ifelse(whole | !some, first(term), second(term)), of_events(term)[lone])
  }
  value <- function(term) settle(term, "record")
  # what names an event is its event row's, or else the record's own, so that records which write
  # it differently stay the one event whose id they carry
  name <- function(term) dwca_plain(settle(term, "row"), term)
  unlinked <- !seq_len(m) %in% used
  only_parent <- unlinked & ev_id %in% parents
  lone <- which(unlinked & !only_parent)
  size <- n + length(lone)

  event_id <- name("eventID")
  other_id <- (dwca_value(occ, "eventID") != ev_id[used]) %in% TRUE
  # an occurrence that names no event, its event row another's or not there, is its core id's
  bare <- which(is.na(event_id[seq_len(n)]) & with_events)
  event_id[bare] <- a$occurrence$id[bare]

  if (is.function(event)) {
    visit <- event(occ)
    if (!is.character(visit) || length(visit) != n || any(is.na(visit) | !nzchar(visit))) {
      dwca_abort("`event` must return one name for each of the ", n, " records, as text, none missing or empty.")
    }
  } else {
    part <- lapply(stats::setNames(event, event), function(term) {
      if (with_events && !term %in% c(names(ev), "eventID")) {
        dwca_abort("The archive has no `", term, "` in its event file, so an event with no record could not be named ",
                   "by it: name other terms in `event`.")
      }
      if (!with_events && !term %in% names(occ)) {
        dwca_abort("The archive's occurrences have no `", term, "`: name another term, or give a function of them, ",
                   "in `event`.")
      }
      v <- if (term == "eventID") event_id else name(term)
      gone <- is.na(v)
      if (any(gone)) {
        what <- if (any(gone[seq_len(n)])) c("record has", "records have") else c("event has", "events have")
        dwca_abort(dwca_n(sum(gone), what[1], what[2]), " no `", term, "`, so which event each is of is not known: ",
                   "name ", if (with_events) "other terms" else "another term, or give a function of the occurrences,",
                   " in `event`.")
      }
      v
    })
    if ("eventDate" %in% event) {
      rest <- part[setdiff(event, "eventDate")]
      group <- if (length(rest)) records_key(rest, names(rest)) else rep(1L, size)
      given <- function(text) {
        # what is no offset is for `dwca_offset_read()` to refuse
        if (!is.numeric(utc_offset)) return(rep(NA_real_, size))
        if (is.null(names(utc_offset))) return(rep(utc_offset[1], size))
        part$eventDate <- text
        unname(utc_offset[match(do.call(paste, c(unname(part), sep = ":")), names(utc_offset))])
      }
      part$eventDate <- dwca_date_name(part$eventDate, group, is.na(c(used, lone)), event_id, dates, given)
    }
    visit <- if (size) do.call(paste, c(unname(part), sep = ":")) else character()
    if (length(part) > 1L) {
      each <- records_key(part, seq_along(part))
      two <- dwca_one(each, match(visit, unique(visit)), length(unique(visit)))$two
      if (length(two)) dwca_abort("`event` gives two events one name, their terms joined: ", unique(visit)[two[1]], ".")
    }
    split <- dwca_one(visit[seq_len(n)], used, m)$two
    if (length(split)) {
      dwca_abort(dwca_n(length(split), "event row has", "event rows have"), " records that `event` gives different ",
                 "names, for example ", ev_id[split[1]], ": name it by terms its event file fills.")
    }
  }
  # the caller's offset says the digits are the clock's, so they alone can agree
  by_offset <- by_offset & !is.null(utc_offset) &
    (is.null(names(utc_offset)) | visit[seq_len(n)] %in% names(utc_offset))
  if (any(by_offset)) {
    dwca_abort(
      dwca_n(sum(by_offset), "record and its event row agree", "records and their event rows agree"), " on a time ",
      "only by the offsets they are written with, which `utc_offset` sets aside, for example ",
      dwca_record(occ, by_offset), " (", own[by_offset][1], " and ", frame[link][by_offset][1],
      "): leave `utc_offset` out for that event."
    )
  }

  place <- lapply(stats::setNames(site, site), function(term) {
    if (!term %in% c(names(occ), names(ev), "eventID")) dwca_abort("The archive has no `", term, "`, named in `site`.")
    if (term == "eventID") event_id else dwca_plain(value(term), term)
  })

  record <- seq_len(size) <= n
  pad <- function(v, with) c(v, rep(with, length(lone)))
  count <- dwca_count(occ)
  line <- data.frame(
    row = seq_len(size), record = record, visit = visit, eventID = event_id, event_row = c(used, lone),
    other_date = pad(other, FALSE), other_id = pad(other_id, FALSE), clocks = pad(clocks, FALSE),
    own = pad(own, NA), frame = c(frame[used], frame[lone]),
    longitude = dwca_num(value("decimalLongitude"), "decimalLongitude"),
    latitude = dwca_num(value("decimalLatitude"), "decimalLatitude"),
    depth_min_m = dwca_num(value("minimumDepthInMeters"), "minimumDepthInMeters"),
    depth_max_m = dwca_num(value("maximumDepthInMeters"), "maximumDepthInMeters"), locality = value("locality"),
    sampling_protocol = value("samplingProtocol"), size_value = value("sampleSizeValue"),
    size_unit = value("sampleSizeUnit"), occurrenceID = pad(dwca_value(occ, "occurrenceID"), NA),
    taxon = pad(occ$scientificName, NA), count = pad(count, NA), absent = pad(dwca_absent(occ, count), NA),
    zero = pad(dwca_zero(occ, count), NA),
    stringsAsFactors = FALSE
  )
  if (!is.null(site)) {
    line$place <- do.call(paste, c(unname(place), sep = ":"))
    line$place[Reduce(`|`, lapply(place, is.na))] <- NA
    two <- dwca_one(records_key(place, site), match(line$place, unique(line$place), incomparables = NA),
                    length(unique(line$place)))$two
    if (length(two)) {
      dwca_abort("`site` gives two places one name, their terms joined: ", unique(line$place)[two[1]], ".")
    }
  }
  list(line = line, parent = ev_id[only_parent],
       event_time = sum(!is.na(dwca_value(occ, "eventTime"))) + sum(!is.na(of_events("eventTime"))))
}

# The first of the occurrences `which` picks, as a message names it: its occurrenceID, or its row.
dwca_record <- function(occ, which) {
  i <- which(which)[1]
  id <- dwca_value(occ, "occurrenceID")[i]
  if (is.na(id)) paste("row", i) else id
}

# How many animals each occurrence is of: its individualCount, or its organismQuantity where that
# counts individuals.
dwca_count <- function(occ) {
  type <- tolower(dwca_value(occ, "organismQuantityType"))
  quantity <- dwca_value(occ, "organismQuantity")
  quantity[!type %in% "individuals"] <- NA
  count <- dwca_num(dwca_value(occ, "individualCount"), "individualCount", 0)
  quantity <- dwca_num(quantity, "organismQuantity", 0)
  odd <- ((count == 0) != (quantity == 0)) %in% TRUE
  if (any(odd)) {
    dwca_abort(dwca_n(sum(odd), "record has", "records have"), " an `individualCount` and an `organismQuantity` of ",
               "individuals that are 0 and above 0, for example ", dwca_record(occ, odd), " (", count[odd][1], " and ",
               quantity[odd][1], "): which is right is not known.")
  }
  ifelse(is.na(count), quantity, count)
}

# Whether each occurrence has a quantity of 0 that is not a count of individuals (a cover, a density),
# and no status to say what it means: read as a detection, and counted.
dwca_zero <- function(occ, count) {
  quantity <- suppressWarnings(as.numeric(dwca_value(occ, "organismQuantity")))
  quantity %in% 0 & is.na(count) & is.na(dwca_value(occ, "occurrenceStatus"))
}

# Whether each occurrence is an absence: its status says so, or its count is 0. An empty status is
# `present`, as Darwin Core has it.
dwca_absent <- function(occ, count) {
  status <- dwca_value(occ, "occurrenceStatus")
  odd <- !is.na(status) & !tolower(status) %in% c("present", "absent")
  if (any(odd)) {
    dwca_abort(dwca_n(sum(odd), "record has", "records have"), " an `occurrenceStatus` that is neither present nor ",
               "absent, for example '", status[odd][1], "'.")
  }
  absent <- tolower(status) %in% "absent"
  both <- absent & (count > 0) %in% TRUE
  if (any(both)) {
    dwca_abort(dwca_n(sum(both), "record is", "records are"), " absent with a count above 0, for example ",
               dwca_record(occ, both), ".")
  }
  absent | count %in% 0
}

# When each event was, in seconds on the clock it was written on, with that clock's offset from
# UTC (`offset`, as the caller gives it or else as written), whether any of its dates holds a clock
# time, and, where each record has its own date, each line's instant.
dwca_when <- function(line, k, visit, dates, offset) {
  n <- length(visit)
  own <- dwca_dates(line$own)
  frame <- dwca_dates(line$frame)
  text <- ifelse(is.na(line$frame), line$own, line$frame)
  if (dates == "event") {
    d <- frame
    d[is.na(line$frame), ] <- own[is.na(line$frame), ]
    used <- list(d)
  } else {
    used <- list(own, frame)
  }
  # the clocks an event's times are on, where the caller does not say: a date with no time is on none
  clock <- do.call(rbind, lapply(used, function(d) data.frame(k = k, d)[d$clock %in% TRUE, , drop = FALSE]))
  said <- ifelse(is.na(clock$offset), "none", as.character(clock$offset))
  mixed <- setdiff(c(dwca_one(said, clock$k, n)$two, clock$k[clock$two], k[line$clocks]), which(!is.na(offset)))
  if (length(mixed)) {
    dwca_abort(
      dwca_n(length(mixed), "event holds", "events hold"), " times on more than one clock, for example ",
      visit[min(mixed)], ": two offsets from UTC, or one beside a time with none. Give the clock they were ",
      "written on in `utc_offset`."
    )
  }
  written <- dwca_one(clock$offset, clock$k, n)$value
  offset <- ifelse(is.na(offset), as.numeric(written), offset)

  if (dates == "event") {
    span <- paste(d$start, d$end)
    span[is.na(d$start)] <- NA
    dwca_one_abort(
      dwca_one(span, k, n)$two, text, k, visit, "`eventDate`",
      paste0("Where one name stands for several events, add a term to `event`, such as \"eventDate\"; where each ",
             "record has its own date, read it with `dates = \"record\"`.")
    )
    start <- dwca_one(d$start, k, n)$value
    end <- dwca_one(d$end, k, n)$value
    time <- rep(NA_real_, nrow(line))
  } else {
    wide <- grepl("/", line$own, fixed = TRUE)
    if (any(wide)) {
      dwca_abort(dwca_n(sum(wide), "record is", "records are"), " dated by an interval, for example ",
                 dwca_line_id(line, wide), " (", line$own[wide][1], "), which is no instant: read it with ",
                 "`dates = \"event\"`.")
    }
    start <- dwca_one(frame$start, k, n)$value
    end <- dwca_one(frame$end, k, n)$value
    # each time is as wide as it is written, so one to the minute is inside, or holds, by the minute
    unit <- dwca_one(frame$end_unit, k, n)$value
    late <- ifelse(unit[k] %in% 0, own$start > end[k], own$start >= end[k] + unit[k])
    outside <- (late | own$end < dwca_floor(start[k], own$start_unit)) %in% TRUE
    if (any(outside)) {
      dwca_abort(dwca_n(sum(outside), "record is", "records are"), " dated outside ",
                 if (sum(outside) == 1) "its event's" else "their events'", " `eventDate`, for example ",
                 dwca_line_id(line, outside), " (", line$own[outside][1], " in event ", line$visit[outside][1],
                 ", dated ", line$frame[outside][1], "). An event row with one time is that long, even if it means ",
                 "when the event began.")
    }
    first <- dwca_edge(own$start, k, n, min)
    last <- dwca_edge(own$end, k, n, max)
    bare <- is.na(start)
    start[bare] <- first[bare]
    end[bare] <- last[bare]
    # and so its instant is no earlier than the event it is of, and the event no shorter than it
    time <- ifelse(own$instant %in% TRUE, pmax(own$start, start[k]), NA_real_)
    end <- pmax(end, dwca_edge(time, k, n, max), na.rm = TRUE)
  }
  list(start = start, end = end, offset = offset, clock = seq_len(n) %in% clock$k, time = time)
}

# The least or the most of each event's values, `NA` where it has none.
dwca_edge <- function(v, k, n, edge) {
  has <- !is.na(v)
  out <- rep(NA_real_, n)
  if (any(has)) {
    at <- tapply(v[has], k[has], edge)
    out[as.integer(names(at))] <- as.numeric(at)
  }
  out
}

# As `dwca_record()`, from the lines: each record's is its own row.
dwca_line_id <- function(line, which) {
  i <- which(which)[1]
  if (is.na(line$occurrenceID[i])) paste("row", line$row[i]) else line$occurrenceID[i]
}

# Where each event was: its coordinates written in full, or the terms the caller names a site by,
# or, with neither, the event itself.
dwca_where <- function(line, k, visit, site) {
  n <- length(visit)
  # written as `pk_records_fdis()` writes a point; adding 0 makes a minus zero a zero
  full <- function(v) sprintf("%.15g", v + 0)
  place <- line$place
  if (is.null(site)) {
    place <- paste(full(line$longitude), full(line$latitude), sep = "_")
    place[is.na(line$longitude) | is.na(line$latitude)] <- NA
  }
  p <- dwca_one(place, k, n)
  dwca_one_abort(p$two, place, k, visit, "place", paste0(
    "Name a site by other terms in `site`, or, where one name stands for several events, add a term to `event`."
  ))
  own <- is.na(p$value)
  clash <- own & visit %in% p$value
  if (any(clash)) {
    lacks <- if (is.null(site)) "coordinates" else paste0("`", site, "`", collapse = " or ")
    dwca_abort("Event ", visit[clash][1], " has no ", lacks, ", so it is its own site, named by its visit, and that ",
               "is another event's place: the two would be one site.")
  }
  list(site = ifelse(own, visit, p$value))
}

# Each event's sample size, where its value and its unit are both given.
dwca_effort <- function(line, k, visit) {
  n <- length(visit)
  value <- dwca_num(line$size_value, "sampleSizeValue", 0)
  half <- is.na(value) != is.na(line$size_unit)
  value[half] <- NA
  unit <- line$size_unit
  unit[half] <- NA
  size <- paste(line$size_value, unit)
  size[is.na(value)] <- NA
  dwca_one_abort(dwca_one(paste(value, unit)[!is.na(size)], k[!is.na(size)], n)$two, size, k, visit, "sample size",
                 "Where one name stands for several events, add a term to `event`.")
  whole <- dwca_one(value, k, n)$value
  list(value = whole, unit = dwca_one(unit, k, n)$value, half = length(setdiff(k[half], which(!is.na(whole)))))
}
