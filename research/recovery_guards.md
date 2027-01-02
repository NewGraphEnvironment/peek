# Each guard shown red

**Verified:** 2026-12-02 (the last whole run; later rows run by id to 2027-01-01) · **Issues:** #2, #3 and each issue that added rows; #63 (rows side by side) · **Produced by:** `data-raw/recovery_mutate.R`, and `data-raw/recovery_mutate-compare.R` · **Log:** `data-raw/logs/recovery_run/*_recovery_mutate_*`, each whole run described in that folder's `README.md`

`data-raw/recovery_mutate.R` restores one defect at a time in a worktree of the commit and runs
the tests named for it, after showing that those tests pass with no defect. A row is a defect
in the package's code that a test exists to catch: in a simulator, a fit, the checks, the
harness or the designs. The run ends by listing the tests no row turned red.

## The last whole run

At `7ff5213` on 2026-12-02 the whole table noticed 761 of 761 defects, in 2 hours 17 minutes at
4 workers on the Apple M4 Max
(`data-raw/logs/recovery_run/20261202_i109_recovery_mutate_table.txt`). 566 of the suite's 582
tests turned red, and 16 under no row.

The whole table has not run since. Rows added later, and the tests they name, were run by id
(`data-raw/logs/recovery_run/README.md`), so a test added since is on no whole run's list.

## The tests no row turns red

**How a fit prints (2).** In `test-fit-object.R`:

- printing a fit shows what was fitted, the estimates and the diagnostics
- printing a fit with no design, coefficient or likelihood shows its estimate and its checks

**The naming scheme (2)**, in `test-names.R`, and **DESCRIPTION's tagline (1)**, in
`test-peek-package.R`:

- every exported function is named pk_<family>_<detail>
- the name check tells a name on the scheme from one off it
- Description opens with the tagline

These five, and the seven below, test something no defect in a model's code reaches.

**The same seed gives the same result (7):**

- `test-pk_fit_overlap.R`: the same seed gives the same interval, and the estimate needs no seed
- `test-pk_sim_multiscale.R`, `test-pk_sim_occupancy.R`, `test-pk_sim_overlap.R`,
  `test-pk_sim_removal.R` and `test-pk_sim_richness.R`: the same seed gives the same survey
- `test-recovery.R`: the same seed gives the same run, and a different seed another

**A test that is skipped (1):** `test-pk_fit_multiscale.R`, a constant fit is goccu()'s at 23
samples, where goccu() can run that many. unmarked 1.5.2 cannot run it, so it cannot be shown
red until a release can. The script names it in `expected_skips`, and stops on any other skip
and on a test file in which no test ran.

**The reference record and the `.bib` files (3).** In `test-references.R`:

- each work of the record is a library item with a well-formed key, or is named as outside the
  library
- every literature entry of a .bib file has a row, and is one text in every file that holds it
- no .bib author is written with a suffix inside the family name

They read the record, the `.bib` files, `DESCRIPTION` and the script that writes the `.bib`, no
file under `R/`, and call no function of the package. A row edits a file under `R/` in all but
two (`rem-gof-table-check`, in `data-raw/recovery_run.R`, and `start-load-hidden`, in
`vignettes/peek.Rmd`), and none is written for these three tests. Each was shown red by hand:
the literature entries' test with the entries' rows taken out of a copy of the record
(`planning/archive/`, issue 67), and the other two at `fb2d3ca` on 2026-12-01, by a library item
key lower-cased in `research/references_sources.csv` and an author written `Rowcliffe Jr.,
Marcus` in `vignettes/overlap.bib`, each turning its test red and only that test.

## What no row reaches

The guards that are not tests of `R/`, such as an article's `stopifnot()`s and a script's
refusals, are each shown red by hand when written. Where some are recorded, under
`planning/archive/`:

- issue 21: the article's guard on the stopping scenario, on seven wrong bundles, the bundle
  test's three assertions on it, and through those the logged run's count of the surveys the
  check ran on;
- issue 35: the tables script's stops on a bundle that names no machine and on a bundle and CSVs
  of two runs, and the per-fit script's refusals of an uncommitted input, an output its checksum
  does not give, outputs of different code or line format, and lines that do not tally to the
  harness's own shares (`progress.md`);
- issue 68: the article's `stopifnot()`s, on thirteen wrong bundles, and the shared-water
  script's refusals, on five faults planted in its draw (`findings.md`);
- issue 109: the samples script's stop on a floor above occupancy 0.5 that is not the package's.
  Its own expression passes with the package's floor and stops with each of two wrong ones (a
  floor at 0.6 alone, and 0.98 at 0.6). The bundle test that holds the package's floor to the
  bundle's answer is the row `ms-high-constant`.

## How to read a row

- **A row that names a bundle's tests and edits a file its digest reads also turns the digest
  test red**, so it is read by its `red:` lines, which must name the test it is for: among them
  the row for the machine a run records (#35), the two for the floor on site detection (#68) and
  the one that holds richness's coverage against 1 (#14).
- **The recovery tests' floor is 0.90**, so occupancy's 90% interval returned as a 95% one is
  noticed by the tests that compare an interval with `unmarked`'s, and not by the recovery
  tests.
- **Six of #2's rows go red on a message's wording**: a later line refuses the same input in
  other words (a table that is not a data frame, a missing column, a visit of zero days, units
  with no dates, two strings for `visit`). How #2's review got from "a row per guard" to "every
  documented behaviour tied to an expectation that was seen to fail" is in its archive
  (`planning/archive/2026-11-issue-2-detection-record-table/review-close.md`).
- **The script refuses**, before anything runs, an edit that is not two strings and a row whose
  planted R file does not parse. A row that breaks the file it plants into is counted as noticed
  whatever the guard does; code review found two, not the script (#12).

## A guard is not finished until it has been seen red

Guards written beside a fix kept passing with the defect put back: a p-value standing in for a
statistic, a test whose data could not reach the defect, a description checked by which numbers
it held, a tolerance wider than the number it compared, an error pattern that another error also
matched. Each row is that check made repeatable, and the script counts the tests no row reaches.
Over peek#3's six review rounds, each of the last five found something inside the fixes of the
round before.

## Rows side by side

Since #63 the script runs rows side by side, `--workers` at once (4 by default), each worker in
a worktree of its own and each row's tests in an Rscript of their own. The rows expected to
take longest start first, priced by what their test files took in the run with no mutation. A
row's stamp in the log is when it ended, and a row's time is the seconds printed beside it.

Which rows run beside a row does not change what it finds. On 2026-11-24 the whole table ran
twice at `06c5ff5` on the Apple M4 Max, side by side at 4 workers and then with `main`'s serial
script as it was at `4d14dbb`: both noticed all 537 defects, 422 of the suite's 436 tests turned
red in both, and the two logs agree row by row in every verdict, count and red test
(`data-raw/logs/recovery_run/20261124_i63_recovery_mutate-compare_workers4-serial.txt`).

Side by side the table took 2 hours 10 minutes against 4 hours 29 minutes one row after
another: 18 minutes each for the run with no mutation, then 112 minutes of rows against 251.
That is 2.1 times as fast with 4 workers, not 4: the rows' own seconds side by side came to
1.79 times what they took one after another, a median 1.66 times (1.19 to 3.06) for the 52 rows
that take over a minute alone, which are 84% of the time. Each test process had a core to
itself, but other work ran on the machine during both runs, and how much of the 1.79 is the
rows slowing one another was not measured apart from it. Longest first packed the four
workers: the rows' seconds over 4 come to 112.1 minutes against the 112.4 the rows took.
