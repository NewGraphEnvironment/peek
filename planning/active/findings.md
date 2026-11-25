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

## Errors Encountered

| Error | Resolution |
|-------|------------|
