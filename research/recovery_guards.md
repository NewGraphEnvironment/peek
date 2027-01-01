# Each guard shown red

**Verified:** 2026-12-02 (later rows run by id to 2026-12-30) · **Issues:** #2, #3 and each issue that added rows; #63 (rows side by side) · **Produced by:** `data-raw/recovery_mutate.R`, and `data-raw/recovery_mutate-compare.R` · **Log:** `data-raw/logs/recovery_run/*_recovery_mutate_*`

## Occupancy: each guard shown red

`data-raw/recovery_mutate.R` restores one defect at a time in a worktree of the commit and
runs the tests named for it, after showing that those tests pass with no defect. Since #63
it runs rows side by side, `--workers` at once (4 by default), each worker in a worktree of
its own and each row's tests in an Rscript of their own, as before. The rows expected to take
longest start first, priced by what their test files took in the run with no mutation. A row's
stamp in the log is when it ended, so the stamps are no longer in order and a row's time is
the seconds printed beside it. Which rows ran beside a row does not change what it finds: at
#63 a run side by side and a run of the serial script from `main` at `4d14dbb`, both at `06c5ff5`, were compared row by
row ("Richness and coverage", "Each guard shown red").
At `401dad3` on 2026-11-16 all 96 defects were noticed, in 48 minutes
(`data-raw/logs/recovery_run/20261116_03_recovery_mutate_occupancy.txt`), and 116 of the suite's
123 tests turned red under at least one of them. The 7 that did not test something no defect
in the model's code reaches: how a fit prints (1), a seed giving the same result twice (3), the
naming scheme (2) and DESCRIPTION's tagline (1). Thirteen rows came with #19: an interval kept
at a boundary by the fit or by `predict()`, a stuck prediction keeping its interval or judged at
the wrong level, a whole parameter blanked for one fitted value, the fitted-value row dropped,
always passing, blind to the interval, the level, the distance or a missing standard error, or
reading the largest ratio, and the `split` design made smooth. Three came with #22: a check no
fit ran logged as a share of 0, a share taken over the fits that ran the check, and the logged
run's refusal blind to fits that raised an error (83 defects, 105 tests, at `c87d6e4`,
`20261116_02_recovery_mutate_occupancy.txt`). The first run, at `7175d6a` (80 defects, 102
tests, `20261116_recovery_mutate_occupancy.txt`), left an eighth test, the bundle's own record
of which designs meet the bar, with no such reason; the reversed-bar row now runs the bundle's
tests as well, and run that way the test goes red
(`20261116_recovery_mutate_occupancy_bar-reversed.txt`, at `7e4d0d1`).

#2 added 101 rows for the detection-record table and the steps after the read (the table's
check, events, effort and the occupancy history). With them, at `75317ab` on 2026-11-17, all
197 defects were noticed, in 74 minutes
(`data-raw/logs/recovery_run/20261117_recovery_mutate_occupancy.txt`), and 166 of the suite's
173 tests turned red. The 7 that did not are the seven above, so every test of the four new
functions is shown red and none is on the list.

#20 added 29 rows for the state of a site with no detection: the table's value, its gradient
and its numbering, each half of the boundary rule and the level it is held at, what the
harness counts and the rule it holds a design to, and each design's truth. At `a89daa1` on
2026-11-17 all 224 defects then in the table were noticed, in 89 minutes
(`data-raw/logs/recovery_run/20261117_02_recovery_mutate_occupancy.txt`), and 187 of the suite's
196 tests turned red. Two of the 9 that did not were this issue's own, with no reason to be
there: that `fit$states` is a named list of tables, and that a design with no `states` returns
none. Each got a row, and run with those two rows each test goes red
(`20261117_02_recovery_mutate_occupancy_states-shape.txt`, at `a0ee327`). That leaves the seven
above.

