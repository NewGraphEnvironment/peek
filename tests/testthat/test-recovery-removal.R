# Does pk_fit_removal() recover the values a survey was simulated from? Each design is run live,
# 1,000 seeded surveys, on every check. The designs and the rule that makes one standard were
# fixed in peek#12's plan (under planning/archive/) before these results existed, the rule's
# catch floor from the papers its first phase read; the numbers the hard cases assert are from
# the first run of them (2026-11-21), each well inside what is asserted.
# research/recovery_removal.md has the 2,000-replicate run.
#
# These take under a minute. They are skipped on CRAN and run everywhere else, CI included.
run_design <- function(design) {
  peek:::recovery_run("removal", design, reps = 1000, seed = 20261115)
}
flag_share <- function(run, check) {
  out <- run$flags$share[run$flags$check == check]
  if (length(out)) out else 0
}
standard <- c("floor", "four_pass", "varied_n")
hard <- c("two_pass_low_p", "falling_p", "p_differs")

test_that("the designs are the ones the plan fixed, each marked standard or hard", {
  d <- peek:::recovery_designs("removal")
  expect_setequal(names(d), c(standard, hard))
  kind <- vapply(d, function(x) x$kind, "")
  expect_identical(sort(names(kind)[kind == "standard"]), sort(standard))
  expect_identical(sort(names(kind)[kind == "hard"]), sort(hard))
  facts <- lapply(d, function(x) x$facts)
  as_planned <- function(sites, passes, n_fish, p, poisson = FALSE) {
    list(sites = sites, passes = passes, N = n_fish, p = p, poisson = poisson)
  }
  expect_identical(facts$floor, as_planned(30, 3, 40, 0.4))
  expect_identical(facts$four_pass, as_planned(30, 4, 50, 0.7))
  expect_identical(facts$varied_n, as_planned(40, 3, 40, 0.55, poisson = TRUE))
  expect_identical(facts$two_pass_low_p, as_planned(30, 2, 10, 0.2))
  expect_identical(facts$falling_p, as_planned(30, 3, 40, c(0.6, 0.45, 0.3)))
  # fixed before any run (#96's gate): the goodness-of-fit scenario's facts, read from where they
  # are written, with no p of its own beside them
  expect_identical(facts$p_differs, list(sites = 30, passes = 3, N = 40, p_sites = c(0.7, 0.3)))
  scenario <- peek:::recovery_gof_removal()$p_differs
  expect_identical(facts$p_differs, scenario[c("sites", "passes", "N", "p_sites")])
  expect_false(any(vapply(unlist(facts, recursive = FALSE), is.function, logical(1))))
})

test_that("every standard design meets the rule, and every hard one breaks it", {
  expect_identical(
    peek:::recovery_rule_removal,
    c(sites = 30, catch = 30, passes_low = 3, passes_high = 4, p_low = 0.4, p_high = 0.7)
  )
  d <- peek:::recovery_designs("removal")
  for (design in standard) {
    expect_identical(unname(peek:::recovery_in_rule_removal(d[[design]]$facts)), rep(TRUE, 4), info = design)
  }
  breaks <- lapply(d[hard], function(x) names(which(!peek:::recovery_in_rule_removal(x$facts))))
  # few fish caught over too few passes at a low p; a p that is not one value
  expect_identical(breaks$two_pass_low_p, c("catch", "passes", "p"))
  expect_identical(breaks$falling_p, "p")
  # p that differs among sites breaks p alone: its expected catch a site, averaged over the
  # sites, is 40 * (1 - 0.3^3) and 40 * (1 - 0.7^3) halved, 32.6, above the floor of 30
  expect_identical(breaks$p_differs, "p")
  expect_equal(mean(40 * (1 - (1 - c(0.7, 0.3))^3)), 32.6)
  # 37 fish expect 30.2 caught, 36 expect 29.3
  expect_true(peek:::recovery_in_rule_removal(utils::modifyList(d$p_differs$facts, list(N = 37)))[["catch"]])
  half <- utils::modifyList(d$p_differs$facts, list(N = 36))
  expect_false(peek:::recovery_in_rule_removal(half)[["catch"]])
  # one group of sites is a design with no p_sites
  one <- d$floor$facts
  expect_identical(peek:::recovery_in_rule_removal(utils::modifyList(one, list(p = NULL, p_sites = 0.4))),
                   peek:::recovery_in_rule_removal(one))
  # the floor design is at the floor: 40 fish at p 0.4 over three passes expect 31.4 caught,
  # and 38 would expect 29.8
  floor <- d$floor$facts
  expect_true(peek:::recovery_in_rule_removal(floor)[["catch"]])
  expect_false(peek:::recovery_in_rule_removal(utils::modifyList(floor, list(N = 38)))[["catch"]])
  expect_false(peek:::recovery_in_rule_removal(utils::modifyList(floor, list(sites = 29)))[["sites"]])
  # a p that falls by pass breaks the rule even where every pass's p is inside 0.4 to 0.7
  expect_false(peek:::recovery_in_rule_removal(utils::modifyList(floor, list(p = c(0.6, 0.5, 0.4))))[["p"]])
})

