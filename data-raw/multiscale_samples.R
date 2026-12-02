# What a multi-scale fit estimates as the samples taken at a site go from two to five, and
# where some sites have three samples and the rest one, each held to the rule and the bar of
# the recovery designs (peek#11).
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/multiscale_samples.R 2>&1 |
#     tee data-raw/logs/multiscale_samples/<yyyymmdd>_multiscale_samples_occupancy.txt
#
# Five questions. How much do a second, a third and a fifth sample at a site buy, where DNA
# is in most samples and where it is in few? Does a survey at the floors the rule for a
# standard design first had (35 sites, a site detection of 0.8) meet what the standard designs
# are held to? It does not (peek#49), so: where does the floor on site detection belong? The
# third is answered by a rule written before its run, at peek#68's gate
# (`recovery_floor_multiscale` and `recovery_floor_choose()` in R/recovery-multiscale.R): a
# grid of site detections and numbers of sites, theta solved for each detection, and the floor
# the lowest value at which every kind at it and above meets with a margin of 2 Monte Carlo
# errors. It is read on three samples a site (peek#92; two until then), with two samples a site
# measured beside it as context, which sets nothing. The last two are answered by rules
# written at peek#92's gate before their run, in the same file: may the rule say "half the
# sites with three samples", or must it say every site (`recovery_form_multiscale`,
# `recovery_form_choose()`: the weakest surveys "half" admits, three samples at half the sites
# and two or one at the rest)? And over what range of occupancy does the rule hold
# (`recovery_psi_range_multiscale`, `recovery_psi_range_choose()`: occupancy from 0.3 to 0.7
# with three and five samples a site, at the floor)? The range stopped at 0.5, so a sixth,
# answered by a rule written at peek#109's gate before its run: what floor on site detection
# holds the bar at occupancy 0.6 and 0.7 (`recovery_psi_floor_multiscale`,
# `recovery_psi_floor_choose()`: detections of 0.93, 0.96 and 0.98, three and five samples a
# site, 35, 40 and 60 sites)?
#
# Every survey has 3 replicates of each sample, occupancy 0.5 and detection in a replicate 0.6,
# but where a kind says otherwise: the form's surveys with one sample at the rest have p 0.9,
# and the range's have their own occupancy.
# Each kind of survey is a recovery design built here and run by the package's own harness
# (`recovery_run()`), `reps` surveys from one seed, so its bias, coverage, flags and unseen
# states are the harness's, and so are the two verdicts: `recovery_meets_bar()` on psi, theta
# and p, and `recovery_states_meet()` on the site and the sample state. A kind is a line of the
# table:
#   line                                 "table" for the kinds of the article's table, "grid"
#                                        for the grid the floor's rule reads (three samples a
#                                        site; two before peek#92), "context" for the same grid
#                                        with two samples a site (three before), "form" for the
#                                        form's cells, "range" for the range's, "floor_high"
#                                        for the floor above 0.5's above the floor
#   sites, samples ("3/1" is three at `several` sites and one at the rest; elsewhere `several`
#   is every site), total (samples in all), theta, psi, p
#   resampled, site_detection, in_rule   the share of sites with at least the rule's `samples`,
#                                        the chance that a site holding the species gives a
#                                        positive, and whether the survey meets every floor of
#                                        the rule
#   mean, bias, mcse, coverage           of the estimate of occupancy
#   q05, q95                             the 5% and 95% points of those estimates
#   flagged, no_interval                 the share of fits with a failed check, and with no
#                                        interval for occupancy
#   estimates_meet                       psi, theta and p all meet the bar
#   site_truth, site_mean, site_bias, site_calibration   at the sites with no positive: the
#                                        probability the true values give, the one the fit
#                                        gives, their difference, and the fit's less the share
#                                        of those sites that held the species
#   sample_bias, states_meet             the sample state, and whether both states meet their rule
#   meets                                estimates_meet and states_meet, with no fit in error:
#                                        what a standard design is held to
#   margin, nearest                      how far the nearest number the verdict reads is from
#                                        its line, in that number's Monte Carlo standard
#                                        errors, and which number it is: over the bias and the
#                                        coverage of psi, theta and p, and the bias, the
#                                        calibration and the coverage of both states (the
#                                        columns named for each). Not negative where the kind
#                                        meets: a number on its line meets, with a margin of
#                                        0. A verdict with a margin under 2 could read
#                                        the other way from another seed. Coverage is in it
#                                        since the grid (peek#68): with two samples a site and
#                                        theta near its ceiling, coverage is what decides.
#
# Then the floor: the grid's table as `recovery_floor_choose()` reads it, with its answer, and
# the same reading of the context line; then the form's table and answer, the range's, and the
# floor above 0.5's. Last of all, once everything measured is printed, it stops unless the floor
# read here is the site detection the form and the range were measured at, since both were built
# at the floor expected; and unless the floor above 0.5 read here is the package's
# `recovery_rule_multiscale_high`, since each kind's place in the rule was read with that. A run
# that stops there has still printed what it measured, and writes no bundle.
#
# Writes inst/vignette-data/samples_multiscale.rds for the model's article: the table, the
# floor's, the form's, the range's and the floor above 0.5's facts, tables and answers, the
# values every survey shares, the rule, its floor above 0.5 and the bar, the commit, date and machine, and a digest
# of the model's sources and of this script as it is running (`recovery_code_digest()`), which
# tests/testthat/test-recovery-bundle.R holds it to. Run it again after a change to either.
#
# It loads the source tree, not the installed package, and refuses to run with uncommitted or
# untracked changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, so the commit
# it records is the code that ran. The kinds are run on parallel workers, each loading the same
# source tree; a kind's numbers depend on its seed and not on the worker.