#35 added 4 rows for the machine a logged run records: the machine without its CPU, a field
holding the host's name, the BLAS's path recorded whole when it is under the home directory,
and a neighbouring directory read as under it. At `39f26ef` on 2026-11-18 all 230 defects
were noticed, in 108 minutes on the Apple M4 Max
(`data-raw/logs/recovery_run/20261118_recovery_mutate_occupancy.txt`), and 191 of the suite's
198 tests turned red. The 7 that did not are the seven above. The first of the four names the
bundle's tests too, where any edit to a source reddens the digest test, so it is read by its
`red:` lines: the machine's own test and the bundle's record of where it came from. The
guards of #35 that are not tests of `R/` were each shown red by hand when written: the tables
script's stops on a bundle that names no machine and on a bundle and CSVs of two runs, and
the per-fit script's refusals of an uncommitted input, of an output its checksum does not
give, of two outputs of different code or line format, and of lines that do not tally to the
harness's own shares (`planning/archive/`, the issue's `progress.md`).

#21 added six rows for a check that says when it does not apply: the skip never fires; any
missing visit is read as a stopping rule; the rule is read only where no other visit is
missing; it is read where no site had an occasion left; a model with no reason of its own is
told its check does not apply; and the stopping scenario is simulated with every visit made.
Its branch and #35's were open at once, so each first ran its table without the other's rows:
the 226 before either and its own. On #21's branch, at `b7b5038` on 2026-11-18, all 232
defects were noticed (`data-raw/logs/recovery_run/20261118_02_recovery_mutate_occupancy.txt`),
and 193 of that branch's 200 tests turned red. That run took 3 hours 29 minutes by its own
stamps, on the Apple M1 Max, with a review, a package check and the alignment check's planted
defects running beside it; what took the rest was not looked for, and the time is not a
measurement of the table.

With `main` merged into #21's branch the table has 236 rows, #35's four and #21's six among
them. At `7cf4d3e` on 2026-11-20 all 236 were noticed, in 122 minutes on the Apple M4 Max
(`data-raw/logs/recovery_run/20261120_recovery_mutate_occupancy.txt`), and 195 of the suite's
202 tests turned red. The 7 that did not are the seven above: each test #21 or #35 added goes
red under a row. Three guards of #21 are not tests of `R/` and were shown red by hand, in its
archive: the article's guard on the fifth scenario, on seven wrong bundles; the bundle test's
three new assertions, on three; and the logged run's count of the surveys the check ran on,
through those assertions.

#11 added 97 rows: 91 for multi-scale occupancy (its simulator, each term of the likelihood
and its gradient, the two starts, the designs built from the data the fit keeps, what the fit
returns, both state tables with their gradients and the fitted values each is held to, its
checks, its recovery designs and the truths they are held to), one for a state table that
names its parameters row by row, and five for the history with replicates kept apart. Three of
#2's history rows and #20's `state-boundary-kept` were re-pointed at source that had moved. At
`801745d` on 2026-11-18 all 323 defects were noticed, in 187 minutes
(`data-raw/logs/recovery_run/20261118_recovery_mutate_multiscale.txt`), and 263 of the suite's
272 tests turned red. The 9 that did not are the seven above and two of this model's: that the
same seed gives the same survey, for the reason occupancy's is on the list, and the comparison
with `goccu()` at 23 samples, which unmarked 1.5.2 cannot run. That test is skipped, so it
cannot be shown red until a release can run it. The script now takes a named list of the skips
it expects and stops on any other, and on a test file in which no test ran.

The rows were first run by id at `e87e84e`, before the logged runs, and one was not noticed:
`ms-state-inputs-own`, an empty sample beside a positive one not held to its own theta and p.
No survey in the tests had such a sample with a stuck detection behind it. A test was added
with a replicate run by a method that never shows the DNA, and the row is noticed. That run
also listed a test no row could turn red, that the kept fit is never worse than either start
alone: its surveys were ones on which the two starts agree. It was dropped for the test on an
uncentred quadratic, where they differ in each direction.

