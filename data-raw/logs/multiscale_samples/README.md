# Occupancy by the samples taken at a site

Logs of what `pk_fit_multiscale()` estimates as the samples at a site go from two to five, and
where only some sites have more than one; and, from 2026-11-25, of the grid the rule's floor on
site detection was chosen on.

- **What produced these.** `data-raw/multiscale_samples.R` builds each kind of survey as a
  recovery design (3 replicates of each sample, occupancy 0.5, detection in a replicate 0.6)
  and runs it through the package's harness, `recovery_run()`, 10,000 surveys a kind. It prints
  the kinds as one table, wrapped over several blocks of columns: where the survey sits against
  the rule for a standard design, the bias and coverage of the three estimates, the 5% and 95%
  points of the estimates of occupancy, the share of fits with a failed check, the bias,
  calibration and coverage of both unseen states, and whether the survey meets what a standard
  design is held to, with its margin and the number nearest its line. From 2026-11-25 a kind is
  on one of three lines: `table`, the kinds of the article's table; `grid`, a site detection
  from 0.84 to 0.96 at 35, 40 and 60 sites with two samples a site; `context`, the same with
  three. After the table it prints the grid as the floor's rule reads it
  (`recovery_floor_choose()` in `R/recovery-multiscale.R`), the rule's answer, and the same
  reading of the context line. It writes the table, the rule's facts and both readings to
  `inst/vignette-data/samples_multiscale.rds`, which the model's article reads.
- **The questions it answers.** How much a second, a third and a fifth sample at a site buy
  (peek#11); whether a survey at the floors the rule for a standard design first had meets the
  bar the standard designs are held to (it does not: peek#49); and where the floor on site
  detection belongs, by a rule written before the grid was run (peek#68).
- **The filename.** `yyyymmdd_multiscale_samples_occupancy.txt`: the UTC date the run started,
  the script, and the quantity it reports first. A sequence segment (`_02_`) tells the runs of
  one day apart.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it
  ran at, the machine, and every number `research/recovery_multiscale_rule.md` states from it. They are
  evidence, not leftovers.

`20261121_` is the run made again because the model's sources changed (peek#21's `gof_skip`):
its table is the one `20261120_04_` printed. Which run the bundle is from is in the bundle
itself (`built$commit`, `built$date`): it is rebuilt after every change to the model's sources
or the script, so no line here names it. `_03_` is the same
surveys without the margin of each verdict from its line. The two before that
are the script before it used the harness: its own tally of occupancy alone, with 2,000
surveys for the kinds where few samples carry the DNA. They are kept because they put one
kind of survey inside the bar that 10,000 surveys and the site state put outside it
(`research/recovery_multiscale_rule.md`, "A first measurement, kept").

Naming: `yyyymmdd_noun_verb-detail_target.ext` from 2026-11-20, the first file here.
From 2026-11-22 a log made on a feature branch carries its issue as `i<N>` after the date
(`20261122_i12_…`), so two branches logging one run on one day do not collide; earlier files
are not renamed.

`20261123_i14_multiscale_samples_occupancy.txt` is the run made again on the Apple M4 Max on
peek#14's branch, which edits a file every model's recovery code rests on (`R/recovery.R`).

`20261125_i68_multiscale_samples_occupancy.txt` is the run the floor was chosen on (peek#49,
on peek#68's branch at `8429ed8`, with the rule's floor still 0.8). With two samples a site no
value of the grid qualifies, so the rule gives its fallback, 0.96; read on three samples a
site it gives 0.93. The bundle is not from this run: the rule is part of the code the bundle
is held to, so the script is run again once the floor is applied.

`20261125_i68_02_` is the same script at `867fa09`, with the floor applied: every number of
every kind as the run before it printed, the rule's answer again 0.96 by the fallback, and
seven kinds inside the rule where there were more: five samples a site with theta 0.6, of the
table's, and the three of each line at a site detection of 0.96.

From peek#92 (2026-11-27) the line `grid` is three samples a site, the line the floor's rule
reads, and `context` two; in the logs before that date it is the other way round. A kind also
carries its own occupancy and p, and two lines are added: `form`, the weakest surveys the
wording "half the sites with three or more samples" admits, and `range`, occupancy from 0.3 to
0.7 with three and five samples a site at the floor.

`20261127_i92_` is the evidence run for peek#92 at `656be18`, on the Apple M4 Max, launched and
collected by `data-raw/runs_launch.sh` and `runs_collect.sh --logs-only`, with the rule still at
its old values (0.96, two samples). Its 42 kinds shared with the run before it came back with
every number as it was. The three rules' answers: the floor 0.93, qualified (every kind at it
and above inside by 2 Monte Carlo errors with three samples a site); the wording "half", every
one of the form's nine cells inside; and occupancy from 0.3 to 0.5, the high end held at the
centre because three cells at 0.6 miss on the site state's bias (35 sites with three and with
five samples, 40 with three). Its bundle is not kept: the rule is applied, and the script run
again.

`20261127_i92_02_` is the run for the bundle, at `962c446`, with the three answers applied to the
rule (0.93, three samples at half the sites or more, occupancy 0.3 to 0.5): every number of
every kind as the evidence run printed, with only `resampled` and `in_rule` read again on the
new rule (`data-raw/runs_compare.R` against the evidence run's bundle).