reps <- 10000L
seed <- 20261120L
psi <- 0.5
p <- 0.6
replicates <- 3L

this <- file.path("data-raw", "multiscale_samples.R")
depends <- c("R", "DESCRIPTION", "NAMESPACE", "data", this)
dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
if (length(attr(dirty, "status")) || length(dirty)) {
  stop("commit the changes to ", paste(depends, collapse = ", "), " first: the run records the commit it was made at")
}
commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
if (length(attr(commit, "status")) || length(commit) != 1) stop("git rev-parse HEAD failed")
pkgload::load_all(quiet = TRUE, helpers = FALSE)
ns <- asNamespace("peek")
# The digest of the code that is about to run, taken now: of the model's sources as just
# loaded, with this script, as it is running, in the place of the logged-run script. A copy
# that differs from the one in the tree gives a digest the tests will not accept.
# (Rscript writes a space in the path as "~+~")
running <- gsub("~+~", " ", sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)), fixed = TRUE)
if (length(running) != 1) stop("run this script with Rscript, so it can read its own code")
digest <- get("recovery_code_digest", ns)("multiscale", script = running)
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
started <- stamp()
cat("multiscale_samples\nstarted", started, "\ncommit", commit, "\ncode digest", digest, "\n")
cat("reps", reps, "seed", seed, "\n")
cat(R.version.string, "\n")
machine <- get("recovery_machine", ns)()
for (k in names(machine)) cat(k, machine[[k]], "\n")
rule <- get("recovery_rule_multiscale", ns)
cat("rule:", paste(names(rule), rule, collapse = ", "), "\n")
bar <- get("recovery_bar", ns)
cat("bar:", paste(names(bar), bar, collapse = ", "), "\n\n")

