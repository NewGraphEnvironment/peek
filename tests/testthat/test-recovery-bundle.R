# The article and research/recovery.md read a bundle written by data-raw/recovery_run.R. If the
# code has changed since that run, the bundle describes code that is no longer here. Two
# checks, in R/recovery.R: a digest of the code itself, exact, compared wherever the tests run
# from a source tree; and a short run of the standard designs and the checks
# (peek:::recovery_fingerprint()), which runs everywhere, R CMD check included, and sees less.
# every model with a logged run has a bundle, held the same way
models <- names(peek:::recovery_sources)

for (model in models) {
  test_that(paste("the", model, "bundle was built from the code as it is now"), {
    root <- testthat::test_path("..", "..")
    skip_if_not(file.exists(file.path(root, "R", "recovery.R")), "not run from a source tree")
    path <- file.path(root, "inst", "vignette-data", paste0("recovery_", model, ".rds"))
    expect_true(file.exists(path))
    bundle <- readRDS(path)
    # every file under R/ is in a model's list of sources, or in the list of those in none, or
    # is a reader (`records_readers`) or a later step after the read (`records_steps`), each
    # kept outside every digest, so adding one moves none
    listed <- c(
      unlist(peek:::recovery_sources, use.names = FALSE), peek:::recovery_sources_none, peek:::records_readers,
      peek:::records_steps
    )
    expect_setequal(file.path("R", list.files(file.path(root, "R"))), grep("^R/", listed, value = TRUE))
    # the digest reads code as this R deparses it, so it is compared under the R that built it
    skip_if_not(identical(bundle$built$r, R.version.string), "the bundle was built under another R")
    expect_match(bundle$digest, "^[0-9a-f]{32}$")
    expect_identical(peek:::recovery_code_digest(model, root), bundle$digest)
  })
}

test_that("the code digest moves with the code and with nothing else", {
  root <- testthat::test_path("..", "..")
  skip_if_not(file.exists(file.path(root, "R", "recovery.R")), "not run from a source tree")
  listed <- peek:::recovery_sources$occupancy
  copy <- file.path(tempfile("digest"), c("a", "b"))
  for (dir in copy) {
    for (f in listed) {
      dir.create(dirname(file.path(dir, f)), recursive = TRUE, showWarnings = FALSE)
      file.copy(file.path(root, f), file.path(dir, f))
    }
  }
  here <- peek:::recovery_code_digest("occupancy", root)
  expect_identical(peek:::recovery_code_digest("occupancy", copy[1]), here)
  # the session's number format does not move it
  old <- options(scipen = 999, digits = 3, width = 40)
  shifted <- peek:::recovery_code_digest("occupancy", root)
  options(old)
  expect_identical(shifted, here)
  # a comment and a blank line do not move it
  target <- file.path(copy[1], "R", "pk_diag_boundary.R")
  writeLines(c("# a comment", "", readLines(target)), target)
  expect_identical(peek:::recovery_code_digest("occupancy", copy[1]), here)
  # a change to the code does, in any listed file, the logged-run script included
  for (f in c("R/pk_diag_boundary.R", "R/recovery-occupancy.R", "data-raw/recovery_run.R")) {
    target <- file.path(copy[2], f)
    original <- readLines(target)
    writeLines(c(original, "extra_object <- 0.01"), target)
    expect_false(identical(peek:::recovery_code_digest("occupancy", copy[2]), here), info = f)
    writeLines(original, target)
  }
  expect_identical(peek:::recovery_code_digest("occupancy", copy[2]), here)
  # a copy of the logged-run script that differs is digested as itself
  cut_down <- tempfile(fileext = ".R")
  script <- readLines(file.path(root, "data-raw", "recovery_run.R"))
  expect_true(any(grepl("gof_datasets <- 200L", script, fixed = TRUE)))
  writeLines(sub("gof_datasets <- 200L", "gof_datasets <- 20L", script, fixed = TRUE), cut_down)
  expect_false(identical(peek:::recovery_code_digest("occupancy", root, script = cut_down), here))
  same <- tempfile(fileext = ".R")
  file.copy(file.path(root, "data-raw", "recovery_run.R"), same)
  expect_identical(peek:::recovery_code_digest("occupancy", root, script = same), here)
  expect_error(peek:::recovery_code_digest("occupancy", tempfile()), "No source file")
})

