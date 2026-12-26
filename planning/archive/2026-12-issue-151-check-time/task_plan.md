# Task: R CMD check takes 40 to 67 minutes: split the three slowest recovery test files (#151)

`R CMD check` on a pull request took 40 to 67 minutes over the last five completed runs
(2026-12-19 to 2026-12-21). Run by file on 8 workers, the test suite takes about 8 minutes, set
by one file: `test-recovery-overlap.R` at 480 s, with the multi-scale recovery file at 334 s and
the occupancy one at 319 s. Split those three files' blocks across files, so parallel workers can
share them, and turn on testthat's parallel running for the check if the runner has the cores.
No recovery test is dropped or shortened.

Batch 21 of `planning/backlog.md` (move 17). No file under `R/` changes, so no logged run.

## Decided at the gate

No plan gate ran in this pane: these are the draft's own choices, for the coordinator's plan gate
(2026-12-25 UTC). All are mechanism.

- **Two files a model, `-hard` beside the main one**, as batch 21 names them. The main file keeps
  the design list, the rule and states tests and the standard designs' live runs; the `-hard` file
  takes the hard designs and the goodness-of-fit runs. A block may move the other way where the
  measured times ask for it to balance the two.
- **The live runner is written once**, in `tests/testthat/helper-recovery.R`, one function a model
  (`run_occupancy()`, `run_multiscale()`, `run_overlap()`), its `recovery_run()` line kept word
  for word, since the alignment check holds two rows to that line.
- **The worker count and the BLAS threads are set in `tests/testthat.R`**, only where `NOT_CRAN`
  is `true` and only where the caller has set neither, so a CRAN-like run keeps testthat's two.
  The shared check workflow is not changed.
- **How the two are chosen, written before the measurement** (re-written after the Plan review,
  before any time was seen). The candidates are the parallel arms; the serial arms are references.
  The candidates run back to back in one job, on three runners, in a different order on each.
  Each arm's elapsed time is divided by the best arm's on the same runner, and the ratios are
  averaged over the runners. Of the arms within 10% of the smallest mean ratio, take the fewest
  workers, and between equals BLAS threads held to 1. An arm with a failed run, a changed list of
  results or a worker count other than the one asked on any runner is not eligible.
- **A local `devtools::test()` takes its workers from the user's own settings** (testthat's two
  where nothing is set; `options(Ncpus)` comes before `TESTTHAT_CPUS`). No repository file sets
  it for a local run, so `CLAUDE.md` says how.
- **Only the three named files are split.** A fourth file that turns out to set the parallel run's
  length is named in the pull request with its time, not split here.
- **The measuring workflow is temporary**: it is on the branch only, and removed before the pull
  request. Its script and logs stay.
- **Corrected while running (2026-12-25, mechanism):** the first measurement showed every
  parallel arm about four times slower than serial, and a probe on the runner showed why: OpenMP
  at a thread a core in each process. `tests/testthat.R` sets `OMP_NUM_THREADS=1` with the other
  two, and every candidate arm of the second measurement runs with it. OpenBLAS takes that
  variable where its own is unset, so the "BLAS default" arm is no longer distinct and is
  dropped. The rule is otherwise unchanged.
- **Release:** `Bump: none`, no `NEWS.md` bullet: nothing a user of the package sees changes.

## Phase 1: The baseline, on the unchanged tree

