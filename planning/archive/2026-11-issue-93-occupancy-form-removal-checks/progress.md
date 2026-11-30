# Progress — Backlog move 8: Occupancy's search on an orthogonal form, what the references read left under R/, and removal's checks (#93)

Left here by #92 after its archive, and kept: Review copy: https://claude.ai/artifact/FYhMsmPccnrpprs3avTfL9 (vignettes/multiscale.Rmd, login second)

## Session 2026-11-27

- Plan-mode exploration — phases approved by user
- Created branch `93-backlog-move-8-occupancy-s-search-on-an` off origin/main
- Scaffolded PWF baseline from issue #93 with approved phases
- Next: parked 2026-11-27; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#93 from its parked PWF baseline. Repo ../peek, branch `93-backlog-move-8-occupancy-s-search-on-an`,
parked 2026-11-27 by `/planning-init peek#93 park review`, branched from origin/main at 9f65996.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ../peek && git fetch -q origin
git worktree list | grep -F '[93-backlog-move-8-occupancy-s-search-on-an]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-93 93-backlog-move-8-occupancy-s-search-on-an and cd there
git checkout 93-backlog-move-8-occupancy-s-search-on-an   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- planning/backlog.md CLAUDE.md NEWS.md README.md .github/workflows/R-CMD-check.yaml R/pk_fit_occupancy.R   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- R/pk_fit_multiscale.R R/utils.R R/fit-object.R R/pk_diag_convergence.R R/pk_diag_boundary.R R/recovery.R   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- R/recovery-occupancy.R R/recovery-removal.R R/pk_fit_removal.R R/pk_sim_removal.R R/pk_fit_richness.R   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- man/pk_fit_occupancy.Rd man/pk_diag_convergence.Rd man/pk_fit_removal.Rd man/pk_sim_removal.Rd man/pk_fit_richness.Rd   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- tests/testthat/test-pk_fit_occupancy.R tests/testthat/test-pk_fit_multiscale.R tests/testthat/test-fit-object.R   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- tests/testthat/test-utils.R tests/testthat/test-references.R tests/testthat/test-pk_diag_convergence.R   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- tests/testthat/test-pk_fit_removal.R tests/testthat/test-recovery-removal.R tests/testthat/test-recovery-occupancy.R   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- tests/testthat/test-recovery-bundle.R data-raw/recovery_mutate.R data-raw/recovery_run.R data-raw/recovery_run-fits.R   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- data-raw/recovery_run-merge.R data-raw/recovery_run-penalised.R data-raw/recovery_tables.R data-raw/runs_list.tsv   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- data-raw/runs_launch.sh data-raw/runs_collect.sh data-raw/runs_compare.R data-raw/multiscale_samples.R   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- data-raw/multiscale_shared.R data-raw/multiscale_starts.R data-raw/overlap_smoothing.R data-raw/overlap_interval.R   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- data-raw/richness_range.R data-raw/vignette_bib.R data-raw/references_check.R data-raw/bayesian_alignment_check.R   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- data-raw/bayesian_alignment_check-model.R data-raw/bayesian_alignment_mutate.py data-raw/logs/recovery_run   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- data-raw/logs/multiscale_samples data-raw/logs/multiscale_shared data-raw/logs/multiscale_starts   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- data-raw/logs/overlap_smoothing data-raw/logs/overlap_interval data-raw/logs/richness_range   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- data-raw/logs/bayesian_alignment research/recovery.md research/recovery.csv research/recovery_flags.csv   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- research/recovery_designs.csv research/recovery_gof.csv research/recovery_starts.csv research/recovery_states.csv   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- research/recovery_penalised.csv research/recovery_smoothing.csv research/recovery_interval.csv research/recovery_range.csv   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- research/recovery_range_theirs.csv research/references.csv research/references_sources.csv research/references.md   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- research/bayesian_alignment.md research/bayesian_alignment_multiscale.md research/bayesian_alignment_removal.md   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- inst/vignette-data/recovery_occupancy.rds inst/vignette-data/recovery_multiscale.rds   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- inst/vignette-data/recovery_removal.rds inst/vignette-data/recovery_overlap.rds inst/vignette-data/recovery_richness.rds   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- inst/vignette-data/samples_multiscale.rds inst/vignette-data/shared_multiscale.rds inst/vignette-data/smoothing_overlap.rds   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- inst/vignette-data/interval_overlap.rds inst/vignette-data/range_richness.rds vignettes/occupancy.Rmd vignettes/removal.Rmd   # plan files that moved on main since the park
git diff --name-only 9f659964222181979cddef337307e8679cc6c732 origin/main -- vignettes/overlap.Rmd vignettes/richness.Rmd vignettes/multiscale.Rmd vignettes/peek.Rmd vignettes/wildlife-insights.Rmd   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1. Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
One exception: anything task_plan.md lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
Where ../<conventions repo>/skills/_shared/coordinator_lease.sh ledger --all holds a
`decisions:peek#93` note, its newest one dated 2026-11-27 UTC or later holds my answers
(a row's first column is epoch seconds: read it in UTC), joined by " | ": each is a
decision's number, its first words and my option. Record each under the decisions and do
not ask it. One whose words do not match its numbered decision is not an answer: ask that one.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Phase 1, 2026-11-27 (the M1 Max)

- The six members were `FREE` (batches 9, 10 and 12, `members_check.sh`, 20:08 UTC).
- Main had moved two commits since the park, a comment in `data-raw/runs_collect.sh` and a
  line of `CLAUDE.md` (what `Rscript -e` does to backslashes); merged, the plan stands.
- The prototype missed #85's rule as written (unmarked's stopping rule, not the form); asked,
  and the owner chose the tight tolerance on a form (decision 14). Numbers in `findings.md`.
- **From this phase until the logged runs, the digest and fingerprint tests of
  `tests/testthat/test-recovery-bundle.R` are red for every bundle, by design**: `R/utils.R`
  is in every model's recovery sources. A `devtools::test()` before the runs is read with that.

Assertions that held a fit with two or more columns in a design to unmarked called directly
(found by grep for `occu_direct`, `unmarked::occu` and `state_direct`). Each direct call is now
given the fit's tolerance on a form (`control = tight`), so both searches reach the top; even so
two searches agree on coefficients only to about 1e-6 relative, since the log-likelihood is
flat there and unmarked's gradient is numerical. Measured on the M1 Max (the same under
`options(matprod = "internal")`), as testthat reads `tolerance` (mean relative difference); each
set at about ten times its measurement:

| file:line (after the edit) | old | new | measured |
|---|---|---|---|
| `test-pk_fit_occupancy.R:81` coefficients, `elev + habitat` | 1e-10 | 1e-5 | 3.1e-8 |
| `:82` standard errors | 1e-8 | 1e-5 | 3.5e-8 |
| `:84` fitted psi | 1e-8 | 1e-5 | 1.5e-8 |
| `:98` coefficients, `log(effort)` | 1e-10 | 5e-5 | 1.9e-6 |
| `:100` fitted p | 1e-8 | 1e-5 | 4.9e-7 |
| `:115` coefficients, `pass + road` | 1e-10 | 1e-5 | 1.0e-6 |
| `:228` coefficients, `row ~ row` | 1e-10 | 1e-5 | 2.6e-8 |
| `:229` fitted psi | 1e-8 | 1e-5 | 3.4e-9 |
| `:231` fitted p | 1e-8 | 1e-5 | 1.4e-8 |
| `:255` coefficients, a site with no visit | 1e-10 | 5e-5 | 2.7e-6 |
| `:258` fitted psi | 1e-8 | 1e-5 | 5.1e-7 |
| `:282` coefficients, text covariates | 1e-10 | 1e-5 | 3.1e-8 |
| `:392` coefficients, `scale(temp)` | 1e-8 | 5e-5 | 2.7e-6 |
| `:408` coefficients, a split at the median | 1e-8 | 5e-5 | 1.1e-6 |
| `:418` coefficients, `poly(temp, 2)` | 1e-6 | 5e-5 | 7.1e-6 |
| `:432` coefficients, `scale(elev)` | 1e-8 | 1e-5 | 1.1e-8 |
| `:722` state probabilities with covariates | 1e-8 | 1e-5 | 3.9e-7 |
| `test-fit-object.R:50` predict() estimate | 1e-8 | 1e-5 | 1.5e-8 |
| `test-fit-object.R:72` predict() lower, `p ~ effort` | 1e-6 | 5e-5 | 1.5e-6 |
| `test-fit-object.R:73` predict() upper | 1e-6 | 1e-5 | 2.9e-7 |

Log-likelihood assertions held as they were. `test-fit-object.R:51-52` measured under 1e-7 at
1e-6 and were left.

Other assertions the form changed, each read against the new fit:

- `test-pk_fit_occupancy.R` "a visit covariate may be missing where there was no visit": the
  kept start is now `default` (it was `data`): on detection's form the default start reaches the
  top as well.