**All of them together.** #35 and then #21 were merged into #11's branch (`8def7c9` on
2026-11-20, and `ca55987` on 2026-11-21): the script holds #21's and #35's rows and #11's, 333
in all, and five more for the multi-scale check that says when it does not apply, as #21's six
are for occupancy's; `ms-stop-rule` is re-pointed at the function that check and the stopping
scenario now share. At `5ae5bc9` on 2026-11-21 all 338 defects were noticed, in 211 minutes on
the Apple M4 Max with a package check running beside it for the first ten
(`data-raw/logs/recovery_run/20261121_recovery_mutate_multiscale.txt`), and 275 of the suite's
284 tests turned red. The 9 that did not are the nine above: the seven, multi-scale's
same-seed test, and the comparison with `goccu()` at 23 samples, which is skipped. Both tests
of the samples bundle go red under a row.

Six of #2's rows restore a guard whose input a later line then refuses in other words
(a table that is not a data frame, a missing column, a visit of zero days, units with no
dates, two strings for `visit`). Their tests go red on the wording, and the input is refused
either way. How #2's review got from "a row per guard" to "every documented behaviour tied
to an expectation that was seen to fail" is in its archive
(`planning/archive/2026-11-issue-2-detection-record-table/review-close.md`).

What it reaches is a defect in the package's code that a test exists to catch: in the
simulator, the fit, the checks, the harness and the designs. It cannot reach a guard that is
not a test of `R/`: the article's `stopifnot()`s, the scripts' refusals and the workflow's
`noindex` job were each shown red by hand when they were written. One limit shows in its rows:
a 90% interval returned as a 95% one is noticed by the tests that compare an interval with
`unmarked`'s, and not by the recovery tests, whose floor is 0.90.

Six review rounds went over this branch, and each of the last five found something inside the
fixes of the round before. Two lessons came out of that, and both are now how the work is done.

- **A guard is not finished until it has been seen red.** Guards written beside a fix kept
  passing with the defect put back: a p-value standing in for a statistic, a test whose data
  could not reach the defect, a description checked by which numbers it held, a tolerance wider
  than the number it compared, an error pattern that another error also matched. Each row above
  is that check made repeatable, and the script counts the tests no row reaches.
- **One design, not two.** `pk_fit_occupancy()` used to give unmarked the caller's formulas and
  build a design matrix of its own beside unmarked's. Five rounds each found a case where the
  two disagreed, and each patch made another. The fit now builds each design once, from the
  data it keeps, and hands unmarked the columns. The logged run after that change reproduced
  every number in `recovery.csv`.

## Removal: each guard shown red

Removal added 50 rows: its simulator, likelihood, interval, checks, designs and history counts,
and what it added to every model's code (the boundary check's reach, the count bar, the Monte
Carlo error over surveys). At `22c0a06` on 2026-11-22 all 388 defects were noticed, in 3 hours
37 minutes on the Apple M4 Max (`data-raw/logs/recovery_run/20261122_i12_recovery_mutate_removal.txt`),
and 316 of the suite's 328 tests turned red. Of the 12 that did not, nine are those above: how a
fit prints, the naming scheme (2), DESCRIPTION's tagline, four tests that the same seed gives the
same result, and the comparison with `goccu()` at 23 samples, which is skipped. A tenth is
removal's own same-seed test, for the same reason as the others. The last two had no row that
restores a defect they exist to catch: `predict()` on a removal fit, and the simulator's shape
and truth. Two rows were added after the run, p's design read at a mean of 0 and a truth
carrying only the first pass's p, and run by id at `088255d` each turns its test red
(`data-raw/logs/recovery_run/20261122_i12_02_recovery_mutate_removal.txt`).

Two earlier starts of the full table were stopped. Wrapping the rows to the line length left
`boundary-interval-kept` with one string, so the script wrote `R/fit-object.R` as `NA` and the
row read as noticed whatever the guard did; and `rem-rule-one-p`'s replacement opened a
parenthesis it never closed, so its planted file did not parse, with the same result. Both
were found by code review, not by the script: a row that breaks the file it plants into is
counted as noticed. The script now refuses, before anything runs, an edit that is not two
strings and a row whose planted R file does not parse; all 390 rows pass both.

## Activity overlap: each guard shown red

