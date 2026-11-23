# The harness on a design whose bias and coverage are known by construction, so a harness
# that miscounts is caught without any model in the way.
stub_fit <- function(pass = TRUE) {
  structure(
    list(diagnostics = data.frame(check = "stub", parameter = NA_character_, pass = pass)),
    class = "pk_fit"
  )
}
stub_design <- function(shift = 0, half_width = stats::qnorm(0.975), flag_every = 0, fail_every = 0,
                        no_interval_every = 0) {
  i <- 0
  list(
    kind = "standard", description = "a normal estimate with a known shift",
    simulate = function() {
      i <<- i + 1
      list(i = i, x = stats::rnorm(1))
    },
    fit = function(sim) {
      if (fail_every && sim$i %% fail_every == 0) stop("no fit")
      stub_fit(pass = !(flag_every && sim$i %% flag_every == 0))
    },
    targets = function(fit, sim) {
      est <- 0.5 + shift + sim$x
      no_interval <- no_interval_every && sim$i %% no_interval_every == 0
      data.frame(
        parameter = "mu", truth = 0.5, estimate = est,
        lower = if (no_interval) NA_real_ else est - half_width,
        upper = if (no_interval) NA_real_ else est + half_width
      )
    }
  )
}

test_that("an unbiased estimate with a true 95% interval is reported as that", {
  r <- peek:::recovery_run("stub", stub_design(), reps = 4000, seed = 1)
  s <- r$summary
  expect_named(s, c("parameter", "scale", "truth", "mean", "bias", "mcse", "coverage", "n", "bias_rest",
                    "coverage_rest", "n_rest"))
  expect_identical(s$parameter, "mu")
  expect_identical(s$scale, "probability")
  expect_identical(s$n, 4000L)
  expect_lt(abs(s$bias), 4 / sqrt(4000))
  # as a ratio: expect_equal() with a tolerance compares numbers this small by their absolute
  # difference, and an error 60 times too small would pass
  expect_lt(abs(s$mcse * sqrt(4000) - 1), 0.05)
  expect_lt(abs(s$coverage - 0.95), 4 * sqrt(0.95 * 0.05 / 4000))
  expect_identical(r$errors, 0L)
  expect_identical(r$reps, 4000L)
})

test_that("a shifted estimate shows its bias, and its sign", {
  up <- peek:::recovery_run("stub", stub_design(shift = 0.3), reps = 2000, seed = 2)$summary
  down <- peek:::recovery_run("stub", stub_design(shift = -0.3), reps = 2000, seed = 2)$summary
  # within four Monte Carlo standard errors of the shift put in
  expect_lt(abs(up$bias - 0.3), 4 / sqrt(2000))
  expect_lt(abs(down$bias + 0.3), 4 / sqrt(2000))
  expect_gt(up$bias, 0.2)
  expect_lt(down$bias, -0.2)
  expect_equal(up$mean - up$truth, up$bias)
})

test_that("an interval that is too narrow shows as low coverage", {
  s <- peek:::recovery_run("stub", stub_design(half_width = stats::qnorm(0.9)), reps = 4000, seed = 3)$summary
  expect_lt(abs(s$coverage - 0.8), 4 * sqrt(0.8 * 0.2 / 4000))
})

test_that("a fit with no interval counts as not covering", {
  s <- peek:::recovery_run("stub", stub_design(half_width = 100, no_interval_every = 4), reps = 400, seed = 4)$summary
  expect_identical(s$coverage, 0.75)
  expect_identical(s$n, 400L)
})

test_that("flagged fits stay in the totals, and are left out only of the columns that say so", {
  r <- peek:::recovery_run("stub", stub_design(half_width = 100, flag_every = 5), reps = 500, seed = 5)
  expect_identical(r$summary$n, 500L)
  expect_identical(r$summary$n_rest, 400L)
  expect_identical(r$flags$check, c("any", "stub"))
  expect_identical(r$flags$share, c(0.2, 0.2))
  expect_identical(r$flags$ran, c(500L, 500L))
})

# A design whose fits come back with several checks: `pass(i)` gives each check's pass on the
# i-th survey, NA where the check was not run.
stub_checks <- function(pass) {
  d <- stub_design(half_width = 100)
  d$fit <- function(sim) {
    p <- pass(sim$i)
    structure(
      list(diagnostics = data.frame(check = names(p), parameter = NA_character_, pass = unname(p))),
      class = "pk_fit"
    )
  }
  d
}