for (model in models) {
  test_that(paste("the", model, "bundle was built from the designs, the fit and the checks as they are now"), {
    skip_on_cran()
    if (model == "occupancy") skip_if_not_installed("unmarked")
    if (model == "richness") skip_if_not_installed("iNEXT", minimum_version = peek:::richness_inext)
    path <- system.file("vignette-data", paste0("recovery_", model, ".rds"), package = "peek")
    expect_true(nzchar(path))
    bundle <- readRDS(path)
    designs <- peek:::recovery_designs(model)
    expect_identical(bundle$descriptions, vapply(designs, function(d) d$description, character(1)))
    expect_identical(bundle$bar, peek:::recovery_bar)
    expect_identical(bundle$bar_count, peek:::recovery_bar_count)
    expect_identical(bundle$rule, get(paste0("recovery_rule_", model), asNamespace("peek")))
    # a model named as having no goodness-of-fit check has no scenarios and no table; every
    # other model is held to both, so a table that went missing is not one that was never due
    no_gof <- model %in% peek:::recovery_no_gof
    expect_identical(is.null(bundle$gof), no_gof)
    expect_identical(is.null(bundle$gof_scenarios), no_gof)
    # the goodness-of-fit scenarios the bundle's table was measured on are the package's, whole,
    # with a row for each of the model's statistics (#109: removal has two)
    scenarios <- if (!no_gof) get(paste0("recovery_gof_", model), asNamespace("peek"))()
    checks <- peek:::gof_checks(structure(list(), class = c(paste0("pk_", model), "pk_fit")))
    expect_identical(bundle$gof_scenarios, scenarios)
    if (!no_gof) {
      expect_identical(bundle$gof$scenario, rep(names(scenarios), each = length(checks)))
      expect_identical(bundle$gof$check, rep(checks, length(scenarios)))
    }
    # each number of a scenario is a column of the table; one with several values in any
    # scenario is written as text in all of them
    for (field in if (no_gof) character() else names(scenarios[[1]])) {
      values <- lapply(scenarios, function(s) s[[field]])
      shown <- if (any(lengths(values) > 1)) {
        vapply(values, function(v) paste(format(v, trim = TRUE), collapse = ", "), "")
      } else {
        unlist(values)
      }
      expect_identical(bundle$gof[[field]], rep(unname(shown), each = length(checks)), info = field)
    }
    # a check ran on every survey of a scenario or on none: none where the survey stops at a
    # detection (peek#21), and none for removal's pooled statistic at two passes, where it is exact
    # (#109); a check that ran on none has no rate
    if (!no_gof) {
      none <- bundle$gof$stop
      if (model == "removal") none <- none | (bundle$gof$check == "gof" & bundle$gof$passes == 2)
      expect_identical(bundle$gof$ran, ifelse(none, 0L, bundle$gof$datasets))
      expect_identical(is.na(bundle$gof$rejected), none)
      expect_identical(is.na(bundle$gof$median_p), none)
    }
    now <- peek:::recovery_fingerprint(model)
    then <- bundle$fingerprint
    expect_named(then, c("summary", "flags", "states", "diagnostics", "statistic", "gof"))
    # Standard designs only: a hard design's fits sit at a boundary, where another platform flags a
    # different share with nothing changed, or have no optimum and stop elsewhere on another
    # machine (`split`, peek#35). A change of platform moves the last digits here; a
    # change to a standard design's fit, or to a check a standard fit meets, moves the first. A
    # change only a hard design or a flagged fit exercises is the digest's to catch, above.
    expect_equal(now$summary, then$summary, tolerance = 1e-4)
    expect_equal(now$flags, then$flags, tolerance = 1e-8)
    # the unseen state, on the same short runs: a change to the table a fit carries moves it. A
    # model that sums out no state (removal) has none, here or in the bundle.
    if (any(vapply(designs, function(d) is.function(d$states), logical(1)))) {
      expect_gt(nrow(then$states), 0)
    } else {
      expect_null(then$states)
    }
    expect_equal(now$states, then$states, tolerance = 1e-4)
    expect_equal(now$diagnostics, then$diagnostics, tolerance = 1e-4)
    if (no_gof) {
      expect_null(then$gof)
      expect_null(then$statistic)
      expect_null(now$gof)
      expect_null(now$statistic)
    } else {
      expect_equal(now$gof[c("check", "value", "limit", "pass")], then$gof[c("check", "value", "limit", "pass")],
                   tolerance = 1e-8)
      expect_identical(then$gof$check, checks)
      expect_false(anyNA(then$gof$value))
      # the statistic itself, since the p-value above is only its rank among 19 simulated surveys
      expect_true(is.numeric(then$statistic) && length(then$statistic) == length(checks))
      expect_true(all(is.finite(then$statistic)))
      expect_equal(now$statistic, then$statistic, tolerance = 1e-6)
    }
    expect_identical(bundle$facts, lapply(designs, function(d) d$facts))
  })
}

for (model in models) {
  test_that(paste("the", model, "bundle says where it came from, and every standard design in it meets the bar"), {
    path <- system.file("vignette-data", paste0("recovery_", model, ".rds"), package = "peek")
    skip_if(!nzchar(path), "no bundle installed")
    bundle <- readRDS(path)
    expect_match(bundle$built$commit, "^[0-9a-f]{40}$")
    expect_match(bundle$built$date, "^[0-9]{4}-[0-9]{2}-[0-9]{2}T")
    expect_gte(bundle$built$reps, 2000)
    # and the machine it was made on, by the fields a run records (peek#35): a hard design's third
    # decimals are that machine's
    expect_named(bundle$built$machine, names(peek:::recovery_machine()))
    expect_false(anyNA(bundle$built$machine[c("platform", "os")]))
    s <- bundle$summary
    expect_gt(sum(s$kind == "standard"), 0)
    expect_true(all(s$meets_bar[s$kind == "standard"]))
    expect_identical(s$meets_bar, peek:::recovery_meets_bar(s))
    expect_false(any(peek:::recovery_refused(s)))
    # and the unseen state of every design is in it, each standard design's meeting its rule, for
    # a model that has one
    st <- bundle$states
    if (!any(vapply(peek:::recovery_designs(model), function(d) is.function(d$states), logical(1)))) {
      expect_null(st)
      return(invisible())
    }
    expect_identical(unique(st$design), unique(s$design))
    expect_identical(st$kind, s$kind[match(st$design, s$design)])
    expect_true(all(st$meets_rule[st$kind == "standard"]))
    expect_identical(st$meets_rule, peek:::recovery_states_meet(st))
    expect_false(all(st$meets_rule))
  })
}

# The article's table of what more samples at a site buy, and the grid the rule's floor on site
# detection was chosen on (peek#49), are bundled by data-raw/multiscale_samples.R. The first
# test holds the bundle to the code, by the digest, where the tests run from a source tree;
# under R CMD check nothing compares it with the code. The second holds what the bundle says of
# itself: that its rule and bar are the package's, and that each kind's place against the
# rule, its margin and its verdict are recomputed from the numbers beside them. The third
# holds the floor: the grid is the package's, the answer is the rule's on the grid's rows, and
# the package's floor is that answer. None holds the numbers themselves: a changed bias, flag
# share or quantile is the digest's to catch, by a run of the script.
test_that("the samples bundle was built from the multi-scale fit and its script as they are now", {
  root <- testthat::test_path("..", "..")
  skip_if_not(file.exists(file.path(root, "R", "recovery.R")), "not run from a source tree")
  path <- file.path(root, "inst", "vignette-data", "samples_multiscale.rds")
  expect_true(file.exists(path))
  bundle <- readRDS(path)
  skip_if_not(identical(bundle$built$r, R.version.string), "the bundle was built under another R")
  # the model's sources with the samples script in the logged-run script's place, as the script
  # digests itself: after a change to either, run data-raw/multiscale_samples.R again
  script <- file.path(root, "data-raw", "multiscale_samples.R")
  expect_identical(peek:::recovery_code_digest("multiscale", root, script = script), bundle$digest)
})

