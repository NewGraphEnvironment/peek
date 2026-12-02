# The surveys the removal model is tested on (peek#12). The rule and the numbers were fixed in
# the plan before any recovery result of this code existed: the designs at the plan gate, and
# the floor from the papers read in its first phase (planning/archive, issue 12).
#
# "Standard" is a rule, not a list, read on the values a survey is drawn from: at least 30
# sites; an expected catch a site of at least 30 fish, averaged over the sites, where a site of
# N fish is expected to give up N(1 - (1 - p)^K) over K passes; 3 or 4 passes; and one p, from
# 0.4 to 0.7, for every pass. The catch floor is Riley & Fausch (1992), through its restatement
# in Hedger et al. (2013): at least 30 individuals caught before a multi-pass removal estimate.
# No paper read sets a number of sites; 30 is ours. A hard case is outside the rule; it is held
# to what it is measured to do.
#
# The rule is `recovery_rule_removal`, below, and `recovery_in_rule_removal()` reads a design's
# facts against it; the tests hold every design to it and the article prints it.
#
# Each design's numbers are written once, in its `facts`. The simulator, the truth the
# estimates are held against and the description are all built from them.
recovery_rule_removal <- c(sites = 30, catch = 30, passes_low = 3, passes_high = 4, p_low = 0.4, p_high = 0.7)

# Which parts of the rule a design's facts meet, by name. The catch and p are read by group of
# sites and by pass: a design with `p_sites` puts its sites in equal groups, each with its own p
# for every pass (#96), and one with none is one group with `p`. The expected catch is averaged
# over the sites; p must be one value for every site and pass.
recovery_in_rule_removal <- function(facts, rule = recovery_rule_removal) {
  groups <- if (is.null(facts$p_sites)) list(facts$p) else as.list(facts$p_sites)
  caught <- vapply(groups, function(p) 1 - prod(1 - rep_len(p, facts$passes)), numeric(1))
  p <- unlist(groups)
  c(
    sites = facts$sites >= rule[["sites"]],
    catch = facts$N * mean(caught) >= rule[["catch"]],
    passes = facts$passes >= rule[["passes_low"]] && facts$passes <= rule[["passes_high"]],
    p = length(p) == 1 && p >= rule[["p_low"]] && p <= rule[["p_high"]]
  )
}

recovery_designs_removal <- function() {
  show <- function(x) paste(format(x, trim = TRUE), collapse = ", ")
  # every design's fit, with its goodness-of-fit check off: the logged run measures that check on
  # its own scenarios
  fit_removal <- function(sim) pk_fit_removal(sim, nsim = 0)

  # p, held against the value it was drawn from (the mean over passes where it falls), and the
  # abundance at every site, held against the fish that site held
  plain <- function(kind, label, sites, passes, n_fish, p, poisson = FALSE) {
    facts <- list(sites = sites, passes = passes, N = n_fish, p = p, poisson = poisson)
    list(
      kind = kind, facts = facts,
      description = paste0(
        label, ": ", sites, " sites, ", passes, " passes, ",
        if (poisson) paste0("N drawn from a Poisson of mean ", n_fish) else paste0("N ", n_fish), " at each site",
        ", p ", show(p), if (length(p) > 1) " by pass"
      ),
      simulate = function() {
        n <- if (poisson) stats::rpois(sites, n_fish) else n_fish
        pk_sim_removal(sites, passes, n_fish = n, p = p)
      },
      fit = fit_removal,
      targets = function(fit, sim) {
        est <- fit$estimates
        rbind(
          data.frame(
            parameter = "p", truth = mean(p), est[1, c("estimate", "lower", "upper")], scale = "probability"
          ),
          data.frame(
            parameter = "N", truth = attr(sim, "truth")$N, est[-1, c("estimate", "lower", "upper")], scale = "count"
          ),
          make.row.names = FALSE
        )
      }
    )
  }

  # p that differs among sites (#96): the goodness-of-fit scenario's facts, read from where they
  # are written, without its p, which that scenario does not use. Half the sites at each value;
  # p held against their mean, which no site has, and abundance held to its truth in each half
  # apart. The simulator binds two surveys and keeps no truth, so N's is the facts'.
  differs <- function() {
    facts <- recovery_gof_removal()$p_differs[c("sites", "passes", "N", "p_sites")]
    half <- facts$sites / length(facts$p_sites)
    list(
      kind = "hard", facts = facts,
      description = paste0(
        "Capture that differs among sites: ", facts$sites, " sites, ", facts$passes, " passes, N ", facts$N,
        " at each site, p ", show(facts$p_sites), " at half the sites each"
      ),
      simulate = function() recovery_gof_sim_removal(facts),
      fit = fit_removal,
      targets = function(fit, sim) {
        est <- fit$estimates
        rbind(
          data.frame(
            parameter = "p", truth = mean(facts$p_sites), est[1, c("estimate", "lower", "upper")], scale = "probability"
          ),
          data.frame(
            parameter = paste0("N (p ", rep(format(facts$p_sites, trim = TRUE), each = half), ")"),
            truth = facts$N, est[-1, c("estimate", "lower", "upper")], scale = "count"
          ),
          make.row.names = FALSE
        )
      }
    )
  }

  list(
    floor = plain("standard", "At the rule's floor", 30, 3, 40, 0.4),
    four_pass = plain("standard", "Four passes, high capture", 30, 4, 50, 0.7),
    varied_n = plain("standard", "Abundance that differs by site", 40, 3, 40, 0.55, poisson = TRUE),
    two_pass_low_p = plain("hard", "Two passes, low capture, few fish", 30, 2, 10, 0.2),
    falling_p = plain("hard", "Capture that falls by pass", 30, 3, 40, c(0.6, 0.45, 0.3)),
    p_differs = differs()
  )
}

