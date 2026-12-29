# The rule that sets the floor on site detection in the rule for a standard multi-scale design
# (peek#49), and the grid it is read on. Both were written at peek#68's gate before the grid
# was run; at peek#92's the floor became the reading on three samples a site. Below them, the
# two rules written at peek#92's gate before their runs: the form, which says whether half the
# sites with three samples is enough (peek#88), and the range of occupancy (peek#86). These are
# the rules' own tests, on tables made by hand, kept apart from the live runs of
# tests/testthat/test-recovery-multiscale.R and test-recovery-multiscale-hard.R so that a change
# to a rule is shown red in seconds.
# data-raw/multiscale_samples.R measures the three tables and
# tests/testthat/test-recovery-bundle.R holds the package's rule to what the rules gave there.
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
    list(detection = c(0.84, 0.87, 0.90, 0.93, 0.96), sites = c(35, 40, 60), samples = 3, margin = 2,
         fallback = 0.96, context = 2)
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

# ---- the form (peek#88)
form <- peek:::recovery_form_multiscale
cells_of <- peek:::recovery_form_cells
choose_form <- peek:::recovery_form_choose

# A table of the admitted cells, every one meeting with a margin of 5, but for those named.
#   short: list(c(rest, detection, sites, margin), ...)
#   miss:  list(c(rest, detection, sites), ...), cells that do not meet, by a margin of 5
form_table <- function(short = list(), miss = list()) {
  cells <- cells_of()[c("rest", "detection", "sites")]
  cells$meets <- TRUE
  cells$margin <- 5
  at <- function(x) which(cells$rest == x[1] & cells$detection == x[2] & cells$sites == x[3])
  for (x in short) cells$margin[at(x)] <- x[4]
  for (x in miss) {
    cells$meets[at(x)] <- FALSE
    cells$margin[at(x)] <- -5
  }
  cells
}

test_that("the form's facts are the ones the gate wrote", {
  expect_identical(
    form,
    list(samples = 3, share = 0.5, detection = c(0.93, 0.96), sites = c(35, 40, 60), rest = c(2, 1), p = c(0.6, 0.9),
         margin = 2)
  )
  # the form's lowest detection is the floor its line was chosen at, and the range is read there
  expect_identical(min(form$detection), peek:::recovery_psi_range_multiscale$detection)
  expect_identical(form$samples, facts$samples)
})

test_that("the form measures the nine cells the wording admits, each at the detection it names", {
  cells <- cells_of()
  expect_identical(nrow(cells), 9L)
  # half the sites, rounded up, have three samples
  expect_identical(cells$several, ceiling(cells$sites / 2))
  expect_identical(sort(unique(cells$several)), c(18, 20, 30))
  # each theta gives its detection, worked out here over the sites, and is under the rule's ceiling
  detection_at <- function(theta, sites, several, rest, p) {
    shows <- 1 - (1 - p)^3
    (several * (1 - (1 - theta * shows)^3) + (sites - several) * (1 - (1 - theta * shows)^rest)) / sites
  }
  expect_equal(
    detection_at(cells$theta, cells$sites, cells$several, cells$rest, cells$p), cells$detection,
    tolerance = 1e-10
  )
  expect_true(all(cells$theta <= peek:::recovery_rule_multiscale[["theta_high"]]))
  # two samples at the rest with p 0.6 at both detections; one at the rest with p 0.9 at 0.93 alone
  expect_identical(sum(cells$rest == 2 & cells$p == 0.6), 6L)
  expect_identical(cells$detection[cells$rest == 1], rep(0.93, 3))
  expect_true(all(cells$p[cells$rest == 1] == 0.9))
  expect_true(all(cells$theta[cells$rest == 1] > 0.85 & cells$theta[cells$rest == 1] < 0.87))
  # the three left out: one sample at the rest at 0.96 needs a theta above the ceiling
  for (sites in form$sites) {
    several <- ceiling(sites / 2)
    above <- stats::uniroot(function(t) detection_at(t, sites, several, 1, 0.9) - 0.96, c(0, 1), tol = 1e-12)$root
    expect_gt(above, 0.9)
  }
  # and a ceiling higher than theirs admits them
  expect_identical(nrow(cells_of(theta_high = 1)), 12L)
  # a detection no theta reaches is left out, not solved
  unreachable <- utils::modifyList(form, list(detection = 0.99, p = c(0.1, 0.1)))
  expect_identical(nrow(cells_of(unreachable, theta_high = 1)), 0L)
})

