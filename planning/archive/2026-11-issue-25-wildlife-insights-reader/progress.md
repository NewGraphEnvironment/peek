# Progress — Read Wildlife Insights bundles into detection records, with their checks (#25)

## Session 2026-11-25

- Plan-mode exploration — phases approved by user. Three gate questions asked with
  measurements from the bundles (midnight ends, the same-second merge, the history questions to
  a follow-up), all answered with the recommended option.
- Created branch `25-read-wildlife-insights-bundles-into-dete` off origin/main at `d13a138`;
  #26 (the first reader) merged during the gate, so decision 7 was renamed to
  `pk_records_wi()` returning the table, before the baseline. Claimed #25 (in-flight).
- Scaffolded PWF baseline from issue #25 with approved phases
- Next: start Phase 1

## Phases 1 to 4, 2026-11-25
- Tests, the example bundle (data-raw/wi_example.R), the reader in three files, all in
  `records_readers`. The tests were written before the code but first run after it, so "run red"
  is shown by Phase 6's mutation rows, not by a red first run.
- The plan review (review-plan.md) found two real defects, folded in before the commit: images keyed by file
  where the id is empty, and an unknown label reported rather than refused. The rest were
  already handled or moved to Phase 5.
- First test run: one error, a scalar beside a zero-length column (the empty-bundle case), the
  trap #26 named; fixed. 582 tests pass in the filtered run.
- Commits: 7da4d00

## Phase 5, 2026-11-25
- All four held bundles read and pass `pk_records_check()`: SIMDeer BC's 2.6 million images in
  43 s on the M4 Max.
- `data-raw/records_wi_compare.R` against the report's tables, Volcán Barva and SIMDeer BC: no
  difference without a cause (logs `data-raw/logs/records_wi_compare/20261125_i25_*`).
  Effort is 0.16 to 1.57 days under the report's whole dates where times are real, and
  exactly one second under for all 618 SIMDeer deployments.
- `research/records.md`'s Wildlife Insights section confirmed, with the five rules and their
  counts; the readers' bar row in `research/public.md` updated for #26 and #25.
- Commits: 1a502e5 (script); this commit (logs, research)
- Next: Phase 6

## Phase 6, 2026-11-25
- Mutation rows by id: the first run noticed 29 of 30; `wi-initial-kept` slipped past, since the
  test's second row of the same image kept the plain epithet. The test was fixed, and three rows
  were added for tests no row reached (a literal "NA", short decimals, a missing directory). The
  stop tests are held to the reader's own words, so a guard removed cannot pass on
  `pk_records_check()`'s message. Second run: 33 of 33 noticed, every reader test red under at
  least one (`data-raw/logs/recovery_run/20261125_i25_recovery_mutate_wi.txt`). The
  `records-readers-missing` row is updated to the new readers line.
- The article `vignettes/wildlife-insights.Rmd`. Its guards caught two things the example got
  wrong: 7 sites, not 8, since P01 holds two deployments; and no real-time deployment, because
  `as.POSIXct()` chose one format for the whole vector in `data-raw/wi_example.R` and dropped
  P04's times. The example was regenerated with each date parsed alone.
- Get started's "reads one source so far" became two. NEWS bullet; CLAUDE.md names the reader.
- The comparison script's variables renamed from "course" to "report", and both logs rerun:
  no difference without a cause.
- Follow-up #79 filed (history units and short visits) and attached to #9.

## Validation, 2026-11-25
- Whole suite: 482 tests, 0 failed, 1 skipped (goccu() at 23 samples, expected), 17.5 minutes
  on the M4 Max (15:00:56 to 15:18:34 UTC). The reader's file runs in seconds, so CI's 90-minute limit
  is not moved.
- lintr per file against origin/main: the branch added only line-length lints, all wrapped.
  `records-readers-missing` and `wi-initial-kept` rerun after the wrap: 2 of 2 noticed.
- Alignment check: PASS (`data-raw/logs/bayesian_alignment/20261125_i25_*`).
- `/code-check branch` round 1 spawned 15:20:50 UTC.

## Code-check, 2026-11-25 (five rounds, ended on an enumeration)
- Round 1 (15:20 UTC): 2 bugs and 3 fragile spots, all fixed (names of spaces, an empty
  fuzzed flag, fill = TRUE, orphan count, places with no coordinates).
- Round 2 (15:30): 5. One was inside round 1's fix: fill = FALSE missed a file cut inside a
  quoted field and a stray quote, both seen only as read.csv warnings. Plus the encoding of
  a fixes data frame, the comparison reading the report side through the reader's helpers, no
  deployments, and a truncated is_blank.
- Round 3 (15:43): named the mechanism (a guard tests one representation of missing or
  malformed, not the property). Enumerated 41 places; 7 unhandled. `wi_csv_read()` now tests
  the property on the bytes: records split where the quotes balance, an RFC 4180 grammar per
  record, the final newline supplied, every warning stopping, rows read equal to records.
- Round 4 (15:59): 60 places; 6 unhandled, none seen in a bundle (UTF-8, the field count,
  repeated names, hour 24, whole counts, any white space).
- Round 5 (16:19): 75 places; 3 unhandled, one class (round 4's white-space fix reached one
  of five tests), plus carriage-return line ends reaching a guard called unreachable.
- Ended on the enumeration in review-enumeration.md. The mutation rows: 53 of 53 noticed
  (`data-raw/logs/recovery_run/20261125_i25_recovery_mutate_wi.txt`).
- Cost: six reviewer agents with the plan review, past the bound of five; rounds 2 to 5 each
  found real defects in the CSV read.
- The real bundles still read with the same counts; SIMDeer BC's read went from 43 s to 65 s
  with the byte checks. The comparison logs were rerun at de188e6: no difference without a cause.

Review copy: https://claude.ai/artifact/BAHUCAehrssX1Y3XHqdWK1 (vignettes/wildlife-insights.Rmd, login third)
