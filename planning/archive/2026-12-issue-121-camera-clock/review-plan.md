# Plan review, peek#121 (Plan agent, 2026-12-15)

Spawned 17:41 UTC, read against the issue and the code at `7c1ee06` and the branch tip.

**Blocker:** none.

**Gaps:**
1. `test-pk_records_check.R:191-207` holds records.md's column table to `records_columns$name`:
   `utc_offset` goes in prose or the WI mapping table, not the column table. *Folded: Phase 3.*
2. `wi_checks()` must read the camera's clock: move only the table and the attribute's copy.
   *Already so (c282f48).*
3. `time_offset_longitude`'s cases (no offset, no longitude, partly named, named length 1).
   *Settled by the tests; written into the mechanism.*
4. `read_wi()` could not pass an offset. *Fixed in c282f48; added to the changed files.*
5. The article's new `stopifnot()`s are shown red by hand. *Folded: Phase 3.*
6. A mutation log under `data-raw/logs/recovery_run/`, rows for the no-longitude and no-offset
   cases, and a hand check that every new test turns red under some row. *Folded: Phase 4.*
7. Empty input: a bundle with no images read with an offset; `pk_history_times()` on a table with
   `utc_offset` and no detection. *Folded: Phase 3 commit.*
8. `research/references.csv` rows name `@references` lines 58-60 and 62-64. *Updated to 65-67
   and 69-71.*
9. `pk_effort_tally()`'s help, `peek.Rmd` and `records_columns$meaning` say the times are UTC.
   *Decided: left as they are. The table is defined in UTC; a reader that cannot place its
   times marks them, and records.md says so beside the columns.*
10. `time_utc_offset` is a new `found` row on every read without an offset: name it in the help's
    and the article's lists of `found` rows. *Folded.*

**Ordering:**
1. Phase 4 ran the rows before `/code-check` and the merge, against CLAUDE.md. *Reordered.*
2. #79 is PR #124, open, touching the same files and adding `pk_history_units()` (UTC days of the
   year). *Whichever merges second merges `main`, adds `pk_history_units()` to the days
   sentences, and re-runs both branches' rows by id.*
3. File the days issue before Phase 3, so the docs can cite it. *Folded.*

**Assumption:**
1. Column survives, attribute dropped: true. 2. No digest reads `records-columns.R`: true.
3. "Catches a wrong sign beyond about 2 hours": wrong near the date line; the sign turned round is
   min(2|o|, 24 - 2|o|) from the sun, so it is caught only from about 2 to 10 hours. *Help and
   comment corrected.*
4. An offset of 0 is `found` wherever |longitude| / 15 > 4: intended, and said in the help.
5. The example's detection times are drawn uniformly: the 47%/54% are not activity. *Not used in
   the article.*
6. Quoted wording found where the plan says: true.

**Scope:** the issue's hand workaround is now refused (NEWS says what to do); NEWS names the new
column and `found` check (an `rbind` with another reader's table now fails). *Folded.*

**Acceptance:** events compared with `utc_offset` removed (done in Phase 1); the 01:06 test is
computed from the site's longitude, exact; each new test's red is checked under a row.
