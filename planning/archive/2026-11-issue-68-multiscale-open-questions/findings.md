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

## Phase 2: the prototype for #40 (2026-11-25)

Run before any test or code of the search was written in the branch, on the Apple M4 Max. Two
trees: the branch at `803a1e9` ("today"), and a scratch clone of it with the search written into
`multiscale_core()` as "Decided in the plan review" has it ("qr"; the code that then became
`8ddc681`, where `design_search()` and `multiscale_keep()` are). `<checkout>` stands for the
branch's checkout.

**The gate's rule, applied.** Ship the search if, on the issue's 120 surveys, `~ x + I(x^2)`
reaches the log-likelihood of `poly(x, 2)` within 1e-6 on every survey where `poly`'s fit
fails no check, and every goccu oracle test passes.

- `poly(x, 2)` fails no check in 101 of the 120 surveys, under either tree.
- Against today's fit of `poly(x, 2)`, a search on `poly`'s own columns and so independent of
  the new one, the QR build's `~ x + I(x^2)` is short by more than 1e-6 in **0 of 101**: the
  largest shortfall is 8.8e-9 and the largest lead 6.0e-8 (3.6e-7 over all 120). Read
  one-sided, as the plan review settled, or two-sided, the rule is met.
- Against the QR build's own fit of `poly(x, 2)` the two agree to 1.4e-12, which shows less:
  both then run the same search.
- The whole of `test-pk_fit_multiscale.R`, with the tests of the checks, the fit object and
  the simulator, on the QR build: 114 tests, 723 expectations, 3 failed, 1 skipped (goccu at
  23 samples, skipped before too). The 3 are one test, "where the two starts stop at different
  places, the better one is kept". Every goccu test passes.

**So the search ships.**

What else it measured:

- **Today's fit** of `~ x + I(x^2)`: a failed check in 120 of 120 (`hessian` 120,
  `standard_errors` 120, `optimiser` 17), short of `poly` by more than 0.001 in 26 and by up to
  1.81. **The QR build's**: a failed check in 19, the same 19 surveys as its `poly` fit, none of
  them `hessian`, `standard_errors` or `optimiser`.
- **The two starts.** Today they end more than 0.001 apart in 46 of the 120 and the data's is
  kept in 21. On the QR build they end more than 1e-6 apart in 0 of the 120, and more than
  0.001 apart in 0 of 900 surveys of #11's six weak or unscaled settings (today: 1, an
  uncentred quadratic around 10). ~~No survey is known on which the second start matters.~~
  **Corrected 2026-11-25T17:55Z, by the first review round:** that was read off scans that
  were all away from a boundary. With DNA in nearly every sample the search from zero runs
  theta to 1 and stops short, and the data's start is kept: 46 of 600 surveys with theta from
  0.9 to 1 in the reviewer's scan (`review-round1.md`), 11 of them with no check failed. One
  is now a test (seed 1607: 6.2 higher in log-likelihood from the data, no check failed). So
  the second start earns its place, near theta's ceiling. The choice between the ends is
  `multiscale_keep()`, tested on its own and on that survey.
- **`predict()`** of `~ x + I(x^2)` against `poly(x, 2)`'s, at nine values of x, where `poly`
  fails no check: at most 2.5e-8 apart in the estimate and 3.7e-8 in a bound on the QR build,
  with the same rows blank in 101 of 101. Today: up to 0.23 apart, the same rows blank in 71.
- **Occupancy**, 150 sites, 5 visits, the same `x`, p 0.4, seeds 1 to 120:
  `pk_fit_occupancy(psi = ~ x + I(x^2))` ends lower in log-likelihood than `poly(x, 2)` by more
  than 0.001 in 119 of 120, by up to 5.96, and fails a check in 17. In the 89 surveys where
  neither fit fails a check it is short in all 89, by more than 0.1 in 66 and more than 1 in
  15 (median 0.38), and its fitted occupancy at x = 29, 30 or 31 differs from `poly`'s by more
  than 0.02 in 62 and more than 0.05 in 21 (largest 0.10). So in occupancy an uncentred
  quadratic stops short **with every check passing**, which is what #40 first said of
  multi-scale and was not true there. `?pk_fit_occupancy` now says to centre or use `poly()`;
  the search is a new issue naming move 3 (the plan review held it out of this pull request).

The prototype, run once on each tree (`Rscript prototype40.R <tree> <label>`):