test_that("a design's survey is the one its facts describe, and its targets hold p and every site's abundance", {
  d <- peek:::recovery_designs("removal")
  set.seed(5)
  sim <- d$varied_n$simulate()
  truth <- attr(sim, "truth")
  expect_identical(dim(sim), c(40L, 3L))
  expect_gt(length(unique(truth$N)), 5)
  fit <- d$varied_n$fit(sim)
  t <- d$varied_n$targets(fit, sim)
  expect_named(t, c("parameter", "truth", "estimate", "lower", "upper", "scale"))
  expect_identical(t$parameter, c("p", rep("N", 40)))
  expect_identical(t$scale, c("probability", rep("count", 40)))
  expect_identical(t$truth[-1], as.numeric(truth$N))
  expect_identical(t$estimate, fit$estimates$estimate)
  # the falling p is held against its mean over the passes
  set.seed(6)
  sim <- d$falling_p$simulate()
  expect_identical(attr(sim, "truth")$p, c(0.6, 0.45, 0.3))
  expect_identical(d$falling_p$targets(d$falling_p$fit(sim), sim)$truth[1], 0.45)
  # p that differs among sites: half the sites at each value, p held against their mean, which
  # no site has, and abundance held to its truth in each half apart
  set.seed(7)
  sim <- d$p_differs$simulate()
  expect_identical(dim(sim), c(30L, 3L))
  t <- d$p_differs$targets(d$p_differs$fit(sim), sim)
  expect_identical(t$parameter, c("p", rep("N (p 0.7)", 15), rep("N (p 0.3)", 15)))
  expect_identical(t$truth, c(0.5, rep(40, 30)))
  expect_identical(t$scale, c("probability", rep("count", 30)))
})

# #96's rule, fixed at its gate before any run: a second statistic that keeps sites apart is worth
# having if either half's abundance misses the bar a count is held to on a standard design.
made_up <- function(bias = c(-1, -0.5), coverage = c(0.95, 0.93), mcse = c(0.2, 0.2), truth = 40) {
  list(reps = 2000L, errors = 0L, summary = data.frame(
    parameter = c("p", "N (p 0.7)", "N (p 0.3)"), scale = c("probability", "count", "count"),
    truth = c(0.5, truth, truth), mean = c(0.5, truth + bias), bias = c(0, bias), mcse = c(0.001, mcse),
    coverage = c(0.95, coverage), n = c(2000, 30000, 30000)
  ))
}

test_that("the rule for p that differs among sites reads each half against the bar for a count", {
  v <- peek:::recovery_verdict_p_differs
  # inside both limits: no, and the margin is the smallest distance of the four
  r <- v(made_up())
  expect_false(r$worth)
  expect_identical(nrow(r$numbers), 4L)
  expect_identical(r$numbers$half, rep(c("N (p 0.7)", "N (p 0.3)"), each = 2))
  expect_identical(r$numbers$number, rep(c("bias", "coverage"), 2))
  expect_equal(r$numbers$value[r$numbers$number == "bias"], c(1, 0.5) / 40)
  expect_equal(r$numbers$line, rep(c(0.05, 0.9), 2))
  # coverage's error is the bound sqrt(c (1 - c) / surveys), surveys the fits that ran
  expect_equal(r$numbers$mcse[r$numbers$number == "coverage"], sqrt(c(0.95, 0.93) * c(0.05, 0.07) / 2000))
  expect_equal(r$margin, min(r$numbers$distance))
  expect_false(any(r$numbers$miss))
  expect_equal(r$numbers$distance[1], (0.05 - 1 / 40) / (0.2 / 40))
  # either half's bias beyond 5% of the truth: yes
  r <- v(made_up(bias = c(-1, -1.96)))
  expect_false(r$worth)
  r <- v(made_up(bias = c(-1, -2.04)))
  expect_true(r$worth)
  expect_identical(r$numbers$miss, c(FALSE, FALSE, TRUE, FALSE))
  expect_equal(r$margin, (2.04 / 40 - 0.05) / (0.2 / 40))
  # either half's coverage under 90%: yes, and the margin is the largest of the misses
  r <- v(made_up(bias = c(-3, -1), coverage = c(0.95, 0.85)))
  expect_true(r$worth)
  expect_identical(r$numbers$miss, c(TRUE, FALSE, FALSE, TRUE))
  expect_equal(r$margin, max(r$numbers$distance[r$numbers$miss]))
  expect_equal(r$numbers$distance[4], (0.9 - 0.85) / sqrt(0.85 * 0.15 / 2000))
  # coverage exactly at 90% and bias exactly at 5% meet the bar, as recovery_meets_bar() reads it
  r <- v(made_up(bias = c(-2, -2), coverage = c(0.9, 0.9)))
  expect_false(r$worth)
  # the surveys are the fits that ran
  run <- made_up(coverage = c(0.95, 0.85))
  run$errors <- 1000L
  expect_equal(v(run)$numbers$mcse[4], sqrt(0.85 * 0.15 / 1000))
  # a summary without both halves is refused
  bad <- made_up()
  bad$summary <- bad$summary[1:2, ]
  expect_error(v(bad), "both halves")
})

