# pk_records_fdis() on knowledge's per-pass files written by hand (helper-fdis.R): every rule
# of the reader has a case whose answer is written below, not computed.

test_that("each pass says what it caught, what it could not assess, and nothing more", {
  skip_if_not_installed("knowledge")
  x <- read_fdis()
  row <- function(taxon, detected, count = NA_real_) {
    data.frame(taxon = taxon, detected = as.integer(detected), count = as.numeric(count), stringsAsFactors = FALSE)
  }
  same <- function(key, ...) expect_identical(pass_rows(x, key), do.call(rbind, list(...)), label = key)
  # BT on every pass, CT on the first, which hides WCT there
  same("1_1_1_1_1", row("BT", 1, 10), row("CT", 1, 1), row("WCT", NA))
  same("1_1_1_1_2", row("BT", 1, 5))
  same("1_1_1_1_3", row("BT", 1, 2))
  # "no fish caught": one no-taxon row that says 0; no catch record: one that says unknown
  same("2_1_1_1_1", row("", 0))
  same("3_1_1_1_1", row("", NA))
  # DV alone is a BT absence (no pooling); AF hides every species it names, and SLV through `char`
  same("4_1_1_1_1", row("DV", 1, 3))
  same("4_1_1_1_2", row("DV", 1, 1))
  same("4_1_1_2_1", row("AF", 1, 2), row("BT", NA), row("DV", 1, 4), row("RB", NA), row("SLV", NA), row("WCT", NA))
  # a catch of unknown size is a detection with no count
  same("5_1_1_1_1", row("RB", 1, NA))
  same("6_1_1_1_1", row("", 0))
  # a fish and "no fish caught" on one pass: the fish; SLV, another char code, hides BT (and DV
  # from knowledge 0.22.0, held below)
  slv <- pass_rows(x, "7_1_1_1_1")
  expect_identical(slv[slv$taxon != "DV", ], rbind(row("BT", NA), row("SLV", 1, 1)), ignore_attr = "row.names")
  expect_setequal(unique(x$KEY), fdis_tables()$passes$KEY)
})

test_that("a pass is a replicate of its site visit, at the visit's UTM point", {
  skip_if_not_installed("knowledge")
  x <- read_fdis()
  one <- x[!duplicated(x$KEY), ]
  one <- one[match(fdis_tables()$passes$KEY, one$KEY), ]
  expect_identical(one$survey, rep("fdis", 11))
  expect_identical(one$visit, fdis_tables()$passes$site_visit)
  # two visits at one point are one site; a visit with no usable point is its own site
  expect_identical(
    unique(one$site),
    c("11_600000_5500000", "11_601000_5501000", "11_602000_5502000", "5_1_1", "11_604000_5504000",
      "11_605000_5505000")
  )
  # a point a CSV writer shortened is the same point, written in full
  t <- fdis_tables()
  t$sites$utm_easting[2] <- "6e5"
  y <- read_fdis(t)
  expect_identical(unique(y$site[y$visit %in% c("1_1_1", "2_1_1")]), "11_600000_5500000")
  # passes numbered by method, then haul: method 2 comes after both hauls of method 1
  expect_identical(one$replicate[one$visit == "4_1_1"], c("1", "2", "3"))
  expect_identical(one$replicate[one$KEY == "4_1_1_2_1"], "3")
  expect_identical(one$method_number[one$visit == "4_1_1"], c(1L, 1L, 2L))
  expect_identical(one$haul_or_pass[one$visit == "4_1_1"], c(1L, 2L, 1L))
})

test_that("the pass's date, fishing time and fished area carry over", {
  skip_if_not_installed("knowledge")
  x <- read_fdis()
  one <- x[match(fdis_tables()$passes$KEY, x$KEY), ]
  midnight <- as.POSIXct("2010-08-01 00:00:00", tz = "UTC")
  expect_identical(one$start[1], midnight)
  expect_identical(one$end[1], midnight)
  # a date knowledge flags as junk is no date
  expect_true(is.na(one$start[one$visit == "6_1_1"]) && is.na(one$end[one$visit == "6_1_1"]))
  expect_identical(one$effort[1:3], c(600, 550, 500))
  expect_identical(one$effort_unit[1], "s")
  # no fishing time: no effort, and no unit beside it
  expect_true(is.na(one$effort[one$visit == "5_1_1"]) && is.na(one$effort_unit[one$visit == "5_1_1"]))
  expect_identical(one$fished_length_m[1], 100)
  expect_identical(one$fished_width_m[1], 5)
  expect_identical(one$area_m2[1], 500)
  expect_identical(one$flag_effort_sentinel[one$visit == "5_1_1"], TRUE)
  expect_true(all(is.na(x$time)))
})