```r
# The prototype for #40 (peek#68, Phase 2). Run once on each tree:
#   Rscript prototype40.R <tree> <label>
# <tree> is a checkout of the package: the branch as it is ("today"), or a clone with the QR
# search written into multiscale_core() ("qr"). Writes <label>.rds beside this script.
args <- commandArgs(TRUE)
tree <- args[1]; label <- args[2]
suppressMessages(pkgload::load_all(tree, quiet = TRUE))
par_lapply <- function(x, f) {
  cl <- parallel::makeCluster(10)
  on.exit(parallel::stopCluster(cl))
  parallel::clusterCall(cl, function(tree) suppressMessages(pkgload::load_all(tree, quiet = TRUE)), tree)
  parallel::clusterExport(cl, setdiff(ls(globalenv()), "par_lapply"), envir = globalenv())
  parallel::parLapplyLB(cl, x, f)
}
failed <- function(fit, check = NULL) {
  d <- fit$diagnostics
  bad <- !is.na(d$pass) & !d$pass
  if (is.null(check)) any(bad) else any(bad & d$check == check)
}
# where the search from each start ends, on this tree's search: the designs as they are, or,
# where the tree has it, each design's form for the search
both_ends <- function(d) {
  lay <- multiscale_layout(d$y)
  start <- multiscale_start(d, lay)
  searched <- d
  if (exists("design_search")) {
    rows <- list(psi = rep(TRUE, nrow(d$psi$x)), theta = as.vector(lay$taken), p = as.vector(lay$run))
    for (k in names(d$index)) {
      f <- design_search(d[[k]]$x, rows[[k]])
      searched[[k]]$x <- f$x
      if (!is.null(f$r)) start[d$index[[k]]] <- drop(f$r %*% start[d$index[[k]]])
    }
  }
  run <- function(s) tryCatch(stats::optim(s, multiscale_nll, multiscale_gradient, d = searched, layout = lay,
                                           method = "BFGS", control = list(maxit = 1000, reltol = 1e-12)),
                              error = function(e) list(value = NA_real_, convergence = -1L))
  a <- run(rep(0, length(start))); b <- run(start)
  c(zero = -a$value, data = -b$value, code_zero = a$convergence, code_data = b$convergence)
}
quadratic <- function(seed) {
  set.seed(seed)
  x <- rnorm(150, 30, 1)
  y <- pk_sim_multiscale(150, 3, 3, psi = plogis(1.5 * (x - 30)), theta = 0.6, p = 0.6)
  site <- data.frame(x = x)
  raw <- pk_fit_multiscale(y, psi = ~ x + I(x^2), site = site, nsim = 0)
  pol <- pk_fit_multiscale(y, psi = ~ poly(x, 2), site = site, nsim = 0)
  ends <- both_ends(multiscale_data(y, ~ x + I(x^2), ~1, ~1, site, NULL, NULL))
  at <- data.frame(x = seq(28, 32, by = 0.5))
  pr <- predict(raw, at, parameter = "psi"); pp <- predict(pol, at, parameter = "psi")
  gap <- function(k) suppressWarnings(max(abs(pr[[k]] - pp[[k]]), na.rm = TRUE))
  data.frame(
    seed = seed, raw = raw$loglik, poly = pol$loglik, raw_any = failed(raw), raw_optimiser = failed(raw, "optimiser"),
    raw_hessian = failed(raw, "hessian"), raw_se = failed(raw, "standard_errors"), poly_any = failed(pol),
    zero = ends[["zero"]], data = ends[["data"]], kept = raw$convergence$start,
    predict_estimate = gap("estimate"), predict_se = gap("se"), predict_lower = gap("lower"), predict_upper = gap("upper"),
    blank_same = identical(is.na(pr$lower), is.na(pp$lower))
  )
}
# #11's scan of weak or unscaled settings, 150 surveys each (planning/archive, issue 11, findings.md)
settings <- list(
  low_p = function() list(y = pk_sim_multiscale(40, 5, 3, psi = 0.5, theta = 0.6, p = 0.15)),
  very_weak = function() list(y = pk_sim_multiscale(60, 12, 2, psi = 0.5, theta = 0.05, p = 0.3)),
  quadratic_10 = function() { x <- rnorm(150, 10, 1); list(y = pk_sim_multiscale(150, 3, 3, psi = plogis(1.5 * (x - 10)), theta = 0.6, p = 0.6), psi = ~ x + I(x^2), site = data.frame(x = x)) },
  theta_ml = function() { ml <- matrix(runif(400, 500, 2000), 100, 4); list(y = pk_sim_multiscale(100, 4, 3, psi = 0.6, theta = plogis(-2 + 0.002 * ml), p = 0.6), theta = ~ml, sample = list(ml = ml)) },
  p_temp = function() { temp <- array(rnorm(1200, 300, 5), c(100, 4, 3)); list(y = pk_sim_multiscale(100, 4, 3, psi = 0.6, theta = 0.6, p = plogis(0.1 * (temp - 300))), p = ~temp, replicate = list(temp = temp)) },
  psi_high = function() list(y = pk_sim_multiscale(60, 4, 2, psi = 0.95, theta = 0.2, p = 0.2))
)
scan_one <- function(job) {
  set.seed(job$seed)
  a <- settings[[job$setting]]()
  full <- utils::modifyList(list(psi = ~1, theta = ~1, p = ~1, site = NULL, sample = NULL, replicate = NULL), a)
  d <- multiscale_data(full$y, full$psi, full$theta, full$p, full$site, full$sample, full$replicate)
  e <- both_ends(d)
  data.frame(setting = job$setting, seed = job$seed, zero = e[["zero"]], data = e[["data"]],
             code_zero = e[["code_zero"]], code_data = e[["code_data"]])
}
occupancy <- function(seed) {
  set.seed(seed)
  x <- rnorm(150, 30, 1)
  y <- pk_sim_occupancy(150, 5, psi = plogis(1.5 * (x - 30)), p = 0.4)
  site <- data.frame(x = x)
  raw <- pk_fit_occupancy(y, psi = ~ x + I(x^2), site = site, nsim = 0)
  pol <- pk_fit_occupancy(y, psi = ~ poly(x, 2), site = site, nsim = 0)
  data.frame(seed = seed, raw = raw$loglik, poly = pol$loglik, raw_any = failed(raw), raw_optimiser = failed(raw, "optimiser"),
             raw_hessian = failed(raw, "hessian"), raw_se = failed(raw, "standard_errors"), poly_any = failed(pol))
}
jobs <- unlist(lapply(names(settings), function(k) lapply(1:150, function(s) list(setting = k, seed = s))), recursive = FALSE)
out <- list(
  quadratic = do.call(rbind, par_lapply(1:120, quadratic)),
  scan = do.call(rbind, par_lapply(jobs, scan_one)),
  occupancy = do.call(rbind, par_lapply(1:120, occupancy))
)
saveRDS(out, paste0(label, ".rds"))

q <- out$quadratic
cat("==", label, "==\n")
cat("the quadratic, x ~ N(30, 1), 120 surveys\n")
cat("  poly(x, 2) fits that fail no check:", sum(!q$poly_any), "\n")
cat("  x + I(x^2) fits that fail a check:", sum(q$raw_any), "; hessian", sum(q$raw_hessian), "; standard_errors",
    sum(q$raw_se), "; optimiser", sum(q$raw_optimiser), "\n")
ok <- q[!q$poly_any, ]
short <- ok$poly - ok$raw
cat("  where poly fails no check: the fit short of poly by more than 1e-6 in", sum(short > 1e-6), "of", nrow(ok),
    "; largest shortfall", format(max(short)), "; largest lead", format(max(-short)), "\n")
cat("  every survey: short by more than 1e-6 in", sum(q$poly - q$raw > 1e-6), "; by more than 1e-3 in",
    sum(q$poly - q$raw > 1e-3), "; largest", format(max(q$poly - q$raw)), "\n")
cat("  the two starts end more than 1e-3 apart in", sum(abs(q$zero - q$data) > 1e-3), "; more than 1e-6 in",
    sum(abs(q$zero - q$data) > 1e-6), "; kept from the data in", sum(q$kept == "data"), "\n")
cat("  where poly fails no check, predict() of the two differs by at most: estimate", format(max(ok$predict_estimate)),
    "se", format(max(ok$predict_se)), "lower", format(max(ok$predict_lower)), "upper", format(max(ok$predict_upper)),
    "; the same rows with no interval in", sum(ok$blank_same), "of", nrow(ok), "\n")
cat("the scan, 150 surveys a setting: the two starts end more than 1e-3 apart in\n")
s <- out$scan
print(tapply(abs(s$zero - s$data) > 1e-3, s$setting, sum))
cat("  a search that raised an error:", sum(is.na(s$zero) | is.na(s$data)), "\n")
far <- s[which(abs(s$zero - s$data) > 1e-3), ]
if (nrow(far)) print(far[order(-abs(far$zero - far$data)), ][seq_len(min(8, nrow(far))), ], digits = 10)
o <- out$occupancy
cat("occupancy, 150 sites, 5 visits, x ~ N(30, 1), p 0.4, 120 surveys\n")
cat("  poly(x, 2) fits that fail no check:", sum(!o$poly_any), "\n")
cat("  x + I(x^2) fits that fail a check:", sum(o$raw_any), "; hessian", sum(o$raw_hessian), "; standard_errors",
    sum(o$raw_se), "; optimiser", sum(o$raw_optimiser), "\n")
cat("  short of poly by more than 1e-6 in", sum(o$poly - o$raw > 1e-6), "; by more than 1e-3 in",
    sum(o$poly - o$raw > 1e-3), "; largest", format(max(o$poly - o$raw)), "\n")
```

