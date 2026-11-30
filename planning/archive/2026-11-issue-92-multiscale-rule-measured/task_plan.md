# Task: Backlog move 7: Multi-scale's rule, measured where it claims, and a driver for the runs (#92)

**If we do it:** the rule for a standard multi-scale design names only surveys measured to meet the bar, over the range of occupancy it claims, and the long runs behind it are started and collected by a script. **If we never do:** the rule keeps one floor, 0.96, that admits a survey measured to miss and turns away one measured to meet, claims occupancy from 0.3 to 0.7 on measurements at 0.5 only, and each branch that pays for the runs writes its driver again.

## Context

The rule for a standard multi-scale design has one floor on site detection, 0.96, which admits
a survey measured to miss (35 sites, two samples) and turns away one measured to meet (three
samples at 0.93), and it claims occupancy from 0.3 to 0.7 on measurements at 0.5 only. Each
branch that pays for the long runs has written its driver again from prose (three so far).
Move 7 carries two batches in one pull request: batch 7 (#91) promotes the run driver to
`data-raw/`, and batch 8 (#88, #86, #90, #89) settles the rule's form and range by rules
written before their runs, measures shared water on two more designs, and gives the two-starts
counts a seeded producer. One pull request, because all four members of batch 8 move the
digest of the same three bundles (`R/recovery-multiscale.R`, the samples script, the
shared-water script), so a split would pay for the runs twice; the owner kept move 7 as one
move at the go (2026-11-26). No exported function is added or changed.

## Decided at the gate

Owner, 2026-11-26, each answered as a question before this plan was written:

- **#88, a rule decides the wording.** The floor on site detection is read on three samples at
  every site (0.93 on the grid already measured). "At least half the sites with three or more
  samples" stands only if every weakest survey that wording admits is inside the bars by 2
  Monte Carlo errors: three samples at half the sites and two at the rest, at a site detection
  of 0.93 and 0.96, at 35, 40 and 60 sites (p 0.6); and three at half with one at the rest, at
  0.93, at 35, 40 and 60 sites, with p 0.9. Any cell outside makes the wording "every site",
  and `goby_like` becomes a hard case with the numbers it has. The form was chosen on results
  (the three-sample reading was seen before it was proposed), and the write-up says so.
- **#86, the range narrows by a grid.** Occupancy at 0.3, 0.4, 0.6 and 0.7, with three and
  with five samples at every site, at the floor on site detection, at 35, 40 and 60 sites.
  Each end of the range is the farthest measured value from 0.5 at which every cell at it, and
  at every value between it and 0.5, is inside by 2 errors. Where 0.4 or 0.6 misses, that end
  falls back to 0.5 and the owner is told. The floor on site detection does not vary with
  occupancy.
- **#90, two designs inside the new rule.** `fewer`: 40 pairs, 3 samples a site, theta 0.65
  (site detection 0.940). `rarer`: 40 pairs, 9 samples a site, theta 0.3 (0.949). Replicates,
  psi and p as the design measured now. The control of each must meet the bars, as now.
- **#89, a seeded script and its log**, and the numbers the pages print become the script's.

Decided in the plan (mechanism; named here, not asked):

- **The driver's names:** `data-raw/runs_launch.sh`, `data-raw/runs_collect.sh`,
  `data-raw/runs_compare.R`, and the one list, `data-raw/runs_list.tsv`, read by all three.
  Noun `runs`, since the list holds more than `recovery_run.R` (the samples, shared-water,
  overlap and richness scripts). A fourth file, `data-raw/runs_collect-check.sh`, shows each
  refusal red on a stub list, as `bayesian_alignment_mutate.py` and `references_mutate.R` do
  for their checks.
- **The driver runs on one machine.** Driving it from another machine stays as #35's and #21's
  archives describe; no remote wrapper is written.
- **The rule's form is data.** `recovery_rule_multiscale` gains `samples` (the samples a site
  that `resampled` counts), first at 2 with nothing else changed, so applying the answers
  later changes numbers only: `detected`, `samples`, `resampled`, `psi_low`, `psi_high`.
- **A cell the wording does not admit is not measured.** Three samples at half the sites and
  one at the rest reaches a mean site detection of 0.93 only with theta above the rule's 0.9
  at p 0.6 (0.918 to 0.922), and of 0.96 only above 0.9 at any p. So that line is measured at
  p 0.9, at 0.93 alone (theta 0.860 to 0.863). By arithmetic, not by a run. "Half" is the
  ceiling: 18 of 35 sites, 20 of 40, 30 of 60.
- **`runs_compare.R` takes a git ref or a directory**, and reads each bundle there beside the
  working tree's: a ref for what `main` has, a directory for the evidence run's bundle, which
  is at no ref.
- **Names kept, and what they now mean** (the Plan review asked; decided here as mechanism,
  on objects that are internal and rebuilt by every run): the rule's `resampled` keeps its
  name and is the share of sites with at least `samples` samples; the samples script's line
  `grid` stays the line the floor's rule reads, now three samples a site, and `context` the
  other, now two. The log directory's README gets a dated sentence, since older logs carry
  the same labels the other way round.
- **A shared-water design whose control misses is dropped, not replaced** (the Plan review
  asked what is run instead): its control's numbers are reported as a miss in
  `research/recovery.md` and in #90's body, the script is run again without it, and no design
  is chosen after a result. A check that does see dependence on a new design goes to the owner
  and is not built here (#90: no change under `R/`).
- **Not taken:** a floor on site detection that depends on occupancy (#86's second option): a
  second form to measure, at twice the kinds.

What may move, said before the runs (the final runs are held to this by `runs_compare.R`):

- `recovery_multiscale.rds`: `rule`, `digest`, `built`. Every number of all eight designs is
  identical, and with the wording at "half" `git diff` shows no change in
  `research/recovery*.csv`.
- The same bundle where the wording is "every site" (`goby_like` hard): its `kind` in the
  bundle and in `recovery_designs.csv`, `recovery.csv` and `recovery_states.csv`, with its
  numbers as they were; its row gone from the starts table and `recovery_starts.csv`, and the
  other three standard designs' starts drawn from another place in one stream
  (`data-raw/recovery_run.R:190`), so 0.000 is expected again and not promised; the
  `fingerprint`, which is of the standard designs and of a fit of the first of them
  (`R/recovery.R:245`), so it loses `goby_like`'s rows and its fit becomes `balanced`'s.
- `samples_multiscale.rds`: the 42 kinds it has keep every number; their `in_rule` and
  `resampled` are re-read on the new rule; 30 of them trade the labels `grid` and `context`,
  and the rows' order changes; `kinds` gains the columns `psi` and `p`; 36 kinds are new (9
  for the wording, 27 for the range); `form` and `range` are new parts beside `floor`, whose
  `choice` is now the three-sample reading and `context` the two-sample; `rule`, `built` and
  `digest` move.
- `shared_multiscale.rds`: the eight kinds of the design it has keep every number; 16 are new;
  `kinds` gains `design`, `samples` and `theta`; `facts` changes shape (the article reads
  `sh$facts$samples`, `$theta`, `$pairs`, `$psi` and `$p` by name, `vignettes/multiscale.Rmd:1273`,
  and `tests/testthat/test-recovery-bundle.R:324` holds its names); `rule`, `built` and
  `digest` move.
- None of the seven other bundles, and no other model's CSV row: `R/recovery-multiscale.R` is
  in multi-scale's sources alone, and `R/recovery.R`, `R/utils.R` and `data-raw/recovery_run.R`
  are not edited.

Budget, on the machine the bundles name (Apple M4 Max): the evidence run of the samples script
alone, about an hour (78 kinds where 42 took 41 minutes beside nine other runs); the final
runs side by side, about an hour and a half; the whole mutation table, 1.5 to 2.2 hours at 4
workers. The live recovery file gains no fit, so `R CMD check` on GitHub's runners is as it is.

## Phase 1: Batch 7, the driver for the logged runs (#91)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 92 92-backlog-move-7-multi-scale-s-rule-measur --batch 7`, with `T` set first by `source <the conventions repo's checkout>/skills/_shared/<conventions repo>_shared.sh; T=$(<conventions repo>_published_tree <the conventions repo's checkout>)`: it is a function of that file, not a command. On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] `data-raw/runs_list.tsv`, a row a run: `name`, `command` (what follows `Rscript`), `log_dir`, `log_stem`, `bundle` (empty where a run writes none), `merge` (the model `recovery_run-merge.R` merges, or empty), `csv` (other `research/` CSVs to copy, or empty). Ten rows from `planning/archive/2026-11-issue-68-multiscale-open-questions/scripts/launch.sh` and `collect.sh`: occ, ms, rem, ovl, rich, samples, shared, smoothing, interval, range.
- [x] `data-raw/runs_launch.sh <commit> <directory> [name ...]`: every listed run by default, or the named ones; a clone a run at the commit, each named `peek`, a port each (`R_PARALLEL_PORT`), `caffeinate -i`, `<directory>/<name>/run.log` and `rc`, `launched`, `finished` and the names started written to the directory; prints the machine's load first. No `declare -A` and no machine's path in the shebang: the list is read line by line, so `/bin/bash` 3.2 runs it. `REPO` defaults to the checkout it is run from.
- [x] `data-raw/runs_collect.sh [--logs-only] <commit> <directory>`: the runs the launch named. Its refusals, each before anything is copied: a run's `rc` not 0; a clone not at the commit; a log with no line `commit <sha>` of that commit; a log with no line starting `finished `; a log with no line `started <stamp>` to date it by; the checkout not at the commit; uncommitted changes under `R`, `DESCRIPTION`, `NAMESPACE`, `data-raw`, `inst`, `research` or `tests`; no branch to name the log by (`log_path()` of `data-raw/log_name.R`, called through `Rscript -e`, gives `NA` on a detached HEAD or a branch with no issue number: only its `_i<N>` segment is taken, since its date is today's). Then each bundle, each log named `<day>_i<N>_<stem>.txt` with `<day>` the run's UTC start date (a sequence segment where the name is taken), the merged rows through `data-raw/recovery_run-merge.R`, and the listed CSVs. `data-raw/recovery_run-merge.R:15` holds the five names `occ`, `ms`, `rem`, `ovl` and `rich` itself and is not edited: the collect builds the merge directory under the list's `name` for each row whose `merge` is set. With `--logs-only` the logs alone are copied, for a run whose bundle is not kept (Phase 4).
  - Review: `--logs-only`, the eighth refusal, the three line formats and the merge's own copy of the names were not in the plan as approved.
- [x] `data-raw/runs_compare.R <ref or directory> [name ...]`: for each listed bundle, the one at the ref (`git show`) or in the directory against the working tree's: identical but for `built` and `digest`, or the parts that differ; for a part that is a table with a key, the rows new, the rows gone, and for the rows in common whether every number is identical, with the largest change; whether the machine is the same and the digest moved. The keys: `design` for a logged run's tables; `sites`, `samples`, `several`, `theta`, `psi` and `p` for the samples bundle's kinds; `samples`, `theta`, `correlation` and `carry` for the shared-water bundle's. A key column the older bundle lacks is filled from that bundle's `facts`. Generic: the comparisons special to #68 in the archived `compare.R` are not carried.
- [x] `data-raw/runs_collect-check.sh`: a stub list and stub runs in a scratch clone; one launch and collect that pass, then each refusal above planted in turn and required to fire, `--logs-only` shown to copy no bundle, and the list's rows with a `merge` held to the five names `data-raw/recovery_run-merge.R` reads, ending `k of k refusals shown`. Its output kept as `data-raw/logs/recovery_run/<day>_i92_runs_collect-check.txt`.
- [x] `data-raw/logs/recovery_run/README.md`: what the three scripts are, the list they read, and what each kept file of theirs is.
- [x] `shellcheck` on the three shell scripts where it is installed (it was not on the machine the plan was written on: say so in the report, and do not install it); `bash -n` under `/bin/bash`.

## Phase 2: Batch 8, the rule's form as data and the three rules that choose, before any run (#88, #86)

- [x] Before building: `bash "$T/skills/_shared/members_check.sh" "$(git remote get-url origin)" 92 92-backlog-move-7-multi-scale-s-rule-measur --batch 8`, with `T` set as in Phase 1. On a non-zero exit or any line but `FREE`, build nothing of this batch: write the line under `## Open decisions` and stop.
- [x] Tests first, in `tests/testthat/test-recovery-multiscale-designs.R`, on tables made by hand as the floor's are: the facts of each rule as this gate wrote them; `recovery_form_choose()` (every cell inside gives the share 0.5 with `qualified` TRUE; one cell that misses, or meets with a margin under 2, gives 1 and `qualified` FALSE, whichever of the two lines it is on; a margin of exactly 2 is inside; a table that is not exactly the admitted cells, or has a verdict or margin missing, is refused); `recovery_form_cells()` (the nine admitted cells, with 18 of 35, 20 of 40 and 30 of 60 sites at three samples, their thetas computed in the test and not typed, and the three cells left out for a theta above the rule's 0.9); `recovery_range_choose()` (it returns `psi_low`, `psi_high`, `qualified` and `cells`; each end walks out from 0.5 and stops at the first value with a cell outside; every cell inside gives 0.3 and 0.7 with `qualified` TRUE; a miss at 0.3 with 0.4 inside gives 0.4, and `qualified` stays TRUE, since 0.4 was measured; a miss at 0.4 gives 0.5 at that end with `qualified` FALSE; a miss at 0.5 gives 0.5 at both ends with `qualified` FALSE; a margin of exactly 2 is inside; both numbers of samples and every site count are read; the same refusals).
  - Review: the return values, the exact-2 cases, which case sets `qualified` and the site counts of "half" were left open in the plan as approved.
