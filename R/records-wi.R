# Reading a Wildlife Insights bundle (peek#25): the files of its public download, the values
# the reader trusts, and the fixes a caller gives. `pk_records_wi()` (R/pk_records_wi.R) maps
# what is read here to the detection-record table; its checks are in R/records-wi-checks.R.
#
# The read stops only where the table it would return would be wrong: a file missing, a
# column the mapping reads missing, a filled value that does not parse, `is_blank` disagreeing
# with the label, a `class` that is neither a taxon nor a known model code, a repeated
# deployment, a deployment with no start or end or ending before it starts, and a fix that does
# not fit the bundle. Everything else it finds is
# a row of the checks.

wi_tables <- c("projects", "cameras", "deployments", "images")

# Every column the public download was measured to write (four bundles, 2026-11, and two
# older exports), by table. A column outside these is reported, not refused: the export has
# changed, and what the mapping reads is checked separately.
wi_columns_known <- list(
  projects = c(
    "project_id", "project_name", "project_short_name", "project_objectives", "project_species",
    "project_species_individual", "project_sensor_layout", "project_sensor_layout_targeted_type",
    "project_bait_use", "project_bait_type", "project_stratification", "project_stratification_type",
    "project_sensor_method", "project_individual_animals", "project_blank_images", "project_sensor_cluster",
    "project_admin", "project_admin_email", "project_admin_organization", "country_code", "embargo",
    "initiative_id", "metadata_license", "image_license", "data_citation", "count_optional", "project_type"
  ),
  cameras = c("project_id", "camera_id", "camera_name", "make", "model", "serial_number", "year_purchased", "remarks"),
  deployments = c(
    "project_id", "deployment_id", "placename", "longitude", "latitude", "start_date", "end_date", "bait_type",
    "bait_description", "feature_type", "feature_type_methodology", "camera_id", "camera_name", "quiet_period",
    "camera_functioning", "sensor_height", "height_other", "sensor_orientation", "orientation_other",
    "plot_treatment", "plot_treatment_description", "detection_distance", "subproject_name", "subproject_design",
    "event_name", "event_description", "event_type", "recorded_by", "fuzzed", "deployment_fuzzed", "remarks"
  ),
  images = c(
    "project_id", "deployment_id", "image_id", "sequence_id", "filename", "location", "is_blank", "identified_by",
    "wi_taxon_id", "class", "order", "family", "genus", "species", "common_name", "uncertainty", "timestamp", "age",
    "sex", "animal_recognizable", "individual_id", "number_of_objects", "individual_animal_notes", "behavior",
    "highlighted", "markings", "cv_confidence", "license", "fuzzed", "deployment_fuzzed", "group_size",
    "temperature", "bounding_boxes"
  )
)

# The columns the reader reads, by table: the read stops without them.
wi_columns_read <- list(
  projects = character(),
  cameras = c("camera_id", "model"),
  deployments = c(
    "deployment_id", "placename", "longitude", "latitude", "start_date", "end_date", "feature_type", "camera_id",
    "event_name", "fuzzed"
  ),
  images = c(
    "deployment_id", "image_id", "filename", "is_blank", "identified_by", "wi_taxon_id", "class", "genus",
    "species", "common_name", "timestamp", "number_of_objects"
  )
)

# The identification columns, trimmed of surrounding spaces: one bundle writes "Batch Upload "
# in `identified_by`, another three common names with a trailing space. Free text is left as
# written.
wi_label_columns <- c("identified_by", "class", "order", "family", "genus", "species", "common_name")

# The labels that mean no animal was seen: an empty frame, and the two ways Wildlife
# Insights' model writes that it returned nothing. In the one Wildlife Insights table with
# `is_blank` filled that was read, it is 1 exactly where the label is one of the first two.
wi_blank_labels <- c("Blank", "No CV Result", "CV Failed")

# What `identified_by` says where Wildlife Insights' model named the image and no person did.
wi_model_identifier <- "Computer vision"

# The labels a row carries with no class, from the Wildlife Insights Global Taxonomy, by its
# id: a label not here is reported, since the export may have gained one worth reading.
wi_labels <- data.frame(
  wi_taxon_id = c(
    "1f689929-883d-4dae-958c-3d57ab5b6c16", "822f8b93-f963-40cd-afe1-932f3ad5c1f2",
    "6d2cb769-0553-450e-88a9-e95647dbac18", "f1856211-cfb7-4a5b-9158-c0f72fd09ee6",
    "f962ac34-f996-4748-814f-5dd9527ea60c", "9999ab1f-bea0-436c-8f52-1d45c7063ff7",
    "57ba5c74-ac84-4c1b-adc4-e7802ec8dc5c", "1a6d048a-28da-45bb-845d-a14cc5b7d61a",
    "c47b0c62-3d30-493f-8196-d362cf119cbf", "c091eeb7-d1c5-4779-988f-82dd6fa12aae",
    "5b56ce2c-8534-40af-9af3-3b226152eb03", "e2895ed5-780b-48f6-8a11-9e27cb594511",
    "bbc83e5c-5e1e-4cb6-b62b-1487477de385"
  ),
  common_name = c(
    "Animal", "Unknown", "ATV", "Blank", "Dirt bike", "Misfire", "Motorcycle", "Official Vehicle", "Setup_Pickup",
    "Snowmobile", "Truck", "Vehicle", "Vehicle-Cart"
  ),
  taxonomy_type = c(
    "biological", "biological", "object", "object", "object", "object", "object", "object", "object", "object",
    "object", "object", "object"
  ),
  stringsAsFactors = FALSE
)