test_that("the samples bundle's rule and bar are the package's, and its margins and verdicts are of its numbers", {
  path <- system.file("vignette-data", "samples_multiscale.rds", package = "peek")
  skip_if(!nzchar(path), "no bundle installed")
  bundle <- readRDS(path)
  expect_match(bundle$built$commit, "^[0-9a-f]{40}$")
  expect_match(bundle$built$date, "^[0-9]{4}-[0-9]{2}-[0-9]{2}T")
  expect_named(bundle$built$machine, names(peek:::recovery_machine()))
  rule <- peek:::recovery_rule_multiscale
  bar <- peek:::recovery_bar
  expect_identical(bundle$rule, rule)
  expect_identical(bundle$bar, bar)
  k <- bundle$kinds
  f <- bundle$facts
  expect_gt(nrow(k), 0)
  expect_false(anyNA(k))
  expect_true(all(k$n == bundle$built$reps))
  expect_gte(bundle$built$reps, 10000)
  expect_true(all(k$errors == 0))
  expect_true(all(k$line %in% c("table", "grid", "context", "form", "range", "floor_high")))
  # the rule, read again from each kind's own sites, samples, theta, occupancy and p: "3/1" is
  # three samples at `several` sites and one at the rest, and a single number every site's
  shows <- 1 - (1 - k$p)^f$replicates
  one <- function(samples) 1 - (1 - k$theta * shows)^samples
  first <- as.numeric(sub("/.*$", "", k$samples))
  rest <- as.numeric(sub("^.*/", "", k$samples))
  expect_true(all(k$several == k$sites | grepl("/", k$samples)))
  detection <- (k$several * one(first) + (k$sites - k$several) * one(rest)) / k$sites
  expect_equal(k$site_detection, detection)
  at_least <- function(n) n >= rule[["samples"]]
  expect_equal(k$resampled, (k$several * at_least(first) + (k$sites - k$several) * at_least(rest)) / k$sites)
  in_rule <- peek:::recovery_in_rule_multiscale(
    data.frame(sites = k$sites, psi = k$psi, theta = k$theta, detected = detection, sample_detected = shows,
               resampled = k$resampled),
    rule = rule, high = bundle$rule_high
  )
  expect_identical(k$in_rule, in_rule)
  expect_identical(bundle$rule_high, peek:::recovery_rule_multiscale_high)
  # The verdicts are of the numbers beside them. The margin is the least distance of a number
  # the verdict reads from its line, in that number's Monte Carlo errors: the bias and the
  # coverage of the three estimates, and the bias, the calibration and the coverage of both
  # states. A coverage of an estimate is a share of fits, so its error is a share's; a state's
  # is kept beside it. A kind meets exactly where the margin is not negative: the bar reads
  # "at or inside its line", so a number on its line meets, with a margin of 0.
  expect_identical(k$meets, k$estimates_meet & k$states_meet)
  line <- bar[["bias"]]
  least <- bar[["coverage"]]
  share <- function(x) sqrt(x * (1 - x) / bundle$built$reps)
  distances <- cbind(
    psi_bias = (line - abs(k$bias)) / k$mcse,
    theta_bias = (line - abs(k$theta_bias)) / k$theta_mcse,
    p_bias = (line - abs(k$p_bias)) / k$p_mcse,
    psi_coverage = (k$coverage - least) / share(k$coverage),
    theta_coverage = (k$theta_coverage - least) / share(k$theta_coverage),
    p_coverage = (k$p_coverage - least) / share(k$p_coverage),
    site_bias = (line - abs(k$site_bias)) / k$site_mcse,
    site_calibration = (line - abs(k$site_calibration)) / k$site_calibration_mcse,
    site_coverage = (k$site_coverage - least) / k$site_coverage_mcse,
    sample_bias = (line - abs(k$sample_bias)) / k$sample_mcse,
    sample_calibration = (line - abs(k$sample_calibration)) / k$sample_calibration_mcse,
    sample_coverage = (k$sample_coverage - least) / k$sample_coverage_mcse
  )
  expect_equal(k$margin, apply(distances, 1, min))
  expect_identical(k$nearest, colnames(distances)[apply(distances, 1, which.min)])
  expect_identical(k$meets, k$margin >= 0)
  expect_equal(k$mean - k$psi, k$bias)
  expect_equal(k$site_mean - k$site_truth, k$site_bias)
  # every kind is at the shared occupancy and p but where its line says otherwise
  expect_true(all(k$psi[!k$line %in% c("range", "floor_high")] == f$psi))
  expect_true(all(k$psi[k$line == "floor_high"] %in% peek:::recovery_psi_floor_multiscale$psi))
  expect_true(all(k$p[k$line != "form"] == f$p))
})

test_that("the floor in the samples bundle is the rule's answer on its grid, and the package's floor is that answer", {
  path <- system.file("vignette-data", "samples_multiscale.rds", package = "peek")
  skip_if(!nzchar(path), "no bundle installed")
  bundle <- readRDS(path)
  facts <- peek:::recovery_floor_multiscale
  expect_identical(bundle$floor$facts, facts)
  k <- bundle$kinds
  f <- bundle$facts
  shows <- 1 - (1 - f$p)^f$replicates
  cells <- expand.grid(sites = sort(facts$sites), detection = sort(facts$detection))
  # each line is the whole grid, in its order: a kind for every site detection at every number
  # of sites, with that line's samples at every site and the theta that gives the detection
  read <- function(line, samples) {
    on <- k[k$line == line, ]
    expect_identical(on$sites, as.integer(cells$sites))
    expect_identical(on$samples, rep(as.character(samples), nrow(cells)))
    expect_identical(on$several, on$sites)
    expect_equal(1 - (1 - on$theta * shows)^samples, cells$detection, tolerance = 1e-12)
    expect_equal(on$site_detection, cells$detection, tolerance = 1e-12)
    cbind(cells[c("detection", "sites")], on[c("meets", "margin")])
  }
  # the answer is the rule's, on those rows; and the same rule's on the context line
  expect_identical(bundle$floor$choice, peek:::recovery_floor_choose(read("grid", facts$samples)))
  expect_identical(bundle$floor$context, peek:::recovery_floor_choose(read("context", facts$context)))
  # and the package's floor is the answer
  expect_identical(peek:::recovery_rule_multiscale[["detected"]], bundle$floor$choice$floor)
})

