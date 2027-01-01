# Reading a Darwin Core archive (peek#28): what its `meta.xml` says of each file, the files
# themselves held to it, the dates, and the checks. `pk_records_dwca()` (R/pk_records_dwca.R)
# maps what is read here to the detection-record table.
#
# `meta.xml` is followed, never guessed at: the separator, quote, encoding, header lines and
# column of each term are its, and a file that is not what it says stops the read.

# Stop with one message.
dwca_abort <- function(...) chk::abort_chk(..., tidy = FALSE)

# xml2 is suggested, and read here alone.
dwca_xml2_installed <- function() requireNamespace("xml2", quietly = TRUE)

# A count and its noun, in the number that fits it: "1 record has", "2 records have".
dwca_n <- function(n, one, many) paste(wi_f0(n), if (n == 1) one else many)

# The last part of a term's or a row type's address: `eventID` of
# `http://rs.tdwg.org/dwc/terms/eventID`.
dwca_local <- function(uri) sub("^.*[/#]", "", uri)

# What `meta.xml` says: a list with the core first, then the extensions, each a table's `type`,
# `files`, `encoding`, `sep`, `quote`, `lines`, `header` (lines to pass over), `id` (the column of
# its id, from 1) and `terms` (a row for each term: its name, column and default).
dwca_meta_read <- function(dir) {
  f <- file.path(dir, "meta.xml")
  if (!file.exists(f)) dwca_abort("The archive has no meta.xml, which says what its files hold: ", dir, ".")
  if (!dwca_xml2_installed()) {
    dwca_abort("Reading a Darwin Core archive needs the package xml2, for its meta.xml: install.packages(\"xml2\").")
  }
  bad <- function(...) dwca_abort("The archive's meta.xml could not be read: ", ..., ".")
  doc <- tryCatch(xml2::read_xml(f), error = function(e) bad(conditionMessage(e)))
  # by local name, since the namespace may be the default or have a prefix
  within <- function(node, name) {
    xml2::xml_find_all(node, paste0("./*[", paste0("local-name()='", name, "'", collapse = " or "), "]"))
  }
  one <- function(node, extension) {
    # an extension the reader does not read need not be one it could
    type <- dwca_local(xml2::xml_attr(node, "rowType"))
    if (extension && !type %in% "Occurrence") {
      return(list(type = type, files = xml2::xml_text(within(within(node, "files"), "location"), trim = TRUE)))
    }
    # an attribute left out has the value the standard gives it
    get <- function(name, otherwise) {
      v <- xml2::xml_attr(node, name)
      if (is.na(v)) v <- otherwise
      for (esc in list(c("\\t", "\t"), c("\\n", "\n"), c("\\r", "\r"))) v <- gsub(esc[1], esc[2], v, fixed = TRUE)
      v
    }
    column <- function(v) {
      if (any(!is.na(v) & !grepl("^[0-9]{1,6}$", v))) bad("an index is not a whole number")
      as.integer(v) + 1L
    }
    files <- xml2::xml_text(within(within(node, "files"), "location"), trim = TRUE)
    field <- within(node, "field")
    terms <- data.frame(
      uri = xml2::xml_attr(field, "term"), column = column(xml2::xml_attr(field, "index")),
      default = xml2::xml_attr(field, "default"), stringsAsFactors = FALSE
    )
    if (anyNA(terms$uri)) bad("a field names no term")
    # Darwin Core's terms go by their short name, and another vocabulary's by its whole address, since
    # it can use the same name for something else
    terms$term <- ifelse(grepl("/dwc/terms/", terms$uri, fixed = TRUE), dwca_local(terms$uri), terms$uri)
    if (anyDuplicated(terms$term)) bad("it gives a term twice in one file: ", terms$term[duplicated(terms$term)][1])
    header <- get("ignoreHeaderLines", "0")
    if (!grepl("^[0-9]{1,6}$", header)) bad("its ignoreHeaderLines is not a whole number")
    sep <- get("fieldsTerminatedBy", ",")
    quote <- get("fieldsEnclosedBy", "\"")
    if (nchar(sep, "bytes") != 1L) bad("its fieldsTerminatedBy is not one character: '", sep, "'")
    if (nchar(quote, "bytes") > 1L) bad("its fieldsEnclosedBy is not one character: '", quote, "'")
    # the dates are read as year, month and day, the standard's own form
    format <- get("dateFormat", "YYYY-MM-DD")
    if (!grepl("^(YYYY-MM-DD.*)?$", toupper(format))) bad("it writes dates as ", format, ", not as YYYY-MM-DD")
    lines <- get("linesTerminatedBy", "\n")
    if (!lines %in% c("\n", "\r\n", "\r")) bad("its linesTerminatedBy is no line end")
    id <- column(xml2::xml_attr(within(node, c("id", "coreid")), "index"))
    list(
      type = dwca_local(get("rowType", "")), files = files, encoding = get("encoding", "UTF-8"), sep = sep,
      quote = quote, lines = lines, header = as.integer(header), id = if (length(id)) id[1] else NA_integer_,
      terms = terms
    )
  }
  core <- within(doc, "core")
  if (length(core) != 1L) bad("it has ", length(core), " cores, where an archive has one")
  c(list(one(core[[1]], FALSE)), lapply(within(doc, "extension"), one, extension = TRUE))
}