# The fields a fix can change, and the four that change no value of a deployment: `timestamp`
# moves its pictures' times, `drop_files` leaves out a run of its pictures, `drop` removes it and
# its images, and `accept` (a check another tool stops on) changes nothing here.
wi_fix_fields <- c(
  "start_date", "end_date", "placename", "longitude", "latitude", "feature_type", "timestamp", "drop_files", "drop",
  "accept"
)

# The fixes of a deployment's pictures, which it may have several of; `wi_shift_apply()` and
# `wi_files_drop()` hold those of one deployment to different pictures.
wi_fix_pictures <- c("timestamp", "drop_files")

# The two columns a fixes table may leave out: the window of pictures a `timestamp` fix moves.
wi_fix_window <- c("window_from", "window_to")

# Stop with one message, naming the bundle.
wi_abort <- function(...) chk::abort_chk(..., tidy = FALSE)

# A bundle CSV, every field as text, an empty field `NA` and a literal "NA" text. The read
# stops unless every line of the file is accounted for as a record, a property tested on the
# file's own bytes before read.csv sees them, not on what read.csv says: a stray quote can
# swallow the rows after it, or pair with another to swallow the rows between, with no warning,
# and a file cut short can be padded into a row. So the text is cut into records where its
# quotes balance, each record must be fields that are either unquoted with no quote in them or
# quoted with any quote inside doubled, and read.csv must return one row for each record after
# the header. The bundles end without a newline, which is supplied before parsing; any warning
# read.csv still raises then stops the read, with no message text matched (R translates them).
# A byte-order mark is dropped: before a quoted header it is a stray character beside a quote, and
# the record it starts would be refused. The PCR readers (peek#27) and the weir's (peek#193) read
# their CSVs here too, and say in `whose` what a message is to call the file's owner. Theirs are kept
# `by_hand`, where an empty line, and several columns with no name (what a spreadsheet saves for cells
# once used), hold nothing and are let through; a platform's export has neither, so there each stops
# the read. Such a file comes back with an attribute `row`: the place of each row under the header,
# the empty lines counted, for a message that says which row is wrong.
wi_csv_read <- function(f, whose = "The bundle's", by_hand = FALSE) {
  if (!file.exists(f)) wi_abort("The bundle has no ", basename(f), ": ", f, ".")
  bad <- function(why) wi_abort(whose, " ", basename(f), " could not be read: ", why, ".")
  size <- file.size(f)
  bytes <- readBin(f, "raw", n = size)
  # lines ended by a carriage return alone are one line to the split below
  if (any(bytes == as.raw(13L)) && !any(bytes == as.raw(10L))) bad("its lines end in a carriage return alone")
  src <- f
  marked <- identical(bytes[seq_len(min(3L, length(bytes)))], as.raw(c(0xef, 0xbb, 0xbf)))
  if (marked) bytes <- bytes[-(1:3)]
  unended <- length(bytes) > 0 && bytes[length(bytes)] != as.raw(10L)
  if (unended) bytes <- c(bytes, as.raw(10L))
  if (marked || unended) {
    src <- tempfile(fileext = ".csv")
    on.exit(unlink(src), add = TRUE)
    writeBin(bytes, src)
  }
  if (any(bytes == as.raw(0L))) bad("it holds a NUL byte")
  text <- rawToChar(bytes)
  lines <- strsplit(text, "\n", fixed = TRUE, useBytes = TRUE)[[1]]
  lines <- sub("\r$", "", lines, useBytes = TRUE)
  if (!length(lines)) bad("it is empty")
  if (!all(validUTF8(lines))) bad(paste(sum(!validUTF8(lines)), "lines are not UTF-8 text"))
  quotes <- nchar(lines, type = "bytes") - nchar(gsub("\"", "", lines, fixed = TRUE, useBytes = TRUE), type = "bytes")
  # a record runs on while its quotes are unbalanced; one still open at the end of the file
  # fails the shape below, as a stray quote does
  open <- cumsum(quotes) %% 2 == 1
  empty <- by_hand & !nzchar(lines) & !open
  place <- unique(cumsum(c(1L, !open[-length(open)]))[!empty])
  lines <- lines[!empty]
  open <- open[!empty]
  if (!length(lines)) bad("it is empty")
  record <- cumsum(c(1L, !open[-length(open)]))
  multi <- duplicated(record) | duplicated(record, fromLast = TRUE)
  rec_text <- lines[!multi]
  if (any(multi)) rec_text <- c(rec_text, vapply(split(lines[multi], record[multi]), paste, "", collapse = "\n"))
  field <- "(?:[^\",]*|\"(?:[^\"]|\"\")*\")"
  shape <- grepl(paste0("^", field, "(?:,", field, ")*$"), rec_text, perl = TRUE, useBytes = TRUE)
  if (!all(shape)) {
    bad(paste0(sum(!shape), " records hold a quote that is neither around a field nor doubled inside one"))
  }
  # every record has the header's number of fields: one more than its commas outside quotes.
  # read.csv would otherwise take a first column of row names from rows one field longer.
  fields <- function(r) {
    bare <- gsub("\"(?:[^\"]|\"\")*\"", "", r, perl = TRUE, useBytes = TRUE)
    1L + nchar(bare, type = "bytes") - nchar(gsub(",", "", bare, fixed = TRUE, useBytes = TRUE), type = "bytes")
  }
  head_text <- if (!multi[1]) lines[1] else paste(lines[record == 1L], collapse = "\n")
  n_fields <- fields(rec_text)
  if (any(n_fields != fields(head_text))) {
    bad(paste(sum(n_fields != fields(head_text)), "records have a different number of fields from the header"))
  }
  rm(text, bytes)
  out <- tryCatch(
    withCallingHandlers(
      utils::read.csv(
        src, colClasses = "character", na.strings = "", check.names = FALSE, comment.char = "",
        stringsAsFactors = FALSE, encoding = "UTF-8", fill = FALSE
      ),
      # no input is known to reach this once the shape above holds; a warning still stops
      warning = function(w) stop(conditionMessage(w), call. = FALSE)
    ),
    error = function(e) e
  )
  if (inherits(out, "error")) bad(conditionMessage(out))
  twice <- names(out)[duplicated(names(out)) & !(by_hand & !nzchar(names(out)))]
  if (length(twice)) bad(paste("its header repeats a column:", twice[1]))
  # the property itself; no input is known to reach it once the shape and the field counts hold
  # and a file of carriage-return line ends is refused above
  n_records <- max(record)
  if (nrow(out) != n_records - 1L) bad(paste(nrow(out), "rows read from", n_records - 1L, "records"))
  if (by_hand) attr(out, "row") <- place[-1] - place[1]
  out
}

