# The surveys the richness estimate is measured on (peek#14): the spreads of detection among
# species, the run that sets the standard range, and what a design's facts say of a survey.
#
# A spread is one number a species: the share of units it is detected in, largest first.
#
#   camera     the 30 species of a published camera-trap survey, each as the share of its 565
#              units that detected it, to 3 decimals: six common species, and six detected in
#              one unit only. Fixed at the plan gate as the spread the designs use, before
#              any fit.
#   camera_62  the same for a second camera-trap survey: 62 species over 1,255 units, 20 of
#              them detected in one unit only. A longer and rarer tail.
#   many_rare  the camera spread's ten largest shares, and twenty species at its smallest.
#   even       thirty species detected alike, in 3% of units.
recovery_spread_richness <- local({
  camera <- c(
    0.504, 0.308, 0.281, 0.280, 0.271, 0.267, 0.083, 0.074, 0.071, 0.062,
    0.028, 0.019, 0.012, 0.012, 0.009, 0.007, 0.007, 0.007, 0.007, 0.005,
    0.005, 0.004, 0.004, 0.004, 0.002, 0.002, 0.002, 0.002, 0.002, 0.002
  )
  list(
    camera = camera,
    camera_62 = c(
      0.718, 0.388, 0.319, 0.276, 0.273, 0.143, 0.096, 0.090, 0.065, 0.057,
      0.057, 0.057, 0.048, 0.038, 0.022, 0.016, 0.014, 0.012, 0.011, 0.010,
      0.009, 0.008, 0.006, 0.006, 0.006, 0.006, 0.004, 0.003, 0.003, 0.003,
      0.003, 0.003, rep(0.002, 10), rep(0.001, 20)
    ),
    many_rare = c(camera[1:10], rep(min(camera), 20)),
    even = rep(0.03, 30)
  )
})

# A survey of a spread. A share is split evenly between presence and detection: a species is
# present at the square root of its share of the sites, and detected there with the same
# probability on a visit. With one visit a site, it is detected in its share of the units.
richness_survey <- function(shares, n_site, n_visit = 1) {
  pk_sim_richness(length(shares), n_site, n_visit, psi = sqrt(shares), p = sqrt(shares))
}

# What a survey of a spread is expected to hold, from its facts and with no survey drawn: its
# sample coverage, the species it observes, and the species present at one or more of its
# sites. The last is the second count the article sets the estimate beside (peek#14, decision
# 6), and no row of a run carries it.
richness_expected <- function(shares, n_site, n_visit = 1) {
  half <- sqrt(shares)
  found <- 1 - (1 - half * (1 - (1 - half)^n_visit))^n_site
  list(
    coverage = sum(shares * found) / sum(shares),
    observed = sum(found),
    at_sites = sum(1 - (1 - half)^n_site)
  )
}

# The range run (peek#14, decision 19; owner, 2026-11-23). iNEXT's interval for richness held
# the truth less often the more units a survey had, and the estimate is no lower bound from
# about 150 units, so the bound's bar first written for it could not hold. Richness is held
# to the bar a count is held to, with an interval that starts at the species observed, on a
# range of sizes chosen by a run whose spreads, sizes and rule were shown to the owner and
# written, here and in the plan, before it was made (planning/, issue 14).
# `data-raw/richness_range.R` runs it and `recovery_range_choose()` reads it.
#
# The camera spread chooses. The other three are run and reported, and choose nothing.
#
# `theirs` is a second, smaller run the same script makes, which chooses nothing either: how
# often the interval iNEXT gives for the sample coverage holds it, on the camera spread at
# three sizes. It is the measurement behind reporting coverage with no interval (decision 20),
# first made in a prototype that was not kept. Its surveys are drawn after the range run's,
# from a seed of their own, so the bootstrap they need moves no survey the range is read on.
recovery_range_richness <- list(
  spreads = recovery_spread_richness,
  chooses = "camera",
  sizes = c(60, 100, 150, 250, 400, 600, 1000, 2000),
  reps = 2000L,
  seed = 20261127L,
  theirs = list(sizes = c(60, 150, 600), reps = 500L, resamples = 50L, seed = 20261128L)
)

# The rule, read on the run's table: one row for each spread and number of units (`size`),
# with
#   off, off_mcse      how far richness's mean estimate is from the truth, as a share of the
#                      truth, and its Monte Carlo standard error
#   cover, cover_mcse  the share of surveys whose interval holds the truth, and its error
#   gap, gap_mcse      how far the coverage estimate's mean is from the surveys' own
#                      coverage, and its error
#
# A cell is inside where each clears its bar with 2 Monte Carlo standard errors to spare: the
# count's bias, the coverage of an interval, and a probability's bias. A cell with no number
# is not inside.
recovery_range_inside <- function(table, bar = recovery_bar, count = recovery_bar_count) {
  ok <- table$off + 2 * table$off_mcse <= count &
    table$cover - 2 * table$cover_mcse >= bar[["coverage"]] &
    table$gap + 2 * table$gap_mcse <= bar[["bias"]]
  !is.na(ok) & ok
}