test_that("a check not run on any fit has no share, and says how many fits it ran on", {
  r <- peek:::recovery_run("stub", stub_checks(function(i) c(ran = i %% 4 != 0, skipped = NA)), reps = 200, seed = 9)
  expect_named(r$flags, c("check", "share", "ran"))
  expect_identical(r$flags$check, c("any", "ran", "skipped"))
  expect_identical(r$flags$share, c(0.25, 0.25, NA))
  expect_identical(r$flags$ran, c(200L, 200L, 0L))
})

test_that("a check run on some fits only counts those, and its share is over every fit returned", {
  # run on the even surveys only, and failed on every fourth
  r <- peek:::recovery_run("stub", stub_checks(function(i) c(half = if (i %% 2) NA else i %% 4 != 0)), reps = 200,
                           seed = 10)
  expect_identical(r$flags$check, c("any", "half"))
  expect_identical(r$flags$ran, c(100L, 100L))
  expect_identical(r$flags$share, c(0.25, 0.25))
})

test_that("the logged run is refused by a standard design that misses the bar or has a fit that raised an error", {
  ok <- data.frame(kind = "standard", parameter = "mu", bias = 0.01, coverage = 0.95, errors = 0L)
  expect_identical(peek:::recovery_refused(ok), FALSE)
  expect_identical(peek:::recovery_refused(transform(ok, errors = 1L)), TRUE)
  expect_identical(peek:::recovery_refused(transform(ok, bias = 0.05)), TRUE)
  expect_identical(peek:::recovery_refused(transform(ok, errors = NA_integer_)), TRUE)
  hard <- transform(ok, kind = "hard", bias = 0.5, errors = 3L)
  expect_identical(peek:::recovery_refused(hard), FALSE)
  expect_identical(peek:::recovery_refused(rbind(ok, hard, transform(ok, errors = 2L))), c(FALSE, FALSE, TRUE))
  expect_error(peek:::recovery_refused(ok[setdiff(names(ok), "errors")]), "errors")
})

test_that("a fit that raised an error is counted apart, and the rest are still summarised", {
  r <- peek:::recovery_run("stub", stub_design(fail_every = 10), reps = 300, seed = 6)
  expect_identical(r$errors, 30L)
  expect_identical(r$summary$n, 270L)
  expect_identical(r$flags$ran, c(270L, 270L))
})

test_that("the same seed gives the same run, and a different seed another", {
  a <- peek:::recovery_run("stub", stub_design(), reps = 50, seed = 7)$summary
  b <- peek:::recovery_run("stub", stub_design(), reps = 50, seed = 7)$summary
  c2 <- peek:::recovery_run("stub", stub_design(), reps = 50, seed = 8)$summary
  expect_identical(a, b)
  expect_false(identical(a$mean, c2$mean))
})

test_that("the bar is a comparison that can fail either way", {
  ok <- data.frame(parameter = "mu", bias = 0.019, coverage = 0.90)
  expect_identical(peek:::recovery_meets_bar(ok), TRUE)
  expect_identical(peek:::recovery_meets_bar(transform(ok, bias = 0.021)), FALSE)
  expect_identical(peek:::recovery_meets_bar(transform(ok, bias = -0.021)), FALSE)
  expect_identical(peek:::recovery_meets_bar(transform(ok, coverage = 0.899)), FALSE)
  expect_identical(peek:::recovery_meets_bar(transform(ok, bias = NA_real_)), FALSE)
  both <- rbind(ok, transform(ok, bias = 0.5))
  expect_identical(peek:::recovery_meets_bar(both), c(TRUE, FALSE))
})

test_that("a count is held to its bias as a share of its truth, and a probability beside it as before", {
  count <- data.frame(parameter = "N", scale = "count", truth = 40, bias = 1.9, coverage = 0.90)
  expect_identical(peek:::recovery_meets_bar(count), TRUE)
  expect_identical(peek:::recovery_meets_bar(transform(count, bias = 2.1)), FALSE)
  expect_identical(peek:::recovery_meets_bar(transform(count, bias = -2.1)), FALSE)
  expect_identical(peek:::recovery_meets_bar(transform(count, coverage = 0.899)), FALSE)
  # 1.9 fish is far past a probability's 0.02: only the count's own bar lets it through
  mixed <- rbind(count, data.frame(parameter = "p", scale = "probability", truth = 0.5, bias = 0.019, coverage = 0.9),
                 data.frame(parameter = "p2", scale = "probability", truth = 0.5, bias = 0.021, coverage = 0.9))
  expect_identical(peek:::recovery_meets_bar(mixed), c(TRUE, TRUE, FALSE))
  expect_identical(peek:::recovery_bar_count, 0.05)
})

