# The surveys multi-scale occupancy is tested on (peek#11). The numbers and the rule were
# fixed in the plan, at its gate, before any recovery result of this code existed, but for
# four, each chosen later on measurements, below: the floor on site detection, first 0.8
# (`recovery_floor_choose()`; peek#49, peek#68); the samples a site that count, three, which
# is the line the floor's rule is read on, chosen after both lines' results were seen (peek#92);
# the share of sites that must have them (`recovery_form_choose()`; peek#88); and the range of
# occupancy, first 0.3 to 0.7 (`recovery_psi_range_choose()`; peek#86). The three rules were
# each written before their runs; the choice of line was made on results.
#
# "Standard" is a rule, not a list, read on a survey's mean over its sites and on the
# replicates the protocol planned: at least 35 sites; psi from 0.3 to 0.5; theta from 0.1 to
# 0.9; a probability of at least 0.93 that the samples and replicates taken at a site detect
# the species where it is; a probability of at least 0.8 that a sample's replicates show DNA
# that is in it; and at least half the sites with three or more samples (`samples`, the number
# a site needs to count towards `resampled`). A hard case is outside the rule; it is held to
# what it is measured to do.
#
# The rule is `recovery_rule_multiscale`, below; the tests hold every design to it and the
# article prints it.
#
# Each design's numbers are written once, in its `facts`. The simulator, the truth the
# estimates are held against and the description are all built from them.
recovery_rule_multiscale <- c(
  sites = 35, psi_low = 0.3, psi_high = 0.5, theta_low = 0.1, theta_high = 0.9, detected = 0.93,
  sample_detected = 0.8, samples = 3, resampled = 0.5
)

# The floor on site detection, `detected`, is not a number written before any result as the
# rest of the rule is. Surveys measured at the floor first written, 0.8, missed what a standard
# design is held to (peek#49), so the floor is chosen by a rule, written with its grid at
# peek#68's gate before the grid was run: `data-raw/multiscale_samples.R` measures the grid,
# `recovery_floor_choose()` reads it, and tests/testthat/test-recovery-bundle.R holds
# `recovery_rule_multiscale[["detected"]]` to the answer. Read on two samples a site
# (peek#68) the answer was 0.96, by the fallback: no value of the grid qualifies (at 0.96 a
# survey of 35 sites misses on the coverage of the sample state, with theta at 0.85, near its
# ceiling). Read on three samples a site (peek#92) it is 0.93, qualified, and that is the
# floor. research/recovery_multiscale_rule.md has the tables.
#
# The grid: each site detection at each number of sites, with `samples` samples at every site
# and theta solved for the detection, the surveys' other values being the samples script's
# (3 replicates, psi 0.5, p 0.6). `context` is a second number of samples a site, measured at
# the same values and read by the same rule beside the first, which sets nothing.
#
# At peek#92's gate the floor became the reading on three samples a site, with two as its
# context: the grid and the rule are as peek#68 wrote them, and the line they are read on was
# chosen after both lines' results were seen (three samples read 0.93, qualified). So it is a
# choice made on results, and the form below, which says what part of a survey must have the
# three samples, is the rule written before its run that keeps it honest.
recovery_floor_multiscale <- list(
  detection = c(0.84, 0.87, 0.90, 0.93, 0.96), sites = c(35, 40, 60), samples = 3, margin = 2,
  fallback = 0.96, context = 2
)

# The rule, read on the grid's table: one row for each site detection and number of sites,
# with `meets`, whether that kind of survey meets what a standard design is held to, and
# `margin`, how far the nearest number its verdict reads is from its line, in that number's
# Monte Carlo standard errors.
#
# A cell is inside where it meets with a margin of at least `margin`. The floor is the lowest
# site detection at which every cell at it and at every larger value is inside, at every
# number of sites. Where no value qualifies the floor is `fallback`, and `qualified` is FALSE:
# the owner is told. The answer carries the table with each cell's place.
recovery_floor_choose <- function(table, facts = recovery_floor_multiscale) {
  cols <- c("detection", "sites", "meets", "margin")
  if (!all(cols %in% names(table))) {
    chk::abort_chk("The table must have the columns ", paste(cols, collapse = ", "), ".")
  }
  cells <- table[order(table$detection, table$sites), cols]
  rownames(cells) <- NULL
  grid <- expand.grid(sites = sort(facts$sites), detection = sort(facts$detection))
  if (nrow(cells) != nrow(grid) || !all(cells$detection == grid$detection) || !all(cells$sites == grid$sites)) {
    chk::abort_chk("The table must have one row for each site detection and site count of the grid.")
  }
  if (anyNA(cells$meets) || anyNA(cells$margin)) chk::abort_chk("The table has a verdict or a margin missing.")
  cells$inside <- cells$meets & cells$margin >= facts$margin
  for (floor in sort(facts$detection)) {
    if (all(cells$inside[cells$detection >= floor])) return(list(floor = floor, qualified = TRUE, cells = cells))
  }
  list(floor = facts$fallback, qualified = FALSE, cells = cells)
}