# One of the archive's files as text columns, one row a record, every line accounted for on the
# file's own bytes before read.table() sees them, as `wi_csv_read()` does (R/records-wi.R says
# why): the text is cut into records where its quotes balance, each record holds to the grammar
# of its fields, and every record has one number of fields, which reaches the last column
# `meta.xml` names. A file whose fields have no quotes is cut at its line ends, and a quote in it
# is text.
dwca_file_read <- function(f, s) {
  bad <- function(...) dwca_abort("The archive's ", basename(f), " could not be read: ", ..., ".")
  bytes <- readBin(f, "raw", n = file.size(f))
  if (!length(bytes)) bad("it is empty")
  if (!toupper(s$encoding) %in% c("UTF-8", "UTF8")) {
    bytes <- tryCatch(
      suppressWarnings(iconv(list(bytes), s$encoding, "UTF-8", toRaw = TRUE)[[1]]), error = function(e) NULL
    )
    if (is.null(bytes)) bad("it is not text in ", s$encoding, ", the encoding meta.xml gives")
  }
  if (any(bytes == as.raw(0L))) bad("it holds a NUL byte")
  if (identical(bytes[1:3], as.raw(c(0xef, 0xbb, 0xbf)))) bytes <- bytes[-(1:3)]
  # a file said to end its lines "\n" may end them "\r\n"
  end <- if (s$lines == "\r") "\r" else "\n"
  lines <- strsplit(rawToChar(bytes), end, fixed = TRUE, useBytes = TRUE)[[1]]
  if (end == "\n") lines <- sub("\r$", "", lines, useBytes = TRUE)
  if (!all(validUTF8(lines))) bad(dwca_n(sum(!validUTF8(lines)), "line is", "lines are"), " not UTF-8 text")
  size <- function(v) nchar(v, type = "bytes")
  count <- function(v, char) size(v) - size(gsub(char, "", v, fixed = TRUE, useBytes = TRUE))
  # a line end of the other kind outside quotes is a file cut in the wrong places, and in a header it
  # would take the records it holds with it
  whole <- function(v) {
    if (any(count(v, if (end == "\n") "\r" else "\n") > 0)) bad("its lines do not end as meta.xml says they do")
  }
  passed <- seq_along(lines) <= s$header
  whole(lines[passed])
  lines <- lines[!passed]
  need <- max(c(1L, s$id, s$terms$column), na.rm = TRUE)
  if (!length(lines)) return(stats::setNames(rep(list(character()), need), paste0("V", seq_len(need))))
  rec <- lines
  unquoted <- rec
  if (nzchar(s$quote)) {
    open <- cumsum(count(lines, s$quote)) %% 2 == 1
    record <- cumsum(c(TRUE, !open[-length(open)]))
    multi <- duplicated(record) | duplicated(record, fromLast = TRUE)
    rec <- lines[!duplicated(record)]
    if (any(multi)) {
      joined <- vapply(split(lines[multi], record[multi]), paste, "", collapse = "\n")
      rec[as.integer(names(joined))] <- joined
    }
    # by their byte, so a separator with a meaning in a pattern is itself
    q <- sprintf("\\x%02x", as.integer(charToRaw(s$quote)))
    b <- sprintf("\\x%02x", as.integer(charToRaw(s$sep)))
    # the quoted form first: a possessive match does not come back to try it
    field <- paste0("(?:", q, "(?:[^", q, "]|", q, q, ")*+", q, "|[^", q, b, "]*+)")
    shape <- grepl(paste0("^", field, "(?:", b, field, ")*+$"), rec, perl = TRUE, useBytes = TRUE)
    if (!all(shape)) {
      bad(dwca_n(sum(!shape), "record holds", "records hold"), " a quote that is neither around a field nor doubled ",
          "inside one")
    }
    unquoted <- gsub(paste0(q, "(?:[^", q, "]|", q, q, ")*+", q), "", rec, perl = TRUE, useBytes = TRUE)
  }
  whole(unquoted)
  n_fields <- 1L + count(unquoted, s$sep)
  off <- n_fields != n_fields[1]
  if (any(off)) {
    bad(dwca_n(sum(off), "record has", "records have"), " a different number of fields from the first")
  }
  if (n_fields[1] < need) bad("meta.xml names column ", need, " and it has ", n_fields[1])
  src <- tempfile(fileext = ".txt")
  on.exit(unlink(src), add = TRUE)
  con <- file(src, "wb")
  writeLines(rec, con, useBytes = TRUE)
  close(con)
  out <- tryCatch(
    withCallingHandlers(
      utils::read.table(
        src, sep = s$sep, quote = s$quote, header = FALSE, colClasses = "character", na.strings = character(),
        col.names = paste0("V", seq_len(n_fields[1])), comment.char = "", fill = FALSE, encoding = "UTF-8",
        blank.lines.skip = FALSE, stringsAsFactors = FALSE
      ),
      # no input is known to reach these once the shape above holds; either still stops
      warning = function(w) stop(conditionMessage(w), call. = FALSE)
    ),
    error = function(e) bad(conditionMessage(e))
  )
  if (nrow(out) != length(rec)) bad(nrow(out), " rows read from ", length(rec), " records")
  as.list(out)
}

