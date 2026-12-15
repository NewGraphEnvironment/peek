# Code check, round 2 (peek#121, `git diff 7c1ee06...HEAD`)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md, by heading, 8 read: "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`identical(-0, 0)` is TRUE in R, and the two still digest differently"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other". The other R headings, about 150, were not read: none names a tool or shape this diff uses beyond those.
- code-check-shell.md: no heading read (the diff has no shell); all headings not read.
- code-check-spatial.md: no heading read (longitude / 15 is arithmetic, no spatial library); all headings not read.
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows and evidence blocks skipped.

Probes:
- R's `zone1970.tab` (312 places), each zone's offset on 2026-01-15 and 2026-07-15 against its longitude / 15, round the clock: largest gaps America/Nome 3.03, America/Inuvik 2.91, America/Adak 2.78; one over 3, none over 4. research/records.md and the help state this correctly.
- In a detached scratch worktree at HEAD (since removed), the example bundle read with `utc_offset = -6`: `pk_events_group()` keeps `utc_offset`; `pk_effort_tally()` drops it (by visit and by week); `pk_history_build()` returns a matrix.
- `research/references.csv`'s two rows on `R/pk_history_times.R` (lines 65-67, 69-71) land on the `@references` entries.
- Round 1's fixes: the resume block in planning/active/progress.md now carries only the relative form, and no added line or commit message on the branch carries a home path or host. The records.md sentence was reworded, but see the first finding.

## Findings

- **[severity: fragile]** research/records.md:63-66 — round 1's reworded sentence says of `utc_offset` that "`pk_history_times()` reads it ...; the other steps keep it and do not read it, so `pk_history_build()` and `pk_effort_tally()` cut days at the table's own midnight either way". Run, only `pk_records_check()` and `pk_events_group()` keep the column. `pk_effort_tally()` returns its own fixed columns without it, by visit and by week, and `pk_history_build()` returns a matrix. So "keep it" is false for the two steps the same sentence then names. A reader who wants each unit's offset beside its effort would expect to find it in the tally and would not. Say that `pk_records_check()` and `pk_events_group()` keep it, and that `pk_history_build()` and `pk_effort_tally()` neither read nor return it. This is round 1's prescribed wording, adopted without being run.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** tests/testthat/test-pk_records_wi.R, in "the offset's checks say whether one was given and whether it fits the longitude", the comment above `far` — "14 hours ahead at 165 degrees west is 3 hours from the sun, not 21". The arithmetic is wrong. At -165 degrees the sun is at -11 hours. 14 - (-11) is 25 hours unwrapped and 1 hour round the clock. "3, not 21" is the arithmetic for 165 degrees *east*, where the unwrapped gap is also 3, so no wrap would be exercised there. The assertion is right and does exercise the wrap: without `%% 24` it would count 4, not 0. But a reader who trusts the comment and "corrects" the fixture to `"165"` would keep the test green and lose the wrap case.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
