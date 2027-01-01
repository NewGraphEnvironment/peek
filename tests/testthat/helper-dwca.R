# Darwin Core archives written by hand to a temporary directory, for `pk_records_dwca()`: a
# `meta.xml` and the files it names. Every value is short enough to read, so each rule of the
# reader has a case whose answer is typed in the test, not computed.

# The term's full name, as `meta.xml` writes it.
dwca_uri <- function(term) {
  paste0(ifelse(term %in% "modified", "http://purl.org/dc/terms/", "http://rs.tdwg.org/dwc/terms/"), term)
}

# One table's element of `meta.xml`. `x`'s first column is the id (the core's, or the core id an
# extension's row belongs to); the rest are terms. `constant` holds terms with a value and no
# column, and `default` a value for the empty cells of a term that has one.
dwca_element <- function(tag, type, file, x, sep, quote, encoding, header, constant = NULL, default = NULL) {
  terms <- names(x)[-1]
  given <- ifelse(terms %in% names(default), paste0(" default=\"", default[terms], "\""), "")
  attr_sep <- c("\t" = "\\t")[sep]
  paste0(
    "<", tag, " encoding=\"", encoding, "\" fieldsTerminatedBy=\"", if (is.na(attr_sep)) sep else attr_sep,
    "\" linesTerminatedBy=\"\\n\" fieldsEnclosedBy=\"", if (quote == "\"") "&quot;" else quote,
    "\" ignoreHeaderLines=\"", header, "\" rowType=\"", type, "\">\n<files><location>", file,
    "</location></files>\n<", if (tag == "core") "id" else "coreid", " index=\"0\"/>\n",
    paste0("<field index=\"", seq_along(terms), "\" term=\"", dwca_uri(terms), "\"", given, "/>\n", collapse = ""),
    if (length(constant)) {
      paste0("<field default=\"", constant, "\" term=\"", dwca_uri(names(constant)), "\"/>\n", collapse = "")
    },
    "</", tag, ">\n"
  )
}

# The text of a table: its fields joined by `sep`, in `quote` where there is one.
dwca_text <- function(x, sep, quote, header) {
  cell <- function(v) {
    v <- ifelse(is.na(v), "", v)
    if (nzchar(quote)) paste0(quote, gsub(quote, paste0(quote, quote), v, fixed = TRUE), quote) else v
  }
  body <- if (nrow(x)) do.call(paste, c(unname(lapply(x, cell)), sep = sep))
  c(if (header) paste(names(x), collapse = sep), body)
}

# An archive in a new directory: an Event core with its occurrences as an extension where
# `event` is given, otherwise an Occurrence core. `meta` and `lines` change the text of
# `meta.xml` and of the occurrence file before they are written; `files` adds others.
dwca_write <- function(occurrence, event = NULL, sep = "\t", quote = "", encoding = "UTF-8", header = 1,
                       constant = NULL, default = NULL, meta = identity, lines = identity, others = "") {
  dir <- tempfile("dwca_")
  dir.create(dir)
  write <- function(v, f) {
    con <- file(file.path(dir, f), "wb")
    on.exit(close(con))
    v <- enc2utf8(v)
    if (encoding != "UTF-8") v <- iconv(v, "UTF-8", encoding)
    writeLines(v, con, useBytes = TRUE)
  }
  type <- "http://rs.tdwg.org/dwc/terms/"
  element <- function(tag, kind, f, x, ...) {
    dwca_element(tag, paste0(type, kind), f, x, sep, quote, encoding, header, ...)
  }
  if (is.null(event)) {
    body <- element("core", "Occurrence", "occurrence.txt", occurrence, constant, default)
  } else {
    body <- paste0(
      element("core", "Event", "event.txt", event),
      element("extension", "Occurrence", "occurrence.txt", occurrence, constant, default)
    )
    write(dwca_text(event, sep, quote, header), "event.txt")
  }
  write(lines(dwca_text(occurrence, sep, quote, header)), "occurrence.txt")
  text <- paste0("<archive xmlns=\"http://rs.tdwg.org/dwc/text/\" metadata=\"eml.xml\">\n", body, others, "</archive>")
  writeLines(meta(text), file.path(dir, "meta.xml"), useBytes = TRUE)
  dir
}

# `x` with values changed on the rows numbered `row`, a term it lacks added.
dwca_set <- function(x, row, ...) {
  new <- list(...)
  for (term in names(new)) {
    if (!term %in% names(x)) x[[term]] <- NA_character_
    x[[term]][row] <- new[[term]]
  }
  x
}

dwca_frame <- function(...) data.frame(..., stringsAsFactors = FALSE, check.names = FALSE)

