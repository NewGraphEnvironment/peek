# Review round 9: the merge of `main` (`ca55987`), `gof_skip.pk_multiscale` (`631ac04`), the article on #45's rule (`0cf6e16`)

Reviewed at `0cf6e16`, 2026-11-21 08:14Z to 08:34Z, in detached worktrees under `/tmp/peek-r9/`
(removed). Nothing in the checkout was touched but this file. An untracked
`data-raw/logs/bayesian_alignment/20261121_bayesian_alignment_check.txt` (08:21:30Z, PASS, "the
working tree is as committed") is in the checkout: it is not mine (my run of the check set `MD=`,
which writes no log, and ran in my copy).

Verdict: **no defect in `R/`, the tests, the scripts, the CSVs or the bundles.** Two sentences of
the article's new opening are false as quantified, one protocol the new skip does not read is
measured and unsaid, and seven places of prose around the three commits are stale.

## Checklist read

- The index, whole.
- `code-check-python.md` in full (nothing in these commits is Python).
- `code-check.md`: the prose of all fourteen H3 under `## Mechanisms` (tables and evidence blocks
  skipped); under "Rules that stand alone", "Documentation Staleness" and "An assertion that
  matches an interpolated value cannot see the claim around it".
- `code-check-r.md`, in full: "Read-back shape must match write-back shape", "ggplot2 legends and
  labels", "A duplicate knitr chunk label fails the build", "Inserting a helper between a roxygen
  block and its function rebinds `@export`", "Tests that silently do not run", "testthat counts an
  uncaught error under `error`", "A `skip_if_not()` skips only its own `test_that()` block",
  "`expect_gt()` and friends take no `info` argument", "Under `R CMD check`, tests run from a temp
  dir", "`ifelse()` with an all-NA test", "`tolerance` in testthat is RELATIVE",
  "`expect_false(identical(x, y))`", "`paste()` with a zero-length argument",
  "`vapply(..., USE.NAMES = FALSE)`", "`c(name = x)` keeps `x`'s own name", "`kable()` with no
  `format`", "Moving prose into a code chunk", "`identical()` on two reader results",
  "`data.frame()` recycles a scalar".
- `code-check-shell.md`: "`git diff a..b` compares TIPS", "A verification command can be shadowed
  by a shell function or alias" (it was: `diff` is a function here that wraps `git diff`, and my
  first CSV comparison counted nothing; every comparison below was redone with `/usr/bin/diff` or
  `cmp`).
- `code-check-spatial.md`: index only; nothing here is spatial.

## A. The merge (`ca55987`)

**Nothing from either side was lost or doubled.** Two stale sentences, in the findings.

How it was checked:

- The merge replayed in a scratch worktree (`git merge --no-commit b4ecf04` on `8f4824c`): the
  same 14 conflicts. Every file git merged without a conflict is byte for byte the automatic
  merge, bar the three renamed logs and the two citations of them in #11's archive README, which
  were re-pointed. So `R/recovery-occupancy.R` (the alias `recovery_gof_sim_occupancy`),
  `data-raw/bayesian_alignment_check.R`, `CLAUDE.md`, `README.md`, `vignettes/peek.Rmd` and
  `tests/testthat/test-recovery-occupancy.R` hold both sides' changes and nothing else.
- `data-raw/recovery_run.R`: the model-neutral block carries `ran`, both `NA` rates and the three
  log lines. Its occupancy columns come out in main's order (the scenario's fields, then
  `datasets`, `nsim`, `ran`, `rejected`, `median_p`).