# White space, a no-break space included: the one pattern every test of "white space alone"
# in the reader uses, so the trim, the count of what was trimmed and the tests of an empty id,
# reason or fix cannot disagree.
wi_space <- "[\\h\\v]"
wi_strip <- function(x) trimws(x, whitespace = wi_space)

# Whether each image id or file name is one: not missing, spaces alone or the text "NA" the reader
# keeps.
wi_usable <- function(x) !is.na(x) & !wi_strip(x) %in% c("", "NA")

# Text trimmed of surrounding white space, and missing where nothing is left: a cell of spaces
# alone says no more than an empty one.
wi_trim <- function(x) {
  x <- wi_strip(x)
  x[x %in% ""] <- NA
  x
}

# The image table's files: `images.csv`, or in a large bundle `images_0.csv`, `images_1.csv`,
# ..., in order, each with the header.
wi_images_files <- function(dir) {
  one <- file.path(dir, "images.csv")
  split <- list.files(dir, pattern = "^images_[0-9]+[.]csv$", full.names = TRUE)
  if (file.exists(one) && length(split)) wi_abort("The bundle holds both images.csv and images_<n>.csv: ", dir, ".")
  if (file.exists(one)) return(one)
  if (!length(split)) wi_abort("The bundle has no images.csv and no images_<n>.csv: ", dir, ".")
  n <- as.integer(sub("^images_([0-9]+)[.]csv$", "\\1", basename(split)))
  if (!identical(sort(n), seq.int(0L, length(n) - 1L))) {
    wi_abort(
      "The bundle's images_<n>.csv are numbered ", paste(sort(n), collapse = ", "), ", not 0 to ",
      length(n) - 1L, ": ", dir, "."
    )
  }
  split[order(n)]
}

# The image table, its split files joined in order once they share one header.
wi_images_read <- function(dir) {
  files <- wi_images_files(dir)
  head <- vapply(files, function(f) readLines(f, n = 1L, warn = FALSE, encoding = "UTF-8"), "")
  if (length(unique(head)) != 1L) {
    wi_abort("The bundle's image files do not share one header: ", paste(basename(files), collapse = ", "), ".")
  }
  parts <- lapply(files, wi_csv_read)
  out <- do.call(rbind, parts)
  rownames(out) <- NULL
  out
}

# `x` parsed with `parse`, stopping on any filled value that does not parse.
wi_parse <- function(x, parse, what) {
  out <- parse(x)
  bad <- !is.na(x) & is.na(out)
  if (any(bad)) wi_abort(what, ": ", sum(bad), " values do not parse, for example '", x[bad][1], "'.")
  out
}

# A time written `YYYY-MM-DD HH:MM:SS`, the camera's wall-clock time labelled UTC until
# `pk_records_wi()` moves it by the offset, the whole field: strptime alone reads a date with
# text after it.
wi_time <- function(x, what) {
  wi_parse(x, function(v) {
    # hours to 23: strptime reads 24:00:00 as the next date's midnight
    whole <- grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2} ([01][0-9]|2[0-3]):[0-5][0-9]:[0-5][0-9]$", v)
    out <- as.POSIXct(v, format = "%Y-%m-%d %H:%M:%S", tz = "UTC")
    out[!whole] <- NA
    out
  }, what)
}

