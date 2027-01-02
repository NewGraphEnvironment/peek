# Findings — Backlog sweep 2027-01-02 (#205)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## What was read and measured (2027-01-02, `origin/main` at `8f3358e`, peek 0.12.1)

- The one unplaced body, #201, with no comment; the bodies and comments of the eight singles and of #9. Only #107 has a comment,
  the note on a comment to reword that earlier passes read.
- **#201**, counted from `inst/vignette-data/samples_multiscale.rds` (`kinds`: `in_rule`, `meets`, `margin`):

  | | kinds |
  |---|---|
  | all | 102 |
  | inside the rule, all meeting the bar, the least margin 3.33 | 49 |
  | outside it and meeting the bar | 16 |
  | of those, by 2 errors or more | 12: five at occupancy 0.5, three at 0.6, four at 0.7 |
  | inside the rule at 0.3, 0.4, 0.5, 0.6 and 0.7 | 6, 6, 19, 12, 6 |

  The body holds to the digit. Of the seven at 0.6 and 0.7, five are at 60 sites and two at 40, where the part says three and
  one. Its clause that half-the-sites surveys away from 0.5 were not measured still holds: none is in the bundle.
- The old counts are in no other file: searched in `research/`, `R/`, `tests/`, `vignettes/`, `data-raw/` and `NEWS.md`, logs aside.
- Nothing in `research/references.csv` is anchored in the multi-scale file, and the check's planted defects plant none in that part.
- The alignment check reads the two books' PDFs and needs `pdftotext`.
- Singles' conditions: unmarked on CRAN 1.5.2; crate's issue for the schema open, its latest release 0.29.0 (2026-12-31).
- Research check by branch, in words without tables: `research/bayesian_alignment_overlap.md` is 3,003 on `main` and 3,092 on
  move 31's branch; `research/bayesian_alignment_richness.md` 3,002 and 3,095; on move 33's neither is flagged.
- The last sweep's issue (#191) closed with no words of the owner's on its report.

## Frozen set

#4
#5
#9
#28
#29
#38
#51
#65
#97
#104
#107
#139
#179
#180
#181
#182
#183
#185
#186
#187
#188
#189
#193
#194
#196
#197
#198
#201
#205

frozen: 2027-01-02T18:53:13Z 8f3358e88f14f160615a7eb106fd4231d4a4928b
since: 2027-01-02T18:53:13Z 8f3358e88f14f160615a7eb106fd4231d4a4928b
state: MOVE-STATE: move 24 (#28) claimed on 28-read-the-fish-camera-sets-into-detection; PR #203
state: MOVE-STATE: move 26 (#65) claimed on 65-consolidate-research-recovery-md-one-sec; PR #192
state: MOVE-STATE: move 27 (#104) claimed on 104-read-a-digital-pcr-laboratory-s-per-well
state: MOVE-STATE: move 30 (#185) claimed on 185-research-lessons-md-is-past-its-3-000-wo; PR #204
state: MOVE-STATE: move 31 (#196) claimed on 196-backlog-move-31-what-two-fits-take-as-gi; PR #206
state: MOVE-STATE: move 32 (#197) unclaimed
state: MOVE-STATE: move 33 (#198) claimed on 198-backlog-move-33-the-alignment-read-s-pas
state: MOVE-STATE: move 34 (#193) claimed on 193-read-a-weir-s-hourly-video-counts-into-d; PR #207
state: MOVE-STATE: move 35 (#194) claimed on 194-read-an-underwater-camera-trap-s-workboo
state: MOVE-STATE: move 36 (#201) unclaimed
