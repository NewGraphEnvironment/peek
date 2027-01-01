## Checklist read

Read `diff_round3_fixes` (with a word diff of `b669a9c`), `planning/active/review-round3.md`, `research/recovery.md` and the nine other `recovery*.md` notes, the `split` fit logs, `data-raw/recovery_mutate.R` (rows evaluated from a scratch script), the #14 and #93 archives, the `richness_range` logs and the old `d7df1aab:research/recovery.md`.

## Findings

- **[severity: fragile]** research/recovery_occupancy.md, "Outside it", the `split` paragraph ("where 0.947 and 0.949 of the fits end") — the two restored figures have no referent. The sentence that gave them per machine in the old text is not in this file, so nothing says they are one share per machine. They are also in M1 Max, M4 Max order (old text: 0.949 on the M4 Max, 0.947 on the M1 Max), while the paragraph names the machines M4 Max first, so the natural mapping is wrong. Say "0.949 of the fits on the M4 Max and 0.947 on the M1 Max".
  - **Rule:** none

## Verdicts

Changed sentences, in diff order:

1. guards, "A row restores a defect in the package's code, a file under `R/` in all but one (`rem-gof-table-check` ...)": ok. Of 1,028 rows, 1,027 name a file under `R/`; that one alone is in `data-raw/recovery_run.R`.
2. guards, "Each was shown red by hand ...": ok, reflow only.
3. guards, "... occupancy's 90% interval returned as a 95% one ...": ok. Row `interval-90` runs occupancy's and the fit object's tests, and its red list includes the `unmarked` comparisons.
4. multiscale, bar pointer: ok.
5. multiscale, "every table below is from": ok. Below it are built, list, designs, flags, states and gof; the fit-time table is above.
6. multiscale_rule, bar pointer: ok; "The rule itself" after it still reads.
7. occupancy header, "(that table is in `recovery_search.md`)": ok.
8. occupancy, bar pointer: ok.
9. occupancy, "where 0.947 and 0.949 of the fits end": FAIL (finding). The figures match the log's optimiser shares.
10. occupancy, the rest of that paragraph: ok, reflow.
11. overlap, bar pointer: ok.
12. penalised, bar pointer: ok.
13. removal, bar pointer: ok.
14. removal, "the tables below are from, bar the candidate statistics'": ok. Below are built, list, designs, flags and gof from the run at `e23e9dd`, and the typed candidates table from `removal_gof_choose.R`.
15. richness, "The bar is in `research/recovery.md`": ok.
16. richness, "A prototype came before any test and found three things ...": ok.
17. richness, first bullet, "(a review probe of 400 surveys, in #14's archive)": ok. `review-round2.md` there has the third branch at 0.76 at 2,000 units on 400 surveys a size.
18. richness, "It chose 600 to 2,000 units (...)": ok. The dropped "on the M1 Max and again on the M4 Max" is still told by the log folder's README, and nothing left in the sentence depends on it.
19. richness, the rest of that paragraph: ok, reflow with no word changed.
20. richness, "every table below is from, bar the units table": ok. Below are built, list, designs, the units table (`richness_units.R`) and flags.
21. search, "A further case was already in the package's own tests ...": ok.
22. search, "as it was before #85 (unmarked on `poly`'s own columns, two starts)": ok. #93's findings give 103 of 120 for that fit, and 31 short by more than 1e-6.
23. search, the sentences reflowed after it: ok.

The new bar-pointer lines: `research/recovery.md` states what they promise (the bar, the 5% bar for a count, "among the rest", which checks a share counts, an estimate with no interval).
