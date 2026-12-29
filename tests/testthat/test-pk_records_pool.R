# pk_records_pool() on tables worked by hand, and on tables drawn at random against the names'
# own histories put together (peek#161).

# #161's example: two sites of one visit, two passes each. Dolly Varden and bull trout are
# caught apart, and the last pass caught nothing.
char_passes <- function() {
  rec(site = c("a", "a", "b", "b"), visit = c("a1", "a1", "b1", "b1"), replicate = c("1", "2", "1", "2"),
      end = utc("2024-06-03 00:10:00"), effort = 600, effort_unit = "s", taxon = c("DV", "BT", "DV", NA),
      detected = c(1L, 1L, 1L, 0L), count = c(2, 1, 3, NA))
}

# Several names' histories put together cell by cell: detected where any detected it, else
# unknown where any is unknown, else not detected. Written from `pk_history_build()` on each name,
# never from the function under test.
put_together <- function(x, taxa, ...) {
  each <- lapply(taxa, function(taxon) pk_history_build(x, taxon, ...))
  out <- each[[1]]
  hit <- Reduce(`|`, lapply(each, function(h) h %in% 1L))
  unknown <- Reduce(`|`, lapply(each, is.na))
  out[] <- ifelse(hit, 1L, ifelse(unknown, NA_integer_, 0L))
  out
}

# The table with every visit and replicate of a site made a replicate of one visit, so a history
# built from it has one column: each site's state (as in test-pk_history_matrix.R).
one_visit <- function(x) {
  x$replicate <- paste(x$visit, x$replicate)
  x$visit <- "all"
  x
}

# A table drawn at random: sites of two visits of two replicates, where each of `taxa` is
# detected, not detected, unknown or has no row, beside a no-taxon row of 0 or `NA` on some.
# Timed: units of 14 days, each detection at one of a few hours, so two names often share a time,
# and a detected name now and then unknown for the rest of the unit. Not timed: units of a day.
draw_char <- function(timed, caught = 0.3, unknown = 0.2, taxa = c("BT", "DV", "BT/DV", "RB"), n_site = 3) {
  out <- list()
  for (site in seq_len(n_site)) {
    for (visit in 1:2) {
      for (replicate in 1:2) {
        start <- utc("2024-06-03 00:00:00") + 86400 * (site + 15 * (visit - 1)) + 3600 * site
        end <- start + 86400 * (if (timed) 14 else 1) - if (timed) 0 else 3600 * (site + 1)
        unit <- function(...) {
          rec(site = paste0("site", site), visit = paste0("v", visit), replicate = as.character(replicate),
              start = start, end = end, effort = 1, ...)
        }
        says <- sample(c("1", "0", "unknown", "none"), length(taxa), replace = TRUE,
                       prob = c(caught, 0.2, unknown, 0.8 - caught - unknown))
        rows <- list()
        for (k in which(says != "none")) {
          rows[[length(rows) + 1]] <- if (says[k] == "1") {
            n <- if (timed) sample.int(3, 1) else 1L
            time <- if (timed) start + 86400 * sample(c(0, 2, 5, 6, 9, 13), n) else utc(NA_character_)
            seen <- unit(time = time, taxon = taxa[k], detected = 1L, count = sample.int(5, n, replace = TRUE))
            if (timed && stats::runif(1) < unknown / 2) rbind(seen, unit(taxon = taxa[k], detected = NA)) else seen
          } else {
            unit(taxon = taxa[k], detected = if (says[k] == "0") 0L else NA, count = sample(c(0, NA), 1))
          }
        }
        blank <- if (length(rows)) sample(c("0", "unknown", "none"), 1, prob = c(0.4, unknown / 2, 0.6)) else "0"
        if (blank != "none") rows[[length(rows) + 1]] <- unit(detected = if (blank == "0") 0L else NA)
        out[[length(out) + 1]] <- do.call(rbind, rows)
      }
    }
  }
  x <- do.call(rbind, out)
  x <- x[sample.int(nrow(x)), ]
  rownames(x) <- NULL
  x$count[is.na(x$detected)] <- NA
  x
}

chars <- c("BT", "DV", "BT/DV")
# the names of `taxa` a table holds
held <- function(x, taxa = chars) taxa[taxa %in% x$taxon]