test_that("every admitted cell inside keeps the wording at half; any cell outside makes it every site", {
  half <- choose_form(form_table())
  expect_identical(half$share, 0.5)
  expect_true(half$qualified)
  expect_named(half, c("share", "qualified", "cells"))
  expect_named(half$cells, c("rest", "detection", "sites", "meets", "margin", "inside"))
  # a miss on either line
  for (x in list(c(2, 0.96, 60), c(1, 0.93, 35))) {
    every <- choose_form(form_table(miss = list(x)))
    expect_identical(every$share, 1)
    expect_false(every$qualified)
    expect_identical(sum(!every$cells$inside), 1L)
  }
  # meeting is not enough: a margin under 2 is outside, a margin of exactly 2 inside
  expect_identical(choose_form(form_table(short = list(c(2, 0.93, 40, 1.99))))$share, 1)
  expect_identical(choose_form(form_table(short = list(c(1, 0.93, 60, 2))))$share, 0.5)
  # and a cell that does not meet is outside whatever its margin
  wide <- form_table()
  wide$meets[3] <- FALSE
  expect_identical(choose_form(wide)$share, 1)
  # the rows in another order give the same answer
  expect_identical(choose_form(form_table()[9:1, ])$cells, half$cells)
})

test_that("a form table that is not exactly the admitted cells, or has a number missing, is refused", {
  whole <- form_table()
  expect_error(choose_form(whole[-4, ]), "one row for each cell the wording admits")
  expect_error(choose_form(rbind(whole[-4, ], whole[5, ])), "one row for each cell the wording admits")
  moved <- whole
  moved$detection[7] <- 0.96
  expect_error(choose_form(moved), "one row for each cell the wording admits")
  for (column in c("meets", "margin")) {
    blank <- whole
    blank[[column]][2] <- NA
    expect_error(choose_form(blank), "a verdict or a margin missing")
  }
  expect_error(choose_form(whole[c("rest", "detection", "sites", "meets")]), "rest, detection, sites, meets, margin")
})

# ---- the range of occupancy (peek#86)
range_facts <- peek:::recovery_psi_range_multiscale
choose_range <- peek:::recovery_psi_range_choose

# A table of the range: every occupancy, number of samples and number of sites, meeting with a
# margin of 5 but for those named.
#   short: list(c(psi, samples, sites, margin), ...)
#   miss:  list(c(psi, samples, sites), ...)
range_table <- function(short = list(), miss = list()) {
  cells <- expand.grid(sites = range_facts$sites, samples = range_facts$samples, psi = range_facts$psi)
  cells$meets <- TRUE
  cells$margin <- 5
  at <- function(x) which(cells$psi == x[1] & cells$samples == x[2] & cells$sites == x[3])
  for (x in short) cells$margin[at(x)] <- x[4]
  for (x in miss) {
    cells$meets[at(x)] <- FALSE
    cells$margin[at(x)] <- -5
  }
  cells[c("psi", "samples", "sites", "meets", "margin")]
}

test_that("the range's facts are the ones the gate wrote", {
  expect_identical(
    range_facts,
    list(psi = c(0.3, 0.4, 0.5, 0.6, 0.7), centre = 0.5, samples = c(3, 5), sites = c(35, 40, 60), detection = 0.93,
         margin = 2)
  )
  # the values are the decimals written, as seq() would not give them
  expect_identical(range_facts$psi[4], 0.6)
  # the ends of the range the rule claims are the grid's ends
  rule <- peek:::recovery_rule_multiscale
  expect_true(rule[["psi_low"]] %in% range_facts$psi && rule[["psi_high"]] %in% range_facts$psi)
})

