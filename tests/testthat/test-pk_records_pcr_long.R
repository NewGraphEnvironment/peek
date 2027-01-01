# pk_records_pcr_long() on small files written by hand: every rule of the reader has a case whose
# answer is written here, not computed. What both readers share (R/records-pcr.R) is tested here.

test_that("one row per PCR becomes one row per PCR and species, every column mapped", {
  x <- read_long(pcr_long(), date = "day")
  got <- x[c("site", "visit", "replicate", "taxon", "detected")]
  want <- data.frame(
    site = rep(c("Otter", "Heron"), c(8, 4)),
    visit = rep(c("2026-06-01", "2026-06-15", "2026-06-01"), each = 4),
    replicate = rep(c("A", "A", "B", "B"), 3),
    taxon = rep(c("pike", "char"), 6),
    # char was not assayed at Otter on the second date, nor pike at Heron: not known, never a 0
    detected = c(0L, 0L, 1L, 0L, 0L, NA, 0L, NA, NA, 1L, NA, 1L),
    stringsAsFactors = FALSE
  )
  expect_identical(got, want)
  expect_identical(x$survey, rep("ponds", 12))
  # a date is both the start and the end, at midnight UTC
  expect_identical(x$start, utc(paste(want$visit, "00:00:00")))
  expect_identical(x$end, x$start)
  expect_true(all(is.na(x$effort)) && all(is.na(x$effort_unit)) && all(is.na(x$time)) && all(is.na(x$count)))
  expect_identical(names(x), peek:::records_columns$name)
  expect_identical(pk_records_check(x), x)
  # with no date column, no dates, and nothing else moves
  undated <- read_long(pcr_long())
  expect_true(all(is.na(undated$start)) && all(is.na(undated$end)))
  same <- setdiff(names(x), c("start", "end"))
  expect_identical(undated[same], x[same])
})

test_that("a species not assayed is unknown in a history, and one that was is not", {
  x <- read_long(pcr_long())
  pike <- pk_history_build(x, taxon = "pike")
  expect_identical(dimnames(pike), list(c("Heron", "Otter"), c("2026-06-01", "2026-06-15")))
  expect_identical(unname(pike), matrix(c(NA, 1L, NA, 0L), 2))
  h <- pk_history_build(x, taxon = "char", replicate = TRUE)
  expect_identical(unname(h["Otter", , ]), rbind(c(0L, 0L), c(NA, NA)))
  expect_identical(unname(h["Heron", , ]), rbind(c(1L, 1L), c(NA, NA)))
})

test_that("one species may be given by name, for a file with no column of them", {
  d <- pcr_long()[5:6, c("pond", "day", "well", "pcr")]
  x <- read_long(d, taxon = NULL, species = "pike")
  expect_identical(x$taxon, c("pike", "pike"))
  expect_identical(x$detected, c(0L, 0L))
})

test_that("a PCR listed with no result was not run, and has no row", {
  one <- pcr_long()[1:2, ]
  one <- rbind(one, one[2, ])
  one$well <- c("A", "B", "C")
  one$pcr <- c("0", "0", "")
  for (code in c("", "NA", " NA ", "  ")) {
    one$pcr[3] <- code
    x <- read_long(one)
    expect_identical(x$replicate, c("A", "B"))
    # so a sample of negatives stays a 0 when its PCRs are read together
    expect_identical(unname(pk_history_build(x, taxon = "pike")[1, 1]), 0L)
    expect_identical(unname(pk_history_build(x, taxon = "pike", replicate = TRUE)[1, 1, ]), c(0L, 0L))
  }
  # other codes are given, and an empty cell is missing whatever they are
  one$pcr <- c("1", "ND", "")
  expect_identical(read_long(one, na = "ND")$detected, 1L)
  expect_identical(read_long(one, na = " ND ")$detected, 1L)
  expect_error(read_long(one), "\"ND\"", fixed = TRUE)
})