Today's tree:

```
== today ==
the quadratic, x ~ N(30, 1), 120 surveys
  poly(x, 2) fits that fail no check: 101 
  x + I(x^2) fits that fail a check: 120 ; hessian 120 ; standard_errors 120 ; optimiser 17 
  where poly fails no check: the fit short of poly by more than 1e-6 in 98 of 101 ; largest shortfall 1.814401 ; largest lead -1.432169e-07 
  every survey: short by more than 1e-6 in 116 ; by more than 1e-3 in 26 ; largest 1.814401 
  the two starts end more than 1e-3 apart in 46 ; more than 1e-6 in 116 ; kept from the data in 21 
  where poly fails no check, predict() of the two differs by at most: estimate 0.2326093 se 0.2179935 lower 0.6302154 upper 0.4849315 ; the same rows with no interval in 71 of 101 
the scan, 150 surveys a setting: the two starts end more than 1e-3 apart in
       low_p       p_temp     psi_high quadratic_10     theta_ml    very_weak 
           0            0            0            1            0            0 
  a search that raised an error: 0 
         setting seed        zero        data code_zero code_data
393 quadratic_10   93 -495.306141 -495.303921         0         0
occupancy, 150 sites, 5 visits, x ~ N(30, 1), p 0.4, 120 surveys
  poly(x, 2) fits that fail no check: 103 
  x + I(x^2) fits that fail a check: 17 ; hessian 14 ; standard_errors 13 ; optimiser 2 
  short of poly by more than 1e-6 in 120 ; by more than 1e-3 in 119 ; largest 5.960689 
rc=0
```

