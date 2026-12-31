# Findings — Read richness and sample coverage against Statistical Rethinking and BDA3 (#80)

## Issue context

**If we do it:** every choice in `pk_fit_richness()` and `pk_sim_richness()` has a row and a verdict in `research/bayesian_alignment_richness.md`, and `data-raw/bayesian_alignment_check.R` holds them. **If we never do:** the review covers the pattern through occupancy and multi-scale occupancy, and the one fit in peek that sets part of its wrapped package's output aside on a measurement is unread against the two books.

## Problem

#18 read the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* on single-season occupancy, and wrote a paragraph for richness that #14 was built to. #14 put the review of the estimator itself in its own issue (its plan gate, decision 17), as #39 does for multi-scale occupancy, #52 for removal and #56 for activity overlap.

What #14 measured that the review should read (`research/recovery.md`, "Richness and coverage"):

- **There is no model.** iNEXT's estimators are wrapped, with no likelihood, no design and no goodness-of-fit check: the convergence and goodness-of-fit rows are not run and say why. #18's paragraph says the nearest thing in the books is pooling the species' detection probabilities, and that counting species never seen is outside both.
- **The estimate is no lower bound.** The gate set a bar for a lower bound; a prototype showed the estimate above the truth from about 150 units, and the bar was withdrawn for the one a count is held to.
- **The interval is not the wrapped package's.** Richness's interval starts at the species observed, where iNEXT's starts above them wherever its estimate adds species, a choice made on measured coverage.
- **Sample coverage has no interval.** iNEXT's is built for the coverage surveys have on average, and was measured against a survey's own coverage before it was set aside.
- **The range of sizes was set by a rule written before its run**, read as written where it disagreed with the exploratory runs (a floor of 600 units).

## Proposed Solution

Add `richness` to `models` in `data-raw/bayesian_alignment_check.R`, write `research/bayesian_alignment_richness.md` in the shape #39 sets, with the rows the check then demands (every default of both exported functions, each element of `recovery_rule_richness`, the name of each check a fit comes back with), and re-run the check with its planted defects.

## Where to start