test_that("a site left with no PCR is said, and a file with none is refused", {
  d <- pcr_long()
  d$pcr[7:8] <- ""
  expect_warning(x <- read_long(d), "1 site has no PCR with a result, so it is not in the table: Heron.", fixed = TRUE)
  expect_identical(unique(x$site), "Otter")
  # a species whose every PCR is empty was looked for nowhere: unknown everywhere
  d <- pcr_long()
  d$pcr[d$fish == "pike"] <- "NA"
  x <- read_long(d)
  expect_identical(unique(x$detected[x$taxon == "pike"]), NA_integer_)
  expect_identical(sum(x$taxon == "pike"), sum(x$taxon == "char"))
  d$pcr <- ""
  expect_error(read_long(d), "holds no PCR with a result", fixed = TRUE)
  expect_error(read_long(d[0, ]), "holds no rows", fixed = TRUE)
})

test_that("ids are kept as the file writes them, trimmed of surrounding space alone", {
  d <- data.frame(pond = c("007", "1e5", " NA ", "N A"), day = "s1", well = c("01", "1", "1.0", "x"), pcr = "0")
  x <- read_long(d, taxon = NULL, species = " pike ")
  expect_identical(x$site, c("007", "1e5", "NA", "N A"))
  expect_identical(x$replicate, c("01", "1", "1.0", "x"))
  expect_identical(unique(x$taxon), "pike")
  # two labels that become one are one PCR twice
  d <- data.frame(pond = "a", day = "s1", well = c("1", "1 "), pcr = c("0", "1"))
  expect_error(read_long(d, taxon = NULL, species = "pike"), "repeats a PCR", fixed = TRUE)
})

test_that("species in wells of their own are refused, and labels shared in part are said", {
  d <- pcr_long()[1:4, ]
  d$well <- c("1", "2", "3", "4")
  expect_error(read_long(d), "In 1 sample two species share no replicate label", fixed = TRUE)
  expect_error(read_long(d), "ponds / Otter / 2026-06-01", fixed = TRUE)
  # a third species that shares with both does not join them
  three <- rbind(d, transform(d, fish = "perch", pcr = "0"))
  expect_error(read_long(three), "share no replicate label", fixed = TRUE)
  # shared in part: read, with the samples it touches counted
  d$well <- c("1", "2", "2", "3")
  d$pcr <- "0"
  expect_warning(x <- read_long(d), "In 1 sample a species was run in some of the PCRs and not in others", fixed = TRUE)
  expect_identical(x$detected[x$taxon == "pike"], c(0L, 0L, NA))
  expect_identical(unname(pk_history_build(x, taxon = "pike")[1, 1]), NA_integer_)
  # labels shared, and a different PCR failed for each: not wells of their own, so read, and said
  d$well <- c("1", "2", "1", "2")
  d$pcr <- c("0", "", "", "0")
  expect_warning(x <- read_long(d), "In 1 sample a species was run in some of the PCRs", fixed = TRUE)
  expect_identical(x$detected, c(0L, NA, NA, 0L))
  # a species with no result in the sample was not run there, whatever labels the file lists for it
  d$well <- c("1", "2", "3", "4")
  d$pcr <- c("0", "0", "", "")
  expect_no_warning(x <- read_long(rbind(d, transform(d, day = "2026-06-02", well = "1", pcr = "0")[c(1, 3), ])))
  expect_identical(x$detected[x$visit == "2026-06-01"], c(0L, NA, 0L, NA))
  # the same wells for each, and a species not in the sample at all, say nothing
  expect_no_warning(read_long(pcr_long()))
})

