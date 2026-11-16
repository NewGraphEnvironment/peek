# Task: The recovery log says what ran: a check not run, and fits that raised an error (#22)

Two small things in the harness, found by #18's review (`research/bayesian_alignment.md`, rows `recovery_gof_off` and `bar_errors_left_out`).

- Every recovery fit runs with `nsim = 0`, so the goodness-of-fit check is not run and its `pass` is `NA`. `recovery_run()` counts a failure as `!is.na(pass) & !pass`, so a check not run has a share of 0, and `recovery_flags.csv` carries `gof, 0` for all eleven designs. The check's power is measured apart, which is sound; the 0 is not. So "at most 0.001 of the fits on a standard design have a failed check" is over eight checks of nine; the ninth rejects about 0.04 of sound surveys by construction.
- A fit that raises an error is left out of bias and coverage. The tests assert there are none on a standard design; `data-raw/recovery_run.R`'s refusal to write does not read the count.

Branch `22-the-recovery-log-says-what-ran-a-check-n` off `origin/main` (603aeb5). Plan approved by the owner, 2026-11-16.

## Context

#18's review found two places where the recovery harness reports something that did not happen:

- **`recovery_gof_off`.** Every recovery fit runs with `nsim = 0`, so `gof` has `pass = NA` on every fit.
  `recovery_run()` (`R/recovery.R:69`, `:90`) counts a failure as `!is.na(pass) & !pass` over `n_fit`.
  So `research/recovery_flags.csv` shows `gof, 0` for all 11 designs, which reads as a check that ran
  2,000 times and never failed. The `any` share ("at most 0.001 of fits have a failed check") also
  covers only 8 of the 9 checks.
- **`bar_errors_left_out`.** A fit that raises an error is counted in `errors` and left out of bias and
  coverage (`R/recovery.R:63`). The live tests assert `errors == 0` on standard designs, and the article
  checks `all(s$errors == 0)`. The logged run's refusal (`data-raw/recovery_run.R:85-89`) reads only
  `meets_bar`.

No estimate, bias or coverage changes. Only the logged shares, the tables, the article's wording and the
refusal change.

## Decided at the gate (proposed by Claude, approved by the owner 2026-11-16)

1. **What `flags` holds.** A new column, `ran`, counts the returned fits on which the check ran (its
   `pass` was not NA). For `any`, it counts the fits on which at least one check ran. A check with
   `ran == 0` has `share = NA`. Where a check ran, the denominator stays `n_fit`, so every logged share
   except `gof` keeps its current value. "How many checks a share is over" is the count of
   non-`any` rows with `ran > 0`, worked out wherever it is printed. No second column is needed.
2. **Where the errored-fit rule lives.** A predicate in `R/recovery.R`, `recovery_refused(summary)`.
   It returns TRUE for a standard row that misses the bar or has `errors > 0`. `data-raw/recovery_run.R`
   refuses on it. Because the rule lives under `R/`, it can be tested and mutated, which a rule inside the
   script cannot be. `recovery_meets_bar()` and the owner's bar stay as they are, so "meets the bar"
   still means bias and coverage only. The refusal message becomes "…misses the bar or has a fit that
   raised an error…", and the `bar_refuses` anchor in `data-raw/bayesian_alignment_check.R` follows the
   new message.
3. **Verdicts after the fix.** `recovery_gof_off` → `no bearing`: recording a check as not run is not a
   choice either book addresses, and its power is measured apart in `recovery_gof.csv`.
   `bar_errors_left_out` → `aligned`, citing Rethinking ch. 6, p. 161 as `bar_among_the_rest` does.
   Leaving errored fits out is selection, and the refusal keeps it from reaching any design held to the
   bar. A hard design still reports its count. Both rows come off "What should change", and `n_pages`
   is re-pinned if the citation adds a page.
4. **Recovery fits keep `nsim = 0`.** The bootstrap's cost is why the issue measures gof's power
   separately. This issue only changes what the log says about it.
