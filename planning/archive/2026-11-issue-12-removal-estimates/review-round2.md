# Code-check round 2, #12 (removal), over `git diff origin/main...HEAD` at 595bd25

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (all 14), tables skipped. None of
  the 23 other headings read.
- code-check-r.md: 13 of 130 headings read in full: "`$` on a list partial-matches", "`ifelse()`
  with an all-NA test", "`tolerance` in testthat is RELATIVE", "`chk::chk_whole_number()` passes
  `Inf`", "`tryCatch(warning = )` DISCARDS", "Do not abort inside a handler for a warning raised
  from C++", "Under `R CMD check`, tests run from a temp dir", "A `pkg::` call in a test passes
  `devtools::test()` and fails `R CMD check`", "Tests that silently do not run", "testthat counts
  an uncaught error under `error`", "A `data-raw/` script must load the source tree", "Inserting a
  helper between a roxygen block", "`as.integer("NaN")`". 117 not read.
- code-check-shell.md and code-check-spatial.md: no heading read. The diff has no shell, sed, git,
  gh or spatial code.

## What was checked, and how

- Every mutation edit in data-raw/recovery_mutate.R (384 rows, the 51 new or re-pointed among them)
  matches its file exactly once at HEAD, applied in order. No duplicate ids, and every row's
  `tests` filter names an existing test file.
- Every anchor of data-raw/bayesian_alignment_check.R's `choices` is a whole line once, and every
  `file:line` in research/bayesian_alignment.md resolves to its anchor's line.
- At HEAD in a scratch worktree: test-pk_fit_removal, pk_sim_removal, pk_history_build,
  fit-object, pk_diag_boundary, pk_fit_occupancy and pk_fit_multiscale pass (0 failed, 0 errors).
- Shared changes: `recovery_run()` on every occupancy and multi-scale design (15 reps, seed 3) at
  origin/main and at HEAD gives identical `summary` (the new `scale` column dropped), `flags` and
  `states`. So fit_checked(), pk_diag_boundary() and the per-survey MCSE change nothing those two
  models compute. data-raw/recovery_run.R reseeds before the starts loop, so its RNG stream is
  unchanged for a model with starts.
- Round 1's fixes: Chao's spread is eq. 12's form, its interval lies in [T, ceiling(T + f0 * C)],
  and a site with no catch gives 0/0 and so no interval. The gof skip at two passes is right: one
  parameter fits a two-cell pooled multinomial exactly. pk_history_build refuses a non-whole,
  negative, NaN or Inf count before it sums.

## Findings

- **[severity: fragile]** R/pk_fit_removal.R:196, 203, 208, 217: when `q^K` falls below about
  1e-16, every site with a catch silently loses its standard error and interval, although `p` is
  not flagged. `caught <- -expm1(k * log_q)` rounds to exactly 1, so
  `missed <- n_hat - total` is 0 by cancellation, not by fact. Then `se_n^2 / missed^2` is `Inf`,
  `spread` is `Inf`, and `no_interval(abundance, !is.finite(spread))` blanks `se`, `lower` and
  `upper`. That line exists only for the site with no catch. `(1 - caught)` in `var_n` cancels the
  same way. Measured at HEAD: `y` = 3 sites of `(98, 2, 0, ..., 0)` over 10 passes gives
  p = 0.980, boundary distance 0.0196 (passes), p's interval [0.957, 0.991], and every `N` row with
  se, lower and upper NA. The exact missed is `100 * q^K / (1 - q^K)` = 8.4e-16, but the code
  computes 0. Nothing in `diagnostics` says why, and the documentation promises a missing interval
  only for a site with no catch or a flagged `p`. With 9 passes at the same catch it still works,
  and below 8 passes a `p` that high is flagged at the boundary first. So it needs 9 or more
  passes, which no design here uses. The fix is to compute the fish missed and `1 - caught`
  directly from `exp(k * log_q)`: `missed <- total * exp(k * log_q) / caught` and
  `total * exp(k * log_q) / caught^2`.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

Nothing else found. In particular:

- The `$` reads (`fit$fitted$p` beside `pi`, `fit$convergence$start` on removal's list) all hit an
  exact key or one with no prefix sibling.
- `return(invisible())` inside the bundle test's `test_that()` ends the block cleanly (checked).
- `FSA` is declared in Suggests and its test is guarded by `skip_if_not_installed()`.

/Users/airvine/Projects/repo/peek-23/planning/active/review-round2.md