The QR build:

```
== qr2 ==
the quadratic, x ~ N(30, 1), 120 surveys
  poly(x, 2) fits that fail no check: 101 
  x + I(x^2) fits that fail a check: 19 ; hessian 0 ; standard_errors 0 ; optimiser 0 
  where poly fails no check: the fit short of poly by more than 1e-6 in 0 of 101 ; largest shortfall 6.82121e-13 ; largest lead 1.364242e-12 
  every survey: short by more than 1e-6 in 0 ; by more than 1e-3 in 0 ; largest 6.82121e-13 
  the two starts end more than 1e-3 apart in 0 ; more than 1e-6 in 0 ; kept from the data in 0 
  where poly fails no check, predict() of the two differs by at most: estimate 2.475062e-08 se 1.085052e-08 lower 3.656252e-08 upper 2.764806e-08 ; the same rows with no interval in 101 of 101 
the scan, 150 surveys a setting: the two starts end more than 1e-3 apart in
       low_p       p_temp     psi_high quadratic_10     theta_ml    very_weak 
           0            0            0            0            0            0 
  a search that raised an error: 0 
occupancy, 150 sites, 5 visits, x ~ N(30, 1), p 0.4, 120 surveys
  poly(x, 2) fits that fail no check: 103 
  x + I(x^2) fits that fail a check: 17 ; hessian 14 ; standard_errors 13 ; optimiser 2 
  short of poly by more than 1e-6 in 120 ; by more than 1e-3 in 119 ; largest 5.960689
```

The QR build's `~ x + I(x^2)` against today's `poly(x, 2)` (`cross.R`, from the two `.rds`):

```
the QR build's x + I(x^2) against today's poly(x, 2), an independent search
  today's poly fits that fail no check: 101 
  among them, short by more than 1e-6 in 0 ; largest shortfall 8.77418e-09 ; largest lead 5.976926e-08 
  every survey: short by more than 1e-6 in 0 ; largest shortfall 8.77418e-09 ; largest lead 3.557141e-07 
  the QR build's poly against today's poly: largest difference 3.55714e-07 
  the QR build's x + I(x^2) fits that fail a check: 19 ; its poly fits that do: 19 ; the same surveys: TRUE
```

Occupancy, further (`occ.R`, on the branch's tree):

```r
# How far occupancy's estimates are from the top with an uncentred quadratic (peek#68, Phase 2)
suppressMessages(pkgload::load_all("<checkout>", quiet = TRUE))
out <- do.call(rbind, lapply(1:120, function(seed) {
  set.seed(seed)
  x <- rnorm(150, 30, 1)
  y <- pk_sim_occupancy(150, 5, psi = plogis(1.5 * (x - 30)), p = 0.4)
  site <- data.frame(x = x)
  raw <- pk_fit_occupancy(y, psi = ~ x + I(x^2), site = site, nsim = 0)
  pol <- pk_fit_occupancy(y, psi = ~ poly(x, 2), site = site, nsim = 0)
  at <- data.frame(x = c(29, 30, 31))
  pr <- predict(raw, at, parameter = "psi"); pp <- predict(pol, at, parameter = "psi")
  bad <- function(f) any(!is.na(f$diagnostics$pass) & !f$diagnostics$pass)
  data.frame(seed = seed, gap = pol$loglik - raw$loglik, raw_bad = bad(raw), pol_bad = bad(pol),
             psi_diff = max(abs(pr$estimate - pp$estimate)), raw_start = raw$convergence$start,
             headline = abs(raw$estimates$estimate[1] - pol$estimates$estimate[1]))
}))
clean <- out[!out$raw_bad & !out$pol_bad, ]
cat("both fits fail no check in", nrow(clean), "of 120\n")
cat("  among them: x + I(x^2) short of poly's log-likelihood by more than 0.001 in", sum(clean$gap > 1e-3),
    "; by more than 0.1 in", sum(clean$gap > 0.1), "; by more than 1 in", sum(clean$gap > 1), "; median", format(median(clean$gap)), "; largest", format(max(clean$gap)), "\n")
cat("  fitted occupancy at x = 29, 30, 31 differs between the two by more than 0.02 in", sum(clean$psi_diff > 0.02),
    "; by more than 0.05 in", sum(clean$psi_diff > 0.05), "; median", format(median(clean$psi_diff)), "; largest", format(max(clean$psi_diff)), "\n")
print(quantile(clean$gap, c(0.1, 0.25, 0.5, 0.75, 0.9)))
saveRDS(out, "occ.rds")
```

```
x + I(x^2) fits that fail a check: 17 ; poly fits that do: 17 ; either: 31 
every survey: short of poly by more than 0.001 in 119 of 120
both fits fail no check in 89 of 120
  among them: x + I(x^2) short of poly's log-likelihood by more than 0.001 in 89 ; by more than 0.1 in 66 ; by more than 1 in 15 ; median 0.3789507 ; largest 5.960689 
  fitted occupancy at x = 29, 30, 31 differs between the two by more than 0.02 in 62 ; by more than 0.05 in 21 ; median 0.02960624 ; largest 0.09956445 
       10%        25%        50%        75%        90% 
0.03378656 0.09041393 0.37895068 0.78060562 1.55395874
```

**How far inside the new tests' tolerances the QR build sits** (`measure_tests.R`, seeds 30 and
71 of the quadratic, and the well-conditioned survey of the third test): the log-likelihood
within 6.0e-8 of the top against the 1e-6 asserted; the search as written short of the top by
0.47 and 0.56 from its worse start against the 0.2 asserted; the log-likelihood of the
coefficients returned within 4.0e-13 against 1e-8; `predict()`, the estimates and the site
states within 1.1e-8 (relative) against 1e-6; coefficients, covariance and the Hessian's
relation within 2.2e-7 against 1e-5 and 1e-4.