- [x] `R/recovery-multiscale.R`: `recovery_rule_multiscale` gains `samples = 2` after `sample_detected` (`sample_detected = 0.8, samples = 2, resampled = 0.5`; nothing else changes yet); `recovery_floor_multiscale` reads three samples a site (`samples = 3`, `context = 2`); `recovery_form_multiscale` (samples 3, share 0.5, detection 0.93 and 0.96, sites 35, 40 and 60, the two lines with their `rest`, the samples at the other sites, 2 and 1, and their `p`, 0.6 and 0.9; margin 2) with `recovery_form_cells()` and `recovery_form_choose()`; `recovery_range_multiscale` (`psi = c(0.3, 0.4, 0.5, 0.6, 0.7)` written out, since `seq(0.3, 0.7, by = 0.1)` gives a fourth value that is not 0.6; centre 0.5, samples 3 and 5, sites 35, 40 and 60, detection 0.93, margin 2) with `recovery_range_choose()`. A mixed cell's theta has no closed form: it is solved by `uniroot()` with `tol = 1e-12` on the mean site detection over the sites, three samples at `ceiling(share * sites)` of them. Each new function's lines are its own: every mutation row whose `file` is `R/recovery-multiscale.R` must still find its source exactly once (`data-raw/recovery_mutate.R:5457`), so the floor's `cells$inside <- ...` and `anyNA` lines are not repeated word for word. The header comment says which numbers were written before any result and which were chosen by a rule, and that the form was proposed after the three-sample reading was seen.
- [x] Every reader of the rule reads `samples`: `meets_rule()` in `tests/testthat/test-recovery-multiscale.R` (`mean(rowSums(taken) >= rule[["samples"]])`), the rule's value in that test, the `in_rule` of `data-raw/multiscale_samples.R` and of `data-raw/multiscale_shared.R`, and both recomputations in `tests/testthat/test-recovery-bundle.R`. Three things read the rule's two lines as text and move with them: the rows `ms-rule-sites`, `ms-rule-detected` and `ms-floor-bundle-value` of `data-raw/recovery_mutate.R`, the `standard_rule` anchor of `data-raw/bayesian_alignment_check.R:278`, and `names(rule)` in `vignettes/multiscale.Rmd:93` (the last two are Phase 8's).
- [x] `data-raw/multiscale_samples.R`: a kind carries its own `psi` and `p` (0.5 and 0.6 unless it says otherwise), printed and bundled as columns, with bias, site detection and `in_rule` read on them; `resampled` is the share of sites with at least the rule's `samples`; two new lines, `form` (the nine admitted cells, labelled `3/2` and `3/1`) and `range` (the 27 cells away from 0.5, and five samples at 0.5; the three cells at 0.5 with three samples are the floor line's own rows, not run twice); after the floor, the form's and the range's tables as their rules read them, with each answer; the bundle gains `form` and `range`. Each form kind's `site_detection` is held to its cell within 1e-9, as the floor's kinds are (`:261`). The end-of-run guard at `:253` (`!anyDuplicated(out[c("sites", "samples", "several", "theta")])`) gains `psi` and `p`: without them the range's kinds at three samples repeat the floor line's rows, and the guard fires after every kind is fitted. Last of all, after every table and answer is printed and just before `saveRDS()`, it stops unless the floor read on this run is the form's lowest detection and the range's detection, so a run that stops there has still printed what it measured. The header says what each line is for.
  - Review: the guard at `:253`, the tolerance of the solve and where the floor's stop sits were not in the plan as approved.
