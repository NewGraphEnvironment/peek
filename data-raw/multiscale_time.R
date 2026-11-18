# How long a multi-scale fit takes as the samples a site grow, beside unmarked::goccu() on
# the same surveys (peek#11).
#
# Usage, from the package root:
#   Rscript data-raw/multiscale_time.R 2>&1 |
#     tee data-raw/logs/multiscale_time/<yyyymmdd>_multiscale_time_goccu.txt
#
# goccu() of unmarked 1.5.2 and before sums over every on-off pattern of a site's samples,
# 2^samples of them, so its time doubles with each sample and it cannot fit 23. peek's
# likelihood is a product over the samples and needs no pattern. Each survey is 39 sites and 6
# replicates, the size of the eDNA survey the model was written for, drawn from the values of
# the `goby_like` recovery design; the last is that design itself, with 1 to 23 samples a
# site.
#
# For each survey: peek's time (the median of `fits` fits, both starts, checks included,
# goodness of fit off), and, where goccu() can run, its time for one fit and how far the two
# fits are apart. goccu() is run at 8, 12 and 16 samples whatever its version, and at 23 only
# where the installed unmarked is newer than 1.5.2; otherwise the log says it was not run.
#
# It loads the source tree, not the installed package. Run it on a machine doing nothing else.

fits <- 20L
goccu_counts <- c(8, 12, 16)
pkgload::load_all(quiet = TRUE)
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
commit <- system2("git", c("rev-parse", "HEAD"), stdout = TRUE)
enumerates <- utils::packageVersion("unmarked") <= "1.5.2"
cat("multiscale_time\nstarted", stamp(), "\ncommit", commit, "\n")
cat(R.version.string, "\n")
for (p in c("peek", "unmarked")) cat(p, as.character(utils::packageVersion(p)), "\n")
cat("goccu() here", if (enumerates) "enumerates the patterns of samples" else "does not enumerate", "\n\n")

facts <- get("recovery_designs", asNamespace("peek"))("multiscale")$goby_like$facts
survey <- function(samples) {
  pk_sim_multiscale(
    facts$sites, rep_len(samples, facts$sites), facts$replicates, psi = facts$psi, theta = facts$theta, p = facts$p
  )
}
goccu_fit <- function(y) {
  d <- dim(y)
  umf <- unmarked::unmarkedFrameGOccu(y = matrix(aperm(unclass(y), c(1, 3, 2)), d[1], d[2] * d[3]), numPrimary = d[2])
  unmarked::goccu(~1, ~1, ~1, data = umf)
}

set.seed(20261118)
surveys <- c(
  stats::setNames(lapply(c(goccu_counts, 23), survey), paste(c(goccu_counts, 23), "samples at every site")),
  list("1 to 23 samples (the goby_like design)" = survey(facts$samples))
)
rows <- lapply(names(surveys), function(k) {
  y <- surveys[[k]]
  most <- dim(y)[2]
  attr(y, "truth") <- NULL
  elapsed <- vapply(seq_len(fits), function(i) system.time(fit <<- pk_fit_multiscale(y, nsim = 0))[["elapsed"]], 0)
  out <- data.frame(
    survey = k, patterns = 2^most, peek_seconds = stats::median(elapsed), goccu_seconds = NA_real_,
    coefficients_apart = NA_real_, loglik_apart = NA_real_
  )
  if (most %in% goccu_counts || !enumerates) {
    out$goccu_seconds <- system.time(m <- goccu_fit(y))[["elapsed"]]
    out$coefficients_apart <- max(abs(unname(unmarked::coef(m)) - fit$coefficients$estimate))
    out$loglik_apart <- abs(-m@negLogLike - fit$loglik)
  }
  cat(sprintf(
    "%-40s patterns %8.0f  peek %6.3f s  goccu %s\n", k, out$patterns, out$peek_seconds,
    if (is.na(out$goccu_seconds)) {
      "not run: it enumerates the patterns"
    } else {
      sprintf("%6.1f s, coefficients within %.1e, log-likelihood within %.1e", out$goccu_seconds,
              out$coefficients_apart, out$loglik_apart)
    }
  ))
  out
})
cat("\nfinished", stamp(), "\n")