**Mutation rows by id, at `8ddc681`:** 17 of 17 noticed (the four on the choice between
ends, ten on the form, and the three on the data's start, whose file changed around them).
Phase 1's four at `803a1e9`: 4 of 4.

## Phase 3: the floor on site detection, measured (2026-11-25)

The evidence run of `data-raw/multiscale_samples.R`, 10,000 surveys a kind, in a clean clone of
the branch at `8429ed8` on the Apple M4 Max, 17:27Z to 18:05Z (37 minutes, with two reviewers
running tests beside it). Log: `data-raw/logs/multiscale_samples/20261125_i68_*`. The rule's
floor in the package was still 0.8 when it ran.

```
the floor on site detection, by the rule: 2 samples a site, a margin of 2 Monte Carlo errors
 detection sites meets  margin inside
      0.84    35 FALSE -19.468  FALSE
      0.84    40 FALSE -17.713  FALSE
      0.84    60 FALSE  -9.434  FALSE
      0.87    35 FALSE -15.452  FALSE
      0.87    40 FALSE -14.071  FALSE
      0.87    60 FALSE  -4.365  FALSE
      0.90    35 FALSE -10.840  FALSE
      0.90    40 FALSE  -9.363  FALSE
      0.90    60  TRUE   2.083   TRUE
      0.93    35 FALSE  -4.090  FALSE
      0.93    40 FALSE  -0.771  FALSE
      0.93    60  TRUE  10.172   TRUE
      0.96    35 FALSE  -2.991  FALSE
      0.96    40  TRUE   0.788  FALSE
      0.96    60  TRUE  13.135   TRUE
floor 0.96, by the fallback: no value of the grid qualifies

the same rule read on 3 samples a site, which sets nothing
 detection sites meets  margin inside
      0.84    35 FALSE -16.094  FALSE
      0.84    40 FALSE -14.475  FALSE
      0.84    60 FALSE  -2.938  FALSE
      0.87    35 FALSE -11.776  FALSE
      0.87    40 FALSE  -9.473  FALSE
      0.87    60  TRUE   0.676  FALSE
      0.90    35 FALSE  -6.621  FALSE
      0.90    40 FALSE  -2.573  FALSE
      0.90    60  TRUE   7.175   TRUE
      0.93    35  TRUE   3.331   TRUE
      0.93    40  TRUE   5.866   TRUE
      0.93    60  TRUE  16.735   TRUE
      0.96    35  TRUE  17.258   TRUE
      0.96    40  TRUE  18.638   TRUE
      0.96    60  TRUE  24.184   TRUE
floor 0.93
the rule's floor in the package as it ran: 0.8
```

**The rule's answer: 0.96, by the fallback.** No value of the gate's grid qualifies with two
samples a site. Up to 0.93 a survey of 35 or 40 sites misses on the site state (its bias or its
calibration, 0.020 to 0.055 against 0.02). At 0.96, where theta is 0.855:

| sites | meets | margin | the number nearest its line |
|---|---|---|---|
| 35 | no | -3.0 | the sample state's coverage, 0.891 against 0.90; theta's is 0.896 |
| 40 | yes | +0.8 | the sample state's coverage, 0.902 |
| 60 | yes | +13.1 | the sample state's coverage, 0.931 |

At 35 and 40 sites 7.0% and 5.9% of fits fail a check there (theta at its boundary), and those
fits report no interval. So at the floor the rule now has, a survey of two samples a site and
35 sites still misses what a standard design is held to, on coverage, and one of 40 sites
meets it narrowly. That is the gate's own fallback, followed as written: "If no grid value
qualifies, the floor goes to 0.96 and the owner is told."

**What was not taken.** Read on three samples a site the same rule gives **0.93**, with room:
margins of 3.3, 5.9 and 16.7 Monte Carlo errors at 35, 40 and 60 sites, and 17 or more at 0.96.
A rule that asked for three samples at a site and a site detection of 0.93 would name only
surveys measured to meet the bars with room on this grid. The gate kept the rule's form (one
number, half the sites sampled twice or more), so that is for the owner, and is not done here.

**A correction to the plan review.** `review-plan.md` says the rule read on three samples a
site "also gives 0.96". That was the probe at 2,000 surveys, where 0.93 at 35 sites had a
margin of 0.7. At 10,000 it is 3.3, and the reading is 0.93.

