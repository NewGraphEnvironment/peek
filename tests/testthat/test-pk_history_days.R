# Days, from seconds, as the matrix holds them.
days <- function(seconds) seconds / 86400

# Three weeks from Monday 3 June: sites whose time out in each week is worked by hand.
weeks_out <- function() {
  rbind(
    # all three weeks, seen in the second
    camera("a", "2024-06-03 00:00:00", "2024-06-24 00:00:00", "2024-06-12 00:00:00"),
    # three days of the first week, all of the second, two and a half of the third
    camera("b", "2024-06-07 00:00:00", "2024-06-19 12:00:00", "2024-06-08 06:00:00"),
    # two cameras out together are counted once, one inside the other: three days, not four
    camera("c", "2024-06-03 00:00:00", "2024-06-06 00:00:00", visit = "c-1"),
    camera("c", "2024-06-04 00:00:00", "2024-06-05 00:00:00", visit = "c-2"),
    # swapped part way: the week is whole, and the week after is not out
    camera("d", "2024-06-03 00:00:00", "2024-06-06 12:00:00", visit = "d-1"),
    camera("d", "2024-06-06 12:00:00", "2024-06-10 00:00:00", visit = "d-2"),
    # an end at the last second of a date fills it
    camera("e", "2024-06-03 00:00:00", "2024-06-04 23:59:59"),
    # began and ended at one instant
    camera("f", "2024-06-05 08:00:00", "2024-06-05 08:00:00")
  )
}

test_that("each visit's days out are the time a unit was out in it, by hand", {
  d <- pk_history_days(weeks_out(), visit = 7)
  expect_type(d, "double")
  expect_identical(dimnames(d), list(letters[1:6], c("2024-06-03", "2024-06-10", "2024-06-17")))
  second <- days(1)
  want <- rbind(
    c(7, 7, 7),
    c(3, 7, 2.5 + second),
    c(3 + second, NA, NA),
    c(7, NA, NA),
    c(2, NA, NA),
    c(second, NA, NA)
  )
  expect_equal(unname(d), want, tolerance = 1e-12)
  # counted from each site's own start, the second site has one full week, then a short one
  own <- pk_history_days(weeks_out(), visit = 7, from = "site")
  expect_identical(colnames(own), c("1", "2", "3"))
  expect_equal(unname(own["b", ]), c(7, 5.5 + second, NA), tolerance = 1e-12)
  expect_equal(unname(own["f", ]), c(second, NA, NA), tolerance = 1e-12)
})

test_that("an end within a second counts to that second's end, and a visit made is never 0", {
  x <- camera("a", "2024-06-05 08:00:00", "2024-06-05 08:00:00")
  x$start <- x$end <- x$start + 0.5
  expect_equal(pk_history_days(x, visit = 1)[[1]], days(0.5), tolerance = 1e-6)
  # the second is the cameras': an offset with a seventh of an hour leaves a part of one in UTC
  y <- on_clock(camera("a", "2024-06-03 00:00:00", "2024-06-03 23:59:59"), 9 + 2 / 3 + 1 / 7)
  expect_identical(unname(pk_history_days(y, visit = 1)), matrix(1))
})

test_that("the days have the history's rows, columns and visits, on either calendar and any clock", {
  x <- example_clocks()$utc
  records <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
  # a camera that failed cannot say of any taxon, so its cells are not the history's
  records <- records[!(is.na(records$taxon) & is.na(records$detected)), ]
  for (from in c("survey", "site")) {
    for (visit in c(1, 7, 10, 1000)) {
      for (case in list(list(x, "Odocoileus virginianus"), list(records, "Odocoileus hemionus"))) {
        y <- pk_history_build(case[[1]], taxon = case[[2]], visit = visit, from = from)
        d <- pk_history_days(case[[1]], visit = visit, from = from)
        expect_identical(dimnames(d), dimnames(y))
        expect_identical(is.na(d), is.na(y))
        expect_true(all(d > 0 & d <= visit, na.rm = TRUE))
      }
    }
  }
})

