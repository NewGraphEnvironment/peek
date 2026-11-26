# The rule that sets the floor on site detection in the rule for a standard multi-scale design
# (peek#49), and the grid it is read on. Both were written at peek#68's gate before the grid
# was run. These are the rule's own tests, on tables made by hand, kept apart from the live
# runs of tests/testthat/test-recovery-multiscale.R so that a change to the rule is shown red
# in seconds. data-raw/multiscale_samples.R measures the grid and
# tests/testthat/test-recovery-bundle.R holds the package's floor to what the rule gave there.
facts <- peek:::recovery_floor_multiscale

# A table of the grid: every site detection at every site count, each kind meeting what a
# standard design is held to with a margin of 5 Monte Carlo errors, but for the cells named.
#   short: list(c(detection, sites, margin), ...), cells that meet with that margin
#   miss:  list(c(detection, sites), ...), cells that do not meet, by a margin of 5
grid <- function(short = list(), miss = list()) {
  cells <- expand.grid(sites = facts$sites, detection = facts$detection)
  cells$meets <- TRUE
  cells$margin <- 5
  at <- function(x) which(cells$detection == x[1] & cells$sites == x[2])
  for (x in short) cells$margin[at(x)] <- x[3]
  for (x in miss) {
    cells$meets[at(x)] <- FALSE
    cells$margin[at(x)] <- -5
  }
  cells[c("detection", "sites", "meets", "margin")]
}
choose <- peek:::recovery_floor_choose

test_that("the grid the floor is read on is the one the gate wrote", {
  expect_identical(
    facts,
    list(detection = c(0.84, 0.87, 0.90, 0.93, 0.96), sites = c(35, 40, 60), samples = 2, margin = 2,
         fallback = 0.96, context = 3)
  )
  # the fallback is the grid's highest value, so a floor is a value that was measured
  expect_identical(facts$fallback, max(facts$detection))
})

test_that("the floor is the lowest site detection at which every kind at it and above meets with room", {
  # every cell inside: the lowest value of the grid
  all_in <- choose(grid())
  expect_identical(all_in$floor, 0.84)
  expect_true(all_in$qualified)
  # the lowest two values miss at the smallest surveys: the third is the floor
  low <- choose(grid(miss = list(c(0.84, 35), c(0.84, 40), c(0.87, 35))))
  expect_identical(low$floor, 0.90)
  expect_true(low$qualified)
  # the answer carries the table it was read on, with each cell's place
  expect_named(low, c("floor", "qualified", "cells"))
  expect_named(low$cells, c("detection", "sites", "meets", "margin", "inside"))
  expect_identical(nrow(low$cells), 15L)
  expect_identical(sum(!low$cells$inside), 3L)
  expect_false(low$cells$inside[low$cells$detection == 0.87 & low$cells$sites == 35])
  # the rows in another order give the same answer
  shuffled <- grid(miss = list(c(0.84, 35), c(0.84, 40), c(0.87, 35)))
  shuffled <- shuffled[c(15, 3, 9, 1, 12, 6, 14, 2, 8, 5, 11, 4, 13, 7, 10), ]
  expect_identical(choose(shuffled)$floor, 0.90)
})

test_that("a miss at a larger value takes every smaller value with it", {
  # 0.84 to 0.90 are inside at every site count, and 0.93 misses at one: the bar is not shown
  # to hold from 0.84 up, so the floor is above the miss
  above <- choose(grid(miss = list(c(0.93, 40))))
  expect_identical(above$floor, 0.96)
  expect_true(above$qualified)
})

test_that("every site count is read, and a kind that meets with too little room is outside", {
  # the largest survey alone short at 0.87
  expect_identical(choose(grid(miss = list(c(0.84, 60), c(0.87, 60))))$floor, 0.90)
  # meeting is not enough: a margin under the rule's 2 Monte Carlo errors is outside
  expect_identical(choose(grid(short = list(c(0.84, 35, 1.99))))$floor, 0.87)
  # a margin of exactly 2 is inside
  expect_identical(choose(grid(short = list(c(0.84, 35, 2))))$floor, 0.84)
  # and a margin is not enough: a kind that does not meet is outside whatever its margin
  wide <- grid()
  wide$meets[wide$detection == 0.84 & wide$sites == 40] <- FALSE
  expect_identical(choose(wide)$floor, 0.87)
})

test_that("where no value qualifies the floor is the fallback, and the answer says so", {
  none <- choose(grid(short = list(c(0.96, 35, 1.5))))
  expect_identical(none$floor, facts$fallback)
  expect_false(none$qualified)
  expect_false(none$cells$inside[none$cells$detection == 0.96 & none$cells$sites == 35])
  # every cell missing, too
  nothing <- grid()
  nothing$meets <- FALSE
  expect_false(choose(nothing)$qualified)
  expect_identical(choose(nothing)$floor, facts$fallback)
  # the fallback is the facts', not the grid's top value by another route
  other <- utils::modifyList(facts, list(fallback = 0.99))
  expect_identical(choose(grid(short = list(c(0.96, 35, 1.5))), other)$floor, 0.99)
  expect_identical(choose(grid(), other)$floor, 0.84)
})

test_that("a table that is not the whole grid, or has a number missing, is refused", {
  whole <- grid()
  expect_error(choose(whole[-4, ]), "one row for each site detection and site count")
  expect_error(choose(rbind(whole, whole[4, ])), "one row for each site detection and site count")
  moved <- whole
  moved$detection[4] <- 0.85
  expect_error(choose(moved), "one row for each site detection and site count")
  for (column in c("meets", "margin")) {
    blank <- whole
    blank[[column]][7] <- NA
    expect_error(choose(blank), "a verdict or a margin missing")
  }
  expect_error(choose(whole[c("detection", "sites", "meets")]), "detection, sites, meets, margin")
})