**Applied.** `recovery_rule_multiscale[["detected"]]` is 0.96. `long_weak` (60 sites, 12
samples, theta 0.15: a site detection of 0.836) is outside the rule and is a hard case. On its
live run of 1,000 surveys (seed 20261115) it meets the bars: psi +0.0074 (Monte Carlo error
0.0026), theta +0.0008, p -0.0014, coverage 0.954 to 0.966, no fit with a failed check; the
site state +0.0155 (0.0023) with calibration +0.0164 (0.0030) and coverage 0.968; the sample
state +0.0004. Its test asserts the estimates meet the bar and the site state runs high and
under 0.03 (6 errors from the measurement on each side), not that the site state meets its
rule, which it does by 2 errors. The other four standard designs stay inside the rule (the
test reads each against it).

The dry run of the script at 200 surveys a kind in a scratch clone took 33 seconds and showed
the table and both readings whole before the long run. The ten rows on the rule: 10 of 10
noticed by id at `8429ed8`, about 2 seconds each.

## Phase 4: the script for sites that share water (2026-11-25)

`data-raw/multiscale_shared.R`, tried at 300 surveys a kind in a scratch clone (6 seconds):
with the states of a pair correlated at 0, 0.25, 0.5, 0.75 and 1 the coverage of occupancy was
0.950, 0.940, 0.893, 0.893 and 0.870 with its bias within 0.007; with DNA carried at 0.25, 0.5
and 1 of theta occupancy averaged 0.570, 0.604 and 0.619 where the species is at 0.5, and 12%,
17% and 20% of the sites with a positive did not hold the species. Those are 300 surveys: the
numbers the article quotes are the logged run's.

Shown red by hand in that clone: with `# touched` appended to `R/utils.R` the script stops
with "commit the changes to R, DESCRIPTION, NAMESPACE, data, data-raw/multiscale_shared.R
first"; with the upper site drawn at psi + 0.2 it stops with "the control, pairs with
independent states and no carried DNA, misses what a standard design is held to".

## The first review round (2026-11-25)

Two reviewers at `a535dde`, 17:29Z to 17:53Z (`review-round1.md`, `review-round1b.md`). No
bug; six fragile findings, each reproduced or planted before it was fixed in `61d8391`:

- the sentence that no survey has the two starts end apart was false (a survey with theta
  near 1 is now a test);
- the rows each design's form is scaled by had no test (the Hessian test's survey is now
  sparse, with a covariate on each part, and two rows plant the defect);
- the help said units never change the fit (true with an intercept; three kinds of formula
  are searched as written, and the help names them);
- "meets exactly where the margin is positive" was strict in both scripts and both bundle
  tests where the bar reads at or inside its line;
- `qr()`'s tolerance takes a covariate whose spread is a tiny share of its distance from zero,
  with its square, as dependent columns (now in the help; the fit fails loudly there);
- the samples log README described the script as it was (rewritten with the evidence log).

Rows run by id after the fixes: 8 of 8 noticed, `ms-one-start` and `ms-keep-ignored` now by the
fit of a real survey.

## Phase 6: the logged runs (2026-11-25)

Ten runs side by side on the Apple M4 Max, each in its own clone of the branch at `867fa09`,
19:20Z to 20:01Z (41 minutes; the samples script was the last to end): `recovery_run.R` for the
five models, `multiscale_samples.R`, `multiscale_shared.R`, `overlap_smoothing.R`,
`overlap_interval.R` and `richness_range.R`. The two scripts that make workers were given a
port each. Every run ended with status 0. Logs: `data-raw/logs/*/20261125_i68_*` (the samples
script's is `_02_`, the evidence run being the day's first). The first launch stopped at its
first checkout, before any run: the commit id was mistyped on its command line.

**What had to hold, and did** (each rebuilt bundle against the one before, by a script):

```
recovery_occupancy   identical but for commit, date and digest: TRUE; machine the same: TRUE ; digest moved: TRUE 
recovery_removal     identical but for commit, date and digest: TRUE; machine the same: TRUE ; digest moved: TRUE 
recovery_overlap     identical but for commit, date and digest: TRUE; machine the same: TRUE ; digest moved: TRUE 
recovery_richness    identical but for commit, date and digest: TRUE; machine the same: TRUE ; digest moved: TRUE 
smoothing_overlap    identical but for commit, date and digest: TRUE; machine the same: TRUE ; digest moved: TRUE 
interval_overlap     identical but for commit, date and digest: TRUE; machine the same: TRUE ; digest moved: TRUE 
range_richness       identical but for commit, date and digest: TRUE; machine the same: TRUE ; digest moved: TRUE 

multi-scale: parts of the bundle that differ: summary, states, starts, fingerprint, rule 
  summary  goby_like            numbers identical: TRUE
  summary  balanced             numbers identical: TRUE
  summary  theta_covariate      numbers identical: FALSE
  summary  long_weak            numbers identical: TRUE; kind standard -> hard
  summary  stop_after_positive  numbers identical: TRUE
  summary  one_sample           numbers identical: TRUE
  summary  theta_high           numbers identical: TRUE
  summary  low_p                numbers identical: TRUE
  flags    goby_like            numbers identical: TRUE
  flags    balanced             numbers identical: TRUE
  flags    theta_covariate      numbers identical: TRUE
  flags    long_weak            numbers identical: TRUE
  flags    stop_after_positive  numbers identical: TRUE
  flags    one_sample           numbers identical: TRUE
  flags    theta_high           numbers identical: TRUE
  flags    low_p                numbers identical: TRUE
  states   goby_like            numbers identical: TRUE
  states   balanced             numbers identical: TRUE
  states   theta_covariate      numbers identical: FALSE
  states   long_weak            numbers identical: TRUE; kind standard -> hard
  states   stop_after_positive  numbers identical: TRUE
  states   one_sample           numbers identical: TRUE
  states   theta_high           numbers identical: TRUE
  states   low_p                numbers identical: TRUE
   starts : designs before goby_like, balanced, theta_covariate, long_weak, stop_after_positive ; now goby_like, balanced, theta_covariate, stop_after_positive 
  starts   goby_like            numbers identical: TRUE
  starts   balanced             numbers identical: TRUE
  starts   theta_covariate      numbers identical: TRUE
  starts   stop_after_positive  numbers identical: FALSE
  theta_covariate, largest change in any number of its summary: 1.231735e-08 
  theta_covariate, largest change in any number of its states: 1.866237e-09 
  gof identical: TRUE ; fingerprint identical: FALSE ; rule: sites 35 psi_low 0.3 psi_high 0.7 theta_low 0.1 theta_high 0.9 detected 0.96 sample_detected 0.8 resampled 0.5 

samples: the 12 kinds of the table, columns in common but in_rule and margin, identical: TRUE 
  margin identical: FALSE ; largest change 15.21183 
  in_rule before: TRUE TRUE TRUE FALSE TRUE TRUE FALSE FALSE FALSE TRUE FALSE FALSE 
  in_rule now:    FALSE FALSE TRUE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE FALSE 
  floor: 0.96 qualified FALSE ; context 0.93 qualified TRUE
```