test_that("an estimate reported with no interval is held to its bias alone", {
  # its interval is missing in every fit, so its coverage is 0: that is not what it is held to
  point <- data.frame(parameter = "coverage", scale = "point", truth = 0.97, bias = 0.019, coverage = 0)
  expect_identical(peek:::recovery_meets_bar(point), TRUE)
  expect_identical(peek:::recovery_meets_bar(transform(point, bias = 0.021)), FALSE)
  expect_identical(peek:::recovery_meets_bar(transform(point, bias = -0.021)), FALSE)
  expect_identical(peek:::recovery_meets_bar(transform(point, bias = NA_real_)), FALSE)
  # the same row as a probability is held to its interval too, and as a count to 5% of its truth
  expect_identical(peek:::recovery_meets_bar(transform(point, scale = "probability")), FALSE)
  expect_identical(peek:::recovery_meets_bar(transform(point, scale = "count", coverage = 0.9)), TRUE)
  expect_identical(peek:::recovery_meets_bar(transform(point, scale = "count", coverage = 0.9, bias = 0.06)), FALSE)
  # beside rows on the other scales, each is held to its own
  mixed <- rbind(
    point, transform(point, bias = 0.03),
    data.frame(parameter = "S", scale = "count", truth = 30, bias = 1.4, coverage = 0.9),
    data.frame(parameter = "p", scale = "probability", truth = 0.5, bias = 0.019, coverage = 0.899)
  )
  expect_identical(peek:::recovery_meets_bar(mixed), c(TRUE, FALSE, TRUE, FALSE))
  # a scale the bar does not know is not let through as a probability
  expect_error(peek:::recovery_meets_bar(transform(point, scale = "bound")), "bound", fixed = TRUE)
})

test_that("a run of a design whose estimate has no interval says so, and is not refused for it", {
  design <- list(
    kind = "standard", description = "a share reported with no interval",
    simulate = function() stats::rnorm(1, sd = 0.01),
    fit = function(sim) stub_fit(),
    targets = function(fit, sim) {
      data.frame(parameter = "coverage", truth = 0.9, estimate = 0.905 + sim, lower = NA_real_, upper = NA_real_,
                 scale = "point")
    }
  )
  r <- peek:::recovery_run("stub", design, reps = 400, seed = 3)
  s <- r$summary
  expect_identical(s$scale, "point")
  expect_identical(s$coverage, 0)
  expect_lt(abs(s$bias - 0.005), 0.002)
  expect_identical(peek:::recovery_meets_bar(s), TRUE)
  expect_identical(peek:::recovery_refused(cbind(kind = r$kind, s, errors = r$errors)), FALSE)
})

test_that("a count with a row for each site pools them, and takes its Monte Carlo error from each survey's mean", {
  sites <- 5
  design <- list(
    kind = "standard", description = "five sites that share one error a survey",
    simulate = function() list(shared = stats::rnorm(1), own = stats::rnorm(sites, sd = 0.1)),
    fit = function(sim) stub_fit(),
    targets = function(fit, sim) {
      est <- 40 + sim$shared + sim$own
      data.frame(parameter = "N", truth = 40, estimate = est, lower = est - 3, upper = est + 3, scale = "count")
    }
  )
  s <- peek:::recovery_run("stub", design, reps = 2000, seed = 2)$summary
  expect_identical(s$scale, "count")
  expect_identical(s$n, as.integer(2000 * sites))
  # the sites of a survey share its error, so the error of the mean is of 2,000 surveys, not 10,000 rows
  expect_lt(abs(s$mcse * sqrt(2000) / sqrt(1 + 0.01 / sites) - 1), 0.06)
})

test_that("a model's designs are found by its name, and an unknown name is refused", {
  d <- peek:::recovery_designs("occupancy")
  expect_gt(length(d), 0)
  for (x in d) {
    expect_true(x$kind %in% c("standard", "hard"))
    expect_true(is.function(x$simulate) && is.function(x$fit) && is.function(x$targets))
    expect_true(is.character(x$description) && nzchar(x$description))
  }
  expect_error(peek:::recovery_designs("nonesuch"), "nonesuch")
  expect_error(peek:::recovery_run("occupancy", "nonesuch", reps = 1), "nonesuch")
})