- [x] `data-raw/check_time.R <tree> <out>`: installs the tree into a temporary library first on
  `.libPaths()` (so it never measures whatever `peek` is installed), sets
  `options(Ncpus = NULL)` (review 1: a runner's profile sets it to 1), runs
  `testthat::test_dir()` on the tree's tests as `tests/testthat.R` does (`load_package =
  "installed"`, `NOT_CRAN=true`, `stop_on_failure = FALSE`), and writes one row a test (file,
  name, expectations, failed, skipped, seconds), elapsed seconds, the cores, the CPU model, the
  BLAS in use and the workers asked for and started. It stops if the two counts differ, and
  writes nowhere but `<out>` and the temporary library. Seconds by test are written only for a
  serial run: in parallel testthat replays a file's events after it ends and they read near 0
  (review 4). Processor time is read by `/usr/bin/time` around the whole `Rscript`
- [x] Run it serially on the unchanged tree (`TESTTHAT_PARALLEL=FALSE`) and keep the table as the
  baseline every later run is compared with, logged under `data-raw/logs/check_time/` with its
  README
- [x] Record a local `devtools::test()`'s wall time and worker count on the unchanged tree
  (review 9)
- [x] Read from the baseline: seconds by file and by block, to balance the split and to order
  `start-first`. Tables are compared by model family (the file name less `-hard`) and test name,
  since two files share one test name (review 7)

## Phase 2: Split the three files

- [x] `tests/testthat/helper-recovery.R`: the three runners, and `flag_share()` for the files
  split (removal and richness keep their own, untouched)
- [x] `test-recovery-overlap-hard.R`, `test-recovery-multiscale-hard.R`,
  `test-recovery-occupancy-hard.R`: blocks moved whole, no name, seed, repeat count or
  expectation changed; each file's header says what it holds and where the rest is, and the
  timing sentences are re-written from the measurement
- [x] `data-raw/recovery_mutate.R`: the rows filtering on `recovery-overlap$` and
  `recovery-multiscale$` take the `-hard` file too; every row's `tests` filter selects the same
  set of test names after as before, shown by a script over every row against the baseline table
- [x] The two designs tests' headers that name a live file (`test-recovery-overlap-designs.R`,
  `test-recovery-multiscale-designs.R`) name its `-hard` file too where the block moved (review 10)
- [x] A comparison by script of the parsed code, old files against new (review 7): the deparsed
  `test_that()` calls and top-level `for` loops as a multiset, the runners' bodies and the
  `standard` and `hard` vectors, with `run_design` mapped to `run_<model>`; nothing differs
- [x] `data-raw/bayesian_alignment_check.R` and the rows of `research/bayesian_alignment.md` and
  `research/bayesian_alignment_multiscale.md` that cite a moved line (`recovery_live` twice,
  `recovery_false_alarm`, `hard_case_measured`, by the check's anchors): the check reads PASS. Run it again after the commit, so its log in
  `data-raw/logs/bayesian_alignment/` names a clean commit, and commit the log
- [x] `research/recovery.md`'s and any other sentence naming one of the three files for a block
  that moved (grep `test-recovery-` across `tests/`, `research/`, `CLAUDE.md`, `data-raw/`)
- [x] The split tree, run serially: the same test names with the same expectation, failure and skip
  counts as the baseline
- [x] After the split is committed, run with `data-raw/recovery_mutate.R <ids>` the rows that only
  the three files turned red in the last full table (24 in
  `data-raw/logs/recovery_run/20261202_i109_recovery_mutate_table.txt`; take later logs' rows too)
  and the rows whose filter changed. Each row's `red:` lines, keyed as above, are the same as in
  that log, not only "noticed" (review 8). Commit the run's log under `data-raw/logs/recovery_run/`

## Phase 3: Turn parallel running on, without nesting it

- [x] `DESCRIPTION`: `Config/testthat/parallel: true` and `Config/testthat/start-first` naming the
  longest files first, in the order measured. Its globs are anchored, so each `-hard` file is
  named itself (review 10)
- [x] `data-raw/recovery_mutate.R`: each row's run sets `TESTTHAT_PARALLEL=FALSE`, so rows side by
  side start no workers of their own; shown by hand: with the line, a two-file row's run starts no
  test process, and without it, it does
- [x] The whole suite in parallel, both ways (review 9): `devtools::test()` (from source), with
  its wall time and worker count beside Phase 1's, and `check_time.R` (installed). Same names and
  results as the baseline; a test that fails only in parallel is fixed in the test's own setup,
  never skipped or loosened

## Phase 4: Measure on the runner and choose

- [x] A temporary workflow on the branch (`.github/workflows/check-time.yaml`, on `push` to this
  branch, `paths:` its own file and `data-raw/check_time.R`), its setup steps copied from the
  shared check workflow, `fail-fast: false`, a job timeout, tables uploaded as artifacts. It
  checks out the branch and, in a second directory, the merge base with `main` by its SHA
  (review 5). Two jobs' worth of arms:
  - parallel, one job a runner, three runners, arms back to back in a rotated order: 2, 3, 4 and
    6 workers with BLAS held to 1, and 4 with BLAS default;
  - serial references, two runs each: the merge base; the branch with BLAS default; the branch
    with `OPENBLAS_NUM_THREADS=1` in the step's `env:`, since a serial process has loaded BLAS
    before any R code runs (review 3). All with `TESTTHAT_PARALLEL=FALSE`
  - as run the second time: every arm but the merge base at one OpenMP thread, and the BLAS
    default arm dropped (see "Decided at the gate")
- [x] One arm goes through `tests/testthat.R` itself (review 3)
- [x] Print `nproc`, `lscpu`'s model and threads per core and the BLAS library in each job, and
  confirm from processor over elapsed time that the thread setting reached the test processes
- [x] Apply the rule above; save the runs' tables and a summary under `data-raw/logs/check_time/`
- [x] `tests/testthat.R`: set `TESTTHAT_CPUS`, and the BLAS thread variables if the rule chose
  them, as decided at the gate
- [x] Remove the temporary workflow

## Phase 5: The record

- [x] `.github/workflows/R-CMD-check.yaml`: re-read the comment on the time limit against the new
  times and rewrite it; set `timeout-minutes` by the comment's own reckoning (the slowest setup
  seen, plus 1.8 times the measured check step)
- [x] `CLAUDE.md`: the recovery tests' files (`-hard` beside the main one, the helper), parallel
  running, `TESTTHAT_CPUS` for a local run, and that the mutation script runs serially
- [x] `research/lessons.md`: what this branch learned, if anything does not fit what is there
- [x] Merge `main` if it moved (moves 13, 14 and 16 also edit the mutation table), then redo the
  name comparison and the alignment check

## Validation

- [x] Tests pass: `devtools::test()` and the pull request's check, with the check's
  `[ FAIL 0 | ... | SKIP n | PASS n ]` line equal in skips and passes to `main`'s on the same
  tests
- [x] The pull request check's `testthat.Rout` (in the job log) says `Starting N test processes.`
  with N the chosen number (review 6)
  - read on the check dispatched on the branch (run 51888284409, the same workflow): 4
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion (run `python3 data-raw/public_scan.py --only tree` first)

How each change is proved:

- **Nothing dropped or changed by the split:** the parsed test code is the same (which holds
  tolerances, seeds and repeat counts), and the per-test table (model family, name, expectations,
  failed, skipped) of the split tree equals the baseline's, serially and in parallel.
- **The mutation table still bites:** every row's filter selects the same test names, and each row
  run turns the same tests red as in the last full log.
- **The gain:** check step times on the runner, more than one run before (the runs on record and
  the measuring workflow's `main` runs) and after (the pull request's check, and one re-run of
  it), written in the pull request with the cores and the configuration.