# A finite number.
wi_num <- function(x, what) {
  wi_parse(x, function(v) {
    out <- suppressWarnings(as.numeric(v))
    out[!is.finite(out)] <- NA
    out
  }, what)
}

# A flag written true or false, in either case.
wi_flag <- function(x, what) {
  v <- tolower(x)
  odd <- !is.na(v) & !v %in% c("true", "false")
  if (any(odd)) wi_abort(what, ": values other than true and false: ", paste(unique(x[odd]), collapse = ", "), ".")
  v == "true"
}

# `is_blank` by the label; a filled value is kept, and must agree.
wi_is_blank <- function(img) {
  rule <- as.integer(img$common_name %in% wi_blank_labels)
  filled <- !is.na(img$is_blank)
  if (any(!img$is_blank[filled] %in% c("0", "1"))) wi_abort("images is_blank holds values other than 0 and 1.")
  given <- as.integer(img$is_blank[filled])
  off <- given != rule[filled]
  if (any(off)) {
    wi_abort(
      "images is_blank disagrees with common_name in ", sum(off), " rows, for example image ",
      img$image_id[filled][off][1], " (is_blank ", given[off][1], ", common_name '",
      img$common_name[filled][off][1], "')."
    )
  }
  rule
}

# The four tables read and typed, with what the reading did counted in `read`.
wi_bundle_read <- function(dir) {
  x <- lapply(stats::setNames(wi_tables, wi_tables), function(tab) {
    if (tab == "images") wi_images_read(dir) else wi_csv_read(file.path(dir, paste0(tab, ".csv")))
  })
  gone <- unlist(lapply(wi_tables, function(tab) {
    miss <- setdiff(wi_columns_read[[tab]], names(x[[tab]]))
    if (length(miss)) paste0(tab, ".csv: ", paste(miss, collapse = ", "))
  }))
  if (length(gone)) wi_abort("The bundle lacks columns the reader reads: ", paste(gone, collapse = "; "), ".")
  new <- unlist(lapply(wi_tables, function(tab) {
    k <- setdiff(names(x[[tab]]), wi_columns_known[[tab]])
    if (length(k)) paste0(tab, ".", k)
  }))

  dep <- x$deployments
  img <- x$images
  if (anyDuplicated(dep$deployment_id)) {
    wi_abort("deployments.csv repeats a deployment_id: ", dep$deployment_id[duplicated(dep$deployment_id)][1], ".")
  }
  padded_placename <- sum(!is.na(dep$placename) & dep$placename != wi_strip(dep$placename))
  dep$placename <- wi_trim(dep$placename)
  dep$fuzzed <- wi_flag(dep$fuzzed, "deployments fuzzed")
  padded <- sum(vapply(intersect(wi_label_columns, names(img)), function(k) {
    sum(!is.na(img[[k]]) & img[[k]] != wi_strip(img[[k]]))
  }, 1L))
  for (k in intersect(wi_label_columns, names(img))) img[[k]] <- wi_trim(img[[k]])
  # an epithet written with its genus's initial ("U. arctos" under Ursus) would make a second
  # species of one
  initial <- !is.na(img$species) & !is.na(img$genus) & startsWith(img$species, paste0(substr(img$genus, 1, 1), ". "))
  img$species[initial] <- substring(img$species[initial], 4)
  img$timestamp <- wi_time(img$timestamp, "images timestamp")
  # a count is a whole number written in digits, which as.numeric() alone does not hold
  # ("2.5", "0x10")
  n_text <- img$number_of_objects
  img$number_of_objects <- wi_num(n_text, "images number_of_objects")
  odd_n <- !is.na(n_text) & !grepl("^[0-9]+$", wi_strip(n_text))
  if (any(odd_n)) {
    wi_abort("images number_of_objects: ", sum(odd_n), " values are not a whole count, for example '",
             n_text[odd_n][1], "'.")
  }
  odd <- setdiff(stats::na.omit(img$class), wi_blank_labels)
  odd <- odd[!grepl("^[A-Z][a-z]+$", odd)]
  if (length(odd)) {
    wi_abort("images class holds values that are neither a taxon nor a known code: ", paste(odd, collapse = ", "), ".")
  }
  # a label with no class the reader has not seen enters the table under its own name, as a
  # vehicle does, so it is reported rather than refused
  no_class <- is.na(img$class) & !is.na(img$wi_taxon_id)
  unknown <- no_class & !img$wi_taxon_id %in% wi_labels$wi_taxon_id
  labels_new <- sort(unique(stats::na.omit(img$common_name[unknown])), method = "radix")
  is_blank_given <- sum(!is.na(img$is_blank))
  img$is_blank <- wi_is_blank(img)
  list(
    projects = x$projects, cameras = x$cameras, deployments = dep, images = img,
    read = list(
      rows = vapply(x, nrow, 1L), new = new, padded_placename = padded_placename, padded = padded,
      initial = sum(initial), is_blank_given = is_blank_given, labels_new = labels_new,
      labels_new_rows = sum(unknown)
    )
  )
}

