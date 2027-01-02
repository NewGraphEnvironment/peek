## Checklist read

The ten `research/recovery*.md` files whole, the old `d7df1aab:research/recovery.md`, `sentences.tsv` and `diff_other`, with claims checked against code, tests, logs, CSVs, help pages and planning archives; rule headings are from the code-check conventions index, none of which fits better than `none`.

## Findings

- **[severity: bug]** research/recovery_multiscale.md:77 — "The logged run every table in this file is from" is false: the fit-time table above it (line 48) is from `data-raw/logs/multiscale_time/20261118_multiscale_time_goccu.txt` at `445f2ec`, not the run at `e23e9dd`. The old text said "this section", whose heading came after that table. Say "every table below".
  - **Rule:** none
- **[severity: bug]** research/recovery_removal.md:63 — the same sentence is false here: the candidates table (line 209) is typed from `data-raw/logs/removal_gof/20261202_i109_02_removal_gof_choose.txt`, a run of `removal_gof_choose.R`. Say "every marked table", or except it.
  - **Rule:** none
- **[severity: fragile]** research/recovery_richness.md:216 — "every table below is from" the logged run, but the units table below it (line 320) is from `data-raw/richness_units.R` at `332575c`. Verbatim from the old text, so not caused by the split; its own paragraph says "drawn apart from the run above". Same fix as the two above.
  - **Rule:** none
- **[severity: fragile]** research/recovery_richness.md:95 — "(on 400 surveys)" was "(code review round 2, on 400 surveys)". The section opens by saying each finding was "measured again by a script that is kept (`data-raw/richness_range.R`)", and that script and its log give no share of fits in the third branch; the figure's only source is the review (#14's archive, `review-round2.md`).
  - **Rule:** none
- **[severity: fragile]** research/recovery_search.md:7 — "The package's own tests held another" now follows "one of the 46 was a true boundary", so it reads as another true boundary, the opposite of what it means (another case of `occu()` stopping short). The old text said "A fourth case".
  - **Rule:** none
- **[severity: fragile]** research/recovery_search.md:51 — "the 103 surveys where the fit of `poly(x, 2)` on `poly`'s own columns fails no check" lost "before #85" and "two starts". It is now present tense, no shipped fit runs on those columns, and it can be read as the direct `occu()` call that #93's findings count separately. Line 61 then says the shipped `poly(x, 2)` fails 16 of 120, which leaves 104, not 103.
  - **Rule:** none
- **[severity: fragile]** research/recovery_occupancy.md:121 — "with no finite best slope the search climbs until its limit of 100 steps" lost "where 0.947 and 0.949 of the fits end", so it says every fit climbs to the limit; about 5% do not.
  - **Rule:** none
- **[severity: fragile]** research/recovery_guards.md:89 — "a 90% interval returned as a 95% one is noticed by the tests that compare an interval with `unmarked`'s, and not by the recovery tests" was in occupancy's section. In the file all models share it reads as true of every model; overlap and richness have no `unmarked` comparison. Name occupancy (the row `interval-90`).
  - **Rule:** none
