# Recovery runs

Logs of the runs that show a fit recovers the values a survey was simulated from, and that the
tests which hold that would notice if it did not.

- **What produced these.** `data-raw/recovery_run.R <model>` simulates every design of a model
  2,000 times, fits each survey, and prints bias, interval coverage and the share of fits each
  check flagged; for occupancy it also prints how often the goodness-of-fit check rejects. It
  writes `research/recovery.csv`, `research/recovery_flags.csv`, `research/recovery_gof.csv` and
  the bundle a model's article reads. `data-raw/recovery_mutate.R` restores one defect at a
  time in a copy of the package and prints whether the tests noticed it.
- **The filename.** `yyyymmdd_recovery_<run or mutate>_<model>.txt`: the UTC date the run
  started, which script, and the model. A second run on one day carries a sequence number after
  the date.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the versions, and every number `research/recovery.md` states. They are evidence, not
  leftovers.

Naming: `yyyymmdd_noun_verb-detail_target.ext` from 2026-11-15, the first file here.

`yyyymmdd_recovery_run-penalised_occupancy.txt` is `data-raw/recovery_run-penalised.R` (peek#23):
every design fitted unpenalised and with three penalties, `unmarked::occuPEN()` standing in for
`unmarked::occu()` inside the package's fit, on the same surveys. It writes
`research/recovery_penalised.csv`, and only after its unpenalised run reproduces
`research/recovery.csv`. A further `_bootstrap` segment is the same script with unmarked's
bootstrap interval, on a short run, kept for its time per survey. On 2026-11-16 the first run
(`20261116_01_…`) stopped at its own guard on `closure`, survey 45, where the stand-in's
optimiser note lacked `occu()`'s singular-Hessian warning; it is kept as the record of that
stop, and `20261116_02_…` is the run after the fix. `20261116_03_…` is the same run on the
branch after peek#22 merged into it (a check not run logged as not run): it reproduced the
new `recovery_flags.csv`, and `research/recovery_penalised.csv` came out byte-identical.
`20261116_04_…` is the run after peek#19 merged it in (a fit flagged at a boundary has no
interval, and a twelfth design, `split`): the unpenalised coverages moved where fits sit at the
edge, as `research/recovery.csv`'s did, and nothing else.

A file with a further `_<row>` segment is a run of chosen rows of the mutation table:
`20261116_recovery_mutate_occupancy_bar-reversed.txt` shows the one test the full run of that
day left unreddened without a stated reason going red.
`20261117_02_recovery_mutate_occupancy_states-shape.txt` does the same for the two tests of
peek#20 that the full run of that day (`20261117_02_…`) left unreddened: two rows added after
it, each turning its test red.

`20261118_recovery_run_occupancy.txt` is the run for peek#21, with a fifth goodness-of-fit
scenario whose visits stop at a site's first detection: the check ran on none of its 200
surveys, and the four before it are as they were. It was made on the second of the two
machines of peek#35, so the three shares of `split` that depend on the machine read as that
issue gives them for it; nothing else moved against `20261117_02_…`.
`20261118_recovery_mutate_occupancy.txt` is the full table on that code, with six rows for
peek#21.
