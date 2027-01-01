# A history with nothing but its cells: no `truth`, no labels, no names.
bare <- function(y) {
  for (a in c("truth", "visits", "replicates")) attr(y, a) <- NULL
  unname(y)
}

test_that("a history written out as records is built back cell for cell", {
  set.seed(11)
  y <- pk_sim_occupancy(30, 12, psi = 0.6, p = 0.4, missing = 0.2)
  x <- records_from_history(y)
  expect_true(anyNA(y))
  expect_identical(nrow(unique(x[c("site", "visit")])), sum(!is.na(y)))
  h <- pk_history_build(x, taxon = "deer")
  expect_identical(bare(h), bare(y))
  expect_type(h, "integer")
  expect_identical(rownames(h), sprintf("site%03d", 1:30))
  expect_identical(colnames(h), as.character(1:12))
  # the other taxon: seen where the helper wrote it, on a visit that did not detect deer
  odd <- (row(y) + col(y)) %% 2 == 1
  expect_identical(bare(pk_history_build(x, taxon = "bear")), bare(ifelse(y == 0L & odd, 1L, 0L * y)))
  # the same answer with each visit's day as the visit
  d <- pk_history_build(x, taxon = "deer", visit = 1)
  expect_identical(bare(d), bare(y))
  expect_identical(colnames(d)[c(1, 12)], c("2024-06-03", "2024-06-14"))
})

test_that("the history built is the one the fit takes, and gives the same estimates", {
  skip_if_not_installed("unmarked")
  set.seed(12)
  y <- pk_sim_occupancy(80, 5, psi = 0.6, p = 0.4, missing = 0.1)
  h <- pk_history_build(records_from_history(y), taxon = "deer")
  expect_identical(pk_fit_occupancy(h, nsim = 0)$estimates, pk_fit_occupancy(y, nsim = 0)$estimates)
})

test_that("a unit says detected, not detected or unknown, and no unit says nothing", {
  x <- rbind(
    pass("1", taxon = "trout", detected = 1L, count = 4),
    pass("2", taxon = "trout", detected = 0L),
    # another code on the pass hides trout
    pass("3", taxon = c("trout", "char"), detected = c(NA, 1L)),
    # no catch record at all
    pass("4", detected = NA),
    # "no fish caught"
    pass("5"),
    # only another species caught: trout was looked for and not found
    pass("6", taxon = "char", detected = 1L),
    # trout looked for and not found, on a pass that cannot speak for anything else
    pass("7", taxon = c("trout", NA), detected = c(0L, NA)),
    pass(c("1", "2"), visit = "v2", taxon = "char", detected = 1L)
  )
  h <- pk_history_build(x, taxon = "trout", visit = "replicate")
  expect_identical(dimnames(h), list(c("a / v1", "a / v2"), as.character(1:7)))
  expect_identical(unname(h[1, ]), c(1L, 0L, NA, NA, 0L, 0L, 0L))
  expect_identical(unname(h[2, ]), c(0L, 0L, NA, NA, NA, NA, NA))
  expect_identical(
    unname(pk_history_build(x, taxon = "char", visit = "replicate")[1, ]), c(0L, 0L, 1L, NA, 0L, 1L, NA)
  )
  # a unit that detected the taxon and also says it cannot be sure of it: detected
  both <- rbind(
    rec(time = utc("2024-06-04 05:00:00"), taxon = "deer", detected = 1L), rec(taxon = "deer", detected = NA)
  )
  expect_identical(unname(pk_history_build(both, taxon = "deer")[1, ]), 1L)
})

test_that("a visit's replicates are read together: any detection, else any unknown, else none", {
  pcr <- function(site, results, visit = "s1") {
    rec(site = site, visit = visit, replicate = as.character(seq_along(results)), start = utc(NA_character_),
        end = utc(NA_character_), effort = NA_real_, effort_unit = NA_character_, taxon = "goby",
        detected = results)
  }
  x <- rbind(
    pcr("a", c(0L, 1L, NA)), pcr("b", c(0L, 0L, 0L)), pcr("c", c(0L, NA, 0L)), pcr("d", c(NA, NA, NA)),
    pcr("a", c(0L, 0L), visit = "s2")
  )
  h <- pk_history_build(x, taxon = "goby")
  expect_identical(dimnames(h), list(c("a", "b", "c", "d"), c("s1", "s2")))
  expect_identical(unname(h[, "s1"]), c(1L, 0L, NA, NA))
  expect_identical(unname(h[, "s2"]), c(0L, NA, NA, NA))
  # by replicate, a sample with fewer PCRs is NA where it has none
  r <- pk_history_build(x, taxon = "goby", visit = "replicate")
  expect_identical(rownames(r), c("a / s1", "a / s2", "b / s1", "c / s1", "d / s1"))
  expect_identical(unname(r["a / s2", ]), c(0L, 0L, NA))
})

test_that("columns are in time order, then in the order of their labels, whatever the row order", {
  set.seed(13)
  # numbers as labels: 10 comes after 9, not after 1
  x <- pass(as.character(1:12), taxon = "trout", detected = rep(c(1L, 0L), 6))
  h <- pk_history_build(x[sample.int(12), ], taxon = "trout", visit = "replicate")
  expect_identical(colnames(h), as.character(1:12))
  expect_identical(unname(h[1, ]), rep(c(1L, 0L), 6))
  # text labels in text order
  x <- pass(c("C", "A", "B"), taxon = "trout", detected = c(1L, 0L, NA))
  expect_identical(pk_history_build(x, taxon = "trout", visit = "replicate")[1, ], c(A = 0L, B = NA, C = 1L))
  # replicates are ordered by label alone: pass 2 is the second column, whenever it was fished
  x <- rbind(
    pass("2", taxon = "trout", detected = 1L),
    rec(replicate = "1", start = utc("2024-06-05 00:00:00"), end = utc("2024-06-05 00:00:00"), effort = 300,
        effort_unit = "s", taxon = "trout", detected = 0L)
  )
  expect_identical(pk_history_build(x, taxon = "trout", visit = "replicate")[1, ], c(`1` = 0L, `2` = 1L))
  # a site's visits are rows in the order they were made, not the order of their names
  x <- rbind(
    pass("1", visit = "a", taxon = "trout", detected = 1L),
    rec(visit = "z", replicate = "1", start = utc("2024-05-01 00:00:00"), end = utc("2024-05-01 00:00:00"),
        effort = 300, effort_unit = "s", taxon = "trout", detected = 0L)
  )
  expect_identical(pk_history_build(x, taxon = "trout", visit = "replicate")[, 1], c(`a / z` = 0L, `a / a` = 1L))
  # a " / " inside a name joins no two rows
  x <- rbind(
    pass("1", visit = "c", taxon = "trout", detected = 1L)[rep(1, 2), ],
    pass("1", visit = "b / c", taxon = "trout", detected = 0L)
  )
  x$site[2] <- "a / b"
  h <- pk_history_build(x, taxon = "trout", visit = "replicate")
  expect_identical(dim(h), c(3L, 1L))
  expect_identical(unname(h[, 1]), c(0L, 1L, 1L))
  # a set of labels that are not all numbers is ordered as text
  x <- pass(c("b", "10", "2"), taxon = "trout", detected = 0L)
  expect_identical(colnames(pk_history_build(x, taxon = "trout", visit = "replicate")), c("10", "2", "b"))
  # a visit is placed by the earliest start any site gives it
  x <- rbind(
    camera("a", "2024-06-01 00:00:00", "2024-06-02 00:00:00", visit = "late"),
    camera("b", "2024-07-30 00:00:00", "2024-07-31 00:00:00", visit = "late"),
    camera("a", "2024-06-15 00:00:00", "2024-06-16 00:00:00", visit = "early"),
    camera("b", "2024-06-15 00:00:00", "2024-06-16 00:00:00", visit = "early")
  )
  expect_warning(h <- pk_history_build(x, taxon = "deer"), "No row of `x` names")
  expect_identical(colnames(h), c("late", "early"))
  # a start beats a label
  x <- rbind(
    rec(visit = "z", start = utc("2024-06-03 00:00:00"), end = utc("2024-06-04 00:00:00"), effort = 1),
    rec(visit = "a", start = utc("2024-06-10 00:00:00"), end = utc("2024-06-11 00:00:00"), effort = 1,
        time = utc("2024-06-10 05:00:00"), taxon = "deer", detected = 1L)
  )
  expect_identical(pk_history_build(x, taxon = "deer")[1, ], c(z = 0L, a = 1L))
})

