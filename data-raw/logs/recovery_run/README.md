# Recovery runs

Logs of the runs that show a fit recovers the values a survey was simulated from, and that the
tests which hold that would notice if it did not.

- **What produced these.** `data-raw/recovery_run.R <model>` simulates every design of a model
  2,000 times, fits each survey, and prints bias, interval coverage and the share of fits each
  check flagged; it also prints how often the model's goodness-of-fit check rejects on each of
  its scenarios, and how often the fit kept came from the second start. It
  writes `research/recovery.csv`, `research/recovery_flags.csv`, `research/recovery_gof.csv` and
  the bundle a model's article reads. `data-raw/recovery_mutate.R` restores one defect at a
  time in a copy of the package and prints whether the tests noticed it.
- **The filename.** `yyyymmdd_recovery_<run or mutate>_<model>.txt`: the UTC date the run
  started, which script, and the model. A second run on one day carries a sequence number after
  the date.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the versions, and every number the recovery notes (`research/recovery*.md`) state. They are evidence, not
  leftovers.

Naming: `yyyymmdd_noun_verb-detail_target.ext` from 2026-11-15, the first file here.
From 2026-11-22 a log made on a feature branch carries its issue as `i<N>` after the date
(`20261122_i12_…`), so two branches logging one run on one day do not collide; earlier files
are not renamed.