# A table of the archive: `data`, one text column a term, and `id`, the id each row has or the
# core's it belongs to. A value is trimmed of surrounding white space, and nothing, or the text
# "NA" a program wrote for it, is `NA`, but for an `occurrenceStatus`, where "NA" may be a status
# not known and is left for the reader to refuse.
dwca_table_read <- function(dir, s) {
  if (!length(s$files)) dwca_abort("The archive's meta.xml names no file for its ", s$type, " table.")
  for (f in s$files) {
    if (grepl("^(/|~|[A-Za-z][A-Za-z0-9+.-]*:)|(^|[/\\\\])[.][.]([/\\\\]|$)", f)) {
      dwca_abort("The archive's meta.xml names a file outside the archive: ", f, ".")
    }
    if (!file.exists(file.path(dir, f))) dwca_abort("The archive has no ", f, ", which its meta.xml names: ", dir, ".")
  }
  parts <- lapply(file.path(dir, s$files), dwca_file_read, s = s)
  cells <- function(i) unlist(lapply(parts, `[[`, i), use.names = FALSE)
  clean <- function(v, keep_na = FALSE) {
    u <- unique(v)
    w <- wi_trim(u)
    if (!keep_na) w[w %in% "NA"] <- NA
    w[match(v, u)]
  }
  n <- sum(vapply(parts, function(p) length(p[[1]]), 1L))
  t <- s$terms[!is.na(s$terms$column) | !is.na(s$terms$default), , drop = FALSE]
  data <- lapply(seq_len(nrow(t)), function(i) {
    status <- t$term[i] == "occurrenceStatus"
    v <- if (is.na(t$column[i])) rep(NA_character_, n) else clean(cells(t$column[i]), status)
    if (!is.na(t$default[i])) v[is.na(v)] <- clean(t$default[i], status)
    v
  })
  names(data) <- t$term
  data <- structure(data, class = "data.frame", row.names = .set_row_names(n))
  list(data = data, id = if (is.na(s$id)) rep(NA_character_, n) else clean(cells(s$id)))
}