test_that("the form and the range in the samples bundle are their rules' answers, and the package's rule is them", {
  path <- system.file("vignette-data", "samples_multiscale.rds", package = "peek")
  skip_if(!nzchar(path), "no bundle installed")
  bundle <- readRDS(path)
  k <- bundle$kinds
  f <- bundle$facts
  rule <- peek:::recovery_rule_multiscale
  # the form: a kind for each cell the wording admits, in its order, at its detection
  form <- peek:::recovery_form_multiscale
  expect_identical(bundle$form$facts, form)
  cells <- peek:::recovery_form_cells(form, replicates = f$replicates)
  on <- k[k$line == "form", ]
  expect_identical(nrow(on), nrow(cells))
  expect_identical(on$sites, as.integer(cells$sites))
  expect_identical(on$samples, paste0(form$samples, "/", cells$rest))
  expect_equal(on$several, cells$several)
  expect_equal(on$theta, cells$theta, tolerance = 1e-12)
  expect_equal(on$p, cells$p)
  expect_equal(on$site_detection, cells$detection, tolerance = 1e-9)
  expect_identical(
    bundle$form$choice,
    peek:::recovery_form_choose(cbind(cells[c("rest", "detection", "sites")], on[c("meets", "margin")]), form)
  )
  # the range: its own kinds and the floor line's at its detection, every occupancy, number of
  # samples and number of sites once
  range <- peek:::recovery_psi_range_multiscale
  expect_identical(bundle$range$facts, range)
  on <- rbind(k[k$line == "range", ], k[k$line == "grid" & abs(k$site_detection - range$detection) < 1e-9, ])
  expect_equal(on$site_detection, rep(range$detection, nrow(on)), tolerance = 1e-9)
  expect_identical(nrow(on), length(range$psi) * length(range$samples) * length(range$sites))
  expect_identical(
    bundle$range$choice,
    peek:::recovery_psi_range_choose(
      data.frame(psi = on$psi, samples = as.numeric(on$samples), sites = on$sites, meets = on$meets, margin = on$margin)
    )
  )
  # each was read at the floor the package has
  expect_identical(min(form$detection), bundle$floor$choice$floor)
  expect_identical(range$detection, bundle$floor$choice$floor)
  # and the package's rule is their answers: the share of sites that must have the form's
  # samples, which is the floor's line, and the range of occupancy
  expect_identical(rule[["samples"]], form$samples)
  expect_identical(rule[["resampled"]], bundle$form$choice$share)
  expect_identical(rule[["psi_low"]], bundle$range$choice$psi_low)
  expect_identical(rule[["psi_high"]], bundle$range$choice$psi_high)
  # the floor above 0.5 (#102): its new kinds at each detection above the floor, and the range's
  # at the floor, every cell once; its answer is the rule's on them, and the package holds it
  high <- peek:::recovery_psi_floor_multiscale
  expect_identical(bundle$high$facts, high)
  cells <- peek:::recovery_psi_floor_cells(high, replicates = f$replicates, p = f$p)
  on <- rbind(k[k$line == "floor_high", ], k[k$line == "range" & k$psi %in% high$psi, ])
  expect_identical(nrow(on), nrow(cells))
  at <- match(paste(cells$psi, cells$detection, cells$samples, cells$sites),
              paste(on$psi, round(on$site_detection, 9), on$samples, on$sites))
  expect_false(anyNA(at))
  expect_equal(on$theta[at], cells$theta, tolerance = 1e-12)
  expect_identical(
    bundle$high$choice,
    peek:::recovery_psi_floor_choose(
      cbind(cells[c("psi", "detection", "samples", "sites")], on[at, c("meets", "margin")])
    )
  )
  expect_identical(peek:::recovery_rule_multiscale_high, bundle$high$choice$floors)
})

# What sites that share water do to a multi-scale fit is bundled by
# data-raw/multiscale_shared.R (peek#50). Held as the samples bundle is: to the code by the
# digest, from a source tree; and, anywhere, to itself: its kinds are its facts', its rule and
# bar the package's, and each kind's margin and verdict are recomputed from the numbers beside
# them. It does not hold those numbers: a changed coverage is the digest's to catch, by a run
# of the script.
test_that("the shared-water bundle was built from the multi-scale fit and its script as they are now", {
  root <- testthat::test_path("..", "..")
  skip_if_not(file.exists(file.path(root, "R", "recovery.R")), "not run from a source tree")
  path <- file.path(root, "inst", "vignette-data", "shared_multiscale.rds")
  expect_true(file.exists(path))
  skip_if_not(file.exists(path), "no bundle in the source tree")
  bundle <- readRDS(path)
  skip_if_not(identical(bundle$built$r, R.version.string), "the bundle was built under another R")
  script <- file.path(root, "data-raw", "multiscale_shared.R")
  expect_identical(peek:::recovery_code_digest("multiscale", root, script = script), bundle$digest)
})