- **[severity: fragile]** research/recovery_guards.md:55 — "A row restores a defect in a file under `R/`" is false: row `rem-gof-table-check` (#109) plants its defect in `data-raw/recovery_run.R`. The old text said "each of its rows edits a file under `R/`", so it was already false; the reason given for the three reference tests having no row rests on it.
  - **Rule:** none
- **[severity: fragile]** research/recovery_occupancy.md:3 — "the starts table's `recovery_starts.csv`": the starts table moved to `recovery_search.md` and this file no longer holds one or says where it is, while the sentence goes on "the tables here ... are written from those".
  - **Rule:** none
- **[severity: fragile]** research/recovery_occupancy.md:93, recovery_multiscale.md:160, recovery_removal.md:141, recovery_overlap.md:20, recovery_richness.md:22, recovery_penalised.md:113 — "the bar", the "meets the bar" column and "among the rest" are defined only in `research/recovery.md`, and none of these six files names it (0 matches for `recovery.md` in each). Code comments, the alignment files and `public.md` now send readers straight to them. Multi-scale, overlap and penalised never give the numbers; occupancy gives them only under the state table, removal only for a count. One line at the head of each file pointing to `recovery.md` closes it.
  - **Rule:** none


## Enumeration

### Population 1: the 138 new or changed sentences

129 ok, 9 FAIL.

- 1 ok
- 2 ok
- 3 ok
- 4 ok
- 5 ok
- 6 ok
- 7 ok
- 8 ok
- 9 ok
- 10 ok
- 11 ok
- 12 ok
- 13 ok
- 14 ok
- 15 ok
- 16 ok
- 17 ok
- 18 ok
- 19 ok
- 20 ok
- 21 ok
- 22 ok
- 23 ok
- 24 ok
- 25 ok
- 26 ok
- 27 ok
- 28 ok
- 29 ok
- 30 ok
- 31 ok
- 32 ok
- 33 ok
- 34 ok
- 35 ok
- 36 ok
- 37 ok
- 38 ok
- 39 ok
- 40 FAIL false: one mutation row (rem-gof-table-check) plants its defect in data-raw/recovery_run.R, not under R/ (carried from the old text)
- 41 ok
- 42 ok
- 43 ok
- 44 ok
- 45 ok
- 46 ok
- 47 ok
- 48 ok
- 49 ok
- 50 FAIL lost its model: was in occupancy's section; now reads as a claim about every model, and overlap and richness have no comparison with unmarked
- 51 ok
- 52 ok
- 53 ok
- 54 ok
- 55 ok
- 56 ok
- 57 ok
- 58 ok
- 59 ok
- 60 ok
- 61 ok
- 62 ok
- 63 ok
- 64 ok
- 65 ok
- 66 ok
- 67 FAIL false: 'every table in this file' takes in the fit-time table, which is from the multiscale_time log at 445f2ec
- 68 ok
- 69 ok
- 70 ok
- 71 ok
- 72 ok
- 73 ok
- 74 ok
- 75 ok
- 76 ok
- 77 FAIL 'the starts table' is no longer in this file (it is in recovery_search.md) and the sentence does not say so
- 78 ok
- 79 ok
- 80 ok
- 81 ok
- 82 ok
- 83 ok
- 84 ok
- 85 FAIL lost 'where 0.947 and 0.949 of the fits end': now reads as every fit climbing to the limit
- 86 ok
- 87 ok
- 88 ok
- 89 ok
- 90 ok
- 91 ok
- 92 ok
- 93 ok
- 94 ok
- 95 ok
- 96 ok
- 97 ok
- 98 ok
- 99 ok
- 100 ok
- 101 ok
- 102 ok
- 103 ok
- 104 ok
- 105 ok
- 106 ok
- 107 ok
- 108 ok
- 109 ok
- 110 ok
- 111 ok
- 112 ok
- 113 ok
- 114 ok
- 115 FAIL false: 'every table in this file' takes in the candidates table, typed from the removal_gof_choose.R log
- 116 ok
- 117 ok
- 118 ok
- 119 ok
- 120 ok
- 121 ok
- 122 FAIL lost its source (code review round 2); the section now attributes it to data-raw/richness_range.R, which does not measure it
- 123 ok
- 124 ok
- 125 ok
- 126 ok
- 127 ok
- 128 FAIL 'another' now follows 'one of the 46 was a true boundary', so it reads as a second true boundary
- 129 ok
- 130 ok
- 131 ok
- 132 FAIL lost 'before #85': which fit fails no check on 103 surveys is no longer said
- 133 ok
- 134 ok
- 135 ok
- 136 ok
- 137 ok
- 138 ok

### Population 2: the other sentences of the ten files

Each file read whole. Counts are by a script that splits prose at sentence ends (tables, headings and comments excluded), less the file's rows in `sentences.tsv`, so they are approximate.

| file | sentences checked | failures |
|---|---:|---|
| `recovery.md` | 30 | none |
| `recovery_guards.md` | 9 | none (its two failures are in population 1) |
| `recovery_multiscale.md` | 71 | line 160, "meets the bar" undefined here (last finding) |
| `recovery_multiscale_rule.md` | 89 | none |
| `recovery_occupancy.md` | 98 | line 93, the same |
| `recovery_overlap.md` | 72 | line 20, the same |
| `recovery_penalised.md` | 106 | line 113, the same |
| `recovery_removal.md` | 57 | line 141, the same |
| `recovery_richness.md` | 114 | line 22, the same; line 216, "every table below" |
| `recovery_search.md` | 33 | none |

Looked at and not counted: `recovery_occupancy.md`'s "So the difference cannot be removed" stands without the cut magnitudes but says nothing false; `recovery.md:19` "Three parts" leaves out the multi-scale rule file, which the table above it lists.

### Population 3: changed citations outside the ten files

No failures: each named file holds what the sentence promises. Changed lines checked (added lines in `diff_other`):

| file | lines | verdict |
|---|---:|---|
| `CLAUDE.md` | 9 | ok |
| `R/pk_fit_multiscale.R` | 1 | ok |
| `R/pk_fit_occupancy.R` | 1 | ok |
| `R/recovery-multiscale.R` | 1 | ok |
| `R/recovery.R` | 2 | ok |
| `data-raw/logs/multiscale_samples/README.md` | 2 | ok |
| `data-raw/logs/multiscale_shared/README.md` | 1 | ok |
| `data-raw/logs/multiscale_starts/README.md` | 1 | ok |
| `data-raw/logs/multiscale_time/README.md` | 1 | ok |
| `data-raw/logs/overlap_interval/README.md` | 1 | ok |
| `data-raw/logs/overlap_smoothing/README.md` | 1 | ok |
| `data-raw/logs/recovery_run/README.md` | 27 | ok (the new table's commits and counts match the logs' own) |
| `data-raw/logs/removal_gof/README.md` | 1 | ok |
| `data-raw/logs/richness_range/README.md` | 1 | ok |
| `data-raw/logs/richness_units/README.md` | 1 | ok |
| `data-raw/multiscale_starts.R` | 1 | ok |
| `data-raw/recovery_mutate.R` | 1 | ok |
| `data-raw/recovery_tables.R` | 39 | ok (header comment agrees with the code; not run) |
| `research/README.md` | 16 | ok |
| `research/bayesian_alignment.md` | 6 | ok |
| `research/bayesian_alignment_multiscale.md` | 7 | ok |
| `research/bayesian_alignment_overlap.md` | 1 | ok |
| `research/bayesian_alignment_removal.md` | 4 | ok |
| `research/dependencies.md` | 4 | ok |
| `research/histories.md` | 1 | ok |
| `research/lessons_results.md` | 4 | ok |
| `research/public.md` | 6 | ok |
| `research/references.md` | 3 | ok |
| `tests/testthat/test-pk_fit_overlap.R` | 1 | ok |
| `tests/testthat/test-recovery-bundle.R` | 1 | ok |
| `tests/testthat/test-recovery-multiscale-hard.R` | 1 | ok |
| `tests/testthat/test-recovery-multiscale.R` | 1 | ok |
| `tests/testthat/test-recovery-occupancy-hard.R` | 2 | ok |
| `tests/testthat/test-recovery-occupancy.R` | 1 | ok |
| `tests/testthat/test-recovery-overlap-hard.R` | 1 | ok |
| `tests/testthat/test-recovery-overlap.R` | 1 | ok |
| `tests/testthat/test-recovery-removal.R` | 1 | ok |
| `tests/testthat/test-recovery-richness.R` | 1 | ok |
