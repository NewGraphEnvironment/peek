# How long the test suite takes, test by test (peek#151).
#
# Usage, from anywhere:
#   Rscript --vanilla data-raw/check_time.R <tree> <out>
#   Rscript --vanilla data-raw/check_time.R --compare <out> <out> [<out> ...]
#
# The first installs the package at <tree> into a temporary library put first on the path, so
# the installed peek is never what is measured, and runs the tree's tests/testthat.R with
# test_check() replaced by the same test_dir() call, keeping the results. Whatever that file
# sets (the workers, the BLAS threads) is therefore measured, and a variable the caller has set
# (TESTTHAT_PARALLEL, TESTTHAT_CPUS, OPENBLAS_NUM_THREADS) reaches it as it would a check.
# It writes <out>: lines starting "# " say how the run was made, then one row a test as CSV.
# It stops where the test processes started are not the number asked for, and exits 1 where a
# test failed. Seconds by test are written only for a serial run: in parallel testthat replays
# a file's events after it ends and they read near 0. Processor time is the caller's to take,
# with /usr/bin/time around the whole command.
#
# The second holds each later <out> to the first: the same tests with the same counts of
# expectations, failures and skips, by model family (a file's name less its -hard) and test
# name, so a block moved between a model's two files is not a difference.

read_out <- function(path) {
  lines <- readLines(path, encoding = "UTF-8")
  utils::read.csv(text = lines[!startsWith(lines, "# ")], encoding = "UTF-8")
}

counts <- function(path) {
  x <- read_out(path)
  x$family <- sub("-hard([.]R)$", "\\1", x$file)
  key <- paste(x$family, x$test, x$expectations, x$failed, x$skipped, sep = " | ")
  sort(key, method = "radix")
}

# the rows one holds and the other does not, counted: two tests can share a name
only_in <- function(a, b) {
  n <- table(a)
  m <- table(factor(b, levels = union(names(n), unique(b))))
  n <- table(factor(a, levels = names(m)))
  rep(names(m), pmax(as.vector(n) - as.vector(m), 0L))
}

compare <- function(paths) {
  stopifnot(length(paths) > 1)
  base <- counts(paths[1])
  same <- TRUE
  for (p in paths[-1]) {
    other <- counts(p)
    gone <- only_in(base, other)
    new <- only_in(other, base)
    if (length(gone) || length(new)) {
      same <- FALSE
      cat(basename(p), "differs from", basename(paths[1]), "\n")
      if (length(gone)) cat(paste("  only in the first:", gone), sep = "\n")
      if (length(new)) cat(paste("  only in this one: ", new), sep = "\n")
    } else {
      cat(basename(p), ": the same ", length(base), " tests and counts as ", basename(paths[1]), "\n", sep = "")
    }
  }
  quit(status = if (same) 0L else 1L)
}

cpu_model <- function() {
  if (file.exists("/proc/cpuinfo")) {
    model <- grep("^model name", readLines("/proc/cpuinfo"), value = TRUE)
    return(sub("^model name\\s*:\\s*", "", model[1]))
  }
  system2("sysctl", c("-n", "machdep.cpu.brand_string"), stdout = TRUE)
}

measure <- function(tree, out) {
  tree <- normalizePath(tree, mustWork = TRUE)
  out <- file.path(normalizePath(dirname(out), mustWork = TRUE), basename(out))
  git <- function(...) system2("git", c("-C", shQuote(tree), ...), stdout = TRUE)
  commit <- git("rev-parse", "HEAD")
  changed <- length(git("status", "--porcelain", "--untracked-files=no"))

  lib <- tempfile("check_time_lib_")
  dir.create(lib)
  log <- tempfile("check_time_install_")
  status <- system2(file.path(R.home("bin"), "R"),
                    c("CMD", "INSTALL", paste0("--library=", shQuote(lib)), shQuote(tree)),
                    stdout = log, stderr = log)
  if (status != 0) stop(paste(c("the tree did not install:", readLines(log)), collapse = "\n"))
  .libPaths(c(lib, .libPaths()))
  Sys.setenv(R_LIBS = paste(.libPaths(), collapse = .Platform$path.sep), NOT_CRAN = "true",
             TESTTHAT_IS_CHECKING = "true")
  # testthat reads this before TESTTHAT_CPUS, and a runner's R profile sets it to 1
  options(Ncpus = NULL)
  stopifnot(identical(dirname(find.package("peek")), normalizePath(lib)))

  run <- new.env()
  # what test_check() does, keeping the results, going on past a failure, and with a reporter
  # that leaves no file in the tree
  test_check <- function(package, ...) {
    files <- list.files("testthat", pattern = "^test.*[.][rR]$")
    run$parallel <- testthat:::find_parallel("testthat", "installed", package) && length(files) > 1
    run$asked <- if (run$parallel) min(as.integer(Sys.getenv("TESTTHAT_CPUS", "2")), length(files)) else 0L
    run$started <- 0L
    run$seconds <- system.time({
      run$results <- withCallingHandlers(
        testthat::test_dir("testthat", package = package, load_package = "installed",
                           reporter = "summary", stop_on_failure = FALSE),
        message = function(m) {
          said <- regmatches(conditionMessage(m), regexec("Starting ([0-9]+) test process", conditionMessage(m)))[[1]]
          if (length(said)) run$started <- as.integer(said[2])
        }
      )
    })[["elapsed"]]
  }
  globals <- new.env(parent = globalenv())
  globals$test_check <- test_check
  source(file.path(tree, "tests", "testthat.R"), local = globals, chdir = TRUE)

  r <- as.data.frame(run$results)
  table <- data.frame(
    file = r$file, test = r$test, expectations = r$nb, failed = r$failed + as.integer(r$error),
    skipped = as.integer(r$skipped), seconds = if (run$parallel) NA_real_ else round(r$real, 2)
  )
  threads <- vapply(c("OPENBLAS_NUM_THREADS", "OMP_NUM_THREADS"), Sys.getenv, "", unset = "unset")
  meta <- c(
    commit = commit, files_changed_in_tree = changed,
    r = R.version.string, testthat = as.character(utils::packageVersion("testthat")),
    cpu = cpu_model(), cores = parallel::detectCores(), blas = utils::sessionInfo()$BLAS,
    stats::setNames(threads, names(threads)),
    parallel = run$parallel, workers_asked = run$asked, workers_started = run$started,
    elapsed_seconds = round(run$seconds, 1), tests = nrow(table), expectations = sum(table$expectations),
    failed = sum(table$failed), skipped = sum(table$skipped),
    finished = format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
  )
  writeLines(paste0("# ", names(meta), ": ", meta), out)
  suppressWarnings(utils::write.table(table, out, sep = ",", row.names = FALSE, qmethod = "double",
                                      append = TRUE, fileEncoding = "UTF-8"))
  cat(readLines(out, n = length(meta)), sep = "\n")
  if (run$started != run$asked) stop("asked for ", run$asked, " test processes and ", run$started, " started")
  quit(status = if (sum(table$failed) > 0) 1L else 0L)
}

args <- commandArgs(trailingOnly = TRUE)
if (identical(args[1], "--compare")) {
  compare(args[-1])
} else {
  stopifnot(length(args) == 2)
  measure(args[1], args[2])
}
