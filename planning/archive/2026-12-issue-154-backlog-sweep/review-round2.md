# Review round 2: the backlog pass and its umbrella draft (#154)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (table rows skipped), and
  "Do not edit files a long test run is reading", "Documentation Staleness" and "A link to a
  repo-hosted artifact must be *tracked*, not merely present"; the other headings not read.
- `code-check-r.md`: "Tests that silently do not run", "Under `R CMD check`, tests run from a temp
  dir against the INSTALLED package", "testthat's failure snapshots land in `tests/` and ride in on
  `git add -A`"; the others not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's",
  "A failed `git fetch` leaves the comparison you make next reading stale refs", "A verification
  command can be shadowed by a shell function or alias"; the others not read (the diff holds no script).
- `code-check-spatial.md`: none read past the index; no heading names anything in this diff.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/active/task_plan.md:81-86 — the comment still to be posted on #151
  (Phase 1, step 7, not yet ticked) is behind batch 21 since round 1's fix. Its lead-in says the
  issue's body has "none of the batch's three warnings", and the comment lists three: the name
  patterns, the cited lines, and workers started inside workers. Batch 21 now plans for four, and the
  fourth, that the suite already keeps nearly three cores busy with no parallel running, is the one
  that can decide whether the move gains anything. #151 is move 17's umbrella and its body
  gives only the "8 workers, about 8 minutes" figure, which says nothing of that. The harm is small,
  since the comment sends the reader to batch 21 first. Add the fourth when the comment is posted,
  and name the change in `progress.md` beside the others. This follows from an earlier round's fix.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

Nothing wrong was found in `planning/backlog.md` or the umbrella draft.

## Checked and held

- **Batch 21's fourth item (changed in round 1).** Five check logs read again: the line for
  `testthat.R` is 100m/36m, 106m/39m, 129m/47m, 173m/63m and 175m/64m, so 2.7 to 2.8 cores. The
  threaded OpenBLAS is in the runner's install log, and the text calls it likely and untested.
- **The check step (changed in round 1).** From the Actions API, the last thirteen passing runs took
  37.9 to 66.6 minutes, 2026-12-19 to 2026-12-24.
- **testthat 3.3.2, read from the installed package.** Workers come from the option `Ncpus`, then
  `TESTTHAT_CPUS`, else 2, read in the process that runs `tests/testthat.R`. `test_check()` takes
  the parallel setting from the installed `DESCRIPTION`. The reporters used by the check and by the
  mutation script both support parallel running, so the script's runs would start workers as the
  batch says, wherever a row's pattern matches more than one file. The shared workflow has no input
  for a worker count.
- **What a split touches.** `recovery-overlap$` (2 rows) and `recovery-multiscale$` (1 row) would miss
  the new files, and the occupancy patterns would not. The alignment check names the occupancy test file
  three times and the multi-scale one once, and the two alignment files cite those lines.
  `research/recovery.md` and `CLAUDE.md`, which also name the test files, are in Touches.
- **Batch 20 against the reader.** `wi_fix_fields` has no field for a picture's time; one change a field
  a deployment; the order of the drops; `rec_orphan` counts blank images; the move to UTC is
  last; the three files are in `records_readers`; `research/records.md` says "Not corrected: a camera
  whose own clock was wrong". The gate and the suggestions agree with the bodies of #126 and #153.
  Cutting the clause about #126's test leaves the gate question whole.
- **The Verified paragraph.** Moves 13, 14 and 16 each list `data-raw/recovery_mutate.R` in Touches.
  #128 merged and #121 closed on 2026-12-24. The changes since `3fe2ba2` under the four folders
  are #128's. No issue was filed after #154. #136 is open, holds `main`, merges cleanly and its checks
  passed. Move 13's plan edits `R/records-wi.R`, runs the reader's tests against that change, and names
  none of #126, #151 and #153.
- **Word counts**, recounted without tables and code blocks: 3,270, 7,435, 24,071, 4,838, 3,221, 3,080.
- **Consistency.** Batch sections 20 and 21, Moves rows 16 and 17, Order rows 20 and 21, the Singles
  list (no #121, no #126), the "Closed since" line and the umbrella draft agree with each other.
- **What the parser reads.** Every Moves and Order row is as wide as its header. Sections 20 and 21 open
  with their checkbox line. Every Touches path exists, and the three marked new do not.
- **Private text.** Searched the changed files and the draft for home paths, host names and private
  repository names: none found.

Not checked: that the first-user repo has an open issue waiting on #153's release, that unmarked 1.5.2
is still CRAN's latest, and the scripts that parse the file, which were not run.