# The fixes, read from a CSV or taken as a data frame, and checked.
wi_fixes_read <- function(fixes) {
  if (is.null(fixes)) fixes <- data.frame(deployment_id = character(), field = character(), from = character(),
                                          to = character(), reason = character(), stringsAsFactors = FALSE)
  if (is.character(fixes)) {
    chk::chk_string(fixes, x_name = "`fixes`")
    if (!file.exists(fixes)) wi_abort("`fixes` names no file: ", fixes, ".")
    fixes <- wi_csv_read(fixes)
  }
  if (!is.data.frame(fixes)) wi_abort("`fixes` must be a data frame, the path to a CSV, or NULL.")
  need <- c("deployment_id", "field", "from", "to", "reason")
  if (!all(need %in% names(fixes))) {
    wi_abort("`fixes` must have the columns ", paste(need, collapse = ", "), ".")
  }
  # a file name of digits alone, read as a number, has lost its zeros, and from 16 digits on it can
  # be another file's name; no way of writing the number gives the name back. A column with nothing
  # in it, which a reader may take for any class, is left to the check of an empty end
  text <- vapply(fixes[c("from", "to")], function(v) is.character(v) || is.factor(v) || all(is.na(v)), NA)
  if ("drop_files" %in% fixes$field && !all(text)) {
    wi_abort(
      "`fixes` must give `from` and `to` as text where a fix is drop_files: read as a number, a file name can lose ",
      "its zeros and its last digits. Give the path to the CSV, or read it with `colClasses = \"character\"`."
    )
  }
  for (w in setdiff(wi_fix_window, names(fixes))) fixes[[w]] <- rep("", nrow(fixes))
  # as UTF-8, as the bundle is read: a data frame from read.csv() carries text of unknown
  # encoding, which a radix sort of the place names refuses
  f <- as.data.frame(lapply(fixes[c(need, wi_fix_window)], function(v) {
    v <- enc2utf8(as.character(v))
    v[is.na(v)] <- ""
    v
  }), stringsAsFactors = FALSE)
  if (any(!nzchar(wi_strip(f$reason)))) wi_abort("`fixes` has a fix with no reason.")
  bad <- setdiff(f$field, wi_fix_fields)
  if (length(bad)) wi_abort("`fixes` has a field the reader cannot fix: ", paste(bad, collapse = ", "), ".")
  odd <- f$field != "timestamp" & (nzchar(wi_strip(f$window_from)) | nzchar(wi_strip(f$window_to)))
  if (any(odd)) {
    wi_abort("`fixes` has a window on ", f$field[odd][1], ": only a timestamp fix, which moves pictures, takes one.")
  }
  ch <- f[!f$field %in% c("accept", wi_fix_pictures), , drop = FALSE]
  if (anyDuplicated(paste(ch$deployment_id, ch$field))) wi_abort("`fixes` changes one field of one deployment twice.")
  rownames(f) <- NULL
  f
}

# The deployments with the fixes applied: each `from` must be the bundle's own text (the
# field as written; a place name as trimmed), so a fix stops rather than land on a bundle
# that has changed under it. Returns the deployments and the images, the drops made, and last the
# runs of pictures left out (`wi_files_drop()`). A `timestamp` fix is checked here for its
# deployment alone, and made by `wi_shift_apply()`.
wi_fixes_apply <- function(b, fixes) {
  dep <- b$deployments
  ch <- fixes[fixes$field != "accept", , drop = FALSE]
  for (i in seq_len(nrow(ch))) {
    fx <- ch[i, ]
    k <- match(fx$deployment_id, dep$deployment_id)
    if (is.na(k)) wi_abort("`fixes` names a deployment the bundle lacks: ", fx$deployment_id, ".")
    if (fx$field == "drop") {
      if (nzchar(wi_strip(fx$from)) || nzchar(wi_strip(fx$to))) {
        wi_abort("`fixes` drops ", fx$deployment_id, " with a from or a to.")
      }
      next
    }
    if (fx$field %in% wi_fix_pictures) next
    now <- dep[[fx$field]][k]
    if (is.na(now)) now <- ""
    if (!identical(now, fx$from)) {
      wi_abort(
        "`fixes`: ", fx$deployment_id, " ", fx$field, " is '", now, "' in the bundle, not '", fx$from,
        "' as the fix says."
      )
    }
    # an empty `to` clears the value, as an empty field in the bundle is missing
    to <- if (nzchar(wi_strip(fx$to))) fx$to else NA_character_
    if (fx$field %in% c("longitude", "latitude")) wi_num(to, paste("`fixes`", fx$field))
    dep[[fx$field]][k] <- to
  }
  # a place name fixed to nothing is no place name, as one written as spaces is
  dep$placename <- wi_trim(dep$placename)
  drop <- ch$deployment_id[ch$field == "drop"]
  both <- intersect(drop, ch$deployment_id[ch$field == "timestamp"])
  if (length(both)) wi_abort("`fixes` drops ", both[1], " and moves its pictures.")
  # before the drops are made, or the run's deployment would have no such picture
  gone <- intersect(drop, ch$deployment_id[ch$field == "drop_files"])
  if (length(gone)) {
    wi_abort("`fixes` drops ", gone[1], " and leaves out a run of its pictures: the drop alone leaves them all out.")
  }
  b$deployments <- dep[!dep$deployment_id %in% drop, , drop = FALSE]
  b$images <- b$images[!b$images$deployment_id %in% drop, , drop = FALSE]
  rownames(b$deployments) <- NULL
  rownames(b$images) <- NULL
  b$fixes <- list(changed = sum(!ch$field %in% wi_fix_pictures), accept = sum(fixes$field == "accept"))
  wi_files_drop(b, fixes)
}