test_that("two names caught apart are read as one species, in the history and the catch", {
  x <- char_passes()
  expect_silent(got <- pk_records_pool(x, c("BT", "DV"), "char"))
  want <- x
  want$taxon <- c("char", "char", "char", NA)
  expect_identical(got, want)
  h <- pk_history_build(got, "char", visit = "replicate")
  expect_identical(unname(h), matrix(c(1L, 1L, 1L, 0L), 2))
  catch <- pk_history_build(got, "char", visit = "replicate", count = TRUE)
  expect_identical(unname(catch), matrix(c(2L, 3L, 1L, 0L), 2))
  # what is read without it: a pass that caught the other is a miss
  expect_identical(unname(pk_history_build(x, "BT", visit = "replicate")), matrix(c(0L, 0L, 1L, 0L), 2))
})

test_that("a unit says of the pool what its names say together, each case worked by hand", {
  x <- rbind(
    rec("both", taxon = c("BT", "DV"), detected = 1L, count = c(2, 3)),
    rec("caught, unknown", taxon = c("DV", "BT"), detected = c(NA, 1L), count = c(NA, 2)),
    rec("caught, not caught", taxon = c("BT", "DV"), detected = c(0L, 1L), count = c(0, 4)),
    rec("unknown, not caught", taxon = c("BT", "DV"), detected = c(NA, 0L), count = c(NA, 0)),
    rec("one not caught, unit unknown", taxon = c("BT", NA), detected = c(0L, NA), count = c(0, NA)),
    rec("neither caught, unit unknown", taxon = c("BT", "DV", NA), detected = c(0L, 0L, NA), count = c(0, 0, NA)),
    rec("neither caught", taxon = c("DV", "BT"), detected = 0L),
    rec("unit unknown", detected = NA),
    rec("nothing", detected = 0L),
    rec("another", taxon = "RB", detected = 1L, count = 1)
  )
  want <- rbind(
    rec("both", taxon = "char", detected = 1L, count = 5),
    rec("caught, unknown", taxon = "char", detected = 1L, count = 2),
    rec("caught, not caught", taxon = "char", detected = 1L, count = 4),
    rec("unknown, not caught", taxon = "char", detected = NA),
    rec("one not caught, unit unknown", taxon = c("char", NA), detected = NA),
    rec("neither caught, unit unknown", taxon = c("char", NA), detected = c(0L, NA), count = c(0, NA)),
    rec("neither caught", taxon = "char", detected = 0L),
    x[x$site %in% c("unit unknown", "nothing", "another"), ]
  )
  rownames(want) <- NULL
  expect_silent(got <- pk_records_pool(x, c("BT", "DV"), "char"))
  expect_identical(got, want)
  states <- c(both = 1L, "caught, unknown" = 1L, "caught, not caught" = 1L, "unknown, not caught" = NA,
              "one not caught, unit unknown" = NA, "neither caught, unit unknown" = 0L, "neither caught" = 0L,
              "unit unknown" = NA, nothing = 0L, another = 0L)
  h <- pk_history_build(got, "char")
  expect_identical(h[names(states), 1], states)

  # a name the survey never holds changes nothing and is said, whichever place it is given in
  for (taxa in list(c("BT", "DV", "BT/DV"), c("BT/DV", "BT", "DV"))) {
    expect_warning(more <- pk_records_pool(x, taxa, "char"), "names the taxon \"BT/DV\"", fixed = TRUE)
    expect_identical(more, want)
  }
  # one another survey of the table holds changes nothing here either: each survey is read alone
  other <- rec("both", survey = "t", taxon = "BT/DV", detected = 1L, count = 7)
  expect_silent(two <- pk_records_pool(rbind(x, other), chars, "char"))
  other$taxon <- "char"
  expect_identical(two, rbind(want, other))
  # and one this survey holds, with no row in the unit that cannot say, is unknown there
  here <- pk_records_pool(rbind(x, rec("elsewhere", taxon = "BT/DV", detected = 1L)), chars, "char")
  expect_identical(pk_history_build(here, "char")["neither caught, unit unknown", 1], NA_integer_)
  expect_identical(pk_history_build(here, "char")["neither caught", 1], 0L)
})

