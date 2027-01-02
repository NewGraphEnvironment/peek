## Outcome

`research/recovery.md`, one file with a section per model, is now an index of the five models
and what they share, with nine notes beside it: one per model, a second for multi-scale
occupancy's rule, and one each for the searches, the penalised fits and the mutation table.
Tables a script can write stayed marked and are written by `data-raw/recovery_tables.R`; prose
was cut to what holds now, and a ledger says for each old block whether it was kept, condensed,
cut or is new. Comments in `R/` and `tests/`, the log folders' READMEs and the other research
files point at the file that now holds what they cite. No code changed.

What was learned: a check of tables, names and numbers passed a split that had lost the date,
condition, baseline, referent or source of one sentence after another, because a move or a cut
took a neighbour another sentence leaned on. A reader comparing old blocks with new ones found
most of them, and a pass over every new or changed sentence ended it. The lesson is in
`research/lessons_results.md`.

## Measurement

Words by the research check (line: 3,000 a file).

| | files | words | largest file |
|---|---|---|---|
| before, `research/recovery.md` at d7df1aab | 1 | 24,282 | 24,282 |
| after | 10 | 20,621 | 2,998 (`recovery_richness.md`) |

- Of 276 blocks of the old file: 182 kept word for word, 78 condensed, 16 cut; 6 blocks are new
  (`recovery-ledger.tsv`).
- `recovery_richness.md` is 2 words under the line.
- Whole suite after the split (`NOT_CRAN=true`, at 1e4230b): 730 tests, 0 failed, 4 skipped
  (an installed `knowledge` older than 0.22.0, and `unmarked` 1.5.2 at 23 samples).
- Public-text scan: the branch added nothing to what `main` holds.

| review round | reader | findings |
|---|---|---|
| 1 | diff | 3 fragile |
| 1b | old blocks against new | 6 bugs, 11 fragile |
| 2 | diff | 3 fragile, one inside a round 1 fix |
| 3 | every new or changed sentence | 2 bugs, 9 fragile |
| 4 | round 3's fixes | 1 fragile |
| 5 | the merge of `main` at e41a57f (ab84a74), five files resolved by hand | none |

On the tree with that merge (3be6d96, 2027-01-02): 761 tests, 0 failed, 4 skipped, for the same two
causes; the alignment check passes on its five models, and 127 of its 127 planted defects fail as
expected.

## Evidence

`data-raw/logs/bayesian_alignment/20270101_i65_*`, and `20270102_i65_*` after the merge of `main`,
with its planted defects in `planted-defects_merged.txt` here; `recovery_check.py` and `recovery_red.py`
in this directory hold the split notes to the old file and show that check red. Both read their
paths under `planning/active/`, where they ran; copy them and the ledger back there to run them.

Closed by: the pull request for branch 65-consolidate-research-recovery-md-one-sec
