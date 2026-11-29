## Checklist read

/tmp/codecheck.bfMpsN/round7-fixes.diff; planning/active/review-round7.md; code-check.md
"One fact derived twice", "Documentation Staleness". Sources:
data-raw/logs/recovery_run/20261128_i70_recovery_run-penalised_occupancy.txt (lines 1-25);
research/recovery_sensitivity.csv (header plus 14 rows); data-raw/recovery_run-penalised.R
`survey_moves()` (241-250), `sensitivity_summary()` (256-275) and the `write_rows()` calls
(670-673); the reps lines of 20261116_recovery_run-penalised_occupancy_bootstrap.txt (reps 50)
and 20261128_i70_recovery_run-penalised_occupancy_bootstrap.txt (reps 2000, line 327 "wrote
research/recovery_penalised_bootstrap.csv"); data-raw/logs/recovery_run/README.md lines 20-49;
research/recovery.md 95-99, 670-680, 828-832, 905-911.

## Each correction against its source

- research/recovery.md:675 "its header reads `cpu Apple M4 Max`": the i70 log's line 16 is
  `cpu Apple M4 Max`. True. (`Darwin 25.6.0` is line 13 of 20261116_04, which this sentence no
  longer attributes to the i70 log.)
- research/recovery.md:907-910: `survey_moves()` builds per-survey rows of truth, ml, pen and
  boundary for each target, compared in memory; `sensitivity_summary()` reduces them to one row a
  design; `write_rows(sens, "recovery_sensitivity.csv")` is the only write. The CSV has 14 data
  rows, one per design listed in the log's `designs:` line. True.
- research/README.md:19: "One summary row a design ... the move's quantiles (move_median, q90,
  q99, max), the shares flagged (share, share_low/high, share_free), mean errors (mae_flagged,
  mae_rest) and the rule's parts with their margins (holds_*, margin_*)". True of the CSV's columns.
- data-raw/logs/recovery_run/README.md:29-31: the 20261116 bootstrap log reads `reps 50`, a short
  run; the i70 bootstrap log reads `reps 2000 ... resamples 100` and wrote the CSV, and the
  sentence "described below" (lines 44-46) calls it the first full run, every design at 2,000
  surveys and 100 resamples. True.

## Stale copies

grep over research/*.md and data-raw/logs/recovery_run/README.md for `Darwin 25`, "short run",
"time per survey", "recovery_sensitivity", "records, for each", "each survey of every design",
"header reads": no remaining sentence states any of the three facts the old way. The only hits
are the corrected sentences themselves, and line 830's "(M4 Max" for the bootstrap log, which
its header (line 15, `cpu Apple M4 Max`) supports.

## Clean
No issues found.

## Added item: the alignment check's log at 60296eb

`data-raw/logs/bayesian_alignment/20261129_i70_bayesian_alignment_check.txt` as committed at
60296eb (read with `git show 60296eb:<path>`):

- It ends `PASS` (line 65); no line reads FAIL or names a problem; "What should change: 0 rows".
- It names commit 4247ba702f7d893f80077c94874b47a10a9b2e86 and "the working tree is as
  committed". `git merge-base --is-ancestor 4247ba7 60296eb` is true: 4247ba7 is 60296eb's
  parent, and 60296eb changes only this log (1 file, 3+/3-), so nothing the check reads moved
  after the commit it names.
- md5s it records, against the files at 60296eb (`git show 60296eb:<f> | md5 -r`) and in the
  working tree (`md5 -r`), all equal:
  - research/bayesian_alignment.md 536b33bfdaef99676093204a78dfe6de (log line 5)
  - research/bayesian_alignment_multiscale.md f2b829b3bec5110b640d1597e408f8cd (line 39)
  - research/bayesian_alignment_removal.md 0902154a613fa837c6549733799cb5fd (line 52)

Clean.
