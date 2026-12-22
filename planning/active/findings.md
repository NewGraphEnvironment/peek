# Findings — Backlog sweep 2026-12-22 (#149)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What was measured

Against `origin/main` `0d97fb9`, on 2026-12-22 (UTC).

- **Unplaced issues:** #148 only, with no comment. #149 is this pass.
- **Changed since the last pass's `9a42227`:** nothing under `R/`, `tests/`, `vignettes/` or
  `data-raw/`. #145 and #130 were edited by the last pass itself.
- **#148 is built**, in pull request #150, opened 2026-12-22 03:24 UTC while this pass was being
  drafted, and found by the Plan review. It closes #148, has no conflict with `main`, and drops the
  model's rows last, after the other drops and before the merge; a deployment left empty keeps its
  no-taxon row. #128 against #150 conflicts in seven files: #128's three with `main`, and
  `R/pk_records_wi.R`, `man/pk_records_wi.Rd`, `research/records.md` and
  `tests/testthat/helper-wi.R`.
- **#148's premise on the example bundle** (`inst/extdata/wi_example`), read as shipped and then with the
  model's rows that are not blank removed before the merge: 785 picture rows are not blank, 74 of them the
  model's alone; they fall in 532 taxon-seconds, 43 of which hold a person's row and the model's;
  records go from 529 to 502; deployments with no detection stay 2. In a history by weeks, *Tapirus
  bairdii* loses one cell (detected to not detected), *Puma concolor* and *Odocoileus virginianus*
  none, and the cells not surveyed do not change.
- **What the reader drops now, and counts:** `rec_orphan`, `rec_no_timestamp`, `rec_no_name`,
  `rec_outside`. #126's list of reasons, as edited on 2026-12-22 at 03:26 UTC, has the last three and
  `model_only`, not the first, whose count includes blank images.
- **The clock of a dropped row:** on #128's branch the drops are made on the camera's clock and the
  move to UTC is the read's last step, over the records and the deployments only.
- **Costs:** the reader's three files are in `records_readers` (`R/records-columns.R`), outside every
  model's digest, so no logged run.
- **Pull requests:** #128 conflicts with `main` in `NEWS.md`, `research/lessons.md` and
  `tests/testthat/test-pk_history_times.R`; #136 in `research/lessons.md`. As at the last pass.
- **Other repos' open work on the reader:** a search of the organisation's open issues and pull
  requests for the reader's name and for the model's identifications found none in another repo that
  changes it.
- unmarked 1.5.2 is still CRAN's latest. The research check flags the same five files at the same
  word counts as the last pass.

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
#148
#149

## The pass's text, as drafted

Nothing else in `planning/backlog.md` changes, unless a pull request merges or an issue closes
before the build (`task_plan.md`, Phase 1).

### The `**Verified:**` paragraph, before "How to use this file"

````markdown
**Verified:** 2026-12-22 against 33 open issues, moves 13 and 14 open · **Produced by:** a read
of the one open issue body this file placed nowhere, #148 (no comment), and of every placed issue
changed since the last pass · probed against `origin/main` `0d97fb9`: nothing under `R/`, `tests/`,
`vignettes/` or `data-raw/` changed since the last pass's `9a42227`, so the placed issues' premises
stand · #148 is built, in pull request #150, open, which has no conflict with `main`: an argument of
`pk_records_wi()` that leaves out the detections only Wildlife Insights' model identified, so it is
a single and no move · #126 names that argument among its reasons since 2026-12-22, so it follows
#150 as well as #128, and stays a single · no move can start: move 13 waits on pull request #128 and
move 14 on move 13, so finishing #128 is what frees one · pull requests #128 and #136 are open and
each conflicts with `main`, #128 in `NEWS.md`, `research/lessons.md` and
`tests/testthat/test-pk_history_times.R`, #136 in `research/lessons.md`; #128 conflicts with #150
too, in the reader, its help page, `research/records.md` and `tests/testthat/helper-wi.R` besides, so
whichever of the two merges second brings `main` in · unmarked 1.5.2 is still CRAN's latest (#51) ·
`research_check.sh` flagged `research/recovery.md` (24,071 words, #65), `research/lessons.md`
(7,211, #132), `research/bayesian_alignment.md` (4,838), `research/bayesian_alignment_removal.md`
(3,221) and `research/dependencies.md` (3,080 on `main`, which pull request #136 revises): no new
issue · no closure proposed · this pass is #149.
````

### In `## Singles`: #126's bullet, in place of the one there

````markdown
- #126: keep the detections `pk_records_wi()` drops, with the reason, beside its checks; after pull requests #128 and #150, which edit the same reader, and its own pull request. Its gate is two questions its body leaves open: whether a dropped row's time is moved to UTC as the table's `time` is, since #128 makes that move after the drops, and what an image has whose deployment the bundle lacks, with no deployment to take an offset from; and whether those images, a drop the checks count (`rec_orphan`, blank images included) and its list of reasons leaves out, are kept too (model: opus).
````

### In `## Singles`: #148's bullet, at the end of the list

````markdown
- #148: leave out the detections only Wildlife Insights' model identified, by an argument of `pk_records_wi()`; built, in pull request #150, open.
````