test_that("each end of the range walks out from 0.5 and stops at the first value with a cell outside", {
  all_in <- choose_range(range_table())
  expect_identical(all_in[c("psi_low", "psi_high", "qualified")], list(psi_low = 0.3, psi_high = 0.7, qualified = TRUE))
  expect_named(all_in$cells, c("psi", "samples", "sites", "meets", "margin", "inside"))
  expect_identical(nrow(all_in$cells), 30L)
  # a miss at 0.3, with 0.4 inside: 0.4 was measured, so the answer still qualifies
  low <- choose_range(range_table(miss = list(c(0.3, 5, 60))))
  expect_identical(c(low$psi_low, low$psi_high), c(0.4, 0.7))
  expect_true(low$qualified)
  # a miss at 0.4 cuts that end to 0.5, whatever 0.3 shows, and the answer does not qualify
  cut <- choose_range(range_table(miss = list(c(0.4, 3, 35))))
  expect_identical(c(cut$psi_low, cut$psi_high), c(0.5, 0.7))
  expect_false(cut$qualified)
  # the high end the same way
  high <- choose_range(range_table(miss = list(c(0.7, 3, 40))))
  expect_identical(c(high$psi_low, high$psi_high), c(0.3, 0.6))
  expect_true(high$qualified)
  expect_identical(choose_range(range_table(miss = list(c(0.6, 5, 35))))$psi_high, 0.5)
  # a miss at 0.5 leaves both ends there
  centre <- choose_range(range_table(miss = list(c(0.5, 3, 60))))
  expect_identical(c(centre$psi_low, centre$psi_high), c(0.5, 0.5))
  expect_false(centre$qualified)
})

test_that("both numbers of samples and every site count are read, with room", {
  expect_identical(choose_range(range_table(miss = list(c(0.3, 3, 35))))$psi_low, 0.4)
  expect_identical(choose_range(range_table(miss = list(c(0.7, 5, 60))))$psi_high, 0.6)
  # a margin under 2 is outside; exactly 2 is inside
  expect_identical(choose_range(range_table(short = list(c(0.3, 5, 40, 1.99))))$psi_low, 0.4)
  expect_identical(choose_range(range_table(short = list(c(0.3, 5, 40, 2))))$psi_low, 0.3)
  wide <- range_table()
  wide$meets[wide$psi == 0.7 & wide$samples == 3 & wide$sites == 35] <- FALSE
  expect_identical(choose_range(wide)$psi_high, 0.6)
  # the rows in another order give the same answer
  expect_identical(choose_range(range_table()[30:1, ])$cells, choose_range(range_table())$cells)
})

test_that("a range table that is not the whole grid, or has a number missing, is refused", {
  whole <- range_table()
  expect_error(choose_range(whole[-4, ]), "one row for each occupancy")
  expect_error(choose_range(rbind(whole[-4, ], whole[5, ])), "one row for each occupancy")
  moved <- whole
  moved$psi[1] <- 0.35
  expect_error(choose_range(moved), "one row for each occupancy")
  for (column in c("meets", "margin")) {
    blank <- whole
    blank[[column]][11] <- NA
    expect_error(choose_range(blank), "a verdict or a margin missing")
  }
  expect_error(choose_range(whole[c("psi", "samples", "sites", "margin")]), "psi, samples, sites, meets, margin")
})

# The floor on site detection above occupancy 0.5 (#102), written at #109's gate before its run:
# for each occupancy above 0.5 in order, the lowest site detection at which every cell at that
# occupancy and at every higher detection is inside by `margin`, never below the floor of a lower
# occupancy; the range climbs while each occupancy has a floor.
high_facts <- peek:::recovery_psi_floor_multiscale
choose_high <- function(table) peek:::recovery_psi_floor_choose(table, high_facts)
# Every cell inside with a margin of 5, but those named:
#   short: list(c(psi, detection, samples, sites, margin), ...)
#   miss:  list(c(psi, detection, samples, sites), ...)
high_table <- function(short = list(), miss = list()) {
  cells <- expand.grid(sites = high_facts$sites, samples = high_facts$samples, detection = high_facts$detection,
                       psi = high_facts$psi)
  cells$meets <- TRUE
  cells$margin <- 5
  at <- function(x) which(cells$psi == x[1] & cells$detection == x[2] & cells$samples == x[3] & cells$sites == x[4])
  for (x in short) cells$margin[at(x)] <- x[5]
  for (x in miss) {
    cells$meets[at(x)] <- FALSE
    cells$margin[at(x)] <- -5
  }
  cells[c("psi", "detection", "samples", "sites", "meets", "margin")]
}
# every cell at an occupancy and detection missed
miss_all <- function(psi, detection) {
  apply(expand.grid(psi = psi, detection = detection, samples = high_facts$samples, sites = high_facts$sites), 1,
        identity, simplify = FALSE)
}