test_that("a file whose columns or species are not named rightly is refused, saying why", {
  d <- pcr_long()
  expect_error(pk_records_pcr_long("none.csv", "s", "pond", "day", "well", "pcr", "fish"), "names no file: none.csv",
               fixed = TRUE)
  expect_error(
    read_long(d, replicate = "tube", result = "qpcr"),
    "has no column `tube` (`replicate`) or `qpcr` (`result`). It has: pond, day, well, fish, pcr.", fixed = TRUE
  )
  expect_error(read_long(d, date = "when"), "has no column `when` (`date`)", fixed = TRUE)
  expect_error(read_long(d, visit = ""), "`visit` holds \"\", which names no column", fixed = TRUE)
  expect_error(read_long(d, result = ""), "`result` holds \"\", which names no column", fixed = TRUE)
  expect_error(read_long(d, taxon = NULL), "`taxon`, the column that names the species, or `species`", fixed = TRUE)
  expect_error(read_long(d, species = "pike"), "`taxon`, the column that names the species, or `species`", fixed = TRUE)
  expect_error(read_long(d, taxon = NULL, species = " "), "`species`", fixed = TRUE)
  expect_error(read_long(d, result = "well"), "`well` is named as a result and as `replicate`", fixed = TRUE)
  expect_error(read_long(d, sheet = "one"), "`sheet` names a sheet of a workbook", fixed = TRUE)
  expect_error(read_long(d, na = NA_character_), "na", fixed = TRUE)
  # a second column of results is what the other reader takes, and is never dropped in silence
  expect_error(read_long(cbind(d, pcr2 = "1"), result = c("pcr", "pcr2")), "`result` must be a string", fixed = TRUE)
  twice <- pcr_csv(bytes = charToRaw("pond,day,well,pcr,pcr\na,s1,1,0,1\n"))
  expect_error(read_long(twice, taxon = NULL, species = "pike"), "its header repeats a column: pcr", fixed = TRUE)
})

test_that("a value the table cannot hold is refused, with an example and its row", {
  d <- pcr_long()
  put <- function(col, row, value) {
    d[[col]][row] <- value
    d
  }
  # in qPCR "Undetermined" can be a negative, so it is never guessed
  says <- function(bad, row) paste0("for example \"", bad, "\" in row ", row, " below the header")
  for (bad in c("Undetermined", "2", "1.0", "TRUE", "+")) {
    expect_error(read_long(put("pcr", 3, bad)), says(bad, 3), fixed = TRUE)
  }
  expect_error(read_long(put("pcr", 3, "Undetermined")), "not 0, 1 or a code of `na`", fixed = TRUE)
  for (col in c("pond", "well", "day")) {
    expect_error(read_long(put(col, 4, " ")), paste0("1 row has no `", col, "`"), fixed = TRUE)
  }
  expect_error(read_long(put("pond", 4, "")), "row 4 below the header", fixed = TRUE)
  # an empty species, or one written as missing, names nothing
  expect_error(read_long(put("fish", 2, "")), "1 row has no `fish`", fixed = TRUE)
  expect_error(read_long(put("fish", 2, "NA")), "1 row has no `fish`", fixed = TRUE)
  again <- rbind(d, d[2, ])
  expect_error(read_long(again), "repeats a PCR: 1 row has the site, visit, replicate and species of a row before it",
               fixed = TRUE)
  expect_error(read_long(again), "A rerun needs a replicate label of its own", fixed = TRUE)
  # a listed rerun of a PCR with no result is a repeat too: which of the two was it?
  again$pcr[2] <- ""
  expect_error(read_long(again), "repeats a PCR", fixed = TRUE)
})

test_that("a date is YYYY-MM-DD, missing where it is missing, and one to a PCR", {
  d <- cbind(pcr_long(), when = pcr_long()$day)
  d$when[7:8] <- c("NA", "")
  x <- read_long(d, date = "when")
  expect_true(all(is.na(x$start[x$site == "Heron"])))
  expect_false(anyNA(x$start[x$site == "Otter"]))
  for (bad in c("2026-6-1", "01/06/2026", "2026-02-30", "2026-06-01 10:00", "June")) {
    d$when[2] <- bad
    expect_error(read_long(d, date = "when"), paste0("for example \"", bad, "\" in row 2"), fixed = TRUE)
  }
  # the two species of one PCR on two dates, or on one date and none
  for (other in c("2026-06-02", "")) {
    d$when[2] <- other
    expect_error(
      read_long(d, date = "when"),
      "1 PCR is on more than one `when`, or on one and on none, for example ponds / Otter / 2026-06-01 / B",
      fixed = TRUE
    )
  }
})