some <- function(several, sites, rest = 1L) c(rep(3L, several), rep(as.integer(rest), sites - several))
kinds <- list(
  list(sites = 40L, samples = 2L, theta = 0.6), list(sites = 40L, samples = 3L, theta = 0.6),
  list(sites = 40L, samples = 5L, theta = 0.6), list(sites = 40L, samples = some(12L, 40L), theta = 0.6),
  list(sites = 35L, samples = 2L, theta = 0.6), list(sites = 60L, samples = 2L, theta = 0.6),
  list(sites = 100L, samples = some(30L, 100L), theta = 0.6),
  list(sites = 40L, samples = 2L, theta = 0.3), list(sites = 40L, samples = 3L, theta = 0.3),
  list(sites = 40L, samples = 5L, theta = 0.3), list(sites = 40L, samples = some(12L, 40L), theta = 0.3),
  list(sites = 100L, samples = some(30L, 100L), theta = 0.3)
)
kinds <- lapply(kinds, function(k) c(k, list(psi = psi, p = p, line = "table")))
# The grid the floor's rule reads, and its context line: every site detection at every number
# of sites, in the order of `cells`, with the theta at which that many samples give a site
# holding the species a positive that often.
floor_facts <- get("recovery_floor_multiscale", ns)
cells <- expand.grid(sites = sort(floor_facts$sites), detection = sort(floor_facts$detection))
theta_for <- function(detection, samples) (1 - (1 - detection)^(1 / samples)) / (1 - (1 - p)^replicates)
on_line <- function(line, samples) {
  lapply(seq_len(nrow(cells)), function(i) {
    list(sites = as.integer(cells$sites[i]), samples = as.integer(samples),
         theta = theta_for(cells$detection[i], samples), psi = psi, p = p, line = line)
  })
}
kinds <- c(kinds, on_line("grid", floor_facts$samples), on_line("context", floor_facts$context))
# The form's cells: three samples at half the sites and `rest` at the others, theta solved over
# the sites for the detection (R/recovery-multiscale.R), each with its own p.
form_facts <- get("recovery_form_multiscale", ns)
form_cells <- get("recovery_form_cells", ns)(form_facts, replicates = replicates)
kinds <- c(kinds, lapply(seq_len(nrow(form_cells)), function(i) {
  f <- form_cells[i, ]
  stopifnot(form_facts$samples == 3)
  list(sites = as.integer(f$sites), samples = some(f$several, f$sites, f$rest), theta = f$theta, psi = psi, p = f$p,
       line = "form")
}))
# The range's cells: each occupancy with each number of samples at every site, at the range's
# site detection. Those at the shared occupancy with the floor line's samples are that line's
# own kinds, read from there and not run twice.
range_facts <- get("recovery_psi_range_multiscale", ns)
stopifnot(range_facts$centre == psi, range_facts$detection %in% floor_facts$detection,
          floor_facts$samples %in% range_facts$samples)
range_cells <- expand.grid(sites = range_facts$sites, samples = range_facts$samples, psi = range_facts$psi)
range_new <- range_cells[!(range_cells$psi == psi & range_cells$samples == floor_facts$samples), ]
kinds <- c(kinds, lapply(seq_len(nrow(range_new)), function(i) {
  r <- range_new[i, ]
  list(sites = as.integer(r$sites), samples = as.integer(r$samples),
       theta = theta_for(range_facts$detection, r$samples), psi = r$psi, p = p, line = "range")
}))
# The floor above occupancy 0.5 (peek#102, written at peek#109's gate): each occupancy above 0.5
# at each detection of its grid, with each number of samples at every site and each number of
# sites. Those at the floor are the range's own kinds, read from there and not run twice.
high_facts <- get("recovery_psi_floor_multiscale", ns)
high_cells <- get("recovery_psi_floor_cells", ns)(high_facts, replicates = replicates, p = p)
stopifnot(min(high_facts$detection) == range_facts$detection, all(high_facts$psi %in% range_facts$psi),
          setequal(high_facts$samples, range_facts$samples), setequal(high_facts$sites, range_facts$sites))
high_new <- high_cells[high_cells$detection != range_facts$detection, ]
kinds <- c(kinds, lapply(seq_len(nrow(high_new)), function(i) {
  h <- high_new[i, ]
  list(sites = as.integer(h$sites), samples = as.integer(h$samples), theta = h$theta, psi = h$psi, p = p,
       line = "floor_high")
}))

