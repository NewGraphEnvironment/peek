# What the closing list needs from R, printed as `key=value` lines: the cells of the bundle of a visit against a
# site as the unit, the spreads, and the runs a sentence of the research file rests on, made again.
#
# usage, from the package root:  Rscript --vanilla planning/active/enumeration/enumeration_facts.R
suppressMessages(pkgload::load_all(quiet = TRUE))
say <- function(key, value) cat(key, "=", paste(value, collapse = ","), "\n", sep = "")

# the bundle of the run that fits the same surveys with a visit and with a site as the unit
cells <- readRDS("inst/vignette-data/units_richness.rds")$cells
for (i in seq_len(nrow(cells))) {
  for (col in c("cover", "sd", "rmse", "mean")) say(paste("units", cells$design[i], cells$form[i], col, sep = "."), cells[[col]][i])
}
say("units.surveys", unique(readRDS("inst/vignette-data/units_richness.rds")$facts$reps))

# the four spreads
sp <- recovery_spread_richness
say("spreads", names(sp))
for (n in names(sp)) {
  say(paste0("spread.", n, ".species"), length(sp[[n]]))
  say(paste0("spread.", n, ".largest"), max(sp[[n]]))
  say(paste0("spread.", n, ".smallest"), min(sp[[n]]))
  say(paste0("spread.", n, ".at_smallest"), sum(sp[[n]] == min(sp[[n]])))
}
say("spread.many_rare.top_ten_are_cameras", identical(sp$many_rare[1:10], sp$camera[1:10]))
say("spread.many_rare.rest_at_cameras_smallest", all(sp$many_rare[11:30] == min(sp$camera)))
say("range.sizes", recovery_range_richness$sizes)
say("range.reps", recovery_range_richness$reps)
say("range.chooses", recovery_range_richness$chooses)
say("range.theirs", unlist(recovery_range_richness$theirs))
say("rule", paste(names(recovery_rule_richness), recovery_rule_richness))
say("floor", paste(names(richness_floor), richness_floor))
say("inext", richness_inext)

# a matrix with given numbers of units that detected each species, over `units` units
mk <- function(inc, units) {
  y <- matrix(0L, length(inc), units)
  for (i in seq_along(inc)) if (inc[i] > 0) y[i, seq_len(inc[i])] <- 1L
  y
}
est <- function(inc, units, level = 0.95) pk_fit_richness(mk(inc, units), level = level)$estimates[1, ]