# #96's rule, fixed at its gate before any run (owner, 2026-11-27): a second goodness-of-fit
# statistic, one that keeps sites apart, is worth having if either half of `p_differs` has an
# abundance that misses the bar a count is held to on a standard design, as
# `recovery_meets_bar()` reads it: the average more than 5% of the truth from it, or the interval
# holding it in under 90% of sites, pooled over every survey. Each number is stored with its
# distance from its line in Monte Carlo standard errors, and whether it misses: the bias's from
# the run's own error, coverage's the bound sqrt(c (1 - c) / surveys), surveys the
# fits that ran, a bound because the sites of one survey share a fit. The margin of a yes is the
# largest distance among the numbers that miss, and of a no the smallest of all four. `run` is a
# logged run's result for the design, or a bundle's: it needs `summary`, `reps` and `errors`.
recovery_verdict_p_differs <- function(run, bar = recovery_bar, count = recovery_bar_count) {
  s <- run$summary
  halves <- s[grepl("^N \\(p ", s$parameter), , drop = FALSE]
  if (nrow(halves) != 2) chk::abort_chk("The summary must have a row of N for both halves of the sites.")
  surveys <- run$reps - run$errors
  numbers <- do.call(rbind, lapply(seq_len(nrow(halves)), function(i) {
    h <- halves[i, ]
    off <- abs(h$bias) / h$truth
    se_bias <- h$mcse / h$truth
    se_cover <- sqrt(h$coverage * (1 - h$coverage) / surveys)
    data.frame(
      half = h$parameter, number = c("bias", "coverage"), value = c(off, h$coverage),
      line = c(count, bar[["coverage"]]), mcse = c(se_bias, se_cover),
      distance = abs(c((count - off) / se_bias, (h$coverage - bar[["coverage"]]) / se_cover)),
      miss = c(off > count, h$coverage < bar[["coverage"]])
    )
  }))
  meets <- recovery_meets_bar(halves, bar = bar, count = count)
  missed <- tapply(numbers$miss, factor(numbers$half, halves$parameter), any)
  if (!identical(as.vector(missed), !meets)) chk::abort_chk("The rule's reading of a limit differs from the bar's.")
  worth <- any(numbers$miss)
  list(
    worth = worth, numbers = numbers,
    margin = if (worth) max(numbers$distance[numbers$miss]) else min(numbers$distance)
  )
}

