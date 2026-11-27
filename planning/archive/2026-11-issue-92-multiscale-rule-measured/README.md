# peek#92: multi-scale's rule, measured where it claims, and a driver for the runs

## Outcome

Backlog move 7, two batches in one pull request. Batch 7 (#91): the logged runs made side by side
are started and collected by `data-raw/runs_launch.sh` and `runs_collect.sh`, which refuse a run
not finished at its commit before copying anything (`--logs-only` keeps a stopped run's log), and
`runs_compare.R` says what moved in each bundle; all read `data-raw/runs_list.tsv`, and
`runs_collect-check.sh` shows each refusal red. Batch 8: multi-scale occupancy's standard-design
rule now reads its floor on three samples a site (0.93; the line chosen after both readings were
seen), keeps "at least half the sites with three or more samples" by a rule written before its run
(#88), and claims occupancy 0.3 to 0.5, the high end held at 0.5 by a rule written before its run
because surveys at 0.6 miss on the site state (#86, a fallback). Shared water is measured on two
more designs (#90) and the two starts' counts have a seeded producer (#89). Every design kept its
place. Learned: a name taken by another model's file overrides silently; a kind built at a floor
reads outside it by a last bit; the write-up's claims about "every survey measured" held for one
artifact and not the population, and three review rounds and a 203-sentence enumeration were
needed to cut them back to what was measured (CLAUDE.md, "What peek#92 added").

## Measurement

On the Apple M4 Max, 10,000 surveys a kind, `research/recovery.md` ("The floor on site detection",
"How much of a survey needs three samples", "The range of occupancy", "Sites that share water",
"The two starts"):

- Floor, three samples a site: 0.93, every kind from there up inside by 3.33 Monte Carlo errors or
  more; two samples: no value qualifies (fallback 0.96).
- Form: all nine weakest surveys "half" admits inside, the nearest by 5.16 errors: wording "half".
- Range: 0.3 to 0.5 inside everywhere; at 0.6 three cells miss on the site state's bias (+0.024,
  +0.021, +0.022 against 0.02). Not taken: 0.3 to 0.7, and a floor rising with occupancy.
- Every survey of independent sites measured inside the new rule meets the bar (31 kinds of the
  samples measurement, the 4 standard designs, the 3 shared-water controls); nine outside meet too.
- Shared water: on `fewer` and `rarer` the interval for occupancy narrows as on `balanced`
  (spread 1.35 and 1.38 times the reported error at correlation 1, against 1.41); 0 of 240,000
  fits fail a check.
- Two starts, 600 seeded surveys: the data's start kept in 53 (16 with no failed check), the start
  of zeros ahead in 72; the unseeded scan by hand read 46, 11 and 86.
- Multi-scale's logged run: every number, the fingerprint and the CSVs as `main` had them.
  Mutation table: 666 of 666 noticed in 2 hours 10 minutes at 4 workers.
- Wrong turns kept: the plan's range name was richness's; the collect's first log names lost
  `_i<N>` (the cause was `Rscript -e`, which turns each pair of backslashes into one, not bash 3.2 as first written); the dry run's `in_rule` disagreement at 60 sites; the waiter whose
  `until` exited at once.

## Evidence

`data-raw/logs/multiscale_samples/20261127_i92_*`, `data-raw/logs/multiscale_shared/20261127_i92_*`,
`data-raw/logs/multiscale_starts/20261127_i92_*`, `data-raw/logs/recovery_run/202611*_i92_*`,
`data-raw/logs/bayesian_alignment/20261127_i92_*`.

## Owed

- Mark #91, #88, #86, #90 and #89 done by hand once the pull request merges, each body given its outcome.
- If an answer was a fallback (the range cut to 0.5 at an end, or the floor not 0.93), an issue of its own for what that leaves unmeasured, named in #92's state cell of `planning/backlog.md` and placed nowhere else.

Closed by: the pull request for #92.