# The archive's events (`NULL` where its core is the occurrences) and occurrences, and the files
# it holds that are not read.
dwca_read <- function(dir) {
  meta <- dwca_meta_read(dir)
  type <- vapply(meta, `[[`, "", "type")
  if (!type[1] %in% c("Event", "Occurrence")) {
    dwca_abort("The archive's core is ", if (nzchar(type[1])) type[1] else "of no type", ", and the reader takes an ",
               "archive of events or of occurrences.")
  }
  occ <- which(type == "Occurrence")
  if (length(occ) != 1L) {
    dwca_abort("The archive has ", if (length(occ)) "more than one" else "no", " table of occurrences, so what its ",
               "events found is not in it.")
  }
  if (type[1] == "Event" && anyNA(c(meta[[1]]$id, meta[[occ]]$id))) {
    dwca_abort("The archive's meta.xml does not say which column holds the id of its ",
               if (is.na(meta[[1]]$id)) "events" else "occurrences' events",
               ", so which event found what is not known.")
  }
  event <- if (type[1] == "Event") dwca_table_read(dir, meta[[1]])
  if (!is.null(event)) {
    twice <- unique(event$id[duplicated(event$id) & !is.na(event$id)])
    if (length(twice)) {
      dwca_abort(dwca_n(length(twice), "id of its events is", "ids of its events are"), " used more than once: ",
                 twice[1], ". An occurrence of it could be of either.")
    }
  }
  list(
    event = event, occurrence = dwca_table_read(dir, meta[[occ]]),
    others = unlist(lapply(meta[setdiff(seq_along(meta), c(1L, occ))], `[[`, "files"))
  )
}

# A term of a table, all `NA` where the table lacks it.
dwca_value <- function(data, term) if (term %in% names(data)) data[[term]] else rep(NA_character_, nrow(data))

# A term's filled values as numbers, none below `least`.
dwca_num <- function(v, term, least = -Inf) {
  out <- suppressWarnings(as.numeric(v))
  odd <- !is.na(v) & !is.finite(out)
  if (any(odd)) {
    dwca_abort(dwca_n(sum(odd), "value", "values"), " of `", term, "` is not a number, for example '", v[odd][1], "'.")
  }
  if (any(out < least, na.rm = TRUE)) {
    dwca_abort("`", term, "` is below ", least, " in ", dwca_n(sum(out < least, na.rm = TRUE), "value", "values"),
               ", for example ", v[which(out < least)[1]], ".")
  }
  out
}

# The forms of a date read: a full date, alone or with a time to the minute or the second, with no
# offset from UTC, `Z`, or `+h`, `+hh`, `+hhmm`, `+h:mm` or `+hh:mm`.
dwca_date_form <- paste0(
  "^([0-9]{4}-[0-9]{2}-[0-9]{2})",
  "(?:T([01][0-9]|2[0-3]):([0-5][0-9])(?::([0-5][0-9](?:[.][0-9]+)?))?",
  "(Z|[+-][0-9]{2}[0-5][0-9]|[+-][0-9]{1,2}(?::[0-5][0-9])?)?)?$"
)

