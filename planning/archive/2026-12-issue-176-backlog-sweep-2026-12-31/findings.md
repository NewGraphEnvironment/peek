# Findings — Backlog sweep 2026-12-31 (#176)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What was measured

Against `origin/main` `d5d6356` (peek 0.11.1), on 2026-12-30.

- **Unplaced issues:** none but #176, this pass. Every open issue's body was read; one has a comment, #107's.
- **#27's array:** 30 sites, 4 samples a site, 3 PCRs a sample. With ids unique to each sample and PCR,
  `pk_history_build(replicate = TRUE)` returns 30 x 120 x 360; with ids numbered within, 30 x 4 x 3.
- **#28's rows:** the published weir counts hold 89,280 rows, 2,520 of them dated 2021-02-21 to 02-27.
- **The source files:** the goby survey (one `.xls`, others `.xlsx`) and the underwater camera's data are Excel
  workbooks; the pike PCRs and the weir counts are CSV; the baited-video sets are Darwin Core text files.
  `DESCRIPTION` names no package that reads a workbook.
- **#47's survey**, by running the article's code: seen at 68.3% of sites, fitted 72.5% (58.1% to 83.3%), held
  78.3%. An occupied site goes unseen 5.8% of the time.
- **`inst/extdata/records_example.rds`:** 12 sites by 4 weekly visits; the fitted occupancy's interval is 0.06%
  to 100%. Five help pages read it. #47's body does not name it.
- **#81's rates:** `research/recovery_gof.csv`, multi-scale, 200 surveys each: rejected 0.020 where theta differs
  among sites and 0.045 where the model holds. `R/pk_diag_gof.R` and `R/pk_fit_multiscale.R` have no sentence on it.
- **#56 and #80:** the check's `models` is occupancy, multiscale and removal; `research/bayesian_alignment.md`
  lists activity overlap and richness as not yet read.
- **#65's lengths**, with tables, by section: occupancy 12,420 words, multi-scale 7,965, richness 7,612, overlap
  3,614, removal 3,296. The research check, which leaves tables out, reads 24,282 for the file.
- **#51:** CRAN's unmarked is 1.5.2. **#29:** crate's latest release is 0.28.0, its issue 73 open, and no file of
  its `main` under `inst/` or `R/` holds the word detection or detected.
- **The research check** flags `research/recovery.md`, `research/bayesian_alignment.md` (4,838),
  `research/bayesian_alignment_removal.md` (3,221) and `research/lessons_results.md` (3,069; 2,977 when move 21
  merged, before move 20 did).

## Frozen set

#4
#5
#9
#27
#28
#29
#38
#47
#51
#56
#65
#80
#81
#83
#97
#104
#107
#139
#176

frozen: 2026-12-31T02:55:07Z d5d6356e9255c31e793ce8f54e2e667dfb1b449b
since: 2026-12-31T02:55:07Z d5d6356e9255c31e793ce8f54e2e667dfb1b449b
state: MOVE-STATE: move 22 (#27) unclaimed
state: MOVE-STATE: move 23 (#47) unclaimed
state: MOVE-STATE: move 24 (#28) unclaimed
state: MOVE-STATE: move 25 (#90001) new, no umbrella yet
state: MOVE-STATE: move 26 (#65) unclaimed
state: MOVE-STATE: move 27 (#104) unclaimed
state: GO-TRACKED: #81 track:detection
state: GO-TRACKED: #83 track:detection
state: GO-TRACKED: #29 track:detection
