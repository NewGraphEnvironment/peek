# Findings — The goodness-of-fit check assumes the visits not made were fixed in advance (#21)

## Issue context

**If we do it:** a survey that stops visiting a site once the species is found is not told its model fails, or is told plainly that the check does not apply to it. **If we never do:** the check rejects every sound survey run under such a protocol, and removal (#12), where stopping early is the norm, copies it.

## Problem

`gof_simulate.pk_occupancy()` gives each simulated survey the data's own missing visits (`sim[is.na(y)] <- NA`), not the rule that made them. For visits missing by design or at random that is right. Under a protocol that stops visiting a site after its first detection it is not: every simulated site keeps the visits the real site had, whatever it would have detected.

Measured for #18's review (code in its findings): with the model true and visits after a first detection not made, the fit is sound (200 surveys: mean occupancy 0.505 against 0.5, coverage 0.945), because visits skipped for what earlier visits showed are ignorable for the likelihood (BDA3 ch. 18, p. 450). The goodness-of-fit check rejected 12 of 12 such surveys. Nothing in `?pk_fit_occupancy` or `?pk_diag_gof` says the check assumes the visits not made were fixed in advance (`research/bayesian_alignment.md`, row `gof_keeps_missing`).

## To settle at this issue's gate

- **Document, or simulate the rule.** Recommended: both, in two steps. First say in the documentation and the article what the check assumes, and have the check's note say so when the pattern of missing visits is one a stop-after-detection rule would make (every missing visit after a detection). Then, as its own change, an argument that names the rule, so the simulation applies it. Alternative: documentation only.
- **Whether the fit should warn** when the missing visits look like a stopping rule and the check is on.

## Plan

- [ ] A recovery scenario: the check's rejection rate under a stop-after-detection protocol with the model true, beside the four it has. It fails today, by 12 of 12.
- [ ] The documentation and the note.
- [ ] If chosen: the rule as an argument, and the scenario held to the check's level.
- [ ] `research/bayesian_alignment.md`: the row's verdict, and the check re-run.

Relates to #18, #12


## The probe run for the plan (2026-11-18, at `9d854e8`, unmarked as installed)

Run in memory with `Rscript -`, from the package root, nothing written. Small probes, to show a
behaviour and not to size it. `stat_time()` is a chi-square over the visit of a site's first
detection (one cell a visit, and one for never), which is what a history is once visits stop
at a detection.

```r
suppressMessages(pkgload::load_all(quiet = TRUE))
stop_after <- function(y) {
  for (r in seq_len(nrow(y))) {
    f <- which(y[r, ] == 1)[1]
    if (!is.na(f) && f < ncol(y)) y[r, (f + 1):ncol(y)] <- NA
  }
  y
}
chisq <- get("occupancy_chisq", asNamespace("peek"))
stat <- function(y) {
  f <- pk_fit_occupancy(y, nsim = 0)
  list(fit = f, s = chisq(f$data$y, f$fitted$psi, f$fitted$p))
}
# first-detection-time chi-square: one group, cells = visit of first detection, or never
stat_time <- function(y, f) {
  K <- ncol(y); psi <- f$estimates$estimate[1]; p <- f$estimates$estimate[2]
  first <- apply(y, 1, function(r) { w <- which(r == 1)[1]; if (is.na(w)) K + 1 else w })
  o <- tabulate(first, K + 1)
  q <- psi * (1 - p)^(0:(K - 1)) * p
  e <- nrow(y) * c(q, 1 - sum(q))
  sum((o - e)^2 / e)
}
p_rule <- function(y, nsim = 39) {
  a <- stat(y)
  psi <- a$fit$estimates$estimate[1]; p <- a$fit$estimates$estimate[2]
  obs_t <- stat_time(y, a$fit)
  sims <- t(replicate(nsim, {
    s <- pk_sim_occupancy(nrow(y), ncol(y), psi = psi, p = p); attr(s, "truth") <- NULL
    s <- stop_after(s)
    b <- stat(s)
    c(b$s, stat_time(s, b$fit))
  }))
  c(cohort = (1 + sum(sims[, 1] >= a$s)) / (nsim + 1), time = (1 + sum(sims[, 2] >= obs_t)) / (nsim + 1))
}
set.seed(12)
today <- sapply(1:12, function(i) {
  pk_fit_occupancy(stop_after(pk_sim_occupancy(100, 5, 0.5, 0.4)), nsim = 39)$diagnostics$value[9]
})
sum(today < 0.05)
#> 12 of 12: the check as it stood, model true, visits stopped at a first detection
set.seed(21)
holds <- suppressWarnings(t(sapply(1:60, function(i) p_rule(stop_after(pk_sim_occupancy(100, 5, 0.5, 0.4))))))
colSums(holds < 0.05)
#> cohort 2, time 1, of 60: with the rule simulated the check is back at its level
set.seed(22)
pm <- matrix(rep(c(0.6, 0.1), each = 50), 100, 5)
differs <- suppressWarnings(t(sapply(1:60, function(i) p_rule(stop_after(pk_sim_occupancy(100, 5, 0.5, pm))))))
colSums(differs < 0.05)
#> cohort 1, time 1, of 60: detection of 0.6 and 0.1 among sites is not seen
```

What it does not show: the check's power under the rule at any other size, and the level with
covariates. Both are the new issue's to measure.

## The red as a number, and the plan review's probes (2026-11-18)

Run in memory with `Rscript -`, the package loaded from the tree at `457a297` (the tests of
Phase 1 committed, no package code changed since `9d854e8`).

```r
suppressMessages(pkgload::load_all(quiet = TRUE))
stopped <- function(y) {          # the rule, as Phase 2 writes it in the package
  first <- apply(y == 1, 1, function(r) which(r)[1])
  after <- col(y) > first
  after[is.na(after)] <- FALSE
  any(after) && !any(after & !is.na(y))
}
stop_after <- function(y) {       # no visit to a site after its first detection
  first <- apply(y == 1, 1, function(r) which(r)[1])
  after <- col(y) > first
  y[!is.na(after) & after] <- NA
  y
}

# what the scenario's test reads, with the check run: the red of Phase 1
set.seed(61)
p <- vapply(1:40, function(i) {
  pk_fit_occupancy(stop_after(pk_sim_occupancy(100, 5, psi = 0.5, p = 0.4)), nsim = 39)$diagnostics$value[9]
}, numeric(1))
c(run = sum(!is.na(p)), rejected = sum(p < 0.05))
#> run 40, rejected 40

# review finding 5: the pattern with no stopping rule. Half the sites visited once, half twice
half <- function(n, psi, p) {
  y <- pk_sim_occupancy(n, 2, psi, p)
  y[seq_len(n / 2), 2] <- NA
  y
}
set.seed(71)
for (n in c(30, 60, 120)) print(sum(vapply(1:2000, function(i) stopped(half(n, 0.3, 0.3)), NA)))
#> 374, 107, 7 of 2,000 at 30, 60 and 120 sites (psi 0.3, p = 0.3)
sum(vapply(1:2000, function(i) stopped(half(60, 0.5, 0.4)), NA))
#> 2 of 2,000 (psi 0.5, p = 0.4, 60 sites)
stopped(rbind(c(1L, NA), c(0L, 0L)))
#> TRUE: one site is enough

# review finding 6: one site among the stopped ones visited again
set.seed(72)
p <- vapply(1:12, function(i) {
  full <- pk_sim_occupancy(100, 5, 0.5, 0.4)
  y <- stop_after(full)
  r <- which(rowSums(is.na(y)) > 0)[1]
  y[r, ] <- full[r, ]
  stopifnot(!stopped(y))
  pk_fit_occupancy(y, nsim = 39)$diagnostics$value[9]
}, numeric(1))
c(run = sum(!is.na(p)), rejected = sum(p < 0.05))
#> run 12, rejected 12
```

The rule is a guess from the history, wrong in both directions at its edges. It stands as the
owner approved it; the documentation states both edges, and the new issue (an argument that
names the rule) is what ends the guess.

## What the code says about step two

- `occupancy_data()` builds detection's design from the visits made and gives every other cell
  a zero row (`x_all`, `R/pk_fit_occupancy.R:277`). A refit of a simulated survey whose visits
  differ from the data's would read a detection of `plogis(0)` at those cells with an
  intercept, and no covariate value at all. So simulating a rule needs a design for the visits
  planned, which is the new issue's.
- `occupancy_chisq()` groups sites by the visits made (`R/pk_fit_occupancy.R:467`). Under a
  stopping rule every site first detected at visit j is a group of its own with one history,
  so the statistic becomes a weighted count of first-detection visits.

## Errors Encountered

| Error | Resolution |
|-------|------------|