# #109's rule, fixed at its gate before its run: which statistic that keeps sites apart is the
# second goodness-of-fit row. `rates` is the share rejected at 0.05 of each candidate on each
# scenario the rule reads, in the order of the facts' candidates.
choose_table <- function(holds = c(0.05, 0.05), holds_two = c(0.05, 0.05), p_differs = c(0.9, 0.9),
                         differs_two = c(0.8, 0.8)) {
  rates <- list(holds = holds, holds_two = holds_two, p_differs = p_differs, differs_two = differs_two)
  candidates <- peek:::recovery_gof_rule_removal$candidates
  do.call(rbind, lapply(names(rates), function(s) {
    data.frame(candidate = candidates, scenario = s, rejected = rates[[s]])
  }))
}

test_that("the rule for the second goodness-of-fit statistic reads the level, then each power, then prefers", {
  choose <- function(table, surveys = 1000) peek:::recovery_gof_choose_removal(table, surveys)
  facts <- peek:::recovery_gof_rule_removal
  expect_identical(facts$candidates, c("chisq_sites", "mean_pass"))
  expect_identical(facts$prefer, "chisq_sites")
  expect_identical(facts[c("level", "margin")], list(level = 0.05, margin = 2))
  # equal on every scenario: a tie left to the preferred statistic, step (iv)
  r <- choose(choose_table())
  expect_identical(r$choice, "chisq_sites")
  expect_identical(r$step, "prefer")
  expect_true(r$qualified)
  # the level: 0.05 and 2 Monte Carlo errors at 1,000 surveys is 0.0638
  line <- 0.05 + 2 * sqrt(0.05 * 0.95 / 1000)
  expect_equal(r$level_line, line)
  r <- choose(choose_table(holds = c(line + 0.001, 0.05)))
  expect_identical(r$choice, "mean_pass")
  expect_identical(r$step, "level")
  expect_identical(r$eligible, c(chisq_sites = FALSE, mean_pass = TRUE))
  # a level read at two passes counts as much as at three, and a rate on the line is eligible
  r <- choose(choose_table(holds_two = c(line + 0.001, 0.05)))
  expect_identical(r$choice, "mean_pass")
  expect_identical(r$step, "level")
  expect_identical(choose(choose_table(holds = c(line, line)))$step, "prefer")
  # neither eligible: no second row, and the owner is told
  r <- choose(choose_table(holds = c(0.08, 0.09)))
  expect_true(is.na(r$choice))
  expect_false(r$qualified)
  # power at three passes decides where it is beyond 2 errors of the difference
  r <- choose(choose_table(p_differs = c(0.8, 0.9)))
  expect_identical(r$choice, "mean_pass")
  expect_identical(r$step, "power at three passes")
  # within 2 errors it ties, and two passes decide: 0.9 and 0.88 at 1,000 surveys are 1.4 apart
  r <- choose(choose_table(p_differs = c(0.88, 0.9), differs_two = c(0.85, 0.8)))
  expect_identical(r$choice, "chisq_sites")
  expect_identical(r$step, "power at two passes")
  r <- choose(choose_table(p_differs = c(0.9, 0.88), differs_two = c(0.8, 0.85)))
  expect_identical(r$choice, "mean_pass")
  # a candidate that lost at three passes is not brought back at two
  r <- choose(choose_table(p_differs = c(0.8, 0.9), differs_two = c(0.95, 0.6)))
  expect_identical(r$choice, "mean_pass")
  # that can matter only with three candidates, two left after three passes: the third, out at
  # three passes with the best rate at two, does not come back
  three <- utils::modifyList(facts, list(candidates = c("a", "b", "c"), prefer = "a"))
  rates <- list(holds = c(0.05, 0.05, 0.05), holds_two = c(0.05, 0.05, 0.05), p_differs = c(0.9, 0.9, 0.7),
                differs_two = c(0.8, 0.85, 0.99))
  table <- do.call(rbind, lapply(names(rates), function(k) {
    data.frame(candidate = three$candidates, scenario = k, rejected = rates[[k]])
  }))
  r <- peek:::recovery_gof_choose_removal(table, 1000, three)
  expect_identical(r$choice, "b")
  expect_identical(r$step, "power at two passes")
  # every rate is 1: the error is 0 and the two tie
  expect_identical(choose(choose_table(p_differs = c(1, 1), differs_two = c(1, 1)))$step, "prefer")
  # the surveys set the errors: at 100 surveys 0.81 and 0.9 are 1.8 errors apart and tie
  expect_identical(choose(choose_table(p_differs = c(0.81, 0.9)), surveys = 100)$step, "prefer")
  expect_identical(choose(choose_table(p_differs = c(0.81, 0.9)), surveys = 1000)$step, "power at three passes")
  # a table without a candidate's row on a scenario the rule reads is refused
  expect_error(choose(choose_table()[-1, ]), "one row for each candidate")
  bad <- choose_table()
  bad$rejected[2] <- NA
  expect_error(choose(bad), "missing")
})

