# The surveys the overlap estimator is measured on (peek#13): the run that sets its smoothing,
# and the designs it is tested on.
#
# An hour of the day as a time in radians.
overlap_hour <- function(hour) {
  2 * pi * hour / 24
}

# The smoothing run (peek#13, decision 16; owner, 2026-11-22). The paper's estimator, with
# c = 1 for its estimator 4, equals both packages it was written against and misses the bar:
# it runs high in the middle of the range and low near 1. So c is chosen by a run whose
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
# no c inside at any size the answer is `NULL`, and the table goes to the owner.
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
    return(list(smooth = chosen$smooth, floor = floor, worst = chosen$worst, mcse = chosen$mcse))
  }
  NULL
}
