# pk_records_pcr_wide() on small files written by hand. What it shares with the long reader
# (R/records-pcr.R) is tested in test-pk_records_pcr_long.R.

wide <- function() {
  data.frame(
    pond = c("Otter", "Otter", "Heron", "Heron"), sample = c("1", "2", "1", "2"),
    pcr1 = c("0", "", "0", ""), pcr2 = c("1", "", "", "NA"), pcr3 = c("1", "0", "0", ""),
    stringsAsFactors = FALSE
  )
}

read_wide <- function(x, ..., result = c("pcr1", "pcr2", "pcr3"), species = "goby") {
  if (!is.character(x)) x <- pcr_csv(x)
  pk_records_pcr_wide(x, survey = "ponds", site = "pond", visit = "sample", result = result, species = species, ...)
}

test_that("a row per sample becomes a row per PCR that was run, numbered by its column", {
  x <- read_wide(wide())
  got <- x[c("survey", "site", "visit", "replicate", "taxon", "detected")]
  want <- data.frame(
    survey = "ponds", site = rep(c("Otter", "Heron"), c(4, 2)), visit = c("1", "1", "1", "2", "1", "1"),
    replicate = c("1", "2", "3", "3", "1", "3"), taxon = "goby", detected = c(0L, 1L, 1L, 0L, 0L, 0L),
    stringsAsFactors = FALSE
  )
  expect_identical(got, want)
  expect_identical(names(x), peek:::records_columns$name)
  expect_identical(pk_records_check(x), x)
  expect_true(all(is.na(x$start)))
  # a sample with no result was not taken, so it is no visit, and never a negative one
  expect_false("2" %in% x$visit[x$site == "Heron"])
  # the numbers are the places in `result`, not the order of the names or of the file's columns
  turned <- read_wide(wide(), result = c("pcr3", "pcr1", "pcr2"))
  expect_identical(turned$replicate[1:4], c("1", "2", "3", "1"))
  expect_identical(turned$detected[1:4], c(1L, 0L, 1L, 0L))
})

test_that("ten PCRs stay in order, and a sample with only the last three run keeps 4, 5 and 6", {
  cols <- paste0("pcr", 1:10)
  d <- data.frame(pond = "a", sample = "s", matrix("0", 1, 10, dimnames = list(NULL, cols)))
  d$pcr10 <- "1"
  x <- read_wide(d, result = cols)
  expect_identical(x$replicate, as.character(1:10))
  expect_identical(unname(pk_history_build(x, taxon = "goby", replicate = TRUE)[1, 1, ]), rep(c(0L, 1L), c(9, 1)))
  six <- data.frame(pond = "a", sample = "s", pcr1 = "", pcr2 = "", pcr3 = "", pcr4 = "0", pcr5 = "1", pcr6 = "0")
  x <- read_wide(six, result = paste0("pcr", 1:6))
  expect_identical(x$replicate, c("4", "5", "6"))
  expect_identical(x$detected, c(0L, 1L, 0L))
})

test_that("a sheet with a species column has an unknown row for a species not assayed", {
  d <- cbind(wide()[c(1, 1, 3), ], fish = c("goby", "pike", "pike"))
  d$pcr2 <- c("1", "0", "0")
  x <- read_wide(d, taxon = "fish", species = NULL)
  expect_identical(x$taxon, rep(c("goby", "pike"), 6))
  expect_identical(x$detected, c(0L, 0L, 1L, 0L, 1L, 1L, NA, 0L, NA, 0L, NA, 0L))
  # species with no PCR in common, and with some: read, and said
  d$pcr1 <- c("0", "", "0")
  d$pcr2 <- c("", "0", "0")
  d$pcr3 <- c("", "0", "0")
  expect_warning(
    x <- read_wide(d, taxon = "fish", species = NULL), "give them the same labels or columns", fixed = TRUE
  )
  expect_identical(x$detected[x$site == "Otter"], c(0L, NA, NA, 0L, NA, 0L))
  d$pcr3 <- "0"
  expect_warning(read_wide(d, taxon = "fish", species = NULL), "In 1 sample a species was run in some", fixed = TRUE)
})

test_that("a site left with no PCR run is said", {
  d <- wide()
  d$pcr1[3] <- d$pcr3[3] <- ""
  expect_warning(x <- read_wide(d), "1 site has no PCR with a result, so it is not in the table: Heron.", fixed = TRUE)
  expect_identical(unique(x$site), "Otter")
  d$pcr1 <- d$pcr2 <- d$pcr3 <- ""
  expect_error(read_wide(d), "holds no PCR with a result", fixed = TRUE)
})