test_that("the shared-water bundle's kinds are its facts', and its margins and verdicts are of its numbers", {
  path <- system.file("vignette-data", "shared_multiscale.rds", package = "peek")
  skip_if(!nzchar(path), "no bundle installed")
  bundle <- readRDS(path)
  expect_match(bundle$built$commit, "^[0-9a-f]{40}$")
  expect_match(bundle$built$date, "^[0-9]{4}-[0-9]{2}-[0-9]{2}T")
  expect_named(bundle$built$machine, names(peek:::recovery_machine()))
  rule <- peek:::recovery_rule_multiscale
  bar <- peek:::recovery_bar
  expect_identical(bundle$rule, rule)
  expect_identical(bundle$bar, bar)
  k <- bundle$kinds
  f <- bundle$facts
  expect_named(f, c("pairs", "replicates", "psi", "p", "correlations", "carries", "designs"))
  d <- f$designs
  expect_named(d, c("design", "samples", "theta"))
  # for each design, in its order, a kind for each correlation with no carried DNA, then one
  # for each share carried with independent states; the first is the control, with neither
  each <- length(f$correlations) + length(f$carries)
  expect_identical(k$design, rep(d$design, each = each))
  expect_identical(k$samples, rep(d$samples, each = each))
  expect_identical(k$theta, rep(d$theta, each = each))
  expect_identical(k$correlation, rep(c(f$correlations, rep(0, length(f$carries))), nrow(d)))
  expect_identical(k$carry, rep(c(rep(0, length(f$correlations)), f$carries), nrow(d)))
  expect_identical(f$correlations[1], 0)
  expect_true(all(f$carries > 0))
  expect_false(anyNA(k))
  expect_true(all(k$n == bundle$built$reps))
  expect_gte(bundle$built$reps, 10000)
  expect_true(all(k$errors == 0))
  # the survey each design's kinds vary is inside the rule for a standard design
  shows <- 1 - (1 - f$p)^f$replicates
  expect_identical(
    peek:::recovery_in_rule_multiscale(
      data.frame(sites = 2 * f$pairs, psi = f$psi, theta = d$theta, detected = 1 - (1 - d$theta * shows)^d$samples,
                 sample_detected = shows, resampled = as.numeric(d$samples >= rule[["samples"]])),
      rule = rule
    ),
    rep(TRUE, nrow(d))
  )
  # each estimate's bias is its mean less the value the surveys were drawn from
  expect_equal(k$psi_mean - f$psi, k$psi_bias)
  expect_equal(k$theta_mean - k$theta, k$theta_bias)
  expect_equal(k$p_mean - f$p, k$p_bias)
  expect_equal(k$site_mean - k$site_truth, k$site_bias)
  # the margin is the least distance of a number the verdict reads from its line, in that
  # number's Monte Carlo errors, coverage included, and a kind meets exactly where it is not
  # negative
  line <- bar[["bias"]]
  least <- bar[["coverage"]]
  share <- function(x) sqrt(x * (1 - x) / bundle$built$reps)
  distances <- cbind(
    psi_bias = (line - abs(k$psi_bias)) / k$psi_mcse,
    theta_bias = (line - abs(k$theta_bias)) / k$theta_mcse,
    p_bias = (line - abs(k$p_bias)) / k$p_mcse,
    psi_coverage = (k$psi_coverage - least) / share(k$psi_coverage),
    theta_coverage = (k$theta_coverage - least) / share(k$theta_coverage),
    p_coverage = (k$p_coverage - least) / share(k$p_coverage),
    site_bias = (line - abs(k$site_bias)) / k$site_mcse,
    site_calibration = (line - abs(k$site_calibration)) / k$site_calibration_mcse,
    site_coverage = (k$site_coverage - least) / k$site_coverage_mcse,
    sample_bias = (line - abs(k$sample_bias)) / k$sample_mcse,
    sample_calibration = (line - abs(k$sample_calibration)) / k$sample_calibration_mcse,
    sample_coverage = (k$sample_coverage - least) / k$sample_coverage_mcse
  )
  expect_equal(k$margin, apply(distances, 1, min))
  expect_identical(k$nearest, colnames(distances)[apply(distances, 1, which.min)])
  expect_identical(k$meets, k$estimates_meet & k$states_meet)
  expect_identical(k$meets, k$margin >= 0)
  # each design's control meets what a standard design is held to: the draw its kinds share is sound
  control <- k$correlation == 0 & k$carry == 0
  expect_identical(k$design[control], d$design)
  expect_true(all(k$meets[control]))
  # a site with a positive that did not hold the species needs carried DNA
  expect_identical(k$false_presence[k$carry == 0], rep(0, length(f$correlations) * nrow(d)))
  expect_true(all(k$false_presence[k$carry > 0] > 0))
  # And each kind's surveys were drawn with the dependence it names, which the control cannot
  # see: the correlation between the two states of a pair over every pair drawn, and the
  # share of samples that held DNA at each of the six classes of site the draw tells apart,
  # an upper site with the species and without, and a lower site by its own state and the
  # upper's. Worked out again here from the facts.
  expect_equal(unique(k$drawn_pairs), bundle$built$reps * f$pairs)
  expect_lt(max(abs(k$pair_correlation - k$correlation)), 0.01)
  named <- cbind(
    upper_with = k$theta, upper_without = 0, lower_own = k$theta, lower_carried = k$carry * k$theta,
    lower_both = 1 - (1 - k$theta) * (1 - k$carry * k$theta), lower_neither = 0
  )
  classes <- colnames(named)
  drawn <- as.matrix(k[paste0("held_", classes)])
  samples <- as.matrix(k[paste0("drawn_", classes)])
  dimnames(drawn) <- dimnames(samples) <- list(NULL, classes)
  # every site's samples are in one class
  expect_equal(unname(rowSums(samples)), bundle$built$reps * 2 * f$pairs * k$samples)
  # a class with no site (a lower site apart from its upper, where the two always agree) has no share
  expect_identical(
    unname(samples[k$correlation == 1, c("lower_own", "lower_carried"), drop = FALSE]), matrix(0, nrow(d), 2)
  )
  expect_lt(max(abs(drawn - named)[samples > 0]), 0.01)
  expect_identical(unname(drawn[, c("upper_without", "lower_neither"), drop = FALSE]), matrix(0, nrow(k), 2))
  expect_equal(k$carried, k$held_lower_carried / k$theta)
  expect_lt(max(abs(k$carried - k$carry)), 0.01)
})

# The smoothing of the overlap estimator, and the detections floor of its rule, were chosen by
# data-raw/overlap_smoothing.R (peek#13). The first test holds its bundle to the code, by the
# digest, where the tests run from a source tree. The second holds what the bundle says of
# itself, everywhere: its facts and bar are the package's, its table of the worst pair and its
# choice are recomputed from the rows beside them, and the package's smoothing and floor are
# that choice. It does not hold the rows: a changed mean is the digest's to catch, by a run of
# the script.
test_that("the smoothing bundle was built from the overlap estimator and its script as they are now", {
  root <- testthat::test_path("..", "..")
  skip_if_not(file.exists(file.path(root, "R", "recovery.R")), "not run from a source tree")
  path <- file.path(root, "inst", "vignette-data", "smoothing_overlap.rds")
  expect_true(file.exists(path))
  bundle <- readRDS(path)
  skip_if_not(identical(bundle$built$r, R.version.string), "the bundle was built under another R")
  script <- file.path(root, "data-raw", "overlap_smoothing.R")
  expect_identical(peek:::recovery_code_digest("overlap", root, script = script), bundle$digest)
})

