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
  43 s on m4.
- `data-raw/records_wi_compare.R` against the report's tables, Volcán Barva and SIMDeer BC: no
  difference without a cause (logs `data-raw/logs/records_wi_compare/20261125_i25_*`).
  Effort is 0.16 to 1.57 days under the report's whole dates where times are real, and
  exactly one second under for all 618 SIMDeer deployments.
- `research/records.md`'s Wildlife Insights section confirmed, with the five rules and their
  counts; the readers' bar row in `research/public.md` updated for #26 and #25.
- Commits: 1a502e5 (script); this commit (logs, research)
- Next: Phase 6