From the read of activity overlap (#56, merged 2026-12-31), the last read before this one:

- **Its archive:** `planning/archive/2026-12-issue-56-overlap-against-the-two-books/`. The README has what its four review rounds found and the wrong turns; `review-enumeration.md` shows the list that ended the review.
- **What its review kept finding:** a sentence written from another account of a fact (a finding, a search's snippet) and not from the fact, and a fact written twice and corrected in one place. #185 has seven lessons that are not in `research/lessons.md` yet.
- **The check has a setting this read needs.** `research/recovery_range.csv` and `research/recovery_range_theirs.csv` have no `model` column, so the entry names them in `csvs_own` for their numbers to count. Measure first the share of three-decimal values the pool then covers; overlap left one of its two files out on that measure.
- **A constant set at the top level of the model's file asks for no row by itself** (#186): `enumeration/constants_anchored.R` in the archive counts the ones no row cites.

## Decisions

- The review of this estimator is its own issue, not part of #14's pull request (#14's plan gate, decision 17).
- Its own pull request, after #69's: split from backlog move 4 at #69's gate (owner, 2026-11-25).
- One research file per model: `research/bayesian_alignment.md` stays the pattern, read on occupancy, and this read is `research/bayesian_alignment_richness.md` (owner, 2026-11-25, #69's gate).

Relates to #14, #18, #39, #52, #56, #69

Move 29 of `planning/backlog.md`: read batch 34 there before planning. After move 28 (#56).


## Exploration (2026-12-31, at `d7df1aa`, read-only)

The check on the four current models, one model at a time (no log is written for one model):

| model | rows | settings | page citations | numbers to three decimals | verdict |
|---|---|---|---|---|---|
| occupancy | 58 | 24 | 124 | 30 | PASS |
| multiscale | 36 | 30 | 57 | 17 | PASS |
| removal | 36 | 21 | 71 | 11 | PASS |
| overlap | 33 | 18 | 58 | 12 | PASS |

The settings the check's own rule finds for richness on the loaded package (a script outside the
repository that copies the body's loop over exports, the bar, the rule and the checks): 17.

- `pk_diag_boundary(distance)` 0.01, `pk_diag_gof(nsim)` 199, `pk_diag_gof(alpha)` 0.05
- `pk_fit_richness(level)` 0.95, `pk_sim_richness(n_visit)` 1, `pk_sim_richness(psi)` 1
- `recovery_bar[bias]` 0.02, `recovery_bar[coverage]` 0.9
- `recovery_rule_richness[units_low]` 600, `[units_high]` 2000, `[visits]` 1
- checks: `optimiser`, `hessian`, `standard_errors`, `coverage`, `seen_twice`, `gof`

The small fit used (seed 1, `pk_sim_richness(20, 40, p = c(rep(0.4, 5), rep(0.03, 15)))`) comes
back with those six checks: the three convergence rows and `gof` not run, `coverage` and
`seen_twice` passing.

Tripwires, counted as the body counts them (code lines, comments left out):

- `aic`: 3 lines over richness's ten files under `R/`, two in `R/fit-object.R` and one in
  `R/pk_fit_richness.R` (`vcov = NULL, loglik = NA_real_, aic = NA_real_,`); 1 over the three
  files that are richness's alone
- `penal|prior|occuPEN`: 0 over the ten, 0 over the three
- `c.?hat`: 1 over the ten (the line of `R/pk_diag_gof.R` that prints it), 0 over the three

The number pool, as the body builds it (magnitudes rounded to three decimals, of the 1,001
values from 0.000 to 1.000):

| pool | share covered |
|---|---|
| richness's rows of the five CSVs alone | 0.083 |
| richness's rows and the pattern's | 0.189 |
| `recovery_range.csv` alone (640 numeric cells) | 0.146 |
| `recovery_range_theirs.csv` alone (27 numeric cells) | 0.017 |
| the pool with `recovery_range.csv` | 0.277 |
| the pool with `recovery_range_theirs.csv` | 0.196 |
| the pool with both | 0.280 |

Richness has rows in `recovery.csv` (26) and `recovery_flags.csv` (91) and none in the other
three. Neither range file has a `model` column.

The constants richness's own files set at their top level, by parsing each file with the last
read's rule (every line of a constant holds a value but one of brackets, braces and commas alone,
or a comment; a line that opens a call counts):

| constant | file | lines | lines that hold a value |
|---|---|---|---|
| `richness_inext` | `R/pk_fit_richness.R` | 154 | 1 |
| `richness_floor` | `R/pk_fit_richness.R` | 178 | 1 |
| `recovery_spread_richness` | `R/recovery-richness.R` | 14 to 31 | 14 |
| `recovery_range_richness` | `R/recovery-richness.R` | 69 to 76 | 7 |
| `recovery_rule_richness` | `R/recovery-richness.R` | 134 | 1 |

What #14's merge (`b899acc`) changed in code every model shares, from its diff against its first
parent: `R/recovery.R` (`recovery_scales`, the `"point"` arm and the refusal of an unknown scale
in `recovery_meets_bar()`, `recovery_no_gof` gaining richness, richness's `recovery_sources`);
`R/utils.R` (`check_backend()` gains `version`); help text only in `R/fit-object.R` and
`R/pk_diag_sample.R`; `data-raw/recovery_run.R` (iNEXT's version printed and recorded, and the
bar's words for an estimate with no interval).

The planted-defects runner's last log (`data-raw/logs/bayesian_alignment/20261231_i56_bayesian_alignment_check_planted-defects.txt`)
ends: 70 failures the check can report (66 `bad()` calls and 4 reasons a quote fails), 68 seen
red; 125 defects, 125 failed as expected. The last commits to the check's four files are #56's.

Other branches on origin that edit files this plan edits: `177-backlog-move-25-two-questions-the-reads`
and `65-consolidate-research-recovery-md-one-sec`, neither with an open pull request. #177's
body holds three decisions open at its park and no answer.

Word counts by `wc -w`, tables included: `research/lessons.md` 3,107; the overlap file 5,913.

Installed packages, by the stale-install check: peek 0.9.0 where 0.11.1 is released (the check
loads the source tree); cred 0.17.0, current; iNEXT 3.0.2.

## The Plan review (2026-12-31), and the probes of its findings

The review is in `review-plan.md`. What was run here before a finding was folded:

- `list(` is a whole line of `R/recovery-richness.R` five times (lines 20, 47, 114, 160, 187), so
  line 20, one of the 24 lines the constants' script counts, cannot be an anchor.
- `data-raw/recovery_run.R` reads iNEXT's version at lines 67 and 269 with no guard, and line 81
  prints the bar's words for an estimate with no interval.
- The pattern's rows `bar` (a 95% interval covering in at least 0.90 of fits) and `bar_coverage`
  (a missing interval is a miss) say nothing of an estimate held to its bias alone.
- `research/references.md` says the pattern left three topics to the detection literature and has
  a row "species never seen"; 12 rows of `research/references.csv` are anchored in that file; the
  pattern file's limits point there.
- BDA3, read by `pdftotext` at the printed page plus 10: p. 349, ch. 13's exercises, exercise 5,
  "Estimating the number of unseen species", which runs onto p. 350 (118 species observed only
  once, 74 twice, 496 observed in all); p. 233, ch. 8's exercises, exercise 11,
  "Capture-recapture"; p. 80, exercise 6, "Binomial with unknown probability and sample size".
  P. 59, ch. 2's exercises, exercise 10, "Discrete sample spaces": the number of cable cars
  estimated from one car's number.
- The pool's share for each model with the pattern's rows: occupancy 0.132, multi-scale 0.196,
  removal 0.164, overlap 0.158 and 0.176 with its interval file, richness 0.189. The values of
  `recovery_range_theirs.csv` from 0 to 1 that are in no other pool of richness's, the range
  file included: 0.730, 0.780, 0.902.
- The backlog has a research file over the 3,000-word line gain no net length (its batches on
  the readers), and #185 says the last read's seven lessons were kept out of the file.
- `vignettes/richness.Rmd`, lines 314 to 321: three things the estimate takes as given, the third
  that the species are told apart correctly and the community does not change while the survey
  runs; the help of `pk_fit_richness()` has the first two.
- In `tests/testthat/test-recovery-richness.R` the line holding the `coverage` flag to 0 is at
  lines 43, 72, 148 and 163.
