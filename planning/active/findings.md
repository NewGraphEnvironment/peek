# Findings — Backlog sweep 2026-12-24 (#154)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What was measured

Against `origin/main` `3835abb`, on 2026-12-24 (UTC).

- **Unplaced issues:** #151 and #153, neither with a comment. #154 is this pass.
- **Changed since the last pass's `3fe2ba2`:** only files under `planning/`. Of the placed issues, #9
  alone was edited since (its table gained the two new issues); #126 was last edited before that pass
  was written.
- **#153's premise:** `wi_fix_fields` (`R/records-wi.R:95`) holds the two dates, the place name, the
  coordinates, the feature type, `drop` and `accept`; none is a picture's time. `wi_fixes_read()`
  refuses two changes to one field of one deployment, so two shifts in one deployment need a rule. The
  first-user repo has an open issue that waits on the release that carries it.
- **#126 beside #153:** the reader drops, in order, the pictures of a deployment the bundle lacks, those
  with no timestamp, no name, and those outside the dates, on the camera's clock. A shift made with the
  other fixes comes before all of them, so a picture put back is no longer dropped. Neither open pull
  request's diff names either issue.
- **#151's premise:** the check step took 41, 49, 41, 41, 62, 65, 49, 65, 39, 49 and 43 minutes on the
  last eleven runs that passed, newest first (2026-12-19 to 2026-12-24). `DESCRIPTION` has no `Config/testthat/parallel`. testthat 3.3.2 takes its workers
  from the option `Ncpus`, then `TESTTHAT_CPUS`, else 2; the shared check workflow has no input for
  either. The issue's times by file were not measured again here.
- **What a split of the test files touches:** 1 mutation row filters on `recovery-multiscale$` and 2 on
  `recovery-overlap$`, which a new file's name would not match; `data-raw/bayesian_alignment_check.R` names
  the occupancy file three times and the multi-scale file once, and the two alignment files cite them by line.
- **Costs:** the reader's three files are in `records_readers` (`R/records-columns.R`), outside every
  model's digest, and move 17 changes nothing under `R/`, so neither move owes a logged run.
- **Pull requests:** #128 (all checks passed) and #136 both merge into `main` with no conflict
  (`git merge-tree`); with each other they conflict in `research/lessons.md`. #136's pkgdown run,
  started 02:28 UTC, was still in its dependency install at 03:30 UTC; its R CMD check passed.
- **Other repos' open work on the reader:** a search of the organisation's open issues and pull
  requests for the reader's name found none in another repo that changes it.
- **Research check:** the same five files at the same word counts as the last pass. On #128's branch
  `research/records.md` reads 3,270 words, over the line for the first time.
- unmarked 1.5.2 is still CRAN's latest.

## Frozen set

#4
#5
#9
#15
#27
#28
#29
#38
#47
#51
#56
#59
#65
#80
#81
#83
#97
#99
#104
#107
#121
#122
#123
#125
#126
#130
#131
#132
#137
#139
#145
#151
#153
#154

## The pass's text, as drafted

`#<umbrella 16>` is the number step 7 files. Nothing else in `planning/backlog.md` changes, unless a
pull request merges or an issue closes before the build (`task_plan.md`, Phase 1).

### The `**Verified:**` paragraph, before "How to use this file"