# The rule's form (peek#88), written at peek#92's gate before its run: whether "at least half
# the sites with three or more samples" may stand, or the rule needs three at every site. The
# weakest surveys the wording "half" admits are measured: three samples at `share` of the
# sites (the ceiling, so 18 of 35) and `rest` at the others, on two lines, two samples at the
# rest with p 0.6 and one with p 0.9, at each site detection and number of sites, theta solved
# for the detection over all the sites. A cell whose theta is above the rule's ceiling, or
# that no theta reaches, is one the wording does not admit, and is not measured: with one
# sample at the rest that leaves out 0.96 (and, at p 0.6, 0.93 too, so that line is at 0.9).
recovery_form_multiscale <- list(
  samples = 3, share = 0.5, detection = c(0.93, 0.96), sites = c(35, 40, 60), rest = c(2, 1), p = c(0.6, 0.9),
  margin = 2
)

# The cells of the form: one row for each line, site detection and number of sites the wording
# admits, with `several`, the sites at `samples`, and the theta that gives the detection.
recovery_form_cells <- function(facts = recovery_form_multiscale, replicates = 3,
                                theta_high = recovery_rule_multiscale[["theta_high"]]) {
  out <- expand.grid(sites = facts$sites, detection = facts$detection, line = seq_along(facts$rest))
  out$rest <- facts$rest[out$line]
  out$p <- facts$p[out$line]
  out$several <- ceiling(facts$share * out$sites)
  out$theta <- mapply(function(sites, several, rest, p, detection) {
    shows <- 1 - (1 - p)^replicates
    mean_detection <- function(theta) {
      (several * (1 - (1 - theta * shows)^facts$samples) + (sites - several) * (1 - (1 - theta * shows)^rest)) / sites
    }
    if (mean_detection(1) < detection) return(NA_real_)
    stats::uniroot(function(theta) mean_detection(theta) - detection, c(0, 1), tol = 1e-12)$root
  }, out$sites, out$several, out$rest, out$p, out$detection)
  out <- out[!is.na(out$theta) & out$theta <= theta_high, c("rest", "p", "detection", "sites", "several", "theta")]
  rownames(out) <- NULL
  out
}

# The form, read on its table: one row for each admitted cell, with `meets` and `margin` as the
# floor's table has them. Every cell inside, meeting with a margin of at least `margin`, and
# the wording is "half": `share` is the facts' share, and `qualified` TRUE. Any cell outside and
# the rule needs three samples at every site: `share` is 1, `qualified` FALSE, and the owner is
# told.
recovery_form_choose <- function(table, facts = recovery_form_multiscale, admitted = recovery_form_cells(facts)) {
  need <- c("rest", "detection", "sites", "meets", "margin")
  if (!all(need %in% names(table))) {
    chk::abort_chk("The table must have the columns ", paste(need, collapse = ", "), ".")
  }
  key <- function(x) paste(x$rest, x$detection, x$sites)
  if (nrow(table) != nrow(admitted) || anyDuplicated(key(table)) || !setequal(key(table), key(admitted))) {
    chk::abort_chk("The table must have one row for each cell the wording admits.")
  }
  if (any(is.na(table$meets) | is.na(table$margin))) chk::abort_chk("The table has a verdict or a margin missing.")
  form <- table[match(key(admitted), key(table)), need]
  rownames(form) <- NULL
  form$inside <- form$meets & !(form$margin < facts$margin)
  every <- all(form$inside)
  list(share = if (every) facts$share else 1, qualified = every, cells = form)
}