test_that("a CSV is read to its last row, however its lines end, and one that cannot be is refused", {
  text <- "pond,day,well,pcr\nOtter,s1,1,0\nOtter,s1,2,1"
  want <- read_long(pcr_csv(bytes = charToRaw(paste0(text, "\n"))), taxon = NULL, species = "pike")
  expect_identical(want$detected, c(0L, 1L))
  read <- function(bytes) read_long(pcr_csv(bytes = bytes), taxon = NULL, species = "pike")
  mark <- as.raw(c(0xef, 0xbb, 0xbf))
  # no final newline; Windows line ends; a byte-order mark, before a bare header and a quoted one
  expect_identical(read(charToRaw(text)), want)
  expect_identical(read(charToRaw(gsub("\n", "\r\n", text))), want)
  expect_identical(read(c(mark, charToRaw(text))), want)
  expect_identical(read(c(mark, charToRaw(sub("pond", "\"pond\"", text)))), want)
  # a row of nothing but commas, as a spreadsheet saves an empty one, holds no PCR
  expect_identical(read(charToRaw(sub("\nOtter,s1,2", "\n,,,\nOtter,s1,2", text))), want)
  latin1 <- charToRaw(sub("Otter,s1,2", "Rivi\xe8re,s1,2", text, useBytes = TRUE))
  expect_error(read(latin1), "not UTF-8 text", fixed = TRUE)
  # empty lines hold no PCR, wherever they are and however they end
  expect_identical(read(charToRaw(paste0("\n", sub("\nOtter,s1,2", "\n\nOtter,s1,2", text), "\n\n"))), want)
  expect_identical(read(charToRaw(gsub("\n", "\r\n", paste0(text, "\n\n")))), want)
  expect_error(read(charToRaw("\n\n")), "it is empty", fixed = TRUE)
  # and a message still says the row the file has, the empty lines counted and not those before the header
  late <- charToRaw("\n\npond,day,well,pcr\n\nOtter,s1,1,0\n\n,,,\nOtter,s1,2,5\n")
  expect_error(read(late), "for example \"5\" in row 5 below the header", fixed = TRUE)
  # columns with no name, as a spreadsheet saves for cells once used
  spare <- gsub("\n", ",,\n", paste0(text, "\n"))
  expect_identical(read(charToRaw(spare)), want)
  expect_error(read(charToRaw(sub("Otter,s1,2", "Ot\"ter,s1,2", text))), "The file", fixed = TRUE)
  expect_error(read(charToRaw(paste0(text, ",9"))), "a different number of fields", fixed = TRUE)
})

