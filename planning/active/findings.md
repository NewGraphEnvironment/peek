# Findings — Backlog sweep 2026-12-27 (#167)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## What was measured

Against `origin/main` `89a39d5` (peek 0.9.0), on 2026-12-27.

- **Unplaced issues:** #166, with no comment. #167 is this pass. Every single's body was read for what
  it waits on: only #132's wait has lapsed (pull request #160 merged that day).
- **What changed since the last pass's `4198f48`:** pull request #160's tests, scripts,
  logs and notes, and `DESCRIPTION`, `CLAUDE.md` and the check's workflow.
  Nothing under `R/` or `vignettes/`.
- **#166's example**, run on `main`: p-value 0.02, chi-square 1926986536426624256.0, c-hat
  286579917369.84, 116 distinct histories of which 102 are seen once. The body's numbers to the digit.
- **c-hat and two rules for marking it**, 24 surveys a setting, 39 simulated surveys each, psi 0.5,
  constant p, all visits made; "3 odd" is three occupied sites given a detection of 0.7. Smallest,
  median and largest; the last two columns are the share of the chi-square in its largest term, and of
  distinct histories seen once (seed 166, L'Ecuyer streams, 6 processes, 17 seconds on the M4 Max):

  - 100 sites, 5 visits, p 0.3, sound: c-hat 0.42 / 0.93 / 1.51; failed 0; largest term 0.10 / 0.21 / 0.55; seen once 0.28 / 0.45 / 0.57
  - the same, 3 odd: c-hat 0.55 / 1.13 / 1.72; failed 1; 0.09 / 0.23 / 0.55; 0.17 / 0.45 / 0.65
  - 100 sites, 10 visits, p 0.2, sound: c-hat 0.24 / 0.67 / 2.85; failed 0; 0.12 / 0.23 / 0.65; 0.70 / 0.81 / 0.91
  - the same, 3 odd: c-hat 1.44 / 5.28 / 47.7; failed 16; 0.22 / 0.66 / 0.96; 0.68 / 0.81 / 0.92
  - 100 sites, 10 visits, p 0.3, sound: c-hat 0.71 / 0.99 / 1.50; failed 0; 0.08 / 0.17 / 0.37; 0.82 / 0.90 / 0.98
  - the same, 3 odd: c-hat 1.07 / 1.40 / 5.13; failed 11; 0.08 / 0.23 / 0.70; 0.84 / 0.92 / 0.98
  - 150 sites, 27 visits, p 0.08, sound: c-hat 0.00 / 0.10 / 503; failed 2; 0.15 / 0.69 / 1; 0.82 / 0.91 / 0.97
  - the same, 3 odd: c-hat 1.2e9 / 1.8e11 / 1.2e15; failed 24; 0.47 / 0.93 / 1; 0.87 / 0.91 / 0.97

  A small probe, to show that neither rule separates the two. It is no estimate of a rate.
- **What each edit costs**, by `recovery_code_digest()` of every model on a copy of the sources with one
  line changed: a help line in `R/pk_diag_gof.R`, `R/pk_fit_occupancy.R` or `R/pk_fit_multiscale.R`
  changes no digest; the note's format in `R/pk_diag_gof.R` changes all five; the text of the warning
  for a dropped site changes occupancy's in one file and multi-scale's in the other; the interval's
  upper end in `R/pk_fit_removal.R` changes removal's.
- A warning added to `R/pk_fit_occupancy.R` changes occupancy's digest alone.
- **Citations by line:** `research/bayesian_alignment.md` cites `R/pk_diag_gof.R` in 4 places and
  `R/pk_fit_occupancy.R` in 17; `research/bayesian_alignment_multiscale.md` cites
  `R/pk_fit_multiscale.R` in 24. Neither cites `vignettes/removal.Rmd` or `research/recovery.md` so.
- **#99's clause** is at `vignettes/removal.Rmd:527` and `research/recovery.md:1683`. #137's three
  claims are at `research/boundary.md:77` and `:81`, `CLAUDE.md:322`, and `research/dependencies.md:13`
  and `:291`; `DESCRIPTION` imports chk, stats and utils.
- **#132's files:** the research check counts 8,580 and 3,382 words. `research/records.md` is read by a
  test in `tests/testthat/test-pk_records_check.R` and the mutation row `rec-meaning`; two of its
  sections are named in `data-raw/logs/history_units_measure/README.md`.
- **Moves 18 and 19:** each branch holds a plan and no code, with three open decisions. Move 19's plan
  writes `research/records.md` and `research/lessons.md`; move 18's writes the first, and the second if
  the work taught anything.
- **Other repos' open work:** issues and pull requests across the organisation that name c-hat, the
  occupancy fit or the goodness-of-fit check. The first-user repo had one open issue on very large
  c-hat values, closed as completed on 2026-12-28 (read 2026-12-29), its body naming #166; nothing else.
- unmarked 1.5.2 is still CRAN's latest.

## The pass's text

`planning/active/backlog_edits.py` is the whole change to `planning/backlog.md`, and the one copy of its
text. Run over origin's file it gives the draft the report describes; run again it refuses.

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
#99
#104
#107
#132
#137
#139
#145
#161
#162
#166
#167

frozen: 2026-12-27T17:47:33Z 89a39d5f95b17b3057696ed5d097a3d3937cb317
since: 2026-12-27T17:47:33Z 89a39d5f95b17b3057696ed5d097a3d3937cb317
state: MOVE-STATE: move 18 (#162) claimed on 162-pk-records-wi-a-fix-that-leaves-out-a-ru
state: MOVE-STATE: move 19 (#161) claimed on 161-read-several-taxa-as-one-species-should
state: MOVE-STATE: move 20 (#90001) new, no umbrella yet
state: MOVE-STATE: move 21 (#132) unclaimed
state: GO-TRACKED: #99 track:detection
state: GO-TRACKED: #65 track:detection
state: GO-TRACKED: #81 track:detection