test_that("rows are the sites in text order, whatever order the table is in", {
  x <- rbind(camera("site10", "2024-06-03 00:00:00", "2024-06-10 00:00:00"),
             camera("Site2", "2024-06-03 00:00:00", "2024-06-10 00:00:00"),
             camera("site1", "2024-06-03 00:00:00", "2024-06-10 00:00:00", "2024-06-05 12:00:00"))
  h <- pk_history_build(x, taxon = "deer", visit = 7)
  expect_identical(rownames(h), c("Site2", "site1", "site10"))
  expect_identical(unname(h[, 1]), c(0L, 1L, 0L))
})

test_that("visits of a number of days are cut from midnight UTC on the survey's first day", {
  x <- rbind(
    # out three weeks from 16:00 on the first day: seen in the first and third weeks
    camera("a", "2024-06-03 16:00:00", "2024-06-24 16:00:00", c("2024-06-04 02:00:00", "2024-06-18 23:00:00")),
    # out for the second week only, taken down as the third begins
    camera("b", "2024-06-10 00:00:00", "2024-06-17 00:00:00"),
    # swapped half way through the second week; seen by the second camera
    camera("c", "2024-06-03 00:00:00", "2024-06-13 12:00:00", visit = "c-1"),
    camera("c", "2024-06-13 12:00:00", "2024-06-17 00:00:00", "2024-06-16 08:00:00", visit = "c-2"),
    # a camera that failed: its unit cannot say
    rec(site = "d", visit = "d-1", start = utc("2024-06-03 00:00:00"), end = utc("2024-06-10 00:00:00"),
        detected = NA)
  )
  h <- pk_history_build(x, taxon = "deer", visit = 7)
  expect_identical(colnames(h), c("2024-06-03", "2024-06-10", "2024-06-17", "2024-06-24"))
  expect_identical(unname(h["a", ]), c(1L, 0L, 1L, 0L))
  expect_identical(unname(h["b", ]), c(NA, 0L, NA, NA))
  expect_identical(unname(h["c", ]), c(0L, 1L, NA, NA))
  expect_identical(unname(h["d", ]), c(NA_integer_, NA, NA, NA))
  # a unit's own row for the taxon speaks for the periods it did not detect it in: a camera
  # that saw deer in its first week and could not tell them from elk after that
  unsure <- rbind(
    camera("e", "2024-06-03 00:00:00", "2024-06-17 00:00:00", "2024-06-04 05:00:00"),
    rec(site = "e", visit = "e-1", start = utc("2024-06-03 00:00:00"), end = utc("2024-06-17 00:00:00"),
        taxon = "deer", detected = NA)
  )
  expect_identical(unname(pk_history_build(unsure, taxon = "deer", visit = 7)[1, ]), c(1L, NA))
  # seen on the instant a camera was swapped, which is also where a week ends: the detection
  # stays with the camera that made it, in the week that was ending
  swap <- rbind(
    camera("f", "2024-06-03 00:00:00", "2024-06-10 00:00:00", "2024-06-10 00:00:00", visit = "f-1"),
    camera("f", "2024-06-10 00:00:00", "2024-06-17 00:00:00", visit = "f-2")
  )
  expect_identical(unname(pk_history_build(swap, taxon = "deer", visit = 7)[1, ]), c(1L, 0L))
  # one camera set at 16:00: its weeks still run from midnight on its first day, so its three
  # weeks out reach into a fourth
  alone <- pk_history_build(x[x$site == "a", ], taxon = "deer", visit = 7)
  expect_identical(colnames(alone), c("2024-06-03", "2024-06-10", "2024-06-17", "2024-06-24"))
  expect_identical(unname(alone[1, ]), c(1L, 0L, 1L, 0L))
  # a number that is 7 to all but its last digit cuts the same weeks as 7
  expect_false(0.07 * 100 == 7)
  expect_identical(pk_history_build(x, taxon = "deer", visit = 0.07 * 100), h)
  # a visit longer than the survey is one column, named by the survey's first day
  expect_identical(colnames(pk_history_build(x, taxon = "deer", visit = 1e308)), "2024-06-03")
  # the same cameras by fortnight
  h14 <- pk_history_build(x, taxon = "deer", visit = 14)
  expect_identical(colnames(h14), c("2024-06-03", "2024-06-17"))
  expect_identical(unname(h14["a", ]), c(1L, 1L))
  expect_identical(unname(h14["c", ]), c(1L, NA))
  # a camera that failed beside one that did not: the period is unknown, never empty
  both <- rbind(x, camera("d", "2024-06-03 00:00:00", "2024-06-10 00:00:00", visit = "d-2"))
  expect_identical(unname(pk_history_build(both, taxon = "deer", visit = 7)["d", ]), c(NA_integer_, NA, NA, NA))
})

test_that("a detection is placed by its time, on any machine, and one at a unit's end stays in it", {
  x <- rbind(
    # Sunday 23:30 UTC, the last half hour of the first week
    camera("a", "2024-06-03 00:00:00", "2024-06-17 00:00:00", "2024-06-09 23:30:00"),
    # seen on the instant the camera came down, which is also the instant a week ends
    camera("b", "2024-06-03 00:00:00", "2024-06-10 00:00:00", "2024-06-10 00:00:00")
  )
  local({
    old <- Sys.getenv("TZ", unset = NA)
    on.exit(if (is.na(old)) Sys.unsetenv("TZ") else Sys.setenv(TZ = old))
    for (tz in c("UTC", "America/Vancouver", "Pacific/Auckland")) {
      Sys.setenv(TZ = tz)
      h <- pk_history_build(x, taxon = "deer", visit = 7)
      expect_identical(colnames(h), c("2024-06-03", "2024-06-10"), label = tz)
      expect_identical(unname(h["a", ]), c(1L, 0L), label = tz)
      expect_identical(unname(h["b", ]), c(1L, NA), label = tz)
    }
  })
})