test_that("a workbook reads as the same rows of a CSV do, whatever its cells hold", {
  skip_if_not_installed("readxl")
  book <- test_path("fixtures", "pcr.xlsx")
  x <- read_long(book, sheet = "long", taxon = NULL, species = "pike", date = "day")
  csv <- data.frame(pond = c("Otter", "Otter", "Heron", "Heron"), day = rep(c("2026-06-01", "2026-06-15"), each = 2),
                    well = c("1", "2", "1", "100000"), pcr = c("0", "1", "NA", "0"))
  expect_identical(x, read_long(csv, taxon = NULL, species = "pike", date = "day"))
  # a date cell is its date as the visit too, and a number is written in full
  expect_identical(x$visit, c("2026-06-01", "2026-06-01", "2026-06-15"))
  expect_identical(x$replicate, c("1", "2", "100000"))
  expect_error(read_long(book), "holds 4 sheets, so `sheet` must name one: long, wide, twice, title.", fixed = TRUE)
  expect_error(read_long(book, sheet = "Long"), "has no sheet \"Long\"; it has: long, wide, twice, title.",
               fixed = TRUE)
  expect_error(read_long(book, sheet = "twice"), "repeats a column in its header: pcr", fixed = TRUE)
  # an extension in capitals is a workbook's too
  loud <- tempfile(fileext = ".XLSX")
  file.copy(book, loud)
  expect_identical(read_long(loud, sheet = "long", taxon = NULL, species = "pike", date = "day"), x)
  # a file that is no workbook, whatever it is called
  fake <- tempfile(fileext = ".xlsx")
  writeLines("pond,day", fake)
  expect_error(read_long(fake), "could not be read", fixed = TRUE)
})

test_that("a workbook reads the same whatever the session's decimal mark, and names its columns as it does", {
  skip_if_not_installed("readxl")
  local({
    old <- options(OutDec = ",")
    on.exit(options(old))
    expect_identical(peek:::pcr_cell_text(1.5), "1.5")
  })
  # a title above the header leaves columns with no name, which the message leaves out
  book <- test_path("fixtures", "pcr.xlsx")
  expect_identical(names(peek:::pcr_file_read(book, "title")), c("Results 2026", "", "", ""))
  expect_error(read_long(book, sheet = "title"), "(`result`). It has: Results 2026.", fixed = TRUE)
  # of one sheet of several, a message is of the sheet
  expect_error(read_long(book, sheet = "title"), "The sheet \"title\" of pcr.xlsx has no column", fixed = TRUE)
})

test_that("an .xls workbook is read, each cell as what it is", {
  skip_if_not_installed("readxl")
  x <- peek:::pcr_file_read(readxl::readxl_example("type-me.xls"), sheet = "date_coercion")
  expect_type(x[[1]], "character")
  x <- peek:::pcr_file_read(readxl::readxl_example("deaths.xls"), sheet = "arts")
  expect_true("1947-01-08" %in% unlist(x))
  expect_false(any(grepl("e+", unlist(x), fixed = TRUE)))
})

test_that("without readxl a workbook is refused, and says how to install it", {
  local_mocked_bindings(pcr_readxl_installed = function() FALSE)
  expect_error(read_long(test_path("fixtures", "pcr.xlsx"), sheet = "long"), "pak::pak(\"readxl\")", fixed = TRUE)
})

test_that("columns beyond the table's are kept by PCR, and are missing on a row that is no PCR", {
  d <- data.frame(
    survey = "s", site = "a", visit = "s1", replicate = c("1", "2", "1"), start = utc(NA_character_),
    taxon = c("pike", "pike", "char"), detected = c(1L, NA, 0L), droplets = c(12000, 9000, 15000),
    run = c("first", "retest", "first"), stringsAsFactors = FALSE
  )
  expect_warning(x <- peek:::pcr_records(d), "run in some of the PCRs")
  expect_identical(names(x), c(peek:::records_columns$name, "droplets", "run"))
  expect_identical(x$taxon, c("pike", "char", "pike", "char"))
  expect_identical(x$detected, c(1L, 0L, NA, NA))
  expect_identical(x$droplets, c(12000, 15000, 9000, NA))
  expect_identical(x$run, c("first", "first", "retest", NA))
})

test_that("one site spelled in Latin-1 and in UTF-8 is one site, in any locale", {
  d <- data.frame(
    survey = "s", site = c(river_latin1(), river_utf8()), visit = "s1", replicate = "1", start = utc(NA_character_),
    taxon = c("pike", "char"), detected = c(1L, 0L), stringsAsFactors = FALSE
  )
  in_both_locales(function() expect_identical(peek:::pcr_records(d)$detected, c(1L, 0L)))
})
