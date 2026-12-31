## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: 16 headings read, the prose of the 14 under Mechanisms, "Do not edit files a long test run is reading" and
  "Documentation Staleness"; 23 not read.
- `code-check-shell.md`: 2 headings read, each in part ("`gh` CLI" and "Git plumbing calls whose default answers a
  different question"); 77 not read.
- `code-check-r.md`: 0 headings read, 142 not: the diff holds no R.
- `code-check-spatial.md`: 0 headings read, 103 not: the diff holds nothing spatial.

index, diff and changed files read from file: the index in part, the diff and the changed files as the same text in the
checkout (batches 27 to 34 and their rows whole, the plan, the notes, both earlier reviews; the edit script in part, and run).

## Findings

- **[severity: fragile]** planning/backlog.md:808 (batch 28, move 23) — the `**Touches:**` line holds the suggested answer's files
  only, while the prose under it says what two of the gate's other answers need: "its first, as a documented dataset, needs
  a help topic and a section of `_pkgdown.yml`", and "the body's second way is a new export". `_pkgdown.yml` is not on the
  line, nor is any file under `R/` or `man/`, nor `NAMESPACE`. Batch 27's line does carry the files its third answer alone
  needs (`_pkgdown.yml`, `research/boundary.md`), so the two lines follow different rules. If the owner picks the first or
  second way, a build that keeps to the line stops at `pkgdown::check_pkgdown()` (first way), and the clash check cannot show
  `_pkgdown.yml` as shared with move 22. Either way a new file under `R/` also has to be named in a list in
  `R/records-columns.R` or `R/recovery.R`, or `tests/testthat/test-recovery-bundle.R` fails; the second list is in every
  model's digest, so the first is the one to use. The suggested answer does not meet this. The smallest fix is `_pkgdown.yml`
  on the line and a sentence naming the rest as the other answers' files. The same line is in
  `planning/active/backlog_edits.py`. Not an earlier round's edit.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** planning/backlog.md:830 (batch 29, move 24) — the line lacks `_pkgdown.yml`, the one shared kind of file on
  which batches 27 and 29 disagree. Batch 29 says batch 27's question on spreadsheets "comes up here too, and whichever is
  built second follows the first's answer". One of that question's three answers is a table already read, which batch 27
  says changes the family's definition in `CLAUDE.md`, `_pkgdown.yml`, `R/records-columns.R` and `research/boundary.md`.
  Nothing orders moves 22 and 24, so if 24 is built first and that is the answer, it makes the change. Three of the four
  files are on its line for other reasons, and `_pkgdown.yml` is not. Batch 29's prose does not name the change either. The
  suggested answer (a path) does not meet this. The same line is in `planning/active/backlog_edits.py`. Not an earlier
  round's edit; round 1's fix added the fourth file to batch 27 only.
  - **Rule:** code-check.md "One fact derived twice"

No file is missing from any of the eight lines under the suggested answers, and no path on a line is without a reason.

## The set

**How it was taken.** For each batch: the files its prose, its `## Order` row and its members' issue bodies and comments name
(#27, #47, #28, #81, #83, #65, #104, #56, #80); a search of the tracked files, outside `planning/` and the dated logs, for what
the work makes stale; the scripts and tests that compare a list with its source, opened; and the files of pull requests #77,
#82, #136, #84, #100, #172 and #175. Then each line was compared both ways. **Size:** 140 entries on the eight lines (30, 4,
29, 11, 36, 14, 8, 8), and the candidates off them in the second table.

**Paths.** All 140 tested: each one the line calls "a new" is absent, and each other one exists and is tracked. No path is
twice on one line.

### On the lines

| batch | files on the line | why the work changes them | verdict |
|---|---|---|---|
| 27 | the two new readers, their two help pages and two test files; `NAMESPACE` | two exports | held |
| 27 | `R/records-columns.R` | `records_readers`; `tests/testthat/test-recovery-bundle.R` fails on an `R/` file in no list | held |
| 27 | `R/pk_history_build.R`, its help page and its test file | visits and replicates numbered by position; the help and the tests describe labels | held |
| 27 | `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/` | the row `records-readers-missing` holds the text of `records_readers`; rows for the new tests, and their log | held |
| 27 | the new comparison script and its new logs folder | #27's plan, step 3; as #77 and #82 | held |
| 27 | `research/records.md` | "the other mappings are on paper until each reader's issue" | held |
| 27 | `research/public.md` | the reader row says #27 is not built; the dependency row is re-checked when a package is added | held |
| 27 | `research/boundary.md`, `_pkgdown.yml` | the third answer only: "files on disk" | held, for that answer |
| 27 | `DESCRIPTION`, `research/dependencies.md`, `research/dependencies.csv`, `data-raw/dependencies_candidates.csv`, `data-raw/dependencies_tables.py`, `data-raw/logs/dependencies_measure/` | readxl suggested and measured; the tables script stops on a package with no verdict | held |
| 27 | `vignettes/peek.Rmd`, `CLAUDE.md`, `NEWS.md` | "two sources so far", "no reader yet"; the readers named one by one; the release note | held |
| 27 | `research/lessons.md`, `data-raw/logs/bayesian_alignment/` | a branch's lessons; the check's log, which #77, #82 and #172 each added | held |
| 28 | `vignettes/peek.Rmd`, the new script, the new `.rds`, `NEWS.md` | the suggested answer, whole | held; first finding for the other answers |
| 29 | the three new readers, their three help pages and three test files; `NAMESPACE`; `R/records-columns.R` | three exports, and `records_readers` | held |
| 29 | `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, the new comparison script and its logs folder | as batch 27; #28's plan, step 3 | held |
| 29 | `research/records.md` | the weir's table, and nothing of baited video or the underwater camera | held |
| 29 | `research/boundary.md`, `research/public.md` | "wait on #28" and "not built: #28"; "#28 are not built" | held |
| 29 | `DESCRIPTION` and the five survey files batch 27 has | xml2 or readxl | held |
| 29 | `vignettes/peek.Rmd`, `CLAUDE.md`, `NEWS.md`, `research/lessons.md`, `data-raw/logs/bayesian_alignment/` | as batch 27 | held; second finding for `_pkgdown.yml` |
| 30 | `R/pk_diag_gof.R`, `R/pk_fit_multiscale.R`, their two help pages, `NEWS.md` | the sentence for #81 | held |
| 30 | `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md` | #83's rows, and the cited lines of both `R/` files (4 and 24) | held |
| 30 | `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/` | `n_quotes` and `n_pages` are pinned for each file; the logs | held |
| 30 | `research/references.csv`, `research/references.md` | notes that cite lines of the two help blocks; "six of its rows" | held |
| 31 | `research/recovery.md`, five new files | the split | held |
| 31 | `data-raw/recovery_tables.R` | writes between markers in the one path | held |
| 31 | `data-raw/recovery_mutate.R`, `data-raw/multiscale_starts.R`, `R/pk_fit_occupancy.R`, `R/pk_fit_multiscale.R`, `R/recovery.R`, `R/recovery-multiscale.R` | comments that name the file | held |
| 31 | the ten test files | comments that name the file: every one the search finds, and no other | held |
| 31 | two log READMEs | "A first measurement, kept" and "The two starts", cited by heading | held |
| 31 | `CLAUDE.md`, `research/README.md`, `research/public.md`, `research/dependencies.md`, `research/histories.md`, `research/references.md`, the three alignment files, `research/lessons_results.md` | each names the file, most by a section | held |
| 31 | `data-raw/logs/bayesian_alignment/` | the check is run after a cited file changes | held |
| 32 | the new reader, its help page and its test file; `NAMESPACE`; `R/records-columns.R`; `data-raw/recovery_mutate.R`; `data-raw/logs/recovery_run/` | one export, as batch 27 | held |
| 32 | `research/records.md`, `research/public.md`, `vignettes/peek.Rmd`, `CLAUDE.md`, `NEWS.md` | a new mapping with rerun columns; the comparison row; the sources; the readers' list; the release note | held |
| 32 | `research/lessons.md`, `data-raw/logs/bayesian_alignment/` | as batch 27 | held |
| 33, 34 | the new alignment file, `data-raw/bayesian_alignment_check.R` | the read, and its entry in `reviews` and `models` | held |
| 33, 34 | `data-raw/bayesian_alignment_check-model.R` | its five CSVs leave out these models' smoothing, interval and range files, which have no `model` column to filter on | held |
| 33, 34 | `research/bayesian_alignment.md`, `research/README.md`, `CLAUDE.md` | "not yet read" for each; a row for each file; the models the check covers | held |
| 33, 34 | `research/lessons.md`, `data-raw/logs/bayesian_alignment/` | lessons; the check's logs | held |

### Considered, and off the line

| batch | file | verdict |
|---|---|---|
| 28 | `_pkgdown.yml`, `NAMESPACE`, `R/records-columns.R`, a file under `R/`, one under `man/` | missing for the first or second way: first finding |
| 29 | `_pkgdown.yml` | missing for one answer: second finding |
| 27, 29, 32 | `tests/testthat/test-recovery-bundle.R`, `tests/testthat/test-names.R` | read the lists and the exports; no edit |
| 27, 29, 32 | `R/recovery.R` | in #77 only because that pull request made `records_readers`; no edit |
| 27, 29, 32 | `README.md`, `research/README.md` | neither names a built reader or counts them; no edit |
| 27, 29 | `data-raw/dependencies_fail_check.R`, `data-raw/dependencies_rule.R`, `data-raw/dependencies_rule_check.R` | none pins the packages or their number; #136 changed only a comment in the first |
| 27, 29, 32 | `research/references.csv` | needs a row only if a help page cites a work, and neither built reader does |
| 27 | `tests/testthat/helper-records.R`, `tests/testthat/test-pk_records_pool.R` | the first already numbers samples and replicates; the second compares through the same function |
| 32 | `_pkgdown.yml`, `research/boundary.md`, `DESCRIPTION` | it takes its input as batch 27 does, so any change there is move 22's |
| 28 | `CLAUDE.md`, an old line of `NEWS.md` | the first names the article by its path, not its title; the second is a past release's record |
| 30 | `research/bayesian_alignment_removal.md` | cites no line of either `R/` file and has no `no_false_positive` row |
| 30 | `research/recovery.md`, `vignettes/multiscale.Rmd` | both already say what the check does not see |
| 31 | `data-raw/recovery_run.R`, the other log READMEs | left out on purpose |
| 33, 34 | `data-raw/bayesian_alignment_mutate.py`, `data-raw/bayesian_alignment_fixture.R` | the first reads the `models` line from the check and plants in the first two models only; no edit |
| 33, 34 | `research/recovery.md` | says each read "is its own issue", which stays true |

### The two other checks

| check | verdict |
|---|---|
| batches 27 and 29 on shared kinds of file | they agree on all but `_pkgdown.yml` (second finding); the other differences are each batch's own readers, help pages, tests, comparison script and logs, and batch 27's three `pk_history_build` files |
| the edit script over `origin/main`'s file, stand-in replaced by #177, equals `planning/backlog.md` | run on a copy, compared byte for byte: identical |
| private text in the added lines | none found: home paths and host names; private repository names were not searched in this half |