test_that("a detection with no time is placed only where its unit holds one visit", {
  x <- rec(end = utc("2024-06-10 00:00:00"), effort = 7, taxon = "deer", detected = 1L)
  expect_identical(unname(pk_history_build(x, taxon = "deer", visit = 7)[1, ]), 1L)
  # in a unit that begins in the survey's second week, it is a detection in that week
  later <- rbind(x, rec(site = "b", start = utc("2024-06-10 00:00:00"), end = utc("2024-06-17 00:00:00"),
                        effort = 7, taxon = "deer", detected = 1L))
  expect_identical(unname(pk_history_build(later, taxon = "deer", visit = 7)["b", ]), c(NA, 1L))
  expect_error(
    pk_history_build(x, taxon = "deer", visit = 2),
    "1 detections of \"deer\" have no `time`, in survey units that span more than one visit of 2 days", fixed = TRUE
  )
})

test_that("a taxon the table never names gives a warning and a history with no detection", {
  x <- rbind(camera("a", "2024-06-03 00:00:00", "2024-06-10 00:00:00", "2024-06-05 12:00:00"),
             rec(site = "b", detected = NA))
  expect_warning(h <- pk_history_build(x, taxon = "Deer"), "No row of `x` names the taxon \"Deer\"", fixed = TRUE)
  expect_identical(unname(h[, 1]), c(0L, NA))
  expect_no_warning(pk_history_build(x, taxon = "deer"))
})

test_that("a history holds only 0, 1 and NA, and a table with no rows gives an empty one", {
  set.seed(14)
  x <- records_from_history(pk_sim_occupancy(15, 4, psi = 0.5, p = 0.5, missing = 0.3))
  for (visit in list("visit", 1, 2)) {
    h <- pk_history_build(x, taxon = "deer", visit = visit)
    expect_true(is.matrix(h) && is.integer(h))
    expect_true(all(h %in% c(0L, 1L, NA)))
    expect_null(attr(h, "truth"))
  }
  none <- pk_history_build(rec()[0, ], taxon = "deer")
  expect_identical(dim(none), c(0L, 0L))
  expect_type(none, "integer")
})

test_that("with the replicates kept apart, a survey written out as records is built back cell for cell", {
  set.seed(31)
  y <- pk_sim_multiscale(20, c(rep(3, 8), rep(12, 12)), 4, psi = 0.6, theta = 0.6, p = 0.5, missing = 0.2)
  x <- records_from_array(y)
  expect_true(anyNA(x$taxon))
  h <- pk_history_build(x, taxon = "goby", replicate = TRUE)
  expect_true(is.array(h))
  expect_identical(dim(h), c(20L, 12L, 4L))
  expect_type(h, "integer")
  # the survey has gaps, which positions close, so it is the labels that put it back
  back <- array_by_label(h, as.character(1:12), as.character(1:4))
  expect_false(identical(bare(h), bare(y)))
  expect_identical(back, bare(y))
  # the dimensions are places: a site's first sample, a sample's first replicate
  expect_identical(dimnames(h), list(sprintf("site%03d", 1:20), as.character(1:12), as.character(1:4)))
  expect_identical(dimnames(attr(h, "visits")), dimnames(h)[1:2])
  expect_identical(dimnames(attr(h, "replicates")), dimnames(h))
  # a label wherever there is a unit, and nowhere else: no gap within a site or a sample
  expect_identical(is.na(attr(h, "replicates")), is.na(h))
  expect_identical(unname(is.na(attr(h, "visits"))), unname(is.na(h[, , 1])))
  closed <- function(v) !is.unsorted(is.na(v))
  expect_true(all(apply(h, 1:2, closed)))
  expect_true(all(apply(h[, , 1], 1, closed)))
  # read together, a sample's replicates are the sites x visits history
  flat <- pk_history_build(x, taxon = "goby")
  together <- apply(back, c(1, 2), function(v) if (all(is.na(v))) NA_integer_ else max(v, na.rm = TRUE))
  expect_identical(bare(flat), together)
  # and each sample's row of them is the history by replicate
  by_replicate <- pk_history_build(x, taxon = "goby", visit = "replicate")
  expect_identical(unname(by_replicate["site009 / 7", ]), back[9, 7, ])
  expect_identical(nrow(by_replicate), sum(!is.na(flat)))
})

test_that("with the replicates kept apart, ids unique to each sample and replicate give the survey's own size", {
  set.seed(33)
  y <- pk_sim_multiscale(30, 4, 3, psi = 0.6, theta = 0.6, p = 0.5)
  x <- records_from_array(y)
  x$visit <- paste0(x$site, "-s", x$visit)
  x$replicate <- paste0(x$visit, "-r", x$replicate)
  h <- pk_history_build(x, taxon = "goby", replicate = TRUE)
  expect_identical(dim(h), c(30L, 4L, 3L))
  expect_identical(bare(h), bare(y))
  expect_identical(attr(h, "visits")["site007", ], stats::setNames(paste0("site007-s", 1:4), 1:4))
  expect_identical(unname(attr(h, "replicates")["site007", "2", ]), paste0("site007-s2-r", 1:3))
})

test_that("with the replicates kept apart, samples and replicates are placed within their own site and sample", {
  pcr <- function(site, visit, day, replicate, detected) {
    rec(site = site, visit = visit, replicate = replicate, start = utc(paste(day, "00:00:00")),
        end = utc(paste(day, "00:00:00")), effort = NA_real_, effort_unit = NA_character_, taxon = "goby",
        detected = detected)
  }
  x <- rbind(
    # one pair of labels taken in one order at one site and the other way at the next
    pcr("a", "z", "2024-06-01", c("1", "2"), c(1L, 0L)), pcr("a", "m", "2024-06-10", c("1", "2"), c(0L, 0L)),
    pcr("b", "m", "2024-05-01", c("1", "2"), c(0L, 1L)), pcr("b", "z", "2024-06-20", c("10", "2"), c(1L, 0L)),
    # a sample of which only the last three replicates were run
    pcr("c", "q", "2024-06-05", c("6", "4", "5"), c(1L, 0L, 0L))
  )
  h <- pk_history_build(x, taxon = "goby", replicate = TRUE)
  expect_identical(dim(h), c(3L, 2L, 3L))
  expect_identical(unname(attr(h, "visits")), rbind(c("z", "m"), c("m", "z"), c("q", NA)))
  expect_identical(unname(h[, , 1]), rbind(c(1L, 0L), c(0L, 0L), c(0L, NA)))
  # replicate 10 after 2
  expect_identical(unname(attr(h, "replicates")["b", "2", ]), c("2", "10", NA))
  expect_identical(unname(h["b", "2", ]), c(0L, 1L, NA))
  # 4, 5 and 6 fill the first three places, and say so
  expect_identical(unname(attr(h, "replicates")["c", "1", ]), c("4", "5", "6"))
  expect_identical(unname(h["c", "1", ]), c(0L, 0L, 1L))
  # whatever order the rows come in
  expect_identical(pk_history_build(x[c(7, 3, 11, 1, 9, 5, 2, 10, 4, 8, 6), ], taxon = "goby", replicate = TRUE), h)
})