# The unseen state in the harness (peek#20). A design may say what each unit's state was and
# what the fit gave it; the run then holds the units with no detection, survey by survey. Here
# every survey has ten such sites, three of them occupied, with a true probability of 0.3 and
# an estimate of 0.3 + shift + the survey's error, and five detected sites that are known.
stub_states <- function(shift = 0, half_width = stats::qnorm(0.975), none_every = 0, no_interval_every = 0) {
  d <- stub_design(half_width = 100)
  d$states <- function(fit, sim) {
    undetected <- if (none_every && sim$i %% none_every == 0) 0L else 10L
    est <- 0.3 + shift + sim$x
    blank <- no_interval_every && sim$i %% no_interval_every == 0
    data.frame(
      state = "site", detected = rep(c(FALSE, TRUE), c(undetected, 5L)),
      truth = rep(c(0.3, 1), c(undetected, 5L)), estimate = rep(c(est, 1), c(undetected, 5L)),
      lower = rep(c(if (blank) NA_real_ else est - half_width, 1), c(undetected, 5L)),
      upper = rep(c(if (blank) NA_real_ else est + half_width, 1), c(undetected, 5L)),
      occupied = c(rep(c(TRUE, FALSE), c(3L, 7L))[seq_len(undetected)], rep(TRUE, 5L))
    )
  }
  d
}

test_that("a design with no states returns none, and its summary is as it was", {
  r <- peek:::recovery_run("stub", stub_design(), reps = 50, seed = 1)
  expect_null(r$states)
  with <- peek:::recovery_run("stub", stub_states(), reps = 50, seed = 1)
  plain <- peek:::recovery_run("stub", stub_design(half_width = 100), reps = 50, seed = 1)
  expect_identical(with$summary, plain$summary)
  expect_identical(with$flags, plain$flags)
})

test_that("an unbiased state with a true 95% interval is reported as that, over the units with no detection", {
  s <- peek:::recovery_run("stub", stub_states(), reps = 4000, seed = 11)$states
  expect_named(s, c("state", "truth", "mean", "bias", "mcse", "coverage", "calibration", "calibration_mcse", "blank",
                    "n"))
  # the survey's error is the only noise in either, so the two standard errors are one number
  expect_equal(s$calibration_mcse, s$mcse)
  expect_identical(s$blank, 0)
  expect_identical(s$state, "site")
  expect_identical(s$n, 4000L)
  expect_equal(s$truth, 0.3)
  expect_lt(abs(s$bias), 4 / sqrt(4000))
  expect_lt(abs(s$mcse * sqrt(4000) - 1), 0.05)
  expect_lt(abs(s$coverage - 0.95), 4 * sqrt(0.95 * 0.05 / 4000))
  expect_lt(abs(s$calibration), 4 / sqrt(4000))
  expect_equal(s$mean - s$truth, s$bias)
})

test_that("a shifted state shows its bias and its calibration, undiluted by the detected units", {
  s <- peek:::recovery_run("stub", stub_states(shift = 0.3), reps = 2000, seed = 12)$states
  # with the five known units counted in, both would read 0.2
  expect_lt(abs(s$bias - 0.3), 4 / sqrt(2000))
  expect_lt(abs(s$calibration - 0.3), 4 / sqrt(2000))
  expect_gt(s$bias, 0.25)
  down <- peek:::recovery_run("stub", stub_states(shift = -0.3), reps = 2000, seed = 12)$states
  expect_lt(down$bias, -0.25)
  expect_lt(down$calibration, -0.25)
})

test_that("calibration is read against the true state, not the true probability", {
  d <- stub_states()
  inner <- d$states
  # every unit with no detection occupied: the probability is right and the states are not
  d$states <- function(fit, sim) transform(inner(fit, sim), occupied = TRUE)
  s <- peek:::recovery_run("stub", d, reps = 2000, seed = 13)$states
  expect_lt(abs(s$bias), 4 / sqrt(2000))
  expect_lt(abs(s$calibration + 0.7), 4 / sqrt(2000))
})

test_that("a state with no interval counts as not covering, and a survey with every unit detected is left out", {
  s <- peek:::recovery_run("stub", stub_states(half_width = 100, no_interval_every = 4), reps = 400, seed = 14)$states
  expect_identical(s$coverage, 0.75)
  expect_identical(s$blank, 0.25)
  expect_identical(s$n, 400L)
  s <- peek:::recovery_run("stub", stub_states(half_width = 100, none_every = 5), reps = 400, seed = 15)$states
  expect_identical(s$n, 320L)
  expect_identical(s$coverage, 1)
})

