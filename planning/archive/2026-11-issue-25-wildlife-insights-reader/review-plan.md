# Plan review for #25 (Plan agent, spawned 2026-11-25 14:35 UTC, returned the same hour)

Blockers raised: 2
Owner forks: 0

Each finding with its verdict, probed against the code written in Phase 1 and 2.

1. **Blocker: Wildlife Corridor has 10,757 rows that name nothing** (no class, genus, species,
   label or taxon id). Accepted. The reader already drops a non-blank image that names no taxon
   and no label, and counts it (`rec_no_name`). Phase 5 confirms the count on the real bundle.
2. **Blocker: `image_id` is empty on many rows**, so a same-second merge keyed on it would add
   up separate pictures. Accepted and fixed: an image is keyed by `image_id`, else by `filename`,
   else by its own row. A test covers rows with no `image_id`. A missing count in the sum and
   the max: the known rows, `NA` where none is known (help page, tests).
3. **Gap: a midnight end widened to the next midnight would move its date.** Already handled:
   the end is widened to 23:59:59 on the same date, so the date-based checks still see a swap
   as a handover.
4. **Gap: no-taxon rows must come after the drops.** Already so; the fixes test makes a
   deployment lose all its detections and keep a no-taxon row. An explicit test is added.
5. **Gap: stops not listed.** Already in the code and tests: an unknown deployment in a fix, a
   drop with a from or to, an end before its start, and a site that collides. Added to the
   help page's list.
6. **Gap: the label-type stop is against decision 5.** Accepted. An unknown label with no class
   becomes a row under its own name, like Vehicle, so the table is not wrong. It is now a
   `found` row (`read_labels_new`), and the help page and the plan's stop list change with it.
7. **Gap: Phase 5's inputs and known causes.** Accepted for Phase 5:
   - the course tables under `data/<dataset>/course/`, with the fixes applied;
   - site-year and season units, matched through `wi_deployment_id`;
   - effort in whole dates;
   - blanks and out-of-window images kept;
   - the `dataset` column in the fixes file (the caller subsets);
   - the sha256 of each input.
8. **Scope: the site-year unit.** Accepted in part. `event_name` goes in the `deployments`
   attribute so a caller can build site-years, and the follow-up issue names both the
   site-year and the season units.
9. **Assumption: attributes do not survive `pk_records_check()`.** Already so: the reader
   attaches them after its last check, and the help page says taking columns or checking drops
   them.
10. **Ordering: `records_readers` updated late.** Already done in Phase 2.
11. **Ordering: Phase 3 needs Phase 4's drop counts.** Accepted. The checks take the mapping's
    counts as an argument, and the two are built together.
12. **Ordering: Phase 4 runs the real bundles, but decision 9 reads them only in Phase 5.**
    Accepted. The box "passes on both real bundles" moves to Phase 5.
13. **Acceptance: the test count.** Accepted. The first-user repo's two test files hold about 71 checks.
    The ported ones are those that do not need course data or sf. Course-only tests are not
    ported: the is_blank row-for-row test on course data, the country and protected-area
    checks, and the course tables. A timestamp exactly on a deployment's start and end is
    added.
14. **Public text: the first-user repo's check strings name the course.** Already avoided: no check string
    or comment under `R/` or `tests/` names the course or its datasets. A grep is in the
    validation.
15. **Smaller items.** The label constants are ASCII. The NEWS bullet and roxygen name no
    dataset. `research/public.md`'s reader row is updated in Phase 5.

## Files the plan names
R/pk_records_wi.R
R/records-wi.R
R/records-wi-checks.R
R/records-columns.R
tests/testthat/helper-wi.R
tests/testthat/test-pk_records_wi.R
data-raw/wi_example.R
data-raw/records_wi_compare.R
data-raw/recovery_mutate.R
research/records.md
research/public.md
vignettes/wildlife-insights.Rmd
NEWS.md
CLAUDE.md
