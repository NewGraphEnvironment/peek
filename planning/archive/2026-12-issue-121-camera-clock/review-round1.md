# Code check, round 1 (peek#121, `git diff 7c1ee06...HEAD`)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md, by heading, 7 read: "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`paste()` with a zero-length argument returns length ONE, not zero"; and the index line of "An assertion that matches an interpolated value cannot see the claim around it" (code-check.md). The other R headings were not read, about 150; none names a tool or shape this diff uses beyond those.
- code-check-shell.md: no heading read (the diff has no shell); all headings not read.
- code-check-spatial.md: no heading read (longitude / 15 is arithmetic, no spatial library); all headings not read.
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows skipped.

Probes, run in a detached scratch worktree at HEAD (since removed):
- The four touched test files pass (`test-pk_records_wi.R` 65, `test-pk_history_times.R` 24, `test-pk_records_check.R` 9, `test-references.R` 7; 0 failed, 0 errors).
- Every row of `data-raw/recovery_mutate.R` (761) still finds its source text exactly once, so no existing row was broken by the diff's edits to the four changed R files.
- The example bundle gives the numbers `research/records.md` and the article state: weekly deer history 13 / 14 weeks, cells not surveyed 1 / 7, cells with a detection 49 / 48; `time_utc_offset` is `found` (n 0) without an offset and `info` (8 of 8) with -6; `time_offset_longitude` passes at -6; `pk_events_group()` keeps `utc_offset`.

## Findings

- **[severity: security]** planning/active/progress.md:13 and :17 — the resume block carries a home-relative checkout path (kind: a local home path, twice). The repository is public and `planning/` is committed, so this publishes the machine's directory layout; CLAUDE.md says the tree carries no home path. Every earlier archived resume block (e.g. issue 93's) writes the relative `../peek` form instead, and `/planning-archive` will move this file into `planning/archive/` as it stands. Reword to the relative form before the archive.
  - **Rule:** none

- **[severity: fragile]** research/records.md:61 — "One such column has a meaning every step after the read honours: `utc_offset`" is false of the code. Only `pk_history_times()` reads the column. `pk_records_check()` and `pk_events_group()` just carry it, and `pk_history_build()` and `pk_effort_tally()` never read it: they cut days at the table's own midnight whether the offset is given or `NA`, which the same file's later section and #125 say. A reader of this sentence would expect the day-cutting steps to act on the offset. Say that `pk_history_times()` reads it and the other steps keep it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