test_that("a pool's history is its names' own put together, for every kind of visit", {
  set.seed(161)
  cells <- c()
  alone <- 0
  for (i in 1:30) {
    timed <- i %% 2 == 0
    x <- draw_char(timed)
    taxa <- held(x)
    p <- suppressWarnings(pk_records_pool(x, chars, "char"))
    expect_identical(pk_records_check(p), p)
    kinds <- c(
      list(list(), list(visit = "replicate"), list(replicate = TRUE), list(visit = 1), list(visit = 3)),
      list(list(visit = 7, from = "site", min_share = 0.5))
    )
    for (kind in kinds) {
      got <- do.call(pk_history_build, c(list(p, "char"), kind))
      expect_identical(got, do.call(put_together, c(list(x, taxa), kind)), label = paste(i, deparse(kind)))
      cells <- c(cells, got)
    }
    # another species reads as it did
    if ("RB" %in% x$taxon) {
      expect_identical(pk_history_build(p, "RB", visit = "replicate"), pk_history_build(x, "RB", visit = "replicate"))
    }
    # the catch is the sum over the names caught, and unknown only where the pool is
    each <- lapply(taxa, function(taxon) pk_history_build(x, taxon, visit = "replicate", count = TRUE))
    sums <- Reduce(`+`, lapply(each, function(h) ifelse(is.na(h), 0L, h)))
    sums[is.na(pk_history_build(p, "char", visit = "replicate"))] <- NA
    expect_identical(pk_history_build(p, "char", visit = "replicate", count = TRUE), sums)
    alone <- alone + any(vapply(taxa, function(taxon) {
      !identical(pk_history_build(x, taxon), pk_history_build(p, "char"))
    }, logical(1)))
  }
  # the drawn tables hold every state, and pooling changes what they say
  says <- c(table(factor(cells, c(0, 1)), useNA = "always"))
  expect_gt(min(says), 100)
  expect_gt(alone, 25)
})

test_that("the species matrix of a pool is each site's names put together", {
  set.seed(59)
  compared <- c()
  for (i in 1:40) {
    x <- draw_char(timed = i %% 2 == 0, caught = 0.08, unknown = 0.02, n_site = 5)
    taxa <- held(x)
    if (!"RB" %in% x$taxon) next
    p <- suppressWarnings(pk_records_pool(x, chars, "char"))
    want <- rbind(char = put_together(one_visit(x), taxa)[, 1], RB = pk_history_build(one_visit(x), "RB")[, 1])
    known <- !is.na(colSums(want))
    if (!any(known)) next
    got <- suppressWarnings(pk_history_matrix(p, c("char", "RB"), drop_unknown = TRUE))
    expect_identical(got, want[, known, drop = FALSE])
    compared <- c(compared, got["char", ])
  }
  expect_gt(sum(compared == 1L), 50)
  expect_gt(sum(compared == 0L), 30)
})

test_that("a camera that saw one name and cannot say of the other stays unknown in the weeks it saw neither", {
  # out three weeks: BT seen on the second day, DV not known
  x <- rec(end = utc("2024-06-24 00:00:00"), time = c(utc("2024-06-04 12:00:00"), utc(NA_character_)),
           taxon = c("BT", "DV"), detected = c(1L, NA), count = c(1, NA))
  p <- pk_records_pool(x, c("BT", "DV"), "char")
  want <- x
  want$taxon <- "char"
  expect_identical(p, want)
  expect_identical(unname(pk_history_build(p, "char", visit = 7)), matrix(c(1L, NA, NA), 1))
  # with the two unknown of it, one row says so
  x3 <- rbind(x, rec(end = utc("2024-06-24 00:00:00"), taxon = "BT/DV", detected = NA))
  expect_identical(pk_records_pool(x3, chars, "char"), want)
  # where the other was looked for and not seen, those weeks are misses
  x$detected[2] <- 0L
  p <- pk_records_pool(x, c("BT", "DV"), "char")
  expect_identical(p, want[1, ])
  expect_identical(unname(pk_history_build(p, "char", visit = 7)), matrix(c(1L, 0L, 0L), 1))
})