test_that("a sheet that does not say what its rows or columns are is refused", {
  d <- wide()
  again <- rbind(d, d[2, ])
  # two rows of one sample, each with the PCRs the other lacks, are not put together
  again$pcr3[2] <- ""
  again$pcr1[2] <- "1"
  expect_error(
    read_wide(again), "repeats a sample: 1 row has the site, visit and species of a row before it, the first row 5",
    fixed = TRUE
  )
  # nor two with no result
  expect_error(read_wide(rbind(d, d[4, ])), "repeats a sample", fixed = TRUE)
  expect_error(read_wide(d, result = c("pcr1", "pcr4")), "has no column `pcr4` (`result`)", fixed = TRUE)
  expect_error(read_wide(d, result = c("pcr1", "pcr2", "pcr1")), "`result` names a column twice: pcr1", fixed = TRUE)
  expect_error(read_wide(d, result = c("sample", "pcr1")), "`sample` is named as a result and as `visit`", fixed = TRUE)
  expect_error(read_wide(d, result = character()), "`result`", fixed = TRUE)
  expect_error(read_wide(d, result = c("pcr1", "", "pcr3")), "`result` holds \"\", which names no column", fixed = TRUE)
  expect_error(read_wide(d, result = c("pcr1", NA)), "`result`", fixed = TRUE)
  expect_error(read_wide(d, species = NULL), "neither is given", fixed = TRUE)
  expect_error(read_wide(d, taxon = "pond"), "not both", fixed = TRUE)
  d$pcr2[3] <- "0.5"
  expect_error(read_wide(d), "`pcr2` (`result`) holds 1 value that is not 0, 1", fixed = TRUE)
  expect_error(read_wide(d), "for example \"0.5\" in row 3 below the header", fixed = TRUE)
  d <- wide()
  d$sample[3] <- ""
  expect_error(read_wide(d), "1 row has no `sample` (`visit`), the first row 3 below the header", fixed = TRUE)
})

test_that("one survey written in both shapes reads to one table", {
  # two species, a third of the PCRs not run, every species of a sample run in the same ones
  set.seed(27)
  run <- matrix(stats::runif(12 * 4) > 1 / 3, 12, 4)
  run[, 1] <- TRUE
  sheet <- expand.grid(fish = c("pike", "char"), day = c("2026-06-01", "2026-06-15"), sample = c("s10", "s9", "s1"),
                       pond = c("b", "a"), stringsAsFactors = FALSE)
  sheet$sample <- paste(sheet$sample, sheet$day)
  result <- matrix(as.character(stats::rbinom(24 * 4, 1, 0.4)), 24, 4)
  result[!run[rep(1:12, each = 2), ]] <- ""
  # char was not assayed in two of the samples
  sheet <- cbind(sheet, pcr1 = result[, 1], pcr2 = result[, 2], pcr3 = result[, 3], pcr4 = result[, 4])[-c(4, 14), ]
  cols <- paste0("pcr", 1:4)
  long <- sheet[rep(seq_len(nrow(sheet)), each = 4), c("fish", "day", "sample", "pond")]
  long$well <- as.character(1:4)
  long$pcr <- as.vector(t(sheet[cols]))
  from_wide <- read_wide(sheet, result = cols, taxon = "fish", species = NULL, date = "day")
  from_long <- function(d) {
    pk_records_pcr_long(pcr_csv(d), survey = "ponds", site = "pond", visit = "sample", replicate = "well",
                        result = "pcr", taxon = "fish", date = "day")
  }
  expect_true(any(long$pcr == "") && anyNA(from_wide$detected))
  # with the PCRs not run listed, and left out
  expect_identical(from_long(long), from_wide)
  expect_identical(from_long(long[long$pcr != "", ]), from_wide)
})

test_that("a workbook's sheet reads as the same rows of a CSV do", {
  skip_if_not_installed("readxl")
  book <- test_path("fixtures", "pcr.xlsx")
  x <- read_wide(book, sheet = "wide", date = "day")
  csv <- data.frame(pond = c("Otter", "Otter", "Heron"), sample = c("100000", "7", "7"),
                    day = c("2026-06-01", "2026-06-01", "2026-06-15"), pcr1 = c("0", "1", "NA"),
                    pcr2 = c("0", "NA", "0"), pcr3 = c("1", "1", "0"))
  expect_identical(x, read_wide(csv, date = "day"))
  expect_identical(x$visit, rep(c("100000", "7", "7"), c(3, 2, 2)))
  expect_identical(x$replicate, c("1", "2", "3", "1", "3", "2", "3"))
  expect_identical(format(x$start[c(1, 7)]), c("2026-06-01", "2026-06-15"))
})