# The place of each of `name`, file names of one series, in the order of its numbers: the first
# number, then the second, and names with the same numbers by the name itself. The numbers are
# compared as text padded with zeros to one width, since a name can hold a date and time of 17
# digits, more than a double holds.
wi_files_order <- function(name) {
  u <- unique(name)
  num <- do.call(rbind, regmatches(u, gregexpr("[0-9]+", u)))
  key <- lapply(seq_len(ncol(num)), function(j) paste0(strrep("0", max(nchar(num[, j])) - nchar(num[, j])), num[, j]))
  match(name, u[do.call(order, c(key, list(u, method = "radix")))])
}

# The `drop_files` fixes made (peek#162): the pictures of a run of files that were filed under a
# deployment they were not taken at, left out, every row of each. `from` and `to` are the run's
# first and last file names, both in it. Names are in one series where they differ only in their
# digits, and a run holds its own series alone, in the order of `wi_files_order()`. That order
# must be the order the pictures were taken in, on the times as the camera wrote them, or the
# run between two names is not the run between two pictures: so a name at two times stops the
# read, and so does a time earlier than the one before it.
wi_files_drop <- function(b, fixes) {
  runs <- fixes[fixes$field == "drop_files", , drop = FALSE]
  img <- b$images
  gone <- rep(FALSE, nrow(img))
  say <- function(t) format(t, "%Y-%m-%d %H:%M:%S", tz = "UTC")
  for (i in seq_len(nrow(runs))) {
    id <- runs$deployment_id[i]
    from <- runs$from[i]
    to <- runs$to[i]
    if (!nzchar(wi_strip(from)) || !nzchar(wi_strip(to))) {
      wi_abort("`fixes`: ", id, " drop_files needs both a from and a to: a run's first and last file names.")
    }
    own <- which(img$deployment_id == id)
    own <- own[wi_usable(img$filename[own])]
    lacks <- setdiff(c(from, to), img$filename[own])
    if (length(lacks)) wi_abort("`fixes`: ", id, " has no picture with the file name '", lacks[1], "'.")
    # every number written as 0, so two names with no number in them are two series
    series <- function(v) gsub("[0-9]+", "0", v)
    if (series(from) != series(to)) {
      wi_abort(
        "`fixes`: ", id, "'s file names '", from, "' and '", to, "' have no order that says which pictures lie ",
        "between them: they must differ only in their numbers, or be one name."
      )
    }
    own <- own[series(img$filename[own]) == series(from)]
    at <- wi_files_order(img$filename[own])
    ends <- at[match(c(from, to), img$filename[own])]
    if (ends[1] > ends[2]) wi_abort("`fixes`: ", id, "'s run is backwards: '", from, "' comes after '", to, "'.")
    held <- at >= ends[1] & at <= ends[2]
    own <- own[held][order(at[held])]
    timed <- unique(img[own[!is.na(img$timestamp[own])], c("filename", "timestamp")])
    two <- timed$filename[duplicated(timed$filename)]
    if (length(two)) {
      when <- timed$timestamp[timed$filename == two[1]]
      wi_abort(
        "`fixes`: the file name '", two[1], "' stands at ", length(when), " times in ", id, ", ", say(when[1]), " and ",
        say(when[2]), " among them. A name does not say which of its pictures is meant, so a run that holds it ",
        "cannot be left out."
      )
    }
    back <- which(diff(as.numeric(timed$timestamp)) < 0)
    if (length(back)) {
      k <- back[1]
      wi_abort(
        "`fixes`: the times of ", id, "'s run '", from, "' to '", to, "' go back at '", timed$filename[k + 1], "' (",
        say(timed$timestamp[k + 1]), ", after ", say(timed$timestamp[k]), " at '", timed$filename[k],
        "'), as where a clock reset or the names started again: give one fix for each side of it."
      )
    }
    if (any(gone[own])) wi_abort("`fixes` leaves out a picture of ", id, " twice: two of its runs share it.")
    gone[own] <- TRUE
  }
  all_of <- setdiff(runs$deployment_id, img$deployment_id[!gone])
  if (length(all_of)) {
    wi_abort(
      "`fixes` leaves out every picture of ", all_of[1], ". To leave out a deployment, the days its camera was out ",
      "too, give one fix with the field `drop`."
    )
  }
  b$images <- img[!gone, , drop = FALSE]
  rownames(b$images) <- NULL
  b$fixes$files <- nrow(unique(img[gone, c("deployment_id", "filename")]))
  b$fixes$files_rows <- sum(gone)
  b$fixes$files_in <- length(unique(runs$deployment_id))
  b
}