for (design in standard) {
  test_that(paste("the", design, "design recovers p and abundance to the bar, with no error and few flags"), {
    skip_on_cran()
    r <- run_design(design)
    expect_identical(r$errors, 0L)
    s <- r$summary
    shown <- paste(design, s$parameter, round(s$bias, 4), round(s$coverage, 3), collapse = "; ")
    # measured on the first run: p within 0.001 of the truth and N within 0.2% of it, every
    # coverage 0.938 or more
    expect_identical(peek:::recovery_meets_bar(s), c(TRUE, TRUE), info = shown)
    expect_lt(abs(s$bias[1]), 0.01)
    expect_lt(abs(s$bias[2] / s$truth[2]), 0.01)
    expect_lte(flag_share(r, "any"), 0.05)
    expect_null(r$states)
  })
}

test_that("two passes at a low p: the catch often does not fall, and the fit says so", {
  skip_on_cran()
  r <- run_design("two_pass_low_p")
  expect_identical(r$errors, 0L)
  # measured: 0.119 of fits with a catch that did not fall over every site, each with p at its
  # lower edge, flagged by the boundary and the Hessian too
  expect_gte(flag_share(r, "catch_declines"), 0.08)
  expect_lte(flag_share(r, "catch_declines"), 0.16)
  expect_identical(flag_share(r, "boundary: p"), flag_share(r, "catch_declines"))
  expect_identical(flag_share(r, "any"), flag_share(r, "catch_declines"))
  s <- r$summary
  abundance <- s[s$parameter == "N", ]
  # every fit counts (decision 9): those at the edge put abundance near infinity, so the mean
  # over all fits is meaningless, and among the rest abundance runs high, measured +43% of
  # the truth (4.3 fish of 10)
  expect_gt(abundance$bias / abundance$truth, 1000)
  expect_gt(abundance$bias_rest / abundance$truth, 0.2)
  expect_false(peek:::recovery_meets_bar(abundance))
  # a flagged fit has no interval for p or for any site, so it misses: p covers 0.796 over all
  # fits and 0.904 among the rest
  p <- s[s$parameter == "p", ]
  expect_lt(abs((1 - p$coverage) - flag_share(r, "any") - (1 - p$coverage_rest) * (1 - flag_share(r, "any"))), 0.01)
})

test_that("capture that falls by pass: abundance runs low and p high, and no check flags it", {
  skip_on_cran()
  r <- run_design("falling_p")
  s <- r$summary
  # measured: abundance 12.5% below the truth, with intervals covering 0.586; p read as 0.680,
  # above even the first pass's 0.6 (Peterson et al. 2004 report the same direction)
  abundance <- s[s$parameter == "N", ]
  expect_lt(abundance$bias / abundance$truth, -0.08)
  expect_lt(abundance$coverage, 0.9)
  expect_gt(s$mean[s$parameter == "p"], 0.6)
  expect_identical(flag_share(r, "any"), 0)
})

