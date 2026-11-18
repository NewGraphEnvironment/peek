# One line a fit, for one design of the logged recovery run, so that two machines can be
# compared fit by fit (peek#35). The logged run gives different third decimals on two machines
# for a design whose fits have no optimum (`split`); this shows which fits differ, and in what.
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/recovery_run-fits.R <model> <design> [reps] > <output>
#       Every survey the logged run fits for that design (same seed, drawn and fitted by
#       `recovery_run()` itself), one line a fit: the start kept, the optimiser's code, the
#       checks that failed, whether each quantity's interval holds its truth, the
#       log-likelihood, the coefficients and the estimates. Lines starting "#" say what ran:
#       the commit, the code digest, the machine, and at the end the run's own flag shares,
#       to read against research/recovery_flags.csv.
#   Rscript data-raw/recovery_run-fits.R compare <output> <output>
#       How many fits differ in each column, and every fit where a start, a code, a check or a
#       coverage differs, side by side. Refuses two outputs of different code (the digest),
#       designs, seeds or counts of surveys. Loads nothing, so it compares an output made
#       today with one made on a later machine.
#
# Writes nothing but what it prints. Logs: data-raw/logs/recovery_run/, a comparison as
# <yyyymmdd>_recovery_run-fits_<model>_<design>.txt and an output it was made from with a
# further segment naming the CPU.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) stop("usage: recovery_run-fits.R <model> <design> [reps], or compare <output> <output>")
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
columns <- c("fit", "start", "code", "failed", "covered", "loglik", "coefficients", "estimates")

if (args[[1]] != "compare") {
  model <- args[[1]]
  design <- args[[2]]
  reps <- if (length(args) >= 3) as.integer(args[[3]]) else 2000L
  if (is.na(reps) || reps < 1) stop("reps must be a positive whole number")
  seed <- 20261115L # recovery_run.R's, so these are the surveys the logged run fits

  depends <- c("R", "DESCRIPTION", file.path("data-raw", "recovery_run-fits.R"))
  dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
  if (length(attr(dirty, "status")) || length(dirty)) {
    stop("commit the changes to ", paste(depends, collapse = ", "), " first: the output records its commit")
  }
  commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
  if (length(attr(commit, "status")) || length(commit) != 1) stop("git rev-parse HEAD failed")
  pkgload::load_all(quiet = TRUE)
  ns <- asNamespace("peek")
  designs <- get("recovery_designs", ns)(model)
  if (!design %in% names(designs)) stop("the model ", model, " has no design ", design)
  machine <- get("recovery_machine", ns)()

  cat("# recovery_run-fits", model, design, "\n# started", stamp(), "\n# commit", commit,
      "\n# code digest", get("recovery_code_digest", ns)(model), "\n# reps", reps, "seed", seed, "\n")
  cat("#", R.version.string, "\n# unmarked", as.character(utils::packageVersion("unmarked")), "\n")
  for (k in names(machine)) cat("#", k, machine[[k]], "\n")
  cat(paste(columns, collapse = "\t"), "\n", sep = "")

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
    diag <- fit$diagnostics
    key <- ifelse(is.na(diag$parameter), diag$check, paste0(diag$check, ": ", diag$parameter))
    failed <- key[!is.na(diag$pass) & !diag$pass]
    covered <- !is.na(t$lower) & !is.na(t$upper) & t$lower <= t$truth & t$truth <= t$upper
    cat(paste(
      i, fit$convergence$start, fit$convergence$code, if (length(failed)) paste(failed, collapse = ", ") else "none",
      paste(ifelse(covered, "yes", "no"), collapse = ", "), sprintf("%.5f", fit$loglik),
      paste(signif(fit$coefficients$estimate, 4), collapse = ", "), paste(sprintf("%.5f", t$estimate), collapse = ", "),
      sep = "\t"
    ), "\n", sep = "")
    t
  }
  r <- get("recovery_run", ns)(model, d, reps = reps, seed = seed)
  cat("# errors", r$errors, "\n")
  s <- r$summary
  for (k in seq_len(nrow(s))) cat(sprintf("# coverage %s %.5f of %d\n", s$parameter[k], s$coverage[k], s$n[k]))
  f <- r$flags[r$flags$ran > 0, ]
  for (k in seq_len(nrow(f))) cat(sprintf("# share %s %.5f of %d\n", f$check[k], f$share[k], f$ran[k]))
  cat("# finished", stamp(), "\n")
  quit(save = "no", status = 0)
}