# The deployments typed once the fixes are in: the times and the coordinates. An end written
# at midnight is a date, so the deployment runs to the last second of that date (owner,
# 2026-11-25, peek#25); a real time is kept.
wi_deployments_type <- function(dep) {
  dep$lon_text <- dep$longitude
  dep$lat_text <- dep$latitude
  dep$longitude <- wi_num(dep$longitude, "deployments longitude")
  dep$latitude <- wi_num(dep$latitude, "deployments latitude")
  dep$start <- wi_time(dep$start_date, "deployments start_date")
  dep$end_written <- wi_time(dep$end_date, "deployments end_date")
  none <- is.na(dep$start) | is.na(dep$end_written)
  if (any(none)) {
    wi_abort(
      "deployments.csv has ", sum(none), " deployments with no start or end, for example ",
      dep$deployment_id[none][1], ": its effort is not known."
    )
  }
  dep$midnight_end <- format(dep$end_written, "%H:%M:%S", tz = "UTC") == "00:00:00"
  dep$end <- dep$end_written + ifelse(dep$midnight_end, 86399, 0)
  back <- dep$end < dep$start
  if (any(back)) {
    wi_abort(
      "deployments.csv has ", sum(back), " deployments ending before they start, for example ",
      dep$deployment_id[back][1], "."
    )
  }
  dep
}

# The `timestamp` fixes made (peek#153): the pictures of a camera whose clock reset, moved by the
# difference between the time it wrote on one of them (`from`) and that picture's true time
# (`to`), both on the camera's clock. A fix moves the pictures of its deployment whose times as
# written lie in its window, both ends included and an empty end open. Every window is matched
# on the times as written, so no shift carries pictures into another's window. It runs once the
# deployments are fixed and typed, since a moved picture is held to their dates: by date, as a
# set-up shot minutes before the start time is still dropped, not refused.
wi_shift_apply <- function(b, fixes) {
  sh <- fixes[fixes$field == "timestamp", , drop = FALSE]
  empty <- function(v) replace(v, !nzchar(wi_strip(v)), NA)
  from <- wi_time(empty(sh$from), "`fixes` timestamp from")
  to <- wi_time(empty(sh$to), "`fixes` timestamp to")
  none <- is.na(from) | is.na(to)
  if (any(none)) wi_abort("`fixes`: ", sh$deployment_id[none][1], " timestamp needs both a from and a to.")
  open <- wi_time(empty(sh$window_from), "`fixes` window_from")
  close <- wi_time(empty(sh$window_to), "`fixes` window_to")
  written <- b$images$timestamp
  # kept beside the moved ones, for the check of pictures that stand in two deployments
  b$images$written <- written
  moved <- rep(FALSE, length(written))
  for (i in seq_len(nrow(sh))) {
    id <- sh$deployment_id[i]
    own <- which(b$images$deployment_id == id & !is.na(written))
    if (!is.na(open[i])) own <- own[written[own] >= open[i]]
    if (!is.na(close[i])) own <- own[written[own] <= close[i]]
    if (!from[i] %in% written[own]) {
      wi_abort(
        "`fixes`: ", id, " has no picture timed '", sh$from[i], "'",
        if (!is.na(open[i]) || !is.na(close[i])) " in the fix's window", "."
      )
    }
    if (any(moved[own])) wi_abort("`fixes` moves a picture of ", id, " twice: two of its windows share it.")
    moved[own] <- TRUE
    now <- written[own] + as.numeric(difftime(to[i], from[i], units = "secs"))
    k <- match(id, b$deployments$deployment_id)
    day <- as.Date(now, tz = "UTC")
    out <- day < as.Date(b$deployments$start[k], tz = "UTC") | day > as.Date(b$deployments$end[k], tz = "UTC")
    if (any(out)) {
      wi_abort(
        "`fixes`: moving ", id, "'s '", sh$from[i], "' to '", sh$to[i], "' leaves ", sum(out), " of its ",
        length(own), " pictures on a date outside its deployment's dates, the first at ",
        format(min(now[out]), "%Y-%m-%d %H:%M:%S", tz = "UTC"), "."
      )
    }
    b$images$timestamp[own] <- now
  }
  b$fixes$moved <- sum(moved)
  b$fixes$moved_in <- length(unique(sh$deployment_id))
  b
}