test_that("names at one time are one row with their counts added, and at two times two rows", {
  noon <- utc("2024-06-04 12:00:00")
  no_time <- utc(NA_character_)
  seen <- function(time, taxon, count) rec(time = time, taxon = taxon, detected = 1L, count = count)
  pool <- function(...) pk_records_pool(rbind(...), c("BT", "DV"), "char")
  expect_identical(pool(seen(noon, "BT", 2), seen(noon, "DV", 3)), seen(noon, "char", 5))
  # a count that is missing gives no count, and a catch refuses it
  none <- pool(seen(noon, "BT", 2), seen(noon, "DV", NA))
  expect_identical(none, seen(noon, "char", NA_real_))
  none$replicate <- "1"
  expect_error(pk_history_build(none, "char", visit = "replicate", count = TRUE), "have no `count`")
  # an untimed detection beside a timed one, and two under a second apart, are two detections
  expect_identical(pool(seen(no_time, "BT", 2), seen(noon, "DV", 3)), seen(c(no_time, noon), "char", c(2, 3)))
  expect_identical(pool(seen(noon, "BT", 2), seen(noon + 0.25, "DV", 3)), seen(noon + c(0, 0.25), "char", c(2, 3)))
  # an untimed detection leaves no room for an unknown row, which the table check would refuse
  expect_identical(pool(seen(no_time, "BT", 2), rec(taxon = "DV", detected = NA)), seen(no_time, "char", 2))
})

test_that("a pooled row sits where its first row was, and every other row is as it was", {
  x <- rbind(
    rec("b", taxon = "RB", detected = 1L, count = 1),
    rec("a", taxon = "DV", detected = 1L, count = 1),
    rec("b", taxon = "DV", detected = 1L, count = 2),
    rec("a", taxon = "RB", detected = NA),
    rec("a", taxon = "BT", detected = 1L, count = 4),
    rec("c", detected = 0L),
    rec("b", taxon = "BT", detected = 0L)
  )
  want <- x[c(1:4, 6), ]
  want$taxon[2:3] <- "char"
  want$count[2] <- 5
  rownames(want) <- NULL
  expect_identical(pk_records_pool(x, c("BT", "DV"), "char"), want)
})

test_that("a column of the table's own is kept where the merged rows agree, and is NA where they differ", {
  x <- rbind(
    rec("a", taxon = c("BT", "DV"), detected = 1L, count = 1),
    rec("b", taxon = c("DV", "RB"), detected = 1L, count = 1)
  )
  x$utc_offset <- -7
  x$KEY <- c("k1", "k1", "k2", "k2")
  x$length_mm <- c(200, 310, 150, 90)
  x$when <- as.Date("2024-06-03") + c(0, 1, 2, 3)
  x$group <- factor(c("u", "v", "u", "v"))
  x$some <- c(NA, 1, 2, 3)
  x$tags <- list("p", "p", c("q", "r"), "s")
  x$total <- tapply(c(2, 2, 5, 6), 1:4, sum)
  x$each <- tapply(c(2, 3, 5, 6), 1:4, sum)
  x$xy <- matrix(c(1L, 1L, 3L, 4L, 5:8), 4)
  p <- pk_records_pool(x, c("BT", "DV"), "char")
  expect_identical(p$taxon, c("char", "char", "RB"))
  expect_identical(p$utc_offset, c(-7, -7, -7))
  expect_identical(p$KEY, c("k1", "k2", "k2"))
  # a row nothing was merged into keeps all it had
  expect_identical(p$length_mm, c(NA, 150, 90))
  expect_identical(p$when, as.Date(c(NA, "2024-06-05", "2024-06-06")))
  expect_identical(p$group, factor(c(NA, "u", "v")))
  expect_identical(p$some, c(NA, 2, 3))
  expect_identical(p$tags, list(NA, c("q", "r"), "s"))
  # an array of one dimension, as tapply() gives
  expect_identical(as.vector(p$total), c(2, 5, 6))
  expect_identical(as.vector(p$each), c(NA, 5, 6))
  expect_identical(p$xy, rbind(c(NA, NA), c(3L, 7L), c(4L, 8L)))
})