test_that("the smoothing bundle's choice is of its own rows, and the package's smoothing and floor are that choice", {
  path <- system.file("vignette-data", "smoothing_overlap.rds", package = "peek")
  skip_if(!nzchar(path), "no bundle installed")
  bundle <- readRDS(path)
  expect_match(bundle$built$commit, "^[0-9a-f]{40}$")
  expect_match(bundle$built$date, "^[0-9]{4}-[0-9]{2}-[0-9]{2}T")
  expect_named(bundle$built$machine, names(peek:::recovery_machine()))
  facts <- peek:::recovery_smoothing_overlap
  expect_identical(bundle$facts, facts)
  expect_identical(bundle$bar, peek:::recovery_bar)
  expect_identical(bundle$built$reps, facts$reps)
  expect_identical(bundle$built$seed, facts$seed)
  # a row for every pair, size and c, with its truth from the patterns and its place in the range
  rows <- bundle$pairs
  expect_identical(nrow(rows), 45L * length(facts$sizes) * length(facts$smooth))
  expect_false(anyNA(rows))
  expect_identical(nrow(unique(rows[c("a", "b", "size", "smooth")])), nrow(rows))
  pairs <- unique(rows[c("a", "b", "truth", "in_range")])
  expect_identical(nrow(pairs), 45L)
  expect_setequal(c(pairs$a, pairs$b), names(facts$patterns))
  truth <- vapply(seq_len(nrow(pairs)), function(i) {
    attr(pk_sim_overlap(2, 2, facts$patterns[[pairs$a[i]]], facts$patterns[[pairs$b[i]]]), "truth")$overlap
  }, numeric(1))
  expect_equal(pairs$truth, truth)
  expect_identical(pairs$in_range, truth >= facts$range[1] & truth <= facts$range[2])
  expect_equal(rows$bias, rows$mean - rows$truth)
  expect_true(all(rows$mcse > 0))
  # the worst pair in range for each size and c, read again from the rows
  worst <- bundle$worst
  expect_identical(nrow(worst), length(facts$sizes) * length(facts$smooth))
  for (j in seq_len(nrow(worst))) {
    x <- rows[rows$size == worst$size[j] & rows$smooth == worst$smooth[j] & rows$in_range, ]
    top <- x[which.max(abs(x$bias)), ]
    expect_identical(worst$worst[j], abs(top$bias))
    expect_identical(worst$mcse[j], top$mcse)
    expect_identical(worst$pair[j], paste(top$a, "x", top$b))
  }
  expect_identical(worst$inside, worst$worst + 2 * worst$mcse <= bundle$bar[["bias"]])
  # the choice is the rule's, on that table; and the package uses it
  expect_identical(bundle$choice, peek:::recovery_smoothing_choose(worst))
  expect_false(is.null(bundle$choice))
  expect_identical(peek:::overlap_smooth[["delta4"]], bundle$choice$smooth)
  expect_identical(peek:::recovery_rule_overlap[["detections"]], bundle$choice$floor)
  # the paper's own value, c = 1, is outside the bar at every size: why the smoothing was set
  expect_false(any(worst$inside[worst$smooth == 1]))
})

# The range of sizes a standard design of richness is held to was chosen by
# data-raw/richness_range.R (peek#14). Held as the smoothing bundle is: to the code by the
# digest, from a source tree; and, anywhere, to itself and to the package: its facts and bar
# are the package's, each cell's place against the bar and the choice are recomputed from its
# rows, and the package's rule is that choice. It does not hold the rows: a changed mean is the
# digest's to catch, by a run of the script.
test_that("the range bundle was built from the richness estimate and its script as they are now", {
  root <- testthat::test_path("..", "..")
  skip_if_not(file.exists(file.path(root, "R", "recovery.R")), "not run from a source tree")
  path <- file.path(root, "inst", "vignette-data", "range_richness.rds")
  expect_true(file.exists(path))
  bundle <- readRDS(path)
  skip_if_not(identical(bundle$built$r, R.version.string), "the bundle was built under another R")
  script <- file.path(root, "data-raw", "richness_range.R")
  expect_identical(peek:::recovery_code_digest("richness", root, script = script), bundle$digest)
})

test_that("the range bundle's choice is of its own rows, and the package's rule is that choice", {
  path <- system.file("vignette-data", "range_richness.rds", package = "peek")
  skip_if(!nzchar(path), "no bundle installed")
  bundle <- readRDS(path)
  expect_match(bundle$built$commit, "^[0-9a-f]{40}$")
  expect_match(bundle$built$date, "^[0-9]{4}-[0-9]{2}-[0-9]{2}T")
  expect_named(bundle$built$machine, names(peek:::recovery_machine()))
  expect_match(bundle$built$inext, "^[0-9]+[.][0-9]+")
  facts <- peek:::recovery_range_richness
  expect_identical(bundle$facts, facts)
  expect_identical(bundle$bar, peek:::recovery_bar)
  expect_identical(bundle$bar_count, peek:::recovery_bar_count)
  expect_identical(bundle$built$reps, facts$reps)
  expect_identical(bundle$built$seed, facts$seed)
  # a row for every spread and size, in the run's order, with nothing missing
  rows <- bundle$cells
  expect_identical(rows$spread, rep(names(facts$spreads), each = length(facts$sizes)))
  expect_identical(rows$size, rep(facts$sizes, length(facts$spreads)))
  expect_false(anyNA(rows))
  # the truth is the spread's species, and what a survey is expected to hold is its facts'
  expect_identical(rows$species, unname(lengths(facts$spreads))[match(rows$spread, names(facts$spreads))])
  for (j in seq_len(nrow(rows))) {
    e <- peek:::richness_expected(facts$spreads[[rows$spread[j]]], n_site = rows$size[j])
    expect_equal(rows$expected_observed[j], e$observed, tolerance = 1e-12)
    expect_equal(rows$expected_coverage[j], e$coverage, tolerance = 1e-12)
  }
  # the three quantities the rule reads, from the columns beside them
  expect_equal(rows$bias, rows$mean - rows$species)
  expect_equal(rows$off, abs(rows$bias) / rows$species)
  expect_equal(rows$cover_mcse, sqrt(rows$cover * (1 - rows$cover) / facts$reps))
  expect_equal(rows$gap, abs(rows$coverage_mean - rows$coverage_own))
  expect_true(all(rows$off_mcse >= 0 & rows$gap_mcse >= 0))
  # the surveys' mean observed count is what the facts expect, within its error
  expect_lt(max(abs(rows$observed - rows$expected_observed)), 0.2)
  # each cell's place against the bar, and the choice, are the rule's on those rows
  expect_identical(rows$inside, peek:::recovery_range_inside(rows))
  expect_identical(bundle$choice, peek:::recovery_range_choose(rows))
  expect_false(is.null(bundle$choice))
  # and the package's rule is that choice
  rule <- peek:::recovery_rule_richness
  expect_identical(rule[["units_low"]], bundle$choice$floor)
  expect_identical(rule[["units_high"]], bundle$choice$ceiling)
  # iNEXT's own interval for richness, measured beside the fit's on the same surveys: it never
  # holds the truth more often, and from the floor up it is under the bar at one size or more,
  # which is why the fit's starts lower. What the help page says of the camera spread: iNEXT's
  # holds the truth in 61 to 91% of surveys by size, and the fit's in 86 to 97%.
  expect_true(all(rows$cover_inext <= rows$cover))
  at_range <- rows[rows$spread == facts$chooses & rows$size >= bundle$choice$floor, ]
  expect_lt(min(at_range$cover_inext), bundle$bar[["coverage"]])
  cam <- rows[rows$spread == facts$chooses, ]
  expect_identical(round(100 * range(cam$cover_inext)), c(61, 91))
  expect_identical(c(floor(100 * min(cam$cover)), round(100 * max(cam$cover))), c(86, 97))
  # and not less often the more units: it rises again at the largest size
  expect_gt(cam$cover_inext[cam$size == 2000], cam$cover_inext[cam$size == 1000])
  # and iNEXT's interval for coverage, on the smaller run: a row for each size, each share with
  # its error; it holds a survey's own coverage less often than the bar asks at every size
  theirs <- bundle$theirs
  expect_identical(theirs$size, facts$theirs$sizes)
  expect_identical(theirs$spread, rep(facts$chooses, nrow(theirs)))
  expect_identical(unique(theirs$reps), facts$theirs$reps)
  expect_identical(unique(theirs$resamples), facts$theirs$resamples)
  expect_false(anyNA(theirs))
  expect_equal(theirs$holds_own_mcse, sqrt(theirs$holds_own * (1 - theirs$holds_own) / theirs$reps))
  expect_true(all(theirs$holds_own + 2 * theirs$holds_own_mcse < bundle$bar[["coverage"]]))
  # "about three times in four", as the help page has it: each size within a tenth of that
  expect_true(all(abs(theirs$holds_own - 0.75) < 0.1))
  # the spread that chooses is outside at the first sizes the issue named: why a range was set
  expect_false(rows$inside[rows$spread == facts$chooses & rows$size == 60])
  # and the size below the floor is outside, or the floor would be lower
  below <- rows[rows$spread == facts$chooses & rows$size < bundle$choice$floor, ]
  expect_false(below$inside[which.max(below$size)])
})

