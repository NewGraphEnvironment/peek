# The surveys the overlap estimator is measured on (peek#13): the run that sets its smoothing,
# and the designs it is tested on.
#
# An hour of the day as a time in radians.
overlap_hour <- function(hour) {
  2 * pi * hour / 24
}

# The smoothing run (peek#13, decision 16; owner, 2026-11-22). The paper's estimator, with
# c = 1 for its estimator 4, agrees with both packages it was written against (to the
# tolerances tests/testthat/test-pk_fit_overlap.R states) and misses the bar: it runs high in
# the middle of the range and low near 1. So c is chosen by a run whose
# patterns, sizes, values of c and rule were written, here and in the plan, before it was
# made (planning/archive, issue 13). `data-raw/overlap_smoothing.R` runs it and
# `recovery_smoothing_choose()` reads it.
#
# Ten patterns of activity, each one or two von Mises peaks no sharper than the rule for a
# standard design allows, and all 45 pairs of them. A pair is in range where its true overlap
# is inside `range`; the others are run and reported, and choose nothing.
recovery_smoothing_overlap <- list(
  patterns = list(
    night_1 = list(mu = overlap_hour(0), kappa = 1, weight = 1),
    night_2 = list(mu = overlap_hour(0), kappa = 2, weight = 1),
    night_4 = list(mu = overlap_hour(0), kappa = 4, weight = 1),
    late = list(mu = overlap_hour(3), kappa = 1.5, weight = 1),
    morning = list(mu = overlap_hour(7), kappa = 3, weight = 1),
    day = list(mu = overlap_hour(12), kappa = 2, weight = 1),
    evening = list(mu = overlap_hour(20), kappa = 2, weight = 1),
    dusk_even = list(mu = overlap_hour(c(5, 19)), kappa = c(3, 3), weight = c(0.5, 0.5)),
    dusk_uneven = list(mu = overlap_hour(c(6, 19)), kappa = c(4, 2), weight = c(0.35, 0.65)),
    dusk_wide = list(mu = overlap_hour(c(4, 20)), kappa = c(2, 2), weight = c(0.3, 0.7))
  ),
  sizes = c(100, 200, 400),
  smooth = c(1, 1.25, 1.5, 2),
  range = c(0.4, 0.8),
  reps = 1000L,
  seed = 20261122L
)

# The rule, read on the run's table of the worst pair: one row for each c (`smooth`) and each
# number of detections (`size`), with `worst`, the largest distance of a pair's mean estimate
# from its truth over the pairs in range, and `mcse`, that pair's Monte Carlo standard error.
#
# A cell is inside where `worst` + 2 `mcse` is at or below the bar's bias. The floor is the
# smallest size at which some c is inside at that size and at every larger size run. c is,
# among those, the one whose largest `worst` over those sizes is smallest; where others come
# within 2 Monte Carlo standard errors of it, the one nearest the paper's 1 among them. With
# no c inside at any size the answer is `NULL`, and the table goes to the owner. The answer
# carries `scores`, the values of c it chose among, each with its largest `worst`.
recovery_smoothing_choose <- function(table, bar = recovery_bar[["bias"]]) {
  inside <- table$worst + 2 * table$mcse <= bar
  for (floor in sort(unique(table$size))) {
    at <- table$size >= floor
    scores <- do.call(rbind, lapply(sort(unique(table$smooth)), function(smooth) {
      rows <- at & table$smooth == smooth
      if (!all(inside[rows])) return(NULL)
      top <- which(rows)[which.max(table$worst[rows])]
      data.frame(smooth = smooth, worst = table$worst[top], mcse = table$mcse[top])
    }))
    if (is.null(scores)) next
    best <- which.min(scores$worst)
    tied <- scores$worst <= scores$worst[best] + 2 * pmax(scores$mcse, scores$mcse[best])
    near <- scores[tied, , drop = FALSE]
    chosen <- near[which.min(abs(near$smooth - 1)), ]
    # `scores` is every c inside from the floor up, with its worst cell: what the choice was
    # made among, so its margin can be read
    rownames(scores) <- NULL
    return(list(smooth = chosen$smooth, floor = floor, worst = chosen$worst, mcse = chosen$mcse, scores = scores))
  }
  NULL
}

# "Standard" is a rule, not a list, read on the values a survey is drawn from: each species
# has at least `detections` detections; the true overlap is from `overlap_low` to
# `overlap_high`; each species' activity is one or two peaks, none sharper than `kappa`. The
# range of overlap and the limits on the peaks were written at the plan gate; the detections
# floor is the smoothing run's (`recovery_smoothing_choose()`, above), by a rule written
# before that run, and tests/testthat/test-recovery-bundle.R holds it to the run's bundle. A
# hard case is outside the rule; it is held to what it is measured to do.
#
# The rule is `recovery_rule_overlap`, and `recovery_in_rule_overlap()` reads a design's
# facts against it; the tests hold every design to it and the article prints it.
recovery_rule_overlap <- c(detections = 400, overlap_low = 0.4, overlap_high = 0.8, peaks = 2, kappa = 5)

