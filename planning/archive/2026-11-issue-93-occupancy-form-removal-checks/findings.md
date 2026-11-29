# Findings — Backlog move 8: Occupancy's search on an orthogonal form, what the references read left under R/, and removal's checks (#93)

## Issue context

**If we do it:** an occupancy fit returns the best fit of its model whatever units a covariate is in, and four statements and the caption guard that the references read left are settled, with every model's logged run paid for once. **If we never do:** `~ x + I(x^2)` with `x` far from zero keeps coming back short of its maximum with every check passing, four public statements stay a little stronger than the page they cite, and a citation key in a caption is seen by neither guard.

Move 8 of `planning/backlog.md`. Run `/planning-init <this issue>` after move 7 (both write `data-raw/recovery_mutate.R`, `research/recovery.md` and the bundles).

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 8, and places it nowhere in `planning/backlog.md`.

## Batch 9: occupancy's search on an orthogonal form

**Why here:** measured on 120 surveys, the shortfall is silent in 89. The remedy is the one #40 gave the multi-scale fit; if `design_search()` moves to `R/utils.R`, every model's recovery sources change, which is what makes batch 10 free to ride.

**Touches:** `R/pk_fit_occupancy.R`, `R/pk_fit_multiscale.R`, `R/utils.R`, `tests/testthat/`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `vignettes/occupancy.Rmd`, `inst/vignette-data/`, `NEWS.md`

**At the gate:** whether the Hessian check reads unmarked's Hessian on the searched scale; what the two starts are on the form; whether the helper is shared or copied. A test first, on the issue's 120 surveys, to the rule #40 was held to. The alignment check is run after, since both research files cite the lines that move.

| issue | title |
|---|---|
| #85 | An uncentred polynomial stops an occupancy fit short of its maximum, with every check passing |

## Batch 10: what the references read left under `R/`

**Why here:** `R/utils.R` is in all five models' recovery sources, and the three documentation files #74 rewords are in removal's and richness's, so each edit costs logged runs this move already pays for.

**Touches:** `R/utils.R`, `R/pk_sim_removal.R`, `R/pk_fit_removal.R`, `R/pk_fit_richness.R`, `vignettes/overlap.Rmd`, `vignettes/richness.Rmd`, `tests/testthat/test-references.R`, `research/references.csv`, `data-raw/recovery_mutate.R`

**At the gate:** for each of #74's four statements, reword to the page, cite the work that says it, or say it is peek's own reading; for #76, whether `cited_keys()` reads captions or a second function does.

| issue | title |
|---|---|
| #74 | Four statements say more than the page they cite |
| #76 | A citation key in a chunk's caption is seen by neither the .bib guard nor the references test |

## Batch 12: removal's checks, and what its read found

**Why here:** each of these edits `R/pk_fit_removal.R` or `R/recovery-removal.R`, which are in removal's recovery sources, and batch 10 already rewords that file's help page: one removal logged run, the mutation table once, the removal article rebuilt once. #98 is #74's failure one step over: a statement that says more than its source, there a page and here the code.

**Touches:** `R/pk_fit_removal.R`, `R/recovery-removal.R`, `tests/testthat/test-pk_fit_removal.R`, `tests/testthat/test-recovery-removal.R`, `data-raw/recovery_mutate.R`, `research/recovery.md`, `research/bayesian_alignment_removal.md`, `data-raw/bayesian_alignment_check.R`, `vignettes/removal.Rmd`, `inst/vignette-data/`, `NEWS.md`, and `R/pk_diag_convergence.R` where #95's gate chooses a row that is not run

**At the gate:** #95's three options for the `optimiser` row (not run, read the search's edge, or as now with the help page saying so); for #96, the hard design's facts, written before its run, then a second statistic or a sentence in the help page, by the number. #98 has no gate: test the catch before the passes, and reword its four sentences. The alignment check is run after, since the removal read cites the lines that move and two of its rows stop being `should change`.

**After** pull request #100, which adds `research/bayesian_alignment_removal.md`.

| issue | title |
|---|---|
| #95 | Removal's optimiser check passes on every fit, without reading anything |
| #98 | At two passes the goodness-of-fit row says the fit is exact, also where the catch rose and it is not |
| #96 | Removal with p that differs among sites: no recovery design measures it, and the goodness-of-fit statistic sums the sites away |

Relates to #9, #68, #67, #52

## Phase 1: the prototype for #85 (2026-11-27, Apple M1 Max, unmarked 1.5.2)