5. **No NEWS line.** The harness is internal, and `/gh-pr-merge` writes the release line.

## Phase 1: Tests that fail today
- [x] `tests/testthat/test-recovery.R`: a stub with two checks, one returning `pass = NA` on every fit.
  Its `flags` row has `share` NA and `ran` 0, the other check's `ran` is `n_fit`, and `any` is a number.
- [x] Same file: a check run on some fits only has `ran` equal to that count, and `share` over `n_fit`.
- [x] Same file: `recovery_refused()` refuses a standard row with `errors > 0` that meets the bar,
  refuses a standard row that misses the bar, passes a sound standard row, and never refuses a hard row.
- [x] `expect_named(r$flags, c("check", "share", "ran"))`, and the existing flag test updated for `ran`.
- [x] Run them and see them red.

## Phase 2: Harness, logged-run script and tables
- [x] `R/recovery.R`: `recovery_run()` records `ran` per check and sets `share` to NA where `ran == 0`.
  Add `recovery_refused()`. Update the "Who is counted" comment.
- [x] `data-raw/recovery_run.R`: refuse on `recovery_refused(summary)`. Change the console line
  ("of fits with a failed check") to say over how many checks. Print a not-run check as "not run",
  not as an NA row (`r$flags$share > 0` is NA there).
- [x] `data-raw/recovery_tables.R`: the `flags` table lists every check whose share is above 0 or that
  did not run, the latter as "not run". It must handle NA, not subset on `share > 0`. The designs
  table's "fits with a failed check" column gets a header or note saying how many checks it covers,
  worked out from the CSV.
- [x] `vignettes/occupancy.Rmd`: `flag()` handles NA. "None of the fits … came back with a failed check"
  and the hard table's "Fits with a failed check" say how many checks they cover, the number computed
  from the bundle and held by `stopifnot()`. The sentence says goodness of fit is not run on these fits
  and that its rejection rates follow below.