test_that("the table is a detection-record table, columns in order then the extra ones", {
  skip_if_not_installed("knowledge")
  x <- read_fdis()
  expect_identical(pk_records_check(x), x)
  expect_identical(
    names(x),
    c(peek:::records_columns$name, "KEY", "method_number", "haul_or_pass", "fished_length_m", "fished_width_m",
      "area_m2", "flag_effort_sentinel")
  )
})

test_that("a char that could be bull trout hides it", {
  skip_if_not_installed("knowledge")
  for (code in c("BT/DV", "DV/BT", "DVxBT", "SLV")) {
    r <- char_caught(code)
    expect_identical(
      r[r$taxon != "DV", ],
      data.frame(taxon = c("BT", code), detected = c(NA, 1L), count = c(NA, 2), stringsAsFactors = FALSE),
      ignore_attr = "row.names", label = code
    )
  }
})

# knowledge 0.22.0 changed its rule on purpose: before it, no char code hid Dolly Varden and no
# code hid every fish. The two tests below hold those two changes and skip on an older knowledge,
# where `data-raw/recovery_mutate.R` stops at the skip: update knowledge there.
test_that("a char that could be bull trout or Dolly Varden hides both, and neither hides the other", {
  skip_if_not_installed("knowledge", "0.22.0")
  for (code in c("BT/DV", "DV/BT", "DVxBT", "SLV")) {
    want <- data.frame(taxon = c("BT", "DV", code), detected = c(NA, NA, 1L), count = c(NA, NA, 2),
                       stringsAsFactors = FALSE)
    want <- want[order(want$taxon, method = "radix"), ]
    expect_identical(char_caught(code), want, ignore_attr = "row.names", label = code)
  }
  for (code in c("BT", "DV")) {
    expect_identical(char_caught(code), data.frame(taxon = code, detected = 1L, count = 2), label = code)
  }
})

test_that("a fish nobody identified hides every fish code the pass did not catch", {
  skip_if_not_installed("knowledge", "0.22.0")
  t <- fdis_tables()
  t$codes$blocks_absence_of[t$codes$code == "AF"] <- "BT;RB;WCT;char;any"
  r <- pass_rows(read_fdis(t), "4_1_1_2_1")
  fish <- t$codes$code[t$codes$catch_class == "fish"]
  expect_setequal(r$taxon, fish)
  expect_identical(r$taxon[r$detected %in% 1], c("AF", "DV"))
  expect_identical(sum(is.na(r$detected)), length(fish) - 2L)
})

test_that("taxa names the species that get rows where a code hid them", {
  skip_if_not_installed("knowledge")
  x <- read_fdis(taxa = "WCT")
  unknown <- x[!is.na(x$taxon) & is.na(x$detected), ]
  expect_identical(unknown$taxon, c("WCT", "WCT"))
  expect_identical(unknown$KEY, c("1_1_1_1_1", "4_1_1_2_1"))
  # what was caught stays, whatever taxa says
  expect_identical(sum(x$detected %in% 1), nrow(fdis_tables()$pass_catch))
  expect_error(read_fdis(taxa = "XX"), "XX")
  expect_error(read_fdis(taxa = "NFC"), "NFC")
  expect_error(read_fdis(taxa = c("BT", NA)), "taxa")
  # a code named twice is one taxon
  expect_identical(read_fdis(taxa = c("WCT", "WCT")), x)
})

test_that("a removal history and its fit read the passes as they were written", {
  skip_if_not_installed("knowledge")
  set.seed(26)
  y <- pk_sim_removal(12, 3, n_fish = 6, p = 0.5)
  expect_true(any(y == 0))
  x <- read_fdis(fdis_from_catches(y))
  h <- pk_history_build(x, taxon = "BT", visit = "replicate", count = TRUE)
  expect_identical(unname(h), unname(unclass(y)[, , drop = FALSE]) + 0L)
  expect_identical(colnames(h), c("1", "2", "3"))
  attr(y, "truth") <- NULL
  ours <- pk_fit_removal(h, nsim = 0)$estimates
  theirs <- pk_fit_removal(y, nsim = 0)$estimates
  # the same numbers; each site's abundance is named by its point and visit, not its row number
  expect_identical(ours[names(ours) != "site"], theirs[names(theirs) != "site"])
  expect_identical(ours$site[ours$parameter == "N"], rownames(h))
})

test_that("an occupancy history keeps a hidden species unknown", {
  skip_if_not_installed("knowledge")
  h <- pk_history_build(read_fdis(), taxon = "WCT", visit = "replicate")
  expect_identical(unname(h["11_600000_5500000 / 1_1_1", ]), c(NA, 0L, 0L))
  expect_identical(unname(h["11_602000_5502000 / 4_1_1", ]), c(0L, 0L, NA))
  expect_identical(unname(h["11_601000_5501000 / 3_1_1", 1]), NA_integer_)
})