# One kind of survey, on a worker: a design as `recovery_designs_multiscale()` builds one, with
# the estimate of occupancy from each fit kept beside what the harness summarises.
run_kind <- function(kind, shared) {
  ns <- asNamespace("peek")
  sites <- kind$sites
  samples <- rep_len(kind$samples, sites)
  kept <- new.env()
  kept$psi <- numeric()
  kept$blank <- logical()
  kept$covered <- NULL
  states_of <- get("states_multiscale", ns)
  states_survey <- get("states_survey", ns)
  design <- list(
    kind = "hard", facts = c(kind, shared["replicates"]), description = "",
    simulate = function() {
      peek::pk_sim_multiscale(sites, samples, shared$replicates, psi = kind$psi, theta = kind$theta, p = kind$p)
    },
    fit = function(sim) peek::pk_fit_multiscale(sim, nsim = 0),
    targets = function(fit, sim) {
      est <- fit$estimates
      kept$psi <- c(kept$psi, est$estimate[est$parameter == "psi"])
      kept$blank <- c(kept$blank, is.na(est$lower[est$parameter == "psi"]))
      cbind(
        data.frame(parameter = c("psi", "theta", "p"), truth = c(kind$psi, kind$theta, kind$p)),
        est[c("estimate", "lower", "upper")]
      )
    },
    # each survey's share of units covered, by state, kept as the harness takes it: the
    # coverage of a state is their mean, and its Monte Carlo error is theirs
    states = function(fit, sim) {
      units <- states_of(fit, sim)
      kept$covered <- rbind(kept$covered, states_survey(units)[c("state", "covered")])
      units
    }
  )
  run <- get("recovery_run", ns)("multiscale", design, reps = shared$reps, seed = shared$seed)
  s <- run$summary
  occupancy <- s[s$parameter == "psi", ]
  st <- run$states
  shows <- 1 - (1 - kind$p)^shared$replicates
  rule <- shared$rule
  # the coverage of each state, and its error over surveys
  state_cover <- function(k) kept$covered$covered[kept$covered$state == k]
  cover_mcse <- function(x) stats::sd(x) / sqrt(length(x))
  by_name <- function(k) s[s$parameter == k, ]
  state <- function(k) st[st$state == k, ]
  stopifnot(
    isTRUE(all.equal(mean(state_cover("site")), state("site")$coverage)),
    isTRUE(all.equal(mean(state_cover("sample")), state("sample")$coverage))
  )
  out <- data.frame(
    line = kind$line,
    sites = sites, samples = paste(unique(samples), collapse = "/"), several = sum(samples == max(samples)),
    total = sum(samples), theta = kind$theta, psi = kind$psi, p = kind$p,
    resampled = mean(samples >= rule[["samples"]]),
    site_detection = mean(1 - (1 - kind$theta * shows)^samples), n = occupancy$n, errors = run$errors,
    mean = occupancy$mean, bias = occupancy$bias, mcse = occupancy$mcse, coverage = occupancy$coverage,
    q05 = unname(stats::quantile(kept$psi, 0.05)), q95 = unname(stats::quantile(kept$psi, 0.95)),
    flagged = run$flags$share[run$flags$check == "any"], no_interval = mean(kept$blank),
    estimates_meet = all(get("recovery_meets_bar", ns)(s)),
    site_truth = st$truth[st$state == "site"], site_mean = st$mean[st$state == "site"],
    site_bias = st$bias[st$state == "site"], site_mcse = st$mcse[st$state == "site"],
    site_calibration = st$calibration[st$state == "site"],
    site_calibration_mcse = st$calibration_mcse[st$state == "site"],
    sample_bias = st$bias[st$state == "sample"], states_meet = all(get("recovery_states_meet", ns)(st)),
    # the rest of what the verdict reads, so the margin can be worked out again from the table
    theta_bias = by_name("theta")$bias, theta_mcse = by_name("theta")$mcse, theta_coverage = by_name("theta")$coverage,
    p_bias = by_name("p")$bias, p_mcse = by_name("p")$mcse, p_coverage = by_name("p")$coverage,
    site_coverage = state("site")$coverage, site_coverage_mcse = cover_mcse(state_cover("site")),
    sample_mcse = state("sample")$mcse, sample_calibration = state("sample")$calibration,
    sample_calibration_mcse = state("sample")$calibration_mcse, sample_coverage = state("sample")$coverage,
    sample_coverage_mcse = cover_mcse(state_cover("sample"))
  )
  # How far each number the verdict reads is from its line, in its own Monte Carlo errors. A
  # coverage of an estimate is a share of fits, so its error is a share's.
  line <- shared$bar[["bias"]]
  least <- shared$bar[["coverage"]]
  share_mcse <- function(x) sqrt(x * (1 - x) / shared$reps)
  distances <- c(
    psi_bias = (line - abs(out$bias)) / out$mcse,
    theta_bias = (line - abs(out$theta_bias)) / out$theta_mcse,
    p_bias = (line - abs(out$p_bias)) / out$p_mcse,
    psi_coverage = (out$coverage - least) / share_mcse(out$coverage),
    theta_coverage = (out$theta_coverage - least) / share_mcse(out$theta_coverage),
    p_coverage = (out$p_coverage - least) / share_mcse(out$p_coverage),
    site_bias = (line - abs(out$site_bias)) / out$site_mcse,
    site_calibration = (line - abs(out$site_calibration)) / out$site_calibration_mcse,
    site_coverage = (out$site_coverage - least) / out$site_coverage_mcse,
    sample_bias = (line - abs(out$sample_bias)) / out$sample_mcse,
    sample_calibration = (line - abs(out$sample_calibration)) / out$sample_calibration_mcse,
    sample_coverage = (out$sample_coverage - least) / out$sample_coverage_mcse
  )
  out$margin <- min(distances)
  out$nearest <- names(distances)[which.min(distances)]
  # a kind built at the floor is at it: its detection is a mean over its sites, or a solve to
  # 1e-12, and can land a last bit under the value it was built for
  out$in_rule <- get("recovery_in_rule_multiscale", ns)(
    data.frame(sites = sites, psi = kind$psi, theta = kind$theta, detected = out$site_detection,
               sample_detected = shows, resampled = out$resampled),
    rule = rule, high = shared$high
  )
  out$meets <- out$estimates_meet && out$states_meet && out$errors == 0
  stopifnot(length(kept$psi) == occupancy$n, nrow(st) == 2)
  out
}

