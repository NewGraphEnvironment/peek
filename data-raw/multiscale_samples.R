# What occupancy is estimated to be as the samples taken at a site go from one to five, and
# where some sites have three samples and the rest one (peek#11).
#
# Usage, from the package root:
#   Rscript data-raw/multiscale_samples.R 2>&1 |
#     tee data-raw/logs/multiscale_samples/<yyyymmdd>_multiscale_samples_occupancy.txt
#
# Two questions. Does a survey at the floors of the rule for a standard design
# (`recovery_rule_multiscale`: 35 sites, a site detection of 0.8) meet the bar the standard
# designs are held to? No recovery design is near both floors at once. And how much do a second,
# a third and a fifth sample at a site buy, where DNA is in most samples and where it is in few?
#
# Every survey has 3 replicates of each sample, occupancy 0.5 and detection in a replicate 0.6.
# A line of the table is one kind of survey: its sites, the samples at a site ("3/1" is three at
# `several` sites and one at the rest), theta, the share of sites sampled twice or more, the
# chance that a site holding the species gives a positive (both read against the rule), then,
# over `n` surveys seeded 1 to n: the mean estimate of occupancy with its Monte Carlo standard
# error, the 5% and 95% points of the estimates, the share of 95% intervals that hold 0.5 (a fit
# with no interval does not), the share of fits with a failed check and with no interval.
#
# It loads the source tree, not the installed package.

pkgload::load_all(quiet = TRUE, helpers = FALSE)
ns <- asNamespace("peek")
stamp <- function() format(Sys.time(), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC")
cat("multiscale_samples\nstarted", stamp(), "\ncommit", system2("git", c("rev-parse", "HEAD"), stdout = TRUE), "\n")
cat(R.version.string, "\n")
machine <- get("recovery_machine", ns)()
for (k in names(machine)) cat(k, machine[[k]], "\n")
rule <- get("recovery_rule_multiscale", ns)
cat("rule:", paste(names(rule), rule, collapse = ", "), "\n")
bar <- get("recovery_bar", ns)
cat("bar:", paste(names(bar), bar, collapse = ", "), "\n\n")

psi <- 0.5
p <- 0.6
replicates <- 3
kind <- function(sites, samples, theta, n) {
  samples <- rep_len(samples, sites)
  r <- vapply(seq_len(n), function(seed) {
    set.seed(seed)
    y <- pk_sim_multiscale(sites, samples, replicates, psi = psi, theta = theta, p = p)
    fit <- pk_fit_multiscale(y, nsim = 0)
    e <- fit$estimates[fit$estimates$parameter == "psi", ]
    c(e$estimate, !is.na(e$lower) && e$lower <= psi && e$upper >= psi,
      any(!fit$diagnostics$pass, na.rm = TRUE), is.na(e$lower))
  }, numeric(4))
  shows <- 1 - (1 - p)^replicates
  data.frame(
    sites = sites, samples = paste(unique(samples), collapse = "/"), theta = theta,
    resampled = mean(samples > 1), site_detection = mean(1 - (1 - theta * shows)^samples), n = n,
    mean = mean(r[1, ]), mcse = stats::sd(r[1, ]) / sqrt(n),
    q05 = unname(stats::quantile(r[1, ], 0.05)), q95 = unname(stats::quantile(r[1, ], 0.95)),
    coverage = mean(r[2, ]), flagged = mean(r[3, ]), no_interval = mean(r[4, ])
  )
}
some <- function(several, sites) c(rep(3, several), rep(1, sites - several))
out <- do.call(rbind, c(
  # DNA in most samples: the cheap fits, 10,000 surveys a kind
  lapply(list(1, 2, 3, 5), function(k) kind(40, k, 0.6, 10000)),
  list(kind(35, 2, 0.6, 10000), kind(60, 2, 0.6, 10000)),
  list(kind(40, some(12, 40), 0.6, 2000), kind(40, some(20, 40), 0.6, 2000), kind(100, some(30, 100), 0.6, 2000)),
  # DNA in few samples: the search is slower, 2,000 surveys a kind
  lapply(list(2, 3, 5), function(k) kind(40, k, 0.3, 2000)),
  list(kind(40, some(12, 40), 0.3, 2000), kind(40, some(20, 40), 0.3, 2000), kind(100, some(30, 100), 0.3, 2000))
))
print(format(out, digits = 3), row.names = FALSE)
cat("\nfinished", stamp(), "\n")