test_that("with the replicates kept apart, the array is the one the multi-scale fit takes", {
  set.seed(32)
  y <- pk_sim_multiscale(60, 4, 3, psi = 0.6, theta = 0.6, p = 0.5, missing = 0.1)
  h <- pk_history_build(records_from_array(y), taxon = "goby", replicate = TRUE)
  from_records <- pk_fit_multiscale(h, nsim = 0)
  direct <- pk_fit_multiscale(y, nsim = 0)
  # the gaps are closed, so the sums are added in another order: the last digits may move
  expect_equal(from_records$estimates, direct$estimates, tolerance = 1e-8)
  expect_equal(from_records$loglik, direct$loglik, tolerance = 1e-8)
  # a sample in the fit's states is a place, and the history's labels name it
  place <- from_records$states$sample[, c("site", "sample")]
  expect_false(anyNA(attr(h, "visits")[as.matrix(place)]))

  # with no gap to close the array is the one drawn
  y <- pk_sim_multiscale(60, 4, 3, psi = 0.6, theta = 0.6, p = 0.5)
  h <- pk_history_build(records_from_array(y), taxon = "goby", replicate = TRUE)
  from_records <- pk_fit_multiscale(h, nsim = 0)
  direct <- pk_fit_multiscale(y, nsim = 0)
  expect_identical(from_records$estimates, direct$estimates)
  # sites and samples are numbered by the row and column of the array, named or not
  expect_identical(from_records$states, direct$states)
  expect_identical(from_records$data$rows, direct$data$rows)
})

test_that("with the replicates kept apart, a cell is its own unit: detected, not detected, unknown or not run", {
  pcr <- function(site, results, visit = "s1", taxon = "goby") {
    rec(site = site, visit = visit, replicate = as.character(seq_along(results)), start = utc(NA_character_),
        end = utc(NA_character_), effort = NA_real_, effort_unit = NA_character_, taxon = taxon,
        detected = results)
  }
  x <- rbind(
    pcr("a", c(0L, 1L, NA)), pcr("b", c(0L, 0L, 0L)), pcr("a", c(0L, 0L), visit = "s2"),
    # a unit that recorded nothing, and one that says it cannot say
    pcr("c", 0L, taxon = NA_character_), pcr("c", NA, visit = "s2", taxon = NA_character_),
    # another species in a unit says nothing of this one but that the unit was run
    pcr("b", c(1L, 1L), visit = "s2", taxon = "pike")
  )
  h <- pk_history_build(x, taxon = "goby", replicate = TRUE)
  expect_identical(dimnames(h), list(c("a", "b", "c"), c("1", "2"), c("1", "2", "3")))
  expect_identical(unname(attr(h, "visits")), matrix(c("s1", "s2"), 3, 2, byrow = TRUE))
  expect_identical(unname(h["a", "1", ]), c(0L, 1L, NA))
  # a replicate that ran and cannot say has a label, and one not run has none
  expect_identical(unname(attr(h, "replicates")["a", "1", ]), c("1", "2", "3"))
  expect_identical(unname(attr(h, "replicates")["a", "2", ]), c("1", "2", NA))
  expect_identical(unname(h["b", "1", ]), c(0L, 0L, 0L))
  # a sample with two replicates has no third
  expect_identical(unname(h["a", "2", ]), c(0L, 0L, NA))
  expect_identical(unname(h["c", , 1]), c(0L, NA))
  expect_identical(unname(h["b", "2", ]), c(0L, 0L, NA))
  expect_identical(unname(pk_history_build(x, taxon = "pike", replicate = TRUE)["b", "2", ]), c(1L, 1L, NA))
  # replicates by their label: the tenth after the second
  many <- pcr("a", rep(c(0L, 1L), c(9, 1)))
  expect_identical(
    unname(attr(pk_history_build(many, taxon = "goby", replicate = TRUE), "replicates")[1, 1, ]), as.character(1:10)
  )
  expect_identical(unname(pk_history_build(many, taxon = "goby", replicate = TRUE)[1, 1, ]), rep(c(0L, 1L), c(9, 1)))
  # samples named apart at each site: each site's own fill its first columns
  apart <- rbind(pcr("a", c(0L, 1L), visit = "a-1"), pcr("a", c(0L, 0L), visit = "a-2"), pcr("b", 1L, visit = "b-1"))
  h <- pk_history_build(apart, taxon = "goby", replicate = TRUE)
  expect_identical(dimnames(h), list(c("a", "b"), c("1", "2"), c("1", "2")))
  expect_identical(unname(attr(h, "visits")), rbind(c("a-1", "a-2"), c("b-1", NA)))
  expect_identical(unname(h["a", , 2]), c(1L, 0L))
  expect_identical(unname(h["b", , 1]), c(1L, NA))
  # a table with no rows gives an array with none
  none <- pk_history_build(x[0, ], taxon = "goby", replicate = TRUE)
  expect_identical(dim(none), c(0L, 0L, 0L))
  expect_type(none, "integer")
  expect_identical(attr(none, "visits"), matrix(character(), 0, 0))
  expect_identical(attr(none, "replicates"), array(character(), c(0, 0, 0)))
})

test_that("what a history cannot be built from is refused, saying why", {
  deer <- rec(taxon = "deer", detected = 0L)
  expect_error(
    pk_history_build(pass("1", taxon = "deer", detected = 0L), taxon = "deer", visit = "replicate", replicate = TRUE),
    "`replicate = TRUE` keeps the replicates of each of the table's visits apart, so `visit` must be \"visit\"",
    fixed = TRUE
  )
  expect_error(
    pk_history_build(pass("1", taxon = "deer", detected = 0L), taxon = "deer", visit = 7, replicate = TRUE),
    "`replicate = TRUE` keeps the replicates of each of the table's visits apart", fixed = TRUE
  )
  expect_error(
    pk_history_build(
      rbind(rec(), pass("1", visit = "v2", taxon = "deer", detected = 0L)), taxon = "deer", replicate = TRUE
    ),
    "1 of 2 survey units have no `replicate`, so there are no replicates to keep apart", fixed = TRUE
  )
  expect_error(pk_history_build(deer, taxon = "deer", replicate = "yes"), "`replicate` must be a flag")
  expect_error(pk_history_build(deer, taxon = "deer", replicate = NA), "`replicate` must be a flag")

  x <- rbind(rec(), rec(survey = "t"))
  expect_error(pk_history_build(x, taxon = "deer"), "holds 2 surveys", fixed = TRUE)
  expect_error(
    pk_history_build(
      rbind(rec(), pass("1", visit = "v2", taxon = "deer", detected = 0L)), taxon = "deer", visit = "replicate"
    ),
    "1 of 2 survey units have no `replicate`", fixed = TRUE
  )
  undated <- rec(start = utc(NA_character_), end = utc(NA_character_), taxon = "deer", detected = 0L)
  expect_error(pk_history_build(undated, taxon = "deer", visit = 7), "1 of 1 survey units have none", fixed = TRUE)
  expect_error(pk_history_build(rec(site = NA_character_), taxon = "deer"), "is not a detection-record table")
  expect_error(pk_history_build(rec(), taxon = c("deer", "bear")), "taxon")
  expect_error(pk_history_build(rec(), taxon = NA_character_), "taxon")
  expect_error(pk_history_build(deer, taxon = "deer", visit = "week"), "`visit` must match", fixed = TRUE)
  # also on a table whose units all have a replicate, where "week" could be read as "replicate"
  expect_error(
    pk_history_build(pass("1", taxon = "deer", detected = 0L), taxon = "deer", visit = "week"),
    "`visit` must match", fixed = TRUE
  )
  expect_error(pk_history_build(deer, taxon = "deer", visit = c("visit", "replicate")), "`visit` must be a string")
  expect_error(pk_history_build(deer, taxon = "deer", visit = 0), "`visit` must be greater than or equal to 1")
  expect_error(pk_history_build(deer, taxon = "deer", visit = 0.5), "`visit` must be a whole number")
  expect_error(pk_history_build(deer, taxon = "deer", visit = 1.5), "`visit` must be a whole number")
  expect_error(pk_history_build(deer, taxon = "deer", visit = Inf), "`visit` must be less than Inf")
  expect_error(pk_history_build(deer, taxon = "deer", visit = c(7, 14)), "`visit` must be a whole number")
})