test_that("a count is a number, none where the pool is unknown, and 0 only where every row has it", {
  x <- rec(c("a", "a", "b", "c", "c", "d", "d"), taxon = c("BT", "DV", "BT", "BT", "DV", "BT", "DV"),
           detected = c(1L, 1L, NA, 0L, 0L, 0L, 0L), count = c(1L, 2L, 4L, 0L, NA, 0L, 0L))
  expect_type(x$count, "integer")
  p <- pk_records_pool(x, c("BT", "DV"), "char")
  expect_identical(p$count, c(3, NA, NA, 0))
  expect_identical(p$detected, c(1L, NA, 0L, 0L))
})

test_that("a table whose offsets the history refuses is refused, so pooling cannot hide it", {
  for (bad in bad_offsets) {
    x <- rec(taxon = c("BT", "DV"), detected = c(1L, 0L))
    x$utc_offset <- bad$offset
    expect_error(pk_records_pool(x, c("BT", "DV"), "char"), bad$says, fixed = TRUE)
  }
})

test_that("electrofishing passes are pooled with the joint code and without it", {
  skip_if_not_installed("knowledge", "0.22.0")
  t <- fdis_tables()
  t$codes <- rbind(t$codes, data.frame(code = "BT/DV", name = "Bull Trout or Dolly Varden", catch_class = "fish",
                                       species_group = "char", blocks_absence_of = NA))
  # visit 1_1_1 catches bull trout, Dolly Varden and the joint code on its three passes; visit
  # 4_1_1 both species, an unidentified fish, and Dolly Varden beside an unidentified fish
  t$pass_catch$species_code[t$pass_catch$KEY == "1_1_1_1_2"] <- "DV"
  t$pass_catch$species_code[t$pass_catch$KEY == "1_1_1_1_3"] <- "BT/DV"
  t$pass_catch$species_code[t$pass_catch$KEY == "4_1_1_1_2"] <- "AF"
  both <- t$pass_catch[t$pass_catch$KEY == "4_1_1_1_1", ]
  both$species_code <- "BT"
  both$n_counted <- both$n_caught <- 2
  t$pass_catch <- rbind(t$pass_catch, both)
  x <- read_fdis(t)
  catch <- function(taxa) {
    p <- pk_records_pool(x, taxa, "char")
    h <- pk_history_build(p, "char", visit = "replicate", count = TRUE)
    seen <- pk_history_build(p, "char", visit = "replicate")
    expect_identical(is.na(h), is.na(seen))
    expect_identical(h > 0, seen == 1L)
    h[] <- h[order(sub(".* / ", "", rownames(h)), method = "radix"), ]
    unname(h)
  }
  # visits 1 to 7: "no fish caught" is 0, no catch record unknown, rainbow trout alone 0, and a
  # char of no species (SLV) hides both
  want <- rbind(c(10L, 5L, 2L), c(0L, NA, NA), c(NA, NA, NA), c(5L, NA, 4L), c(0L, NA, NA), c(0L, NA, NA),
                c(NA, NA, NA))
  expect_identical(catch(chars), want)
  # left out, the joint code hides both of the others on the pass that caught only it
  want[1, 3] <- NA
  expect_identical(catch(c("BT", "DV")), want)
  # each pass keeps its own columns
  p <- pk_records_pool(x, chars, "char")
  expect_identical(p$KEY[p$taxon %in% "char" & p$detected %in% 1L],
                   c("1_1_1_1_1", "1_1_1_1_2", "1_1_1_1_3", "4_1_1_1_1", "4_1_1_2_1"))
})

test_that("a name in its Latin-1 and UTF-8 spellings is one name, in a C locale too", {
  x <- rbind(
    rec("a", taxon = river_latin1(), detected = 1L, count = 1),
    rec("b", taxon = river_utf8(), detected = 1L, count = 1),
    rec("b", taxon = "DV", detected = 1L, count = 1)
  )
  in_both_locales(function() {
    for (one in c(river_latin1(), river_utf8())) {
      expect_silent(p <- pk_records_pool(x, c("DV", one), "char"))
      expect_identical(p$taxon, c("char", "char"))
      expect_identical(p$count, c(1, 2))
      expect_error(pk_records_pool(x, "DV", one), "already names a taxon")
    }
  })
})

