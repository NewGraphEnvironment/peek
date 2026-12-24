# Review round 1: the backlog pass and its umbrella draft (#154)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (table rows skipped), and
  "Documentation Staleness", "Do not edit files a long test run is reading", "A link to a
  repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an
  interpolated value cannot see the claim around it"; the other 21 headings not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS", "`gh` CLI", "A list read page by page
  repeats an item", "A verification command can be shadowed", "A failed `git fetch` leaves the
  comparison you make next reading stale refs"; the other 72 not read (the diff holds no script).
- `code-check-r.md`: "Under `R CMD check`, tests run from a temp dir against the INSTALLED
  package", "Tests that silently do not run", "as.POSIXct on a Date pins UTC midnight", "testthat's
  failure snapshots land in `tests/`"; the other 133 not read.
- `code-check-spatial.md`: none of its 103 read past the index; no heading names anything in this diff.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:541-545, batch 21 (the sentences on worker count and on
  measuring the gain) and the `**Verified:**` paragraph ("#151's premise holds"). The batch tells
  the plan to set workers "from the cores the runner has" and says nothing of the cores the tests
  already use. In the check logs of five passing runs the line for `testthat.R` reads
  `[100m/36m]`, `[102m/37m]`, `[129m/47m]`, `[173m/63m]` and `[175m/64m]`: processor time over
  elapsed, about 2.7 to 2.8 cores busy with no parallel running turned on. Nothing under `R/` or
  `tests/` starts a worker or a thread, and the runner installs the threaded OpenBLAS
  (`libopenblas0-pthread`), which is the likely cause (inferred, not tested). #151's 8-minute
  figure is from 8 workers and does not carry over to the check's runner. One worker a core
  would put each worker's threads on cores already busy, so the split could gain
  little or lose. It matters because this is the move's main trap and it is absent from its list of
  three. Suggested: name it as a fourth thing, for the plan to measure with the threads held to one
  (`OPENBLAS_NUM_THREADS=1`) before and after the split.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** planning/backlog.md:454, batch 17 (open, edited by this diff): "`research/records.md`
  is near the research check's 3,000 words after #128". It is over: 3,270 words on `main` (recounted
  without tables and code blocks), which is what the new paragraph and batch 20 say. The diff
  updated the sentence before last in the same paragraph and left this one, so one file gives the
  planner of move 13 two answers. #130's body carries the same sentence. Move 13's own plan already
  works from 3,270, so the harm is small.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** planning/backlog.md:174, the `**Verified:**` paragraph: "move 13 edits the
  mutation table too ... so whichever merges second brings `main` in". Moves 14 and 16 edit
  `data-raw/recovery_mutate.R` as well, by their own Touches lines (batches 18 and 20), and
  `task_plan.md`'s lanes name 17 against each of 13, 14 and 16. The next sentence says moves 16 and 17
  can both start, so the pair most likely to run side by side is the one left out; batches 20 and 21
  do not name each other either.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** planning/backlog.md:544, batch 21: "runs of the suite have taken 38 to 67
  minutes". That range is the whole check step (install, examples, tests, vignettes). In the runs at
  its two ends the suite took 36 and 64 minutes. The sentence is about the before-and-after
  measurement, so a plan that times the suite against it compares two different things. The
  paragraph and the Order row say "the check step", which is right.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** planning/backlog.md:519, batch 20's gate: #126's "test wants every count to
  equal the table's rows". #126's body asks that "the counts equal the dropped table's rows per
  reason". Leaving out the pictures of a deployment the bundle lacks, which is not one of its reasons,
  does not break that test, so the "though" gives the owner's gate question a conflict the issue does
  not have. The question itself stands.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/active/progress.md:33: a repository name that `CLAUDE.md` (its
  section on the repository being written as public) says is given by role. It is the only tracked
  file outside `CLAUDE.md` and one script's marker string that holds it, and the archive will carry it.
  - **Rule:** none

## Checked and held

- Check-step times, from the Actions API: the last thirteen passing runs span 37.9 to 66.6 minutes,
  2026-12-19 to 2026-12-24; the eleven in the plan notes match too.
- `3fe2ba2` to `3835abb` changed only `planning/`; to `2febeef`, under the four folders named, only
  pull request #128's files. No issue was filed after #154; 34 were open at the report, 33 now
  (#121 closed).
- #128 merged 2026-12-24, 0.6.0. #136 is open, has `main` at `2febeef` merged in, merges cleanly
  (`git merge-tree`), and both checks passed. No current line of the backlog still calls #128 or #121
  open; the mentions left are in older dated paragraphs and closed batch 19.
- Move 13 was claimed at 04:29 UTC; its plan edits `R/records-wi.R` and the reader's tests and names
  none of #126, #151, #153.
- Batch 20: `wi_fix_fields`, one change per field per deployment, `rec_orphan` counting blank images,
  the move to UTC last, the three files in `records_readers`, and the sentence in
  `research/records.md` on a camera whose clock was wrong.
- Batch 21: `recovery-overlap$` (2 rows) and `recovery-multiscale$` (1 row) would miss a new file, and
  the occupancy patterns have no end anchor; the alignment check names the occupancy file three times and
  the multi-scale file once, cited in the two alignment files; nothing turns parallel running on;
  testthat 3.3.2 defaults to two workers; the shared workflow has no input for it, and tests run with
  `--vanilla`, so the runner's profile sets none. The Touches lines miss no file I could find.
- Word counts of the six flagged files, and unmarked 1.5.2 on CRAN.
- The umbrella draft agrees with batch 20 and with both issues' bodies. The Moves rows have the
  columns the older rows have.
- Private text: searched the changed files and the draft for home paths, addresses, host names and
  private repository names; the one finding is above.

Not checked: that the first-user repo has an open issue waiting on #153's release, and the scripts
that parse the file, which were not run.
