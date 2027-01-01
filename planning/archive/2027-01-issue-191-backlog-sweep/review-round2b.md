# Review round 2, share b: batches 35 and 37 to 41 against main as it is now

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under "Mechanisms", table rows skipped; its other headings in the index only.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: no section read whole. Their headings were searched in the index by word (workbook, table, path, count, test, stale and the like), and none names a shape of this share, which is prose, paths and counts.
- index, diff and changed files read from file (the index by its headings; of the diff and the changed files, this share's sections, read from the checkout at 4496a5e)

## Findings

- **[severity: fragile]** planning/backlog.md, batch 41's Touches line: it lacks `research/dependencies.md`. Since move 22 that file says "**readxl** is in Suggests for the two readers of PCR results (#27), which take a workbook as well as a CSV" and "It is suggested rather than imported since a survey in a CSV never calls it". A third reader that takes only a workbook makes the first sentence untrue. `research/public.md` says the same of readxl ("suggested since #27 for workbooks of PCR results") and is on the line. `DESCRIPTION` and the survey's files need nothing, since readxl is already there.
  Also conditional on the plan: if the reader marks a clock whose offset is not known, as `pk_records_wi()` does, `R/pk_history_times.R`, its help page and `tests/testthat/test-pk_history_times.R` come too. On main that step stops with "Read the bundle again with `pk_records_wi(utc_offset = )`", and the help and four expectations of the test name that reader. Move 24's branch changes all three files for this reason. Batch 40's reader writes no `time`, so it does not meet this.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/backlog.md, batch 40 (text round 1 changed, item 7 of the brief): "`wi_csv_read()` ... since move 22 takes what its messages call the file's owner, so it is used as it stands". One message does not take it. Run on main: `wi_csv_read("/nowhere/weir.csv", whose = "The file")` stops with "The bundle has no weir.csv: /nowhere/weir.csv." The PCR readers never reach it, because `pcr_file_read()` checks that the path exists first. So a weir reader that calls it as the batch says tells a user with a mistyped path about a bundle. The conclusion holds with one clause added: the reader checks the path itself first, as `pcr_file_read()` does, and then `R/records-wi.R` stays off Touches.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## For whoever merges second (no defect in this diff)

- Move 24's branch (3ec9810) adds to the older pass's paragraph of `planning/backlog.md` that #193 and #194 are split out and "neither is placed in this file". This pass places both, so the clause is false once both are merged. Git may take both texts without a conflict.
- The same branch already splits the row of `research/boundary.md` on the three sources into #28 and "#193, #194". Batches 40 and 41 name that file, so nothing is missing.
- `data-raw/logs/bayesian_alignment/` is on the lines of batches 40 and 41, though no row of the alignment check cites a reader's file or `data-raw/recovery_mutate.R`. Move 22 changed those and did not run the check, as its plan allowed. It is the only path that makes moves 33 and 34, and 33 and 35, a clash.

## Checked and held

| what | how | result |
|---|---|---|
| Touches paths of batches 35 to 41 | every path tested against the checkout and the four exported branches | each unmarked path exists, or is a file an open branch makes (`recovery_overlap.md`, `recovery_richness.md` and `recovery_guards.md` in `br2/65`, `bayesian_alignment_richness.md` in `br2/80`); no path marked "a new" exists in either |
| 35: 3,215 and 3,069 words; the two topics named | the research check rerun; the headings | held; the two topics are 557 and 880 words by a plain count, so moving each leaves its file over 300 under the line before any of the fourteen is added |
| 37: 4 and 5 designs, number words to ten, the 0.02 sentence, the untried list, the design tests | the article, `R/pk_fit_overlap.R`, `research/public.md`, the tests | held; occupancy's wording is in `tests/testthat/test-recovery-occupancy.R` |
| 38: 10 and 13 designs, number words to thirteen, the untried list | the article and `research/public.md` | held |
| 37, 38: 85, 56, 67, 14 and 65 minutes, and under one | start and finish lines of the six logs | held (the last is 36 s) |
| 39: 1 of 2, 12 of 15, 2 of 3, 0 of 29, 1 of 24; 8 of 15 hold a number; `margin = 2` twice; six constants and one | #186's script rerun on each model, richness in `br2/80`; the files | held |
| 40 and #193: 2,520 rows, 5,952 and 5,784 slots, 241 days, 116 outages, 15 codes, 17 species and seasons, the two odd labels | counted on the published file, read by `wi_csv_read()` as it is on main | held; the 9 hours of Chinook in 2021 were not recounted |
| 40: the line of `research/records.md` to correct | line 239, "not counted that season" | still there, on main and on move 24's branch |
| 41 and #194: three sheets, 21,789 rows, 81 windows, 17,207 and 4,582 dates, 11,019 not annotated, 2% to all | counted on the published workbook, read by `pcr_workbook_read()` as it is on main | held; every serial date comes back to the second and agrees with the sheet's day of the year |
| 40, 41: other files a new reader touches | the files pull request 195 changed; every tracked file that names a reader; `_pkgdown.yml` selects by `starts_with("pk_records_")` | nothing missing but the finding above |
| 40, 41 against #193 and #194; batch 29's note | bodies on GitHub equal the saved ones; #28's body | held: #28 keeps the archive reader alone |
| Moves, Order, lanes, members of moves 30 to 35 | `list`, `lanes`, `members` | agree with the sections: issue counts, batches, lanes, waits |
| #196, #197, #198 | `umbrellacheck`, and the `umbrella` text compared line by line | agree with the file but for the members' titles, which come from GitHub and are right; bodies on GitHub equal the saved ones |
| #194 | `umbrellacheck 35` | the one "waits" note, as the brief says |
| what move 22 does that a batch says is to be done | its whole diff outside its own new files | nothing: no batch repeats or contradicts it |