````markdown
**Verified:** 2026-12-24 against 34 open issues, moves 13 and 14 open · **Produced by:** a read
of the two open issue bodies this file placed nowhere, #151 and #153 (neither had a comment), and
of every placed issue changed since the last pass · probed against `origin/main` `3835abb`:
nothing under `R/`, `tests/`, `vignettes/` or `data-raw/` changed since the last pass's `3fe2ba2`,
so the placed issues' premises stand · #153's premise holds: `wi_fix_fields` (`R/records-wi.R`) has
no field for a picture's time, and the first-user repo has an open issue that waits on the release
that carries it · #153 and #126 edit the same reader, help page, checks, article and tests, and
#126's table of what was dropped shows which deployments need #153's shift, so #126
leaves the singles and the two are batch 20, in move 16 · #151's premise holds: the check step took
39 to 65 minutes on the last eleven runs that passed (2026-12-19 to 2026-12-24), no file under `tests/` or in `DESCRIPTION` turns on
testthat's parallel running, and testthat 3.3.2 runs two workers unless it is told otherwise; it is
batch 21, a move of its own with #151 as its umbrella, since it shares no run or decision with
another open issue and every pull request waits on it; pull request #128 edits the mutation table
too, #56, #80, #83 and #145 the alignment check or the files it reads, and #65 and #99
`research/recovery.md`, so whichever merges second brings `main` in · move 17 can start; moves 13 and 16 wait on pull request
#128 and move 14 on move 13 · pull requests #128 and #136 are open and neither conflicts with
`main` now; they conflict with each other in `research/lessons.md`, so whichever merges second
brings `main` in · unmarked 1.5.2 is still CRAN's latest (#51) · `research_check.sh` flagged
`research/recovery.md` (24,071 words, #65), `research/lessons.md` (7,211, #132),
`research/bayesian_alignment.md` (4,838), `research/bayesian_alignment_removal.md` (3,221) and
`research/dependencies.md` (3,080 on `main`, which pull request #136 revises); on pull request
#128's branch it flags `research/records.md` too (3,270) · no new issue · no closure proposed · this
pass is #154.
````

### In `## Moves`, after move 15's row

````markdown
| - [ ] 16 | #<umbrella 16> | 20: what the Wildlife Insights reader drops and corrects (2 issues) | **waiting** on PR #128 | B | — | opus |
| - [ ] 17 | #151 | 21: the slow recovery tests, side by side (1 issue) | open: start here | C | — | sonnet |
````

### In `## Order`, after batch 19's row

````markdown
| 20 | #<umbrella 16> | what the Wildlife Insights reader drops and corrects: #126, #153 | 2 | whether #126 keeps the pictures of a deployment the bundle lacks; how #153's shift is written | — | one reader, one set of made-up bundles, one help page and one article section, and one run of the reader's mutation rows; #126's table shows which deployments need a shift |
| 21 | #151 | the slow recovery tests, side by side: #151 | 1 | — | likely | every pull request waits on the check step, 39 to 65 minutes on the last eleven runs that passed, so it pays back on each move after it |
````

### The batch sections, after batch 19's and before `## Singles`

````markdown
### 20. What the Wildlife Insights reader drops and corrects

- [ ] Carried by move 16, #<umbrella 16>

**Touches:** `R/pk_records_wi.R`, `R/records-wi.R`, `R/records-wi-checks.R`, `man/pk_records_wi.Rd`, `tests/testthat/test-pk_records_wi.R`, `tests/testthat/helper-wi.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/records.md`, `vignettes/wildlife-insights.Rmd`, `NEWS.md`

#126 keeps the detections `pk_records_wi()` drops, with the reason, beside its checks. #153 adds a
fix that moves the picture times of one deployment by a constant, for a camera whose clock went
back to a factory date. They share one reader and its made-up bundles, and #126's table shows
which deployments need a shift and how far out their pictures are; a picture put back leaves it. Waits on pull request #128 (#121), which makes the move to UTC the read's last step:
a shift works on the camera's own clock before it, and the clock of a dropped row turns on it. The
reader's three files are in `records_readers`, outside every model's digest, so no logged run.
`research/records.md` says a camera whose own clock was wrong is not corrected, which #153 changes;
the research check flags that file on #128's branch (3,270 words), so the move adds no net length.
Gate: whether #126 keeps the pictures of a deployment the bundle lacks, a drop the checks count
(`rec_orphan`, blank images included) and its list of reasons leaves out, though its test wants every
count to equal the table's rows; and how a shift is written in the fixes, days and hours or the true
time of a named picture. The plan decides the rest and says so. Suggested: a dropped row's time is
moved to UTC as the table's `time` is, so it can be put back, and a picture with no deployment has a
`utc_offset` of `NA`; one deployment may have more than one window, though a fix may change each field
of a deployment once now. A shift that lands outside the deployment's dates is refused, as #153's body
has it. It edits files move 13 edits and needs nothing
of it. Members: #126, #153.

### 21. The slow recovery tests, side by side

- [ ] Carried by move 17, #151

**Touches:** `tests/testthat/test-recovery-overlap.R`, `tests/testthat/test-recovery-multiscale.R`, `tests/testthat/test-recovery-occupancy.R`, a new `tests/testthat/test-recovery-overlap-hard.R`, a new `tests/testthat/test-recovery-multiscale-hard.R`, a new `tests/testthat/test-recovery-occupancy-hard.R`, `tests/testthat.R`, `DESCRIPTION`, `.github/workflows/R-CMD-check.yaml`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/recovery.md`, `CLAUDE.md`

#151: split the three slowest recovery test files so parallel workers can share them, and turn on
testthat's parallel running for the check. No test is dropped, shortened or given another seed: the
list of tests, by name, is the same before and after, and so is each one's result. Three things
follow a split. The mutation table picks test files by a pattern on their names, and `recovery-overlap$`
and `recovery-multiscale$` would miss a new file, so its rows are read again. The two alignment
files, and the check that holds them, cite lines of the occupancy and multi-scale test files. And
the mutation script runs several test runs side by side, each of which would start workers of its
own once `DESCRIPTION` turns parallel running on, so the script says which it wants. testthat runs
two workers unless told otherwise, and the shared check workflow takes no worker count, so
`tests/testthat.R` is where one is set, from the cores the runner has. The gain is measured on the
check's own runner, more than one run before and after, since runs of the same tests have taken 39
to 65 minutes, and is written in the pull request; the workflow's comment on its time limit is then read
again. No file under `R/` changes, so no logged run. Members: #151.

````

### In `## Singles`

#126's bullet is removed. #121's ends "Moves 13 and 16 wait on it." in place of "Move 13 waits on it."

## The umbrella's body

Title: `Backlog move 16: what the Wildlife Insights reader drops and corrects`

````markdown
**If we do it:** a caller of `pk_records_wi()` can see which detections the read dropped and why,
and can put back the pictures of a camera whose clock reset by a correction with a stated reason.
**If we never do:** the checks count the drops and name none, and the only correction for a camera
whose clock reset is to lose its pictures and its effort.

Move 16 of `planning/backlog.md`. Run `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries
the first piece and files each other piece as its own issue naming move 16, and places it
nowhere in `planning/backlog.md`.

Waits on pull request #128 (#121), which gives `pk_records_wi()` the cameras' offset from UTC and
makes the move to UTC the read's last step.

## Batch 20: What the Wildlife Insights reader drops and corrects

**Why here:** both edit one reader, its made-up bundles, its help page and its article section, and
one run of the reader's mutation rows serves both. #126's table of what was dropped shows
which deployments need a shift and how far out their pictures are; a picture put back leaves it. No logged run: the reader's files are in `records_readers`, outside every model's digest.
`research/records.md` says a camera whose own clock was wrong is not corrected, which #153 changes;
it is over the research check's 3,000 words after #128, so this move adds no net length to it.

**Touches:** `R/pk_records_wi.R`, `R/records-wi.R`, `R/records-wi-checks.R`,
`man/pk_records_wi.Rd`, `tests/testthat/test-pk_records_wi.R`, `tests/testthat/helper-wi.R`,
`data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/records.md`,
`vignettes/wildlife-insights.Rmd`, `NEWS.md`

**At the gate:** whether #126 keeps the pictures of a deployment the bundle lacks, which the checks
count and its list of reasons leaves out; and how #153's shift is written in the fixes, days and
hours or the true time of a named picture.

**For the plan to decide:** suggested, a dropped row's time is moved to UTC as the table's `time` is,
and a picture with no deployment has a `utc_offset` of `NA`; one deployment may have more than one
window. A shift that lands outside the deployment's dates is refused, as #153's body has it.

| issue | title |
|---|---|
| #126 | Keep the detections pk_records_wi() drops, with the reason, beside its checks |
| #153 | pk_records_wi(): a fix that shifts the picture times of a camera whose clock reset |
````
