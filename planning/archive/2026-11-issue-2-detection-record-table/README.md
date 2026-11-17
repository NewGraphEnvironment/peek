# peek#2: the detection-record table, and from it events, effort and the occupancy history

## Outcome

peek#2 asked for one checked table of detection records and, from it, events, effort and
detection histories, with readers for four kinds of source and a comparison on four datasets.
At the plan gate the owner split it (2026-11-16): this issue built the table and everything
after the read, on simulated records; each reader is its own issue with its comparison (#25
Wildlife Insights, #26 electrofishing, #27 eDNA, #28 fish camera sets), the schema's
registration in crate is #29, and the other four history shapes land with their models (#11
to #14).

What landed: the table's columns, written once in `R/records-columns.R` and described in
[`research/records.md`](../../../research/records.md) with how five sources fill them;
`pk_records_check()`, `pk_events_group()`, `pk_effort_tally()` and `pk_history_build()`; an
article that walks a simulated camera survey from records to a fitted history; and 101 rows in
`data-raw/recovery_mutate.R`, one restored defect per guard. Questions 1 and 2 of
`research/boundary.md` are settled: knowledge publishes per-pass tables and peek reads them;
bag fetches names and peek joins a file.

## Decided at the gate, and what the work added to it

- **One row per survey unit and taxon** was the gate's wording. The mapping onto cameras
  showed a unit needs one row per detection where the source records the instant, so `time`
  is part of what a row is. Reported to the owner in the final report.
- **Three states.** No row: not surveyed. A row with no taxon: surveyed, nothing recorded
  (or, with `detected` `NA`, cannot say). A taxon a unit could not assess needs an `NA` row
  from the reader; the table cannot infer it.
- **A history's column is a label shared across sites**, never a site's j-th visit: a
  positional column slides a site's later visits left wherever one was not made.
- **`visit`** is the table's visits, a visit's replicates, or a whole number of days counted
  from the survey's first UTC midnight.

## Measurement

- **The pipeline's known answer.** A history from `pk_sim_occupancy()` (30 sites, 12 visits,
  a fifth of them not made), written out as shuffled records with two taxa and repeated
  detections, is built back cell for cell, by visit label and by one-day periods; the fit of
  the rebuilt history gives the same estimates as the fit of the original.
- **Tests:** 966 expectations, 0 failed, 0 skipped, at `4d80da9`; 1,129 at `75317ab`, after the
  three merges.
- **Each guard shown red** (`data-raw/logs/recovery_run/20261117_recovery_mutate_occupancy.txt`,
  on the merged code): 197 of 197 restored defects noticed at `75317ab`, in 74
  minutes; 166 of the suite's 173 tests turned red, and the 7 that did not are the seven
  `research/recovery.md` explains (how a fit prints, a seed giving the same result twice, the
  naming scheme, the tagline). 101 of the rows are this issue's, and each of its 50 tests is red
  under at least one. Before the merges, at `4d80da9`: 181 of 181 in 54 minutes.
- **The recovery run was made four times.** First because a new file under `R/` is listed in
  `R/recovery.R`, one of occupancy's sources, so the code digest moved (the approved plan said
  it would not; the plan review and my own reading of `test-recovery-bundle.R` both caught
  it): at `765aab4`, every number in `research/recovery*.csv` came back the same. Then once
  for each merge of `main` that changed a source: after #22 (`3fb748d`, every number the
  same), and after #19 (`458de81`,
  `data-raw/logs/recovery_run/20261117_recovery_run_occupancy.txt`). Each run is 24 to 25
  minutes; the logs of the first two were superseded and are not kept.
- **The last run differs from #19's in three numbers, and the cause is the machine.** On the
  hard `split` design, coverage of p 0.949 against 0.948, the optimiser's flag 0.947 against
  0.949, the headline boundary flag 0.6585 against 0.658: 1 to 4 fits of 2,000. `origin/main`'s
  own code, run in a worktree on this machine, gives the same three as this branch. Every
  other design is identical. Filed as #35; `research/recovery.md`, "Outside it", carries both.
- **knowledge sums catch over passes** (0.4.42: `scripts/0230-fdis-load.R`, "Catch and effort
  sum over passes"; `knw_fiss_visits()` sums `ef_seconds`). Its load script builds the
  per-pass table before the sum. That settled boundary question 1.
- **Review.** A Plan review of the plan found three blockers; two were already answered by
  `research/records.md` and the third (the digest) was real. `/code-check branch` ran four
  rounds: 8, 3, 4 and 3 findings, none a wrong answer on a plausible table, each of rounds 2
  to 4 finding something inside the fix before. It ended on two enumerations
  (`review-close.md`): 92 argument cases, and 106 documented behaviours each tied to an
  expectation shown red. Seven subagents in all.

## Evidence

- `data-raw/logs/recovery_run/20261117_recovery_*`: the recovery run and the full mutation
  table on the code as merged with #22, #23 and #19.
- `data-raw/logs/bayesian_alignment/20261117_bayesian_alignment_check.txt`: the alignment
  check on the merged tree: PASS, no `file:line` to correct.
- `review-plan.md`, `review-round1.md` to `review-round4.md`, `review-enumeration-arguments.md`,
  `review-close.md` in this directory.

## Wrong turns kept

- The plan said no recovery source would change. One did (`R/recovery.R`), and the digest
  test was red from Phase 2 until the logged run was repeated.
- The first design of the history put a site's visits in columns by position. The round-trip
  fixture with visits not made would have slid them, which is what moved columns to labels.
- Replicate columns were first ordered by earliest start, as visits are. Review round 1 showed
  pass 2 could then come before pass 1; replicates are ordered by label alone.
- `chk::chk_whole_number()` was taken as "is a whole number". It passes a number whole to
  eight figures, and `0.07 * 100` then cut the weeks one period early for a unit starting on
  a boundary (round 2).
- A full mutation run was started before the review and stopped 3 rows in: the review's fixes
  changed what it measures.
- **The long runs were made before `main` was merged, and three sibling pull requests landed
  during them** (#22, #23, #19, each from its own session). Two of the three changed a
  recovery source, so the 25-minute run was repeated twice more and the hour-long mutation
  table three times in all. `CLAUDE.md` now says to review and merge `main` before either
  long run (owner, on `main`, during this work). With parallel sessions, the order that
  would have cost one run: review, merge, run, open the pull request at once.

## Owed

- Done: the three drafts for public repos were shown to the owner and filed as written on
  the owner's word (2026-11-17): NewGraphEnvironment/knowledge#225 (publish the per-pass
  tables), NewGraphEnvironment/bag#36 (a taxon-name lookup fetched to disk) and
  NewGraphEnvironment/crate#73 (the schema).
- The comparison against the current tables, which the issue asks for, happens in the
  reader issues; this pull request compares nothing on survey data. It is in #25 (Volcán
  Barva, SIMDeer BC), #26 (Elk River) and #28 (the fish camera sets).

Closed by: PR #36.
