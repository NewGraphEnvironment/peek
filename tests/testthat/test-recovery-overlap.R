# The rule that sets the smoothing (peek#13, decision 16), on tables made here: each line of
# it can choose, and each can fail to.
smoothing_table <- function(worst, sizes = c(100, 200, 400), smooth = c(1, 1.25, 1.5, 2), mcse = 0.001) {
  out <- expand.grid(size = sizes, smooth = smooth)
  out$worst <- as.vector(worst)
  out$mcse <- mcse
  out
}

test_that("the smoothing run's patterns, sizes and values of c are the ones written before it", {
  s <- peek:::recovery_smoothing_overlap
  expect_named(s, c("patterns", "sizes", "smooth", "range", "reps", "seed"))
  expect_named(s$patterns, c(
    "night_1", "night_2", "night_4", "late", "morning", "day", "evening", "dusk_even", "dusk_uneven", "dusk_wide"
  ))
  expect_identical(s$sizes, c(100, 200, 400))
  expect_identical(s$smooth, c(1, 1.25, 1.5, 2))
  expect_identical(s$range, c(0.4, 0.8))
  expect_identical(s$reps, 1000L)
  expect_identical(s$seed, 20261122L)
  hour <- function(h) 2 * pi * h / 24
  expect_identical(s$patterns$late, list(mu = hour(3), kappa = 1.5, weight = 1))
  expect_identical(s$patterns$dusk_uneven, list(mu = hour(c(6, 19)), kappa = c(4, 2), weight = c(0.35, 0.65)))
  expect_identical(s$patterns$dusk_wide, list(mu = hour(c(4, 20)), kappa = c(2, 2), weight = c(0.3, 0.7)))
  # each is a pattern the simulator takes, with one or two peaks no sharper than 5
  for (p in s$patterns) {
    expect_silent(pk_sim_overlap(2, 2, p, p))
    expect_true(length(p$mu) <= 2 && all(p$kappa <= 5))
  }
  # and the 45 pairs put a fair number inside the range and some outside it
  truth <- utils::combn(names(s$patterns), 2, function(k) {
    attr(pk_sim_overlap(2, 2, s$patterns[[k[1]]], s$patterns[[k[2]]]), "truth")$overlap
  })
  expect_length(truth, 45)
  inside <- truth >= 0.4 & truth <= 0.8
  expect_gte(sum(inside), 15)
  expect_gte(sum(!inside), 5)
})

test_that("the floor is the smallest size at which a c is inside there and at every larger size", {
  choose <- peek:::recovery_smoothing_choose
  #            size 100, 200, 400 for c = 1, then 1.25, 1.5, 2
  none <- smoothing_table(rep(0.03, 12))
  expect_null(choose(none))
  # inside at every size for c = 1.5 only
  t1 <- smoothing_table(c(0.03, 0.03, 0.03, 0.025, 0.025, 0.025, 0.012, 0.011, 0.010, 0.03, 0.03, 0.03))
  expect_identical(choose(t1)[c("smooth", "floor")], list(smooth = 1.5, floor = 100))
  # inside at 200 and 400 but not at 100: the floor is 200
  t2 <- smoothing_table(c(0.03, 0.03, 0.03, 0.025, 0.025, 0.025, 0.029, 0.011, 0.010, 0.03, 0.03, 0.03))
  expect_identical(choose(t2)[c("smooth", "floor")], list(smooth = 1.5, floor = 200))
  # inside at 200 but outside at 400: 200 is no floor, and 400 is
  t3 <- smoothing_table(c(0.03, 0.03, 0.03, 0.025, 0.025, 0.025, 0.029, 0.011, 0.025, 0.03, 0.03, 0.012))
  expect_identical(choose(t3)[c("smooth", "floor")], list(smooth = 2, floor = 400))
  # a cell is inside by its worst pair and two of its standard errors, not by the worst alone
  edge <- smoothing_table(c(rep(0.03, 6), 0.0185, 0.0185, 0.0185, rep(0.03, 3)), mcse = 0.001)
  expect_null(choose(edge))
  edge$mcse <- 0.0005
  expect_identical(choose(edge)$smooth, 1.5)
  # and the bar is the package's
  expect_null(choose(t1, bar = 0.005))
  expect_identical(formals(choose)$bar, quote(recovery_bar[["bias"]]))
})

test_that("among the values of c inside, the smallest worst case is taken, and a tie goes to the paper's", {
  choose <- peek:::recovery_smoothing_choose
  # c = 1.25 and c = 1.5 both inside at every size: 1.5 is clearly better
  clear <- smoothing_table(c(0.03, 0.03, 0.03, 0.017, 0.016, 0.017, 0.010, 0.009, 0.010, 0.03, 0.03, 0.03))
  expect_identical(choose(clear)[c("smooth", "floor")], list(smooth = 1.5, floor = 100))
  expect_identical(choose(clear)$worst, 0.010)
  # within two standard errors of each other: the one nearer 1
  close <- smoothing_table(c(0.03, 0.03, 0.03, 0.0115, 0.011, 0.0115, 0.010, 0.009, 0.010, 0.03, 0.03, 0.03))
  expect_identical(choose(close)[c("smooth", "floor")], list(smooth = 1.25, floor = 100))
  expect_identical(choose(close)$worst, 0.0115)
  # the score is the largest over the sizes from the floor up, not the smallest
  spike <- smoothing_table(c(0.03, 0.03, 0.03, 0.012, 0.012, 0.012, 0.002, 0.002, 0.017, 0.03, 0.03, 0.03))
  expect_identical(choose(spike)$smooth, 1.25)
  # the paper's own value is taken where it is inside and nothing is clearly better
  paper <- smoothing_table(c(0.012, 0.012, 0.012, 0.011, 0.011, 0.011, 0.03, 0.03, 0.03, 0.03, 0.03, 0.03))
  expect_identical(choose(paper)$smooth, 1)
})