# The floor is the smallest size at which the spread that chooses is inside at that size and
# at every larger size run; the ceiling is the largest size run. With the largest size
# outside there is no floor, the answer is `NULL`, and the table goes to the owner. The answer
# carries `margin`, how far inside the floor's cell is on each of the three, in that
# quantity's own Monte Carlo standard errors, and `scores`, the choosing spread's cells by
# size with whether each is inside.
recovery_range_choose <- function(table, chooses = recovery_range_richness$chooses,
                                  bar = recovery_bar, count = recovery_bar_count) {
  rows <- table[table$spread == chooses, , drop = FALSE]
  if (!nrow(rows)) chk::abort_chk("The table has no rows for the spread that chooses, ", chooses, ".")
  rows <- rows[order(rows$size), , drop = FALSE]
  rows$inside <- recovery_range_inside(rows, bar, count)
  # from the largest size down, the sizes that are inside with every larger one
  held <- rev(cumprod(rev(rows$inside))) == 1
  if (!any(held)) return(NULL)
  at <- rows[which(held)[1], ]
  scores <- rows[setdiff(names(rows), "spread")]
  rownames(scores) <- NULL
  list(
    floor = at$size, ceiling = max(rows$size),
    margin = c(
      richness = (count - at$off) / at$off_mcse,
      interval = (at$cover - bar[["coverage"]]) / at$cover_mcse,
      coverage = (bar[["bias"]] - at$gap) / at$gap_mcse
    ),
    scores = scores
  )
}

# "Standard" is a rule, read on a design's facts: its spread is the one the range run chose
# on, each site is visited once, and its units are from the floor to the ceiling that run
# chose (`recovery_range_choose()`, above), by a rule written before it.
# tests/testthat/test-recovery-bundle.R holds the two numbers to the run's bundle. A hard case
# is outside the rule; it is held to what it is measured to do.
#
# The rule is `recovery_rule_richness`, with the spread named by `recovery_range_richness`,
# and `recovery_in_rule_richness()` reads a design's facts against it; the tests hold every
# design to it and the article prints it.
recovery_rule_richness <- c(units_low = 600, units_high = 2000, visits = 1)

# Which parts of the rule a design's facts meet, by name.
recovery_in_rule_richness <- function(facts, rule = recovery_rule_richness,
                                      spread = recovery_range_richness$chooses) {
  units <- facts$sites * facts$visits
  c(
    spread = identical(facts$spread, spread),
    visits = facts$visits == rule[["visits"]],
    units = units >= rule[["units_low"]] && units <= rule[["units_high"]]
  )
}

# The designs were fixed in the plan once the range run had set the floor, and before any
# recovery run of them (planning/, issue 14). Each design's numbers are written once, in its
# `facts`: the spread by name, the sites and the visits to each. The simulator, the truths the
# estimates are held against and the description are built from them.
#
# Richness is a count, held to the truth every survey of a design shares: the species of the
# spread. Sample coverage is reported with no interval, so it is a point, held to each
# survey's own coverage.
recovery_designs_richness <- function() {
  plain <- function(kind, label, spread, sites, visits = 1) {
    facts <- list(spread = spread, sites = sites, visits = visits)
    shares <- recovery_spread_richness[[spread]]
    expected <- richness_expected(shares, n_site = sites, n_visit = visits)
    list(
      kind = kind, facts = facts,
      description = paste0(
        label, ": ", length(shares), " species (", spread, "), ", sites, " sites, ",
        if (visits == 1) "one visit each" else paste(visits, "visits each"), "; ",
        format(round(expected$observed, 1), nsmall = 1), " species expected observed, ",
        format(round(expected$at_sites, 1), nsmall = 1), " at the sites"
      ),
      simulate = function() richness_survey(shares, n_site = sites, n_visit = visits),
      fit = function(sim) pk_fit_richness(sim),
      targets = function(fit, sim) {
        truth <- attr(sim, "truth")
        est <- fit$estimates
        rbind(
          data.frame(
            parameter = "richness", truth = truth$richness,
            est[est$parameter == "richness", c("estimate", "lower", "upper")], scale = "count"
          ),
          data.frame(
            parameter = "coverage", truth = truth$coverage,
            est[est$parameter == "coverage", c("estimate", "lower", "upper")], scale = "point"
          ),
          make.row.names = FALSE
        )
      }
    )
  }
  list(
    six_hundred = plain("standard", "At the range's floor", "camera", 600),
    thousand = plain("standard", "A thousand units", "camera", 1000),
    two_thousand = plain("standard", "At the range's ceiling", "camera", 2000),
    sixty = plain("hard", "Sixty units", "camera", 60),
    one_fifty = plain("hard", "A hundred and fifty units", "camera", 150),
    four_hundred = plain("hard", "Four hundred units", "camera", 400),
    few_units = plain("hard", "Fifteen units", "camera", 15),
    repeat_visits = plain("hard", "The same sites visited again", "camera", 60, visits = 10),
    repeat_few = plain("hard", "Few sites visited again", "camera", 15, visits = 10),
    many_rare = plain("hard", "Many rare species", "many_rare", 60),
    many_rare_400 = plain("hard", "Many rare species, more units", "many_rare", 400),
    second_survey = plain("hard", "A longer tail of rare species", "camera_62", 250),
    even = plain("hard", "Every species detected alike", "even", 60)
  )
}