# The range of occupancy the rule claims (peek#86), written at peek#92's gate before its run.
# Each value of `psi` with three and with five samples at every site, at the floor on site
# detection, at each number of sites. Each end is the farthest value from `centre` at which
# every cell at it and at every value between it and `centre` is inside by `margin`. An end
# that cannot leave `centre` stays there, and `qualified` is FALSE: the owner is told. The
# values are written out, since seq(0.3, 0.7, by = 0.1) holds a fourth value that is not 0.6.
recovery_psi_range_multiscale <- list(
  psi = c(0.3, 0.4, 0.5, 0.6, 0.7), centre = 0.5, samples = c(3, 5), sites = c(35, 40, 60), detection = 0.93,
  margin = 2
)

recovery_psi_range_choose <- function(table, facts = recovery_psi_range_multiscale) {
  need <- c("psi", "samples", "sites", "meets", "margin")
  if (!all(need %in% names(table))) {
    chk::abort_chk("The table must have the columns ", paste(need, collapse = ", "), ".")
  }
  whole <- expand.grid(sites = facts$sites, samples = facts$samples, psi = facts$psi)
  key <- function(x) paste(x$psi, x$samples, x$sites)
  if (nrow(table) != nrow(whole) || anyDuplicated(key(table)) || !setequal(key(table), key(whole))) {
    chk::abort_chk("The table must have one row for each occupancy, number of samples and number of sites.")
  }
  if (anyNA(table[c("meets", "margin")])) chk::abort_chk("The table has a verdict or a margin missing.")
  range <- table[match(key(whole), key(table)), need]
  rownames(range) <- NULL
  range$inside <- range$meets & !(range$margin < facts$margin)
  held <- function(value) all(range$inside[range$psi == value])
  walk <- function(values) {
    end <- facts$centre
    for (value in values) {
      if (!held(value)) break
      end <- value
    }
    end
  }
  centre_held <- held(facts$centre)
  low <- if (centre_held) walk(sort(facts$psi[facts$psi < facts$centre], decreasing = TRUE)) else facts$centre
  high <- if (centre_held) walk(sort(facts$psi[facts$psi > facts$centre])) else facts$centre
  list(
    psi_low = low, psi_high = high, qualified = centre_held && low < facts$centre && high > facts$centre,
    cells = range
  )
}

# The floor on site detection above occupancy 0.5 (peek#102), written at peek#109's gate before
# its run (owner, 2026-12-02: a floor that rises with occupancy, chosen over a range that widens
# with the number of sites). At the floor, 0.93, the range's rule stopped at 0.5: at 0.6 three
# cells miss on the site state's bias at sites with no positive, which a higher detection
# shrinks. So each occupancy above 0.5 is measured at higher detections too, with three and with
# five samples at every site, at each number of sites. The cells at 0.93 are the range's own.
recovery_psi_floor_multiscale <- list(
  psi = c(0.6, 0.7), detection = c(0.93, 0.96, 0.98), samples = c(3, 5), sites = c(35, 40, 60), margin = 2
)

# The cells of that grid, with the theta at which the samples give a site holding the species a
# positive that often (`replicates` replicates a sample, each showing DNA with probability `p`).
recovery_psi_floor_cells <- function(facts = recovery_psi_floor_multiscale, replicates = 3, p = 0.6) {
  out <- expand.grid(sites = facts$sites, samples = facts$samples, detection = facts$detection, psi = facts$psi)
  out$theta <- (1 - (1 - out$detection)^(1 / out$samples)) / (1 - (1 - p)^replicates)
  out[c("psi", "detection", "samples", "sites", "theta")]
}

