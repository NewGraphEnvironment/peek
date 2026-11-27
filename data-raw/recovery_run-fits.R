# One line a fit, for one design of the logged recovery run, so that two machines can be
# compared fit by fit (peek#35). The logged run gives different third decimals on two machines
# for a design whose fits have no optimum (`split`); this shows which fits differ, and in what.
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/recovery_run-fits.R <model> <design> [reps] > <output>
#       Every survey the logged run fits for that design (the seed and the count of surveys
#       are read from the model's bundle, and the surveys are drawn and fitted by
#       `recovery_run()` itself), one line a fit: the start kept, the optimiser's code, the
#       checks that failed, whether each quantity's interval holds its truth, the
#       log-likelihood, the coefficients and the estimates. Lines starting "#" say what ran:
#       the commit, the code digest, a digest of the code that writes a line, the machine, and
#       at the end the run's own shares, whether they are the ones the bundle holds for the
#       design, which of the things the bundle records of the logged run are this run's too
#       (code, surveys, seed, unmarked, R, machine), and last a checksum of every line above.
#       On the machine the bundle names the shares are the bundle's; on another, `split`'s are
#       not, which is what this script is for. The run stops if its lines do not tally to its
#       own shares.
#   Rscript data-raw/recovery_run-fits.R compare <output> <output>
#       How many fits differ in each column, and every fit where a start, a code, a check or a
#       coverage differs, side by side. Refuses an output that is not as its run wrote it (its
#       last line, the checksum), and two outputs of different code (the digest) or line format (its digest),
#       designs, seeds or counts of surveys. A fit one output lacks is listed, not dropped.
#       Loads nothing, so it compares an output made today with one made on a later machine,
#       while the code that writes a line is unchanged.
#
# Writes nothing but what it prints. Logs: data-raw/logs/recovery_run/, a comparison as
# <yyyymmdd>_recovery_run-fits_<model>_<design>.txt and an output it was made from with a
# further segment naming the CPU.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) stop("usage: recovery_run-fits.R <model> <design> [reps], or compare <output> <output>")
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
columns <- c("fit", "start", "code", "failed", "covered", "loglik", "coefficients", "estimates")
# One fit's line. Two outputs are compared field by field as text, so they are comparable only
# where this function and `columns` are the same: their digest is in the header, and the
# comparison refuses two that differ. Every number is written by sprintf(), which no option of
# the session reaches.
fit_line <- function(i, fit, t) {
  diag <- fit$diagnostics
  key <- ifelse(is.na(diag$parameter), diag$check, paste0(diag$check, ": ", diag$parameter))
  failed <- key[!is.na(diag$pass) & !diag$pass]
  covered <- !is.na(t$lower) & !is.na(t$upper) & t$lower <= t$truth & t$truth <= t$upper
  paste(
    # a fit with one start, or whose optimiser returns no code (removal), says so: an empty
    # field would shift every column after it
    sprintf("%d", i), if (is.null(fit$convergence$start)) "one" else fit$convergence$start,
    if (is.null(fit$convergence$code)) "not run" else sprintf("%d", fit$convergence$code),
    if (length(failed)) paste(failed, collapse = ", ") else "none",
    paste(ifelse(covered, "yes", "no"), collapse = ", "), sprintf("%.5f", fit$loglik),
    paste(sprintf("%.4g", fit$coefficients$estimate), collapse = ", "),
    paste(sprintf("%.5f", t$estimate), collapse = ", "),
    sep = "\t"
  )
}
md5_of <- function(lines) {
  tmp <- tempfile()
  on.exit(unlink(tmp))
  writeLines(lines, tmp)
  unname(tools::md5sum(tmp))
}
# deparsed without its source, so a comment or a line break in it changes nothing
lines_digest <- function() md5_of(c(columns, deparse(fit_line, control = c("keepInteger", "keepNA"))))
# The fields of a line that hold several values, apart again.
parts <- function(x) strsplit(x, ", ", fixed = TRUE)

