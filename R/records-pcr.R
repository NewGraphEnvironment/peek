# What the two readers of PCR results share (peek#27): a file read to text, whether a CSV or a
# workbook, its columns checked and its values read, and the results turned into the
# detection-record table. `pk_records_pcr_long()` reads a file with a row for each PCR and
# `pk_records_pcr_wide()` one with a row for each sample; neither knows what the other's file looks
# like, and nothing here knows which of the two it came from. `pk_records_weir()` (peek#193) takes its
# messages from here too: `pcr_abort()`, `pcr_count()` and `pcr_at()`.

# Stop with one message, its line breaks and spaces as given.
pcr_abort <- function(...) chk::abort_chk(..., tidy = FALSE)

# "1 row", "2 rows": a count with its noun.
pcr_count <- function(n, one, many = paste0(one, "s")) paste(n, if (n == 1) one else many)

# A row of the file, as its reader would find it: the first under the header is row 1.
pcr_at <- function(row) paste("row", row, "below the header")

# Whether readxl can be called: a function of its own, so a test can say it cannot.
pcr_readxl_installed <- function() requireNamespace("readxl", quietly = TRUE)

# The file as a data frame of text, an empty cell missing. A workbook is told by its extension.
pcr_file_read <- function(path, sheet = NULL) {
  chk::chk_string(path, x_name = "`path`")
  if (!file.exists(path)) pcr_abort("`path` names no file: ", path, ".")
  if (!is.null(sheet)) chk::chk_string(sheet, x_name = "`sheet`")
  if (grepl("[.]xlsx?$", path, ignore.case = TRUE)) return(pcr_workbook_read(path, sheet))
  if (!is.null(sheet)) {
    pcr_abort("`sheet` names a sheet of a workbook (.xls or .xlsx), and ", basename(path), " is read as a CSV.")
  }
  wi_csv_read(path, whose = "The file", by_hand = TRUE)
}

# One sheet of a workbook. Each cell is read as its own type, not its column's: a column's type is
# guessed from its first rows, and a cell that does not fit it comes back missing.
pcr_workbook_read <- function(path, sheet) {
  if (!pcr_readxl_installed()) {
    pcr_abort("Reading a workbook needs the readxl package: pak::pak(\"readxl\"). Or save the sheet as a CSV.")
  }
  tried <- function(expr) {
    tryCatch(expr, error = function(e) {
      pcr_abort("The workbook ", basename(path), " could not be read: ", conditionMessage(e))
    })
  }
  sheets <- tried(readxl::excel_sheets(path))
  held <- paste0(paste(sheets, collapse = ", "), ".")
  if (is.null(sheet)) {
    if (length(sheets) > 1L) {
      pcr_abort("The workbook ", basename(path), " holds ", length(sheets), " sheets, so `sheet` must name one: ", held)
    }
    sheet <- sheets
  }
  if (!sheet %in% sheets) {
    pcr_abort("The workbook ", basename(path), " has no sheet \"", sheet, "\"; it has: ", held)
  }
  cells <- tried(
    readxl::read_excel(path, sheet = sheet, col_types = "list", .name_repair = "minimal", progress = FALSE)
  )
  twice <- names(cells)[duplicated(names(cells)) & nzchar(names(cells))]
  if (length(twice)) {
    pcr_abort("The sheet \"", sheet, "\" of ", basename(path), " repeats a column in its header: ", twice[1], ".")
  }
  text <- lapply(cells, function(column) vapply(column, pcr_cell_text, character(1)))
  # a column with no name is given one made of its cells here, so the header's own are put back
  out <- as.data.frame(text, stringsAsFactors = FALSE, optional = TRUE)
  names(out) <- names(cells)
  out
}

# A cell as a person reads it: a date as its date, with the time only where it has one, and a
# number in full, never as 1e+05.
pcr_cell_text <- function(v) {
  if (length(v) != 1L || is.na(v)) return(NA_character_)
  if (inherits(v, "POSIXct")) {
    whole <- as.numeric(v) %% 86400 == 0
    return(format(v, if (whole) "%Y-%m-%d" else "%Y-%m-%d %H:%M:%S", tz = "UTC"))
  }
  # the decimal mark is given, or it would be the session's (`options(OutDec = )`)
  if (is.numeric(v)) return(format(v, digits = 15, scientific = FALSE, trim = TRUE, decimal.mark = "."))
  as.character(v)
}

