## Checklist read

- code-check-python.md: not read in full (12801 bytes); no Python in the diff, so not applicable. Index read.
- code-check-r.md: index read in full; full text of "`match()` treats NA as a matchable VALUE, so two unknowns join to each other" read. The other headings that touch this diff were judged from the index (`paste()` with a zero-length argument, `sort()`/`order()` collation, `vapply(USE.NAMES = FALSE)`, `identical()` on reader results, `deparse()` / non-ASCII, `tryCatch` and `Encoding` items) and checked by running the code instead: about 150 headings not opened.
- code-check-shell.md, code-check-spatial.md: index only; nothing in the diff uses their tools. Not opened.
- code-check.md: index read; the Mechanisms prose was not opened, and the diff was checked against those shapes (one fact derived twice, a guard that fails toward pass, restore the bug and prove the guard fires) by running the code and the mutation table.
- index, diff and changed files read from file

## Probes run (read-only, from a scratch directory, `devtools::load_all()` of the checkout)

- All 822 rows of `data-raw/recovery_mutate.R`: each edit's source text occurs exactly once in its file (the script's own pre-run check), and each planted file still parses. 0 bad. This covers the 4 existing rows the branch re-pointed and the 18 new ones.
- In `LC_ALL=C`, `en_US.UTF-8` and `en_US.ISO8859-1`, one site spelled in Latin-1 and in UTF-8:
  - `pk_history_build()` as a sites x visits matrix, a sites x visits x replicates array, `visit = "replicate"` (with and without `count`): one row per site, the detection kept, same order in all three sessions.
  - `pk_records_check()` messages: all six unit and visit messages name the unit by the first row's characters, in UTF-8.
  - `pk_effort_tally(by = "week")`: one site, units 2.
  - `pk_history_units()` by a column and by cuts: one name per unit and piece.
- `match()` holds Latin-1 and UTF-8 spellings as one in the C locale; `unique(data.frame(...))` also holds them as one, so `units_label()`'s clash test does not fire on a spelling difference.
- `codetools::checkUsage()` on `units_cut`, `units_by`, `units_label`, `pk_history_build`, `history_by_days`, `pk_records_check`, `pk_effort_tally`, `history_order`, `text_order`: no leftover reference to a removed variable (`unit`, `key`). No R line is over 120 characters.
- `origin/main` has no commit this branch lacks, and its NEWS head is `# peek 0.4.1`; the new bullet sits under a new development heading.

## Findings

## Clean
No issues found.