# The pairs of deployments that hold one picture (peek#162): one file name at one second, by the
# times the camera wrote, so a clock's fix on one of the two does not hide the pair. A picture on
# a whole minute is left out: cameras that take one on a set hour share names and times by chance.
# `id` is the deployments' ids, and a picture of none of them is left out. Returns the pairs in
# the deployments' order, with how many pictures each shares. Worked in whole numbers, and only
# on the pictures whose name and time stand more than once, since a survey can hold millions.
wi_shared_pairs <- function(img, id) {
  at <- as.numeric(img$written)
  k <- match(img$deployment_id, id)
  i <- which(!is.na(at) & at %% 60 != 0 & !is.na(k))
  twice <- function(v) duplicated(v) | duplicated(v, fromLast = TRUE)
  whole <- function(v) match(v, unique(v))
  # a name's number and a time's make one number, exact below 2^53
  key <- whole(img$filename[i]) * (length(i) + 1) + whole(at[i])
  i <- i[twice(key)]
  key <- whole(key[twice(key)])
  one <- wi_usable(img$filename[i]) & !duplicated(key * (length(id) + 1) + k[i])
  o <- order(key[one], k[i][one])
  key <- key[one][o]
  k <- k[i][one][o]
  # the deployments of one picture stand together: each with the next, with the one after, ...
  first <- second <- integer()
  lag <- 1L
  repeat {
    j <- seq_len(max(length(key) - lag, 0L))
    j <- j[key[j] == key[j + lag]]
    if (!length(j)) break
    first <- c(first, k[j])
    second <- c(second, k[j + lag])
    lag <- lag + 1L
  }
  pair <- (first - 1) * length(id) + second
  u <- sort(unique(pair))
  at <- match(u, pair)
  data.frame(first = id[first[at]], second = id[second[at]], pictures = tabulate(match(pair, u), length(u)),
             stringsAsFactors = FALSE)
}

# The distance in metres between points given in degrees, on a sphere of the Earth's mean
# radius: a check's spacing needs no more.
wi_haversine <- function(lon1, lat1, lon2, lat2) {
  rad <- pi / 180
  a <- sin((lat2 - lat1) * rad / 2)^2 + cos(lat1 * rad) * cos(lat2 * rad) * sin((lon2 - lon1) * rad / 2)^2
  2 * 6371008.8 * asin(pmin(1, sqrt(a)))
}

# The resolution, in arc-seconds, of a decimal-degree text converted from degrees, minutes and
# seconds: 1 where it is a whole number of arc-seconds (about 31 m), 0.1 where a whole number of
# tenths (about 3 m), NA otherwise. Only texts of 5 or more decimals are judged, since a short
# decimal is trivially a whole number of arc-seconds, and tenths only from 7 decimals. The
# tolerance is one unit of the text's last decimal, in arc-seconds, which covers a conversion
# rounded or truncated to that many decimals. A value of random decimals passes by chance about
# 2 * 3600 * 10^-dec of the time (7% at 5 decimals, 0.7% at 6).
wi_dms_res <- function(x) {
  dec <- ifelse(grepl(".", x, fixed = TRUE), nchar(sub("^[^.]*[.]", "", x)), 0L)
  v <- abs(as.numeric(x)) * 3600
  tol <- 3600 * 10^-dec + 1e-9
  near <- function(m) abs(v * m - round(v * m)) <= tol * m
  ifelse(dec < 5, NA_real_, ifelse(near(1), 1, ifelse(dec >= 7 & near(10), 0.1, NA_real_)))
}

# The cameras' offset from UTC (peek#121), in hours, one per deployment in `kept`: `NULL` gives
# `NA` for each. One number applies to every deployment; a vector is named by `deployment_id`,
# and may name a deployment of the bundle (`ids`) that a fix dropped. It is the offset of the
# clock as set, so within `records_offset_range`, the offsets clocks are set to.
wi_offset_read <- function(utc_offset, ids, kept) {
  if (is.null(utc_offset)) return(rep(NA_real_, length(kept)))
  if (!is.numeric(utc_offset) || !length(utc_offset) || any(!is.finite(utc_offset))) {
    wi_abort("`utc_offset` must be hours from UTC: one number, or one for each deployment, named by ",
             "deployment_id, none missing.")
  }
  out <- range(utc_offset)
  if (out[1] < records_offset_range[1] || out[2] > records_offset_range[2]) {
    wi_abort("`utc_offset` must lie from ", records_offset_range[1], " to ", records_offset_range[2],
             " hours, the offsets clocks are set to; it holds ",
             if (out[1] < records_offset_range[1]) out[1] else out[2], ".")
  }
  nm <- names(utc_offset)
  if (is.null(nm)) {
    if (length(utc_offset) > 1L) {
      wi_abort("`utc_offset` holds ", length(utc_offset), " numbers with no names: give one number, or one for ",
               "each deployment, named by deployment_id.")
    }
    return(rep(as.numeric(utc_offset), length(kept)))
  }
  if (any(is.na(nm) | !nzchar(nm))) {
    wi_abort("`utc_offset` has a number with no name: each must be named by deployment_id.")
  }
  if (anyDuplicated(nm)) wi_abort("`utc_offset` names a deployment twice: ", nm[duplicated(nm)][1], ".")
  odd <- setdiff(nm, ids)
  if (length(odd)) wi_abort("`utc_offset` names a deployment the bundle lacks: ", odd[1], ".")
  gone <- setdiff(kept, nm)
  if (length(gone)) {
    wi_abort("`utc_offset` gives no offset for ", length(gone), " deployments, for example ", gone[1], ".")
  }
  unname(as.numeric(utc_offset[kept]))
}