if (args[[1]] != "compare") {
  model <- args[[1]]
  design <- args[[2]]
  # The logged run's seed and count of surveys, from the bundle it wrote: these are its surveys.
  bundle_path <- file.path("inst", "vignette-data", paste0("recovery_", model, ".rds"))
  if (!file.exists(bundle_path)) stop("no bundle at ", bundle_path, ": the logged run of ", model, " has not been made")
  bundle <- readRDS(bundle_path)
  built <- bundle$built
  seed <- built$seed
  reps <- if (length(args) >= 3) as.integer(args[[3]]) else built$reps
  if (length(seed) != 1 || is.na(seed)) stop("the bundle at ", bundle_path, " records no seed")
  if (length(reps) != 1 || is.na(reps) || reps < 1) stop("reps must be a positive whole number")

  # Everything the output is made from: what load_all() reads with no test helpers (R/,
  # DESCRIPTION, NAMESPACE, and data/ if there is one; a package with compiled code or a
  # configure script would have those to name too, and peek has neither), this script, the
  # logged-run script the code digest also reads, and the bundle, the one file of the logged
  # run read here.
  depends <- c("R", "DESCRIPTION", "NAMESPACE", "data", bundle_path,
               file.path("data-raw", c("recovery_run-fits.R", "recovery_run.R")))
  dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
  if (length(attr(dirty, "status")) || length(dirty)) {
    stop("commit the changes to ", paste(depends, collapse = ", "), " first: the output records its commit")
  }
  commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
  if (length(attr(commit, "status")) || length(commit) != 1) stop("git rev-parse HEAD failed")
  pkgload::load_all(quiet = TRUE, helpers = FALSE)
  ns <- asNamespace("peek")
  designs <- get("recovery_designs", ns)(model)
  if (!design %in% names(designs)) stop("the model ", model, " has no design ", design)
  machine <- get("recovery_machine", ns)()

  digest <- get("recovery_code_digest", ns)(model)
  # Every line of the output goes through here and is kept as it is printed: the tally reads
  # the fits' lines back, and the last line is a checksum of all the others.
  printed <- character()
  say <- function(...) {
    line <- paste(...)
    printed <<- c(printed, line)
    cat(line, "\n", sep = "")
  }
  now <- list(
    code = digest, reps = reps, seed = seed, unmarked = as.character(utils::packageVersion("unmarked")),
    inext = as.character(utils::packageVersion("iNEXT")), r = R.version.string, machine = machine
  )
  say("# recovery_run-fits", model, design)
  say("# started", stamp())
  say("# commit", commit)
  say("# code digest", digest)
  say("# lines digest", lines_digest())
  say("# reps", reps, "seed", seed)
  say("#", now$r)
  say("# unmarked", now$unmarked)
  say("# iNEXT", now$inext)
  for (k in names(machine)) say("#", k, machine[[k]])
  say(paste(columns, collapse = "\t"))

  # The design, with a line printed for each fit as `recovery_run()` asks for its quantities:
  # the run is the harness's own, so the lines are of the fits it counts, in its order.
  d <- designs[[design]]
  i <- 0L
  simulate <- d$simulate
  targets <- d$targets
  d$simulate <- function() {
    i <<- i + 1L
    simulate()
  }
  d$targets <- function(fit, sim) {
    t <- targets(fit, sim)
    say(fit_line(i, fit, t))
    t
  }
  r <- get("recovery_run", ns)(model, d, reps = reps, seed = seed)
  s <- r$summary
  f <- r$flags[r$flags$ran > 0, ]
  # The lines say what failed and what was covered in their own words (`fit_line()`), beside
  # the harness's count of the same fits. Held to each other here, or the run stops unfinished.
  fields <- strsplit(printed[!startsWith(printed, "#")][-1], "\t", fixed = TRUE)
  failed <- parts(vapply(fields, `[[`, "", match("failed", columns)))
  covered <- parts(vapply(fields, `[[`, "", match("covered", columns)))
  n_fit <- reps - r$errors
  lines_share <- vapply(f$check, function(k) {
    mean(vapply(failed, function(x) if (k == "any") !identical(x, "none") else k %in% x, logical(1)))
  }, numeric(1))
  lines_coverage <- vapply(seq_len(nrow(s)), function(k) mean(vapply(covered, `[[`, "", k) == "yes"), numeric(1))
  if (length(fields) != n_fit || any(abs(lines_share - f$share) > 1e-9) ||
        any(abs(lines_coverage - s$coverage) > 1e-9)) {
    stop("the lines do not tally to the run's own shares and coverage: the output is not finished")
  }
  say("# errors", r$errors)
  for (k in seq_len(nrow(s))) say(sprintf("# coverage %s %.5f of %d", s$parameter[k], s$coverage[k], s$n[k]))
  for (k in seq_len(nrow(f))) say(sprintf("# share %s %.5f of %d", f$check[k], f$share[k], f$ran[k]))
  # Are these the rows the logged run holds for the design, in the bundle it wrote? Compared
  # to the 5 places that run writes: the surveys are its own where they are.
  logged <- function(x, now, by) {
    x <- x[x$design == design, , drop = FALSE]
    if (!nrow(x) || !identical(x[[by]], now[[by]])) return(FALSE)
    all(vapply(setdiff(intersect(names(x), names(now)), by), function(k) {
      u <- if (is.double(x[[k]])) round(x[[k]], 5) else x[[k]]
      v <- if (is.double(now[[k]])) round(now[[k]], 5) else now[[k]]
      # a column of text, such as the scale a row is held on (peek#12), is the same or it is not
      if (!is.numeric(u) || !is.numeric(v)) return(identical(as.character(u), as.character(v)))
      all((is.na(u) & is.na(v)) | (!is.na(u) & !is.na(v) & abs(u - v) < 1e-9))
    }, logical(1)))
  }
  say("# the logged run's rows for this design:",
      if (reps != built$reps) {
        "not compared, the count of surveys is not the logged run's"
      } else if (logged(bundle$summary, r$summary, "parameter") && logged(bundle$flags, r$flags, "check")) {
        "reproduced"
      } else {
        "not reproduced"
      })
  # Where they are not, the machine is why only if nothing else differs from the logged run.
  # Each thing the bundle records of that run, but its commit and date, is held to this run's;
  # a thing it records that this script has no value for stops the run, so none goes unheld.
  then <- c(list(code = bundle$digest), built[setdiff(names(built), c("commit", "date"))])
  if (length(unheld <- setdiff(names(then), names(now)))) {
    stop("the bundle records ", paste(unheld, collapse = ", "), " of the logged run,",
         " and this script holds no value to it")
  }
  theirs <- vapply(names(then), function(k) identical(then[[k]], now[[k]]), logical(1))
  listed <- function(x) if (length(x)) paste(x, collapse = ", ") else "nothing"
  say("# the logged run's:", listed(names(theirs)[theirs]), "| not the logged run's:", listed(names(theirs)[!theirs]),
      if (is.null(built$machine)) "| its bundle names no machine" else "")
  say("# finished", stamp())
  # Last, and of every line above: an output edited anywhere after this is refused by the read.
  cat("# output md5", md5_of(printed), "\n")
  quit(save = "no", status = 0)
}