test_that("a pool may take one of its names, hold one name, and be pooled again", {
  x <- char_passes()
  p <- pk_records_pool(x, c("BT", "DV"), "char")
  taken <- pk_records_pool(x, c("BT", "DV"), "BT")
  expect_identical(taken$taxon, c("BT", "BT", "BT", NA))
  expect_identical(taken[names(taken) != "taxon"], p[names(p) != "taxon"])
  expect_identical(pk_records_pool(x, c("BT", "DV", "BT"), "char"), p)
  one <- pk_records_pool(x, "DV", "dolly")
  expect_identical(one$taxon, c("dolly", "BT", "dolly", NA))
  # in two steps as in one
  set.seed(23)
  for (i in 1:10) {
    y <- draw_char(timed = TRUE)
    step <- suppressWarnings(pk_records_pool(y, c("BT", "DV"), "char"))
    step <- suppressWarnings(pk_records_pool(step, c("char", "BT/DV"), "all"))
    whole <- suppressWarnings(pk_records_pool(y, chars, "all"))
    expect_identical(pk_history_build(step, "all", visit = 3), pk_history_build(whole, "all", visit = 3))
  }
})

test_that("pooling before a cut at a day of the year or after it gives one history", {
  set.seed(79)
  cut_up <- 0
  for (i in 1:10) {
    x <- draw_char(timed = TRUE)
    pool <- function(x) suppressWarnings(pk_records_pool(x, chars, "char"))
    cut <- function(x) pk_history_units(x, cuts = "06-10")
    first <- pk_history_build(cut(pool(x)), "char", visit = 3)
    expect_identical(pk_history_build(pool(cut(x)), "char", visit = 3), first)
    cut_up <- cut_up + (nrow(first) > length(unique(x$site)))
  }
  expect_identical(cut_up, 10)
})

test_that("what cannot be pooled is refused, with the reason", {
  x <- rec(taxon = c("BT", "DV", "RB"), detected = 1L)
  both <- c("BT", "DV")
  expect_error(pk_records_pool(x, both, "RB"), "already names a taxon \"RB\"")
  expect_error(pk_records_pool(x[setdiff(names(x), "effort")], both, "char"), "not a detection-record table")
  # and before its rows are made one, which would hide what it says twice, or both ways
  expect_error(pk_records_pool(rec(taxon = "BT", detected = c(1L, 1L)), "BT", "char"), "repeat a taxon")
  expect_error(pk_records_pool(rec(taxon = "BT", detected = c(1L, 0L)), "BT", "char"), "both detected and not")
  timed <- x
  timed$time <- utc("2024-06-04 12:00:00")
  expect_error(pk_records_pool(pk_events_group(timed, window = 30), both, "char"), "pool.* before")
  for (bad in list(NULL, character(), factor("BT"), 1, NA, c("BT", NA))) {
    expect_error(pk_records_pool(x, bad, "char"), "`taxa` must", label = deparse(bad))
  }
  for (blank in c("", " ", "\t", "\u00a0")) {
    expect_error(pk_records_pool(x, c("BT", blank), "char"), "`taxa` has a name", label = deparse(blank))
    expect_error(pk_records_pool(x, both, blank), "`name` is empty", label = deparse(blank))
  }
  for (bad in list(NULL, character(), NA_character_, c("a", "b"), 1)) {
    expect_error(pk_records_pool(x, both, bad), "`name` must", label = deparse(bad))
  }
})

test_that("a name in no row is said, and a table with nothing to pool comes back as it was", {
  x <- rec(c("a", "b"), taxon = c("RB", NA), detected = c(1L, 0L), count = c(1L, NA))
  x$KEY <- c("k1", "k2")
  said <- testthat::capture_warnings(got <- pk_records_pool(x, c("BT", "DV"), "char"))
  expect_length(said, 1)
  expect_match(said, "\"BT\", \"DV\"", fixed = TRUE)
  expect_identical(got, x)
  expect_silent(none <- pk_records_pool(x[0, ], c("BT", "DV"), "char"))
  expect_identical(none, pk_records_check(x[0, ]))
})
