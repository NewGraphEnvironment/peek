# Bayesian alignment checks

Logs of the check that holds `research/bayesian_alignment.md` to its books and to the code.

- **What produced these.** `data-raw/bayesian_alignment_check.R` looks for every quoted
  passage on the printed page it cites, in the PDFs of *Statistical Rethinking* (2nd ed.) and
  *Bayesian Data Analysis* (3rd ed.), and holds every row of the file's table of choices to
  the line of code it names. It prints one line per quote and per table, then `PASS` or the
  failures.
- **The filename.** `yyyymmdd_bayesian_alignment_check.txt`: the UTC date of the run. A run on
  the same day replaces the day's file, so the file is the last run of that day. A further
  `_<what>` segment is a run made for one question:
  `20261116_bayesian_alignment_check_planted-defects.txt` is the check run on a fixture it
  passes and then on 36 copies with one defect each, every one of which it must fail with the
  message expected of it.
- **Why they are kept.** Each is the record that the quotes were on their pages and the rows
  on their lines at the commit it names. They are evidence, not leftovers.

Naming: `yyyymmdd_noun_verb-detail_target.ext` from 2026-11-16, the first file here.