Activity overlap added 76 rows: 71 on its simulator, its estimator, the interval, its checks,
its designs and the two rules that chose its smoothing and its interval, and 5 on what it added
to every model's code (a fit with no optimiser, with no design, and with no goodness-of-fit
check). At `910b471` on 2026-11-22 all 466 defects were noticed, in 4 hours 7 minutes on the
Apple M4 Max (`data-raw/logs/recovery_run/20261122_i13_recovery_mutate_overlap.txt`), and 374
of the suite's 387 tests turned red. Of the 13 that did not, ten are the kinds above: how a fit
prints, the naming scheme (2), DESCRIPTION's tagline, five tests that the same seed gives the
same result, and the comparison with `goccu()` at 23 samples, which is skipped. The other three
are overlap's, for the same reasons: its two same-seed tests, the simulator's and the fit's,
and how a fit with no design prints.

The rows were run by id as they were written, before the long runs, and that found two things
the full table would have found four hours later. One test, that a fit with no resamples has
no interval, was turned red by no row, and got one (`ovl-interval-none`). And the row for the
detections check planted its defect on species b's count alone, so species a's was held by
nothing but the live runs; it got a test and a row of its own (`ovl-check-floor-a`, code
review round 4). After the table, code review round 5 tightened one test, a turn of the clock,
to 1 part in 100,000 on its survey; at `f212afe`, `ovl-delta1-upper` run by id still turns it
red.

## Richness and coverage: each guard shown red

Richness added 71 rows, 70 of them before the whole table and one after it: on its simulator, the fit's wrapping and its interval, the sample
check, the range rule, the spreads, the rule and the designs, and on what it added to every
model's code (the bar for an estimate with no interval, a scale the bar does not know, its
name among the fits with no likelihood, and the version a wrapped package is asked for). One row of an earlier model quoted a line this
issue changed and was brought to it.

The rows were run by id as they were written, before the long runs: 66 of the first 67 were
noticed at `93a36af`, in 8 minutes on the Apple M1 Max. The miss was the range rule's margin
for the interval taken in the mean's Monte Carlo error: the test's made-up table gave both
errors one value, so the swap changed nothing. The table's errors differ now, and the row is
noticed. Two tests no row turned red were each given one: a new row for the simulator's
truth losing its detection probabilities, and for the two-thousand-unit design an existing
row widened to reach it. That design's interval holds the truth at any level once every
species is found, so only the row that holds coverage to an interval it does not have turns
it red. The rows added and changed after that were noticed 7 of 7 at
`8b2998a`.

With the logged run's bundles committed, at `115ab9c` on 2026-11-23, all 536 defects were
noticed, in 4 hours 10 minutes on the Apple M4 Max
(`data-raw/logs/recovery_run/20261123_i14_recovery_mutate_richness.txt`), and 420 of the
suite's 436 tests turned red. Of the 16 that did not, fourteen are the kinds above: how a fit
prints (2), the naming scheme (2), DESCRIPTION's tagline, eight tests that the same seed gives
the same result, richness's simulator's among them, and the comparison with `goccu()` at 23
samples, which is skipped. The other two were richness's and had no such reason, and each got
a row. No richness row ran the bundle's tests, so the test that the richness bundle was built from
the designs, the fit and the checks as they are now was reached by none; the row that holds
coverage against 1 now runs them. Its edit, a change to code, also moves the richness and range
bundles' code digests, so that row is read by its `red:` lines, which must name that test, as
#35's first row is. And nothing changed the
resamples of the range run's smaller measurement, which a test holds to iNEXT's default; a new
row does (`rich-range-theirs-resamples`). Run by id at `51552a4`, both turn their test red.