# The rule, read on the grid's table: one row for each occupancy, detection, number of samples
# and number of sites, with `meets` and `margin` as the floor's table has them. For each
# occupancy in order, its floor is the lowest detection at which every cell at that occupancy and
# at every higher detection meets with a margin of at least `margin`; a floor below a lower
# occupancy's is raised to it. The range climbs while each occupancy has a floor, and stops at
# the first that has none. `floors` holds the occupancies claimed with their floors, `psi_high`
# the highest claimed (0.5, the range's, where none is), and `qualified` is FALSE where none is:
# the owner is told.
recovery_psi_floor_choose <- function(table, facts = recovery_psi_floor_multiscale) {
  need <- c("psi", "detection", "samples", "sites", "meets", "margin")
  if (!all(need %in% names(table))) {
    chk::abort_chk("The table must have the columns ", paste(need, collapse = ", "), ".")
  }
  whole <- expand.grid(sites = facts$sites, samples = facts$samples, detection = facts$detection, psi = facts$psi)
  key <- function(x) paste(x$psi, x$detection, x$samples, x$sites)
  if (nrow(table) != nrow(whole) || anyDuplicated(key(table)) || !setequal(key(table), key(whole))) {
    chk::abort_chk("The table must have one row for each occupancy, detection, number of samples and number of sites.")
  }
  if (anyNA(table[c("meets", "margin")])) chk::abort_chk("The table has a verdict or a margin missing.")
  cells <- table[match(key(whole), key(table)), need]
  rownames(cells) <- NULL
  cells$inside <- cells$meets & !(cells$margin < facts$margin)
  floors <- data.frame(psi = numeric(), detected = numeric())
  for (value in sort(facts$psi)) {
    at <- cells[cells$psi == value, ]
    held <- vapply(sort(facts$detection), function(d) all(at$inside[at$detection >= d]), logical(1))
    if (!any(held)) break
    floor <- max(sort(facts$detection)[which(held)[1]], floors$detected)
    floors <- rbind(floors, data.frame(psi = value, detected = floor))
  }
  list(
    floors = floors, psi_high = if (nrow(floors)) max(floors$psi) else recovery_rule_multiscale[["psi_high"]],
    qualified = nrow(floors) > 0, cells = cells
  )
}

# The answer the package holds, set before the samples run to what a probe of 1,000 surveys a
# kind expected (planning/archive, issue 109), and held to the run's answer by
# tests/testthat/test-recovery-bundle.R: one row for each occupancy above 0.5 the rule claims,
# with its floor on site detection.
recovery_rule_multiscale_high <- data.frame(psi = c(0.6, 0.7), detected = c(0.96, 0.98))

# Whether surveys are inside the rule for a standard design, one row of `x` a survey: its
# `sites`, its mean occupancy `psi`, mean `theta` over the samples taken, `detected` (the mean
# probability that a site holding the species gives a positive), `sample_detected` (that a
# sample's replicates show DNA in it) and `resampled` (the share of sites with the rule's
# `samples` or more). Up to the rule's `psi_high` the floor on detection is its `detected`;
# above, each survey takes the floor of the lowest occupancy in `high` at or above its own, and
# one above every occupancy in `high` is outside. A floor is read less 1e-9, so a kind built at
# it is at it. `parts = TRUE` gives each part.
recovery_in_rule_multiscale <- function(x, rule = recovery_rule_multiscale, high = recovery_rule_multiscale_high,
                                        parts = FALSE) {
  if (is.unsorted(high$psi, strictly = TRUE) || any(high$psi <= rule[["psi_high"]])) {
    chk::abort_chk("`high` must hold one floor for each occupancy above the rule's, in order.")
  }
  top <- max(c(rule[["psi_high"]], high$psi))
  above <- findInterval(x$psi, c(rule[["psi_high"]], high$psi), left.open = TRUE)
  floor <- c(rule[["detected"]], high$detected)[pmin(above, nrow(high)) + 1]
  floor[x$psi > top] <- Inf
  out <- data.frame(
    sites = x$sites >= rule[["sites"]],
    psi = x$psi >= rule[["psi_low"]] & x$psi <= top,
    theta = x$theta >= rule[["theta_low"]] & x$theta <= rule[["theta_high"]],
    detected = x$detected >= floor - 1e-9,
    sample_detected = x$sample_detected >= rule[["sample_detected"]],
    resampled = x$resampled >= rule[["resampled"]]
  )
  if (parts) out else Reduce(`&`, out)
}

