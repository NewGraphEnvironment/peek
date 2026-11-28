## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, with `|` rows and evidence blocks skipped. Nothing under `## Rules that stand alone`, `## Security` or `## Spreadsheets and PDFs`: the diff is markdown only.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no headings read. The diff (a0046a3..6da48d7) changes no R, shell, Python or spatial code. It touches NEWS.md, research/recovery.md, planning/active/{findings,progress}.md, review-round6.md and the sentence csv.
- Index, diff and changed files read from file.

## Findings

- **[severity: false]** research/recovery.md:491-492. Fix (5) gives the fit before #85 a new name, "the fit of `poly(x, 2)` before #85 (unmarked on `poly`'s columns as written, two starts)". The same sentence then ends "where unmarked on `poly`'s own columns was short by up to 1.3e-3". These are two different fits, and the reader is given almost the same name for both.
  - Source: planning/active/findings.md:72-80, the table of shortfalls from the top on the 103 surveys.
  - "today `poly(x, 2)` (peek)", the two-start fit the parenthetical describes, has a largest shortfall of **9.7e-4**.
  - The 1.3e-3 belongs to "unmarked on `poly`'s columns, direct": one `occu()` call from its default start (findings.md:66-67).
  - Read as written, the clause gives 1.3e-3 to the fit the parenthetical has just defined. That is the same defect round 6's finding 5 removed (two fits under one name), now one clause over.
  - A fix: name the second fit by what it is, for example "where unmarked called directly on `poly`'s columns, from its default start, was short by up to 1.3e-3".
  - **Rule:** none

Checked and clean:
- Fix (1): `git diff origin/main...HEAD -- data-raw/recovery_mutate.R` adds 27 `id =` rows and removes none (666 at `origin/main`, 693 at HEAD).
  - Breakdown: 9 `occ-search-*`; 3 `keys-*`; `rem-gof-passes-first`; 5 for the optimiser not run (`rem-optimiser-code`, `-code-diag`, `-reason`, `conv-not-run-ignored`, `conv-not-run-warnings`); 9 `rem-differs`/rule/verdict rows. Each group matches its clause in the paragraph.
  - Six rows have `file` re-pointed from `R/pk_fit_multiscale.R` to `R/utils.R`: `ms-search-as-written`, `-one-column`, `-deficient`, `-norm-one`, `-rows-all` and `-sign`. All six edit `design_search()`.
- Fix (2): progress.md's new entry agrees with the log on every number:
  - start 01:09:33Z;
  - the run with no mutation ended 01:32:13Z, with 544 tests, 0 failed, 1 skipped;
  - finished 04:55:40Z, so 3 h 46 min;
  - 693 of 693 noticed;
  - 529 of 544 tests red, and 15 not.
  - The two load readings, 25.85 and 25.73 at 02:55 and 03:55, fall inside the rows, which ran 01:32 to 04:52. "Near 26 at two readings" matches them. The readings have no producer except this progress entry, so I could not check them.
- Fix (3): I re-ran moved_cells.R's filter against `origin/main`'s bundles. No moved cell has an old NA, and no non-numeric cell moved. The four parts it reads are the only data parts that differ, apart from removal's facts and descriptions, which add a new design. It keeps exactly the 15 listed. The only cells it drops are `split`'s `hessian` share, 0 to 0.008, which is dropped by the zero-or-one rule, and removal's five `optimiser` shares, 0 to NA. That matches the new text. The removal article (:398) and recovery.md (:1415, the tables) say the optimiser row is not run.
- Fix (4): I re-ran sentences.py at HEAD. It gives 373 sentences, 251 with a number, the same set as the csv in both directions. The csv's verdicts are 246 held by the pool, 5 read by hand and 122 with no number. numbers_pool.R gives 5 of 251. 73a43e8..6da48d7 changes only planning/, so "taken at 73a43e8" holds at HEAD. The one new sentence with no number ("Each was run by id…") was in round 6's diff.
- Fix (5), the rest:
  - findings.md:282 and :288 give 17 failures for the old fit and 16 for the shipped one, and :491 and :493 give 103 and "the same surveys as its own poly fit: TRUE". The bullet at :500-501 and NEWS.md:25 ("each of the 103 where the fit of `poly(x, 2)` before this change failed no check") match these.
  - "Two starts" for the old fit is findings.md:64.
  - No other file in R/, vignettes/, man/, tests/ or research/*.md repeats the 103 or "same 16" claim.
