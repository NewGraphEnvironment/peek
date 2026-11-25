# Findings — Backlog move 3: Multi-scale occupancy and the shared fit code (#68)

## Issue context

**If we do it:** multi-scale occupancy's open questions are settled in one branch that pays its logged run and the mutation table once: the remedy for a polynomial far from zero, where the rule's floor on site detection sits, what sites that share water cost, and one check of a formula's terms shared with occupancy. **If we never do:** each is paid for separately, and `check_terms()` stays copied inline in occupancy.

Move 3 of `planning/backlog.md`. Run `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 3, and places it nowhere in `planning/backlog.md`.

## Batch 3: multi-scale occupancy and the shared fit code

**Why here:** #44 changes occupancy's and multi-scale's sources, #40 (if its second option) and #49 change multi-scale's, so both logged runs, the samples measurement and the table are made once for all four. #50 is a measurement through the same harness.

**Touches:** `R/pk_fit_multiscale.R`, `R/pk_fit_occupancy.R`, `R/utils.R`, `R/recovery-multiscale.R`, `data-raw/multiscale_samples.R`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `vignettes/multiscale.Rmd`, `inst/vignette-data/`

**At the gate:** #40's remedy (documentation, or centring inside the search); #49's whether and where; #50's outcome (a hard case, a sample-check row, or a paragraph).

| issue | title |
|---|---|
| #44 | Share one check of a formula's terms between the fit functions |
| #40 | A polynomial of a covariate far from zero costs a multi-scale fit its standard errors, and nothing names the remedy |
| #49 | At its floor on site detection, the rule for a standard multi-scale design is below where the bar holds |
| #50 | Measure what sites that share water do to a multi-scale fit |

## Decisions

- **This move's pull request owes the alignment check on two files** (#69's plan review, 2026-11-25). #69 reads multi-scale occupancy against the two books in `research/bayesian_alignment_multiscale.md`, whose rows the check holds to lines of `R/pk_fit_multiscale.R` and `R/recovery-multiscale.R` and to values of `recovery_rule_multiscale`. #44 moves `check_terms()` out of that file, #49 may change a value of the rule, and this move's logged run rewrites the numbers the file quotes. Whichever of the two pull requests merges second runs `Rscript data-raw/bayesian_alignment_check.R` after merging `main`, renumbers the lines that moved and reads again each row whose anchor or number changed.

## At the plan gate (2026-11-25)

- `R/utils.R` is in every model's `recovery_sources` (`R/recovery.R`), so #44's move changes all five digests, not occupancy's alone as #44's body says. #14's branch re-ran all five logged runs, `multiscale_samples`, `overlap_smoothing`, `overlap_interval` and `richness_range` side by side on the M4 Max in about 42 minutes (logs `data-raw/logs/*/20261123_i14_*`).
- Centring and scaling each design column (#40's option 2 as worded) leaves the correlation between columns unchanged: for x ~ N(30, 1), x and x^2 correlate at about 0.9997 either way. `poly()` and centring the covariate before squaring work because they change the columns themselves. Searching on the QR form of the design is the general version of the same fix.
- `poly(x, 2)` and `x + I(x^2)` span the same column space, so their maximum log-likelihoods are equal: an oracle for whether a search reached the top.
- `long_weak` (60 sites, 12 samples, theta 0.15) is the standard design lowest on site detection, at 0.836; it meets the bar. A floor raised above that moves it outside the rule.
- `pk_sim_multiscale()` draws z inside itself, so #50's paired surveys are drawn by their script (psi by site and theta as a matrix are accepted, but the joint draw of a pair is not).
- Mutation rows on the term refusals: `offset-accepted`, `bar-accepted` (`data-raw/recovery_mutate.R` ~L494) and `ms-offset-accepted`, `ms-bar-accepted` (~L1226).

## Probes for the plan review (2026-11-25)

Run before Phase 1 by the session that resumed the baseline, on this checkout at `e5b37b9`
(the code of `origin/main` `d13a138`), on the Apple M4 Max, with `Rscript <file>` from a
scratch directory. `<checkout>` stands for the checkout's path, which the scripts as run had
in full. They are the evidence for `review-plan.md`, not the measurements of Phases 2 and 3:
2,000 surveys a kind where the gate asks for 10,000, and a seed of their own.

### The QR search on #40's 120 surveys

```r
# Probe for #40's rule (plan review, not the Phase 2 prototype): does a search on a QR form of
# each design reach poly(x, 2)'s log-likelihood on the issue's 120 surveys?
suppressMessages(pkgload::load_all("<checkout>", quiet = TRUE))
qr_form <- function(x, rows) {
  if (ncol(x) == 1) return(list(x = x, r = diag(1)))
  q <- qr(x[rows, , drop = FALSE])
  n <- sum(rows)
  r <- qr.R(q) / sqrt(n)
  s <- sign(diag(r)); s[s == 0] <- 1
  r <- r * s
  out <- x
  out[rows, ] <- t(t(qr.Q(q)) * s) * sqrt(n)
  list(x = out, r = r)
}
search <- function(d, lay, qr_on) {
  rows <- list(psi = rep(TRUE, nrow(d$psi$x)), theta = as.vector(lay$taken), p = as.vector(lay$run))
  dd <- d; rr <- list()
  for (k in c("psi", "theta", "p")) {
    f <- if (qr_on) qr_form(d[[k]]$x, rows[[k]]) else list(x = d[[k]]$x, r = diag(ncol(d[[k]]$x)))
    dd[[k]]$x <- f$x; rr[[k]] <- f$r
  }
  start_b <- multiscale_start(d, lay)
  start_g <- unlist(lapply(c("psi", "theta", "p"), function(k) drop(rr[[k]] %*% start_b[d$index[[k]]])))
  run <- function(s) stats::optim(s, multiscale_nll, multiscale_gradient, d = dd, layout = lay, method = "BFGS",
                                  hessian = TRUE, control = list(maxit = 1000, reltol = 1e-12))
  a <- run(rep(0, length(start_b))); b <- run(start_g)
  eig <- function(m) min(eigen((m$hessian + t(m$hessian)) / 2, symmetric = TRUE, only.values = TRUE)$values)
  c(zero = -a$value, data = -b$value, code_zero = a$convergence, code_data = b$convergence, eig_zero = eig(a),
    grad = max(abs(multiscale_gradient(a$par, dd, lay))))
}
par_lapply <- function(x, f) {
  cl <- parallel::makeCluster(8)
  on.exit(parallel::stopCluster(cl))
  parallel::clusterEvalQ(cl, suppressMessages(pkgload::load_all("<checkout>", quiet = TRUE)))
  parallel::clusterExport(cl, setdiff(ls(globalenv()), "par_lapply"), envir = globalenv())
  parallel::parLapply(cl, x, f)
}
out <- do.call(rbind, par_lapply(1:120, function(seed) {
  set.seed(seed)
  x <- rnorm(150, 30, 1)
  y <- pk_sim_multiscale(150, 3, 3, psi = plogis(1.5 * (x - 30)), theta = 0.6, p = 0.6)
  site <- data.frame(x = x)
  fp <- pk_fit_multiscale(y, psi = ~ poly(x, 2), site = site, nsim = 0)
  poly_ok <- !any(!is.na(fp$diagnostics$pass) & !fp$diagnostics$pass)
  d <- multiscale_data(y, ~ x + I(x^2), ~1, ~1, site, NULL, NULL)
  lay <- multiscale_layout(d$y)
  raw <- search(d, lay, FALSE); q <- search(d, lay, TRUE)
  data.frame(seed = seed, poly = fp$loglik, poly_ok = poly_ok, raw = max(raw[1:2]), qr_zero = q[["zero"]],
             qr_data = q[["data"]], qr_code = q[["code_zero"]], qr_eig = q[["eig_zero"]], qr_grad = q[["grad"]])
}))
out$gap <- out$poly - out$qr_zero
cat("poly fits with no failed check:", sum(out$poly_ok), "of", nrow(out), "\n")
ok <- out[out$poly_ok, ]
cat("among those, poly - qr(zero start): max", format(max(ok$gap)), "min", format(min(ok$gap)), "; > 1e-6 in", sum(ok$gap > 1e-6), "\n")
cat("all 120: poly - qr(zero): max", format(max(out$gap)), "; > 1e-6 in", sum(out$gap > 1e-6), "; qr above poly by > 1e-6 in", sum(out$gap < -1e-6), "\n")
cat("qr two starts more than 1e-3 apart:", sum(abs(out$qr_zero - out$qr_data) > 1e-3), "; more than 1e-6:", sum(abs(out$qr_zero - out$qr_data) > 1e-6), "\n")
cat("qr code != 0:", sum(out$qr_code != 0), "; qr smallest eigenvalue <= 1e-6 in", sum(out$qr_eig <= 1e-6), "\n")
cat("raw (better of two) short of poly by > 1e-3 in", sum(out$poly - out$raw > 1e-3), "\n")
print(out[order(-out$gap)[1:8], ], digits = 10)
saveRDS(out, "probe40.rds")
```

```
poly fits with no failed check: 101 of 120 
among those, poly - qr(zero start): max 8.774464e-09 min -5.976955e-08 ; > 1e-6 in 0 
all 120: poly - qr(zero): max 8.774464e-09 ; > 1e-6 in 0 ; qr above poly by > 1e-6 in 0 
qr two starts more than 1e-3 apart: 0 ; more than 1e-6: 0 
qr code != 0: 0 ; qr smallest eigenvalue <= 1e-6 in 0 
raw (better of two) short of poly by > 1e-3 in 26 
   seed         poly poly_ok          raw      qr_zero      qr_data qr_code
61   61 -475.9967620    TRUE -475.9967702 -475.9967620 -475.9967620       0
90   90 -384.8185684    TRUE -384.8186065 -384.8185684 -384.8185684       0
56   56 -454.3486106    TRUE -454.3486156 -454.3486106 -454.3486106       0
85   85 -383.2503808    TRUE -383.2503905 -383.2503808 -383.2503808       0
63   63 -462.9171544    TRUE -462.9174876 -462.9171544 -462.9171544       0
4     4 -466.0738842    TRUE -466.0739171 -466.0738842 -466.0738842       0
1     1 -450.7109952    TRUE -450.7110001 -450.7109952 -450.7109952       0
46   46 -467.5097899    TRUE -467.5097960 -467.5097899 -467.5097899       0
         qr_eig         qr_grad             gap
61 10.036894344 1.056029874e-03 8.774463822e-09
90  4.844687161 4.148777129e-04 1.289208740e-09
56  4.443081550 3.832656891e-04 6.988329915e-10
85  7.767996275 1.138694520e-04 5.824745131e-10
63  3.345938988 1.884712331e-04 3.536797522e-10
4  10.140088769 3.674431221e-04 3.338413990e-10
1   7.234802937 1.691824047e-04 2.900151230e-10
46  8.582521788 7.430565958e-05 2.117985787e-10
rc=0
Wed Nov 25 16:48:02 UTC 2026
```

`gap` is `poly`'s log-likelihood less the QR search's from the start of zeros. The smallest
`gap` over all 120 is -3.56e-07 (the QR search ahead), the largest gap between the two QR
starts 7.99e-09, the smallest `qr_eig` 0.554, and today's fit is short of `poly` by more than
1e-6 in 113 and by up to 1.81 (read from `probe40.rds`).

### #49, off the grid's line

```r
# Probe for #49's rule (plan review): at a site detection near where the floor may land, is the
# grid's line (two samples a site, psi 0.5) the worst survey the rule allows?
suppressMessages(pkgload::load_all("<checkout>", quiet = TRUE))
shows <- 1 - 0.4^3
theta_for <- function(d, samples) (1 - (1 - d)^(1 / samples)) / shows
kinds <- list()
for (d in c(0.90, 0.93, 0.96)) for (psi in c(0.3, 0.5, 0.7)) {
  kinds[[length(kinds) + 1]] <- list(label = sprintf("2 samples, d %.2f, psi %.1f", d, psi), sites = 35L,
                                     samples = rep(2L, 35), theta = theta_for(d, 2), psi = psi)
}
kinds[[length(kinds) + 1]] <- list(label = "12 samples, d 0.90, psi 0.5", sites = 35L, samples = rep(12L, 35),
                                   theta = theta_for(0.90, 12), psi = 0.5)
kinds[[length(kinds) + 1]] <- list(label = "12 samples, d 0.93, psi 0.5", sites = 35L, samples = rep(12L, 35),
                                   theta = theta_for(0.93, 12), psi = 0.5)
kinds[[length(kinds) + 1]] <- list(label = "half 1, half 3 samples, theta 0.9, psi 0.5", sites = 40L,
                                   samples = rep(c(1L, 3L), 20), theta = 0.9, psi = 0.5)
run_kind <- function(k) {
  design <- list(
    kind = "hard", facts = k, description = "",
    simulate = function() pk_sim_multiscale(k$sites, k$samples, 3L, psi = k$psi, theta = k$theta, p = 0.6),
    fit = function(sim) pk_fit_multiscale(sim, nsim = 0),
    targets = function(fit, sim) cbind(data.frame(parameter = c("psi", "theta", "p"), truth = c(k$psi, k$theta, 0.6)),
                                       fit$estimates[c("estimate", "lower", "upper")]),
    states = states_multiscale
  )
  r <- recovery_run("multiscale", design, reps = 2000, seed = 20261125)
  s <- r$summary; st <- r$states
  margin <- min((0.02 - abs(s$bias)) / s$mcse, (0.02 - abs(st$bias)) / st$mcse, (0.02 - abs(st$calibration)) / st$calibration_mcse)
  data.frame(kind = k$label, theta = round(k$theta, 3), detection = round(mean(1 - (1 - k$theta * shows)^k$samples), 3),
             psi_bias = s$bias[1], psi_mcse = s$mcse[1], site_bias = st$bias[1], site_cal = st$calibration[1],
             meets = all(recovery_meets_bar(s)) && all(recovery_states_meet(st)), margin = margin)
}
par_lapply <- function(x, f) {
  cl <- parallel::makeCluster(12)
  on.exit(parallel::stopCluster(cl))
  parallel::clusterEvalQ(cl, suppressMessages(pkgload::load_all("<checkout>", quiet = TRUE)))
  parallel::clusterExport(cl, setdiff(ls(globalenv()), "par_lapply"), envir = globalenv())
  parallel::parLapply(cl, x, f)
}
out <- do.call(rbind, par_lapply(kinds, run_kind))
print(format(out, digits = 3), row.names = FALSE)
saveRDS(out, "probe49.rds")
```

```
                                       kind theta detection  psi_bias psi_mcse
                 2 samples, d 0.90, psi 0.3 0.731     0.900  0.023411  0.00264
                 2 samples, d 0.90, psi 0.5 0.731     0.900  0.014881  0.00246
                 2 samples, d 0.90, psi 0.7 0.731     0.900  0.014230  0.00241
                 2 samples, d 0.93, psi 0.3 0.786     0.930  0.015041  0.00228
                 2 samples, d 0.93, psi 0.5 0.786     0.930  0.008660  0.00224
                 2 samples, d 0.93, psi 0.7 0.786     0.930  0.009382  0.00216
                 2 samples, d 0.96, psi 0.3 0.855     0.960  0.006931  0.00193
                 2 samples, d 0.96, psi 0.5 0.855     0.960  0.004795  0.00206
                 2 samples, d 0.96, psi 0.7 0.855     0.960  0.005893  0.00196
                12 samples, d 0.90, psi 0.5 0.187     0.900  0.005297  0.00224
                12 samples, d 0.93, psi 0.5 0.212     0.930  0.003634  0.00211
 half 1, half 3 samples, theta 0.9, psi 0.5 0.900     0.919 -0.000794  0.00199
 site_bias site_cal meets margin
   0.03340  0.03370 FALSE -5.073
   0.03591  0.03483 FALSE -5.963
   0.05532  0.05471 FALSE -8.584
   0.02277  0.02238 FALSE -1.428
   0.02479  0.02272 FALSE -2.455
   0.04086  0.03832 FALSE -6.644
   0.01138  0.01152 FALSE  3.695
   0.01454  0.01457 FALSE  3.600
   0.02577  0.02499 FALSE -2.743
   0.01925  0.01841  TRUE  0.472
   0.01390  0.01410  TRUE  3.528
   0.00587  0.00695 FALSE  8.276
rc=0
Wed Nov 25 16:49:20 UTC 2026
```

### #49, the gate's grid at a fifth of its size, and with three samples a site

```r
# Probe for #49's rule (plan review): the gate's grid at a fifth of its size, with what misses,
# and the same grid with three samples a site.
suppressMessages(pkgload::load_all("<checkout>", quiet = TRUE))
shows <- 1 - 0.4^3
theta_for <- function(d, samples) (1 - (1 - d)^(1 / samples)) / shows
kinds <- list()
for (samples in c(2L, 3L)) for (d in c(0.84, 0.87, 0.90, 0.93, 0.96)) for (sites in c(35L, 40L, 60L)) {
  kinds[[length(kinds) + 1]] <- list(samples = samples, d = d, sites = sites, theta = theta_for(d, samples), psi = 0.5)
}
run_kind <- function(k) {
  design <- list(
    kind = "hard", facts = k, description = "",
    simulate = function() pk_sim_multiscale(k$sites, k$samples, 3L, psi = k$psi, theta = k$theta, p = 0.6),
    fit = function(sim) pk_fit_multiscale(sim, nsim = 0),
    targets = function(fit, sim) cbind(data.frame(parameter = c("psi", "theta", "p"), truth = c(k$psi, k$theta, 0.6)),
                                       fit$estimates[c("estimate", "lower", "upper")]),
    states = states_multiscale
  )
  r <- recovery_run("multiscale", design, reps = 2000, seed = 20261125)
  s <- r$summary; st <- r$states
  margin <- min((0.02 - abs(s$bias)) / s$mcse, (0.02 - abs(st$bias)) / st$mcse, (0.02 - abs(st$calibration)) / st$calibration_mcse)
  flag <- function(k) { v <- r$flags$share[r$flags$check == k]; if (length(v)) v else 0 }
  data.frame(samples = k$samples, d = k$d, sites = k$sites, theta = round(k$theta, 3),
             psi_bias = s$bias[1], cov_psi = s$coverage[1], cov_theta = s$coverage[2], cov_p = s$coverage[3],
             site_bias = st$bias[1], site_cov = st$coverage[1], sample_cov = st$coverage[2],
             bnd_theta = flag("boundary: theta"), any = flag("any"),
             meets = all(recovery_meets_bar(s)) && all(recovery_states_meet(st)), margin = margin)
}
par_lapply <- function(x, f) {
  cl <- parallel::makeCluster(12)
  on.exit(parallel::stopCluster(cl))
  parallel::clusterEvalQ(cl, suppressMessages(pkgload::load_all("<checkout>", quiet = TRUE)))
  parallel::clusterExport(cl, setdiff(ls(globalenv()), "par_lapply"), envir = globalenv())
  parallel::parLapplyLB(cl, x, f)
}
out <- do.call(rbind, par_lapply(kinds, run_kind))
options(width = 200)
print(format(out, digits = 3), row.names = FALSE)
saveRDS(out, "probe49b.rds")
```

```
 samples    d sites theta psi_bias cov_psi cov_theta cov_p site_bias site_cov sample_cov bnd_theta    any meets margin
       2 0.84    35 0.641 0.024840   0.961     0.975 0.957   0.05523    0.970      0.946    0.0035 0.0165 FALSE -8.643
       2 0.84    40 0.641 0.024651   0.962     0.981 0.951   0.05222    0.975      0.948    0.0015 0.0080 FALSE -8.790
       2 0.84    60 0.641 0.015115   0.971     0.974 0.954   0.03153    0.979      0.957    0.0000 0.0010 FALSE -4.708
       2 0.87    35 0.683 0.020229   0.971     0.975 0.960   0.04678    0.974      0.951    0.0045 0.0110 FALSE -7.861
       2 0.87    40 0.683 0.018069   0.965     0.971 0.952   0.04146    0.978      0.946    0.0020 0.0050 FALSE -7.050
       2 0.87    60 0.683 0.011062   0.967     0.972 0.953   0.02469    0.976      0.954    0.0000 0.0005 FALSE -2.599
       2 0.90    35 0.731 0.014881   0.969     0.969 0.961   0.03591    0.983      0.946    0.0090 0.0125 FALSE -5.963
       2 0.90    40 0.731 0.011959   0.964     0.969 0.951   0.02998    0.981      0.943    0.0065 0.0080 FALSE -4.253
       2 0.90    60 0.731 0.008558   0.969     0.974 0.954   0.01949    0.974      0.955    0.0020 0.0020 FALSE -0.830
       2 0.93    35 0.786 0.008660   0.964     0.948 0.957   0.02479    0.972      0.934    0.0245 0.0250 FALSE -2.455
       2 0.93    40 0.786 0.008976   0.959     0.945 0.948   0.02304    0.977      0.938    0.0145 0.0145 FALSE -1.684
       2 0.93    60 0.786 0.005813   0.960     0.963 0.960   0.01421    0.963      0.951    0.0050 0.0050  TRUE  2.263
       2 0.96    35 0.855 0.004795   0.960     0.897 0.954   0.01454    0.914      0.888    0.0690 0.0690 FALSE  3.600
       2 0.96    40 0.855 0.004121   0.954     0.908 0.946   0.01282    0.926      0.900    0.0550 0.0550 FALSE  5.296
       2 0.96    60 0.855 0.002703   0.951     0.938 0.954   0.00815    0.948      0.937    0.0215 0.0215  TRUE  9.349
       3 0.84    35 0.488 0.024162   0.971     0.965 0.951   0.04832    0.973      0.951    0.0000 0.0040 FALSE -8.472
       3 0.84    40 0.488 0.012880   0.969     0.960 0.959   0.03456    0.972      0.951    0.0000 0.0025 FALSE -5.052
       3 0.84    60 0.488 0.010477   0.966     0.956 0.958   0.02312    0.974      0.963    0.0000 0.0005 FALSE -2.029
       3 0.87    35 0.527 0.016709   0.969     0.971 0.941   0.03556    0.982      0.953    0.0000 0.0010 FALSE -5.854
       3 0.87    40 0.527 0.008167   0.969     0.965 0.955   0.02454    0.978      0.955    0.0000 0.0005 FALSE -2.010
       3 0.87    60 0.527 0.006033   0.967     0.955 0.952   0.01741    0.976      0.952    0.0000 0.0000  TRUE  1.519
       3 0.90    35 0.572 0.012376   0.967     0.974 0.942   0.02746    0.986      0.956    0.0000 0.0000 FALSE -3.626
       3 0.90    40 0.572 0.006228   0.966     0.966 0.953   0.02006    0.981      0.952    0.0000 0.0000 FALSE -0.266
       3 0.90    60 0.572 0.002980   0.966     0.962 0.956   0.01182    0.969      0.954    0.0000 0.0000  TRUE  5.182
       3 0.93    35 0.628 0.007854   0.963     0.966 0.950   0.01897    0.974      0.953    0.0000 0.0000  TRUE  0.706
       3 0.93    40 0.628 0.002842   0.967     0.972 0.957   0.01401    0.970      0.955    0.0000 0.0000  TRUE  3.470
       3 0.93    60 0.628 0.002507   0.960     0.966 0.953   0.00956    0.965      0.953    0.0000 0.0000  TRUE  7.163
       3 0.96    35 0.703 0.004718   0.961     0.973 0.947   0.01118    0.966      0.956    0.0010 0.0010  TRUE  6.517
       3 0.96    40 0.703 0.000984   0.951     0.967 0.960   0.00874    0.955      0.957    0.0005 0.0005  TRUE  9.086
       3 0.96    60 0.703 0.000572   0.959     0.970 0.949   0.00549    0.961      0.954    0.0000 0.0000  TRUE 12.879
rc=0
Wed Nov 25 16:51:47 UTC 2026
```

`margin` here is the samples script's: over the bias of psi, theta and p and the bias and
calibration of both states, and not over coverage. At a site detection of 0.96 with two
samples it is positive at 35 and 40 sites and the verdict is no, on the coverage of theta
(0.897, 0.908) and of the sample state (0.888, 0.900).

## Errors Encountered

| Error | Resolution |
|-------|------------|