# Three drops of a camera, each an event, on a clock 10 hours ahead of UTC:
#   A  two records of one fish (2 and 3 of them) and one of another that was absent
#   B  no record
#   C  no coordinates, and one record that names nothing
dwca_events <- function() {
  dwca_frame(
    id = c("A", "B", "C"), eventID = c("A", "B", "C"), parentEventID = NA_character_,
    eventDate = c("2020-03-01T10:00:00+10:00", "2020-03-01T12:00+10:00", "2020-03-02T09:00:00+10:00"),
    locality = c("reef", "NA", "sand"), minimumDepthInMeters = c("10", "20.5", NA),
    maximumDepthInMeters = c("12", "20.5", NA), decimalLatitude = c("-20", "-20.50", NA),
    decimalLongitude = c("150", "150", NA), samplingProtocol = "baited video",
    sampleSizeValue = c("60", NA, NA), sampleSizeUnit = c("minute", NA, NA)
  )
}
dwca_fish <- function() {
  dwca_frame(
    coreid = c("A", "A", "A", "C"), occurrenceID = c("o1", "o2", "o3", "o4"),
    scientificName = c("Pagrus auratus", "Pagrus auratus", "Carcharhinus limbatus", NA),
    individualCount = c("2", NA, NA, "1"), organismQuantity = c(NA, "3", NA, NA),
    organismQuantityType = c(NA, "individuals", NA, NA), occurrenceStatus = c("present", NA, "absent", "present")
  )
}

# Two campaigns that numbered their drops alike, in one archive whose event file keeps one row an
# id, its `Z` not true:
#   1  campaign X's row; campaign Y's drop 1 was another day
#   2  campaign X's row, with no fish; the fish under id 2 are campaign Y's, another day
#   3  no fish
#   04 - failed
dwca_campaigns <- function() {
  dwca_frame(
    id = c("1", "2", "3", "04 - failed"), eventID = c("1", "2", "3", "04 - failed"),
    eventDate = c("2021-03-09T11:05:05Z", "2021-03-09T12:10:10Z", "2021-03-10T09:20:20Z", "2021-03-10T10:30:30Z"),
    decimalLatitude = c("-34.1", "-34.2", "-34.3", "-34.4"), decimalLongitude = "114.5"
  )
}
dwca_campaigns_fish <- function() {
  dwca_frame(
    coreid = c("1", "1", "1", "2"), occurrenceID = c("X:1-a", "X:1-b", "Y:1-a", "Y:2-a"),
    eventID = c("1", "1", "1", "2"),
    eventDate = c("2021-03-09T11:05:05Z", "2021-03-09T11:05:05Z", "2020-10-02T08:08:08Z", "2020-10-01T09:09:09Z"),
    decimalLatitude = c("-34.1", "-34.1", "-34.6", "-34.7"), decimalLongitude = "114.5",
    scientificName = "Ophthalmolepis lineolatus", organismQuantity = c("1", "2", "4", "1"),
    organismQuantityType = "individuals", occurrenceStatus = "present"
  )
}
read_campaigns <- function(...) {
  pk_records_dwca(
    dwca_write(dwca_campaigns_fish(), dwca_campaigns()), survey = "campaigns", event = c("eventID", "eventDate"), ...
  )
}

# Records with no event file and no `eventID`: the drop is in `occurrenceID`, and each record has
# its own instant. Drop 7_1 is on a clock 9.5 hours ahead of UTC, and SR_D18_2 says none.
dwca_instants <- function() {
  dwca_frame(
    id = c("7_1_1", "7_1_2", "7_1_3", "7_1_4", "SR_D18_2_1"),
    occurrenceID = c("7_1_1", "7_1_2", "7_1_3", "7_1_4", "SR_D18_2_1"),
    eventDate = c("2004-04-27T09:43:02+9:30", "2004-04-27T09:27:38+9:30", "2004-04-27T09:43:02+9:30",
                  "2004-04-27T09:50:00+9:30", "2005-01-02T07:00:00"),
    decimalLatitude = c(rep("-12.5", 4), "-18.84581"), decimalLongitude = c(rep("130.9", 4), "146.66732"),
    scientificName = c("Echeneis naucrates", "Echeneis naucrates", "Echeneis naucrates", "Decapterus russelli",
                       "Decapterus russelli"),
    organismQuantity = c("1", "2", "3", "4", "5"), organismQuantityType = "individuals", occurrenceStatus = "present"
  )
}
dwca_drop <- function(o) sub("_[^_]+$", "", o$occurrenceID)

read_dwca <- function(occurrence = dwca_fish(), event = dwca_events(), ..., write = list()) {
  pk_records_dwca(do.call(dwca_write, c(list(occurrence, event), write)), survey = "dwca", ...)
}
read_instants <- function(occurrence = dwca_instants(), ..., event = dwca_drop, dates = "record", write = list()) {
  pk_records_dwca(do.call(dwca_write, c(list(occurrence), write)), survey = "dwca", event = event, dates = dates, ...)
}
dwca_check <- function(x, id) {
  ch <- attr(x, "checks")
  ch[ch$id == id, , drop = FALSE]
}