test_that("the files are refused, with the reason, where they are not knowledge's", {
  skip_if_not_installed("knowledge")
  f <- fdis_files()
  expect_error(pk_records_fdis(file.path(tempdir(), "none.csv"), f$pass_catch, f$sites, f$codes, survey = "s"),
               "none.csv")
  expect_error(pk_records_fdis(f$passes, f$pass_catch, f$sites, f$codes, survey = NA_character_), "survey")
  edit <- function(table, fun) {
    t <- fdis_tables()
    t[[table]] <- fun(t[[table]])
    t
  }
  # a column missing
  expect_error(read_fdis(edit("passes", function(p) p[setdiff(names(p), "pass_status")])), "pass_status")
  expect_error(read_fdis(edit("sites", function(s) s[setdiff(names(s), "flag_no_utm")])), "flag_no_utm")
  # a code the code table does not hold
  expect_error(read_fdis(edit("pass_catch", function(pc) {
    pc$species_code[1] <- "QQ"
    pc
  })), "QQ")
  # a pass status knowledge does not write
  expect_error(read_fdis(edit("passes", function(p) {
    p$pass_status[4] <- "zero"
    p
  })), "pass_status")
  # passes not numbered by method, then haul
  expect_error(read_fdis(edit("passes", function(p) {
    p$pass_index[6:8] <- c(1L, 3L, 2L)
    p
  })), "method")
  # a pass that caught a fish with no catch row, and a catch row on a pass with none
  expect_error(read_fdis(edit("passes", function(p) {
    p$pass_status[2] <- "nfc"
    p
  })), "catch")
  expect_error(read_fdis(edit("pass_catch", function(pc) pc[-3, ])), "catch")
  # a pass whose site visit has no row in the site table
  expect_error(read_fdis(edit("sites", function(s) s[-1, ])), "1_1_1")
  # a date that is not one, and a number that is not one
  expect_error(read_fdis(edit("passes", function(p) {
    p$date[1] <- "1 Aug 2010"
    p
  })), "date")
  # a date with more after it is not read as the date it starts with
  for (bad in c("2010-08-01junk", "2010-08-011")) {
    expect_error(read_fdis(edit("passes", function(p) {
      p$date[1] <- bad
      p
    })), "date")
  }
  expect_error(read_fdis(edit("passes", function(p) {
    p$fishing_time_s[1] <- "ten minutes"
    p
  })), "fishing_time_s")
  expect_error(read_fdis(edit("passes", function(p) rbind(p, p[1, ]))), "KEY")
  expect_error(read_fdis(edit("passes", function(p) {
    p$fishing_time_s[1] <- -5
    p
  })), "negative `fishing_time_s`")
  expect_error(read_fdis(edit("pass_catch", function(pc) rbind(pc, pc[1, ]))), "repeats a pass and species code")
})

test_that("files with no catch, or no passes, still read", {
  skip_if_not_installed("knowledge")
  t <- fdis_tables()
  empty <- c("2_1_1", "3_1_1", "6_1_1")
  t$passes <- t$passes[t$passes$site_visit %in% empty, ]
  t$pass_catch <- t$pass_catch[0, ]
  x <- read_fdis(t)
  expect_identical(x$KEY, c("2_1_1_1_1", "3_1_1_1_1", "6_1_1_1_1"))
  expect_identical(x$detected, c(0L, NA, 0L))
  expect_true(all(is.na(x$taxon)))
  # no passes at all: an empty table with every column
  t$passes <- t$passes[0, ]
  none <- read_fdis(t)
  expect_identical(nrow(none), 0L)
  expect_identical(names(none), names(x))
  expect_identical(pk_records_check(none), none)
})

test_that("flags read in either case, as readr and arrow write them", {
  skip_if_not_installed("knowledge")
  t <- fdis_tables()
  lower <- function(v) tolower(as.character(v))
  t$passes$flag_effort_sentinel <- lower(t$passes$flag_effort_sentinel)
  t$sites$flag_no_utm <- lower(t$sites$flag_no_utm)
  t$sites$flag_junk_date <- lower(t$sites$flag_junk_date)
  expect_identical(read_fdis(t), read_fdis())
  t$sites$flag_no_utm[1] <- "yes"
  expect_error(read_fdis(t), "flag_no_utm")
})

test_that("without knowledge the reader says what to install", {
  local_mocked_bindings(fdis_knowledge_installed = function() FALSE)
  f <- fdis_files()
  expect_error(pk_records_fdis(f$passes, f$pass_catch, f$sites, f$codes, survey = "s"), "knowledge")
})