(`starts`, `stop_after_positive`, "numbers identical: FALSE" is the comparison's own: the rows
were compared with their row names, which moved when `long_weak` left that table. The CSV's
diff is the one row removed.)

- Occupancy, removal, activity overlap and richness, and the two overlap bundles and the
  richness range: every number as it was, on the same machine. Only commit, date and digest
  differ. `research/recovery_flags.csv`, `recovery_gof.csv`, `recovery_smoothing.csv`,
  `recovery_interval.csv`, `recovery_range.csv` and `recovery_range_theirs.csv` are byte for
  byte as they were.
- Multi-scale: the seven designs with no covariate have every number as it was, which is the
  search's promise for a design of one column. `theta_covariate` moved by at most 1.2e-8,
  under what the CSVs print. `long_weak` is `hard`.
- The samples bundle: the 12 kinds of the article's table are as they were in every column
  the two bundles share but `in_rule` (the floor moved) and `margin` (it now reads coverage,
  which is nearer its line than a bias on the kinds that miss). The rule's answer is 0.96 by
  the fallback, as on the evidence run, and the bundle's tests hold the package's floor to it.

**Sites that share water, measured** (`inst/vignette-data/shared_multiscale.rds`; 40 pairs, 5
samples, 3 replicates, psi 0.5, theta 0.6, p 0.6; 10,000 surveys a kind):

| correlation in a pair | occupancy, mean | its interval's coverage | spread of estimates / reported standard error |
|---|---|---|---|
| 0 | 0.501 | 0.953 | 0.0570 / 0.0567 |
| 0.25 | 0.502 | 0.928 | 0.0636 / 0.0566 |
| 0.5 | 0.500 | 0.899 | 0.0694 / 0.0565 |
| 0.75 | 0.503 | 0.870 | 0.0750 / 0.0564 |
| 1 | 0.502 | 0.851 | 0.0794 / 0.0563 |

The estimates do not move; the interval is too narrow, by the ratio in the last column (1.41
at a correlation of 1, the square root of 2). Theta, p and both states stay inside their
lines, and no fit fails a check.

| share of theta carried downstream | occupancy, mean (species at 0.5) | coverage | theta, mean (0.6) | sites with a positive that did not hold the species |
|---|---|---|---|---|
| 0.25 | 0.573 | 0.748 | 0.572 | 0.118 |
| 0.5 | 0.607 | 0.543 | 0.582 | 0.169 |
| 1 | 0.623 | 0.427 | 0.651 | 0.199 |

No fit fails a check here either. What was drawn is what each kind names: the correlations
came out at -0.0004, 0.2491, 0.5001, 0.7506 and 1, and the shares carried at 0.249, 0.501 and
1.000.

## Phase 8: the article, the research file, the alignment check (2026-11-25)

**The article** (`vignettes/multiscale.Rmd`), rendered from an install of the branch in a
scratch library. What changed: the answer (four kinds held to the conditions; one condition
set by measurement; a fourth survey that misses a condition and meets the bars); the
conditions, with the two detection floors apart; `long_weak` in the table of surveys that miss
a condition, with its own paragraph; "How many samples does a site need?" with the two rows
at the first floor, the grid as a table for two and for three samples a site, and what still
misses at 96%; a new section, "What do sites that share water do?", with a figure of coverage
against the correlation in a pair and a table for carried DNA; and "What was not tried?"
without it, and with occupancy at 50% in every survey said.

