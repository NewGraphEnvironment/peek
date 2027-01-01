# dependencies_measure logs

Written by `data-raw/dependencies_measure.R`, which measures every candidate dependency in
`data-raw/dependencies_candidates.csv` and writes `research/dependencies.csv` (peek#7).

Each log is one run: the candidates in order, every read that failed and why, the commits
counted as organisation-wide sweeps by day, and the last-push days of any organisation with
three or more candidates. They are kept as the record of what each survey could and could not
read on its day. A re-run on the same day overwrites that day's log.

`yyyymmdd_dependencies_fail_check_three-candidates.txt` is the output of
`data-raw/dependencies_fail_check.R`: each of the measuring script's ten reads that fill a column
made to fail on three candidates, with the row the script then wrote and what the rule and the tables made of it.

`yyyymmdd_dependencies_rule_mutate_rule.txt` is the output of `data-raw/dependencies_rule_mutate.py`:
how many defects, restored one at a time in a copy of the rule, its check noticed.

`yyyymmdd_i<N>_dependencies_measure_<package>.txt` is one candidate measured alone
(`DEPENDENCIES_ONLY`) on a feature branch, with the row it wrote: kept out of
`research/dependencies.csv`, whose rows are measured on one day, until the next full survey.
That survey measures readxl (peek#27) with the rest: add its verdict, "wrap", to `VERDICT` in
`data-raw/dependencies_tables.py` then, or the tables stop for want of one.

Naming: `yyyymmdd_dependencies_measure_candidates.txt`,
`yyyymmdd_dependencies_fail_check_three-candidates.txt` and
`yyyymmdd_dependencies_rule_mutate_rule.txt`, from 2026-11-15; `yyyymmdd_i<N>_dependencies_measure_<package>.txt` from 2026-11-24.