# ---- compare two outputs
if (length(args) != 3) stop("usage: recovery_run-fits.R compare <output> <output>")
read_output <- function(path) {
  lines <- readLines(path)
  said <- sub("^# ", "", grep("^# ", lines, value = TRUE))
  body <- lines[!startsWith(lines, "#")]
  if (!length(body) || !identical(body[1], paste(columns, collapse = "\t"))) {
    stop(path, " is not an output of this script: its columns are not ", paste(columns, collapse = ", "))
  }
  if (!any(startsWith(said, "finished "))) stop(path, " has no `finished` line: its run did not end")
  rows <- utils::read.delim(text = body, quote = "", na.strings = character(), comment.char = "",
                            colClasses = "character", check.names = FALSE)
  one <- function(prefix) {
    x <- said[startsWith(said, prefix)]
    if (length(x) != 1) stop(path, " has ", length(x), " lines starting `# ", prefix, "`, not one")
    x
  }
  tmp <- tempfile()
  on.exit(unlink(tmp))
  writeLines(body, tmp)
  list(
    path = path, rows = rows, body_md5 = unname(tools::md5sum(tmp)),
    same = c(one("recovery_run-fits "), one("code digest "), one("reps ")),
    machine = said[grepl("^(commit|R version|unmarked|platform|os|cpu|blas|lapack) ", said)],
    shares = said[grepl("^(coverage|share|errors) ", said)]
  )
}
a <- read_output(args[[2]])
b <- read_output(args[[3]])
if (!identical(a$same, b$same)) {
  stop("the two outputs are not of the same code, design, seed and surveys:\n  ",
       paste(a$same, collapse = "; "), "\n  ", paste(b$same, collapse = "; "))
}
cat("recovery_run-fits compare\n", paste0(a$same, "\n"), sep = "")
for (x in list(a, b)) {
  cat("\n", basename(x$path), "\n", paste0("   ", x$machine, "\n"), "   fits ", nrow(x$rows), ", lines md5 ",
      x$body_md5, "\n", paste0("   ", x$shares, "\n"), sep = "")
}
both <- intersect(a$rows$fit, b$rows$fit)
ra <- a$rows[match(both, a$rows$fit), ]
rb <- b$rows[match(both, b$rows$fit), ]
cat("\nfits in both:", length(both), "\n")
if (identical(a$body_md5, b$body_md5)) cat("the two outputs are the same, line for line\n")
differs <- vapply(columns[-1], function(k) sum(ra[[k]] != rb[[k]]), integer(1))
cat("fits that differ in any column:", sum(Reduce(`|`, lapply(columns[-1], function(k) ra[[k]] != rb[[k]]))), "\n")
for (k in names(differs)) cat(sprintf("   %-13s %d\n", k, differs[[k]]))
gap <- abs(as.numeric(ra$loglik) - as.numeric(rb$loglik))
cat(sprintf("log-likelihoods apart by more than 0.001: %d; by more than 0.01: %d; the largest: %.5f\n",
            sum(gap > 1e-3), sum(gap > 1e-2), max(gap)))
numbers <- function(x) lapply(strsplit(x, ", ", fixed = TRUE), as.numeric)
est_gap <- mapply(function(x, y) max(abs(x - y)), numbers(ra$estimates), numbers(rb$estimates))
cat(sprintf("estimates apart by more than 0.001: %d; the largest: %.5f\n", sum(est_gap > 1e-3), max(est_gap)))
flip <- which(ra$start != rb$start | ra$code != rb$code | ra$failed != rb$failed | ra$covered != rb$covered)
cat("\nfits whose start, code, failed checks or coverage differ:", length(flip), "\n")
shown <- c("start", "code", "failed", "covered", "loglik")
for (j in flip) {
  cat(sprintf("fit %s\n   %s\n   %s\n", ra$fit[j], paste(ra[j, shown], collapse = " | "),
              paste(rb[j, shown], collapse = " | ")))
}