test_that("the facts of the floor above 0.5 are the ones the gate wrote, and its lowest detection is the floor's", {
  expect_identical(
    high_facts,
    list(psi = c(0.6, 0.7), detection = c(0.93, 0.96, 0.98), samples = c(3, 5), sites = c(35, 40, 60), margin = 2)
  )
  expect_identical(min(high_facts$detection), peek:::recovery_rule_multiscale[["detected"]])
  # the occupancies it reads are the range's, above its centre
  expect_identical(high_facts$psi, range_facts$psi[range_facts$psi > range_facts$centre])
})

test_that("each occupancy's floor is the lowest detection with every cell inside at it and above", {
  all_in <- choose_high(high_table())
  expect_identical(all_in$floors, data.frame(psi = c(0.6, 0.7), detected = c(0.93, 0.93)))
  expect_identical(all_in$psi_high, 0.7)
  expect_true(all_in$qualified)
  expect_named(all_in$cells, c("psi", "detection", "samples", "sites", "meets", "margin", "inside"))
  expect_identical(nrow(all_in$cells), 36L)
  # a miss at 0.93 lifts that occupancy's floor to 0.96
  r <- choose_high(high_table(miss = list(c(0.6, 0.93, 3, 35))))
  expect_identical(r$floors, data.frame(psi = c(0.6, 0.7), detected = c(0.96, 0.96)))
  # a lower occupancy's floor carries up: 0.7 inside from 0.93 still takes 0.6's 0.98
  r <- choose_high(high_table(miss = list(c(0.6, 0.96, 5, 60))))
  expect_identical(r$floors, data.frame(psi = c(0.6, 0.7), detected = c(0.98, 0.98)))
  # a higher occupancy's own floor stands where it is above the lower one's
  r <- choose_high(high_table(miss = list(c(0.7, 0.96, 3, 40))))
  expect_identical(r$floors, data.frame(psi = c(0.6, 0.7), detected = c(0.93, 0.98)))
  # a cell inside at a lower detection does not make up for one outside above it
  r <- choose_high(high_table(miss = list(c(0.6, 0.98, 3, 35))))
  expect_identical(r$psi_high, 0.5)
  expect_identical(nrow(r$floors), 0L)
  expect_false(r$qualified)
})

test_that("the range climbs while each occupancy has a floor, and stops at the first without", {
  # no floor at 0.7: the range stops at 0.6
  r <- choose_high(high_table(miss = list(c(0.7, 0.98, 5, 35))))
  expect_identical(r$floors, data.frame(psi = 0.6, detected = 0.93))
  expect_identical(r$psi_high, 0.6)
  expect_true(r$qualified)
  # no floor at 0.6: nothing above 0.5, whatever 0.7 shows, and the owner is told
  r <- choose_high(high_table(miss = miss_all(0.6, 0.98)))
  expect_identical(r$psi_high, 0.5)
  expect_false(r$qualified)
  expect_identical(r$floors, data.frame(psi = numeric(), detected = numeric()))
  # a margin under 2 is outside; exactly 2 is inside
  expect_identical(choose_high(high_table(short = list(c(0.6, 0.93, 5, 40, 1.99))))$floors$detected[1], 0.96)
  expect_identical(choose_high(high_table(short = list(c(0.6, 0.93, 5, 40, 2))))$floors$detected[1], 0.93)
  # the rows in another order give the same answer
  expect_identical(choose_high(high_table()[36:1, ])$cells, choose_high(high_table())$cells)
})