# Which parts of the rule a design's facts meet, by name.
recovery_in_rule_overlap <- function(facts, rule = recovery_rule_overlap) {
  truth <- overlap_true(facts$a, facts$b)
  c(
    detections = min(facts$n) >= rule[["detections"]],
    overlap = truth >= rule[["overlap_low"]] && truth <= rule[["overlap_high"]],
    peaks = max(length(facts$a$mu), length(facts$b$mu)) <= rule[["peaks"]],
    kappa = max(facts$a$kappa, facts$b$kappa) <= rule[["kappa"]]
  )
}

# The designs were fixed in the plan once the smoothing run had set the floor, and before any
# recovery run of this code (planning/archive, issue 13). Each design's numbers are written
# once, in its `facts`: the detections of each species, the two patterns and the resamples a
# fit draws. The simulator, the truth the estimate is held against and the description are
# built from them.
recovery_designs_overlap <- function() {
  pattern <- recovery_smoothing_overlap$patterns
  hours <- function(x) {
    paste(formatC(24 * x$mu / (2 * pi), format = "f", digits = 0, width = 2, flag = "0"), collapse = " and ")
  }
  described <- function(x) {
    paste0(
      if (length(x$mu) == 1) "one peak at " else "peaks at ", hours(x), " h, concentration ",
      paste(format(unique(x$kappa), trim = TRUE), collapse = " and ")
    )
  }
  plain <- function(kind, label, n, a, b, resamples = 200) {
    facts <- list(n = n, a = a, b = b, resamples = resamples)
    truth <- overlap_true(a, b)
    list(
      kind = kind, facts = facts,
      description = paste0(
        label, ": ", n[1], " and ", n[2], " detections; ", described(a), "; ", described(b),
        "; true overlap ", format(round(truth, 3), nsmall = 3)
      ),
      simulate = function() pk_sim_overlap(n[1], n[2], a, b),
      fit = function(sim) pk_fit_overlap(sim$a, sim$b, nboot = resamples),
      targets = function(fit, sim) {
        data.frame(
          parameter = "overlap", truth = attr(sim, "truth")$overlap,
          fit$estimates[c("estimate", "lower", "upper")]
        )
      }
    )
  }
  sharp <- list(mu = overlap_hour(c(5, 19)), kappa = c(30, 30), weight = c(0.5, 0.5))
  list(
    one_two_peaks = plain("standard", "One peak against two", c(400, 400), pattern$night_2, pattern$dusk_even),
    shifted = plain("standard", "One peak each, three hours apart", c(400, 400), pattern$night_2, pattern$late),
    unequal = plain("standard", "Twice the detections of one species",
                    c(400, 800), pattern$night_2, pattern$dusk_uneven),
    high_end = plain("standard", "Two peaks each, near the top of the range",
                     c(400, 400), pattern$dusk_even, pattern$dusk_wide),
    few = plain("hard", "Few detections", c(25, 25), pattern$night_2, pattern$dusk_even),
    hundred = plain("hard", "A hundred detections", c(100, 100), pattern$dusk_even, pattern$dusk_wide),
    two_hundred = plain("hard", "Two hundred detections", c(200, 200), pattern$dusk_even, pattern$dusk_wide),
    sharp_peaks = plain("hard", "Sharp peaks", c(400, 400), pattern$night_2, sharp),
    identical = plain("hard", "The same pattern twice", c(400, 400), pattern$night_2, pattern$night_2)
  )
}

# The run that chooses the interval (peek#13, decisions 10 and 20): every standard design, with
# the three intervals of `overlap_intervals()` taken from each fit's own resamples, and one
# design again at the resamples a user's fit draws by default.
# `data-raw/overlap_interval.R` runs it and `recovery_interval_choose()` reads it. The seed is
# neither the live tests' nor the logged run's.
recovery_interval_overlap <- list(
  reps = 2000L, seed = 20261124L,
  check = list(design = "one_two_peaks", resamples = 999L, reps = 1000L)
)

# The rule, written at the plan gate before any interval was measured, read on the run's
# table: a row for each standard design and each interval, with its `coverage` and that
# coverage's Monte Carlo standard error, `mcse`. An interval is in the running where it covers
# at least the bar on every design. Among those, the one whose lowest coverage is highest is
# kept; where others' lowest coverage comes within 2 Monte Carlo standard errors of it, the
# simplest of them, by the order of `overlap_intervals()`. With none in the running the answer
# is `NULL`, and the table goes to the owner.
recovery_interval_choose <- function(table, bar = recovery_bar[["coverage"]],
                                     order = c("percentile", "basic", "moved")) {
  lowest <- do.call(rbind, lapply(order[order %in% table$interval], function(interval) {
    rows <- table[table$interval == interval, ]
    low <- rows[which.min(rows$coverage), ]
    data.frame(interval = interval, coverage = low$coverage, mcse = low$mcse)
  }))
  running <- lowest[lowest$coverage >= bar, , drop = FALSE]
  if (!nrow(running)) return(NULL)
  best <- which.max(running$coverage)
  tied <- running$coverage >= running$coverage[best] - 2 * pmax(running$mcse, running$mcse[best])
  chosen <- running[tied, , drop = FALSE][1, ]
  list(interval = chosen$interval, coverage = chosen$coverage, mcse = chosen$mcse)
}
