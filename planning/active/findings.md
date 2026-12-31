# Findings — Read activity overlap against Statistical Rethinking and BDA3 (#56)

## Issue context

**If we do it:** every choice in `pk_fit_overlap()` and `pk_sim_overlap()` has a row and a verdict in `research/bayesian_alignment_overlap.md`, and `data-raw/bayesian_alignment_check.R` holds them. **If we never do:** the review covers the pattern through occupancy only, and the one estimate in peek with no model behind it (a kernel estimate judged by how it behaves over repeated surveys, with a smoothing, a detections floor and an interval each chosen from simulation) is unread against the two books.

## Problem

#18 read the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* on single-season occupancy, and wrote a paragraph for activity overlap that #13 was built to. #13 put the review of the estimator itself in its own issue, as #39 does for multi-scale occupancy and #52 for removal. The check's `models` vector is still `"occupancy"`, so it asks nothing of the new functions.

Five things #13 measured that the review should read (`research/recovery.md`, "Activity overlap"):

- **There is no model.** No likelihood, no design, no goodness-of-fit check: the convergence and goodness-of-fit rows are not run and say why. #18's paragraph cites BDA3 (p. 96) on an estimator judged by its frequency properties; the article says so. The review should say which rows of the pattern have nothing to hold here, and whether any should.
- **The smoothing was tuned to the bar.** The published estimator (c = 1) runs up to 2.9 points from the truth; c = 1.5 was chosen by a rule written before its run, narrowly over 1.25 (0.59 of a Monte Carlo error past the rule's tie line). The review should read a tuning constant chosen on simulated bias against the books' treatment of a choice made after seeing results.
- **The interval was chosen among three by coverage,** also narrowly: the kept one's lowest coverage is 0.908, and the next misses 0.90 by 1.6 and 1.9 Monte Carlo errors. It is a percentile bootstrap moved by the bootstrap's own bias.
- **A truth at the edge.** Two species with one pattern give an estimate of 0.933 at 400 detections of each, and 7 of 2,000 intervals hold 1. No check can see it. #18 expected this; the numbers are now in.
- **The standard range starts at 400 detections of each species,** set by the same rule as the smoothing. At 100 and 200 detections near the top of the range the estimate runs 4.3 and 2.4 points low with no check failing.

## Proposed Solution

Add `overlap` to `models` in `data-raw/bayesian_alignment_check.R`, write the rows it then demands (every default of both exported functions, each line of the estimator's files a row's word matches), and re-run the check with its planted defects.

## Decisions

- The review of this estimator is its own issue, not part of #13's pull request (#13's plan gate, 2026-11-22, decision 14).

- **Its own pull request, after #69's** (owner, 2026-11-25, #69's gate): split from backlog move 4, which carries #64 and #39. It follows the shape #39 sets.
- **One research file per model** (owner, 2026-11-25, #69's gate): this read is `research/bayesian_alignment_overlap.md`, beside the pattern file, and the check runs once per model's file.
- **After #52's read** (pull request #100, 2026-11-27): the planted-defects runner now reads `models` from the check, so a new model needs an entry and no edit to its cases; and #52's archive README (`planning/archive/2026-11-issue-52-removal-against-the-two-books/`) says what its review found four rounds running, which is where this read should start.

Relates to #13, #18, #39, #52, #69

The check's `models` now holds occupancy, multi-scale occupancy and removal; the sentence above that says it holds occupancy alone is from before #39 and #52.

Move 28 of `planning/backlog.md`: read batch 33 there before planning.

## Exploration (2026-12-31, at `1f97127`)

Each line is a measurement made while the plan was drafted, with what produced it.

- **The check as it stands.** `Rscript data-raw/bayesian_alignment_check.R <model>` for
  occupancy, multi-scale occupancy and removal, one at a time: PASS each, with 24, 30 and 21
  settings, 17 seconds for the three, the tree as committed.
- **The settings the check will ask of overlap: 18.** Counted by the check's own rule (the
  body's loop over exports, `recovery_bar`, `recovery_rule_overlap`, a small fit's checks and
  the logged run's flags), run on the loaded package in a script outside the repo:
  `pk_diag_boundary(distance)` 0.01, `pk_diag_gof(nsim)` 199, `pk_diag_gof(alpha)` 0.05,
  `pk_fit_overlap(level)` 0.95, `pk_fit_overlap(nboot)` 999, `recovery_bar[bias]` 0.02,
  `recovery_bar[coverage]` 0.9, `recovery_rule_overlap` `[detections]` 400, `[overlap_low]` 0.4,
  `[overlap_high]` 0.8, `[peaks]` 2, `[kappa]` 5, and the checks `optimiser`, `hessian`,
  `standard_errors`, `detections_a`, `detections_b`, `gof`. The small fit was 60 detections of
  each species, one peak each, `nboot = 0`: six rows, four of them not run.
- **Tripwires over overlap's files** (code lines, comments left out): `aic` on 3 lines, two of
  `R/fit-object.R` and `vcov = NULL, loglik = NA_real_, aic = NA_real_,` in `R/pk_fit_overlap.R`;
  `penal|prior|occuPEN` on none; `c.?hat` on the one shared line of `R/pk_diag_gof.R`. Over the
  three files that are overlap's and not the pattern's (`R/pk_fit_overlap.R`,
  `R/pk_sim_overlap.R`, `R/recovery-overlap.R`): `aic` 1, the others 0.
- **The number pool.** Share of the 1,001 values from 0.000 to 1.000 at three decimals that
  some cell rounds to: overlap's rows and the pattern's of the five CSVs 0.157 (941 values);
  with `recovery_interval.csv` whole 0.175; with that and `recovery_smoothing.csv` whole 0.515
  (4,256 values). For comparison, multi-scale's pool 0.195 and removal's 0.164.
- **Where the issue's numbers are.** 0.933 is `identical`'s mean in `recovery.csv` (0.93277);
  7 of 2,000 is its coverage, 0.0035; 4.3 and 2.4 points are `hundred` and `two_hundred`
  (-0.04287, -0.02361). 0.908 is the moved interval on `unequal` in `recovery_interval.csv`
  (the logged run has that design at 0.9095); the basic interval's misses there are 0.8865 and
  0.8885. The smoothing run's worst pairs (0.0131 at c = 1.5, 0.0155 at c = 1.25, both at 400
  detections) are in `recovery_smoothing.csv` and `research/recovery.md`'s table.
- **The books and the tools.** Both PDFs are under the Zotero storage folder at the keys the
  check names; `pdftotext` is on the path; cred 0.17.0, unmarked 1.5.2, pkgload 1.5.0, lintr
  3.3.0.1, overlap 0.3.9 and activity 1.3.4 are installed.
- **Other work on the same files.** #177 (move 25) and #65 (move 26) are each parked on a branch
  on origin, with no open pull request. Move 25 re-reads two pattern rows against the pages #83
  lists and edits the pattern file and the check's settings; move 26 moves "Activity overlap"
  out of `research/recovery.md`. A first listing of origin's branches here printed none, because
  its filter failed silently; `git ls-remote --heads origin` unfiltered shows both.
- **The help.** No line of `R/pk_fit_overlap.R` or `R/pk_sim_overlap.R` holds "independen" or
  "assum".
- **The planted defects.** The runner takes `models` from the check's own line and runs, for
  each model beside the pattern, its own file and its two pins. The fixture is written from the
  pattern's `choices`, so a pattern row added here reaches it. The check's two files hold 65
  lines with `bad(` today (3 and 62), one of them a comment, so 64 calls, as the runner counts.

## The Plan review (2026-12-31)

One reviewer, read-only, before the baseline: no blocker, 26 findings, each with its verdict in
`review-plan.md`. Probes made here before folding:

- `git show --stat f113d7db`: #13's commit to shared code changed `R/fit-object.R`,
  `R/pk_diag_boundary.R`, `R/pk_diag_convergence.R`, `R/recovery.R` and `data-raw/recovery_run.R`
  among files under `R/` and `data-raw/`, and not `R/pk_diag_gof.R`'s code.
- The smoothing run's margin from `research/recovery_smoothing.csv`: at 400 detections the
  worst pairs in range are 0.01545 at c = 1.25 and 0.01308 at c = 1.5, Monte Carlo errors
  0.00092 and 0.00089, so 1.25 is 0.576 of the larger past the tie line. `research/recovery.md`
  says 0.59, which the review traced to the bundle's unrounded values.
- `round(0.2205, 3)` is 0.22 in R, so 0.221, as the designs table prints `sharp_peaks`'s truth,
  is in no pool.
- `tests/testthat/test-recovery-bundle.R` digests `data-raw/overlap_smoothing.R` and
  `data-raw/overlap_interval.R` with their bundles.
- `vignettes/overlap.Rmd` states three things the estimate takes as given;
  `R/pk_history_times.R` has a section on events.
- `research/README.md` says 55, 37 and 35 choices; the last log has 56, 36 and 36 rows.

## Phase 1 (2026-12-31): the denominator, shown red

**The planted defects at the baseline.** `python3 data-raw/bayesian_alignment_mutate.py` at
`919d370`, the tree as committed, before any edit: 123 runs, `118 defects, 118 failed as expected;
ALL AS EXPECTED`, and `failures the check can report: 68 (64 bad() calls and 4 reasons a quote
fails); 66 seen red in a case`, the two not seen red being the two the runner excuses. 4 minutes
56 seconds, from 18:12:09Z to 18:17:05Z, with the machine's load not read. The check's settings
file was at md5 `4209c3e4`, its body at `711f04e6`, the page reader at `ae124521`. The counts are
the log of 2026-11-28's, so the three commits to these files since moved none.

**The three current models, with overlap's empty entry in the settings file**, one at a time:

| model | file's md5 | rows | settings | result |
|---|---|---|---|---|
| occupancy | `1f352ee6638ac0fc070ff64ce88c297e` | 56 | 24 | PASS |
| multiscale | `9f925d1387c4c1b0f8bb37b7dd97860c` | 36 | 30 | PASS |
| removal | `63ffb97effd4859e914fe91fb09d80c3` | 36 | 21 | PASS |

**The stub.** `Rscript data-raw/bayesian_alignment_check.R overlap` on a file with the three
headings and nothing under them, and an entry with no choice and no owner: exit 1, `FAILED: 24
problems`, `settings: 18 asked of the package`. The 24 lines are the 24 predicted (18 settings no
row owns, 2 and 2 for the pages, 1 for the numbers, 1 for the pattern's `aic` tripwire):

    FAIL no page of Rethinking is cited: the page check read nothing
    FAIL The pages read: 0 lines for Rethinking, not one
    FAIL no page of BDA3 is cited: the page check read nothing
    FAIL The pages read: 0 lines for BDA3, not one
    FAIL no number to three or more decimals was found: the number check read nothing
    FAIL the pattern's choice aic: 1 lines of this model's own files match /aic/, and its row was written against none of them: R/pk_fit_overlap.R: vcov = NULL, loglik = NA_real_, aic = NA_real_,
    FAIL the code has the setting pk_diag_boundary(distance) (0.01) and no row owns it
    FAIL the code has the setting pk_diag_gof(nsim) (199) and no row owns it
    FAIL the code has the setting pk_diag_gof(alpha) (0.05) and no row owns it
    FAIL the code has the setting pk_fit_overlap(level) (0.95) and no row owns it
    FAIL the code has the setting pk_fit_overlap(nboot) (999) and no row owns it
    FAIL the code has the setting recovery_bar[bias] (0.02) and no row owns it
    FAIL the code has the setting recovery_bar[coverage] (0.9) and no row owns it
    FAIL the code has the setting recovery_rule_overlap[detections] (400) and no row owns it
    FAIL the code has the setting recovery_rule_overlap[overlap_low] (0.4) and no row owns it
    FAIL the code has the setting recovery_rule_overlap[overlap_high] (0.8) and no row owns it
    FAIL the code has the setting recovery_rule_overlap[peaks] (2) and no row owns it
    FAIL the code has the setting recovery_rule_overlap[kappa] (5) and no row owns it
    FAIL the code has the setting check: optimiser (`optimiser`) and no row owns it
    FAIL the code has the setting check: hessian (`hessian`) and no row owns it
    FAIL the code has the setting check: standard_errors (`standard_errors`) and no row owns it
    FAIL the code has the setting check: detections_a (`detections_a`) and no row owns it
    FAIL the code has the setting check: detections_b (`detections_b`) and no row owns it
    FAIL the code has the setting check: gof (`gof`) and no row owns it
