# Findings — Backlog sweep 2026-12-15 (#127)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

## Frozen set

The open issues the report places, listed 2026-12-15 (step 4's re-list); a build writes them to
`$GD/backlog_frozen.txt`.

#4
#5
#8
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
#118
#121
#122
#123
#125
#126
#127

## What the read found (2026-12-15, against `origin/main` `76659e2`)

- **Unplaced before this pass** (`backlog_moves.sh unplaced`): #59, #118, #121, #122, #123,
  #125, #126 (and #127, this pass). #59 was named only in ticked batch 6's prose, split from
  move 6 at its gate.
- **Every move in the file had merged** (moves 1 to 11); `next` had nothing to start.
- **#121** is built: pull request #128, open, its planning archived on its branch. Its branch
  edits `R/pk_records_wi.R`, `R/records-wi.R`, `R/records-wi-checks.R`, `R/pk_history_times.R`,
  `research/records.md`, `data-raw/recovery_mutate.R`, `NEWS.md` and the Wildlife Insights
  article.
- **Premises probed:** radix sorts in `R/pk_history_build.R` (lines 250, 312, 327),
  `R/pk_events_group.R:59`, `R/pk_effort_tally.R:56,87`, `R/pk_history_units.R:247` (#118);
  `pk_history_build()`'s `min_share` and one calendar (#122, #123); the `outside` drop at
  `R/pk_records_wi.R:146-148` (#126); no `R/pk_history_matrix.R` (#59); #79's script is
  `data-raw/history_units_measure.R`, its logs under `data-raw/logs/history_units_measure/`.
- **No logged run:** `recovery_sources_none` (`R/recovery.R`) lists `pk_events_group`,
  `pk_effort_tally` and `pk_history_build`; `records_steps` (`R/records-columns.R:75`) lists
  `pk_history_times` and `pk_history_units`. A new step file joins `records_steps`.
- **#99** still holds: "cannot be narrower than a fish" at `vignettes/removal.Rmd:527` and
  `research/recovery.md:1682`.
- **#51** still waits: unmarked 1.5.2 is CRAN's latest.
- **#8**: the body's last step, peek's registry row with `readme: true`, is on the conventions
  repo's default branch (its commit of 2026-12-01). The release `v0.1.0`, the DOI in
  `Config/DOI` and `CITATION.cff` are done.
- **#81, #83, #97, #38** still wait on the owner's answer in their bodies (no answer recorded
  since the last pass).
- **Placed issues changed since the last pass:** #81 (a note on #109's second-row pattern), #27
  (its body generic, 2026-11-30), #9 (#121 to #123 added to its table), #8 (the flip recorded).
  None changes a placement. #125 carries `track:detection` but is not in #9's member table;
  #126 carries no label.
- **Research flags** (`research_check.sh`): `research/recovery.md` 24,071 words (#65),
  `research/lessons.md` 6,529 (new), `research/bayesian_alignment.md` 4,838,
  `research/bayesian_alignment_removal.md` 3,221, `research/dependencies.md` 3,080 (the last
  three recorded without an issue at earlier passes, the owner's word).
- **Other repos:** the first-user repo's open camera-survey move lists hand-built helpers kept
  until #121, #123, #122, #59 and #126 land. flick and knowledge: no open issue or pull request
  on these subjects.
- **After the Plan review** (`review-plan.md`): #126 a single after #128, batch 18 #59 alone,
  #118's remedy the bytes-marked sort; the reviewed draft is `planning/active/backlog_draft.md`.
- **Lanes on the draft:** `CLASH 12 13`, `CLASH 12 14`, `CLASH 13 14`, before and after the review's
  folds; the coverage check on the draft placed every frozen issue but #127.

## Errors Encountered

| Error | Resolution |
|-------|------------|