recovery_designs_multiscale <- function() {
  show <- function(x) paste(format(x, trim = TRUE), collapse = ", ")
  pick <- function(est, i = seq_len(nrow(est))) est[i, c("estimate", "lower", "upper")]
  three <- c("psi", "theta", "p")

  # one psi, one theta and one p, each held against the value it was simulated from
  plain <- function(kind, label, sites, samples, replicates, psi, theta, p) {
    facts <- list(sites = sites, samples = samples, replicates = replicates, psi = psi, theta = theta, p = p)
    list(
      kind = kind, facts = facts,
      description = paste0(
        label, ": ", sites, " sites, ", show(samples),
        if (length(samples) > 1) " samples in turn" else if (samples == 1) " sample" else " samples",
        ", ", replicates, " replicates, psi ", show(psi), ", theta ", show(theta), ", p ", show(p)
      ),
      simulate = function() {
        pk_sim_multiscale(sites, rep_len(samples, sites), replicates, psi = psi, theta = theta, p = p)
      },
      fit = function(sim) pk_fit_multiscale(sim, nsim = 0),
      targets = function(fit, sim) {
        cbind(data.frame(parameter = three, truth = c(psi, theta, p)), pick(fit$estimates))
      }
    )
  }

  covs <- list(sites = 60, samples = 6, replicates = 3, missing = 0.1, psi = 0.5, theta_intercept = 0.3,
               theta_slope = 0.8, p = 0.6, x = c(-1, 0, 1))
  stops <- list(sites = 40, samples = 5, replicates = 6, psi = 0.5, theta = 0.6, p = 0.4)

  designs <- list(
    goby_like = plain(
      "standard", "Samples that differ in number", 39, c(1, 2, 3, 4, 6, 8, 10, 12, 14, 16, 18, 20, 23), 6,
      0.5, 0.75, 0.75
    ),
    balanced = plain("standard", "A balanced survey", 40, 5, 3, 0.5, 0.6, 0.6),
    theta_covariate = list(
      kind = "standard", facts = covs,
      description = paste0(
        "A covariate on theta: ", covs$sites, " sites, ", covs$samples, " samples, ", covs$replicates,
        " replicates, ", show(covs$missing), " of replicates not run, psi ", show(covs$psi), ", logit theta = ",
        show(covs$theta_intercept), " + ", show(covs$theta_slope), " * x, x standard normal by sample, p ",
        show(covs$p)
      ),
      simulate = function() {
        x <- matrix(stats::rnorm(covs$sites * covs$samples), covs$sites, covs$samples)
        y <- pk_sim_multiscale(
          covs$sites, covs$samples, covs$replicates, psi = covs$psi,
          theta = stats::plogis(covs$theta_intercept + covs$theta_slope * x), p = covs$p, missing = covs$missing
        )
        list(y = y, sample = list(x = x))
      },
      fit = function(sim) pk_fit_multiscale(sim$y, theta = ~x, sample = sim$sample, nsim = 0),
      targets = function(fit, sim) {
        rbind(
          cbind(data.frame(parameter = "psi", truth = covs$psi), pick(fit$estimates, 1)),
          cbind(
            data.frame(
              parameter = paste("theta at x", covs$x),
              truth = stats::plogis(covs$theta_intercept + covs$theta_slope * covs$x)
            ),
            pick(stats::predict(fit, data.frame(x = covs$x), parameter = "theta"))
          ),
          cbind(data.frame(parameter = "p", truth = covs$p), pick(fit$estimates, 3))
        )
      }
    ),
    # outside the rule's floor on site detection, 0.93 (0.96 from peek#49 to peek#92): 0.84 here
    long_weak = plain("hard", "Many samples, DNA in few", 60, 12, 3, 0.5, 0.15, 0.6),
    stop_after_positive = list(
      kind = "standard", facts = stops,
      description = paste0(
        "Replicates stopped at a sample's first positive: ", stops$sites, " sites, ", stops$samples, " samples, ",
        stops$replicates, " replicates planned, psi ", show(stops$psi), ", theta ", show(stops$theta), ", p ",
        show(stops$p)
      ),
      simulate = function() {
        y <- pk_sim_multiscale(
          stops$sites, stops$samples, stops$replicates, psi = stops$psi, theta = stops$theta, p = stops$p
        )
        list(y = recovery_stop_multiscale(y), planned = !is.na(y))
      },
      fit = function(sim) pk_fit_multiscale(sim$y, nsim = 0),
      targets = function(fit, sim) {
        cbind(data.frame(parameter = three, truth = c(stops$psi, stops$theta, stops$p)), pick(fit$estimates))
      }
    ),
    one_sample = plain("hard", "One sample a site", 40, 1, 6, 0.5, 0.6, 0.6),
    theta_high = plain("hard", "DNA in nearly every sample", 40, 5, 3, 0.5, 0.97, 0.6),
    low_p = plain("hard", "Few replicates, low detection", 40, 5, 3, 0.5, 0.6, 0.15)
  )
  # With one sample a site only the product of psi and theta is estimated, so that design
  # holds the product too. It has no interval of its own.
  apart <- designs$one_sample$targets
  designs$one_sample$targets <- function(fit, sim) {
    f <- designs$one_sample$facts
    rbind(
      apart(fit, sim),
      data.frame(parameter = "psi x theta", truth = f$psi * f$theta, estimate = prod(fit$estimates$estimate[1:2]),
                 lower = NA_real_, upper = NA_real_)
    )
  }
  # every design holds both unseen states (peek#20): each fitted site and each sample taken
  for (k in names(designs)) designs[[k]]$states <- states_multiscale
  designs
}

