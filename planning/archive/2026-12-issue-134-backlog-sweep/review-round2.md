# Code-check round 2, branch review (#134)

## Checklist read

- code-check-python.md: in full (the diff holds no Python).
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows skipped); the H3s under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" not read (about 30).
- code-check-shell.md: no heading read; about 110 not read. The diff holds no shell, sed, git or `gh` code (the resume block's commands are a template copied from the coordinator, not run by anything in the repo).
- code-check-r.md: no heading read (no R code in the diff); about 130 not read.
- code-check-spatial.md: no heading read (no spatial code); about 100 not read.

What I checked by running things:

- `backlog_moves.sh` `list`, `next`, `free`, `lanes`, `prwaits` on the committed `planning/backlog.md`: all 15 Moves rows parse with seven cells; `next` and `free` give `/planning-init #140` (lane A, sonnet); `lanes` gives `CLASH 13 15` on four R files, three tests, `data-raw/recovery_mutate.R` and `NEWS.md`; `prwaits` gives move 13 on PR #128 only.
- `unplaced` with today's 33 open issues: #139, #137 and #134, as the Verified paragraph says.
- Through `gh`: #118, #129 and PR #138 closed at 2026-12-18T04:05Z; PR #138's merge commit is `2e9a880`, and `origin/main` is `711c941`. PR #128 open, closing #121, last updated 2026-12-15, and its files include the four of batch 19's that the text names. PR #136 open, closing #15, and it edits `research/lessons.md`. #132 and #135 have no comments. #140's body matches batch 19's text in `planning/backlog.md`, the round-1 fix ("before move 13, which edits four") included.
- #135's body: its added section names `records_unit_key()`, `history_short()`, the `where` key and a Latin-1 session's `text_order()`, as the batch text and the Verified paragraph say.
- Code at HEAD (equal to `711c941` under `R/` and `tests/`): `recovery_sources_none` holds `R/records-columns.R`, `R/pk_records_check.R`, `R/pk_effort_tally.R` and `R/pk_history_build.R`; `records_steps` holds `R/pk_history_times.R` and `R/pk_history_units.R`. `text_order()` converts only strings declared `latin1`; `text_rank()` is in `R/pk_history_times.R` and `pk_events_group()` ranks its three keys with it. The row `times-taxa-enc2utf8` exists in `data-raw/recovery_mutate.R`.
- #135's reproduction re-run on HEAD: `invalid multibyte string at '<e9>t<e9>'`, an `NA` in the replicate history, and 20 rows from `pk_effort_tally(by = "day")`. Both failures stand at `711c941`, as written.
- Round-1 fixes: no copy of "before move 13, which edits three" is left outside the draft kept in findings.md and the round-1 file, which are records. The other "three" copies count steps (Order row 19, task_plan's report line) or move 12's R files, and agree with the four-R-file count. No copy of the home path or the sibling folder is left: I scanned the branch's added lines under `planning/` and #140's body with the public-scan terms, rebuilt from the source issue and held outside the repo. That scan found nothing. Run on commit `5d696d2`'s progress.md, it flagged the two lines round 1 reported, so the scan can find these paths.

## Clean

No issues found.

index, diff and changed files read from file
