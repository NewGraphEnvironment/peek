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

## Phase 1 (2027-01-01 UTC): the denominator, shown red

Resumed on the M4 Max from the parked baseline `c28d306`; `origin/main` had not moved from
`d7df1aa`, so no plan file changed and the plan stands. The issue's body has no answers
subsection and the plan no open decision.

### What the last read's lessons change here

From #185's seven, the archive README of the read before this one and its closing list
(`planning/archive/2026-12-issue-56-overlap-against-the-two-books/`):

1. **A correction is written from the thing.** Each row's sentence about the code is written
   after a run of the code (Phase 3's second box), each sentence about a book with its page
   open, and a fix to a finding starts from the line, page or cell again, not from the finding.
2. **A fact with several copies is corrected at every copy.** Before a count or a page is
   changed, a grep for it in digits and in words over `research/`, `CLAUDE.md` and the check;
   the copies of the sentence on species never seen are listed before one is touched.
3. **A hold on a number covers every copy of it.** The closing list's script counts a number's
   tokens in the file and needs each inside a named phrase.
4. **A hold on a number also holds what it is of.** The phrase held carries the size, spread or
   design with the number.
5. **A superlative and a count come from one population.** A sentence with "least", "most",
   "largest" or "furthest" names the rows it was taken over (the eight sizes of one spread, the
   13 designs), and the count beside it is of the same rows.
6. **An anchor on a constant's line sits on a row that says something of that line**, and every
   value line is counted by parsing (decision 10): the anchors are placed while the rows are
   written, not added after a count.
7. **A "read by round N" cell is written by round N**, and an issue's sentences are run on
   their pages before it is filed.

From the archive README's wrong turns: a sentence that says a book has nothing of a thing is
the kind that was found wider than its search three times, so each such sentence here is
either written as what the searches found, with the families, or cut; and a comment in the
code is not evidence for the sentence written from it.

### The state the branch starts from

`Rscript data-raw/bayesian_alignment_check.R <model>`, one model at a time, at `c28d306`, the
tree as committed: each PASS.

| model | file's md5 | rows | settings | page citations | numbers |
|---|---|---|---|---|---|
| occupancy | `44819587f922242d481c6e44f247f94a` | 58 | 24 | 124 | 30 |
| multiscale | `9f925d1387c4c1b0f8bb37b7dd97860c` | 36 | 30 | 57 | 17 |
| removal | `63ffb97effd4859e914fe91fb09d80c3` | 36 | 21 | 71 | 11 |
| overlap | `de34a3ccae6daa3c4c36a7644a9a2831` | 33 | 18 | 58 | 12 |

The pool's shares, measured again (0.189, 0.277, 0.196, 0.280, with 640 and 27 numeric cells
in the two range files), by this script, run from the package root:

    csvs <- c("recovery.csv", "recovery_flags.csv", "recovery_gof.csv", "recovery_starts.csv", "recovery_states.csv")
    cells <- function(f, models = NULL) {
      d <- utils::read.csv(file.path("research", f), stringsAsFactors = FALSE)
      if (!is.null(models)) d <- d[d$model %in% models, , drop = FALSE]
      v <- unlist(d[vapply(d, is.numeric, logical(1))], use.names = FALSE)
      v[is.finite(v)]
    }
    grid <- round(seq(0, 1, by = 0.001), 3)
    share <- function(v) round(mean(grid %in% unique(round(abs(v), 3))), 3)
    base <- unlist(lapply(csvs, cells, models = c("richness", "occupancy")))
    range_v <- cells("recovery_range.csv")
    theirs_v <- cells("recovery_range_theirs.csv")
    share(base); share(c(base, range_v)); share(c(base, theirs_v)); share(c(base, range_v, theirs_v))

### The planted defects at the baseline

`python3 data-raw/bayesian_alignment_mutate.py` at `c28d306` (started 2027-01-01T01:54:55Z;
"the working tree is as committed"; the check's md5 `1763004aa98340d017c29405b7aeb37a`, its
body's `5755a99f79da767616de33750906a065`). Its last lines:

    failures the check can report: 70 (66 `bad()` calls and 4 reasons a quote fails); 68 seen red in a case
    125 defects, 125 failed as expected; ALL AS EXPECTED

131 runs (lines that begin "as expected"), as read before the run: 131 runs, 125 defects, 68
of 70.

### The failing test

`"richness"` added last to `models`, with an entry `reviews$richness` that has its `file`,
`n_quotes` and `n_pages` at 0, a `tiny_fit` and nothing else, and a stub
`research/bayesian_alignment_richness.md` holding only the three headings the check reads.
`Rscript data-raw/bayesian_alignment_check.R richness` then ends `FAILED: 23 problems`, the
23 predicted, and `settings: 17 asked of the package`:

- 17 lines "the code has the setting ... and no row owns it": `pk_diag_boundary(distance)`
  (0.01), `pk_diag_gof(nsim)` (199), `pk_diag_gof(alpha)` (0.05), `pk_fit_richness(level)`
  (0.95), `pk_sim_richness(n_visit)` (1), `pk_sim_richness(psi)` (1), `recovery_bar[bias]`
  (0.02), `recovery_bar[coverage]` (0.9), `recovery_rule_richness[units_low]` (600),
  `[units_high]` (2000), `[visits]` (1), and the checks `optimiser`, `hessian`,
  `standard_errors`, `coverage`, `seen_twice`, `gof`
- "no page of Rethinking is cited" and "no page of BDA3 is cited" (2)
- "The pages read: 0 lines for Rethinking, not one" and the same for BDA3 (2)
- "no number to three or more decimals was found" (1)
- "the pattern's choice aic: 1 lines of this model's own files match /aic/, and its row was
  written against none of them: R/pk_fit_richness.R: vcov = NULL, loglik = NA_real_, aic =
  NA_real_," (1)