rule_high <- get("recovery_rule_multiscale_high", ns)
cat("the floor above occupancy 0.5 in the package as it runs:",
    if (nrow(rule_high)) paste(rule_high$psi, "at", rule_high$detected, collapse = ", ") else "none", "\n")
shared <- list(replicates = replicates, reps = reps, seed = seed, rule = rule, high = rule_high, bar = bar)
workers <- parallel::makeCluster(min(length(kinds), max(1L, parallel::detectCores() - 2L)))
out <- tryCatch({
  root <- getwd()
  parallel::clusterCall(workers, function(root) {
    setwd(root)
    pkgload::load_all(quiet = TRUE, helpers = FALSE)
    NULL
  }, root)
  do.call(rbind, parallel::parLapply(workers, kinds, run_kind, shared = shared))
}, finally = parallel::stopCluster(workers))

options(width = 200)
print(format(out, digits = 3), row.names = FALSE)
stopifnot(
  nrow(out) == length(kinds), !anyNA(out), all(out$n == reps), all(out$errors == 0), all(is.finite(out$margin)),
  # a kind meets exactly where no number is outside its line: one on its line meets, as the
  # bar reads it, with a margin of 0 (a coverage of 9,000 fits of 10,000 is such a number)
  identical(out$meets, out$margin >= 0),
  !anyDuplicated(out[c("sites", "samples", "several", "theta", "psi", "p")])
)

# The floor. Each line's kinds are in the order of `cells`, and each is at the site detection
# it was built for.
choose <- get("recovery_floor_choose", ns)
read_line <- function(line) {
  k <- out[out$line == line, ]
  stopifnot(nrow(k) == nrow(cells), all(k$sites == cells$sites), all(abs(k$site_detection - cells$detection) < 1e-9))
  choose(cbind(cells[c("detection", "sites")], k[c("meets", "margin")]), floor_facts)
}
floor <- list(facts = floor_facts, choice = read_line("grid"), context = read_line("context"))
show_choice <- function(label, choice) {
  cat("\n", label, "\n", sep = "")
  print(format(choice$cells, digits = 3), row.names = FALSE)
  cat(
    "floor ", choice$floor, if (choice$qualified) "" else ", by the fallback: no value of the grid qualifies",
    "\n", sep = ""
  )
}
show_choice(
  paste0("the floor on site detection, by the rule: ", floor_facts$samples, " samples a site, a margin of ",
         floor_facts$margin, " Monte Carlo errors"),
  floor$choice
)
show_choice(
  paste0("the same rule read on ", floor_facts$context, " samples a site, which sets nothing"), floor$context
)
cat("the rule's floor in the package as it ran: ", rule[["detected"]], "\n", sep = "")

# The form: its kinds in the order of its cells, each at the detection it was built for.
form_kinds <- out[out$line == "form", ]
stopifnot(
  nrow(form_kinds) == nrow(form_cells), all(form_kinds$sites == form_cells$sites),
  all(form_kinds$several == form_cells$several), all(abs(form_kinds$site_detection - form_cells$detection) < 1e-9)
)
form <- list(
  facts = form_facts,
  choice = get("recovery_form_choose", ns)(
    cbind(form_cells[c("rest", "detection", "sites")], form_kinds[c("meets", "margin")]), form_facts,
    admitted = form_cells
  )
)
cat("\nthe form, by the rule: three samples at half the sites and two or one at the rest, a margin of ",
    form_facts$margin, " Monte Carlo errors\n", sep = "")
