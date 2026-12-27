# Review round 5: the merge of main (160f448)

## Checklist read

- `code-check.md`: "A proxy is not the property", "Verification that reads its own output", "A fix lands in one of two callers that share a harness". Every other heading by its index line only.
- `code-check-r.md`: the index lines only; the resolution changes no R code, only a comment and prose.
- Index, diff and changed files read from file. Not every changed file was read whole: `tests/testthat/test-pk_records_wi.R`, main's and the branch's mutation rows and the two logs were checked by script or by their headings, not line by line.

## Clean

No issues found.

What was checked, and what it showed:

1. **The four conflicted files.** No conflict marker is left in any tracked file. For every file either side changed, the lines the branch changed were compared with what the merge adds to main, and the lines main changed with what it adds to the branch. The only differences are the resolved lines: the header comment of `data-raw/recovery_mutate.R`, and the "Verified" line and "Not corrected" paragraph of `research/records.md`. (`data-raw/logs/recovery_run/README.md` also showed one, which is how git paired a blank line: against main it is the branch's paragraph added and nothing else.)
   - `NEWS.md`: the branch's two bullets are under the development heading, main's two under 0.8.0, 0.7.0 follows, with one blank line between sections.
   - `data-raw/logs/recovery_run/README.md`: main's paragraph of 25 December, then the branch's of 26 December, each once.
   - `research/records.md`, "Verified" line: both sides' dates and issues are there once (#59, #126 and #153 with the rest).
2. **"Not corrected".** Taking main's wording is right, though the branch did change this paragraph on purpose: `11e17be` cut its second sentence with other cuts to that file, and round 2 recorded that the cut lost nothing said nowhere else. The branch's remaining sentence would now be false of the package, since the reader puts back a clock that reset. The kept text is true of the code: `wi_shift_apply()` moves the pictures, the move to UTC is the reader's last step, and `pk_history_times()` run on the example read with no offset stops, naming the 529 timed detections whose `utc_offset` is `NA`.
3. **The header comment of `data-raw/recovery_mutate.R`.** It matches the file: cameras' clock (line 6677), what the read drops and a clock that reset (6842), calendar (7749), matrix (8041). Three groups that sit between the reset clock and the calendar (#109; #102 with #109; #140) are not named in it, and were not on either parent.
   - The table parses to 950 rows: 881 at the base, 29 of the branch, 40 of main. No id is repeated, and every source string is found exactly once in its merged file.
4. **Meaning across the two sides.**
   - `pk_history_matrix()` on the example bundle gives the same matrix read with and without an offset, and with a `timestamp` fix of one minute. The reader still writes no `NA` in `detected` there, and `dropped` does not reach the matrix. No sentence of its help is made false.
   - The digests of `units_richness.rds` and `recovery_richness.rds` still match the merged code.
   - Regenerating the help pages from the merged source changes no file.
   - `CLAUDE.md` ("All four are listed in `records_steps`"), `R/records-columns.R`, `_pkgdown.yml`, `DESCRIPTION`, `research/lessons.md`, `research/recovery.md` and the two articles: no count, sentence or guard of one side is contradicted by the other.
   - The two counts in the log README (114 rows, 116 rows) each name the commit they were run at, so the merge does not date them.

Not run: the test suite, and a build of the articles.