- "a steep effect fitted with a quadratic" (x near 10, an uncentred quadratic): seed 45 no longer
  flags the tail, which it did only because the search stopped short; seed 4 does, the first of
  1 to 150 that meets every assertion.
- "a fit flagged by its fitted values alone blanks the states": its second survey, seed 72, has
  no stuck state on the new fit; seed 31 has one at 0.9955 with no check flagged (31 and 55 of
  1 to 200 do).
- `test-pk_diag_boundary.R` "a factor has one row, the same however it is coded": on a
  separation (a level with p = 1) the tighter search runs farther, and the headline `boundary`
  row for p lands 0.012 from 1 with an intercept and 0.0097 without, either side of its limit.
  The test now holds the fitted row in both codings and says why the headline's verdict is not
  held; `?pk_diag_boundary` says it "can" sit inside, not that it does.

## Phase 2, 2026-11-27 (the M1 Max)

- #76 (`44a2d0a`): `cited_keys()` reads strings on chunk and fence lines. Over the seven
  articles it returns exactly the keys `origin/main`'s returned; 65 chunk lines name a caption,
  1,803 strings are read on chunk and fence lines, 12 hold an `@` (two per article but
  `peek.Rmd`: the `.bib` guard's own regular expressions, `"^@[A-Za-z]+..."` and `"^@"`), and
  none is a key.
- Shown red by hand, in a clone named `peek` at `14718dd`, with
  `"Planted for #76: as pooled by @ridout2009EstimatingOverlap. "` added to the first
  `fig_cap <- paste0(` of `vignettes/occupancy.Rmd` (line 217), a key the article does not
  otherwise cite and its `.bib` does not hold:
  - `tests/testthat/test-references.R` fails twice: "occupancy.Rmd: cited, with no row" and
    "occupancy.Rmd line 217 cites ridout2009EstimatingOverlap and no row for it is anchored on
    that line".
  - The article's guard, rendered against an install of the clone in a scratch library:
    `Error: ! all(cited %in% in_bib) is not TRUE ... Quitting from occupancy.Rmd:14-86 [setup]`.
  - Without the change to `keys_on_line()`, its new test ("a caption's key is read on its own
    line") returns `c("header2021", "prose2020")` on the prose line, by construction: the
    header fence was kept whole.
  - `vignettes/peek.Rmd` and `vignettes/wildlife-insights.Rmd` have no `.bib` guard; outside #76.
- #74 (`14718dd`, nothing else under `R/`): the four statements reworded as decided. Each
  sentence was run over what it names: the overlap sentence against the record's reading of the
  preprint (p. 12, the pooled overlap exceeds the areas' average; Table 3, one area 0.68 against
  0.67 pooled); the removal help page's against its FSA test, which holds the one-site fit to
  FSA's `Seber2` and `Seber3`, so the sentence says "with two or three passes"; Hedger et al.'s
  Table 1 gives three passes only. Copies of the old wording searched over the tree but
  `planning/archive/` and `data-raw/logs/`: none left outside `research/references.md`'s account
  of what #74 changed. `vignettes/removal.Rmd:240` ("the method the `FSA` package calls Seber's")
  and the FSA test's name were read and stand.
- Record: five rows to `supports` (overlap, the two richness rows, Peterson, Hedger), anchors
  moved with the wording; the `seber1982` row and source row became `seber_lecren1967`, `not
  read`, DOI 10.2307/2818 from Crossref. Verdicts measured from the file: supports 95 to 100,
  in part 14 to 9, names the work 32, not read 6, rows 147. The CSVs written in their own form
  (a field quoted only where it needs it), round-trip identical before the edit.
- `Rscript data-raw/references_check.R` on the M1 Max, which holds the library's files: PASS, 125 of
  125 rows held to a page and a quote (`data-raw/logs/references/20261127_i93_references_check.txt`,
  at `14718dd`).
- `recovery_code_digest()` of all five models at `44a2d0a` and `14718dd`: identical (occupancy
  `e574d352...`, multiscale `bc6130af...`, removal `ed35a747...`, overlap `0b1e99a5...`,
  richness `9f84766b...`).

## Phase 3, 2026-11-27 (the M1 Max)

- #98 (`adab06c`): the catch read first; the two-pass reason says "where the catch fell". Test:
  50 sites of 4 then 6 (rose), 5 and 5 (tied), 6 and 4 (fell), at `nsim` 19 and 0; at `nsim = 0`
  the row reads "not run (nsim = 0)" and `gof_skip()` gives the reason. The fit that rose
  expects 250 and 250 against 200 and 300.
- #95 (`dffe149`): `convergence$not_run`; removal's `optimiser` row not run with "stats::optimize()
  returns no convergence code". `data-raw/recovery_run-fits.R` also wrote removal's missing
  `start` as an empty field (it has none), shifting its columns: it now writes "one".
- #96: the design `p_differs`, hard, breaking `p` alone (expected catch 32.6 a site); the rule
  `recovery_verdict_p_differs()` in `R/recovery-removal.R`, tested on made-up summaries each
  side of each limit. First live run (1,000 surveys, seed 20261115, the M1 Max): abundance at p 0.3
  averages 28.88 where the truth is 40 (27.8% low), covering 12.4%; at p 0.7 42.79 (7.0% high),
  covering 66.7%; p 0.552 against the mean 0.5; no fit flagged; the rule says yes, every one of
  the four numbers missing, margin 288 Monte Carlo errors. The hard-case assertions are set well
  inside those (20%, 30%, 4%, 85%, 0.53, margin above 50).
- `tests/testthat/test-recovery-removal.R`: 28 s on `origin/main`, 34 s on the branch (the M1 Max, load
  11, beside a mutation run); 10 tests to 12.
- The rule rows `rem-rule-catch` and `rem-rule-one-p` follow the rule's by-site reading.

## Phase 4, 2026-11-27 (the M1 Max): before the review

- Mutation rows by id, every one noticed: 23 of 23 for Phases 1 and 2 (the nine `occ-search-*`,
  the six re-pointed `ms-search-*`, `basis-all-visits`, `frame-intercept`, `frame-order`,
  `one-start`, the two `keys-captions-*`, `keys-first`, `keys-yaml`), 19 of 19 for Phase 3.
  `rem-rule-groups-unread`, `rem-verdict-bias-limit` and `rem-verdict-coverage-limit` are
  noticed by an error: the rule's own refusal when its reading of a limit and the bar's differ.
- Lint against `origin/main`, each against an install of itself in a scratch library, per
  file, linter and line: the branch adds none (8 lints on each, the same eight).
- `pkgdown::check_pkgdown()`: no problems. `devtools::document()`: current.
- `devtools::test()` at `9e9284c` on the M1 Max: 544 tests, 12 failed, 1 skipped, 29 minutes; the 12
  are the bundle tests' digests and fingerprints, red by design until the runs.
- The alignment check, model by model (no log): 22, 15 and 31 problems, all anchors that moved
  or changed text with the branch, which Phase 5 puts right, but one that asked for code:
  `recovery_gof_off` cited a line the new design repeated, so the two designs now share one
  fit function (`7919ca8`).

## Phase 4, 2026-11-27: the review, and what may move in the long runs

- `/code-check branch`: three rounds (`review-round1.md` to `review-round3.md`), 4, 2 and 1
  findings, all fixed; rounds 2 and 3 each found a defect inside the fix before, in what the
  caption reader was said to read, so the loop ended on an enumeration (`findings.md`, "Phase 4:
  the enumeration that ended the code review"); `review-verdict.md` at `5d3ffa4`. The reader's
  three mutation rows by id: 3 of 3 noticed.
- `main` moved only `planning/backlog.md`: merged, no mutation row added, no recovery source
  touched.

**What may move in the logged runs, said before them** (expectations):

- Occupancy: the summary rows, flags, `research/recovery_states.csv` rows and (for
  `covariates` and `falling_p_by_pass`) `research/recovery_starts.csv` rows of the three designs
  with a design of two or more columns: `covariates` and `falling_p_by_pass` by about a search's
  noise, `split` (no optimum) in its third decimal or more; the bundle's `fingerprint`.
  `research/recovery_gof.csv` identical, every scenario being one column a part. Every other
  occupancy design identical in every number.
- Removal: `optimiser` not run on every design (the flags' `ran` column, the fingerprint's
  diagnostics and flags); the new design's rows, one of them a row of
  `research/recovery_designs.csv`; every estimate of the five designs it had identical; the gof
  scenarios identical.
- Multi-scale, overlap, richness and the six other bundles (samples, shared, starts, smoothing,
  interval, range): identical in every number; only `digest` and `built` move, the code under
  `R/utils.R` having changed for every model.
- On the Linux runner the bundle test compares the form-searched standard designs with this
  machine's fingerprint at 1e-4 (`tests/testthat/test-recovery-bundle.R:121`): expected to hold,
  read in the pull request's run.

## Phase 4, 2026-11-28: the logged runs

- All eleven runs of `data-raw/runs_list.tsv` side by side on the M4 Max (Apple M4 Max), each in its own
  clone at `1592ad3`, launched 22:04 UTC (3:04 PM Vancouver time) at a load of 2.8, finished by
  00:55 UTC: 2 h 51 min, with another session's job on the M4 Max from about 23:00 (load 500 to 950). Every
  run exited 0. Collected there by `data-raw/runs_collect.sh`, 26 files copied back with `md5 -r`
  equal at both ends.
- `data-raw/runs_compare.R origin/main`, against what was said may move: multi-scale, overlap,
  richness, samples, shared, smoothing, interval and range identical but for `built` and
  `digest`; removal's five designs identical in every estimate, `optimiser` not run on every
  design (`ran` 2,000 to 0), `p_differs` new; occupancy as below. `research/recovery_gof.csv`
  unchanged.
- Occupancy by design (`findings.md` has the script): `covariates` and `falling_p_by_pass` moved
  by under 1e-5 in every summary number, coverage identical; `split` by 2.4e-5 in p's average and
  0.003 in its coverage; every other design identical. Flags: only `split`'s, `boundary: psi`
  0.658 to 0.766, `optimiser` 0.949 to 0.992, `hessian` 0 to 0.008. Starts: `covariates` and
  `falling_p_by_pass` kept from the data's start in 0.001 of fits before, 0.000 now. Every standard
  design meets the bar, as before.
- `p_differs` at 2,000 surveys: abundance 28.88 where the truth is 40 at p 0.3 (27.8% low,
  coverage 12.5%), 42.80 at p 0.7 (7.0% high, coverage 66.4%), p 0.552; no flag. The rule
  (`recovery_verdict_p_differs()` on the bundle): yes, all four numbers miss, margin 409 Monte
  Carlo errors.
- The bundle and recovery tests on the M1 Max against the new bundles: 57 tests, 0 failed, 11 minutes.
- `split`'s headline-row assertion re-set, as a hard case asserts what it is measured to do:
  `tests/testthat/test-recovery-occupancy.R` "a covariate that splits the sites" and the
  occupancy article's guard, `boundary: psi` under 0.8 to under 0.85; measured 0.649 (2026-11-16)
  and 0.766 (this run, 2,000 surveys), so 0.8 sat 2.5 Monte Carlo errors from it at the live
  file's 1,000 surveys and 0.85 sits 6.3.
- The prototype again on the fit as shipped: the rule met on all 103 surveys (largest shortfall
  2.0e-10).

## Phase 4, 2026-11-28: the whole mutation table

- On the M4 Max in a clone at `24a3cd0`, from a copy of the script: started 01:09:33 UTC, the run with
  no mutation done 01:32:13 (544 tests, 0 failed, 1 skipped), finished 04:55:40 (3 h 46 min).
  693 of 693 noticed; 529 of 544 tests turned red, the 15 that did not the fifteen kinds
  `research/recovery.md` gives reasons for. Load on the M4 Max read by `uptime` during the rows: 25.85
  at 02:55 UTC and 25.73 at 03:55 UTC, another session's `segment_daily_output.R` beside it;
  3.76 at 04:55.


## Phase 5, 2026-11-28: the write-up's review

- Rounds 4 to 7 over the write-up (`review-round4.md` to `review-round7.md`): 8, 6, 5 and 1
  findings, all fixed; rounds 5 to 7 each found a defect inside the fix before (sentences quoting
  a cell the run moved; the enumeration's own scope; two fits of `poly(x, 2)` under one name), so
  the loop ended on the enumerations in `findings.md` ("Phase 5: the enumeration that ended the
  write-up's review"), the last taken at `73a43e8` and read again by round 7. Seven rounds then
  with the code's three, past the bound of about five reviewers a task.
- After the PR: round 8 (`review-round8.md`) on `871fd18`, the dependent-columns test held to the
  Hessian check alone after CI's one failure on Linux, and round 9 (`review-round9.md`) on
  `eb510b6`, the two articles keeping "pass" for the sweep and saying every survey is simulated;
  both clean. Nine rounds in all; the verdict was recorded again at `eb510b6`.
- Review copy of the removal article, the one article this branch changes beyond a sentence:
  https://claude.ai/artifact/3b5Tg4bczUq3U1vjvK8T9v (login default); of the occupancy article,
  after round 9: https://claude.ai/artifact/5EQhtFdDSN85wvfm7btkYf (login default).