# A PCR file's columns, checked and read: a list of
#   id       a data frame of `row` (the file's), `survey`, the columns of `id` by their argument's
#            name, `taxon` and `start`
#   what     the file, or the sheet, as a message names it
#   result   an integer matrix of 0, 1 and `NA`, a column for each of `result`
# `id` is a list of the arguments that name who a row is; each row must have them all.
pcr_read <- function(path, sheet, survey, id, result, taxon, species, date, na) {
  chk::chk_string(survey, x_name = "`survey`")
  chk::chk_character(na, x_name = "`na`")
  chk::chk_not_any_na(na, x_name = "`na`")
  if (is.null(taxon) == is.null(species)) {
    pcr_abort(
      "Give `taxon`, the column that names the species, or `species`, one name for every row",
      if (is.null(taxon)) ": neither is given." else ", not both."
    )
  }
  one <- c(id, if (!is.null(taxon)) list(taxon = taxon), if (!is.null(date)) list(date = date))
  for (arg in names(one)) chk::chk_string(one[[arg]], x_name = paste0("`", arg, "`"))
  if (!is.null(species)) {
    chk::chk_string(species, x_name = "`species`")
    species <- wi_strip(species)
    if (!nzchar(species)) pcr_abort("`species` is empty: give the name of the species the PCRs were for.")
  }
  cols <- c(unlist(one), stats::setNames(result, rep("result", length(result))))
  unnamed <- names(cols)[!nzchar(cols)]
  if (length(unnamed)) pcr_abort("`", unnamed[1], "` holds \"\", which names no column.")
  for (col in intersect(result, unlist(one))) {
    pcr_abort("The column `", col, "` is named as a result and as `", names(one)[match(col, unlist(one))], "`.")
  }

  x <- pcr_file_read(path, sheet)
  what <- if (is.null(sheet)) "The file" else paste0("The sheet \"", sheet, "\" of")
  what <- paste(what, basename(path))
  lacks <- cols[!cols %in% names(x)]
  if (length(lacks)) {
    pcr_abort(
      what, " has no column ", paste0("`", lacks, "` (`", names(lacks), "`)", collapse = " or "),
      ". It has: ", paste(names(x)[nzchar(names(x))], collapse = ", "), "."
    )
  }
  at <- attr(x, "row")
  if (is.null(at)) at <- seq_len(nrow(x))
  x[] <- lapply(x, wi_trim)
  row <- which(rowSums(!is.na(x)) > 0)
  if (!length(row)) pcr_abort(what, " holds no rows.")
  x <- x[row, , drop = FALSE]
  row <- at[row]

  # an empty cell is missing whatever `na` says, and a code is trimmed as the cells are
  coded <- function(v) replace(v, v %in% wi_strip(na), NA)
  if (!is.null(taxon)) x[[taxon]] <- coded(x[[taxon]])
  for (arg in setdiff(names(one), "date")) {
    none <- is.na(x[[one[[arg]]]])
    if (any(none)) {
      pcr_abort(
        pcr_count(sum(none), "row has", "rows have"), " no `", one[[arg]], "` (`", arg, "`), the first ",
        pcr_at(row[none][1]), ". Every row needs one, a row with no result too."
      )
    }
  }
  out <- data.frame(row = row, survey = survey, stringsAsFactors = FALSE)
  for (arg in names(id)) out[[arg]] <- x[[id[[arg]]]]
  out$taxon <- if (is.null(taxon)) species else x[[taxon]]
  out$start <- pcr_date(if (is.null(date)) rep(NA_character_, nrow(x)) else coded(x[[date]]), date, row)
  results <- vapply(result, function(col) pcr_result(coded(x[[col]]), col, row), integer(nrow(x)))
  list(what = what, id = out, result = matrix(results, nrow(x), length(result)))
}

