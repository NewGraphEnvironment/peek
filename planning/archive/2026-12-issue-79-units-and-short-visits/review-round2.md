# Code-check round 2, branch review (#79)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped); none of the 25 other headings.
- code-check-r.md: 6 headings read ("`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "A `data-raw/` script must load the source tree, not the installed package"; "as.POSIXct on character infers ONE format for the whole vector"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "A `{python}` chunk needs reticulate even with `eval = FALSE`", read by a search that matched it); 130 not read.
- code-check-shell.md: 0 read, 77 not read (the diff has no shell).
- code-check-spatial.md: 0 read, 101 not read (the diff has no spatial code).
- Index, diff and changed files read from file.

## Findings

- **[severity: fragile]** data-raw/history_units_measure.R:41-43 — the fixes are filtered with `fixes[fixes$dataset %in% dataset, , drop = FALSE]` and nothing checks or prints what is left. A fixes file with no `dataset` column gives `NULL %in% dataset`, which is `logical(0)`, and a `WI_DATASET` that is mistyped matches no row. Either way zero fixes are applied, with no message, since `WI_DATASET` is also used only as the survey's name. The script's sibling over the same inputs, `data-raw/records_wi_compare.R:51` and `:57`, refuses a file with no `dataset` column and logs `fixes given: n`. This script does neither, so its logs cannot show that fixes were applied, although `research/records.md` ("fixes applied") and the logs README say so. For the record: run on this Mac at review time, the fixes file holds 17 rows for the season survey and none for the place-year survey, so the committed season log could have applied 17 fixes. The log just does not show that it did. Fix: copy the sibling's guard, and print `nrow(fixes)` in the `read:` line.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A guard that fails toward pass"

- **[severity: fragile]** R/pk_history_units.R:62-63 (example comment, published in the help and on the site) — "these cameras ran from March into May, so each is cut at midnight UTC on 1 April" is false for one of the example bundle's eight deployments. `P01_b` runs from 2021-04-15 to 2021-05-30 and is not cut. The other seven, `P01_a` to `F01_a`, start between 1 and 5 March and are cut. Measured at HEAD with `pk_records_wi(system.file("extdata", "wi_example", ...))`. The code is correct and only the sentence's "each" is wrong: "each place" would be true, since every place has a deployment across 1 April.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/records.md:334 — "Leaving out short weeks raises weekly detection, most where a survey has the most short weeks". Read by count, this is false: the season survey has the most short weeks (1,196 by unit, against 532), but the smaller rise (mule deer 35.9% to 37.1%, black bear 16.0% to 16.8% at half a week, against 48.8% to 55.0% and 37.7% to 43.6% for the place-year survey). It holds only for the share of weeks that are short (532 of 2,951 is 18%, against 1,196 of 17,253, which is 7%). Say "the largest share of short weeks". Every other number in the section was checked against the two logs and agrees: deployments, places, units, pieces, detections, weeks wide, short weeks, every row of the fits table, "more than doubles" (487 to 1,196), and "at most 1.8 percentage points at half a week, 2.2 at a full week".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Notes (not findings)

- The mutation row `units-by-number-na` (round 1's fix, 5fd6d6f) is not in `data-raw/logs/recovery_run/20261215_i79_recovery_mutate_rows.txt`, which ran at 62e5cef with 80 rows. All the other 35 new or changed rows are in it, each NOTICED. At HEAD the row's edit matches its file exactly once and the mutated file parses (checked with the other 35 rows' edits), but no log shows it going red.
- Probed, and held:
  - `pk_history_units(cuts =)` after `pk_events_group()`: no `event` on a made row.
  - `pk_events_group()` after the cut.
  - A tibble input with an extra factor column that differs within a deployment: it is `NA` on the made rows.
  - The `pk_history_build()` example: four weeks are left out, two of them with a detection, as its comment says.
  - The `by` example's units.
  - Both test files pass (21 and 21 blocks), run in a detached worktree.
  - Issue numbers the diff adds outside `planning/` (#121, #123) name the right issues.
