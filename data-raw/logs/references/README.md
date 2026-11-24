# References checks

Logs of the check that holds `research/references.csv` to the PDFs it names.

- **What produced these.** `data-raw/references_check.R` reads every row of the record of
  citations (#60): for a work in the Zotero group library it finds the row's page in the PDF,
  confirms the page carries its printed number, and looks for the row's quote on it. It prints
  one line per row held, the counts of rows read outside the library and not read, then `PASS`
  or the failures.
- **The filename.** `yyyymmdd_references_check.txt` on the default branch and
  `yyyymmdd_i<N>_references_check.txt` on a branch named `<N>-…`, by the rule in
  `data-raw/log_name.R`; the date is UTC, and a run on the same day and branch replaces that
  day's file. A further `_planted-defects` segment is `data-raw/references_mutate.R`: the check
  run on the record as it stands, then on a copy with one defect planted a run, each of which
  it must fail with the text expected of it. It ends by holding every failure the check can
  report to the cases.
- **Why they are kept.** Each is the record that the quotes were on their pages. A log names
  the commit it ran at and says whether the tree was as committed; only a log that says it was
  is evidence for that commit. They are evidence, not leftovers.

Naming: `yyyymmdd_noun_verb-detail_target.ext` from 2026-11-24, the first file here.
