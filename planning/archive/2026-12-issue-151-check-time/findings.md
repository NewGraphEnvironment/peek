# Findings — R CMD check takes 40 to 67 minutes: split the three slowest recovery test files (#151)

## Issue context

**If we do it:** a pull request's checks finish in well under the 40 to 67 minutes they take now, and so does a local run of the suite. **If we never do:** every change waits that long, and the time grows with each recovery test added.

## Problem

`R CMD check` on a pull request took 40 to 67 minutes over the last five completed runs (2026-12-19 to 2026-12-21). Run by file on 8 workers, the test suite takes about 8 minutes, set by one file: `test-recovery-overlap.R` at 480 s, with the multi-scale recovery file at 334 s and the occupancy one at 319 s.

## Proposed solution

Split those three files' blocks across files, so parallel workers can share them, and turn on testthat's parallel running for the check if the runner has the cores. No recovery test is dropped or shortened: they are what shows the models recover the truth.

On 2026-12-24 the check took 65 minutes on #157, and the suite run one process a file, 10 at once, took 8 minutes, still set by the recovery files.

## Comment (2026-12-24)

Move 17 of `planning/backlog.md`: read batch 21 there before planning. It names what a split of
these files touches: the mutation table's name patterns, the lines the alignment check cites, and
workers started inside workers. It also says that the suite already keeps nearly three cores busy
on the check's runner, so what more workers gain is measured first.

## What was read while planning (2026-12-25 UTC)

- Check run 51689948933 (`main`, 2026-12-24): check step 23:58:07 to 00:52:33; `testthat.R`
  `[141m/52m]`, that is 2.7 processors busy on average with no parallel running; setup under
  2 minutes; vignettes under 1 minute. `[ FAIL 0 | WARN 1 | SKIP 21 | PASS 5026 ]`.
- The runner is `ubuntu-24.04`, R 4.6.2, with `libopenblas0-pthread` 0.3.26 installed by the
  setup. The repository is public, so GitHub's standard runner there has 4 virtual CPUs by
  GitHub's documentation; `nproc` is not in the log, so Phase 4 prints it.
- `r-lib/actions/setup-r` writes `options(Ncpus = 1)` by default. testthat 3.3.2 reads
  `Ncpus` before `TESTTHAT_CPUS`. `R CMD check` runs tests with `--vanilla` by R's source
  (`tools:::.runPackageTestsR`), so the option should not reach them: Phase 4's job logs show the
  number of workers started.
- testthat 3.3.2: default workers 2; `TESTTHAT_PARALLEL` overrides `DESCRIPTION`;
  `Config/testthat/start-first` takes globs on the file name without `test-` and `.R`.
- `recovery_run()` calls `set.seed(seed)` before each design, so a live run does not depend on
  which test ran before it in the same process.
- `data-raw/recovery_mutate.R` filters naming the three files: `recovery-overlap$` (2 rows) and
  `recovery-multiscale$` (1 row) are anchored and would miss a `-hard` file; the rest are not.
  No row edits a file under `tests/`. Its runner is `devtools::test()`, which would go parallel
  once `DESCRIPTION` says so.
- `data-raw/bayesian_alignment_check.R` anchors four lines in the occupancy and multi-scale test
  files. It runs in 13 s locally and read PASS on the unchanged tree.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Plan review (2026-12-25 UTC)

`review-plan.md` holds the findings and what was probed. The three that change how the work is
done: a runner's R profile sets `options(Ncpus = 1)`, which testthat reads before
`TESTTHAT_CPUS`; per-test seconds read near 0 in a parallel run; runners differ by up to 1.8
times, so arms are compared within one runner.

## Measured while running (2026-12-25 UTC)

- Under Claude Code (`CLAUDECODE` set, `testthat:::is_llm()`), `devtools::test()` uses testthat's
  `Llm` reporter, which supports parallel running; the `Stop` reporter does not.
- The 27 mutation rows took an hour with 4 rows side by side (19:32:48Z to 20:32:57Z), the
  unmutated 83 tests first taking 19 minutes of it.

## The first runner measurement (run 51834792023, 2026-12-25)

- Side by side was about four times slower than serial on the runner (4 vCPU, 2 cores): the
  parallel arms that finished took 8,915 to 10,560 s, against 1,875 to 2,362 s serial, and burned
  35,000 to 42,000 processor-seconds against 3,500 to 4,500. All three parallel jobs hit the
  330-minute limit after one or two arms. BLAS at one thread did not prevent it.
- Serial with BLAS at one thread still used 1.84 processor-seconds a second, so something besides
  BLAS runs threads. `unmarked` is compiled with RcppArmadillo and TMB, which can use OpenMP;
  the Mac's builds do not, which is why the local parallel runs showed nothing. Confirmed by
  the probe job of run 51873652888: 4 copies of `test-recovery-occupancy.R` side by side each
  passed 1,500 s with OpenMP at its default (5 threads a process) and finished in 234 s held to
  1 (2 threads); 4 copies of `test-recovery-removal.R` took 77 and 78 s. Linking `libgomp` there:
  `libR`, `stats`, `mgcv`, `stringdist`, `TMB`, `unmarked`.
- The 2 failures in every arm are `test-pk_records_fdis.R` under `knowledge` 0.22.1 on the tree
  before `main`'s peek#159; `main` was merged (6c01052) before the second measurement.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Parallel jobs `cancelled` at 5 h 30 m, no artifacts (upload step skipped when cancelled) | Read the arm lines from the job logs; each arm now has its own `timeout`, and the upload runs `always()` |

## The second runner measurement (run 51873652888, 2026-12-26 UTC)

- All arms succeeded, 667 tests and 5,691 expectations each, 0 failed, 13 skipped, names and counts
  equal to the merge base 9c47b48 (the post-merge name comparison).
- Rule applied: mean ratio 1.184 (2), 1.105 (3), 1.000 (4), 1.047 (6). 4 chosen, 3 outside the
  10% limit by half a point. Tables and summary in `data-raw/logs/check_time/`.
- `tests/testthat.R` itself (`own`): 4 processes started, 3.9 processors used, 2 threads at most
  in one R process, so the thread setting reached the test processes.
- Before and after on EPYC 7763: 3,774 and 3,781 s serial (main), 1,321 to 1,343 s with 4.
- `main`'s own check after v0.7.0, to compare the PR check with: run 51847835424,
  `[ FAIL 0 | WARN 1 | SKIP 21 | PASS 5354 ]`, a 57-minute job.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Every job of run 51873488908 failed at checkout in 40 s: `ref:` was a short sha | Full sha (4b56523) |

## The check on the branch (run 51888284409, 2026-12-26 UTC, at 8e90cb7)

- `Starting 4 test processes.`, `[ FAIL 0 | WARN 1 | SKIP 21 | PASS 5354 ]`, the same line as
  `main`'s run 51847835424.
- Check step 24 min 35 s against 55 min 50 s on `main`; tests stage 23 min against 54; job 26 min
  against 57. `timeout-minutes` set to 70 (18 + 1.8 times 24.6 is 62).