After #14 merged, #63 ran the whole table twice at `06c5ff5` on 2026-11-24, on the Apple M4 Max,
before #67's rows and tests (below) had reached its branch: with its rows side by side at 4
workers, then with `main`'s serial script as it was at `4d14dbb`, before #67, copied out of the
tree and run on the same commit.
Both noticed all 537 defects, and in both 422 of the suite's 436 tests turned red. The 14 that
did not are the fourteen tests the paragraph above names, and no other. The two logs agree row
by row in every verdict, count and red test
(`data-raw/logs/recovery_run/20261124_i63_recovery_mutate_workers4.txt`,
`20261124_i63_recovery_mutate_serial.txt`, and `data-raw/recovery_mutate-compare.R`'s output,
`20261124_i63_recovery_mutate-compare_workers4-serial.txt`). Side by side the table took 2 hours
10 minutes against 4 hours 29 minutes one row after another: 18 minutes each for the run with no
mutation, then 112 minutes of rows against 251. That is 2.1 times as fast with 4 workers, not 4:
the rows' own seconds side by side came to 1.79 times what they took one after another, a
median 1.66 times (1.19 to 3.06) for the 52 rows that take over a minute alone, which are 84% of
the time. Each of the four test processes had a core to itself, but other work ran on the
machine during both runs (another session's R jobs), and how much of the 1.79 is the rows
slowing one another was not measured apart from it. The rows that take longest start first,
and they packed the four workers: the rows' seconds over 4 come to 112.1 minutes against the
112.4 the rows took.

The references record (#60, #67) added four tests in `tests/testthat/test-references.R`, and
two rows. `keys-first` restores a citation reader that returns only an article's first key, and
turns red the test that every citing line of an article has a row. `refs-entry` rewords a
reference entry under `R/` with its row left as it was, and turns red the test that each row's
anchor is on one line of its file and the test that each entry of a function's references has
a row. The fourth test, that each literature entry of a `.bib` has a row, reads the `.bib`
files, the record, `DESCRIPTION` and the script that writes the `.bib`, and no file under
`R/`, and it calls no function of the package. A row restores a defect in the package's code
(the mutation script's own rule: each of its rows edits a file under `R/`), so none is
written for this test. It stays on the list of tests no row turns red for that reason, and
was shown red by hand, with the entries' rows taken out of a copy of the record
(`planning/active/findings.md` on #67's branch, archived with the issue).
Both rows came after #63's two runs of the whole table, above; run by id at its merge with
`main`, `38da9ef`, both were noticed
(`data-raw/logs/recovery_run/20261125_i63_recovery_mutate_references.txt`).

#68 took the table from 537 rows to 586. Its rows are for the check of a formula's terms that
occupancy and multi-scale occupancy now share (#44: the helper broken once for each test that
must notice it, its own and each fit's, and each fit's call dropped); the form a multi-scale
design is searched on and the rule that keeps one of two searches (#40); and the rule that
chose the floor on site detection, with its grid, the floor itself and the design it put
outside the rule (#49). Each was run by id as it was written, and all were noticed.

With every bundle rebuilt, at `34ba4bb` on 2026-11-25, the whole table noticed 584 of 584
defects, in 1 hour 31 minutes at 4 workers on the Apple M4 Max
(`data-raw/logs/recovery_run/20261125_i68_recovery_mutate_multiscale.txt`): 18 minutes for the
run with no mutation and 73 for the rows. 452 of the suite's 468 tests turned red. Of the 16
that did not, fifteen are the kinds above: the fourteen, and the test of each `.bib`'s
literature entries. The sixteenth was this branch's: the bundle test that holds the package's
floor on site detection to the rule's answer on the measured grid. The rule's rows name the
rule's own tests, kept apart from the live runs so that each costs seconds, and so none ran
the bundle's. Two rows now do (`ms-floor-bundle-value`, `ms-floor-bundle-rule`). Each edits a
file the bundles' digests read, so, as #35's first row is, each is read by its `red:` lines,
which name that test: run by id at `737ed6e`, both do
(`data-raw/logs/recovery_run/20261125_i68_recovery_mutate_floor.txt`). The tests of the
shared-water bundle (#50) are turned red by those two rows as well.

#93 took the table to 693 rows, adding 27 and re-pointing six older rows inside
`design_search()` to `R/utils.R`. The 27: nine for occupancy's search on a form (the form not
handed to unmarked, the map left off the coefficients or the covariance, detection's form built
over visits not made, the refit given the designs as written, the tighter tolerance left off or
given to every fit, and the two edits of `design_search()` planted once more for occupancy's
tests), three for the reader of an article's keys (a key in a chunk's string, planted once for each test file,
and an escaped quote), one for the order of removal's two goodness-of-fit tests, five for its
`optimiser` row not run, and nine for capture that differs among sites and the rule that reads
it. Each was run by id as it was written, and all were noticed. With every bundle rebuilt, at
`24a3cd0` on 2026-11-28, the whole table noticed 693 of 693 defects, in 3 hours 46 minutes at 4
workers on the Apple M4 Max with another session's jobs on the machine, its load near 26 at two
readings during the rows (#93's archive, `progress.md`)
(`data-raw/logs/recovery_run/20261128_i93_recovery_mutate_occupancy.txt`): 23 minutes for the
run with no mutation and 3 hours 23 for the rows. 529 of the suite's 544 tests turned red. The
15 that did not are the fifteen kinds above: the fourteen, and the test of each `.bib`'s
literature entries.

Before the flip (#8), at `fb2d3ca` on 2026-12-01, the whole table ran again, with the row #70
added and the tests added or changed since `24a3cd0`: 694 of 694 defects noticed, in 2 hours 12
minutes at 4 workers on the Apple M4 Max (20 minutes for the run with no mutation, then the
rows) (`data-raw/logs/recovery_run/20261201_i8_recovery_mutate_flip.txt`). 530 of the suite's
547 tests turned red. The 17 that did not are the fifteen above and two tests #94 added to
`tests/testthat/test-references.R`: that each work of the record is a library item with a
well-formed key, or is named as outside the library, and that no `.bib` author is written with a
suffix inside the family name. Like the test of each `.bib`'s literature entries, they read the
record and the `.bib` files, no file under `R/`, and call no function of the package, so no row
is written for them. Each was shown red by hand on 2026-12-01, in a worktree at `fb2d3ca`: a
library item key lower-cased in `research/references_sources.csv`, and an author written
`Rowcliffe Jr., Marcus` in `vignettes/overlap.bib`, each turned its test red and only that test.

#109 added 35 rows and re-pointed six whose source it changed: the bootstrap's rows and reasons
for each statistic, removal's site by site statistic and its two-pass reason, the rule that
chose it, the two-pass scenarios, the floor above occupancy 0.5 and the one reader of the rule.
Run by id at `25b2851`, 37 of 39 were noticed; the two that were not had tests that could not
tell (the level read at two passes reached the same answer through the preferred candidate, and
with two candidates the two-pass step never meets one that lost at three passes), and both were noticed once their
tests were strengthened (`data-raw/logs/recovery_run/20261202_i109_recovery_mutate_rows.txt`, the
first run). With every bundle rebuilt, at `7ff5213` on 2026-12-02, the whole table noticed 761 of
761 defects, in 2 hours 17 minutes at 4 workers on the Apple M4 Max (20 minutes for the run with
no mutation, then the rows) (`data-raw/logs/recovery_run/20261202_i109_recovery_mutate_table.txt`).
566 of the suite's 582 tests turned red. The 16 that did not are the kinds above: how a fit
prints (2), the naming scheme (2), DESCRIPTION's tagline, the comparison with `goccu()` at 23
samples, which is skipped, the seven tests that the same seed gives the same result, and the three
tests of the reference record and the `.bib` files. None is a test #109 added. The samples script's
new stop, on a floor above 0.5 that is not the package's, is a guard outside `R/`, shown red by
hand on 2026-12-02: its own expression, read from the script and evaluated on the bundle's answer,
passes with the package's floor and stops with each of two wrong ones (a floor at 0.6 alone, and
0.98 at 0.6). The bundle test that holds the package's floor to the bundle's answer is the row
`ms-high-constant`.

What no row reaches are the guards that are not tests of `R/`: the article's `stopifnot()`s,
shown red on thirteen wrong bundles, and the two scripts' own refusals, the shared-water
script's on five faults planted in its draw. Those are in #68's archive (`findings.md`).