# ---- compare two outputs
if (length(args) != 3) stop("usage: recovery_run-fits.R compare <output> <output>")
read_output <- function(path) {
  lines <- readLines(path)
  # The output is as its run wrote it: the run's last line is a checksum of every line before
  # it. A line cut, edited, added or lost anywhere after that is refused, whatever it looks like.
  last <- length(lines)
  if (last < 2 || !identical(trimws(lines[last]), paste("# output md5", md5_of(lines[-last])))) {
    stop(path, " is not as its run wrote it: its last line is not the checksum of the lines before it")
  }
  said <- sub("^# ", "", grep("^# ", lines[-last], value = TRUE))
  body <- lines[!startsWith(lines, "#")]
  if (!length(body) || !identical(body[1], paste(columns, collapse = "\t"))) {
    stop(path, " is not an output of this script: its columns are not ", paste(columns, collapse = ", "))
  }
  if (!any(startsWith(said, "finished "))) stop(path, " has no `finished` line: its run did not end")
  # fill = FALSE: a line cut short stops the read, where the default pads it and compares it
  rows <- utils::read.delim(text = body, quote = "", na.strings = character(), comment.char = "",
                            colClasses = "character", check.names = FALSE, fill = FALSE)
  one <- function(prefix) {
    x <- said[startsWith(said, prefix)]
    if (length(x) != 1) stop(path, " has ", length(x), " lines starting `# ", prefix, "`, not one")
    x
  }
  # every survey has a line or is counted as an error: an output cut short, or with a fit's
  # line lost, is not compared as if it were whole
  reps <- as.integer(strsplit(one("reps "), " ", fixed = TRUE)[[1]][2])
  errors <- as.integer(strsplit(one("errors "), " ", fixed = TRUE)[[1]][2])
  fit <- suppressWarnings(as.integer(rows$fit))
  if (!all(grepl("^[0-9]+$", rows$fit))) fit <- NA_integer_
  if (is.na(reps) || is.na(errors) || anyNA(fit) || anyDuplicated(fit) || any(fit < 1 | fit > reps) ||
        nrow(rows) != reps - errors) {
    stop(path, " has ", nrow(rows), " fit lines for ", reps, " surveys with ", errors,
         " errors, or a line that is not a fit's")
  }
  # A fit can return a number that is not finite, and the run prints it as it is. The two
  # columns compared as numbers are refused with one, since a count over it would mean nothing.
  # An estimate with no model behind it (overlap, richness) has no likelihood: every line then
  # says `NA`, which is not a number that failed to be one, and there is none to compare.
  no_likelihood <- all(rows$loglik == "NA")
  loglik <- if (no_likelihood) rep(NA_real_, nrow(rows)) else suppressWarnings(as.numeric(rows$loglik))
  estimates <- lapply(parts(rows$estimates), function(x) suppressWarnings(as.numeric(x)))
  if ((!no_likelihood && any(!is.finite(loglik))) || any(lengths(estimates) == 0) ||
        any(!is.finite(unlist(estimates)))) {
    stop(path, " has a log-likelihood or an estimate that is not a finite number")
  }
  rows$loglik_number <- loglik
  rows$estimates_n <- lengths(estimates)
  same <- c(one("recovery_run-fits "), one("code digest "), one("lines digest "), one("reps "))
  list(
    path = path, rows = rows, estimates = estimates, body_md5 = md5_of(body), same = same,
    # every other line the run printed about itself, whatever it is: none is chosen by name
    said = said[!said %in% same & !grepl("^(started|finished) ", said)]
  )
}
a <- read_output(args[[2]])
b <- read_output(args[[3]])
if (!identical(a$same, b$same)) {
  stop("the two outputs are not of the same code, line format, design, seed and surveys:\n  ",
       paste(a$same, collapse = "; "), "\n  ", paste(b$same, collapse = "; "))
}
both <- intersect(a$rows$fit, b$rows$fit)
ia <- match(both, a$rows$fit)
ib <- match(both, b$rows$fit)
ra <- a$rows[ia, ]
rb <- b$rows[ib, ]
if (!identical(ra$estimates_n, rb$estimates_n)) {
  stop("the two outputs do not hold the same number of estimates for every fit")
}
cat("recovery_run-fits compare\n", paste0(a$same, "\n"), sep = "")
for (x in list(a, b)) {
  cat("\n", basename(x$path), "\n", paste0("   ", x$said, "\n"), "   fits ", nrow(x$rows), ", their lines' md5 ",
      x$body_md5, "\n", sep = "")
}
cat("\nfits in both:", length(both), "\n")
# a fit that raised an error on one machine has no line there: a difference, said and not dropped
for (x in list(list(a, b), list(b, a))) {
  only <- setdiff(x[[1]]$rows$fit, x[[2]]$rows$fit)
  if (length(only)) {
    cat("fits in ", basename(x[[1]]$path), " only (", length(only), "): ", paste(only, collapse = ", "), "\n", sep = "")
  }
}
if (identical(a$body_md5, b$body_md5)) cat("the two outputs are the same, line for line\n")
differs <- vapply(columns[-1], function(k) sum(ra[[k]] != rb[[k]]), integer(1))
cat("fits that differ in any column:", sum(Reduce(`|`, lapply(columns[-1], function(k) ra[[k]] != rb[[k]]))), "\n")
for (k in names(differs)) cat(sprintf("   %-13s %d\n", k, differs[[k]]))
gap <- abs(ra$loglik_number - rb$loglik_number)
if (all(is.na(ra$loglik_number)) && all(is.na(rb$loglik_number))) {
  cat("log-likelihoods: the fits have none to compare\n")
} else {
  cat(sprintf("log-likelihoods apart by more than 0.001: %d; by more than 0.01: %d; the largest: %.5f\n",
              sum(gap > 1e-3), sum(gap > 1e-2), max(gap)))
}
est_gap <- mapply(function(x, y) max(abs(x - y)), a$estimates[ia], b$estimates[ib])
cat(sprintf("estimates apart by more than 0.001: %d; the largest: %.5f\n", sum(est_gap > 1e-3), max(est_gap)))
flip <- which(ra$start != rb$start | ra$code != rb$code | ra$failed != rb$failed | ra$covered != rb$covered)
cat("\nfits whose start, code, failed checks or coverage differ:", length(flip), "\n")
shown <- c("start", "code", "failed", "covered", "loglik")
for (j in flip) {
  cat(sprintf("fit %s\n   %s\n   %s\n", ra$fit[j], paste(ra[j, shown], collapse = " | "),
              paste(rb[j, shown], collapse = " | ")))
}
