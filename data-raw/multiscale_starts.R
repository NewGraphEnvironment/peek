# Where the two starts of a multi-scale fit end apart (peek#89): a seeded scan of surveys with
# theta near 1, the counts research/recovery_search.md and the alignment read quote.
#
# Usage, from the package root, with the code committed:
#   Rscript data-raw/multiscale_starts.R 2>&1 |
#     tee data-raw/logs/multiscale_starts/<yyyymmdd>_i<N>_multiscale_starts_scan.txt
#
# `pk_fit_multiscale()` searches from every coefficient at zero and from a crude estimate from
# the data, and keeps the first unless the second ends more than 0.001 higher in
# log-likelihood (`multiscale_keep()`). Where theta is near 1 one search can stop with theta at
# 1, short of where the other ends, and either can. This counts how often, on the 24 settings
# of peek#68's first review: 80 sites, 4 samples, 3 replicates; theta 0.9, 0.99, 0.997 and 1;
# psi 0.5 and 0.95; p 0.2, 0.5 and 0.9; 25 surveys each, drawn in turn from one seed, the
# settings in the order expand.grid(p, psi, theta) gives. That scan was not seeded, and its
# counts had no producer; these are this script's.
#
# Both searches of every survey are made here, by optim() on the package's own likelihood and
# gradient, the call `search_written()` in tests/testthat/test-pk_fit_multiscale.R makes: no
# package function returns both. A design of one column is searched as written, so these are
# the fit's own searches, and the script stops unless, on every survey, `pk_fit_multiscale()`
# has the log-likelihood of the search `multiscale_keep()` picks from the two values here, and
# its `convergence$start` names that search. A copy that drifted from the fit stops it.
#
# For each setting, and in all: the surveys where the data's start ends more than 0.001 ahead
# (and so is kept), those of them whose kept fit fails no check, the surveys where the start of
# zeros ends more than 0.001 ahead, and, where the data's start is ahead, how often the
# optimiser's code from zero is 0: the code does not mark the search that stopped short.
#
# It writes no bundle: its log is the record (data-raw/logs/multiscale_starts/). It loads the
# source tree, not the installed package, and refuses to run with uncommitted or untracked
# changes under R/ or data/, to DESCRIPTION, NAMESPACE or this script, so the commit it records
# is the code that ran.

seed <- 20261126L
sites <- 80L
samples <- 4L
replicates <- 3L
each <- 25L
settings <- expand.grid(p = c(0.2, 0.5, 0.9), psi = c(0.5, 0.95), theta = c(0.9, 0.99, 0.997, 1))
margin <- 1e-3

this <- file.path("data-raw", "multiscale_starts.R")
depends <- c("R", "DESCRIPTION", "NAMESPACE", "data", this)
dirty <- system2("git", c("status", "--porcelain", "--untracked-files=all", "--", depends), stdout = TRUE)
if (length(attr(dirty, "status")) || length(dirty)) {
  stop("commit the changes to ", paste(depends, collapse = ", "), " first: the run records the commit it was made at")
}
commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
if (length(attr(commit, "status")) || length(commit) != 1) stop("git rev-parse HEAD failed")
pkgload::load_all(quiet = TRUE, helpers = FALSE)
ns <- asNamespace("peek")
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
cat("multiscale_starts\nstarted", stamp(), "\ncommit", commit, "\n")
cat("seed", seed, "sites", sites, "samples", samples, "replicates", replicates, "surveys a setting", each, "\n")
cat(R.version.string, "\n")
machine <- get("recovery_machine", ns)()
for (k in names(machine)) cat(k, machine[[k]], "\n")
cat("\n")

layout_of <- get("multiscale_layout", ns)
nll <- get("multiscale_nll", ns)
gradient <- get("multiscale_gradient", ns)
keep <- get("multiscale_keep", ns)
search <- function(d, layout, start) {
  tryCatch(
    suppressWarnings(stats::optim(
      start, nll, gradient, d = d, layout = layout, method = "BFGS", hessian = TRUE,
      control = list(maxit = 1000, reltol = 1e-12)
    )),
    error = function(e) NULL
  )
}

set.seed(seed)
rows <- vector("list", nrow(settings))
for (i in seq_len(nrow(settings))) {
  s <- settings[i, ]
  counts <- c(data_ahead = 0, data_ahead_clean = 0, zeros_ahead = 0, zero_code_0 = 0)
  for (j in seq_len(each)) {
    y <- peek::pk_sim_multiscale(sites, samples, replicates, psi = s$psi, theta = s$theta, p = s$p)
    d <- get("multiscale_data", ns)(y, ~1, ~1, ~1, NULL, NULL, NULL)
    layout <- layout_of(d$y)
    from <- list(
      default = search(d, layout, rep(0, length(unlist(d$index)))),
      data = search(d, layout, get("multiscale_start", ns)(d, layout))
    )
    from <- from[!vapply(from, is.null, logical(1))]
    values <- vapply(from, function(f) f$value, numeric(1))
    kept <- keep(values, margin)
    fit <- peek::pk_fit_multiscale(y, nsim = 0)
    if (!identical(fit$convergence$start, kept) || !identical(fit$loglik, -values[[kept]])) {
      stop("setting ", i, ", survey ", j, ": the fit kept ", fit$convergence$start, " at ", fit$loglik,
           " where the searches here give ", kept, " at ", -values[[kept]], ": the copy of the search has drifted")
    }
    if (length(values) == 2 && values[["data"]] < values[["default"]] - margin) {
      counts[["data_ahead"]] <- counts[["data_ahead"]] + 1
      if (!any(!fit$diagnostics$pass, na.rm = TRUE)) counts[["data_ahead_clean"]] <- counts[["data_ahead_clean"]] + 1
      if (from$default$convergence == 0L) counts[["zero_code_0"]] <- counts[["zero_code_0"]] + 1
    }
    if (length(values) == 2 && values[["default"]] < values[["data"]] - margin) {
      counts[["zeros_ahead"]] <- counts[["zeros_ahead"]] + 1
    }
  }
  rows[[i]] <- cbind(s, surveys = each, t(counts))
  cat(sprintf(
    paste0("theta %-5s psi %-4s p %-3s  data's start ahead %2d (no check failed %2d, code from zero 0 in %2d)",
           "  zeros ahead %2d\n"),
    s$theta, s$psi, s$p, counts[["data_ahead"]], counts[["data_ahead_clean"]], counts[["zero_code_0"]],
    counts[["zeros_ahead"]]
  ))
}
out <- do.call(rbind, rows)
total <- colSums(out[c("surveys", "data_ahead", "data_ahead_clean", "zeros_ahead", "zero_code_0")])
cat("\nin all, of", total[["surveys"]], "surveys:\n")
cat("  the data's start ended more than", margin, "ahead, and was kept, in", total[["data_ahead"]], "\n")
cat("  of those, the kept fit failed no check in", total[["data_ahead_clean"]], "\n")
cat("  the start of zeros ended more than", margin, "ahead in", total[["zeros_ahead"]], "\n")
cat("  where the data's start was ahead, the optimiser's code from zero was 0 in", total[["zero_code_0"]],
    "of", total[["data_ahead"]], "\n")
cat("\nfinished", stamp(), "\n")