test_that("with count = TRUE, a removal survey written out as records is built back catch for catch", {
  set.seed(31)
  y <- pk_sim_removal(12, 11, n_fish = 30, p = 0.3)
  x <- records_from_catches(y)
  built <- pk_history_build(x, "coho", visit = "replicate", count = TRUE)
  expect_identical(dim(built), c(12L, 11L))
  expect_type(built, "integer")
  expect_identical(rownames(built), paste(sprintf("site%03d", 1:12), "v1", sep = " / "))
  # passes in label order as numbers: pass 10 is the tenth column, not the second
  expect_identical(colnames(built), as.character(1:11))
  expect_identical(unname(built), unname(matrix(as.integer(y), 12)))
  # the counts the fit takes, with the same estimates as the survey itself
  expect_equal(pk_fit_removal(built, nsim = 0)$estimates$estimate, pk_fit_removal(y, nsim = 0)$estimates$estimate)
  # and with the counts left out, the same table gives detected or not
  expect_identical(unname(pk_history_build(x, "coho", visit = "replicate")), unname(1L * (built > 0)))
})

test_that("with count = TRUE, a cell sums the catches of its units, is 0 where none was caught and NA where unknown", {
  x <- rbind(
    # two timed rows of one pass: fish recorded as they were netted
    rec(visit = "v1", replicate = "1", start = utc("2024-06-03 09:00:00"), end = utc("2024-06-03 11:00:00"),
        effort = 300, effort_unit = "s", time = utc(c("2024-06-03 09:30:00", "2024-06-03 10:30:00")),
        taxon = "coho", detected = 1L, count = c(7, 2)),
    pass("2", taxon = "coho", detected = 0L),
    pass("3"),
    pass("4", taxon = "coho", detected = NA_integer_),
    pass("5", taxon = "trout", detected = 1L, count = 4)
  )
  built <- pk_history_build(x, "coho", visit = "replicate", count = TRUE)
  expect_identical(unname(built[1, ]), c(9L, 0L, 0L, NA, 0L))
})

test_that("counts are refused where they cannot be read: another visit, replicates kept apart, a catch with no count", {
  x <- rbind(pass("1", taxon = "coho", detected = 1L, count = 5), pass("2", taxon = "coho", detected = 1L, count = 2))
  expect_error(pk_history_build(x, "coho", count = TRUE), "`count = TRUE`", fixed = TRUE)
  expect_error(pk_history_build(x, "coho", visit = 7, count = TRUE), "`count = TRUE`", fixed = TRUE)
  expect_error(pk_history_build(x, "coho", replicate = TRUE, count = TRUE), "`count = TRUE`", fixed = TRUE)
  expect_error(pk_history_build(x, "coho", visit = "replicate", count = NA), "`count`", fixed = TRUE)
  x$count[2] <- NA_real_
  expect_error(pk_history_build(x, "coho", visit = "replicate", count = TRUE), "no `count`", fixed = TRUE)
  # a count that is not a whole number of fish is refused, not rounded
  x$count[2] <- 2.4
  expect_error(pk_history_build(x, "coho", visit = "replicate", count = TRUE), "whole number", fixed = TRUE)
  x$count[2] <- 3e9
  expect_error(pk_history_build(x, "coho", visit = "replicate", count = TRUE), "whole number", fixed = TRUE)
  # two rows of one pass whose sum is past the integer range
  big <- rec(visit = "v1", replicate = "1", start = utc("2024-06-03 09:00:00"), end = utc("2024-06-03 11:00:00"),
             effort = 300, effort_unit = "s", time = utc(c("2024-06-03 09:30:00", "2024-06-03 10:30:00")),
             taxon = "coho", detected = 1L, count = c(2e9, 2e9))
  expect_error(pk_history_build(big, "coho", visit = "replicate", count = TRUE), "sums past", fixed = TRUE)
})

test_that("min_share leaves out a visit a site was out for less of than the share, detected or not", {
  x <- rbind(
    # out the survey's three weeks, so they begin on 3 June
    camera("z", "2024-06-03 00:00:00", "2024-06-24 00:00:00"),
    # three days of the first week, all of the second, two and a half of the third: seen in
    # the first, a short week
    camera("a", "2024-06-07 00:00:00", "2024-06-19 12:00:00", "2024-06-08 06:00:00"),
    # three and a half days to the end of their last second: exactly half
    camera("b", "2024-06-03 00:00:00", "2024-06-06 11:59:59"),
    # two cameras out together for three days are three days, not five
    camera("c", "2024-06-03 00:00:00", "2024-06-06 00:00:00", visit = "c-1"),
    camera("c", "2024-06-04 00:00:00", "2024-06-06 00:00:00", visit = "c-2"),
    # swapped half way through the week: the whole week out
    camera("d", "2024-06-03 00:00:00", "2024-06-06 12:00:00", visit = "d-1"),
    camera("d", "2024-06-06 12:00:00", "2024-06-10 00:00:00", "2024-06-09 00:00:00", visit = "d-2"),
    # a last week that ends on its last second is full
    camera("e", "2024-06-03 00:00:00", "2024-06-09 23:59:59"),
    # one day out: no visit is left, and the site keeps its row
    camera("f", "2024-06-03 00:00:00", "2024-06-04 00:00:00"),
    # a unit that began and ended at one instant holds no time out
    camera("g", "2024-06-05 00:00:00", "2024-06-05 00:00:00")
  )
  all <- pk_history_build(x, taxon = "deer", visit = 7)
  half <- pk_history_build(x, taxon = "deer", visit = 7, min_share = 0.5)
  full <- pk_history_build(x, taxon = "deer", visit = 7, min_share = 1)
  expect_identical(dimnames(half), dimnames(all))
  expect_identical(rownames(half), c("a", "b", "c", "d", "e", "f", "g", "z"))
  expect_identical(unname(all["a", ]), c(1L, 0L, 0L))
  expect_identical(unname(half["a", ]), c(NA, 0L, NA))
  expect_identical(unname(half["b", ]), c(0L, NA, NA))
  expect_identical(unname(pk_history_build(x, taxon = "deer", visit = 7, min_share = 0.5 + 1e-9)["b", ]),
                   c(NA_integer_, NA, NA))
  expect_identical(unname(half["c", ]), c(NA_integer_, NA, NA))
  expect_identical(unname(all["c", ]), c(0L, NA, NA))
  expect_identical(unname(full["d", ]), c(1L, NA, NA))
  expect_identical(unname(full["e", ]), c(0L, NA, NA))
  expect_identical(unname(half["f", ]), c(NA_integer_, NA, NA))
  expect_identical(unname(all["g", ]), c(0L, NA, NA))
  expect_identical(unname(half["g", ]), c(NA_integer_, NA, NA))
  expect_identical(unname(full["z", ]), c(0L, 0L, 0L))
  # a share leaves out visits and changes none it keeps
  expect_identical(half[!is.na(half)], all[!is.na(half)])
})

