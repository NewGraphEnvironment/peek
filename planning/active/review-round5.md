# Review round 5 (#121)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md, by heading (7 read): "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "`lintr` also resolves against the installed package, not the source tree"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "Tests that silently do not run". The other 129 not read.
- code-check-shell.md: no heading read (the diff has no shell); all not read.
- code-check-spatial.md: no heading read (the longitude check is arithmetic, not a spatial tool); all not read.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped; no other heading read.

## What was re-derived (a scratch worktree at HEAD, removed after)

- The example bundle: longitudes -84.0331 to -84.0000; the first deer at 00:41:53 on the camera,
  06:41:53 UTC; by the mean sun 19:05:52 read as UTC, 01:05:52 with the offset (records.md's
  19:05 and 01:05, the article's 01:05).
- Weekly deer history: 13 columns without the offset, 14 with; cells not surveyed 1 and 7; cells
  with a detection 49 and 48. The extra week: the span goes from 91 to 92 days because every end
  at the last second of a date moves six hours into the next UTC day (the starts stay on their
  dates).
- `zone1970.tab` (R's copy): 312 places; largest gap to longitude / 15 over 15 January and 15 July
  2026 is America/Nome 3.03, then America/Inuvik 2.91, America/Adak 2.78.
- `pk_events_group()` keeps `utc_offset`, so reader -> events -> `pk_history_times()` stops (529
  timed detections on the example).
- `references.csv`'s line numbers (65 to 67, 69 to 71) match `R/pk_history_times.R`.
- issue #125 exists and is the UTC-days follow-up.
- Lines over 120 characters in the changed `R/` and test files: none. lintr on the seven changed
  files: two `object_usage_linter` hits, both the installed-package artefact (`wi_offset_read` and
  the `utc_offset` argument are not in the installed copy).
- `test-pk_records_wi.R` 282 passed, `test-pk_history_times.R` 95, `test-references.R` 295; no
  failure, error or skip.
- Every test comment's arithmetic in the new tests (5.6 hours at 84 W, 11.6, 3.99/4.01 at -1.61 and
  -1.59, 14 at 165 W one hour round the clock, 09:15 for d2 at +5.75, 6.6 and 5.6 for d2 and d4).

## Findings

- **[severity: fragile]** R/records-wi-checks.R:172 — the comment above the new
  `time_offset_longitude` check still says a sign turned round is "seen from about 2 to 10 hours
  only". This is the overstatement the second enumeration found and softened in the help ("may
  miss one nearer UTC or nearer the date line") and in research/records.md ("may be missed"), but
  the third copy, in the code, kept "only". Over `zone1970.tab`'s 312 places on 15 January and 15
  July 2026 (624 rows), the check flags a sign turned round outside 2 to 10 hours at three places:
  America/Nuuk in July (offset -1: +1 is 4.45 hours from its longitude's -3.45), and
  Australia/Adelaide and Australia/Broken_Hill in January (offset +10.5). Inside 2 to 10 it misses
  two places that are not at an edge: America/Nome in January and America/Adak in July (offset -9:
  +9 is 3.97 and 3.22 hours from the sun round the clock), besides the 43 rows at exactly 2 or 10.
  The reach depends on how far the right offset sits from its place's sun, not on |o| alone, so
  "only" is false of the code. A rewording should not make a new claim either: "2 to 10" misses
  Nome and Adak at -9, which the help's and records.md's "nearer the date line" covers only if it
  means a place near the date line.
  - **Rule:** code-check.md "A guard that fails toward pass" (Where the guard sits: a comment stating a property is an unexecuted claim; execute it over the population it quantifies over)

No other finding. Commits 8606de1 and 3f12d1e were read first: the rejoined help line wraps under
120 characters and the man page matches; 19:05 and 01:05 match a fresh run; "cells with a
detection 48 where 49" matches; the test's new name ("06:41 UTC, near its sun") is what it
asserts; NEWS's "Read with the offset, histories and effort count UTC days" holds.

index, diff and changed files read from file
