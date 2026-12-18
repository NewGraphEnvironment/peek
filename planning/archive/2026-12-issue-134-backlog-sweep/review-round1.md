# Code-check round 1, branch review (#134)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (the end of "Restore the bug and prove the guard fires" and the H3s after it skimmed by their bold lead sentences, not read line by line), and "Documentation Staleness"; the rest of the file's headings not read (about 45).
- code-check-shell.md: "Paths"; every other heading not read (about 105). The diff holds no shell, sed, git or `gh` code.
- code-check-r.md: no heading read (the diff holds no R code); about 130 not read.
- code-check-spatial.md: no heading read (no spatial code); about 100 not read.

What I checked by running things:
- `backlog_moves.sh` `list`, `next`, `lanes`, `prwaits` on the committed `planning/backlog.md`: every Moves row parses (seven cells), `next` gives `/planning-init #140`. `tick` for #130, #131 and #140 and `unwait` for PR #128 each work on a copy.
- `unplaced` with today's 33 open issues: #134, #137 and #139, as the Verified paragraph says (#137 and #139 left for the next pass).
- Issue and PR states through `gh`: #118, #129 and PR #138 closed; #128 and #136 open, closing #121 and #15, and both edit `research/lessons.md`; #140 open, and its body matches batch 19.
- Files: PR #138 edits three of batch 19's R files (`R/pk_effort_tally.R`, `R/pk_history_build.R`, `R/pk_history_times.R`). PR #128 edits `R/pk_history_times.R`, its test, `data-raw/recovery_mutate.R` and `NEWS.md`.
- Code at HEAD: `recovery_sources_none` and `records_steps` split batch 19's files as the paragraph says. `text_order()`, `text_rank()` and `records_unit_key()` exist where they are named, and `pk_events_group()` ranks its keys with `text_rank()`.
- `git diff --stat 76659e2 71545b9 -- R/ vignettes/` is empty. unmarked on CRAN is 1.5.2. The count of 32 checks out: 6 issues in batches, 21 singles, 3 umbrellas, 1 track and #134.
- I scanned the added diff lines, #140's body and `planning/backlog.md` with the public-scan terms, rebuilt from the source issue in the scratchpad (never in the repo). The only hit is finding 1.

## Findings

- **[severity: security]** planning/active/progress.md:25 and :29 (the `### Resume` block, with the same kind of path again in line 31's comment): the block names a home-directory path on the owner's machine, and line 31 names the checkout's sibling folder. The public-scan terms flag both lines (kind: login). `/planning-archive` moves this file into `planning/archive/`, which is committed to a public repository, and the repo's rule is no home path in the tree. Earlier archives were scrubbed of the same thing: #121's round 1 fixed "a home path in the resume block", and #127's archive reads "Repo: this repository's checkout". Reword the block the same way before the archive.
  - **Rule:** none (the repo's public-text rule in CLAUDE.md: no host, home path or client in the tree)

- **[severity: fragile]** planning/backlog.md:408-409, and the same sentence in #140's body ("After move 12 (merged in pull request #138), which edited three of the same files, and before move 13, which edits three."): move 13's count is wrong. Read beside "three of the same files" for move 12, "which edits three" means three of batch 19's files. Batch 17's Touches shares four of batch 19's R files: `R/pk_history_build.R`, `R/pk_effort_tally.R`, `R/pk_history_units.R` and `R/records-columns.R`. `backlog_moves.sh lanes` prints `CLASH 13 15` with all four, plus three tests, `data-raw/recovery_mutate.R` and `NEWS.md`. The one left out, `R/records-columns.R`, holds `records_unit_key()`, the shared unit key at the centre of batch 19. Move 15's plan, or move 13's merge of main, would read from this sentence that move 13 does not touch it. Order row 19 (line 160) says "edits three of the steps", which is right, because `records-columns.R` is not a step. The finding is only the batch text and #140's body. Plan review item 7 counted three before item 1 added `R/records-columns.R` to batch 19, and the count was never updated.
  - **Rule:** none

index, diff and changed files read from file