test_that("a visit whose unit cannot say of the taxon keeps its days", {
  x <- rbind(camera("a", "2024-06-03 00:00:00", "2024-06-10 00:00:00", "2024-06-04 00:00:00"),
             rec(site = "b", end = utc("2024-06-10 00:00:00"), detected = NA))
  expect_identical(unname(pk_history_build(x, taxon = "deer", visit = 7)[, 1]), c(1L, NA))
  expect_identical(unname(pk_history_days(x, visit = 7)[, 1]), c(7, 7))
  # and what was seen changes none
  expect_identical(pk_history_days(x[x$site == "a", ], visit = 7),
                   pk_history_days(camera("a", "2024-06-03 00:00:00", "2024-06-10 00:00:00"), visit = 7))
})

test_that("the visits under a share of the period are those min_share leaves out", {
  # 60,480 seconds of a week: a tenth of it, which days over days would put under a tenth
  tenth <- camera("t", "2024-06-03 00:00:00", "2024-06-03 16:47:59")
  expect_lt(60480 / 86400 / 7, 0.1)
  wi <- example_clocks()$utc
  for (x in list(rbind(weeks_out(), tenth), wi)) {
    for (from in c("survey", "site")) {
      for (share in c(0.1, 0.25, 0.5, 1)) {
        build <- function(s) {
          suppressWarnings(pk_history_build(x, taxon = "deer", visit = 7, from = from, min_share = s))
        }
        d <- pk_history_days(x, visit = 7, from = from)
        under <- round(d * 86400) / (7 * 86400) < share
        expect_identical(which(is.na(build(share)) & !is.na(build(0))), which(under))
      }
    }
  }
  expect_false(is.na(pk_history_build(rbind(weeks_out(), tenth), "deer", visit = 7, min_share = 0.1)["t", 1]))
})

test_that("the days add up to the tally's where no two units are out together", {
  x <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
  tally <- pk_effort_tally(x)
  apart <- vapply(split(tally, tally$site), function(u) all(u$start[-1] >= u$end[-nrow(u)]), logical(1))
  expect_true(all(apart))
  d <- rowSums(pk_history_days(x, visit = 7), na.rm = TRUE)
  units <- tapply(tally$days, tally$site, length)[names(d)]
  over <- d - tapply(tally$days, tally$site, sum)[names(d)]
  # an end is counted to the end of its second, and no further
  expect_true(all(over > -1e-9 & over < units * days(1) + 1e-9))
})

test_that("a fit takes the log of the days as a detection covariate", {
  x <- weeks_out()
  y <- pk_history_build(x, taxon = "deer", visit = 7)
  expect_true(all(is.finite(log(pk_history_days(x, visit = 7))[!is.na(y)])))
  skip_if_not_installed("unmarked")
  records <- readRDS(system.file("extdata", "records_example.rds", package = "peek"))
  y <- pk_history_build(records, taxon = "Odocoileus hemionus", visit = 10)
  d <- pk_history_days(records, visit = 10)
  fit <- pk_fit_occupancy(y, p = ~ log(days), visit = list(days = d), nsim = 0)
  # the covariate the fit read is the days, in the history's own cells
  by_hand <- d
  by_hand[!is.na(y)] <- log(d[!is.na(y)])
  same <- pk_fit_occupancy(y, p = ~ z, visit = list(z = by_hand), nsim = 0)
  expect_equal(fit$loglik, same$loglik, tolerance = 1e-8)
  expect_identical(fit$n[["visits"]], sum(!is.na(y)))
})

test_that("the days refuse what the history refuses, and a table with no rows gives none", {
  x <- weeks_out()
  for (bad in list("visit", 0, 1.5, Inf, NA_real_, c(1, 7))) expect_error(pk_history_days(x, visit = bad))
  expect_error(pk_history_days(x, visit = "visit"), "visit")
  expect_error(pk_history_days(x, visit = 7, from = "unit"), "from")
  two <- rbind(x, transform(x, survey = "other"))
  expect_error(pk_history_days(two, visit = 7), "2 surveys")
  undated <- rec(start = utc(NA), end = utc(NA), effort = NA_real_, effort_unit = NA_character_)
  expect_error(pk_history_days(undated, visit = 7), "1 of 1 survey units have none")
  expect_error(pk_history_days(x[setdiff(names(x), "end")], visit = 7), "`end`")
  x$utc_offset <- 15
  expect_error(pk_history_days(x, visit = 7), "from -12 to 14")
  none <- pk_history_days(x[0, ], visit = 7)
  expect_identical(none, matrix(numeric(), 0L, 0L))
})