- [x] Check that the existing `harness-*` and `bar-*` mutation sources still match exactly once.
- [x] `devtools::test()` green and `lintr` clean on the changed files. Commit. (103 of 105 pass; the two bundle tests fail until Phase 4 rebuilds the bundle, since the digest and the fingerprint's `flags` both changed.)

## Phase 3: Mutation rows
- [x] `data-raw/recovery_mutate.R`, under "the harness and the bar": `harness-not-run-zero` (a check not
  run is counted as a share of 0 again) and `refuse-ignores-errors` (`recovery_refused()` drops the
  `errors` clause). Each names `recovery$` as its test.
- [x] Show the script's own refusal red by hand: a copy of `recovery_run.R` given a summary with
  `errors = 1` on a standard row stops with nothing written. Record it in `findings.md`.
- [x] (Moved after Phase 4's logged run: the table's baseline runs the bundle tests, which fail until the bundle is rebuilt.) Commit, then run the full table, about 48 min (`Rscript data-raw/recovery_mutate.R 2>&1 | tee
  data-raw/logs/recovery_run/<yyyymmdd>_recovery_mutate_occupancy.txt`). Read its list of tests no row
  turned red against `research/recovery.md`'s reasons.

## Phase 4: The logged run again

Plan review (`review-plan.md`) folded in: the occupancy test on a real `nsim = 0` run and the bundle
held to `recovery_refused()` (finding 4); row `harness-share-over-ran` (finding 2); merge main first
(finding 8); sequence-numbered logs (finding 9); the prose below (finding 3).

- [x] `git fetch && git merge origin/main` before the run.
- [x] Test on the real path: `test-recovery-occupancy.R`'s standard designs log `gof` with an NA share and `ran` 0, every other check `ran` 1000; `test-recovery-bundle.R` asserts no row of the bundle is refused.
- [x] With the code committed: `Rscript data-raw/recovery_run.R occupancy 2>&1 | tee
  data-raw/logs/recovery_run/20261116_02_recovery_run_occupancy.txt` (about 23 min; a sequence number, since #18's run of the same day is cited by name). Then run
  `Rscript data-raw/recovery_tables.R`.
- [x] Show every other number unchanged by diffing the new CSVs against `origin/main`. `recovery.csv`
  and `recovery_gof.csv` are identical. `recovery_flags.csv` differs only by the `ran` column and
  `gof` → empty. `recovery_starts.csv` is identical.
- [x] `research/recovery.md` prose: "at most 0.001 of the fits on a standard design have a failed
  check" becomes "…of the eight checks run…", and the same for `:110-112` and `:117`. The mutation paragraph (`:200-204`: rows, tests, log name, commit) is rewritten from Phase 4b's table (left to Phase 4b). The harness section says a check not run is logged as
  not run and that an errored fit stops the logged run on a standard design.
- [x] The article's "No check flags a small survey or a rare species", "pass every check" and "fail a check" say of the checks run, held by the same `n_run`.
- [x] Install the branch, then render the article and check that it builds (`pkgdown::build_article("occupancy")`).
- [x] `devtools::test()` green, including `test-recovery-bundle.R` against the new digest. Commit.

## Phase 4b: The mutation table (moved here from Phase 3)
- [x] With the bundle committed and the suite green: `Rscript data-raw/recovery_mutate.R 2>&1 | tee data-raw/logs/recovery_run/20261116_02_recovery_mutate_occupancy.txt` (about 48 min). Every row noticed; read the "under none" list against `research/recovery.md`'s reasons.

## Phase 5: The alignment review
- [x] `research/bayesian_alignment.md`: revise the two rows' text and set their verdicts as in decision
  3. Remove the #22 item from "What should change". Also `:11`, `:42`, `:314-320` and the `bar_refuses` row's text (it refuses on errored fits too); the body cites `R/recovery.R:114`, `data-raw/recovery_run.R:88` and `R/recovery.R:79`, which the check does not read, corrected by grep. Write `not run` in backticks (a quote mark near a page citation fails the check). Rewrite "In brief" lines 52-55, and the per-model
  sentences on `bar_errors_left_out` (around lines 557 and 573), to say what the harness now does.
- [x] `data-raw/bayesian_alignment_check.R`: the `bar_refuses` anchor follows the new message, and the
  `bar_errors_left_out` anchor gains the `recovery_refused()` rule line as a third anchor. Re-pin `n_pages` to the new count of citations (it counts citations, not distinct pages).
- [x] Re-run `Rscript data-raw/bayesian_alignment_check.R` (needs `pdftotext` and the Zotero PDFs) and
  correct every row's `file:line` that moved. Log it under `data-raw/logs/bayesian_alignment/`, with the md edits committed first and a name that does not overwrite #18's `20261116_bayesian_alignment_check.txt`. Commit.

## Phase 6: Merge main and open the PR
- [x] `git fetch origin && git merge origin/main` (21:39 UTC: `origin/main` still at 603aeb5, nothing to merge) (a merge, not a rebase), keeping both sides' rows in
  the shared files (`recovery_mutate.R`, `recovery.md`, `bayesian_alignment.md`, `_pkgdown.yml`,
  `DESCRIPTION`, `NEWS.md`), and the bundle `.rds` and `research/recovery*.csv`, which are resolved by re-running, never by picking a side.
- [x] If the merge changed a file in `recovery_sources`, re-run Phase 4's logged run and Phase 3's
  table. If it changed anything under `R/`, re-run the alignment check and fix the lines.
- [x] `/code-check branch`, `/planning-archive`, `/gh-pr-push` (the push follows this archive commit).

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`): three rounds; round 1 one finding fixed (4840536), rounds 2 and 3 clean, no finding inside a fix
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: the new tests go red before Phase 2 and green after. Each new mutation row
turns its test red. The script's refusal is shown red by hand. The CSV diff against `origin/main`
shows that only `gof`'s share and the new `ran` column moved. The article's `stopifnot()`s hold the
check count. The alignment check passes with the new verdicts.