print(format(form$choice$cells, digits = 3), row.names = FALSE)
cat("the share of sites with three samples the rule asks for: ", form$choice$share,
    if (form$choice$qualified) " (half: every cell inside)" else " (every site: a cell is outside)", "\n", sep = "")

# The range: its own kinds and the floor line's at the range's detection, every one at it.
in_range <- rbind(
  out[out$line == "range", ],
  out[out$line == "grid" & abs(out$site_detection - range_facts$detection) < 1e-9, ]
)
stopifnot(nrow(in_range) == nrow(range_cells), all(abs(in_range$site_detection - range_facts$detection) < 1e-9))
psi_range <- list(
  facts = range_facts,
  choice = get("recovery_psi_range_choose", ns)(
    data.frame(psi = in_range$psi, samples = as.numeric(in_range$samples), sites = in_range$sites,
               meets = in_range$meets, margin = in_range$margin),
    range_facts
  )
)
cat("\nthe range of occupancy, by the rule: three and five samples a site at a site detection of ",
    range_facts$detection, ", a margin of ", range_facts$margin, " Monte Carlo errors\n", sep = "")
print(format(psi_range$choice$cells, digits = 3), row.names = FALSE)
cat("occupancy from ", psi_range$choice$psi_low, " to ", psi_range$choice$psi_high,
    if (psi_range$choice$qualified) "" else ", an end held at the centre: a value next to it is outside",
    "\n", sep = "")

# The floor above 0.5: its new kinds and the range's at the floor, matched to the grid's cells by
# occupancy, detection, samples and sites.
on_high <- rbind(out[out$line == "floor_high", ], out[out$line == "range" & out$psi %in% high_facts$psi, ])
at <- match(paste(high_cells$psi, high_cells$detection, high_cells$samples, high_cells$sites),
            paste(on_high$psi, round(on_high$site_detection, 9), on_high$samples, on_high$sites))
stopifnot(nrow(on_high) == nrow(high_cells), !anyNA(at), all(abs(on_high$theta[at] - high_cells$theta) < 1e-12))
high <- list(
  facts = high_facts,
  choice = get("recovery_psi_floor_choose", ns)(
    cbind(high_cells[c("psi", "detection", "samples", "sites")], on_high[at, c("meets", "margin")]), high_facts
  )
)
cat("\nthe floor on site detection above occupancy 0.5, by the rule: three and five samples a site, a margin of ",
    high_facts$margin, " Monte Carlo errors\n", sep = "")
print(format(high$choice$cells, digits = 3), row.names = FALSE)
cat("occupancy to ", high$choice$psi_high,
    if (high$choice$qualified) {
      paste0(", each at a floor of ", paste(high$choice$floors$psi, "at", high$choice$floors$detected, collapse = ", "))
    } else {
      ": no occupancy above 0.5 has a floor in the grid"
    },
    "\n", sep = "")

# The form and the range were built at the floor expected, and every kind's place in the rule
# was read with the floor above 0.5 the package had. Read last, so a run that stops here has
# printed all it measured.
if (floor$choice$floor != min(form_facts$detection) || floor$choice$floor != range_facts$detection) {
  stop("the floor read here, ", floor$choice$floor, ", is not the site detection the form and the range were ",
       "measured at, ", min(form_facts$detection), ": they are run again at the floor, and no bundle is written")
}
if (!identical(high$choice$floors, rule_high)) {
  stop("the floor above occupancy 0.5 read here is not the one the package had as it ran, so each kind's place in ",
       "the rule was read against another: set recovery_rule_multiscale_high to the answer and run again; no bundle ",
       "is written")
}

bundle <- list(
  kinds = out, floor = floor, form = form, range = psi_range, high = high,
  facts = list(psi = psi, p = p, replicates = replicates), rule = rule, rule_high = rule_high, bar = bar,
  built = list(commit = commit, date = started, reps = reps, seed = seed, r = R.version.string, machine = machine),
  digest = digest
)
bundle_path <- file.path("inst", "vignette-data", "samples_multiscale.rds")
saveRDS(bundle, bundle_path, version = 2)
cat("\nwrote", bundle_path, "\nfinished", stamp(), "\n")