test_that("min_share 0 builds the history as it was built before", {
  x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
  for (days in c(1, 7, 14)) {
    expect_identical(pk_history_build(x, taxon = "Odocoileus hemionus", visit = days, min_share = 0),
                     pk_history_build(x, taxon = "Odocoileus hemionus", visit = days))
  }
  expect_identical(pk_history_build(x, taxon = "Odocoileus hemionus", min_share = 0),
                   pk_history_build(x, taxon = "Odocoileus hemionus"))
})

test_that("min_share is a share from 0 to 1, and only for visits of a number of days", {
  x <- camera("a", "2024-06-03 00:00:00", "2024-06-24 00:00:00", "2024-06-04 00:00:00")
  expect_error(pk_history_build(x, taxon = "deer", min_share = 0.5), "a number of days")
  expect_error(pk_history_build(rbind(x, x), taxon = "deer", visit = "replicate", min_share = 0.5),
               "a number of days")
  expect_error(pk_history_build(x, taxon = "deer", visit = 7, min_share = -0.1), "min_share")
  expect_error(pk_history_build(x, taxon = "deer", visit = 7, min_share = 1.1), "min_share")
  expect_error(pk_history_build(x, taxon = "deer", visit = 7, min_share = NA_real_), "min_share")
  expect_error(pk_history_build(x, taxon = "deer", visit = 7, min_share = c(0.1, 0.2)), "min_share")
  expect_error(pk_history_build(x, taxon = "deer", visit = 7, min_share = "half"), "min_share")
})

test_that("one name spelled in Latin-1 and in UTF-8 sorts in one place, whichever comes first", {
  latin1 <- "\xe0x"
  Encoding(latin1) <- "latin1"
  utf8 <- "\u00e0x"
  other <- "\u0142x"
  check <- function() {
    for (sites in list(c(latin1, utf8, other), c(other, utf8, latin1), c(utf8, other, latin1))) {
      x <- do.call(rbind, lapply(seq_along(sites), function(i) {
        camera(sites[i], "2024-06-03 00:00:00", "2024-06-10 00:00:00", "2024-06-05 12:00:00", visit = paste0("v", i))
      }))
      h <- pk_history_build(x, taxon = "deer", visit = 7)
      expect_identical(bytes_of(enc2utf8(rownames(h))), bytes_of(c(utf8, other)))
    }
  }
  in_both_locales(check)
})

test_that("text of unknown encoding, as read.csv() gives it, is sorted as given, in any locale", {
  # each name beyond ASCII comes first in its column, where a radix sort checks the encoding
  river <- unmarked("Rivi\u00e8re")
  elan <- unmarked("\u00e9lan")
  sites <- c(river, "a", "zeta", elan)
  check <- function() {
    # site names, by the visits and by a number of days
    x <- do.call(rbind, lapply(sites, function(s) {
      camera(s, "2024-06-03 00:00:00", "2024-06-10 00:00:00", "2024-06-05 12:00:00", visit = "v1")
    }))
    for (visit in list("visit", 7)) {
      h <- pk_history_build(x, taxon = "deer", visit = visit)
      expect_identical(bytes_of(rownames(h)), bytes_of(c(river, "a", "zeta", elan)))
      expect_identical(unname(h[, 1]), rep(1L, 4))
    }
    # visit labels and replicate labels, with the replicates kept apart
    labelled <- function(visits, replicates) {
      cells <- expand.grid(visit = visits, replicate = replicates, stringsAsFactors = FALSE)
      do.call(rbind, lapply(seq_len(nrow(cells)), function(i) {
        rec(visit = cells$visit[i], replicate = cells$replicate[i], time = utc("2024-06-04 10:00:00"),
            taxon = "deer", detected = 1L, count = 1)
      }))
    }
    ete <- unmarked("\u00e9t\u00e9")
    by_visit <- pk_history_build(labelled(c(ete, "z", "b"), "1"), taxon = "deer", replicate = TRUE)
    expect_identical(bytes_of(attr(by_visit, "visits")[1, ]), bytes_of(c(`1` = "b", `2` = "z", `3` = ete)))
    by_pass <- pk_history_build(labelled("v1", c(elan, "b")), taxon = "deer", replicate = TRUE)
    expect_identical(bytes_of(attr(by_pass, "replicates")[1, 1, ]), bytes_of(c(`1` = "b", `2` = elan)))
    # the history by replicate sorts its rows by site, then by visit
    y <- do.call(rbind, lapply(sites, function(s) {
      pass("1", site = s, time = utc("2024-06-03 00:00:00"), taxon = "deer", detected = 1L, count = 1)
    }))
    h <- pk_history_build(y, taxon = "deer", visit = "replicate")
    expect_identical(bytes_of(rownames(h)), bytes_of(paste(c(river, "a", "zeta", elan), "v1", sep = " / ")))
  }
  in_both_locales(check)
})

test_that("a visit or replicate label in Latin-1 beyond ASCII builds, as the text it is", {
  # in the session's own locale: `as.numeric()` refuses such a label only where it is UTF-8
  ete <- as_latin1("\xe9t\xe9")
  ete_utf8 <- "\u00e9t\u00e9"
  detect <- list(taxon = c("deer", NA), detected = c(1L, 0L), time = utc(c("2024-06-04 10:00:00", NA)), count = c(1, NA))
  by_visit <- do.call(rec, c(list(visit = c(ete, "b"), replicate = "1"), detect))
  by_pass <- do.call(rec, c(list(visit = "v1", replicate = c(ete, "b")), detect))

  h <- pk_history_build(by_visit, taxon = "deer", visit = "visit")
  expect_identical(hex_of(enc2utf8(colnames(h))), hex_of(c("b", ete_utf8)))
  expect_identical(unname(h[1, ]), c(0L, 1L))
  a <- pk_history_build(by_visit, taxon = "deer", replicate = TRUE)
  expect_identical(dim(a), c(1L, 2L, 1L))
  expect_identical(hex_of(enc2utf8(attr(a, "visits")[1, ])), hex_of(c("b", ete_utf8)))
  expect_identical(unname(a[1, , 1]), c(0L, 1L))

  p <- pk_history_build(by_pass, taxon = "deer", visit = "replicate")
  expect_identical(hex_of(enc2utf8(colnames(p))), hex_of(c("b", ete_utf8)))
  expect_identical(unname(p[1, ]), c(0L, 1L))
  b <- pk_history_build(by_pass, taxon = "deer", replicate = TRUE)
  expect_identical(hex_of(enc2utf8(attr(b, "replicates")[1, 1, ])), hex_of(c("b", ete_utf8)))
  expect_identical(unname(b[1, 1, ]), c(0L, 1L))
})