test_that("capture that differs among sites: abundance runs low where capture is low, and no check the design runs flags it", {
  skip_on_cran()
  r <- run_design("p_differs")
  expect_identical(r$errors, 0L)
  s <- r$summary
  # measured on the first run (2026-11-27, 1,000 surveys): abundance 27.8% below the truth where
  # p is 0.3, covering 12.4%, and 7.0% above it where p is 0.7, covering 66.7%; p read as 0.552,
  # above the mean of the two; no fit flagged
  low <- s[s$parameter == "N (p 0.3)", ]
  high <- s[s$parameter == "N (p 0.7)", ]
  expect_lt(low$bias / low$truth, -0.2)
  expect_lt(low$coverage, 0.3)
  expect_gt(high$bias / high$truth, 0.04)
  expect_lt(high$coverage, 0.85)
  expect_gt(s$mean[s$parameter == "p"], 0.53)
  expect_identical(flag_share(r, "any"), 0)
  # so the rule says a statistic that keeps sites apart is worth having, by far
  v <- peek:::recovery_verdict_p_differs(r)
  expect_true(v$worth)
  expect_gt(v$margin, 50)
})

test_that("the pooled check seldom sees capture that differs among sites, and the site by site check sees it", {
  skip_on_cran()
  scenarios <- peek:::recovery_gof_removal()
  expect_named(scenarios, c("holds", "p_falls", "p_differs", "holds_two", "differs_two"))
  expect_false(any(vapply(scenarios, function(s) s$stop, logical(1))))
  rejected <- function(scenario) {
    set.seed(61)
    out <- vapply(1:40, function(i) {
      d <- pk_fit_removal(peek:::recovery_gof_sim_removal(scenario), nsim = 39)$diagnostics
      d$value[match(c("gof", "gof_sites"), d$check)] < 0.05
    }, logical(2))
    rowSums(out)
  }
  # measured, of 40 surveys each, pooled then site by site: 0 and 0 where the model holds, 5 and 3
  # where p falls by pass, 5 and 40 where it differs among sites. Pooled over three passes,
  # catches under a falling p still look like one p's, and a mix of two p's does too: the pooled
  # check has one degree of freedom to see either. Site by site, the mix is plain
  holds <- rejected(scenarios$holds)
  expect_lte(holds[1], 5)
  expect_lte(holds[2], 5)
  falls <- rejected(scenarios$p_falls)
  expect_lte(falls[1], 12)
  expect_gte(falls[1], 1)
  differs <- rejected(scenarios$p_differs)
  expect_lte(differs[1], 12)
  expect_gte(differs[2], 34)
  # at two passes the pooled check is not run, and the site by site check holds its level and
  # sees the mix: measured 2 of 40 where the model holds and 36 where p differs
  expect_true(is.na(rejected(scenarios$holds_two)[1]))
  expect_lte(rejected(scenarios$holds_two)[2], 5)
  expect_gte(rejected(scenarios$differs_two)[2], 28)
})

test_that("a scenario's survey is the one its numbers describe", {
  scenarios <- peek:::recovery_gof_removal()
  set.seed(62)
  y <- peek:::recovery_gof_sim_removal(scenarios$holds)
  expect_identical(dim(y), c(30L, 3L))
  expect_identical(attr(y, "truth"), list(N = rep(40L, 30), p = rep(0.5, 3)))
  y <- peek:::recovery_gof_sim_removal(scenarios$p_falls)
  expect_identical(attr(y, "truth")$p, c(0.6, 0.45, 0.3))
  # two groups of sites, the first caught at 0.7 a pass and the second at 0.3
  set.seed(63)
  y <- peek:::recovery_gof_sim_removal(scenarios$p_differs)
  expect_identical(dim(y), c(30L, 3L))
  expect_gt(mean(y[1:15, 1]), 24)
  expect_lt(mean(y[16:30, 1]), 16)
  # the same two at two passes, every other number as at three
  for (k in c("holds_two", "differs_two")) {
    three <- scenarios[[sub("_two", "", sub("differs", "p_differs", k))]]
    same <- setdiff(names(three), c("what", "passes"))
    expect_identical(scenarios[[k]][same], three[same], info = k)
    expect_identical(scenarios[[k]]$passes, 2)
    expect_identical(dim(peek:::recovery_gof_sim_removal(scenarios[[k]])), c(30L, 2L), info = k)
  }
})