# A protocol that stops running a sample's replicates at its first positive: the replicates
# after it are not run. What is skipped depends only on what earlier replicates showed, so
# the likelihood of what was run is the model's own.
recovery_stop_multiscale <- function(y) {
  y[multiscale_after_positive(y)] <- NA_integer_
  y
}

# A design's `states`: one row per fitted site and one per sample taken. `truth` is the
# probability of the state given the survey, at the values it was simulated from: the
# formulas of `multiscale_states()`, written again here from the simulator's `psi`, `theta`
# and `p`, so the two are held against each other. `occupied` is the state the simulator
# drew: whether the site held the species, and whether the sample held its DNA. Units are
# matched by the row and column of `y`, as the fit names them.
states_multiscale <- function(fit, sim) {
  y <- if (is.list(sim)) sim$y else sim
  truth <- attr(y, "truth")
  run <- !is.na(y)
  missed <- 1 - truth$p
  missed[!run] <- 1
  # the probability that a sample's replicates are all empty when it holds the DNA
  empty <- apply(missed, c(1, 2), prod)
  positive <- apply(y, c(1, 2), function(v) any(v == 1, na.rm = TRUE))
  taken <- apply(run, c(1, 2), any)
  no_positive <- truth$theta * empty + 1 - truth$theta
  # a sample sure to hold the DNA and sure to show it cannot come back empty: no truth
  in_sample <- ifelse(positive, 1, ifelse(no_positive > 0, truth$theta * empty / no_positive, NA_real_))
  held <- truth$psi * apply(ifelse(positive | !taken, 1, no_positive), 1, prod)
  at_site <- ifelse(held + 1 - truth$psi > 0, held / (held + 1 - truth$psi), NA_real_)
  at_site[rowSums(positive) > 0] <- 1
  s <- fit$states$site
  a <- fit$states$sample
  cell <- cbind(a$site, a$sample)
  rbind(
    data.frame(
      state = "site", detected = s$detected, truth = at_site[s$site], estimate = s$estimate, lower = s$lower,
      upper = s$upper, occupied = truth$z[s$site] == 1L
    ),
    data.frame(
      state = "sample", detected = a$detected, truth = (at_site * in_sample)[cell], estimate = a$estimate,
      lower = a$lower, upper = a$upper, occupied = truth$a[cell] == 1L
    )
  )
}

# The surveys the goodness-of-fit check is measured on, each written once: the logged run and
# the tests both simulate from these. A `theta` with two values puts the sites in two equal
# groups; a `p` with two values gives them to the samples in turn, across sites and samples,
# so a site has samples of both kinds. `stop` runs a sample's replicates only to its first
# positive (peek#21): the model holds there, and the check, which takes the replicates not run
# as fixed in advance, does not apply. `stops` is last, so the scenarios before it draw the
# surveys they always drew.
recovery_gof_multiscale <- function() {
  base <- list(sites = 40, samples = 5, replicates = 6, psi = 0.5, theta = 0.6, p = 0.4, stop = FALSE)
  with <- function(what, ...) utils::modifyList(c(list(what = what), base), list(...))
  list(
    holds = with("model holds"),
    p_differs = with("p differs among samples", p = c(0.9, 0.2)),
    theta_differs = with("theta differs among sites", theta = c(0.9, 0.2)),
    stops = with("model holds, replicates stopped at a sample's first positive", stop = TRUE)
  )
}

recovery_gof_sim_multiscale <- function(scenario) {
  shape <- c(scenario$sites, scenario$samples, scenario$replicates)
  theta <- rep(scenario$theta, each = scenario$sites / length(scenario$theta))
  kind <- (row(matrix(0, shape[1], shape[2])) + col(matrix(0, shape[1], shape[2]))) %% length(scenario$p) + 1
  y <- pk_sim_multiscale(
    shape[1], shape[2], shape[3], psi = scenario$psi, theta = theta, p = array(scenario$p[kind], shape)
  )
  if (scenario$stop) recovery_stop_multiscale(y) else y
}