# `eventDate` read: a row a value, with `start` and `end` as seconds on the clock the digits were
# written on, `instant` (one time, not a date or an interval), `clock` (it holds a clock time),
# `offset` (the hours that clock is said to be ahead of UTC, `NA` where not said), `two` (the two ends
# of an interval on different clocks), `wide` (an interval), `start_unit` and `end_unit` (the seconds each
# end is written to: 60 for the minute, 1 for the second or a date alone, 0 for a fraction of a second),
# and the time each end could be, as finely as it is written: from `first` to `first_to`, and from `last`
# to `last_to`, a date alone its whole day.
# A date alone runs to its last second. Any filled value of another form stops the read, and so does
# one that ends before it starts.
dwca_dates <- function(v) {
  u <- unique(v[!is.na(v)])
  part <- function(w) {
    m <- regmatches(w, regexec(dwca_date_form, w, perl = TRUE))
    m <- do.call(rbind, lapply(m, function(p) if (length(p)) p else rep(NA_character_, 6L)))
    if (is.null(m)) m <- matrix(NA_character_, 0L, 6L)
    # as.Date() is `NA` for a date the calendar lacks
    day <- as.numeric(as.Date(m[, 2], format = "%Y-%m-%d")) * 86400
    clock <- !is.na(m[, 3]) & nzchar(m[, 3])
    num <- function(x) ifelse(is.na(x) | !nzchar(x), 0, suppressWarnings(as.numeric(x)))
    at <- day + ifelse(clock, num(m[, 3]) * 3600 + num(m[, 4]) * 60 + num(m[, 5]), 0)
    zone <- m[, 6]
    digits <- gsub("[^0-9]", "", zone)
    long <- nchar(digits) > 2L
    hours <- num(ifelse(long, substr(digits, 1L, nchar(digits) - 2L), digits)) +
      num(ifelse(long, substr(digits, nchar(digits) - 1L, nchar(digits)), "")) / 60
    offset <- ifelse(is.na(zone) | !nzchar(zone), NA_real_, ifelse(substr(zone, 1L, 1L) == "-", -hours, hours))
    far <- !is.na(offset) & (offset < records_offset_range[1] | offset > records_offset_range[2])
    unit <- ifelse(clock & !nzchar(m[, 5]), 60, ifelse(grepl(".", m[, 5], fixed = TRUE), 0, 1))
    list(ok = !is.na(at) & !far, unit = unit, could = at + ifelse(clock, pmax(unit, 1e-6), 86400), from = at,
         to = at + ifelse(clock, 0, 86399), clock = clock, offset = offset)
  }
  ends <- strsplit(u, "/", fixed = TRUE)
  n_ends <- lengths(ends)
  # strsplit() drops an empty last part, so an interval with no end reads as one date
  n_ends[grepl("/$", u)] <- 0L
  a <- part(vapply(ends, `[`, "", 1L))
  b <- part(vapply(ends, function(e) e[length(e)], ""))
  ok <- a$ok & b$ok & n_ends %in% 1:2
  k <- match(v, u)
  if (!all(ok)) {
    n <- sum(!ok[k], na.rm = TRUE)
    dwca_abort(
      dwca_n(n, "value of `eventDate` is", "values of `eventDate` are"), " not a date the reader reads, for example '",
      u[!ok][1], "'. It reads 2020-03-01, 2020-03-01T10:20 and 2020-03-01T10:20:30, a time with Z or an offset from ",
      "UTC after it (+10, +9:30, +0930) or with none, and two of these joined by /."
    )
  }
  two <- a$clock & b$clock & !(a$offset == b$offset | (is.na(a$offset) & is.na(b$offset))) %in% TRUE
  offset <- ifelse(a$clock, a$offset, b$offset)
  back <- b$to < a$from
  if (any(back)) {
    dwca_abort(dwca_n(sum(back[k], na.rm = TRUE), "value of `eventDate` ends before it starts",
                      "values of `eventDate` end before they start"), ", for example '", u[back][1], "'.")
  }
  data.frame(
    start = a$from[k], end = b$to[k], instant = (a$clock & n_ends == 1L)[k], clock = (a$clock | b$clock)[k],
    offset = offset[k], two = (two %in% TRUE)[k], wide = (n_ends == 2L)[k],
    start_unit = a$unit[k], end_unit = b$unit[k], first = a$from[k], first_to = a$could[k], last = b$from[k],
    last_to = b$could[k]
  )
}

