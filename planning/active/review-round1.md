## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows skipped), and "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". The other 23 H3s not read.
- code-check-r.md, by heading: "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`data.frame()` recycles a scalar against a zero-length column", "CSV whitespace: `trim_ws` and `strip.white` do not do what the name suggests", "testthat counts an uncaught error under `error`, not `failed`", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "A library call that dispatches on a global option is not a pure function", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`expect_message(expr, regexp)` checks only the FIRST condition, so a progress line hides the message under test", "testthat's failure snapshots land in `tests/` and ride in on `git add -A`", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight", and the first half of "`paste()` with a zero-length argument returns length ONE, not zero". The other 132 not read.
- code-check-shell.md, by heading: "Paths", "An Actions `run:` step with no `shell:` has no `pipefail`", and the first part of "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE". The other 78 not read (the diff adds no shell script).
- code-check-spatial.md: none of the 103 read; the diff reads no spatial data.

index, diff and changed files read from file (for data-raw/recovery_mutate.R, its first 80 lines and the rows the diff touches).

## Findings

- **[severity: bug]** R/pk_records_weir.R:40-41 (with the example at line 127, `from = "site"`) — the help says `pk_history_build()` cuts days "at the weir's midnight", and then shows the history with `from = "site"`, which does not. `from = "site"` counts from each row's own first `start`, to the second (`pk_history_build()`'s own help, "Where periods begin"). An hour with the feed down has no row, so a season whose first listed hours are down starts late and every "day" of it runs from that hour. In the published file this is 4 of 7 seasons: the first counted hour is 22:00 in 2016, 08:00 in 2017, 18:00 in 2019 and 03:00 in 2023. Built as the example does, northern pike's 2016 row differs from its midnight days on 17 of 35 days (2017: 8 of 46, 2019: 5 of 33); Chinook's 2017 row on 4 of 46. Small case: feed down 00:00 to 08:59 on 06-20, one detection on 06-22 at 02:00. `from = "site"` gives `0 1 0`, and the default gives `0 0 1`. The help's own example season starts at 22:00, so its "days" run 22:00 to 21:59. The test "a history by local day has an outage and an uncounted species unknown, never 0" cannot see it, because its seasons both start at 00:00. Also affected: lines 75 to 76, which promise "its days". With the default `from = "survey"` the days are midnight to midnight, one column for each date from the first season to the last.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** R/pk_records_weir.R:76-79 — "A day is 1 if the species was counted passing in any of its hours. If not, it is unknown if there was even one hour in which others were counted and the species was not, and 0 otherwise." A day with the feed down for all of its hours meets neither condition, so by this sentence it is 0. The code gives `NA` (run: middle day wholly down gives `0 NA 0`, and the branch's own test asserts it). The next sentence covers only "a day with some of them". A reader is told that an outage day reads as no fish, the one thing the reader is built to prevent. The published file has no wholly down day, so this is the help's rule being wrong, not its numbers.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** NEWS.md:6-7 — "2,520 rows with dates in the wrong month" states as fact what the help, the check's value ("is likely meant") and research/records.md all call likely, with the help adding that only whoever holds the data can say. The release note should carry the same "likely".
  - **Rule:** code-check.md "One fact derived twice"

## Checked, no finding

- The published file, read independently with base R: 89,280 rows, 24 labels, 15 codes, 116 of 5,784 hours with nothing counted, 17 species and seasons, Chinook's 9 hours, the seasons' first and last dates. All match the help, research/records.md and the checks.
- `data-raw/records_weir_compare.R` run on both inputs: "differences: none", as published and corrected.
- The data dictionary supports the two odd labels and all 15 codes. Neither file states a clock.
- All 46 `weir-*` mutation rows: each source found exactly once, and each turns `test-pk_records_weir.R` red. Run on copies, not through the script.
- Another offset changes no day of a history or an effort tally. The checks attribute is dropped as the help says. A file of one hour and one code, a code found only on the seven dates, trailing unnamed columns, another time zone and `scipen` set: same table.
- Private text: searched the added lines for home paths, host and tunnel details, addresses and credentials; none.
- Open by the plan, not counted as a finding: research/records.md and research/public.md already cite the log `data-raw/logs/records_weir_compare/20270102_i193_*`, which is not committed yet (Phase 4). The citations are false until it is.