test_that("one site spelled in Latin-1 and in UTF-8 is one row of a replicate history, in a C locale", {
  # one row, and the detection where it was made, whichever spelling the row carries
  x <- rbind(
    rec(site = river_latin1(), replicate = "1", time = utc("2024-06-04 10:00:00"), taxon = "deer", detected = 1L,
        count = 1),
    rec(site = river_utf8(), replicate = "2")
  )
  check <- function() {
    h <- pk_history_build(x, taxon = "deer", visit = "replicate")
    expect_identical(dim(h), c(1L, 2L))
    expect_identical(unname(h[1, ]), c(1L, 0L))
    # the row's name is the first spelling's characters, not the escape the bytes paste to
    expect_identical(hex_of(rownames(h)), hex_of("Rivi\u00e8re / v1"))
    a <- pk_history_build(x, taxon = "deer", replicate = TRUE)
    expect_identical(dim(a), c(1L, 1L, 2L))
    expect_identical(unname(a[1, 1, ]), c(1L, 0L))
  }
  in_both_locales(check)
})

test_that("one site spelled two ways is one site to the share of a visit that a cut-off keeps, in a C locale", {
  # two deployments of one place cover 4 of the 7 days between them, 2 each: the share is of
  # the place, so the visit stands where each deployment alone would be left out
  x <- rbind(
    camera(river_latin1(), "2024-06-03 00:00:00", "2024-06-05 00:00:00", "2024-06-04 00:00:00", visit = "v1"),
    camera(river_utf8(), "2024-06-06 00:00:00", "2024-06-08 00:00:00", visit = "v2")
  )
  check <- function() {
    h <- pk_history_build(x, taxon = "deer", visit = 7, min_share = 0.5)
    expect_identical(dim(h), c(1L, 1L))
    expect_identical(unname(h[1, 1]), 1L)
    expect_identical(unname(pk_history_build(x, taxon = "deer", visit = 7, min_share = 0.6)[1, 1]), NA_integer_)
  }
  in_both_locales(check)
})

test_that("a site of unknown encoding names a replicate history's row as it was read, in any locale", {
  river <- unmarked("Rivi\u00e8re")
  x <- rbind(
    rec(site = river, replicate = "1", time = utc("2024-06-04 10:00:00"), taxon = "deer", detected = 1L, count = 1),
    rec(site = river, replicate = "2")
  )
  check <- function() {
    h <- pk_history_build(x, taxon = "deer", visit = "replicate")
    expect_identical(hex_of(rownames(h)), paste0(hex_of(river), hex_of(" / v1")))
    expect_identical(unname(h[1, ]), c(1L, 0L))
  }
  in_both_locales(check)
})

test_that("a table moved to UTC with its offset gives the history the cameras' clock gives", {
  x <- example_clocks()
  for (visit in c(1, 7, 14)) {
    for (share in c(0, 0.5)) {
      got <- pk_history_build(x$utc, taxon = "Odocoileus virginianus", visit = visit, min_share = share)
      want <- pk_history_build(x$camera, taxon = "Odocoileus virginianus", visit = visit, min_share = share)
      expect_identical(got, want)
    }
  }
  # without the column its days are UTC days, and the last second of a date runs into a week more
  bare <- x$utc[setdiff(names(x$utc), "utc_offset")]
  expect_identical(ncol(pk_history_build(bare, taxon = "Odocoileus virginianus", visit = 7)), 14L)
  expect_identical(ncol(pk_history_build(x$utc, taxon = "Odocoileus virginianus", visit = 7)), 13L)
})

test_that("cameras on different clocks share one calendar of dates, each cut at its own midnight", {
  # each out two of its own dates, and seen a second before and a second after the midnight between
  own <- function(site) {
    camera(site, "2024-06-03 00:00:00", "2024-06-04 23:59:59", c("2024-06-03 23:59:59", "2024-06-04 00:00:01"))
  }
  x <- rbind(on_clock(own("west"), -6), on_clock(own("east"), 10))
  # 16 hours apart in UTC
  expect_identical(format(range(x$start)), c("2024-06-02 14:00:00", "2024-06-03 06:00:00"))
  h <- pk_history_build(x, taxon = "deer", visit = 1)
  expect_identical(h, matrix(1L, 2, 2, dimnames = list(c("east", "west"), c("2024-06-03", "2024-06-04"))))
  # the first detection alone is on the first date at both
  first <- x[!duplicated(x$site), ]
  expect_identical(unname(pk_history_build(first, taxon = "deer", visit = 1)), matrix(c(1L, 1L, 0L, 0L), 2))
})

test_that("times with a missing offset, or no column of them, are cut as they are written", {
  x <- rbind(camera("a", "2024-06-03 00:00:00", "2024-06-09 23:59:59", "2024-06-04 23:00:00"),
             camera("b", "2024-06-05 16:00:00", "2024-06-12 02:00:00", "2024-06-11 01:00:00"))
  want <- pk_history_build(x, taxon = "deer", visit = 1)
  for (missing in list(NA, NA_real_, NaN, NA_character_)) {
    x$utc_offset <- missing
    expect_identical(pk_history_build(x, taxon = "deer", visit = 1), want)
  }
  # `NA` and `NaN` in one unit are both missing, not two offsets
  two <- rbind(on_clock(x[x$site == "a", ], -6), x[x$site == "b", ], transform(x[x$site == "b", ], taxon = "bear"))
  two$utc_offset <- c(-6, NA, NaN)
  expect_identical(pk_history_build(two, taxon = "deer", visit = 1), want)
  # beside a unit with an offset, a unit with none keeps its clock's own dates
  x$utc_offset <- NaN
  mixed <- rbind(on_clock(x[x$site == "a", ], -6), x[x$site == "b", ])
  expect_identical(pk_history_build(mixed, taxon = "deer", visit = 1), want)
})

test_that("a date on the cameras' clock begins and ends on it at every quarter hour's offset", {
  x <- camera("a", "2024-06-03 00:00:00", "2024-06-05 23:59:59", "2024-06-05 23:59:59")
  want <- matrix(c(0L, 0L, 1L), 1, dimnames = list("a", c("2024-06-03", "2024-06-04", "2024-06-05")))
  for (hours in seq(-12, 14, by = 0.25)) {
    expect_identical(pk_history_build(on_clock(x, hours), taxon = "deer", visit = 1, min_share = 1), want)
  }
})