# What repeat visits to a site give with a visit as the unit and with a site as the unit is
# bundled by data-raw/richness_units.R (peek#59). Held as the range bundle is: to the code by the
# digest, from a source tree; and, anywhere, to the designs' own facts, to itself, to the recovery
# run's bundle, and to what the article says of it.
test_that("the units bundle was built from the richness estimate and its script as they are now", {
  root <- testthat::test_path("..", "..")
  skip_if_not(file.exists(file.path(root, "R", "recovery.R")), "not run from a source tree")
  path <- file.path(root, "inst", "vignette-data", "units_richness.rds")
  expect_true(file.exists(path))
  bundle <- readRDS(path)
  skip_if_not(identical(bundle$built$r, R.version.string), "the bundle was built under another R")
  script <- file.path(root, "data-raw", "richness_units.R")
  expect_identical(peek:::recovery_code_digest("richness", root, script = script), bundle$digest)
})

test_that("the units bundle is of the two designs that visit sites again, and says what the article says", {
  path <- system.file("vignette-data", "units_richness.rds", package = "peek")
  skip_if(!nzchar(path), "no bundle installed")
  bundle <- readRDS(path)
  expect_match(bundle$built$commit, "^[0-9a-f]{40}$")
  expect_match(bundle$built$date, "^[0-9]{4}-[0-9]{2}-[0-9]{2}T")
  expect_named(bundle$built$machine, names(peek:::recovery_machine()))
  expect_match(bundle$built$inext, "^[0-9]+[.][0-9]+")
  # every design of the recovery run that visits a site more than once, with its facts
  again <- Filter(function(f) f$visits > 1, lapply(peek:::recovery_designs_richness(), function(d) d$facts))
  expect_identical(bundle$facts$designs, again)
  reps <- bundle$facts$reps
  expect_identical(c(bundle$built$reps, bundle$built$seed), c(reps, bundle$facts$seed))
  expect_gte(reps, 2000)
  k <- bundle$cells
  expect_false(anyNA(k))
  expect_identical(k$design, rep(names(again), each = 2))
  expect_identical(k$form, rep(c("visit", "site"), length(again)))
  each <- function(what) vapply(k$design, function(d) again[[d]][[what]], numeric(1), USE.NAMES = FALSE)
  expect_identical(k$sites, each("sites"))
  expect_identical(k$visits, each("visits"))
  expect_identical(k$units, ifelse(k$form == "visit", k$sites * k$visits, k$sites))
  spread <- vapply(k$design, function(d) again[[d]]$spread, "", USE.NAMES = FALSE)
  expect_identical(k$species, unname(lengths(peek:::recovery_spread_richness)[spread]))
  # the derived columns are of the numbers beside them
  expect_equal(k$bias, k$mean - k$species)
  expect_equal(k$mcse, k$sd / sqrt(reps))
  expect_equal(k$rmse^2, k$bias^2 + k$sd^2 * (reps - 1) / reps)
  expect_equal(k$cover_mcse, sqrt(k$cover * (1 - k$cover) / reps))
  expect_equal(k$gap, k$coverage_mean - k$coverage_own)
  visit <- k[k$form == "visit", ]
  site <- k[k$form == "site", ]
  expect_true(all(visit$closer + site$closer <= 1))
  # one survey observes the same species however its units are drawn up, and as many as expected
  expect_identical(visit$observed, site$observed)
  expected <- mapply(function(f) {
    peek:::richness_expected(peek:::recovery_spread_richness[[f$spread]], f$sites, f$visits)$observed
  }, again)
  expect_lt(max(abs(visit$observed - expected)), 0.2)
  # the recovery run counted each visit as a unit, on other surveys of the same designs
  s <- readRDS(system.file("vignette-data", "recovery_richness.rds", package = "peek"))$summary
  s <- s[s$parameter == "richness", ]
  s <- s[match(visit$design, s$design), ]
  expect_lt(max(abs(visit$mean - s$mean) / sqrt(visit$mcse^2 + s$mcse^2)), 4)

  # What the article says, each well inside what was measured. With few sites the pooled average
  # is much the closer, and its interval holds the truth more often
  few <- function(x) x[x$design == "repeat_few", ]
  many <- function(x) x[x$design == "repeat_visits", ]
  gain <- abs(few(visit)$bias) - abs(few(site)$bias)
  expect_gt(gain, 4 * sqrt(few(visit)$mcse^2 + few(site)$mcse^2))
  expect_gt(gain, 3)
  expect_gt(few(site)$cover, few(visit)$cover + 0.05)
  expect_gt(many(site)$cover, many(visit)$cover)
  # with many it is a little further above the truth: which side of the bar is not asserted
  expect_gt(many(site)$bias, many(visit)$bias)
  expect_gt(many(visit)$bias, 0)
  expect_lt(many(site)$bias, 3)
  # one pooled estimate varies more, is further off in a typical survey, and has a wider interval
  expect_true(all(site$sd > visit$sd & site$rmse > visit$rmse & site$width > visit$width))
  # more pooled fits are flagged with few sites, and no more with many
  expect_gt(few(site)$flagged, few(visit)$flagged + 0.05)
  expect_lte(many(site)$flagged, many(visit)$flagged)
})