- `data-raw/recovery_tables.R`: run in my copy at `0cf6e16`, it rewrote 16 tables and left
  `research/recovery.md` with no diff, so every table is what the CSVs and bundles give, and
  `one_run()` holds both bundles to all six CSVs (the CSV's `samples`, `replicates`, `theta` are
  blank in occupancy's rows; `visits`, `turnover` in the multi-scale ones).
- CSVs (`/usr/bin/diff`): the occupancy rows of all seven files are main's (`b4ecf04`), and the
  multi-scale rows of all but `recovery_gof.csv` are the branch's (`8f4824c`); in that file the
  three scenarios that do not stop keep 0.045/0.47, 1/0.01, 0.02/0.51.
- `tests/testthat/test-recovery-bundle.R`: the three expectations are inside the per-model loop.
  `devtools::test(filter = "recovery-bundle|pk_diag_gof|pk_fit_multiscale")` in my copy: 74 tests,
  0 failed, 0 errors, 1 skipped (the expected `goccu()` skip).
- `data-raw/recovery_mutate.R`: 338 rows, no duplicate id, every `edits[[i]][1]` found exactly
  once in its `file` at `0cf6e16`, every `tests` filter part matches a test file. Row for row the
  merge is main's 236 and the branch's 327 (333 distinct); the four rows that differ from main's
  are the branch's re-pointed ones (`state-boundary-kept`, three `history-*`).
- `research/recovery.md`: against main's file only the header, the status and the `built` values
  differ; against the branch's only the header, the `built` values, the two goodness-of-fit tables
  and bullets, and "Neither table has run" (rewritten). main's "0, 15 and 4 of 40 for the first,
  second and fourth scenario" is kept.
- `NAMESPACE` and `man/`: `devtools::document()` in my copy changes nothing.
- `_pkgdown.yml`: main's, with no `articles:` block; `pkgdown::check_pkgdown()` is clean; the three
  articles render (`multiscale`, `occupancy`, `peek`). The README and `peek.Rmd` link no
  `records.html`.
- Logs: main's three keep their names and bytes (`cmp` against `b4ecf04`), and the branch's are
  byte for byte under `20261118_02_bayesian_alignment_check.txt`,
  `20261118_03_recovery_run_occupancy.txt` and `20261120_02_recovery_run_occupancy.txt`; each
  sequence number follows start time. `data-raw/logs/recovery_run/README.md` and #11's archive
  README name the right files.
- `data-raw/bayesian_alignment_check.R` run in my copy at `0cf6e16` (`MD=` set, so no log): PASS,
  53 rows on their lines, 34 numbers, 24 settings.

## B. `gof_skip.pk_multiscale` (`631ac04`)

**The code is right, the tests can fail, and every mutation row is noticed by the tests it
names.** One protocol it does not read, in the findings.

- `multiscale_after_positive()`: on 4,000 random arrays (each dimension 1 to 5, `NA` scattered,
  whole sites and whole samples `NA`, with and without dimnames) it equals a cell-by-cell loop,
  keeps `dim(y)`, and `recovery_stop_multiscale()` equals the function it replaced
  (`631ac04^`); 0 mismatches. On 200 simulated surveys the two are `identical()`, the `truth`
  attribute included. `rep(first, dim(y)[3])` is aligned: `first` is sites by samples and the
  third index varies slowest.
- `multiscale_stopped()` is `occupancy_stopped()` read per sample; it agrees with the loop on
  the same 4,000 arrays.
- `fit$data$y` exists on a `pk_multiscale` fit and is the array after sites with no sample are
  dropped, as integers, with no `truth` attribute (checked on a survey with one site all `NA`).
- The roxygen paragraph of `pk_fit_multiscale()` is true of the code.
- Mutation rows, each applied in a copy (`RESULT failed errors tests`):

  | row | `test-pk_fit_multiscale.R` | the three stop tests of `test-recovery-multiscale.R` |
  |---|---|---|
  | `ms-stop-rule` | 16 failed: the pattern test, the row test | red: the 40 surveys, the designs-and-scenarios test, `stop_after_positive` at the bar |
  | `ms-gof-skip-never` | 10 failed: the row test | 2 failed: the 40 surveys |
  | `ms-gof-skip-any-missing` | 7 failed: the pattern test | 2 failed: the designs-and-scenarios test |
  | `ms-gof-skip-only-pure` | 2 failed: the pattern test | green (the row names only `pk_fit_multiscale`) |
  | `ms-gof-skip-none-left` | 4 failed: the pattern test | green (the row names only `pk_fit_multiscale`) |
  | `ms-gof-scenario-no-stop` | 11 failed: the row test | 5 failed: all three |

  With no mutation the three recovery tests pass (0 failed of 3).

## C. The article, the research section, NEWS (`0cf6e16`)

**Figures, tables and every guard I traced are right; two sentences of the opening claim more
than was measured.**

Held, with the value I computed:

- Rule: no share as a decimal or "N in 10" in the rendered prose, tables or axes; no signed
  difference; "percentage points" first at "How close does it come?" with 48% to 52%, 13% to 17%
  and "not 2% of the truth, which at 50% would be 49% to 51%", then once more; "bias" defined
  once, not a column or an axis; `description:` in the front matter; no duplicate chunk label.
- Figure 1: marks are `b$summary`'s `truth` and `mean` for the 26 rows other than `psi x theta`;
  all inside 0 to 1; the three covariate rows read 37.8%, 57.4%, 75.0% from the top; no dot sits
  under another row's circle; the caption names the circle, the dot, the line and both colours.
- Figure 2, recomputed from `y` and its truth: sites 49 at none (10 missed, 39 absent), then 18,
  9, 4; samples 192 at none (10 missed, 65 with no DNA at a site that held the species, 117
  absent), then 18, 19, 11. Orange, mid-blue and grey are the parts the caption says. One axis
  serves both panels because `n_sample == n_replicate`, which is guarded.
- "The farthest ... 50.8% where the truth is 50.0%" (`long_weak` psi, bias 0.0081, the widest
  printed gap of 17 rows); "94% to 97%" (0.9430 to 0.9655).
- "Was it here?": farthest `long_weak` site, 15.7% against 14.0% (bias 0.0175); lowest coverage
  0.9464, printed 94.6% "or more", all ten within 0.025 of 0.95; calibration 0.0171, so 14.0%
  held. Each guard is over all ten states.
- Goodness of fit: `stops` has `ran` 0 and no rate in the bundle, the CSV and the log ("the check
  was not run on any of 200 surveys"); the other three ran on 200.
- `research/recovery.md`'s rewritten bullet: 200 of 200 rejected in the logs of 2026-11-18 (both)
  and 2026-11-20; the samples table of `20261121_` is line for line `20261120_04_`'s.

## Findings

- **[severity: bug]** C. `vignettes/multiscale.Rmd:221-222` — "surveys where the truth is known
  were simulated, 2,000 of each kind" heads an answer whose second, third and fourth bullets
  quote kinds simulated 10,000 times. The floor surveys (bullet 2), "62% where the truth is 50%"
  (bullet 3) and "27% of the surveys with two samples" (bullet 4) are `at_floor`, `few$two$mean`
  and `few$two$flagged` from `samples_multiscale.rds`, whose `built$reps` is 10000; line 943 of the
  same article says "simulated 10,000 times". The guard beside `reps`
  (`all(s$reps == b$built$reps)`) covers the recovery bundle's eight kinds only. The sentence is
  occupancy's, where every kind is from one bundle.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: bug]** C. `vignettes/multiscale.Rmd:239` — "On the other surveys tried it is off,
  in three ways." One other survey tried is not off, and the article says so at lines 998-1000:
  three samples at 30 of 100 sites and one at the rest, DNA in 60% of samples. In
  `sb$kinds` it is `in_rule` FALSE, `meets` TRUE, mean 0.5076, margin +4.3, and it is a case of
  the first "way" (too few samples at a site). No guard covers the set the sentence names.
  `occupancy.Rmd:140` guards the same words ("every hard design, each named once") and lists its
  surveys; here the set also holds the six kinds of the samples bundle outside the conditions.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** B. `R/pk_fit_multiscale.R:716` (`multiscale_stopped()`), and what
  `?pk_fit_multiscale`, the article (lines 1014-1020) and `research/recovery.md:974-983` say of it
  — a laboratory that runs replicates in batches and stops after a batch with a positive is not
  read as stopping, and the check then fails sound surveys. Measured on the `holds` scenario (40
  sites, 5 samples, 6 replicates, seed 61, 40 surveys, `nsim = 39`), replicates 4 to 6 not run
  where any of 1 to 3 was positive: `multiscale_stopped()` FALSE on 40 of 40, the check rejected
  40 of 40, estimates sound (means 0.494, 0.596, 0.398). Re-running only the samples with exactly
  one positive of three: FALSE on 40 of 40, rejected 38 of 40. PCR replicates are usually run
  together, so this is nearer the common case than one replicate at a time. The research file
  gives only the other direction for this model ("a survey that planned fewer replicates"), and
  the article's "A laboratory that stops running a sample once one of its replicates is positive"
  reads as covering it. Nothing to change in the rule (#38 is the named rule); the three texts
  should say it.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** B. `R/pk_diag_gof.R:10-31` — `?pk_diag_gof` still describes the
  statistic and the skip for an occupancy fit only ("an occupancy fit's check is therefore not
  run", "see [pk_fit_occupancy()]"), and `pk_fit_multiscale()`'s new paragraph sends the reader
  there ("see [pk_diag_gof()]"). Not false, but the shared help page now covers one of its two
  callers.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"
- **[severity: fragile]** C. `NEWS.md:9` — "is not run where no sample had a replicate run after
  its first positive" drops the second condition (`any(after)`: some sample had a replicate
  left). As written it covers a survey with every replicate run and each first positive on the
  last replicate, or with no positive, where the check does run. #21's entry two lines down, the
  roxygen and the article all carry "and some ... had one left".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** C. `research/recovery.md:3-5` — the header was not moved. It says
  occupancy's logged run was "made again on 2026-11-20 for #21" and "multi-scale occupancy's on
  2026-11-20"; both `built` tables below it now read `631ac04`, 2026-11-21, and the
  goodness-of-fit CSV changed again.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** C. `research/recovery.md:528-553` — the mutation paragraphs do not hold
  `631ac04`'s rows. "#11 added 97 rows" and the last paragraph ("the script holds #21's and #35's
  rows and #11's") name no count; the script has 338 (226, #35's 4, #21's 6, #11's 97, and 5 for
  the multi-scale skip), and `ms-stop-rule` was re-pointed to `R/pk_fit_multiscale.R`.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** B and C.
  `planning/archive/2026-11-issue-11-multiscale-occupancy/README.md:27-28, 63-64, 105, 110-112, 115`
  and `task_plan.md:245` — the archive still says the opposite of the tree. Lines 27-28 and 63-64
  give the check as rejecting "every sound survey run under a stop-at-first-positive rule" and
  "1.000 under a stopping rule"; 110-112 and the unticked box at `task_plan.md:245` list
  `gof_skip.pk_multiscale` as owed, "(#21's generic is not on `main`)"; 115 says 327 rows; the
  Evidence list has no `20261121_*` log and calls `_04_` the run of record for a bundle now built
  by `20261121_`. `progress.md` was brought up to date in `0cf6e16`; these two files were not.
  - **Rule:** none
- **[severity: fragile]** A. `data-raw/logs/recovery_run/README.md:55-58` — "From peek#35's runs of
  2026-11-18 the header of a run ... names the machine", with one exception named
  (`20261118_02_recovery_run_occupancy.txt`, "started earlier that day"). The merge put three
  more logs beside that sentence that started later that day and name no machine:
  `20261118_03_recovery_run_occupancy.txt` (17:49:22Z), `20261118_recovery_run_multiscale.txt`
  (18:06:19Z), `20261118_02_recovery_run_multiscale.txt` (18:43:11Z); #35's run started
  17:14:23Z. `grep -c '^platform \|^cpu '` is 0 in each.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** A. `planning/archive/2026-11-issue-11-multiscale-occupancy/review-round4.md:182`,
  `review-round5.md:198`, `review-round6.md:278` — three reviewer reports cite the branch's logs by
  the names they had before the merge, and each name is now main's file:
  `20261118_bayesian_alignment_check.txt`, `20261120_recovery_run_occupancy.txt`, and
  `20261118_02_recovery_run_occupancy.txt` "(blob `eb89a53`)", where `eb89a53` is now
  `20261118_03_...` and `_02_` is `0e008fc`. The archive README's
  `data-raw/logs/bayesian_alignment/20261118_*` also now matches two of #21's logs. These are
  records of what was true when written; one line in the README saying the three logs were renamed
  at `ca55987` would keep them readable without editing them.
  - **Rule:** none
- **[severity: fragile]** C. `vignettes/multiscale.Rmd:751-753` — the branch not taken at this
  bundle would print "at most N in 1,000 of the fits", the form #45's rule bars.
  `occupancy.Rmd` has no such branch. It prints only if a standard design flags a fit.
  - **Rule:** none
