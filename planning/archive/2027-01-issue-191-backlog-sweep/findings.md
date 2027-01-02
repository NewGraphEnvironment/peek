# Findings — Backlog sweep 2027-01-01 (#191)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What was read and measured (2026-12-31, `origin/main` at `96e2553`, peek 0.11.2)

- #193 and #194 were read on 2027-01-01 (UTC), when the re-read after the Plan review printed them. What they say was
  measured on the published files was not measured again here.
- Every one of the ten unplaced bodies, and the comments of every open issue: seven have one, six of them a claim and
  #107's a note on a comment to reword.
- **#187**, run on the source tree with its seed: 15 observed, estimate 18.047, upper end 33.886; with one record added,
  20.387 and 40.306. The body's numbers hold.
- **#181**: `research/recovery.csv` has 0.75124, 0.77049 and 0.77947 for `hundred`, `two_hundred` and `high_end`, with
  coverage 0.8645, 0.8985 and 0.9145, where the truth is 0.79411. The body holds.
- **#179, #187**: read in `R/pk_fit_overlap.R`, `R/pk_fit_richness.R` and the two articles' lists. Both hold.
- **#180, #189**: read in `recovery_designs_overlap()` and `recovery_designs_richness()`: 4 standard and 5 hard, 3 and
  10. Both hold.
- **#182, #183**: the rows `gof_refit` and `kernel_rule` read as the bodies say. The books' pages were not opened here.
- **#186**, counted with the script in #56's archive (`enumeration/constants_anchored.R`), its model's name and its three
  files changed for each of the others, overlap run first as the control:

  | model | constants | lines that hold a value | on no line a row cites |
  |---|---|---|---|
  | overlap | 9 | 29 | 0 |
  | occupancy | 2 | 2 | 1 (`recovery_gof_sim_occupancy`) |
  | multi-scale | 6 | 15 | 12 (11 in the four constants behind the rules that chose its floors and range, 1 in `recovery_rule_multiscale`) |
  | removal | 2 | 3 | 2 (`recovery_gof_rule_removal`) |

  The script counts the line that opens a constant as one that holds a value: 6 of the 15 are such lines.
  `recovery_gof_sim_occupancy` is a second name for a function. The other 8 hold a number.

- **#185**: the research check reads `research/lessons.md` at 3,159 words, `research/lessons_results.md` at 3,069.
- What a design costs: the logs of 2026-12-02 give the overlap run 16:49 to 18:14 UTC, its smoothing run to 17:46, its
  interval run to 17:57, the richness run to 17:03 and the range run to 17:54, all started together; the run of a visit
  against a site, 36 seconds on 2026-12-26. Every bundle names the M4 Max.
- CRAN has unmarked 1.5.2. crate's latest release is 0.29.0 and its issue 73 is open.

## Frozen set

#4
#5
#9
#27
#28
#29
#38
#51
#65
#80
#81
#83
#97
#104
#107
#139
#177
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
#191
#193
#194

frozen: 2027-01-01T03:15:08Z 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3
since: 2027-01-01T03:22:27Z 96e255312e20cb2dd4e5d3f7eb9938bacc9a2ba3
state: MOVE-STATE: move 22 (#27) claimed on 27-read-edna-pcr-replicates-into-detection
state: MOVE-STATE: move 24 (#28) claimed on 28-read-the-fish-camera-sets-into-detection
state: MOVE-STATE: move 25 (#177) claimed on 177-backlog-move-25-two-questions-the-reads
state: MOVE-STATE: move 26 (#65) claimed on 65-consolidate-research-recovery-md-one-sec; PR #192
state: MOVE-STATE: move 27 (#104) unclaimed
state: MOVE-STATE: move 29 (#80) claimed on 80-read-richness-and-sample-coverage-agains
state: MOVE-STATE: move 30 (#185) unclaimed
state: MOVE-STATE: move 31 (#90001) new, no umbrella yet
state: MOVE-STATE: move 32 (#90002) new, no umbrella yet
state: MOVE-STATE: move 33 (#90003) new, no umbrella yet
state: MOVE-STATE: move 34 (#193) unclaimed
state: MOVE-STATE: move 35 (#194) unclaimed
state: GO-TRACKED: #179 track:detection
state: GO-TRACKED: #187 track:detection
state: GO-TRACKED: #181 track:detection
state: GO-TRACKED: #188 track:detection
state: GO-TRACKED: #180 track:detection
state: GO-TRACKED: #189 track:detection
state: GO-TRACKED: #182 track:detection
state: GO-TRACKED: #183 track:detection
state: GO-TRACKED: #186 track:detection
state: GO-TRACKED: #29 track:detection