# the three forms: species detected in exactly one unit, in exactly two, and what the estimate adds
say("form.none_in_one", est(c(2, 3, 3, 8, 9), 10)$estimate)            # 5 observed
say("form.one_in_one_none_in_two", est(c(1, 3, 3, 8, 9), 10)$estimate)  # 5 observed
say("form.one_in_one_two_in_two", est(c(1, 2, 2, 5, 9), 20)$estimate)   # 5 observed, adds
say("form.three_in_one_none_in_two", est(c(1, 1, 1, 3, 8, 9), 10)$estimate)  # 6 observed, the second form
# the level moves the upper end alone
lv <- lapply(c(0.5, 0.95, 0.99), function(l) est(c(1, 1, 1, 2, 2, 5, 9), 10, l))
say("level.lower", vapply(lv, function(e) e$lower, 0))
say("level.upper", vapply(lv, function(e) e$upper, 0))
# iNEXT's own lower end against the species observed, where it adds a species and where it adds none
lower_inext <- function(inc, units, level) {
  as.numeric(iNEXT::ChaoRichness(c(units, inc), datatype = "incidence_freq", conf = level)[[4]])
}
say("inext.lower.adds", lower_inext(c(1, 1, 1, 2, 2, 5, 9), 10, 0.95))     # 7 observed
say("inext.lower.none_added_50", lower_inext(c(2, 3, 3, 8, 12), 20, 0.5))  # 5 observed
# where the estimate adds little, iNEXT's lower end as it returns it, rounded to 3 decimals, is the species
# observed; by the paper's formula, as the package's tests write it out, it is above them
edge <- iNEXT::ChaoRichness(c(40, 1, rep(2, 25), 10, 12), datatype = "incidence_freq")
added <- 39 / 40 * 1^2 / (2 * 25)
by_hand <- edge[[1]] + added / exp(stats::qnorm(0.975) * sqrt(log(1 + edge[[3]]^2 / added^2)))
say("inext.edge.observed_estimate_lower", c(edge[[1]], edge[[2]], edge[[4]]))
say("inext.edge.by_hand_above_observed", by_hand > edge[[1]] && round(by_hand, 3) == edge[[1]])
# iNEXT's lower end in both forms that add a species, against the papers' log-normal form written out as the
# package's tests have it (the species observed plus the species added over a spread that is above 0): over
# random small surveys where the estimate adds, the form's lower end is above the species observed in every one,
# and is iNEXT's to its 3 decimals
by_hand_lower <- function(inc, units, level = 0.95) {
  k <- (units - 1) / units
  once <- sum(inc == 1)
  twice <- sum(inc == 2)
  observed <- length(inc)
  if (once > 0 && twice > 0) {
    r <- once / twice
    unseen <- k * once^2 / (2 * twice)
    variance <- twice * (k * r^2 / 2 + k^2 * r^3 + k^2 * r^4 / 4)
  } else if (once > 1) {
    unseen <- k * once * (once - 1) / 2
    variance <- k * once * (once - 1) / 2 + k^2 * once * (2 * once - 1)^2 / 4 - k^2 * once^4 / 4 / (observed + unseen)
  } else {
    return(c(NA_real_, NA_real_))
  }
  c(observed + unseen / exp(stats::qnorm(1 - (1 - level) / 2) * sqrt(log(1 + variance / unseen^2))), twice)
}
set.seed(3)
adds <- 0L
above <- 0L
agrees <- 0L
second_form <- 0L
for (i in 1:3000) {
  units <- sample(3:40, 1)
  inc <- sample(1:units, sample(2:30, 1), replace = TRUE, prob = 1 / seq_len(units))
  level <- sample(c(0.5, 0.9, 0.95, 0.99), 1)
  hand <- by_hand_lower(inc, units, level)
  if (is.na(hand[1])) next
  adds <- adds + 1L
  second_form <- second_form + (hand[2] == 0)
  above <- above + (hand[1] > length(inc))
  agrees <- agrees + (abs(hand[1] - lower_inext(inc, units, level)) < 0.00051)
}
say("inext.lower.sweep", c(adds, above, agrees, second_form))
# the interval where no species is added is not always short or near the species observed
wide <- pk_fit_richness(mk(c(rep(2, 30), rep(20, 5)), 200))
say("none_added.wide", c(wide$estimates$estimate[1], wide$estimates$lower[1], wide$estimates$upper[1]))
say("none_added.wide.checks_pass", all(wide$diagnostics$pass[wide$diagnostics$check %in% c("coverage", "seen_twice")]))
# what iNEXT rounds: the estimate, standard error and upper end to 3 decimals; DataInfo()'s coverage to 4, where
# estimateD()'s is not rounded
rounded_to <- function(x, d) all(abs(x - round(x, d)) < 1e-12)
set.seed(1)   # the check's small survey
y <- pk_sim_richness(20, 40, p = c(rep(0.4, 5), rep(0.03, 15)))
freq <- c(ncol(y), rowSums(y)[rowSums(y) > 0])
chao <- iNEXT::ChaoRichness(freq, datatype = "incidence_freq")
shown <- c(chao[[2]], chao[[3]], chao[[5]])
say("rounding.chao_to_3", rounded_to(shown, 3) && !rounded_to(shown, 2))
sc <- iNEXT::DataInfo(freq, datatype = "incidence_freq")$SC
say("rounding.datainfo_to_4", rounded_to(sc, 4))
say("rounding.estimated_not_to_4", !rounded_to(iNEXT::estimateD(freq, q = 0, datatype = "incidence_freq", base = "size", level = ncol(y), nboot = 0)$SC[1], 4))
# a fit draws no random numbers
set.seed(7)
before <- .Random.seed
invisible(est(c(1, 1, 2, 2, 5, 9), 10))
say("seed_unchanged", identical(before, .Random.seed))
# the fits with no interval among 4,000 small surveys, drawn as the read's findings say
set.seed(2)
found <- 0L
once_when_found <- integer()
for (i in 1:4000) {
  units <- sample(3:8, 1)
  inc <- sample(1:units, sample(2:6, 1), replace = TRUE)
  fit <- tryCatch(pk_fit_richness(mk(inc, units)), error = function(e) NULL)
  if (!is.null(fit) && is.na(fit$estimates$se[1])) {
    found <- found + 1L
    once_when_found <- c(once_when_found, sum(inc == 1))
  }
}
say("no_interval.of_4000", found)
say("no_interval.most_in_one_unit", max(once_when_found))
# refusals
refused <- function(y) tryCatch({ pk_fit_richness(y); "fitted" }, error = function(e) "refused")
two <- mk(c(1, 2, 3), 5); two[1, 1] <- 2L
say("refuse.a_two", refused(two))
say("refuse.missing", refused({ m <- mk(c(1, 2, 3), 5); m[1, 1] <- NA; m }))
say("refuse.one_unit", refused(matrix(1L, 3, 1)))
say("refuse.no_detection", refused(matrix(0L, 3, 4)))
# the checks a fit comes back with
fit <- pk_fit_richness(mk(c(1, 1, 2, 2, 5, 9), 10))
say("checks", paste(fit$diagnostics$check, ifelse(is.na(fit$diagnostics$pass), "not_run", "run")))
say("fit.loglik_aic", c(fit$loglik, fit$aic))
