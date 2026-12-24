# Review round 4 (peek#121), `git diff 7c1ee06...HEAD` at 8606de1

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: read "Tests that silently do not run", "testthat counts an uncaught error under
  `error`, not `failed`", "`expect_gt()` and friends take no `info` argument", "Under `R CMD
  check`, tests run from a temp dir against the INSTALLED package", "`ifelse()` with an all-NA
  test returns a logical vector, whatever `yes` and `no` are", "`tolerance` in testthat is
  RELATIVE, so it pins a published figure far more loosely than it looks", "`expect_false(identical(x,
  y))` cannot fail when the two are different types", "Inserting a helper between a roxygen block
  and its function rebinds `@export`", "as.POSIXct on a Date pins UTC midnight; on a character it
  uses the machine zone", "as.POSIXct on character infers ONE format for the whole vector",
  "Numeric routines that err at their edge, and `round()`" (11 read; the rest not read).
- code-check-spatial.md: read "An offset regex must be anchored to a time, or a date looks like a
  zone" and "A reader that accepts a UTC offset may not be applying it" (2 read; the rest not read).
- code-check-shell.md: no heading read (the diff has no shell, sed, git or gh code).
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, tables and evidence blocks skipped.
  No heading outside it read.

What was run, in a detached worktree of HEAD (removed after): the example bundle read with and
without `utc_offset = -6` (histories, effort, events, checks, `pk_records_check()` on the moved
table); R's `zone1970.tab` gaps on 2026-01-15 and 2026-07-15; both changed test files
(`NOT_CRAN=true`, 24 and 65 blocks, 0 failed, 0 error, 0 skipped); both changed help pages'
examples; `roxygen2::roxygenise()` (man/ current, no change).

Re-derived and holding: 14 weeks against 13, cells `NA` 7 against 1, cells with a detection 48
against 49 (research/records.md); 312 places, America/Nome 3.03, Inuvik 2.91, Adak 2.78; the first
deer at 00:41:53 on the camera and 06:41:53 UTC; sites at 84.00 to 84.03 degrees west; the help's
"about 2 to 10 hours" (sign turned round is min(2|o|, 24 - 2|o|) > 4 for 2 < |o| < 10); every test
comment's arithmetic in both test files (10:00 for 16:00 UTC; d2 at 15:00 is 09:15 UTC at +5.75;
d1 start 08:00 is 14:00 UTC at -6; 05:59:59 on the next UTC day; 11.6 hours; 165 W and +14 is 1
hour; d2 at +1 and d4 at 0 both far from 5.6 behind; 24 minutes east of 90 W); the vignette's
"changes no count in the tables above" (the checks other than the two new rows, and the
visit/taxon/detected/count columns, are `identical()` with and without the offset); the
references.csv line numbers 65-67 and 69-71.

## Mechanism

(a) A sentence true of one mode stated as general: none left that is false. Checked every
sentence the diff wrote in the help of both functions, NEWS, the article, research/records.md and
the code and test comments. Each sentence about the moved times is conditioned ("where an offset
is given", "with an offset", "left out"); "pk_history_times() stops" is false only for a read
with no timed detection, where there is nothing to stop on, which I do not count. The help's
"the steps that cut time into days ... cut it at UTC midnight" holds for `pk_effort_tally(by =
"day"/"week")` (read its code) and `pk_history_build()` (14 vs 13 weeks).

(b) A number's label copied rather than re-derived: one instance left, below (a clock reading
rounded where the same sentence and the article truncate). Every other number is re-derived above.

## Findings

- **[severity: fragile]** research/records.md:290 — "the first deer picture, at 00:41 on the
  camera, came back at 19:06 by the mean sun, where with the offset it is 01:06". The two results
  are 19:05:52 and 01:05:52 (re-derived: `pk_history_times(time = "mean_solar")` on the example
  bundle, with the offset column dropped and with `utc_offset = -6`). The same sentence reads
  00:41:53 as "00:41", as a clock reads, so by its own reading the results are 19:05 and 01:05;
  and the article prints and holds the same quantity as "01:05"
  (vignettes/wildlife-insights.Rmd:160, `stopifnot(... == "01:05")`). A public reader comparing
  the two documents sees two answers for one picture. The 19:06 comes from the issue's
  "19.1 hours", rounded, and 01:06 follows it: a number carried from the issue, not re-derived at
  the document's precision. Write 19:05 and 01:05 (or seconds), as the article does.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** tests/testthat/test-pk_records_wi.R:955 — the test is named "the example
  bundle with its cameras' offset gives the deer back near 00:41 by the sun", but it never takes a
  time of day: it asserts the UTC instant `2021-03-03 06:41:53` and the longitude check's verdict.
  The claim in its name is tested elsewhere (test-pk_history_times.R, "the example bundle stops
  without its offset, and with it gives the deer back by the sun"), so nothing is untested, but a
  reader of this file's results reads a property it does not hold. Name it for what it asserts
  (the first deer at 06:41:53 UTC, the offset fitting the longitude).
  - **Rule:** none

index, diff and changed files read from file