test_that("a table for the floor above 0.5 that is not the whole grid, or has a number missing, is refused", {
  whole <- high_table()
  expect_error(choose_high(whole[-4, ]), "one row for each occupancy")
  expect_error(choose_high(rbind(whole[-4, ], whole[5, ])), "one row for each occupancy")
  for (column in c("meets", "margin")) {
    blank <- whole
    blank[[column]][11] <- NA
    expect_error(choose_high(blank), "a verdict or a margin missing")
  }
  expect_error(choose_high(whole[c("psi", "detection", "samples", "sites", "margin")]), "meets")
})

test_that("the cells above 0.5 each give their detection, with theta inside the rule", {
  cells <- peek:::recovery_psi_floor_cells(high_facts, replicates = 3, p = 0.6)
  expect_identical(nrow(cells), 36L)
  expect_named(cells, c("psi", "detection", "samples", "sites", "theta"))
  shows <- 1 - 0.4^3
  expect_equal(1 - (1 - cells$theta * shows)^cells$samples, cells$detection, tolerance = 1e-12)
  expect_true(all(cells$theta <= peek:::recovery_rule_multiscale[["theta_high"]]))
  expect_true(all(cells$theta >= peek:::recovery_rule_multiscale[["theta_low"]]))
})

test_that("a survey is inside the rule by every part, and above 0.5 by its occupancy's floor", {
  rule <- peek:::recovery_rule_multiscale
  inside <- function(..., high = data.frame(psi = c(0.6, 0.7), detected = c(0.96, 0.98))) {
    x <- utils::modifyList(
      list(sites = 40, psi = 0.5, theta = 0.6, detected = 0.95, sample_detected = 0.9, resampled = 1), list(...)
    )
    peek:::recovery_in_rule_multiscale(as.data.frame(x), rule = rule, high = high)
  }
  expect_true(inside())
  # each part on its own
  expect_false(inside(sites = 34))
  expect_false(inside(psi = 0.29))
  expect_false(inside(theta = 0.95))
  expect_false(inside(theta = 0.05))
  expect_false(inside(sample_detected = 0.79))
  expect_false(inside(resampled = 0.4))
  expect_false(inside(detected = 0.92))
  # read at the floor less 1e-9, so a kind built at it is at it
  expect_true(inside(detected = 0.93 - 1e-10))
  expect_false(inside(detected = 0.93 - 1e-8))
  # above 0.5 the floor is the lowest grid occupancy's at or above: 0.55 and 0.6 read 0.96, 0.65
  # and 0.7 read 0.98, and above 0.7 is outside
  expect_false(inside(psi = 0.55, detected = 0.95))
  expect_true(inside(psi = 0.55, detected = 0.96))
  expect_true(inside(psi = 0.6, detected = 0.96 - 1e-10))
  expect_false(inside(psi = 0.65, detected = 0.97))
  expect_true(inside(psi = 0.7, detected = 0.98))
  expect_false(inside(psi = 0.71, detected = 0.99))
  # with no floor above 0.5, nothing above it is inside
  expect_false(inside(psi = 0.55, detected = 0.99, high = data.frame(psi = numeric(), detected = numeric())))
  # vectorised, and by part
  x <- data.frame(sites = c(40, 30), psi = c(0.6, 0.5), theta = 0.6, detected = c(0.96, 0.95), sample_detected = 0.9,
                  resampled = 1)
  expect_identical(peek:::recovery_in_rule_multiscale(x), c(peek:::recovery_in_rule_multiscale(x[1, ]), FALSE))
  parts <- peek:::recovery_in_rule_multiscale(x, parts = TRUE)
  expect_named(parts, c("sites", "psi", "theta", "detected", "sample_detected", "resampled"))
  expect_identical(parts$sites, c(TRUE, FALSE))
  # a table of floors that is not one floor for each occupancy, in order, is refused
  expect_error(inside(high = data.frame(psi = c(0.7, 0.6), detected = c(0.98, 0.96))), "in order")
})