test_that("a fit that raised an error has no states either", {
  d <- stub_states(half_width = 100)
  fit <- d$fit
  d$fit <- function(sim) if (sim$i %% 10 == 0) stop("no fit") else fit(sim)
  r <- peek:::recovery_run("stub", d, reps = 300, seed = 16)
  expect_identical(r$errors, 30L)
  expect_identical(r$states$n, 270L)
})

test_that("the rule for a state is the bar's two numbers, and can fail three ways", {
  ok <- data.frame(state = "site", bias = 0.019, coverage = 0.90, calibration = -0.019)
  expect_identical(peek:::recovery_states_meet(ok), TRUE)
  expect_identical(peek:::recovery_states_meet(transform(ok, bias = -0.021)), FALSE)
  expect_identical(peek:::recovery_states_meet(transform(ok, coverage = 0.899)), FALSE)
  expect_identical(peek:::recovery_states_meet(transform(ok, calibration = 0.021)), FALSE)
  expect_identical(peek:::recovery_states_meet(transform(ok, calibration = NA_real_)), FALSE)
  expect_identical(peek:::recovery_states_meet(rbind(ok, transform(ok, bias = 0.5))), c(TRUE, FALSE))
})

# What a logged run says of the machine it was made on (peek#35): the same code and seed give
# different third decimals on a design whose fits have no optimum, on two machines whose R,
# unmarked and BLAS are the same and whose OS and CPU are not.
test_that("the machine a run was made on is named by what can move its numbers, and not by its host", {
  m <- peek:::recovery_machine()
  expect_type(m, "character")
  expect_named(m, c("platform", "os", "cpu", "blas", "lapack"))
  expect_identical(m[["platform"]], R.version$platform)
  expect_false(is.na(m[["os"]]))
  # a field with nothing to say is NA, never an empty string that reads as a value
  expect_false(any(!is.na(m) & !nzchar(m)))
  if (nzchar(La_library())) expect_match(m[["lapack"]], La_version(), fixed = TRUE)
  # the bundle ships with the package, and a host's name moves no number: no field is it
  expect_false(Sys.info()[["nodename"]] %in% m)
  # and a library under the home directory is recorded from ~: shown with each library's own
  # directory as the home, since no machine of ours keeps one there
  blas <- extSoftVersion()[["BLAS"]]
  if (nzchar(blas)) {
    expect_identical(peek:::recovery_machine(home = dirname(blas))[["blas"]], paste0("~/", basename(blas)))
  }
  if (nzchar(La_library())) {
    expect_identical(peek:::recovery_machine(home = dirname(La_library()))[["lapack"]],
                     paste0("~/", basename(La_library()), " ", La_version()))
  }
})

test_that("a library under a home directory is recorded from ~, and any other path whole", {
  expect_identical(peek:::home_tilde("/Users/someone/lib/libblas.dylib", home = "/Users/someone"),
                   "~/lib/libblas.dylib")
  expect_identical(peek:::home_tilde("/usr/lib/libblas.so", home = "/Users/someone"), "/usr/lib/libblas.so")
  # a neighbour whose name starts the same way is not under it
  expect_identical(peek:::home_tilde("/Users/someone-else/lib", home = "/Users/someone"), "/Users/someone-else/lib")
  expect_identical(peek:::home_tilde(NA_character_, home = "/Users/someone"), NA_character_)
  expect_identical(peek:::home_tilde("/usr/lib/libblas.so", home = ""), "/usr/lib/libblas.so")
})

test_that("a model has goodness-of-fit scenarios and a statistic, or is named as having no check", {
  no_gof <- peek:::recovery_no_gof
  expect_type(no_gof, "character")
  ns <- asNamespace("peek")
  for (model in names(peek:::recovery_sources)) {
    has <- c(
      scenarios = exists(paste0("recovery_gof_", model), ns, mode = "function"),
      simulator = exists(paste0("recovery_gof_sim_", model), ns, mode = "function"),
      statistic = !is.null(utils::getS3method("gof_statistic", paste0("pk_", model), optional = TRUE, envir = ns))
    )
    expect_identical(unname(has), rep(!model %in% no_gof, 3), info = model)
  }
})