# #109's rule, fixed at its gate before its run (owner, 2026-12-02): which statistic that keeps
# sites apart is the second goodness-of-fit row. `data-raw/removal_gof_choose.R` measures each
# candidate on the goodness-of-fit scenarios, the same surveys for both, and this reads its table.
#
# (i) A candidate is eligible where the share of surveys it rejects at 0.05 is at most `level`
# and `margin` Monte Carlo errors, sqrt(level (1 - level) / surveys), where the model holds, at
# three passes and at two. (ii) Among those, the highest share rejected where p differs among
# sites at three passes wins; a candidate whose share is within `margin` errors of the best ties
# with it, the error of the difference taken as if the two were measured on different surveys,
# which is wider than it is. (iii) A tie goes the same way on p differing among sites at two
# passes. (iv) A tie left goes to `prefer`, which reads every pass of a site and not only its
# mean. (v) With no candidate eligible there is no second row: `choice` is NA and `qualified`
# FALSE, and the owner is told. `step` names the step that decided.
recovery_gof_rule_removal <- list(
  candidates = c("chisq_sites", "mean_pass"), level = 0.05, margin = 2, prefer = "chisq_sites"
)

recovery_gof_choose_removal <- function(table, surveys, facts = recovery_gof_rule_removal) {
  need <- c("candidate", "scenario", "rejected")
  if (!all(need %in% names(table))) {
    chk::abort_chk("The table must have the columns ", paste(need, collapse = ", "), ".")
  }
  scenarios <- c("holds", "holds_two", "p_differs", "differs_two")
  whole <- expand.grid(candidate = facts$candidates, scenario = scenarios, stringsAsFactors = FALSE)
  key <- function(x) paste(x$candidate, x$scenario)
  if (anyDuplicated(key(table)) || !all(key(whole) %in% key(table))) {
    chk::abort_chk("The table must have one row for each candidate on each scenario the rule reads.")
  }
  rate <- function(scenario) {
    r <- table$rejected[match(paste(facts$candidates, scenario), key(table))]
    if (anyNA(r)) chk::abort_chk("The table has a share rejected missing.")
    stats::setNames(r, facts$candidates)
  }
  line <- facts$level + facts$margin * sqrt(facts$level * (1 - facts$level) / surveys)
  eligible <- rate("holds") <= line & rate("holds_two") <= line
  # the candidates still in, after reading one scenario's power among `left`
  best_of <- function(power, left) {
    best <- max(power[left])
    error <- sqrt((best * (1 - best) + power * (1 - power)) / surveys)
    left & best - power <= facts$margin * error
  }
  out <- function(choice, step) {
    list(choice = choice, step = step, qualified = !is.na(choice), eligible = eligible, level_line = line)
  }
  if (!any(eligible)) return(out(NA_character_, "level"))
  if (sum(eligible) == 1) return(out(facts$candidates[eligible], "level"))
  left <- best_of(rate("p_differs"), eligible)
  if (sum(left) == 1) return(out(facts$candidates[left], "power at three passes"))
  left <- best_of(rate("differs_two"), left)
  if (sum(left) == 1) return(out(facts$candidates[left], "power at two passes"))
  out(facts$prefer, "prefer")
}

# The surveys the goodness-of-fit check is measured on, each written once: the logged run and
# the tests both simulate from these. `p` with one value a pass sets it pass by pass; `p_sites`
# with two values puts the sites in two equal groups, each with its own p for every pass. No
# scenario stops its passes on what earlier passes caught (`stop`). The two at two passes
# (#109) measure the statistic that keeps sites apart where the pooled one is not run.
recovery_gof_removal <- function() {
  base <- list(sites = 30, passes = 3, N = 40, p = 0.5, p_sites = 0.5, stop = FALSE)
  with <- function(what, ...) utils::modifyList(c(list(what = what), base), list(...))
  list(
    holds = with("model holds"),
    p_falls = with("p falls by pass", p = c(0.6, 0.45, 0.3)),
    p_differs = with("p differs among sites", p_sites = c(0.7, 0.3)),
    holds_two = with("model holds, two passes", passes = 2),
    differs_two = with("p differs among sites, two passes", passes = 2, p_sites = c(0.7, 0.3))
  )
}

recovery_gof_sim_removal <- function(scenario) {
  groups <- length(scenario$p_sites)
  if (groups == 1) {
    return(pk_sim_removal(scenario$sites, scenario$passes, n_fish = scenario$N, p = scenario$p))
  }
  each <- scenario$sites / groups
  do.call(rbind, lapply(scenario$p_sites, function(p) {
    pk_sim_removal(each, scenario$passes, n_fish = scenario$N, p = p)
  }))
}
