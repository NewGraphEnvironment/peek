# Findings — Backlog sweep 2026-12-26 (#164)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What was measured

Against `origin/main` `39894fc`, on 2026-12-26.

- **Unplaced issues:** #161 and #162, neither with a comment. #164 is this pass.
- **#161's premise:** its example, run on `main`, gives the two rows its body shows (`0 1` and `0 0`).
  `taxon` refuses two names (`must be a string`). With the codes renamed to one name, a pass that caught
  both, or caught one and hid the other, is refused by `pk_records_check()` ("repeat a taxon at one
  `time`"): it stops rather than misreads, which the issue's body does not say.
- **#161 beside pull request #163:** that branch's `history_state()`, run on the names `BT` and `DV`
  together, gave 1 where either was caught (with the other caught, hidden or absent), `NA` where one was
  hidden and none caught, and 0 where the unit caught nothing. It also gave 0 for a unit with a row of
  `detected` 0 for `BT` and a no-taxon row of `NA`, where `DV` is unknown. And for a unit with 0 for both
  names and that same no-taxon row it gave 0, rightly, where #161's rule (no row) gives `NA`. The helper
  returns no counts.
- **One pooled row a pass:** on a 20-day unit `pk_records_check()` accepts it, with no time or with one;
  `pk_history_build(visit = 7)` then stops where it has no time. Two rows at one time are refused.
- **#162's premise:** `wi_fix_fields` (`R/records-wi.R`) is the two dates, the place name, the
  coordinates, the feature type, `timestamp`, `drop` and `accept`. `wi_fixes_read()` refuses two
  changes to one field of one deployment but for `timestamp` and `accept`. `wi_shift_apply()` runs
  after the drops and stops where no picture has its `from`.
- **Costs:** the reader's files are in `records_readers`, a new step's file goes in `records_steps`
  (both `R/records-columns.R`), and `R/pk_history_build.R` is in `recovery_sources_none`
  (`R/recovery.R`), so neither move owes a logged run.
- **Pull requests:** #160's checks passed; it conflicts with `main`, and with #163, in
  `data-raw/logs/recovery_run/README.md` alone (`git merge-tree`). #163 merges into `main` with no
  conflict; its site check passed and its package check was still running. On copies, the patch applies
  whole after move 14's tick, and after move 17's one of its seven hunks fails, the Moves rows.
- **Placed issues whose wait has gone:** pull request #136 and move 13 have merged. #137's three claims
  are still in `research/boundary.md`, `CLAUDE.md` and `research/dependencies.md`. #99's sentence is
  still in `vignettes/removal.Rmd` and `research/recovery.md`.
- **Other repos' open work on the two subjects:** the first-user repo has open work that would use each
  of the two; no other repo has open work that changes either. The schema's repo, the
  fish-code repo and the camera-image repo were searched by subject.
- **Research check:** `research/recovery.md` 24,071 words, `research/lessons.md` 7,984,
  `research/records.md` 3,367, `research/bayesian_alignment.md` 4,838,
  `research/bayesian_alignment_removal.md` 3,221. #132's body has named `research/records.md` since
  2026-12-24, so it needs no issue of its own.
- unmarked 1.5.2 is still CRAN's latest.

## The pass's text

`planning/active/backlog_draft.patch` is the whole change to `planning/backlog.md`: the paragraph, two
Moves rows, two Order rows, batches 22 and 23, four singles reworded, #15's bullet taken out and one
line under "Closed and transferred". It is the one copy.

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
#59
#65
#80
#81
#83
#97
#99
#104
#107
#131
#132
#137
#139
#145
#151
#161
#162
#164