- [x] `tests/testthat/test-recovery-bundle.R`: the samples bundle's lines, each line's cells against its facts, `form$choice` and `range$choice` as the rules give them on the bundle's own rows, and the package's `resampled`, `samples`, `psi_low` and `psi_high` held to those answers as `detected` is held to the floor's.
- [x] `data-raw/recovery_mutate.R`: rows for each branch of the two new rules and the cells function, for the floor's swapped facts and for the rule's `samples`; two rows that name the bundle's tests, so the tests holding the package's constants to the bundle's answers are reached. Existing rows whose text this phase moves are re-anchored. Run by id the new and the re-anchored rows that name `recovery-multiscale-designs` or `recovery-multiscale`, and every `ms-floor-*` row naming the fast file. The rows with `tests = "recovery-bundle"` are written here and run in Phase 6: chosen rows first run the files they name with no mutation and stop on a failure (`data-raw/recovery_mutate.R:5469`), and the bundle's tests are red until the bundles are rebuilt.
  - Review: the plan as approved ran every row here.

## Phase 3: Batch 8, the two measurements beside the rule, written before the runs (#90, #89)

- [x] `data-raw/multiscale_shared.R`: three designs named once (`balanced` as now; `fewer`, 3 samples and theta 0.65; `rarer`, 9 samples and theta 0.3), eight kinds each; `design`, `samples` and `theta` are columns of the table; each design's base survey must be inside the rule and each control must meet, or the script stops; what was drawn is held for every kind of every design. Its end-of-run guards are per design: `:311` (`!anyDuplicated(out[c("correlation", "carry")])`, `sum(control) == 1`) gains `design`, with one control a design, and `stopifnot(psi == 0.5)` at `:320` stays. The bundle's `facts` holds the shared values and the designs.
- [x] `tests/testthat/test-recovery-bundle.R`: the shared-water bundle's kinds are its facts' for each design, each base survey is inside the rule, and the margins and verdicts are of the numbers beside them.
- [x] `data-raw/multiscale_starts.R` (#89): one seed; 80 sites, 4 samples, 3 replicates; the review's 24 settings (theta 0.9, 0.99, 0.997 and 1; psi 0.5 and 0.95; p 0.2, 0.5 and 0.9), 25 surveys each, drawn in turn from one `set.seed(20261126)`, the settings in the order `expand.grid(p, psi, theta)` gives; both searches of every survey by `optim()` on the package's own likelihood and gradient, the call copied from `search_written()` (`tests/testthat/test-pk_fit_multiscale.R:547`), since no package function returns both searches. It stops unless, on every survey, `pk_fit_multiscale(y, nsim = 0)` has the log-likelihood of the search `multiscale_keep()` picks from the script's two values and `convergence$start` names it, so the copy cannot drift from the fit. It prints a line a setting and the four counts the pages quote: surveys where the data's start ends more than 0.001 ahead, those of them whose kept fit fails no check, surveys where the start of zeros ends more than 0.001 ahead, and the optimiser's code from zero where the data's start is ahead. Its log has the three lines the collect reads, each at the start of a line: `started <stamp>`, `commit <sha>` and `finished <stamp>`, with the seed and the machine in the header; no bundle. It refuses uncommitted changes under what it reads, as the other scripts do.
- [x] `data-raw/runs_list.tsv` gains `starts`; `data-raw/logs/multiscale_starts/README.md` says what produced the logs, the filename and why they are kept.
- [x] The comment of the test at `tests/testthat/test-pk_fit_multiscale.R:699` no longer carries a count ("of 600 such ... kept in 46"): it names the script.
- [x] Each new `stopifnot()` and `stop()` of the three scripts is shown red by hand, with the command and its output in `findings.md`, in a scratch clone named `peek` with `reps` lowered. Two stops fire on any short run as the code stands, and are shown that way: the samples script's on the floor (at 200 surveys the 35-site cell at 0.93 is not inside by 2 errors), and the shared-water script's on a base survey outside the rule, which `fewer` and `rarer` are until Phase 5.
  - Review: the seed, the copy of the search and its guard, the log's three lines, the two guards at `:311` and `:320`, and which stops a short run can reach were not in the plan as approved.

## Phase 4: The code reviewed, then the evidence run

- [x] Whole suite: every test passes but these of `tests/testthat/test-recovery-bundle.R`, which stay red until Phase 6 and are not to be repaired: the multi-scale bundle's digest (`:25`) and its `rule` (`:84`, red under `R CMD check` too); the samples bundle's digest (`:200`), its rule and columns (`:212`) and the floor's test (`:270`, the facts swapped, and `:290`); the shared-water bundle's digest (`:308`) and kinds (`:320`).
- [x] A dry run of the samples script and of the starts script to their end, in a scratch clone named `peek` with `reps` lowered and, in that clone only, the samples script's last stop taken out: both reach `finished`, the samples script writes a bundle with every new part, and the new bundle tests are run against it (the `reps >= 10000` and digest expectations aside). The code after the fits must not run for the first time in the hour-long run.
- [x] `lintr`, compared per file, linter and line against a worktree of `origin/main`, against an install of the branch in a scratch library.
- [x] `/code-check branch` over the code, to convergence; `git fetch` and `git merge origin/main`; any row `main` added to the mutation table run by id.
- [x] The evidence run, on the machine the bundles name, by the driver: `runs_launch.sh <commit> <directory> samples starts`. The rule is still 0.96 with two samples, so this run's bundle is not kept in the tree: `runs_collect.sh --logs-only` brings its two logs (`data-raw/logs/multiscale_samples/<day>_i92_multiscale_samples_occupancy.txt`, `data-raw/logs/multiscale_starts/<day>_i92_multiscale_starts_scan.txt`), and the evidence clone's `samples_multiscale.rds` is kept where it was written until Phase 6 compares the final bundle with it.
  - Review: the list of red tests, the dry run and `--logs-only` were not in the plan as approved.
- [x] Read the three answers from the log into `findings.md`, each with its table: the floor (expected 0.93, qualified: the same kinds, seed and fit as the run of 2026-11-25), the wording (0.5 or 1), the range. An answer that is a fallback, or not the one expected, is followed as written and told to the owner in the final report, with what was not taken.

## Phase 5: The answers applied

- [x] `recovery_rule_multiscale`: `detected`, `samples` (3), `resampled`, `psi_low` and `psi_high` as the three rules gave them; the rule's comment, and the value in `tests/testthat/test-recovery-multiscale.R`.
- [x] (Not needed: the wording is "half".) Only where the wording is "every site": `goby_like` is a hard case (it breaks `resampled` alone), its assertions in `tests/testthat/test-recovery-multiscale.R` moved from the standard designs' to what it is measured to do, each well inside what the live test's own 1,000 surveys give when written (seed 20261115, `:14`), as `long_weak`'s were; the mutation row `ms-design-samples` re-read.
- [x] Each design's place against the rule computed from its facts before any fit: the three (or four) standard designs meet every part, and each hard case breaks the parts the test names (`long_weak` on `detected` at 0.837; `one_sample` on `detected` and `resampled`; `theta_high` on theta; `low_p` on `detected` and `sample_detected`).
- [x] The mutation rows on the rule's numbers re-anchored to the new line: `ms-rule-detected`, `ms-rule-sites` and the new `samples` row, run by id; and `ms-floor-bundle-value` (`data-raw/recovery_mutate.R:1987`), whose replacement, `detected = 0.93`, would now be the rule's own value, so it plants 0.96 and runs in Phase 6.
- [x] A dry run of the shared-water script and of the samples script at the applied rule, in a scratch clone named `peek` with `reps` lowered and the samples script's last stop taken out there: both reach `finished`, and the new bundle tests are run against both short bundles.
- [x] The article's guard chunks drafted against bundles that exist, so a column the article needs is found before the final runs and not after: the samples section's against the evidence clone's bundle, the shared-water section's against the short bundle. Not committed with a guard that reads a short run's numbers.
- [x] The fast tests pass (`test-recovery-multiscale-designs.R`, and `test-recovery-multiscale.R`'s rule test run alone); commit.
  - Review: the dry run, the article's guards drafted early, `ms-floor-bundle-value` and the surveys `goby_like`'s assertions are measured on were not in the plan as approved.

## Phase 6: The final runs, collected, and what moved

- [x] On the machine the bundles name, at one commit: `runs_launch.sh <commit> <directory> ms samples shared starts`, then `runs_collect.sh <commit> <directory>`. A launch whose workers fail to connect at once is run again unchanged. The wrapper's exit is not the result: each run's `rc`, its `finished` line and its bundle's commit are read before the collect.
- [x] `Rscript data-raw/recovery_tables.R`. `Rscript data-raw/runs_compare.R <the evidence clone's inst/vignette-data> samples`: the three answers are the evidence run's and every number of every kind is the same, with `in_rule`, `resampled`, `rule`, `built` and `digest` the only things that differ.
- [x] `Rscript data-raw/runs_compare.R origin/main`, kept as `data-raw/logs/recovery_run/<day>_i92_runs_compare_main.txt`, and read against "What may move" above: anything that moved and is not listed there stops the phase and is diagnosed before a word of the write-up.
- [x] Every bundle test passes; bundles, CSVs and logs committed.
- [x] Every mutation row with `tests = "recovery-bundle"` that this branch added or re-anchored, run by id, each noticed.
- [x] (Not needed: every control met.) Where a shared-water design's control missed and the script stopped: that design is taken out as "Decided in the plan" says, the three runs it shares a commit with are made again, and the owner is told.
  - Review: the comparison with the evidence bundle, the bundle rows run here and the control that misses were not in the plan as approved.

## Phase 7: The mutation table

- [x] `Rscript data-raw/recovery_mutate.R --workers=4`, whole, after the bundles are committed, on the same machine with its load read first; the log kept as `data-raw/logs/recovery_run/<day>_i92_recovery_mutate_multiscale.txt`.
- [x] Read the list of tests no row turned red: each new test of this branch on it gets a row, run by id, and a test stays on it only for a reason `research/recovery.md` gives.

## Phase 8: The write-up, and its review

- [x] `research/recovery.md`, "Multi-scale occupancy": the rule as it is now and which of its numbers a rule chose; "The floor on site detection" rewritten in place as the rule's form (the three-sample floor, what two samples do as context, the mixed surveys and the wording's answer, the occupancy range with its table, what was not taken, and that the form was proposed on results); "Sites that share water" with the two new designs, a paragraph and the table rows each; "The two starts" quoting the script's log for its counts; "What this does not show" with the bullets this move closes removed and what is still unmeasured said. Only the tables between markers are written by `data-raw/recovery_tables.R` (`:7`); the floor's, the form's, the range's and the shared-water tables are typed from the bundles, so each of their numbers is a row of the enumeration below.
- [x] `vignettes/multiscale.Rmd`: the conditions, in the answer and in "How close does it come?", written from the rule's values (the samples a site, the share of sites, the range of occupancy, the floor), with how many were set by measurement, and read from the rule's values whatever they are: where an end of the range fell back, the range is said as it is ("40% to 50%"), and where both did, as the one value measured, with the guard at `:1411` (`psi_low < 0.5`, `psi_high > 0.5`) rewritten to hold what the rule gave; "How many samples does a site need?" for the new floor, the mixed surveys and the range, each number from the bundle and held by a `stopifnot()` well inside what was measured, each verdict with its margin and "narrowly" under 2; "What do sites that share water do?" with the two designs; "What was not tried?" without the sentence on occupancy at 50% alone. Shares as percents, gaps as two numbers side by side. Lines that cite a work by its key are read again against `research/references.csv`.
- [x] `research/bayesian_alignment_multiscale.md`: `standard_rule` read again against the code and its page, with its verdict; `two_starts` and the sentence on the optimiser quoting the script's counts; an owner for each new setting the check asks to be owned, which is an entry of its `owners` (`"recovery_rule_multiscale[samples]" = "standard_rule"`, `data-raw/bayesian_alignment_check.R:317`); the `standard_rule` anchor at `:278`, which is the rule's two lines word for word; and every `R/recovery-multiscale.R:<line>` the file cites, each moved by the code added above the designs. `Rscript data-raw/bayesian_alignment_check.R multiscale` until it passes, then both models with their logs, then the planted defects (`data-raw/bayesian_alignment_mutate.py`).
- [x] `NEWS.md`: what a multi-scale survey is now held to, and shared water on three designs. `data-raw/logs/multiscale_samples/README.md`, `data-raw/logs/multiscale_shared/README.md` and `data-raw/logs/recovery_run/README.md`: this branch's files.
- [x] `CLAUDE.md`, above the marker: the rule's form and range among what the multi-scale fit's rule is chosen by; "The logged runs can run side by side" naming the driver.
- [x] `research/public.md` (its row on multi-scale occupancy: the count of standard and hard designs, the floor, and its Verified line) and `research/README.md` (the alignment file's row: "the one row that should change", and the count of choices if a row is added).
- [x] Sentences the branch did not edit and made untrue: grep `R/`, `tests/`, `data-raw/` (not `logs/`), `research/`, `vignettes/`, `NEWS.md` and `CLAUDE.md`, with line breaks folded, for `0.96`, `96%`, `twice`, `two or more samples`, `sampled twice`, `0.3 to 0.7` and `should change`; each hit is fixed or said to be history. Known before the build: `R/recovery-multiscale.R:137`; `tests/testthat/test-recovery-multiscale.R:1`, `:91` and `:202`; `research/recovery.md:3` (its header) and `:919`; `research/bayesian_alignment_multiscale.md:6`, `:16`, `:54`, `:169`, `:224` and `:230`; `NEWS.md:20` (#49's entry, in the same development version).
- [x] (Not needed: the wording is "half".) Only where the wording is "every site": the article's first figure, its answer bullets, "Where does it break?" and its guards on the standard designs (`vignettes/multiscale.Rmd:854`), with `goby_like` among the surveys outside the range and named by the condition it misses; `research/recovery.md`'s "Inside the range", "Outside it" and "0 of 2,000 on every standard design" (`:1056`); `research/public.md`'s counts; and a `goby_like_case` row in the alignment file, as `long_weak_case` was added, with `research/README.md`'s count.
- [x] The article rendered from an install of the branch in a scratch library, its figures and tables read at the width they publish at, and a standalone copy with `img{max-width:100%}` sent for a phone read.
- [x] The write-up reviewed (`/code-check branch`, second review), ending on an enumeration taken by construction: every sentence the branch wrote or changed, from the diff, with its source and the value there, and every number of a typed table. Siblings searched with line breaks folded.
  - Review: the typed tables, the two research files, the grep for sentences left untrue, the "every site" checkbox, the range that falls back and what the alignment check's anchors are were not in the plan as approved.

## Owed at the end (reported, done after merge)

- [ ] Mark #91, #88, #86, #90 and #89 done by hand once the pull request merges, each body given its outcome.
- [ ] If an answer was a fallback (the range cut to 0.5 at an end, or the floor not 0.93), an issue of its own for what that leaves unmeasured, named in #92's state cell of `planning/backlog.md` and placed nowhere else.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **The driver:** `runs_collect-check.sh` ends `k of k refusals shown`; the evidence run and the final runs are made and collected by it, and their logs name the commit.
- **The three rules:** their unit tests on hand-made tables; their mutation rows, each noticed; the bundle tests holding the package's five numbers to the bundle's answers.
- **Nothing else moved:** `runs_compare.R origin/main` against "What may move"; the seven other bundles untouched in `git diff --stat origin/main...HEAD -- inst/vignette-data`; the final samples bundle against the evidence run's.
- **The measurements:** each script's own stops (the control, what was drawn, the floor the kinds were built at), shown red by hand; logs at the bundles' commit, on the machine the bundles name.
- **The pages:** the article's `stopifnot()`s on a render from a scratch-library install; `recovery_tables.R` for every table of `research/recovery.md` that sits between markers, and the final enumeration for the typed ones; `tests/testthat/test-references.R`; the alignment check passing on both models and its planted defects all noticed.
- **The whole:** `devtools::test()` (0 failed), `lintr` per file against `origin/main`, `pkgdown::check_pkgdown()`, `devtools::check()` (0 errors, warnings, notes), the whole mutation table with every row noticed.

Critical files: `R/recovery-multiscale.R`, `data-raw/multiscale_samples.R`, `data-raw/multiscale_shared.R`, `data-raw/multiscale_starts.R` (new), `data-raw/runs_list.tsv`, `data-raw/runs_launch.sh`, `data-raw/runs_collect.sh`, `data-raw/runs_compare.R`, `data-raw/runs_collect-check.sh` (all new), `data-raw/recovery_mutate.R`, `tests/testthat/test-recovery-multiscale-designs.R`, `tests/testthat/test-recovery-multiscale.R`, `tests/testthat/test-recovery-bundle.R`, `tests/testthat/test-pk_fit_multiscale.R`, `research/recovery.md`, `research/bayesian_alignment_multiscale.md`, `research/public.md`, `research/README.md`, `data-raw/bayesian_alignment_check.R`, `vignettes/multiscale.Rmd`, `inst/vignette-data/recovery_multiscale.rds`, `inst/vignette-data/samples_multiscale.rds`, `inst/vignette-data/shared_multiscale.rds`, `NEWS.md`, `CLAUDE.md`.

Reused, not rewritten: `recovery_floor_choose()` and its test file as the pattern for the two new rules; `recovery_run()`, `recovery_meets_bar()`, `recovery_states_meet()`, `recovery_code_digest()` and `recovery_machine()` in `R/recovery.R`; `data-raw/recovery_run-merge.R`; `data-raw/recovery_tables.R`; `data-raw/log_name.R`; the archived `launch.sh`, `collect.sh` and `compare.R`.