# Seconds taken down to a whole number of `unit`, and as they are where that is 0.
dwca_floor <- function(v, unit) ifelse(unit %in% c(NA, 0), v, v %/% unit * unit)

# The `eventDate` that names each event, where it is part of the name. Within a `group`, the events
# alike in the rest of the name, dates of the same digits or of one instant are one date, its first
# spelling; whether they are on one clock is for `dwca_when()`. Two others that could be one time, one
# of them written less finely or inside the other, might be one event split, so the read stops, unless
# each has its own row in an event file (`free` is where a date has none). Two intervals could be one
# where both their ends could. With each record's own date, two records' times may be close and two, so
# only a record and a row are compared. `given(text)` is the offset the caller gives the event those
# dates name, `NA` where none: the digits are then that clock's, whatever offset they are written with.
dwca_date_name <- function(text, group, free, event_id, dates, given) {
  d <- dwca_dates(text)
  n <- length(text)
  join <- function(label, s) {
    v <- ifelse(is.na(s), paste("alone", seq_len(n)), paste(group, d$start - s, d$end - s))
    stats::ave(label, match(v, unique(v)), FUN = min)
  }
  none <- rep(0, n)
  label <- join(seq_len(n), none)
  said <- given(text[label])
  hours <- ifelse(is.na(said), d$offset, said) * 3600
  repeat {
    was <- label
    label <- join(join(label, hours), none)
    if (identical(label, was)) break
  }
  # the event would be put on the caller's clock whole, with the digits that are not that clock's
  moved <- which(d$start != d$start[label] & !(is.na(said) & is.na(said[label])))
  if (length(moved)) {
    dwca_abort("One event, ", event_id[moved[1]], ", is dated ", text[label][moved[1]], " and ", text[moved[1]],
               ", one time by their offsets, and `utc_offset` gives the clock of one of them: leave it out for that ",
               "event, or write its date one way.")
  }
  # stop where `x` and one of `y`, both in one group, are two dates whose spans meet and `also` holds
  apart <- function(x, y, from, to, also) {
    y <- y[order(from[y])]
    if (!length(y)) return(invisible())
    # no span of `y` is longer than a day, so those that could meet each are a run of `y`
    first <- findInterval(from[x] - 86401, from[y]) + 1L
    last <- findInterval(to[x], from[y], left.open = TRUE)
    for (i in which(last >= first)) {
      near <- y[first[i]:last[i]]
      near <- near[to[near] > from[x[i]] & label[near] != label[x[i]] & also(near, x[i])]
      near <- near[if (dates == "event") free[near] | free[x[i]] else free[near] != free[x[i]]]
      if (length(near)) {
        dwca_abort("Two names may be one event, ", event_id[x[i]], ", dated ", text[x[i]], " and ", text[near[1]],
                   ": which is not known. Name an event by other terms in `event`, or write its date one way.")
      }
    }
  }
  for (s in list(none, hours)) {
    at <- lapply(d[c("first", "first_to", "last", "last_to")], function(v) v - s)
    i <- which(!is.na(at$first) & !duplicated(paste(label, at$first, at$first_to, at$last, at$last_to, free)))
    for (g in split(i, group[i])) {
      if (length(unique(label[g])) == 1L) next
      apart(g, g[!d$wide[g]], at$first, at$last_to, function(y, x) TRUE)
      apart(g[d$wide[g]], g[d$wide[g]], at$first, at$first_to,
            function(y, x) at$last[y] < at$last_to[x] & at$last_to[y] > at$last[x])
    }
  }
  text[label]
}