`yyyymmdd_recovery_run-penalised_occupancy.txt` is `data-raw/recovery_run-penalised.R` (peek#23):
every design fitted unpenalised and with three penalties, `unmarked::occuPEN()` standing in for
`unmarked::occu()` inside the package's fit, on the same surveys. It writes
`research/recovery_penalised.csv`, and only after its unpenalised run reproduces
`research/recovery.csv`. A further `_bootstrap` segment is the same script with unmarked's
bootstrap interval: `20261116_recovery_run-penalised_occupancy_bootstrap.txt` is a short run, kept
for its time per survey, and `20261128_i70_…_bootstrap.txt` the full run described below. On 2026-11-16 the first run
(`20261116_01_…`) stopped at its own guard on `closure`, survey 45, where the stand-in's
optimiser note lacked `occu()`'s singular-Hessian warning; it is kept as the record of that
stop, and `20261116_02_…` is the run after the fix. `20261116_03_…` is the same run on the
branch after peek#22 merged into it (a check not run logged as not run): it reproduced the
new `recovery_flags.csv`, and `research/recovery_penalised.csv` came out byte-identical.
`20261116_04_…` is the run after peek#19 merged it in (a fit flagged at a boundary has no
interval, and a twelfth design, `split`): the unpenalised coverages moved where fits sit at the
edge, as `research/recovery.csv`'s did, and nothing else.
`20261128_i70_recovery_run-penalised_occupancy.txt` is the run after peek#70 (2026-11-28, on
the M4 Max through `data-raw/runs_launch.sh`, row `pen`): the stand-in now passes on to
`occuPEN()` the `control` the package's fit sets for the three designs it searches on a form, whose
coefficients the penalty acts on, and the run also measures how far a refit at sd 2.5 moves each survey (peek#33),
writing `research/recovery_sensitivity.csv`. `20261128_i70_recovery_run-penalised_occupancy_bootstrap.txt`
(row `penboot`) is the first full run with the bootstrap interval (peek#31), every design at
2,000 surveys and 100 resamples, writing `research/recovery_penalised_bootstrap.csv`. Both ran with
designs split into parts on socket workers, partly beside another session's job, so their seconds are a
shared machine's.

A file with a further `_<row>` segment is a run of chosen rows of the mutation table:
`20261116_recovery_mutate_occupancy_bar-reversed.txt` shows the one test the full run of that
day left unreddened without a stated reason going red.
`20261117_02_recovery_mutate_occupancy_states-shape.txt` does the same for the two tests of
peek#20 that the full run of that day (`20261117_02_…`) left unreddened: two rows added after
it, each turning its test red.

`yyyymmdd_recovery_run-fits_occupancy_<design>.txt` is `data-raw/recovery_run-fits.R` in its
compare mode (peek#35): the same 2,000 surveys of one design fitted on two machines, with how
many fits differ in each column and every fit whose start, optimiser code, failed checks or
coverage differ. A further segment naming a CPU (`_apple-m1-max`, `_apple-m4-max`) is one
machine's output, a line a fit, kept where the two differ: it is the comparison's input, and
an update to that machine's OS makes it unrepeatable. On 2026-11-18 `split` differed in 579
fits; `camera_weeks` and `low_p` came out the same line for line, so their outputs are not
kept and each comparison records the checksum the two share. An output's last line is a
checksum of every line before it, and the comparison refuses one that does not give it, so
a kept output cannot be edited and still compared.

From peek#35's runs of 2026-11-18 the header of a run or a penalised run names the machine it
was made on, by R platform, OS, CPU, BLAS and LAPACK (`recovery_machine()`), and never by its
host name. `20261118_02_recovery_run_occupancy.txt` started earlier that day on code without
those lines, and its header names none; nor do peek#11's branch's three logs of that day
(`20261118_03_recovery_run_occupancy.txt` and the two `*_recovery_run_multiscale.txt`), made
before that branch had peek#35's lines.

`20261118_02_recovery_run_occupancy.txt` is the first run for peek#21, with a fifth
goodness-of-fit scenario whose visits stop at a site's first detection: the check ran on none
of its 200 surveys, and the four before it are as they were. It was made on the Apple M1 Max
(peek#21's archive says so; the code it ran did not have the lines that name a machine), before
`main` carried the rule to rebuild on the machine the bundle names, so `split`'s three shares
read as that machine's; nothing else moved against `20261117_02_…`. Its CSVs and
bundle were replaced by the run made after `main` was merged in. The `_02` is because
`20261118_recovery_run_occupancy.txt` is peek#35's run of the same day.
`20261118_02_recovery_mutate_occupancy.txt` is the full table on that branch's code, with six
rows for peek#21, before `main` was merged in.

`20261120_recovery_run_occupancy.txt` is the run for peek#21 on the code with `main` (peek#35)
merged in, made on the Apple M4 Max, the machine the bundle it replaced names. The check ran
on none of the 200 surveys of the fifth goodness-of-fit scenario; `recovery_gof.csv` gained
that row and two columns, and the other five CSVs came out byte for byte as `main` had them.
`20261120_recovery_mutate_occupancy.txt` is the full table on that merged code, 236 rows with
peek#35's four and peek#21's six, also run on the Apple M4 Max; a mutation log's header names
no machine, so that is said here and in peek#21's archive.

`20261118_recovery_run_multiscale.txt` is multi-scale occupancy's first logged run (peek#11),
and `20261118_03_recovery_run_occupancy.txt` occupancy's run of that day on peek#11's branch,
made because files both models' results depend on had changed: it reproduced every number in
the CSVs. `20261118_02_recovery_run_multiscale.txt` is the multi-scale run made again after one
design's description was corrected ("1 sample"), which is code the bundle is held to.
`20261120_02_recovery_run_occupancy.txt` and `20261120_recovery_run_multiscale.txt` are both
models' runs made again on peek#11's branch once peek#35 was merged into it: every number in
the CSVs came back as it was, and the bundles gained the machine they were made on.

`20261121_recovery_run_occupancy.txt` and `20261121_recovery_run_multiscale.txt` are both
models' runs on peek#11's branch with peek#21 merged in and the multi-scale check's own
`gof_skip`: the check ran on none of the 200 surveys of the multi-scale scenario whose
replicates stop at a positive, where it had rejected all 200, and every other number in the
CSVs came back as it was.

`20261123_i14_recovery_run_*.txt` are all five models' runs on peek#14's branch at `050c61d`,
made side by side in clones on the Apple M4 Max: richness's rows are new, and every row of
occupancy, multi-scale occupancy, removal and activity overlap came back identical in every
column it had (`research/recovery.csv`, `recovery_flags.csv` and `recovery_designs.csv`; the
goodness-of-fit, starts and states CSVs are byte for byte as they were).

From peek#63 the mutation table runs its rows side by side (`--workers=N`, 4 by default), and
its log changes in three ways: the header names the workers and the cores; a `done k of n`
line is printed as each row ends, with its counts; and the rows follow in the table's order,
each stamped when it ended, not in order, with its own seconds beside the stamp. A row's time
is those seconds, not the gap between two stamps. `20261124_i63_recovery_mutate_workers4.txt`
is the whole table at `06c5ff5` that way, on the Apple M4 Max, and
`20261124_i63_recovery_mutate_serial.txt` is `main`'s serial script at `4d14dbb`, copied out of the tree,
run at `06c5ff5` on the same machine after it, as the reference: the segment names the workers,
or `serial`, where a model's log names the model. `data-raw/recovery_mutate-compare.R` holds
two such logs to the same result in every row, leaving out what only the timing changes;
it refuses a log that stopped before its closing lines.
`20261124_i63_recovery_mutate-compare_workers4-serial.txt` is its output on those two: the same
in every row.
`20261125_i63_recovery_mutate_references.txt` is the two rows #67 added (`keys-first`,
`refs-entry`), run by id at the merge of `main` into #63's branch, `38da9ef`, since they came
after the two runs above.

`20261125_i68_recovery_run_*.txt` are all five models' runs on peek#68's branch at `867fa09`,
made side by side in clones on the Apple M4 Max, because `R/utils.R`, which every model's
sources hold, gained the check of a formula's terms (peek#44). Occupancy's, removal's,
activity overlap's and richness's bundles came back with every number as it was. So did seven
of multi-scale's eight designs, those with no covariate, which the fit searches as it did.
`theta_covariate`, the one design searched on the new form (peek#40), moved by at most 1.3e-8,
under the five decimals the CSVs keep. `long_weak` is a hard case since the rule's floor on
site detection rose to 0.96 (peek#49), so its rows say `hard` and it left the starts table,
which lists standard designs.

`20261125_i68_recovery_mutate_multiscale.txt` is the whole table on peek#68's branch at
`34ba4bb`, with every bundle rebuilt: 584 of 584 noticed in 1 hour 31 minutes at 4 workers on
the Apple M4 Max, and 452 of 468 tests turned red. `20261125_i68_recovery_mutate_floor.txt` is
the two rows added for the one test of this branch's that the table left green, run by id at
`737ed6e`.

From peek#91 (2026-11-26) the logged runs made side by side are started and collected by three
scripts that read one list, `data-raw/runs_list.tsv`: a row a run, with the command after
`Rscript`, the log directory and stem it is kept under, the bundle it writes, the model whose
rows `data-raw/recovery_run-merge.R` merges, and any other CSVs it writes to `research/`.
`data-raw/runs_launch.sh <commit> <directory> [name ...]` clones the checkout at the commit once
a run, each clone named `peek`, gives each run a port of its own for its workers, and waits for
them all; `data-raw/runs_collect.sh [--logs-only] <commit> <directory>` refuses, before it copies
anything, a run that failed, a clone or log not of the commit, a log with no `started` or
`finished` line, a checkout not at the commit or with uncommitted changes under what the runs
read, and a branch with no issue number to name the logs by; it then copies each bundle, names
each log by the UTC date its run started, and merges the CSVs. `--logs-only` copies the logs
alone, for a run whose bundle is not kept, and takes the log of a run that stopped on what it
measured, said to be a stopped run's. `data-raw/runs_compare.R <ref or directory>` says,
bundle by bundle, what moved against `main` or against an evidence run's bundles. They replace
the drivers each branch since peek#12 wrote by hand; peek#68's are kept in its archive.
`yyyymmdd_i<N>_runs_collect-check.txt` is `data-raw/runs_collect-check.sh`: in a scratch clone,
a launch and collect of two stub runs that must pass, then each of the collect's refusals
planted in turn and required to stop it with nothing copied, and the list's merged runs held to
the merge script's own five names.
`20261126_i92_recovery_mutate_multiscale-rules.txt` is the 35 rows peek#92 added or re-anchored
that name a fast test file or the rule's test (`ms-floor-*`, `ms-form-*`, `ms-range-*`,
`ms-rule-samples`), run by id at `ec9300d`: 35 of 35 noticed. Its rows that name the bundle's
tests run once the bundles are rebuilt.
`20261127_i92_recovery_mutate_multiscale-rule.txt` is the three rows on the rule's own line
(`ms-rule-sites`, `ms-rule-detected`, `ms-rule-samples`), re-anchored once the answers were
applied and run by id at `8ff5eed`: 3 of 3 noticed.

`20261127_i92_recovery_run_multiscale.txt` is multi-scale occupancy's run on peek#92's branch at
`962c446`, on the Apple M4 Max, launched and collected by `data-raw/runs_launch.sh` and
`runs_collect.sh` beside the samples, shared-water and starts scripts, after the rule's floor,
form and range were applied: every number of every design and the fingerprint as `main` had
them, and the CSVs byte for byte; only the bundle's rule moved.
`20261127_i92_runs_compare_main.txt` is `data-raw/runs_compare.R origin/main` on those bundles:
what moved in each, read against what the plan said before the runs could move.
`20261127_i92_recovery_mutate_multiscale-bundle.txt` is the four rows peek#92 added or re-anchored
that name the bundle's tests (`ms-floor-bundle-value`, `ms-rule-range`, `ms-form-bundle-rule`,
`ms-range-bundle-rule`), run by id once the bundles were rebuilt: 4 of 4 noticed, each by the
test that holds the package's rule to the bundle's answer, beside the digests.
`20261127_i92_recovery_mutate_multiscale.txt` is the whole table on peek#92's branch at `4815fa1`,
with every bundle rebuilt: 666 of 666 noticed in 2 hours 10 minutes at 4 workers on the Apple M4
Max, and 516 of 531 tests turned red. The 15 left green are fourteen of the 16 #68's table left
green, each for the reason `research/recovery_guards.md` gives, and none of them a test this branch
added; the floor's bundle test, the 16th, now turns red.

`20261224_i130_recovery_mutate_calendar.txt` is 149 rows, run by id: 147 that name a file
peek#130 changed (the history, the tally, the units, the days out, the record columns) and the two
on the reader's offset range. At `e5b473c`, with 8 workers on 16 cores, 149 of 149 were noticed in
1 minute 22 seconds. The tests it lists as turned red by no row are of the files those rows name;
none is one the branch added.

`20261225_i151_recovery_mutate_rows.txt` is 27 rows run by id at `fcc524f`, after peek#151 moved
the hard designs and goodness-of-fit runs of occupancy, multi-scale occupancy and activity
overlap into `-hard` test files: the 24 rows that only those three models' recovery files turned
red in the #109 table, and the three rows whose test filter changed to take the second file.
Keyed by model and test name, every row turns red the same tests as in
`20261202_i109_recovery_mutate_table.txt`.

`20261225_i155_recovery_mutate_rows.txt` is every row of the Wildlife Insights reader (`wi-*`), the 40
that peek#155 added for the dropped pictures (`wi-dropped-*`) and the clock fix (`wi-shift-*`) among
them, run by id at `a1a8376`, 8 workers on the Apple M4 Max: 116 of 116 noticed in 2 minutes 12
seconds. Every test of the reader turned red under at least one; the 26 left green are of the times of
day, whose file one row names.

`20261226_i131_recovery_mutate_matrix.txt` is 114 rows, run by id: every row that names a file
peek#131 added or lifted code in (`R/pk_history_matrix.R`, `R/pk_history_build.R`,
`R/records-columns.R`), and one on the designs the units bundle is of. At `2e1cff8`, with 8 workers on
16 cores, 114 of 114 were noticed in 2 minutes 17 seconds. The tests it lists as turned red by no row
are of the files those rows name; none is one the branch added.

`20261229_i161_recovery_mutate_pool.txt` is 159 rows, run by id: every row that names a file peek#161
added or changed under `R/` (`R/pk_records_pool.R`, `R/records-columns.R`, `R/pk_history_build.R`,
`R/pk_history_matrix.R`, `R/pk_records_fdis.R`), the 31 of the pool (`pool-*`) among them. At
`76241a9`, with 8 workers on 16 cores and knowledge 0.23.7, 159 of 159 were noticed in 2 minutes 46
seconds. The tests it lists as turned red by no row are of the files those rows name; none is one the
branch added.

`20261229_i162_recovery_mutate_rows.txt` is every row of the Wildlife Insights reader (`wi-*`), the 45
that peek#162 added for a run of pictures left out (`wi-files-*`) and for the check of pictures that
stand in two deployments (`wi-shared-*`) among them, run by id at `5e89845`, 8 workers on the Apple M4
Max: 161 of 161 noticed in 4 minutes 17 seconds. Every test of the reader turned red under at least
one; the 26 left green are of the times of day, whose file one row names.

`20261230_i170_recovery_mutate_fitted-p.txt` is the one row peek#170 added, `fitted-p-rows`, run by id
at `a2d2cee`: noticed, by the expectation added with it and by no other test of the occupancy fit's
file. It puts the rows of `fitted$p` out of order only where a site was left out; out of order
always, four tests noticed it already.

`20270101_i27_recovery_mutate_pcr.txt` is 139 rows, run by id: every row peek#27 added or changed, the 48
of the PCR readers (`pcr-*`) among them, and every other row on `R/pk_history_build.R`, `wi_csv_read()`
and the Get started survey. At `51edd94`, with 6 workers on the 16 cores of the Apple M4 Max, 139 of 139
were noticed in 2 minutes 17 seconds.

## Whole runs of the mutation table, before the notes were split (peek#65)

Each file is `<name>.txt` here, and every count below is the log's own. Rows left unnoticed would
be said; in each whole run every row was noticed. The whole runs of peek#63, peek#68 and peek#92
are described above and have no row here, so a count can step up by more than its row added.

| file | commit | rows noticed | tests turned red | what the run added |
|---|---|---:|---|---|
| `20261116_recovery_mutate_occupancy` | `7175d6a` | 80 | 94 of 102 | the first run. One test had no reason to be left green: the bundle's record of which designs meet the bar, which the reversed-bar row turns red once it runs the bundle's tests too (`_bar-reversed`, at `7e4d0d1`) |
| `20261116_02_recovery_mutate_occupancy` | `c87d6e4` | 83 | 98 of 105 | three rows of peek#22 |
| `20261116_03_recovery_mutate_occupancy` | `401dad3` | 96 | 116 of 123 | thirteen rows of peek#19; 48 minutes |
| `20261117_recovery_mutate_occupancy` | `75317ab` | 197 | 166 of 173 | 101 rows of peek#2, the detection-record table and the steps after the read; 74 minutes |
| `20261117_02_recovery_mutate_occupancy` | `a89daa1` | 224 | 187 of 196 | 27 of peek#20's 29 rows, the state of a site; 89 minutes |
| `20261118_recovery_mutate_occupancy` | `39f26ef` | 230 | 191 of 198 | four rows of peek#35, the machine a run records, and the other two of peek#20's; 108 minutes on the Apple M4 Max |
| `20261118_02_recovery_mutate_occupancy` | `b7b5038` | 232 | 193 of 200 | six rows of peek#21 on its branch; 3 hours 29 minutes on the Apple M1 Max beside other work |
| `20261120_recovery_mutate_occupancy` | `7cf4d3e` | 236 | 195 of 202 | peek#35's and peek#21's rows together; 122 minutes on the Apple M4 Max |
| `20261118_recovery_mutate_multiscale` | `801745d` | 323 | 263 of 272 | 97 rows of peek#11; 187 minutes. Its rows run by id first, at `e87e84e`, found one unnoticed (`ms-state-inputs-own`) and one test no row could turn red, which was replaced |
| `20261121_recovery_mutate_multiscale` | `5ae5bc9` | 338 | 275 of 284 | peek#21's branch and peek#11's together, and five rows for the multi-scale check that does not apply; 211 minutes |
| `20261122_i12_recovery_mutate_removal` | `22c0a06` | 388 | 316 of 328 | 50 rows of peek#12; 3 hours 37 minutes. Two rows added after it, run by id at `088255d` (`20261122_i12_02_…`) |
| `20261122_i13_recovery_mutate_overlap` | `910b471` | 466 | 374 of 387 | 76 rows of peek#13; 4 hours 7 minutes |
| `20261123_i14_recovery_mutate_richness` | `115ab9c` | 536 | 420 of 436 | 71 rows of peek#14, 70 in this run; 4 hours 10 minutes. Two tests had no reason to be left green: a new row reaches one, and a row widened to run the bundle's tests the other, run by id at `51552a4` |
| `20261128_i93_recovery_mutate_occupancy` | `24a3cd0` | 693 | 529 of 544 | 27 rows of peek#93; 3 hours 46 minutes at 4 workers beside another session's jobs |
| `20261201_i8_recovery_mutate_flip` | `fb2d3ca` | 694 | 530 of 547 | the run before the flip (peek#8), with peek#70's row; 2 hours 12 minutes. Two tests of peek#94 were left green and shown red by hand at `fb2d3ca` |
| `20261202_i109_recovery_mutate_table` | `7ff5213` | 761 | 566 of 582 | 35 rows of peek#109; 2 hours 17 minutes. Its rows run by id first, at `25b2851` (`20261202_i109_recovery_mutate_rows`): 37 of 39 noticed, and both the others once their tests were strengthened |