# A date as its midnight in UTC.
pcr_date <- function(v, col, row) {
  out <- as.POSIXct(v, format = "%Y-%m-%d", tz = "UTC")
  bad <- !is.na(v) & (is.na(out) | !grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", v))
  if (any(bad)) {
    pcr_abort(
      "The column `", col, "` (`date`) holds ", pcr_count(sum(bad), "value that is", "values that are"),
      " not a date written YYYY-MM-DD, for example \"", v[bad][1], "\" in ", pcr_at(row[bad][1]), "."
    )
  }
  out
}

# A PCR's result: 1, 0, or missing where it was not run.
pcr_result <- function(v, col, row) {
  bad <- !is.na(v) & !v %in% c("0", "1")
  if (any(bad)) {
    pcr_abort(
      "The column `", col, "` (`result`) holds ", pcr_count(sum(bad), "value that is", "values that are"),
      " not 0, 1 or a code of `na`, for example \"", v[bad][1], "\" in ", pcr_at(row[bad][1]), ". A code for a PCR ",
      "that was not run goes in `na`. One that means nothing was detected, as \"Undetermined\" can in qPCR, is a 0: ",
      "write it as one in the file."
    )
  }
  as.integer(v)
}

# Stop where two rows of the file say they are one PCR, or one sample: `cols` is what tells a row
# from another. Asked before the rows with no result are left out, so a PCR listed as not run and
# again with a result is not quietly read as the second.
pcr_once <- function(x, cols, one, remedy) {
  id <- x$id
  again <- duplicated(records_key(id, cols))
  if (any(again)) {
    said <- sub("taxon", "species", cols, fixed = TRUE)
    pcr_abort(
      x$what, " repeats a ", one, ": ", pcr_count(sum(again), "row has", "rows have"), " the ",
      paste(said[-length(said)], collapse = ", "), " and ", said[length(said)], " of a row before it, the first ",
      pcr_at(id$row[again][1]), ". ", remedy
    )
  }
}

# The table from a data frame with a row for each PCR of each species, in the file's order:
# `survey`, `site`, `visit`, `replicate`, `start`, `taxon` and `detected`, which is missing where
# the species was not run in the PCR. Any reader of PCR results ends here. Those rows are left out,
# so a PCR run for no species has no row in the table, and one run for another species gets the row
# `pcr_records()` adds. A site left with no PCR is said. `what` is the file, or the sheet, as a
# message names it.
pcr_table <- function(d, date, what) {
  ran <- !is.na(d$detected)
  if (!any(ran)) pcr_abort(what, " holds no PCR with a result.")
  pcr_apart(d)
  # a species with no PCR run anywhere is still one the file names
  taxa <- unique(c(d$taxon[ran], d$taxon))
  lost <- unique(d$site[!d$site %in% d$site[ran]])
  if (length(lost)) {
    warning(
      pcr_count(length(lost), "site has", "sites have"), " no PCR with a result, so ",
      if (length(lost) == 1) "it is" else "they are", " not in the table: ", paste(lost, collapse = ", "), ".",
      call. = FALSE
    )
  }
  pcr_records(d[ran, names(d) != "row"], taxa, date)
}

# The detection-record table from a row for each PCR run of each species it was run for. Each PCR
# gets a row for each of `taxa` it has none for, `detected` missing: the species was not run there
# (not assayed in the sample, or its own PCR failed), and without the row the table would read a 0.
# Columns beyond the table's are kept, and are missing on the rows added. Rows are by PCR, in the
# order each first stands in `d`.
pcr_records <- function(d, taxa = unique(d$taxon), date = "start") {
  unit <- records_unit_key(d)
  first <- which(!duplicated(unit))
  when <- match(as.numeric(d$start), unique(as.numeric(d$start)))
  two <- unique(unit[when != when[first][unit]])
  if (length(two)) {
    pcr_abort(
      pcr_count(length(two), "PCR is", "PCRs are"), " on more than one `", date, "`, or on one and on none, ",
      "for example ", records_unit_label(d, first[two[1]]), "."
    )
  }
  taxon <- match(d$taxon, taxa)
  pcr_partial_said(d, unit, taxon)

  held <- (unit - 1) * length(taxa) + taxon
  gone <- setdiff(seq_len(length(first) * length(taxa)), held)
  add <- d[first[(gone - 1) %/% length(taxa) + 1], , drop = FALSE]
  add$taxon <- taxa[(gone - 1) %% length(taxa) + 1]
  for (col in setdiff(names(d), c("survey", "site", "visit", "replicate", "start", "taxon"))) {
    add[[col]] <- add[[col]][NA_integer_][rep(1L, nrow(add))]
  }
  x <- rbind(d, add)[order(c(held, gone)), , drop = FALSE]
  x$end <- x$start
  x$effort <- rep(NA_real_, nrow(x))
  x$effort_unit <- rep(NA_character_, nrow(x))
  x$time <- rep(as.POSIXct(NA_real_, tz = "UTC"), nrow(x))
  x$count <- rep(NA_real_, nrow(x))
  pk_records_check(x)
}

# The samples in which a species has a row for some of the sample's PCRs and not for others: a list of
# `sample`, each row's, and `part`, the samples, as numbers. `unit` and `taxon` are each row's.
pcr_partial <- function(d, unit, taxon) {
  sample <- records_key(d, c("survey", "site", "visit"))
  n_unit <- tabulate(sample[!duplicated(unit)], max(sample))
  n_own <- table(sample, taxon)
  list(sample = sample, part = which(rowSums(n_own > 0 & n_own < n_unit) > 0))
}

# A sample as a message names it.
pcr_sample_label <- function(d, sample, s) records_unit_label(d, match(s, sample), c("survey", "site", "visit"))

# A replicate's label stands for one PCR, or each species' own of that number. Where the file gives
# two species of a sample no label in common, either each was run in PCRs of its own, or they were
# run in the same ones and the file leaves out those that failed. Either way the rows
# `pcr_records()` adds would make every negative sample unknown: refused. Asked of the species that
# have a result in the sample, since one with none there was not run apart, it was not run. And
# asked of every row the file lists for those, the ones with no result too: two species that share
# their labels, and lost a different PCR each, were not run apart either. A sheet with a column for
# each PCR lists every one for every species, so it is never refused here, and `pcr_partial_said()`
# speaks for it.
pcr_apart <- function(d) {
  one <- records_key(d, c("survey", "site", "visit", "taxon"))
  d <- d[one %in% one[!is.na(d$detected)], ]
  taxa <- unique(d$taxon)
  unit <- records_unit_key(d)
  taxon <- match(d$taxon, taxa)
  found <- pcr_partial(d, unit, taxon)
  held <- split(seq_along(unit), found$sample)
  # a pair of species of one sample with no PCR between them, or nothing
  apart <- lapply(found$part, function(s) {
    rows <- held[[s]]
    wells <- split(unit[rows], taxon[rows])
    pairs <- utils::combn(length(wells), 2)
    none <- apply(pairs, 2, function(k) !any(wells[[k[1]]] %in% wells[[k[2]]]))
    if (any(none)) taxa[as.integer(names(wells))[pairs[, which(none)[1]]]]
  })
  off <- which(lengths(apart) > 0)
  if (length(off)) {
    pcr_abort(
      "In ", pcr_count(length(off), "sample"), " two species share no replicate label, for example ",
      paste0("\"", apart[[off[1]]], "\"", collapse = " and "), " in ",
      pcr_sample_label(d, found$sample, found$part[off[1]]), ", so every PCR would leave one of them ",
      "unknown. If each species was run in PCRs of its own, label each species' from the first within the sample ",
      "(1, 2, 3 for one and 1, 2, 3 for the other). If they were run in the same PCRs and some failed, list each ",
      "failed one with an empty result."
    )
  }
}

# Say how many samples a species was run in some of the PCRs of and not in others.
pcr_partial_said <- function(d, unit, taxon) {
  found <- pcr_partial(d, unit, taxon)
  if (!length(found$part)) return(invisible())
  warning(
    "In ", pcr_count(length(found$part), "sample"), " a species was run in some of the PCRs and not in others, for ",
    "example ", pcr_sample_label(d, found$sample, found$part[1]), ". The species is unknown in those it was not run ",
    "in, so a history that reads a sample's PCRs together has such a sample as unknown unless one was positive. With ",
    "`replicate = TRUE` each PCR is kept apart. If each species was run in PCRs of its own, give them the same labels ",
    "or columns for each, from the first, and read the file again.",
    call. = FALSE
  )
}