# The terms that say one thing between them, and those whose values are numbers.
dwca_pairs <- list(c("decimalLongitude", "decimalLatitude"), c("minimumDepthInMeters", "maximumDepthInMeters"),
                   c("sampleSizeValue", "sampleSizeUnit"))
dwca_numbers <- c(dwca_pairs[[1]], dwca_pairs[[2]], "sampleSizeValue", "year", "month", "day", "startDayOfYear",
                  "endDayOfYear")

# A term's values as a name holds them: one number is one name, however it is written, and what is no
# number is as it is. Adding 0 makes a minus zero a zero.
dwca_plain <- function(v, term) {
  if (!term %in% dwca_numbers) return(v)
  number <- suppressWarnings(as.numeric(v))
  ifelse(is.finite(number), sprintf("%.15g", number + 0), v)
}

# What the rows of each event say: for the value `v` of rows in events `k` of `n`, the first
# filled one of each event, and the events whose rows hold two.
dwca_one <- function(v, k, n) {
  has <- !is.na(v) & !is.na(k)
  first <- v[has][match(seq_len(n), k[has])]
  list(value = first, two = sort(unique(k[has][v[has] != first[k[has]]])))
}

# Stop where an event holds two of something, naming one event and its two values.
dwca_one_abort <- function(two, v, k, visit, what, then) {
  if (!length(two)) return(invisible())
  shown <- unique(v[k %in% two[1] & !is.na(v)])[1:2]
  dwca_abort(dwca_n(length(two), "event holds", "events hold"), " more than one ", what, ", for example ",
             visit[two[1]], " (", shown[1], " and ", shown[2], "). ", then)
}

# The offset from UTC the caller gives each event of `visit`, in hours, `NA` where none is given.
# One number is every event's; a vector is named by event (`known` holds them all, those left out
# by `drop` too) and is those events' alone.
dwca_offset_read <- function(utc_offset, known, visit) {
  if (is.null(utc_offset)) return(rep(NA_real_, length(visit)))
  if (!is.numeric(utc_offset) || !length(utc_offset) || any(!is.finite(utc_offset))) {
    dwca_abort("`utc_offset` must be hours from UTC: one number, or numbers named by event, none missing.")
  }
  out <- utc_offset < records_offset_range[1] | utc_offset > records_offset_range[2]
  if (any(out)) {
    dwca_abort("`utc_offset` must lie from ", records_offset_range[1], " to ", records_offset_range[2],
               " hours, the offsets clocks are set to; it holds ", utc_offset[out][1], ".")
  }
  nm <- names(utc_offset)
  if (is.null(nm)) {
    if (length(utc_offset) > 1L) {
      dwca_abort("`utc_offset` holds ", length(utc_offset), " numbers with no names: give one number, or numbers ",
                 "named by event.")
    }
    return(rep(as.numeric(utc_offset), length(visit)))
  }
  if (anyDuplicated(nm)) dwca_abort("`utc_offset` names an event twice: ", nm[duplicated(nm)][1], ".")
  odd <- nm[!nm %in% known]
  if (length(odd)) dwca_abort("`utc_offset` names an event the archive lacks: ", odd[1], ".")
  unname(as.numeric(utc_offset[match(visit, nm)]))
}