# The interval a fit of the overlap reports was chosen by data-raw/overlap_interval.R (peek#13).
# Held as the smoothing bundle is: to the code by the digest, from a source tree; and, anywhere,
# to itself and to the package, whose interval is the bundle's choice.
test_that("the interval bundle was built from the overlap estimator and its script as they are now", {
  root <- testthat::test_path("..", "..")
  skip_if_not(file.exists(file.path(root, "R", "recovery.R")), "not run from a source tree")
  path <- file.path(root, "inst", "vignette-data", "interval_overlap.rds")
  expect_true(file.exists(path))
  bundle <- readRDS(path)
  skip_if_not(identical(bundle$built$r, R.version.string), "the bundle was built under another R")
  script <- file.path(root, "data-raw", "overlap_interval.R")
  expect_identical(peek:::recovery_code_digest("overlap", root, script = script), bundle$digest)
})

test_that("the interval bundle's choice is of its own table, and the package's interval is that choice", {
  path <- system.file("vignette-data", "interval_overlap.rds", package = "peek")
  skip_if(!nzchar(path), "no bundle installed")
  bundle <- readRDS(path)
  expect_match(bundle$built$commit, "^[0-9a-f]{40}$")
  expect_match(bundle$built$date, "^[0-9]{4}-[0-9]{2}-[0-9]{2}T")
  expect_named(bundle$built$machine, names(peek:::recovery_machine()))
  facts <- peek:::recovery_interval_overlap
  expect_identical(bundle$facts, facts)
  expect_identical(bundle$bar, peek:::recovery_bar)
  # a row for each standard design and each interval, at the designs' own resamples
  designs <- peek:::recovery_designs("overlap")
  standard <- names(designs)[vapply(designs, function(d) d$kind == "standard", logical(1))]
  kinds <- rownames(peek:::overlap_intervals(0.5, c(0.4, 0.5, 0.6), 0.95))
  t <- bundle$table
  expect_identical(t$design, rep(standard, each = 3))
  expect_identical(t$interval, rep(kinds, length(standard)))
  expect_identical(t$resamples, rep(vapply(designs[standard], function(d) d$facts$resamples, numeric(1)), each = 3),
                   ignore_attr = TRUE)
  expect_true(all(t$reps == facts$reps))
  expect_equal(t$mcse, sqrt(t$coverage * (1 - t$coverage) / t$reps))
  # the same three intervals are the same width whichever is read, but for the ends held at 0 or 1
  expect_true(all(t$width > 0))
  # one design again at the resamples a fit draws by default
  check <- bundle$check
  expect_identical(check$design, rep(facts$check$design, 3))
  expect_true(all(check$resamples == facts$check$resamples))
  expect_identical(as.integer(formals(pk_fit_overlap)$nboot), facts$check$resamples)
  # the choice is the rule's, on that table, and the package reports it
  expect_identical(bundle$choice, peek:::recovery_interval_choose(t))
  expect_false(is.null(bundle$choice))
  expect_identical(peek:::overlap_interval, bundle$choice$interval)
  # at 999 resamples the interval kept still covers the bar on that design
  expect_gte(check$coverage[check$interval == bundle$choice$interval], bundle$bar[["coverage"]])
})

# data-raw/removal_gof_choose.R (#109). The first test holds its bundle to the code, by the
# digest, where the tests run from a source tree. The second holds what the bundle says of itself,
# everywhere: its rule is the package's, its choice is the rule's on its own rows, and the
# package's site by site statistic is the candidate chosen, read on the survey the bundle keeps.
test_that("the removal goodness-of-fit bundle was built from the model and its script as they are now", {
  root <- testthat::test_path("..", "..")
  skip_if_not(file.exists(file.path(root, "R", "recovery.R")), "not run from a source tree")
  path <- file.path(root, "inst", "vignette-data", "gof_removal.rds")
  expect_true(file.exists(path))
  bundle <- readRDS(path)
  skip_if_not(identical(bundle$built$r, R.version.string), "the bundle was built under another R")
  script <- file.path(root, "data-raw", "removal_gof_choose.R")
  expect_identical(peek:::recovery_code_digest("removal", root, script = script), bundle$digest)
})

test_that("the removal goodness-of-fit bundle's choice is of its own rows, and the package's statistic is it", {
  path <- system.file("vignette-data", "gof_removal.rds", package = "peek")
  skip_if(!nzchar(path), "no bundle installed")
  bundle <- readRDS(path)
  expect_match(bundle$built$commit, "^[0-9a-f]{40}$")
  expect_match(bundle$built$date, "^[0-9]{4}-[0-9]{2}-[0-9]{2}T")
  expect_named(bundle$built$machine, names(peek:::recovery_machine()))
  expect_identical(bundle$built$surveys, 1000L)
  expect_identical(bundle$rule, peek:::recovery_gof_rule_removal)
  # a row for each statistic on each scenario, the pooled one not run at two passes
  scenarios <- peek:::recovery_gof_removal()
  rows <- bundle$rows
  statistics <- c("pooled", bundle$rule$candidates)
  expect_identical(rows$scenario, rep(names(scenarios), each = length(statistics)))
  expect_identical(rows$statistic, rep(statistics, length(scenarios)))
  two <- rows$scenario %in% names(scenarios)[vapply(scenarios, function(s) s$passes == 2, logical(1))]
  expect_identical(is.na(rows$rejected), two & rows$statistic == "pooled")
  expect_identical(unique(rows$ran), bundle$built$surveys)
  # the choice is the rule's on those rows
  read <- rows[rows$statistic != "pooled", ]
  again <- peek:::recovery_gof_choose_removal(
    data.frame(candidate = read$statistic, scenario = read$scenario, rejected = read$rejected), bundle$built$surveys
  )
  expect_identical(bundle$choice, again)
  expect_true(bundle$choice$qualified)
  # and the package's site by site statistic is the candidate chosen
  p <- bundle$probe
  expect_equal(peek:::removal_chisq_sites(p$y, p$pi), p$values[[bundle$choice$choice]])
  fit <- pk_fit_removal(p$y, nsim = 0)
  expect_equal(peek:::gof_statistic(fit, p$y, fit$fitted)[["gof_sites"]], p$values[[bundle$choice$choice]])
})
