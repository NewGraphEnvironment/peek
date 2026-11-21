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

# Which parts of the rule a design's facts meet, by name.
recovery_in_rule_removal <- function(facts, rule = recovery_rule_removal) {
  caught <- 1 - prod(1 - rep_len(facts$p, facts$passes))
  c(
    sites = facts$sites >= rule[["sites"]],
    catch = facts$N * caught >= rule[["catch"]],
    passes = facts$passes >= rule[["passes_low"]] && facts$passes <= rule[["passes_high"]],
    p = length(facts$p) == 1 && facts$p >= rule[["p_low"]] && facts$p <= rule[["p_high"]]
  )
}

recovery_designs_removal <- function() {
  show <- function(x) paste(format(x, trim = TRUE), collapse = ", ")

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
      fit = function(sim) pk_fit_removal(sim, nsim = 0),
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

  list(
    floor = plain("standard", "At the rule's floor", 30, 3, 40, 0.4),
    four_pass = plain("standard", "Four passes, high capture", 30, 4, 50, 0.7),
    varied_n = plain("standard", "Abundance that differs by site", 40, 3, 40, 0.55, poisson = TRUE),
    two_pass_low_p = plain("hard", "Two passes, low capture, few fish", 30, 2, 10, 0.2),
    falling_p = plain("hard", "Capture that falls by pass", 30, 3, 40, c(0.6, 0.45, 0.3))
  )
}

# The surveys the goodness-of-fit check is measured on, each written once: the logged run and
# the tests both simulate from these. `p` with one value a pass sets it pass by pass; `p_sites`
# with two values puts the sites in two equal groups, each with its own p for every pass. No
# scenario stops its passes on what earlier passes caught (`stop`).
recovery_gof_removal <- function() {
  base <- list(sites = 30, passes = 3, N = 40, p = 0.5, p_sites = 0.5, stop = FALSE)
  with <- function(what, ...) utils::modifyList(c(list(what = what), base), list(...))
  list(
    holds = with("model holds"),
    p_falls = with("p falls by pass", p = c(0.6, 0.45, 0.3)),
    p_differs = with("p differs among sites", p_sites = c(0.7, 0.3))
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