Run before any test or code of the change was written on the branch. Two trees: the branch at
`0948bb0` ("today"), and a scratch worktree of it with the form search written into
`occupancy_data()` (each design's form over its rows with data, the map back kept in `frame`)
and `occupancy_core()` (coefficients and covariance carried back) ("form"). Neither the bundles'
machine nor a logged run: a prototype, on the M1 Max.

**The rule, applied.** Within 1e-6 in log-likelihood of a search on `poly`'s own columns,
wherever `poly`'s fit fails no check. `poly`'s fit is today's `pk_fit_occupancy(psi = ~ poly(x, 2))`
(unmarked on `poly`'s columns as written, two starts); it fails no check in 103 of 120 (fails
one at seeds 16 17 19 30 44 49 58 73 76 91 94 95 98 103 106 111 114).

- Against unmarked on `poly`'s columns called directly (default start, independent of the form):
  the form's `~ x + I(x^2)` differs by more than 1e-6 in **9 of 103**, largest shortfall 8.8e-4,
  largest lead 1.3e-3. **The rule is missed as written.**
- But the reference is itself short of the top. A tight search of the likelihood (written in
  `truemax85.R`, BFGS at reltol 1e-15 from the best fit measured, every gradient norm under
  1.3e-5) gives each survey's top. Short of it, where `poly` fails no check (103):

  | fit | > 1e-6 | > 1e-4 | > 0.001 | largest | median |
  |---|---|---|---|---|---|
  | today `x + I(x^2)` | 103 | 103 | 103 | 5.96 | 0.41 |
  | today `poly(x, 2)` (peek) | 86 | 11 | 0 | 9.7e-4 | 1.1e-5 |
  | unmarked on `poly`'s columns, direct | 86 | 13 | 2 | 1.3e-3 | 1.1e-5 |
  | form `x + I(x^2)` | 31 | 1 | 0 | 8.8e-4 | 9.7e-9 |
  | form `poly(x, 2)` | 31 | 1 | 0 | 8.8e-4 | 9.7e-9 |

  So the form's fit is nearer the top than either independent search, but unmarked's default
  stopping rule leaves it up to 8.8e-4 short (seed 101, where the direct search is 3.5e-6 short).
  The 1e-6 rule was #40's, for peek's own search at `reltol = 1e-12`.
- **Handed `control = list(reltol = 1e-12, maxit = 1000)`** (`occu()`'s `...` goes to `optim()`),
  unmarked's search on the form is short of the top by more than 1e-6 in 0 of 103, by more than
  1e-8 in 0, largest 2.0e-10 (`tight85.R`). At unmarked's default on the same form: 31, 51, 8.8e-4.
- The form's `x + I(x^2)` against the form's own `poly(x, 2)`: 7.7e-12 (the same search).
- Checks: today `x + I(x^2)` fails one in 17 (`hessian` 14, `standard_errors` 13,
  `boundary_fitted` 6, `optimiser` 2), not the same surveys as today's `poly`; the form's fails
  one in 16, `boundary_fitted` alone, the same 16 surveys as the form's `poly` fit.
- Two starts: today they end more than 1e-6 apart in 120 and more than 0.001 apart in 109, the
  data's kept in 56. On the form: more than 1e-6 apart in 54, more than 0.001 in 0, the data's
  kept in 0.
- `predict()` at x = 28 to 32 by 0.5, where `poly` fails no check, the form's against its
  `poly` fit: 2.3e-8 in the estimate, 1.9e-8 in the standard error, 5.2e-8 in a bound, the same
  rows blank in 103 of 103 (today: 0.32, 0.88, 0.75, the same rows blank in 93). `estimates`
  1.4e-8, `states$site` 2.8e-8 (today 0.33 and 0.74).
- Seeds for test (a), today's largest shortfalls where `poly` fails no check and today's
  `x + I(x^2)` fails no check either: 88 (5.96), 46 (2.35), 53 (2.31).

**The two kinds the form does not reach.**

- `~ 0 + x`, one column with no intercept (x from N(30, 1), occupancy `plogis(0.02 x)`), against
  `~ 0 + I(x / 30)`, the same model rescaled: short by more than 1e-6 in 19 of 120, by more than
  0.001 in 0 (largest 1.4e-4), no check failed, the same on both trees. Unmarked's own noise; not
  short beyond it.
- A covariate whose spread is 1e-4 of its mean (x = 30 + 0.003 z) beside its square: `qr()` reads
  `[1, x, x^2]` as rank 2 in 120 of 120, so it is searched as written, and it is short of
  `poly(x, 2)` by up to 38.3 in all 120 **and fails the Hessian check in all 120**, on both trees.
  Not silent. At a spread of 1e-3, `qr()` reads rank 3 in 120: today short in 120, silent in 97;
  the form short by more than 1e-6 in 0 (largest 1.5e-9), failing `boundary_fitted` in 16.
- So neither kind comes back short and silent: no open decision from that task.

The prototype (`Rscript prototype85.R <tree> <label>`, then `Rscript read85.R`):

```r
# The prototype for #85 (peek#93, Phase 1). Run once on each tree:
#   Rscript prototype85.R <tree> <label>
# <tree> is a checkout of the package: the branch as it is ("today"), or a copy with the form
# search written into occupancy_data() and occupancy_core() ("form"). Writes <label>.rds beside
# this script.
args <- commandArgs(TRUE)
tree <- args[1]; label <- args[2]
out_dir <- dirname(normalizePath(sub("--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))))
suppressMessages(pkgload::load_all(tree, quiet = TRUE))
failed <- function(fit, check = NULL) {
  d <- fit$diagnostics
  bad <- !is.na(d$pass) & !d$pass
  if (is.null(check)) any(bad) else any(bad & d$check == check)
}
failed_checks <- function(fit) {
  d <- fit$diagnostics
  paste(sort(unique(d$check[!is.na(d$pass) & !d$pass])), collapse = ",")
}
# where unmarked's search ends from each of the fit's two starts, on what this tree hands it
both_ends <- function(y, psi, site) {
  d <- occupancy_data(y, psi, ~1, site, NULL)
  umf <- unmarked::unmarkedFrameOccu(y = d$y, siteCovs = d$frame$site, obsCovs = d$frame$obs)
  n_psi <- ncol(d$psi$x); n_p <- ncol(d$p$x)
  from_data <- rep(0, n_psi + n_p)
  detected <- rowSums(d$y, na.rm = TRUE) > 0
  clamp <- function(x) min(max(x, 0.02), 0.98)
  i0 <- match("(Intercept)", colnames(d$psi$x))
  if (!is.na(i0)) from_data[i0] <- qlogis(clamp(mean(detected)))
  from_data[n_psi + 1] <- qlogis(clamp(sum(d$y[detected, ], na.rm = TRUE) / sum(!is.na(d$y[detected, ]))))
  run <- function(s) tryCatch(-suppressWarnings(unmarked::occu(d$frame$formula, umf, se = FALSE, starts = s))@negLogLike,
                              error = function(e) NA_real_)
  c(zero = run(rep(0, n_psi + n_p)), data = run(from_data))
}
at <- data.frame(x = c(28, 28.5, 29, 29.5, 30, 30.5, 31, 31.5, 32))
quadratic <- function(seed) {
  set.seed(seed)
  x <- rnorm(150, 30, 1)
  y <- pk_sim_occupancy(150, 5, psi = plogis(1.5 * (x - 30)), p = 0.4)
  site <- data.frame(x = x)
  raw <- pk_fit_occupancy(y, psi = ~ x + I(x^2), site = site, nsim = 0)
  pol <- pk_fit_occupancy(y, psi = ~ poly(x, 2), site = site, nsim = 0)
  # unmarked on poly's own columns, called directly, independent of peek's search
  pc <- poly(x, 2)
  direct <- unmarked::occu(~1 ~ a + b, unmarked::unmarkedFrameOccu(y = y, siteCovs = data.frame(a = pc[, 1], b = pc[, 2])))
  ends <- both_ends(y, ~ x + I(x^2), site)
  pr <- predict(raw, at, parameter = "psi"); pp <- predict(pol, at, parameter = "psi")
  gap <- function(k) suppressWarnings(max(abs(pr[[k]] - pp[[k]]), na.rm = TRUE))
  sr <- raw$states$site; sp <- pol$states$site
  data.frame(
    seed = seed, raw = raw$loglik, poly = pol$loglik, direct = -direct@negLogLike,
    raw_any = failed(raw), raw_checks = failed_checks(raw), poly_any = failed(pol), poly_checks = failed_checks(pol),
    zero = ends[["zero"]], data = ends[["data"]], kept = raw$convergence$start,
    predict_estimate = gap("estimate"), predict_se = gap("se"), predict_lower = gap("lower"), predict_upper = gap("upper"),
    blank_same = identical(is.na(pr$lower), is.na(pp$lower)),
    est_gap = max(abs(raw$estimates$estimate - pol$estimates$estimate)),
    state_gap = suppressWarnings(max(abs(sr$estimate - sp$estimate), na.rm = TRUE))
  )
}
# the two kinds the form does not reach
no_intercept <- function(seed) {
  set.seed(seed)
  x <- rnorm(150, 30, 1)
  y <- pk_sim_occupancy(150, 5, psi = plogis(0.02 * x), p = 0.4)
  site <- data.frame(x = x, xs = x / 30)
  raw <- pk_fit_occupancy(y, psi = ~ 0 + x, site = site, nsim = 0)
  scl <- pk_fit_occupancy(y, psi = ~ 0 + xs, site = site, nsim = 0)
  data.frame(seed = seed, raw = raw$loglik, scaled = scl$loglik, raw_any = failed(raw), raw_checks = failed_checks(raw),
             scaled_any = failed(scl))
}
narrow <- function(seed, spread = 1e-4) {
  set.seed(seed)
  z <- rnorm(150)
  x <- 30 + 30 * spread * z
  y <- pk_sim_occupancy(150, 5, psi = plogis(1.5 * z), p = 0.4)
  site <- data.frame(x = x)
  xm <- model.matrix(~ x + I(x^2), site)
  rank <- qr(xm)$rank
  raw <- tryCatch(pk_fit_occupancy(y, psi = ~ x + I(x^2), site = site, nsim = 0), error = function(e) NULL)
  pol <- pk_fit_occupancy(y, psi = ~ poly(x, 2), site = site, nsim = 0)
  data.frame(seed = seed, spread = spread, qr_rank = rank,
             raw = if (is.null(raw)) NA_real_ else raw$loglik, poly = pol$loglik,
             raw_any = if (is.null(raw)) NA else failed(raw), raw_checks = if (is.null(raw)) "error" else failed_checks(raw),
             poly_any = failed(pol))
}
cl <- parallel::makeCluster(8)
parallel::clusterCall(cl, function(tree) suppressMessages(pkgload::load_all(tree, quiet = TRUE)), tree)
parallel::clusterExport(cl, c("failed", "failed_checks", "both_ends", "at", "quadratic", "no_intercept", "narrow"))
res <- list(
  quadratic = do.call(rbind, parallel::parLapplyLB(cl, 1:120, quadratic)),
  no_intercept = do.call(rbind, parallel::parLapplyLB(cl, 1:120, no_intercept)),
  narrow = do.call(rbind, parallel::parLapplyLB(cl, 1:120, narrow)),
  narrow_3 = do.call(rbind, parallel::parLapplyLB(cl, 1:120, function(s) narrow(s, 1e-3)))
)
parallel::stopCluster(cl)
res$tree <- tree
res$commit <- system2("git", c("-C", tree, "rev-parse", "HEAD"), stdout = TRUE)
res$dirty <- system2("git", c("-C", tree, "status", "--porcelain", "--", "R"), stdout = TRUE)
res$unmarked <- as.character(packageVersion("unmarked"))
res$machine <- system2("sysctl", c("-n", "machdep.cpu.brand_string"), stdout = TRUE)
saveRDS(res, file.path(out_dir, paste0(label, ".rds")))
cat("wrote", file.path(out_dir, paste0(label, ".rds")), "\n")
```

Its reading, `read85.R`:

```r
# Read the two runs of prototype85.R against the rule: within 1e-6 in log-likelihood of a
# search on poly's own columns wherever poly's fit fails no check.
dir <- dirname(normalizePath(sub("--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))))
today <- readRDS(file.path(dir, "today.rds")); form <- readRDS(file.path(dir, "form.rds"))
cat("trees:", today$commit, "dirty:", length(today$dirty), "|", form$commit, "dirty:", length(form$dirty),
    "| unmarked", form$unmarked, "|", form$machine, "\n")
q0 <- today$quadratic; q1 <- form$quadratic
stopifnot(identical(q0$seed, q1$seed))
clean <- !q0$poly_any # today's poly fit: occu() on poly's columns as written, independent of the form
cat("today's poly fit fails no check in", sum(clean), "of", nrow(q0), "; fails one at seeds", paste(q0$seed[!clean], collapse = " "), "\n")
cat("today's poly fit against occu() on poly's columns called directly: largest |diff|",
    signif(max(abs(q0$poly - q0$direct)), 3), "\n")
short <- function(raw, ref) ref - raw
for (lab in c("today", "form")) {
  q <- if (lab == "today") q0 else q1
  s <- short(q$raw, q0$direct)
  cat(sprintf("[%s] x + I(x^2) against occu() on poly's columns, where poly fails no check (%d): short by > 1e-6 in %d, > 0.001 in %d; largest shortfall %.3g, largest lead %.3g; over all 120 largest |diff| %.3g\n",
              lab, sum(clean), sum(s[clean] > 1e-6), sum(s[clean] > 1e-3), max(s[clean]), max(-s[clean]), max(abs(s))))
  cat(sprintf("[%s] x + I(x^2) fails a check in %d of 120 (%s); poly in %d\n", lab, sum(q$raw_any),
              paste(names(table(unlist(strsplit(q$raw_checks[q$raw_any], ",")))), table(unlist(strsplit(q$raw_checks[q$raw_any], ","))), sep = " ", collapse = ", "),
              sum(q$poly_any)))
  cat(sprintf("[%s] the same surveys fail as poly's own fit on this tree: %s\n", lab, identical(q$raw_any, q$poly_any)))
  cat(sprintf("[%s] two starts end > 1e-6 apart in %d, > 0.001 in %d; the data's start kept in %d\n", lab,
              sum(abs(q$zero - q$data) > 1e-6, na.rm = TRUE), sum(abs(q$zero - q$data) > 1e-3, na.rm = TRUE), sum(q$kept == "data")))
  cat(sprintf("[%s] predict() at nine x, where poly fails no check: estimate %.3g, se %.3g, bounds %.3g; same rows blank in %d of %d\n",
              lab, max(q$predict_estimate[clean]), max(q$predict_se[clean]), max(q$predict_lower[clean], q$predict_upper[clean]),
              sum(q$blank_same[clean]), sum(clean)))
  cat(sprintf("[%s] estimates %.3g, states$site %.3g (largest gap to this tree's poly fit, where poly fails no check)\n",
              lab, max(q$est_gap[clean]), max(q$state_gap[clean])))
}
cat("form's raw fit against form's own poly fit: largest |diff|", signif(max(abs(q1$raw - q1$poly)), 3), "\n")
# largest shortfall today, among the clean surveys: the seeds for test (a)
o <- order(-(q0$direct - q0$raw)[clean])
cat("today's largest shortfalls where poly fails no check (seed: shortfall, raw checks):\n")
print(head(data.frame(seed = q0$seed[clean][o], short = (q0$direct - q0$raw)[clean][o], raw_checks = q0$raw_checks[clean][o]), 6))
for (k in c("no_intercept", "narrow", "narrow_3")) {
  a <- today[[k]]; b <- form[[k]]
  ref <- if (k == "no_intercept") "scaled" else "poly"
  cat("\n==", k, "\n")
  for (lab in c("today", "form")) {
    z <- if (lab == "today") a else b
    s <- z[[ref]] - z$raw
    silent <- !z$raw_any & !z[[paste0(ref, "_any")]]
    if ("qr_rank" %in% names(z)) cat(sprintf("[%s] qr rank of [1, x, x^2]: %s\n", lab, paste(names(table(z$qr_rank)), table(z$qr_rank), sep = ":", collapse = " ")))
    cat(sprintf("[%s] raw short of %s by > 1e-6 in %d, > 0.001 in %d of %d (largest %.3g); raw fails a check in %d (%s); short by > 0.001 with no check failed by either: %d\n",
                lab, ref, sum(s > 1e-6, na.rm = TRUE), sum(s > 1e-3, na.rm = TRUE), nrow(z), max(s, na.rm = TRUE), sum(z$raw_any, na.rm = TRUE),
                paste(names(table(z$raw_checks)), table(z$raw_checks), sep = ":", collapse = " "), sum(s > 1e-3 & silent, na.rm = TRUE)))
  }
}
```

Output of `read85.R`:

```
trees: 0948bb022c72c8e4bb72d6cd89a3a6a7e5a53bbb dirty: 0 | 0948bb022c72c8e4bb72d6cd89a3a6a7e5a53bbb dirty: 1 | unmarked 1.5.2 | Apple M1 Max 
today's poly fit fails no check in 103 of 120 ; fails one at seeds 16 17 19 30 44 49 58 73 76 91 94 95 98 103 106 111 114 
today's poly fit against occu() on poly's columns called directly: largest |diff| 0.00127 
[today] x + I(x^2) against occu() on poly's columns, where poly fails no check (103): short by > 1e-6 in 103, > 0.001 in 103; largest shortfall 5.96, largest lead -0.00175; over all 120 largest |diff| 5.96
[today] x + I(x^2) fails a check in 17 of 120 (boundary_fitted 6, hessian 14, optimiser 2, standard_errors 13); poly in 17
[today] the same surveys fail as poly's own fit on this tree: FALSE
[today] two starts end > 1e-6 apart in 120, > 0.001 in 109; the data's start kept in 56
[today] predict() at nine x, where poly fails no check: estimate 0.316, se 0.88, bounds 0.748; same rows blank in 93 of 103
[today] estimates 0.326, states$site 0.739 (largest gap to this tree's poly fit, where poly fails no check)
[form] x + I(x^2) against occu() on poly's columns, where poly fails no check (103): short by > 1e-6 in 9, > 0.001 in 0; largest shortfall 0.00088, largest lead 0.00131; over all 120 largest |diff| 0.00131
[form] x + I(x^2) fails a check in 16 of 120 (boundary_fitted 16); poly in 16
[form] the same surveys fail as poly's own fit on this tree: TRUE
[form] two starts end > 1e-6 apart in 54, > 0.001 in 0; the data's start kept in 0
[form] predict() at nine x, where poly fails no check: estimate 2.33e-08, se 1.91e-08, bounds 5.15e-08; same rows blank in 103 of 103
[form] estimates 1.43e-08, states$site 2.78e-08 (largest gap to this tree's poly fit, where poly fails no check)
form's raw fit against form's own poly fit: largest |diff| 7.73e-12 
today's largest shortfalls where poly fails no check (seed: shortfall, raw checks):
  seed    short              raw_checks
1   88 5.960689                        
2    2 5.844939 boundary_fitted,hessian
3   59 3.893051 hessian,standard_errors
4   41 2.698893 hessian,standard_errors
5   46 2.351550                        
6   53 2.305658                        

== no_intercept 
[today] raw short of scaled by > 1e-6 in 19, > 0.001 in 0 of 120 (largest 0.000141); raw fails a check in 0 (:120); short by > 0.001 with no check failed by either: 0
[form] raw short of scaled by > 1e-6 in 19, > 0.001 in 0 of 120 (largest 0.000141); raw fails a check in 0 (:120); short by > 0.001 with no check failed by either: 0

== narrow 
[today] qr rank of [1, x, x^2]: 2:120
[today] raw short of poly by > 1e-6 in 120, > 0.001 in 120 of 120 (largest 38.3); raw fails a check in 120 (hessian:120); short by > 0.001 with no check failed by either: 0
[form] qr rank of [1, x, x^2]: 2:120
[form] raw short of poly by > 1e-6 in 120, > 0.001 in 120 of 120 (largest 38.3); raw fails a check in 120 (hessian:120); short by > 0.001 with no check failed by either: 0

== narrow_3 
[today] qr rank of [1, x, x^2]: 3:120
[today] raw short of poly by > 1e-6 in 120, > 0.001 in 120 of 120 (largest 38.1); raw fails a check in 7 (:113 optimiser:7); short by > 0.001 with no check failed by either: 97
[form] qr rank of [1, x, x^2]: 3:120
[form] raw short of poly by > 1e-6 in 0, > 0.001 in 0 of 120 (largest 1.47e-09); raw fails a check in 16 (:104 boundary_fitted:16); short by > 0.001 with no check failed by either: 0
```

The top of each survey, `truemax85.R`:

```r
# The maximum of each of the prototype's 120 surveys, found by a tight search of the occupancy
# likelihood written here (one psi design, constant p), from the best of the fits measured, so
# each fit's shortfall is read against the top and not against another search.
#   Rscript truemax85.R <form tree>
args <- commandArgs(TRUE)
dir <- dirname(normalizePath(sub("--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))))
suppressMessages(pkgload::load_all(args[1], quiet = TRUE))
nll <- function(b, X, y) {
  k <- ncol(X)
  psi <- plogis(drop(X %*% b[1:k])); p <- plogis(b[k + 1])
  det <- rowSums(y); n <- rowSums(!is.na(y))
  l1 <- psi * p^det * (1 - p)^(n - det)
  -sum(log(l1 + (1 - psi) * (det == 0)))
}
grad <- function(b, X, y) {
  k <- ncol(X)
  psi <- plogis(drop(X %*% b[1:k])); p <- plogis(b[k + 1])
  det <- rowSums(y); n <- rowSums(!is.na(y))
  g <- p^det * (1 - p)^(n - det)
  L <- psi * g + (1 - psi) * (det == 0)
  dpsi <- (g - (det == 0)) * psi * (1 - psi) / L
  dp <- psi * g * (det - n * p) / L
  -c(crossprod(X, dpsi), sum(dp))
}
one <- function(seed) {
  set.seed(seed)
  x <- rnorm(150, 30, 1)
  y <- pk_sim_occupancy(150, 5, psi = plogis(1.5 * (x - 30)), p = 0.4)
  attr(y, "truth") <- NULL
  site <- data.frame(x = x)
  f <- pk_fit_occupancy(y, psi = ~ x + I(x^2), site = site, nsim = 0)
  X <- design_search(model.matrix(~ x + I(x^2), site), rep(TRUE, 150))$x
  start <- c(drop(solve(backsolve(design_search(model.matrix(~ x + I(x^2), site), rep(TRUE, 150))$r, diag(3)),
                        f$coefficients$estimate[1:3])), f$coefficients$estimate[4])
  o <- optim(start, nll, grad, X = X, y = y, method = "BFGS", control = list(reltol = 1e-15, maxit = 10000))
  o2 <- optim(o$par, nll, grad, X = X, y = y, method = "BFGS", control = list(reltol = 1e-15, maxit = 10000))
  data.frame(seed = seed, top = -o2$value, form_here = f$loglik, start_value = -nll(start, X, y), code = o2$convergence,
             grad_norm = sqrt(sum(grad(o2$par, X, y)^2)))
}
top <- do.call(rbind, lapply(1:120, one))
today <- readRDS(file.path(dir, "today.rds"))$quadratic
form <- readRDS(file.path(dir, "form.rds"))$quadratic
stopifnot(all(abs(top$form_here - form$raw) < 1e-12), all(abs(top$start_value - top$form_here) < 1e-6))
top$top <- pmax(top$top, today$poly, today$direct, form$raw, form$poly)
clean <- !today$poly_any
cat("tight search: convergence codes", paste(unique(top$code), collapse = " "), "; largest gradient norm", signif(max(top$grad_norm), 3), "\n")
for (k in c("today$raw", "today$poly", "today$direct", "form$raw", "form$poly")) {
  v <- eval(parse(text = k))
  s <- top$top - v
  cat(sprintf("%-13s short of the top, where today's poly fails no check (%d): > 1e-6 in %3d, > 1e-4 in %3d, > 0.001 in %3d; largest %.3g, median %.3g\n",
              k, sum(clean), sum(s[clean] > 1e-6), sum(s[clean] > 1e-4), sum(s[clean] > 1e-3), max(s[clean]), median(s[clean])))
}
saveRDS(top, file.path(dir, "truemax.rds"))
```

The tight tolerance, `tight85.R`:

```r
# Does a tighter tolerance handed to unmarked's optim() bring the form's search to the top?
suppressMessages(pkgload::load_all("peek", quiet = TRUE))
top <- readRDS("truemax.rds"); t0 <- readRDS("today.rds")$quadratic
clean <- !t0$poly_any
one <- function(seed) {
  set.seed(seed); x <- rnorm(150, 30, 1)
  y <- pk_sim_occupancy(150, 5, psi = plogis(1.5 * (x - 30)), p = 0.4)
  d <- occupancy_data(y, ~ x + I(x^2), ~1, data.frame(x = x), NULL)
  umf <- unmarked::unmarkedFrameOccu(y = d$y, siteCovs = d$frame$site)
  m0 <- unmarked::occu(d$frame$formula, umf)
  m_tight <- unmarked::occu(d$frame$formula, umf, control = list(reltol = 1e-12, maxit = 1000))
  c(default = -m0@negLogLike, tight = -m_tight@negLogLike, it0 = unname(m0@opt$counts[1]), it1 = unname(m_tight@opt$counts[1]))
}
r <- t(sapply(1:120, one))
for (k in c("default", "tight")) {
  s <- top$top - r[, k]
  cat(sprintf("%-8s short of the top where poly fails no check (%d): > 1e-6 in %d, > 1e-8 in %d; largest %.3g\n", k, sum(clean), sum(s[clean] > 1e-6), sum(s[clean] > 1e-8), max(s[clean])))
}
cat("function evaluations, median: default", median(r[, "it0"]), "tight", median(r[, "it1"]), "\n")
```

```
default  short of the top where poly fails no check (103): > 1e-6 in 31, > 1e-8 in 51; largest 0.000884
tight    short of the top where poly fails no check (103): > 1e-6 in 0, > 1e-8 in 0; largest 1.98e-10
```

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Two mutation runs exited non-zero after "finished", with `Error: unexpected ',' in ","` and then `unexpected assignment in "<-"`, and the first run's verdicts were cut by `| tail -30` | I edited `data-raw/recovery_mutate.R` (adding rows) while Rscript was still reading it; the rows themselves ran in worktrees and every one was noticed (23 of 23). Run the script from a copy (`$SP/recovery_mutate_<sha>.R`) and log to a file, never through `tail` |
| Copying the runs' results back with `ssh <host> 'bash -lc "tar -cf - ..."' > runs93.tar` gave "tar: Error opening archive: Unrecognized archive format", nothing extracted | The login shell prints terminal escape codes on stdout, ahead of the archive; `ssh <host> 'cd ... && /usr/bin/tar -cf - ...'` without `bash -lc` gave a clean stream, 26 files, `md5 -r` equal at both ends |
| `write.csv()` of `research/references.csv` churned all 147 rows | The file quotes a field only where it needs it; a writer of that form round-trips both CSVs byte for byte |

## Phase 4: the enumeration that ended the code review (2026-11-27)

Rounds 2 and 3 each found a defect inside the fix before (what `cited_keys()` reads in a chunk), so a
clean round could not end the loop. Round 3 named the mechanism: sentences that list a code
path's cases by hand, from the cases tried, with nothing holding the list to the code. It walked
every place in the diff with that shape (the four kinds of formula against `design_search()`'s two
exits, the occupancy help page and NEWS, `gof_skip.pk_removal()` and its four sentences, the
convergence check, the p_differs design and rule, the references counts, and the reader) and found
all but the reader to hold. The reader now skips escaped quotes, its comment states the rule as the
pattern runs it, and every consequence it states has a test. Then the reader was held to R's parser
over the whole population it reads (`enum_strings.R`, below):

```
List of 8
 $ lines                : num 2842
 $ strings              : num 1701
 $ differ               : num 78
 $ multi                : num 0
 $ unparsed             : num 0
 $ missed               : num 0
 $ extra_outside_comment: num 0
 $ extra_with_key       : num 0
```

Every R chunk of the seven articles parses; on 2,842 lines the reader finds every one of the 1,701
string constants R finds, misses none, and reads more on 78 lines, each time text inside a comment
after an apostrophe or quote, none of it holding a key. No string runs over lines.

```r
# For every line of every R chunk of the seven articles: the strings cited_keys() reads on it, against
# the string constants R's parser finds on it (getParseData), for chunks that parse.
suppressMessages(pkgload::load_all(quiet = TRUE))
quoted <- get("cited_keys", asNamespace("peek"))
pat <- "\"(?:[^\"\\\\]|\\\\.)*\"?|'(?:[^'\\\\]|\\\\.)*'?"
tot <- list(lines = 0, strings = 0, differ = 0, multi = 0, unparsed = 0, missed = 0, extra_outside_comment = 0, extra_with_key = 0)
for (f in list.files("vignettes", "[.]Rmd$", full.names = TRUE)) {
  l <- readLines(f, warn = FALSE)
  fence <- grep("^```", l)
  for (k in seq(1, length(fence) - 1, by = 2)) {
    a <- fence[k]; b <- fence[k + 1]
    body <- if (b > a + 1) l[(a + 1):(b - 1)] else character()
    if (!grepl("^```\\{r", l[a]) || !length(body)) next
    p <- tryCatch(parse(text = body, keep.source = TRUE), error = function(e) NULL)
    if (is.null(p)) { tot$unparsed <- tot$unparsed + 1; next }
    pd <- utils::getParseData(p)
    s <- pd[pd$token == "STR_CONST", ]
    tot$multi <- tot$multi + sum(s$line1 != s$line2)
    for (i in seq_along(body)) {
      ours <- regmatches(body[i], gregexpr(pat, body[i], perl = TRUE))[[1]]
      theirs <- s$text[s$line1 == i & s$line2 == i]
      tot$lines <- tot$lines + 1; tot$strings <- tot$strings + length(theirs)
      if (!identical(ours, theirs)) {
        tot$differ <- tot$differ + 1
        if (length(setdiff(theirs, ours))) tot$missed <- tot$missed + 1
        cm <- pd[pd$token == "COMMENT" & pd$line1 == i, ]
        extra <- setdiff(ours, theirs)
        if (!nrow(cm) || any(!vapply(extra, function(e) grepl(e, cm$text[1], fixed = TRUE), logical(1)))) tot$extra_outside_comment <- tot$extra_outside_comment + 1
        if (any(grepl("(?<![[:alnum:]_])@[[:alnum:]]", extra, perl = TRUE))) tot$extra_with_key <- tot$extra_with_key + 1
        if (FALSE) cat(basename(f), "chunk at", a, "line", i, ":", body[i], "\n   reader:", ours, "\n   parser:", theirs, "\n")
      }
    }
  }
}
str(tot)
```

## Phase 4: the prototype again, on the fit as shipped (2026-11-28, the M1 Max, the runs' commit `1592ad3`)

The numbers `research/recovery.md` quotes for #85. `prototype85.R` run on a worktree at `1592ad3`
(`Rscript prototype85.R <worktree> shipped`), read against each survey's top from `truemax85.R`. Its
"two starts" line calls `unmarked::occu()` at its default tolerance (`both_ends()`), so it measures the
default's two ends on the form, not the shipped search's; the shipped fit keeps the default's start in
all 120.

```
shipped tree: 1592ad3cad23e82de806fb053253db85c2cc73c7 dirty: 0 | unmarked 1.5.2 | Apple M1 Max 
x + I(x^2) as shipped, short of the top where poly fails no check (103): > 1e-6 in 0, > 1e-8 in 0; largest 1.98e-10; largest above it 1.08e-12
against unmarked on poly's columns (default tolerance), where poly fails no check: largest |diff| 0.00131
fails a check in 16 of 120 (boundary_fitted 16); the same surveys as its own poly fit: TRUE
two starts > 1e-6 apart in 54, > 0.001 in 0; data's start kept in 0
predict() against its poly fit where poly fails no check: estimate 1.03e-07, se 3.46e-08, bounds 8.82e-08, same rows blank 103 of 103
no_intercept: short of scaled by > 0.001 in 0 of 120 (largest 0.000141); fails a check in 0 (:120)
narrow: short of poly by > 0.001 in 120 of 120 (largest 38.3); fails a check in 120 (hessian:120)
narrow_3: short of poly by > 0.001 in 0 of 120 (largest 1.47e-09); fails a check in 16 (:104 boundary_fitted:16)
```

```r
# The prototype's 120 surveys on the fit as shipped (the runs' commit), against each survey's top
# (truemax.rds, the tight search of truemax85.R) and today's fit of poly(x, 2).
dir <- dirname(normalizePath(sub("--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))))
sh <- readRDS(file.path(dir, "shipped.rds")); today <- readRDS(file.path(dir, "today.rds"))
top <- readRDS(file.path(dir, "truemax.rds"))
cat("shipped tree:", sh$commit, "dirty:", length(sh$dirty), "| unmarked", sh$unmarked, "|", sh$machine, "\n")
q <- sh$quadratic; clean <- !today$quadratic$poly_any
stopifnot(identical(q$seed, top$seed))
s <- top$top - q$raw
cat(sprintf("x + I(x^2) as shipped, short of the top where poly fails no check (%d): > 1e-6 in %d, > 1e-8 in %d; largest %.3g; largest above it %.3g\n",
            sum(clean), sum(s[clean] > 1e-6), sum(s[clean] > 1e-8), max(s[clean]), max(-s[clean])))
d <- q$raw - today$quadratic$direct
cat(sprintf("against unmarked on poly's columns (default tolerance), where poly fails no check: largest |diff| %.3g\n", max(abs(d[clean]))))
cat(sprintf("fails a check in %d of 120 (%s); the same surveys as its own poly fit: %s\n", sum(q$raw_any),
            paste(names(table(q$raw_checks[q$raw_any])), table(q$raw_checks[q$raw_any]), collapse = ", "), identical(q$raw_any, q$poly_any)))
cat(sprintf("two starts > 1e-6 apart in %d, > 0.001 in %d; data's start kept in %d\n", sum(abs(q$zero - q$data) > 1e-6, na.rm = TRUE),
            sum(abs(q$zero - q$data) > 1e-3, na.rm = TRUE), sum(q$kept == "data")))
cat(sprintf("predict() against its poly fit where poly fails no check: estimate %.3g, se %.3g, bounds %.3g, same rows blank %d of %d\n",
            max(q$predict_estimate[clean]), max(q$predict_se[clean]), max(q$predict_lower[clean], q$predict_upper[clean]),
            sum(q$blank_same[clean]), sum(clean)))
for (k in c("no_intercept", "narrow", "narrow_3")) {
  z <- sh[[k]]; ref <- if (k == "no_intercept") "scaled" else "poly"; g <- z[[ref]] - z$raw
  cat(sprintf("%s: short of %s by > 0.001 in %d of 120 (largest %.3g); fails a check in %d (%s)\n", k, ref, sum(g > 1e-3, na.rm = TRUE),
              max(g, na.rm = TRUE), sum(z$raw_any, na.rm = TRUE), paste(names(table(z$raw_checks)), table(z$raw_checks), sep = ":", collapse = " ")))
}
```

## Phase 5: the enumeration that ended the write-up's review (2026-11-28)

Round 5 named the mechanism of round 4's findings and its own: the logged run moved table cells,
and hand-typed sentences elsewhere quoting those cells, or carrying a scope the change
narrowed, were never listed beside the sentences the branch wrote. Two enumerations, each taken
by construction:

- **The moved cells** (`moved_cells.R`): the numeric cells of occupancy's and removal's bundles
  that the run moved so that a printed form changed, leaving out an old form that prints as zero
  or one and a new value that is NA, 15 cells (occupancy: `covariates`'
  bias at elev -1 and its bias among the rest, `split`'s p bias and coverage, `split`'s flags
  `boundary: psi` and `optimiser`, the state coverage of `falling_p_by_pass` and the blank share
  of `split`'s states, the starts of `covariates` and `falling_p_by_pass`; removal: `optimiser`'s
  `ran` on its five designs), each old printed form searched over every tracked `research/*.md`,
  `vignettes/*.Rmd`, `NEWS.md`, `CLAUDE.md`, `README.md`, `R/*.R` and `tests/testthat/*.R` line
  outside a generated table. After round 5's fixes every hit is either dated (before #85, or
  #35's comparison of machines) or another cell of the same value. The cells the script left out
  (round 6): `split`'s `hessian` share, 0 to 0.008, and removal's five `optimiser` shares, 0 to
  not run; a search for their old values in prose found no sentence they make stale, and the
  optimiser's are said in `research/recovery.md` and the removal article as not run.
- **The sentences** (`sentences.py`, `numbers_pool.R`), taken again at `73a43e8` after round 6:
  every prose sentence the branch added or changed, 373, from the diff against `origin/main`, in
  `planning/active/review-sentences.csv` with a verdict each. The 251 with a number were held
  number by number to a pool of their producers (every bundle value at the precisions prose
  prints, the recovery CSVs, findings, progress and the logs the branch added); 5 held a number
  the pool does not, each read by hand and holding (the csv says what each is). The 122 with no
  number were read against the code in write-up rounds 4 to 6. The pool is wide (the mutation
  log alone holds many numbers), so a number found there is one with a producer, not proved
  the right one; rounds 4 to 6 read the numbers of the new prose against their sources.