Its new guards were shown red by hand: eight bundles with one number wrong, each in a copy of
the scratch library, each stopped the render at a guard (`red.R` in the session's scratchpad):

| wrong bundle | the guard that stopped it |
|---|---|
| the floor said to have qualified | `!fl$choice$qualified` |
| three samples a site reading 0.96 | `abs(fl$context$floor - 0.93) < 1e-09` |
| the 35-site kind at the floor meeting the bars | `!cell(floor_grid, top, 35)$meets` |
| `long_weak`'s site state outside its rule | `b$states$meets_rule[b$states$design == "long_weak"]` |
| coverage flat as the pairs agree | `all(diff(paired$psi_coverage) < 0)` |
| a fit with a failed check among the paired surveys | `all(shk$flagged == 0)` |
| carried DNA leaving occupancy where it was | `all(diff(carried$psi_mean) > 0)` |
| a design with occupancy off 0.5 | `f$balanced$psi == shared$psi` |

One sentence was checked by a probe before it was written. The article says a fit whose
estimate of DNA in a sample is stuck at the edge of its range fails the `boundary` check, and
gives the share of fits with a failed check at the grid's top value. In 600 surveys of that
kind (35 sites, two samples, theta 0.855), 46 fits failed a check and all 46 failed
`boundary: theta`.

**The alignment check.** It failed with 23 problems before this phase, all of them citations
whose line moved: 21 by a count of lines (the inline refusals gone from
`R/pk_fit_occupancy.R`, four lines of help added there and in `R/pk_diag_convergence.R`, two
in `R/fit-object.R`), and two, `offset_refused` and `no_pooling`, whose anchor is now the
shared helper in `R/utils.R`. Each was renumbered from the check's own output, the same
citations where the file's prose repeats them (16), and three prose citations that are no
row's anchor (found by reading each prose citation into a changed file against
`origin/main`'s line). The two rows whose anchor changed were read again: each still says
what the code does. The check passes (`data-raw/logs/bayesian_alignment/20261125_i68_*`).

**Issues filed:** #85 (occupancy's search stops short on an uncentred polynomial with every
check passing) and #86 (the rule's range of psi has not been measured away from 0.5), each
naming move 3.

## Phase 9: the second review, and what it changed (2026-11-25)

**Round 4** (one reviewer at `55aad49`, on what was written after the long runs): 12 findings,
fixed in `87242be`. Four were wrong statements: three bare line references in
`research/bayesian_alignment.md`'s prose that the renumbering missed, because the check holds
the table's anchors and not the prose; `long_weak`'s site detection typed as 0.836 where its
facts give 0.837; a caption that said the species' DNA is in 60% of the samples at a site that
holds it, which is a site's own share and not true where DNA is carried in; and "within
8.8e-9" for a fit that is also up to 3.6e-7 above. The rest were sentences whose guard held
less than they said, bounds rounded the wrong way, and stale words. Five new guards in the
article were shown red on five wrong bundles.

**Round 5** (one reviewer at `87242be`, on the fixes of rounds 3 and 4, with a
claim-by-evidence list of the new prose: 207 rows, 203 held): 8 findings, fixed in `f619971`.
The one that changed code: the shared-water script's guard on what it drew read one class of
site. It now reads the share of samples that held DNA at all six classes the draw tells apart,
with the correlation's allowance that of 0/1 states. Shown red by hand at 400 surveys a kind,
one fault for each place the draw acts:

| planted | what stopped the script |
|---|---|
| the correlation reversed | the correlation drawn, at six kinds |
| half the share carried | `lower_carried` and `lower_both` |
| DNA carried at the upper site too | `upper_with` |
| no second source at a lower site that holds the species | `lower_both` |
| DNA carried whatever the upper site holds | an earlier guard (a margin not finite) |

The script changed, so it was run again at `f619971` (four minutes): every column the two
bundles share is identical, and the bundle test, which now works the six shares out again
from the facts, goes red on four doctored bundles.

**How the review ended.** A round found a defect inside an earlier round's fix three times
(rounds 2, 4 and 5), so the loop ends on an enumeration and not on a quiet round: round 3's 31
places for the code and its tests, round 5's 207 claims for the prose, and the six classes of
site for the one guard round 5 found short. Six reviewer agents in all.

**Checks before the pull request.** `R CMD check` on a clone at `55aad49`: 0 errors, 0
warnings, 0 notes, 20 minutes 17 seconds beside the mutation table and a reviewer (at #14 it
took 35 to 58 minutes on GitHub's runners, against the workflow's limit of 90; this branch
adds no live recovery run, only the assertions of one that moved from the standard loop to a
test of its own). `pkgdown::check_pkgdown()`: no problems. Lints by file, linter and source
line against `origin/main`: 8 on both sides, none new. The alignment check passes and its
planted cases ran 104 of 104 as expected.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `fatal: unable to read tree (867fa09d78ac…)`, `checkout failed for occ` from the launcher of the logged runs | The commit id was typed, with one character wrong. Launched again with the id from `git rev-parse HEAD`. Nothing had run. |
| `Cluster setup failed. 14 of 14 workers failed to connect.` from `parallel::makeCluster()` at the start of the evidence run of `data-raw/multiscale_samples.R` (2026-11-25T17:22Z, four minutes in, nothing measured) | Not explained: the same command connected 14 workers a minute later, in the foreground and in the background. Run again unchanged, it ran. For the side-by-side runs each script that makes workers gets a port of its own (`R_PARALLEL_PORT`), so two cannot take one, and each log is read for this line before the wait. |
