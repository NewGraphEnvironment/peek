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

From 2026-11-18 the header of a run or a penalised run names the machine it was made on, by
R platform, OS, CPU, BLAS and LAPACK (`recovery_machine()`), and never by its host name.

`20261118_recovery_run_multiscale.txt` is multi-scale occupancy's first logged run (peek#11),
and `20261118_02_recovery_run_occupancy.txt` occupancy's second run of that day, made on
peek#11's branch because files both models' results depend on had changed: it reproduced every
number in the CSVs.
`20261118_02_recovery_run_multiscale.txt` is the multi-scale run made again after one design's
description was corrected ("1 sample"), which is code the bundle is held to; it is the run the
bundle and `research/recovery.md` were from until 2026-11-20.
`20261120_recovery_run_occupancy.txt` and `20261120_recovery_run_multiscale.txt` are both models'
runs made again on peek#11's branch once peek#35 was merged into it, since both changed the
script the bundles are held to: every number in the CSVs came back as it was, and the bundles
gained the machine they were made on.
