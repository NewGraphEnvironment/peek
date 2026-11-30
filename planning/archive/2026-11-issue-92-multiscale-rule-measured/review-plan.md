# Plan review of #92: backlog move 7, before the baseline

A Plan agent read `task_plan.md` as the gate approved it against #92, its five members
(#91, #88, #86, #90, #89, none with a comment) and the code at `2858c0e`, on 2026-11-26. It
returned 33 findings. Each was probed against the code before it was folded in or declined;
the phases of `task_plan.md` say what the review changed under a "Review:" line.

Blockers raised: 4
Owner forks: 0

The reviewer tagged no finding "Blocker". It headed findings 1 to 4 "findings that stop the
build as written" and tagged them Ordering and Gap; they are counted as blockers here, since
that is what they were. All four are folded. No finding was written under `## Open decisions`:
the three choices finding 33 called silent are recorded under "Decided at the gate" in
`task_plan.md` with their reasons, and told to the owner in the park's report.

## Findings and verdicts

| # | tag | finding | probe | verdict |
|---|---|---|---|---|
| 1 | Ordering | Rows of the mutation table that name the bundle's tests cannot run by id in Phase 2: chosen rows first run the files they name with no mutation and stop on a failure, and those tests are red until Phase 6 | `data-raw/recovery_mutate.R:5469-5493` read: it stops with "the tests do not pass clean with no mutation" | folded: written in Phase 2, run in Phase 6 |
| 2 | Ordering | Two new stops fire on any short run (the samples script's on the floor, the shared-water script's on a base survey outside 0.96), so the code after them would first run in the long runs | `data-raw/multiscale_shared.R:120-123` read; the margin of 3.3 errors at 10,000 surveys is about 0.5 at 200 | folded: the floor's stop is last, before `saveRDS()`; dry runs in a scratch clone in Phases 4 and 5 |
| 3 | Gap | The evidence run's bundle is "not kept", and the collect as specified copies every bundle | archived `collect.sh:38` read | folded: `--logs-only`, with its case in the check script |
| 4 | Gap | The samples script's end-of-run guard on duplicated kinds fires on the range's kinds, after every fit; the shared-water script has two guards of the same kind | `data-raw/multiscale_samples.R:253`, `data-raw/multiscale_shared.R:311` and `:320` read | folded: the keys gain `psi`, `p` and `design` |
| 5 | Gap | "What may move" left out, under "every site", the fingerprint, the starts drawn from one stream, and three CSVs | `R/recovery.R:245-249`, `data-raw/recovery_run.R:190-195` read | folded |
| 6 | Gap | The same list left out the swapped line labels, new columns, and the shared-water bundle's `facts` changing shape under an article guard and a test | `vignettes/multiscale.Rmd:1273-1281`, `tests/testthat/test-recovery-bundle.R:324` read | folded |
| 7 | Acceptance | "the five other bundles": there are ten bundles, so seven others | `ls inst/vignette-data` | folded |
| 8 | Gap | `seq(0.3, 0.7, by = 0.1)` does not give 0.6 | ran it: the fourth comparison is FALSE | folded: the values are written out |
| 9 | Gap | "Half" of 35 sites is 18, not said | arithmetic at plan time used the ceiling | folded: 18, 20 and 30 |
| 10 | Assumption | "theta 0.860 to 0.864" should be 0.863 | the plan's own arithmetic gave 0.8597 and 0.8635 | folded: 0.863, and the test computes it |
| 11 | Gap | How a mixed cell's theta is solved, and to what tolerance | `uniroot()`'s default is 1.2e-4; the script holds a kind's detection to 1e-9 (`:261`) | folded: `tol = 1e-12` |
| 12 | Gap | Ambiguities: "a cell on either line counts"; which detection the stop reads; the range rule's return value; `fewer` used for two things; where `samples` sits in the rule | read against the plan | folded: each said; the form's field is `rest` |
| 13 | Gap | `ms-floor-bundle-value` plants 0.93, which becomes the rule's own value | `data-raw/recovery_mutate.R:1987-1994` read | folded: it plants 0.96, run in Phase 6 |
| 14 | Gap | New functions patterned on the floor's would repeat lines five mutation rows anchor on | the script stops on a source found other than once (`:5457`) | folded: each function's lines are its own |
| 15 | Ordering | The tests red between Phase 2 and Phase 6 are more than the plan listed | `tests/testthat/test-recovery-bundle.R:25`, `:84`, `:200`, `:212`, `:270`, `:290`, `:308`, `:320` | folded: listed by line, "not to be repaired" |
| 16 | Gap | `data-raw/recovery_run-merge.R` holds its own copy of five run names | `:15` read at plan time | folded: the collect builds the directory under those names, and the check holds the two equal |
| 17 | Gap | `log_path()` is R, uses today's date, and gives `NA` on a detached HEAD | `data-raw/log_name.R` read at plan time | folded: only its `_i<N>` segment is taken; an eighth refusal |
| 18 | Gap | The starts script's log needs the three lines the collect greps | archived `collect.sh:14-15`, `:39` | folded |
| 19 | Gap | The compare's keys, and that it cannot read a bundle at no ref | read against the plan | folded: keys named; it takes a directory too |
| 20 | Assumption | `<conventions repo>_published_tree` is a function, not a command | the skill's own blocks source the file first | folded: the sourcing is written out |
| 21 | Assumption | `shellcheck` is not installed here | `which shellcheck` printed nothing | folded: reported if absent, not installed |
| 22 | Assumption | No package function returns both searches; the test's `search_written()` is a copy of the `optim()` call | `tests/testthat/test-pk_fit_multiscale.R:547-554` read | folded: the script copies it and is held to the fit on every survey |
| 23 | Assumption | The scan's seed is not given | read against the plan | folded: 20261126, and the order the surveys are drawn in |
| 24 | Acceptance | "the bundle's answers are the evidence run's" is not checkable with what the plan built | follows from 3 and 19 | folded: the evidence clone's bundle is kept and compared |
| 25 | Acceptance | `recovery_tables.R` writes only tables between markers | `data-raw/recovery_tables.R:7-9` read at plan time | folded: typed tables are rows of the enumeration |
| 26 | Acceptance | An enumeration of changed sentences cannot see unchanged sentences made untrue; seven files have such | `research/public.md:18`, `research/README.md:19`, `NEWS.md:20` read; the rest taken from the reviewer's grep | folded: a grep checkbox, with the known hits |
| 27 | Gap | Phase 8 had no checkbox for "every site" | read against the plan | folded |
| 28 | Assumption | `goby_like`'s assertions should be measured on the live test's 1,000 surveys, not the logged run's 2,000 | `tests/testthat/test-recovery-multiscale.R:14` per the reviewer | folded |
| 29 | Gap | What "a row for each new setting" is in the alignment check, and that its anchor is the rule's two lines | `data-raw/bayesian_alignment_check.R:278` read | folded |
| 30 | Gap | A range that falls back to a point breaks the article's sentence and its guard at `:1411` | `vignettes/multiscale.Rmd:1411` read at plan time | folded: the sentence and guard read what the rule gave |
| 31 | Scope | No word on a new shared-water design whose control misses, or on a check that does see dependence | read against #90 | folded: the design is dropped and reported, not replaced; a check that sees it goes to the owner |
| 32 | Ordering | A bundle column the article needs, found missing in Phase 8, costs the final runs again | read against the plan | folded: the guard chunks are drafted in Phase 5 |
| 33 | Assumption | Decided silently: the driver's names; `resampled` keeping its name; `grid` and `context` trading meanings | the names were in the plan the owner approved; the other two were not | the names: declined, the gate approved them as written. The other two: recorded as decided in the plan, with a dated sentence owed to the samples log's README, and told to the owner |

What the reviewer checked and found to hold: the kinds (42 now, 9 and 27 new, 78); the nine
admitted cells of the form and the 30 of the range; the three-sample floor reading 0.93,
qualified, on the bundle as it is; each design's place under both wordings; the two new
shared-water designs at 0.940 and 0.949; that no checkbox edits a file in more than one model's
recovery sources, or a file a long run read after that run; that Phase 5's rows can run by id
and Phase 7's pre-check holds once Phase 6 commits.

## Files the plan names

```
CLAUDE.md
NEWS.md
R/pk_fit_multiscale.R
R/recovery-multiscale.R
R/recovery.R
data-raw/bayesian_alignment_check.R
data-raw/bayesian_alignment_check-model.R
data-raw/bayesian_alignment_mutate.py
data-raw/log_name.R
data-raw/logs/multiscale_samples/README.md
data-raw/logs/multiscale_shared/README.md
data-raw/logs/multiscale_starts/README.md
data-raw/logs/recovery_run/README.md
data-raw/multiscale_samples.R
data-raw/multiscale_shared.R
data-raw/multiscale_starts.R
data-raw/recovery_mutate.R
data-raw/recovery_run-merge.R
data-raw/recovery_run.R
data-raw/recovery_tables.R
data-raw/runs_collect-check.sh
data-raw/runs_collect.sh
data-raw/runs_compare.R
data-raw/runs_launch.sh
data-raw/runs_list.tsv
inst/vignette-data/recovery_multiscale.rds
inst/vignette-data/samples_multiscale.rds
inst/vignette-data/shared_multiscale.rds
planning/archive/2026-11-issue-68-multiscale-open-questions/scripts/collect.sh
planning/archive/2026-11-issue-68-multiscale-open-questions/scripts/compare.R
planning/archive/2026-11-issue-68-multiscale-open-questions/scripts/launch.sh
planning/backlog.md
research/README.md
research/bayesian_alignment_multiscale.md
research/public.md
research/recovery.csv
research/recovery.md
research/recovery_designs.csv
research/recovery_starts.csv
research/recovery_states.csv
research/references.csv
tests/testthat/test-pk_fit_multiscale.R
tests/testthat/test-recovery-bundle.R
tests/testthat/test-recovery-multiscale-designs.R
tests/testthat/test-recovery-multiscale.R
vignettes/multiscale.Rmd
```