# The checks: what the read did and what it found, a row each, as `pk_records_wi()` gives them.
# `r` holds what the reader counted.
dwca_checks <- function(r) {
  rows <- list()
  add <- function(id, check, value, n, verdict = if (n > 0) "found" else "pass") {
    group <- c(read = "read", time = "time", rec = "records")[[sub("_.*$", "", id)]]
    rows[[length(rows) + 1L]] <<- data.frame(
      id = id, group = group, check = check, value = as.character(value), verdict = verdict, n = as.numeric(n),
      stringsAsFactors = FALSE
    )
  }
  of <- function(n, all, what) paste(wi_f0(n), "of", wi_f0(all), what)
  some <- function(v) if (length(v)) paste0(": ", paste(utils::head(v, 5), collapse = ", ")) else ""
  e <- r$events
  add("read_rows", "rows read: occurrences / events",
      paste(wi_f0(r$rows_occurrence), "/", if (r$core_event) wi_f0(r$rows_event) else "no event file"),
      r$rows_occurrence, "info")
  add("read_extensions", "files of the archive that are not read", paste0(length(r$others), some(r$others)),
      length(r$others), "info")
  add("read_event_time", "values of eventTime, which is not read: an event's time is its eventDate's",
      wi_f0(r$event_time), r$event_time)

  undated <- is.na(e$start)
  add("time_no_date", "events with no date", paste0(of(sum(undated), nrow(e), "events"), some(e$visit[undated])),
      sum(undated))
  lost <- r$clock & is.na(e$utc_offset)
  add("time_utc_offset", "events dated by a clock whose offset from UTC is not given",
      paste0(of(sum(lost), nrow(e), "events"), ", ", wi_f0(sum(e$n_records[lost])), " records"), sum(lost))
  judged <- r$clock & !is.na(e$utc_offset) & !is.na(e$longitude)
  # as `pk_records_wi()` judges it: no clock is set more than about 3 hours from its place's sun
  far <- judged & abs(((e$utc_offset - e$longitude / 15) + 12) %% 24 - 12) > 4
  add("time_offset_longitude", "events whose offset is more than 4 hours from longitude / 15 (a Z that is not true?)",
      paste0(of(sum(far), sum(judged), "events with an offset and a longitude"), some(e$visit[far])), sum(far))

  add("rec_event_other_date", "records whose event row has another date, so it was not read for them",
      wi_f0(r$other_date), r$other_date)
  add("rec_event_other_id", "records whose eventID is not that of the event row whose id they carry, read as the row's",
      wi_f0(r$other_id), r$other_id)
  if (r$core_event) {
    add("rec_event_missing", "events with records and no event row of their own",
        paste0(of(length(r$missing), sum(e$n_records > 0), "events with records"), some(r$missing)),
        length(r$missing))
    add("rec_event_empty", "events the archive lists with no record",
        paste0(wi_f0(length(r$none)), ", read as ", if (r$empty == "none") "nothing seen" else "unknown", some(r$none)),
        length(r$none))
  } else {
    add("rec_event_missing", "events with records and no event row of their own", "no event file", 0, "info")
    add("rec_event_empty", "events the archive lists with no record",
        "no event file, so an event that found nothing is not in the archive", 0, "found")
  }
  add("rec_event_parent", "events with no record that are only the parent of others, left out",
      paste0(wi_f0(length(r$parent)), some(r$parent)), length(r$parent), "info")
  add("rec_drop", "events left out by `drop`", paste0(wi_f0(length(r$drop)), some(r$drop)), length(r$drop), "info")
  add("rec_no_name", "records with no scientificName, left out", wi_f0(r$no_name), r$no_name)
  add("rec_repeated_id", "records whose occurrenceID an earlier record has (written twice?)", wi_f0(r$repeated),
      r$repeated)
  add("rec_absent_merged", "records of an absence in an event that also found the taxon, set aside",
      wi_f0(r$absent_merged), r$absent_merged)
  add("rec_zero_quantity", "records read as detections whose quantity is 0, of something other than individuals",
      wi_f0(r$zero), r$zero)
  add("rec_count_unknown", "records with no count of individuals, so their event's is unknown", wi_f0(r$count_unknown),
      r$count_unknown)
  add("rec_added", "records added to another's row: one taxon in one event, or at one instant", wi_f0(r$added), r$added,
      "info")
  add("rec_effort", "events with an effort (sampleSizeValue in sampleSizeUnit)",
      paste0(of(sum(!is.na(r$effort)), nrow(e), "events"), "; ", wi_f0(r$effort_half), " with one of the two missing"),
      sum(!is.na(r$effort)), if (r$effort_half) "found" else "info")
  do.call(rbind, rows)
}