test_that("a history of days refuses an offset it cannot read", {
  x <- camera("a", "2024-06-03 00:00:00", "2024-06-05 00:00:00", c("2024-06-03 05:00:00", "2024-06-04 05:00:00"))
  for (bad in bad_offsets) {
    x$utc_offset <- bad$offset
    expect_error(pk_history_build(x, taxon = "deer", visit = 1), bad$says, fixed = TRUE)
  }
  x$utc_offset <- -6
  expect_identical(dim(pk_history_build(x[0, ], taxon = "deer", visit = 1)), c(0L, 0L))
})

test_that("from = \"site\" counts each row's periods from its own first start, to the second", {
  x <- rbind(
    # out 16 days from 16:00: two full weeks and two days; seen a second before its first week ends
    # and on the instant its third begins
    camera("a", "2024-06-03 16:00:00", "2024-06-19 16:00:00", c("2024-06-10 15:59:59", "2024-06-17 16:00:00")),
    # a year on, two cameras: the second week is the second one's, and its periods are the first's
    camera("b", "2025-06-05 10:00:00", "2025-06-12 10:00:00", visit = "b-1"),
    camera("b", "2025-06-13 00:00:00", "2025-06-15 00:00:00", "2025-06-14 00:00:00", visit = "b-2"),
    # three weeks between its units are a gap; seen on the instant the second came down, which ends a week
    camera("c", "2024-07-01 09:30:15", "2024-07-08 09:30:15", visit = "c-1"),
    camera("c", "2024-07-29 09:30:15", "2024-08-05 09:30:15", "2024-08-05 09:30:15", visit = "c-2"),
    # began and ended at one instant
    camera("d", "2024-07-01 09:30:15", "2024-07-01 09:30:15")
  )
  h <- pk_history_build(x, taxon = "deer", visit = 7, from = "site")
  expect_identical(colnames(h), c("1", "2", "3", "4", "5"))
  expect_identical(rownames(h), c("a", "b", "c", "d"))
  expect_identical(unname(h["a", ]), c(1L, 0L, 1L, NA, NA))
  expect_identical(unname(h["b", ]), c(0L, 1L, NA, NA, NA))
  expect_identical(unname(h["c", ]), c(0L, NA, NA, NA, 1L))
  expect_identical(unname(h["d", ]), c(0L, NA, NA, NA, NA))
  # the visits short of a full week are each site's last alone; on the survey's calendar the
  # first camera's first week is short too
  full <- pk_history_build(x, taxon = "deer", visit = 7, from = "site", min_share = 1)
  expect_identical(unname(full["a", ]), c(1L, 0L, NA, NA, NA))
  expect_identical(unname(full["b", ]), c(0L, NA, NA, NA, NA))
  expect_identical(unname(full["c", ]), c(0L, NA, NA, NA, 1L))
  own <- x[x$site == "a", ]
  expect_identical(unname(pk_history_build(own, taxon = "deer", visit = 7, min_share = 1)[1, ]), c(NA, 1L, NA))
  # a row's cells do not depend on the rows beside it, nor on the order of the table
  expect_identical(pk_history_build(own, taxon = "deer", visit = 7, from = "site")[1, ], h["a", 1:3])
  expect_identical(pk_history_build(x[rev(seq_len(nrow(x))), ], taxon = "deer", visit = 7, from = "site"), h)
})

test_that("from = \"site\" gives the survey's history of a table whose sites were moved to one start", {
  x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
  # so each site begins at an hour of its own
  x[c("start", "end", "time")] <- lapply(x[c("start", "end", "time")], `+`, 3607 * match(x$site, unique(x$site)))
  moved <- x
  first <- tapply(as.numeric(x$start), x$site, min)[x$site]
  by <- as.numeric(utc("2001-01-01 00:00:00")) - as.numeric(first)
  for (col in c("start", "end", "time")) moved[[col]] <- moved[[col]] + by
  for (days in c(1, 7, 10)) {
    for (share in c(0, 0.5, 1)) {
      got <- pk_history_build(x, taxon = "Odocoileus hemionus", visit = days, from = "site", min_share = share)
      want <- pk_history_build(moved, taxon = "Odocoileus hemionus", visit = days, min_share = share)
      expect_identical(colnames(got), as.character(seq_len(ncol(got))))
      expect_identical(unname(got), unname(want))
      expect_identical(rownames(got), rownames(want))
    }
  }
})

test_that("from = \"site\" starts a row at its least start on the cameras' clock, whatever the offsets", {
  # the second camera began an hour after the first, on a clock two hours behind it: first on
  # the wall, second in UTC
  x <- rbind(on_clock(camera("a", "2024-06-03 10:00:00", "2024-06-05 09:00:00", visit = "a-1"), -5),
             on_clock(camera("a", "2024-06-03 09:00:00", "2024-06-05 09:00:00", "2024-06-03 09:00:00",
                             visit = "a-2"), -7))
  expect_lt(as.numeric(x$start[1]), as.numeric(x$start[2]))
  expect_identical(pk_history_build(x, taxon = "deer", visit = 1, from = "site"),
                   matrix(c(1L, 0L), 1, dimnames = list("a", c("1", "2"))))
  # with one offset it changes nothing
  z <- example_clocks()
  expect_identical(pk_history_build(z$utc, taxon = "Odocoileus virginianus", visit = 7, from = "site"),
                   pk_history_build(z$camera, taxon = "Odocoileus virginianus", visit = 7, from = "site"))
})

test_that("from = \"site\" holds one site spelled two ways to one start, in a C locale", {
  latin1 <- as_latin1("Rivi\xe8re")
  x <- rbind(camera("Rivi\u00e8re", "2024-06-03 12:00:00", "2024-06-05 12:00:00", visit = "v1"),
             camera(latin1, "2024-06-06 12:00:00", "2024-06-07 12:00:00", "2024-06-07 00:00:00", visit = "v2"))
  in_both_locales(function() {
    h <- pk_history_build(x, taxon = "deer", visit = 1, from = "site")
    expect_identical(unname(h), matrix(c(0L, 0L, NA, 1L), 1))
  })
})

test_that("from is the survey or the site, and the site only for visits of a number of days", {
  x <- camera("a", "2024-06-03 16:00:00", "2024-06-24 00:00:00", "2024-06-04 00:00:00")
  expect_identical(pk_history_build(x, taxon = "deer", visit = 7, from = "survey"),
                   pk_history_build(x, taxon = "deer", visit = 7))
  expect_identical(pk_history_build(x, taxon = "deer", from = "survey"), pk_history_build(x, taxon = "deer"))
  expect_error(pk_history_build(x, taxon = "deer", from = "site"), "a number of days")
  expect_error(pk_history_build(x, taxon = "deer", visit = "replicate", from = "site"), "a number of days")
  for (bad in list("unit", NA_character_, c("survey", "site"), 1, NULL)) {
    expect_error(pk_history_build(x, taxon = "deer", visit = 7, from = bad), "from")
  }
})
