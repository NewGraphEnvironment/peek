## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: 16 headings read, the prose of the 14 under Mechanisms plus "Do not edit files a long test run is
  reading" and "Documentation Staleness"; 23 not read.
- `code-check-shell.md`: 4 headings read ("`gh` CLI" and "Git plumbing calls whose default answers a different question",
  each but its last lines; "A failed `git fetch` leaves the comparison you make next reading stale refs"; "`gh api` prints an
  HTTP error's body on stdout and exits 1, ignoring `--jq`"); 75 not read.
- `code-check-r.md`: 0 headings read, 142 not: the diff holds no R.
- `code-check-spatial.md`: 0 headings read, 103 not: the diff holds nothing spatial.

index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/backlog.md:878 and 886 (batch 31, move 26) — the batch says that comments under `R/`,
  `tests/` and `data-raw/` that name `research/recovery.md` are edited, and its `**Touches:**` line lists none of those
  files but `data-raw/recovery_tables.R`. With the suggested split, these comments go stale: `R/recovery-multiscale.R:37`
  ("has the tables"); "has the 2,000-replicate run" in the eight files `tests/testthat/test-recovery-occupancy.R`,
  `-occupancy-hard.R`, `-multiscale.R`, `-multiscale-hard.R`, `-removal.R`, `-overlap.R`, `-overlap-hard.R` and
  `-richness.R`; `data-raw/multiscale_starts.R:2` ("the counts ... quote"); and `data-raw/recovery_mutate.R:27` (where the
  reasons are). Others name the file for a fact that moves to a model's file: `R/pk_fit_multiscale.R:753`,
  `R/pk_fit_occupancy.R:573`, `R/recovery.R:244` and `329`, `tests/testthat/test-pk_fit_overlap.R:168`. The clash check
  reads only the Touches line, so it cannot see that move 26 shares `data-raw/recovery_mutate.R` with moves 22, 24 and 27,
  or `R/pk_fit_multiscale.R` with move 25, whose anchors rest on that file's lines. Name the files on the line.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** planning/backlog.md:246-247 (Verified paragraph) — "#97, #107 and #139 each wait on the owner's
  answer, where a yes is a design and logged runs of its own" is false of #139 as this same file has it: line 957 says a
  helper in a file of its own, or help text alone, "costs none", and that a coded refusal needs a logged run but no design.
  Only the term in the fit costs both. A reader of the paragraph would hold #139 back for a cost two of its options do not
  have. `planning/active/task_plan.md` repeats the sentence under "Decided at the gate" ("a yes to any is a design and
  logged runs of its own").
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** planning/backlog.md:787-789 (batch 27) — a reader that takes a table already read "changes that
  definition, in `CLAUDE.md`, `_pkgdown.yml` and `R/records-columns.R`" leaves out `research/boundary.md:15` ("**In:** files on
  disk"), the file `CLAUDE.md` says every new function is checked against. It is not on batch 27's Touches line either. If
  the owner picks the third option, a build that follows the list leaves the boundary contradicting the reader. The
  suggested option does not meet this.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** planning/backlog.md:234 (Verified paragraph) — "This file already placed them all: ... this pass's
  own by its number" is not so: `origin/main`'s copy of the file holds no `#176`, and `planning/active/findings.md:15` says
  "Unplaced issues: none but #176, this pass". The file had placed 18 of the 19 (#9 as a track, 17 as singles); this
  paragraph is what names the nineteenth.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** planning/active/task_plan.md:90-108 and 215 — "The lanes the pass makes" leaves out two shared
  files, and line 215 says the lanes print "the clashes above". By the Touches lines, `CLAUDE.md` is shared by moves 22, 24,
  26, 27, 28 and 29, and `research/README.md` by 26, 28 and 29. The first is the widest clash after the alignment logs, and
  the list names it nowhere. No wait changes.
  - **Rule:** code-check.md "One fact derived twice"

## Checked and held

| claim | source |
|---|---|
| the edit script over `origin/main`'s file, stand-in replaced by #177, equals `planning/backlog.md` | run on a copy, compared byte for byte |
| batch 30 in the file, in #177's body and in `task_plan.md` | the section is held whole by both; the umbrella check prints nothing |
| every existing path on the eight Touches lines is tracked, every "a new" one absent | each path tested |
| 19 open issues, 9 batched, 8 singles, 1 track, this pass; #177 filed since | GitHub's open issues |
| moves 18 to 21 merged as #173, #172, #175, #174; 0.11.1 | Moves rows; `DESCRIPTION` |
| the moves' waits (27 on 22, 29 on 28) in Moves, Order, batch, `task_plan.md` and the members' bodies | all agree; each member's body names its move and batch |
| 30 x 120 x 360, and 30 x 4 x 3 | run |
| 2,520 rows of 2021-02-21 to 02-27, of 89,280 | the published file, counted |
| 68%, 72%, 78% | the article's survey run: 0.683, 0.725, 0.783 |
| `records_example.rds`: 12 by 4, interval 0% to 100%, five help pages | run (0.0006 to 1.0000); `man/` |
| `long_weak` is 60, 12, 0.5, 0.15 | `R/recovery-occupancy.R:78` |
| readers and `R/pk_history_build.R` in no model's recovery sources | `R/recovery.R:273-303`, `R/records-columns.R:123-131` |
| a comment or help line moves no digest | `R/recovery.R`, `recovery_code_digest()` parses and deparses |
| tests pick array cells by label | `tests/testthat/test-pk_history_build.R:312` |
| no package that reads a workbook or XML | `DESCRIPTION` |
| the workbook, CSV and Darwin Core source formats | the published files' names |
| what `peek.Rmd`, `public.md` and `boundary.md` say of unbuilt readers | `vignettes/peek.Rmd:240-243`; `research/public.md:23`; `research/boundary.md:85`, `92` |
| `records.md` has the weir's hours, and no baited video or underwater camera | searched as baited, BRUV, underwater, video |
| 2% and 4.5% | `research/recovery_gof.csv`, `theta_differs` and `holds` |
| the article says it, neither help page does | `vignettes/multiscale.Rmd:1400`; both help blocks read whole |
| the lines cited are in the pattern's and multi-scale's files, not removal's | the rows' `file:line` cells |
| six rows outside the books; two are #83's, the first in multi-scale's file too | the pattern's table; `research/references.md:140`; `research/bayesian_alignment_multiscale.md:227` |
| the check pins quotes and pages, reads five CSVs, holds three models | `data-raw/bayesian_alignment_check.R`; `-model.R:249` |
| 24,282, 4,838, 3,221, 3,069 and 2,999 words | the research check, run |
| 12,400, 8,000, 7,600, 3,600 and 3,300 words by section | counted: 12,420, 7,965, 7,612, 3,614, 3,296 |
| four sections headed "Each guard shown red" | `research/recovery.md:525`, `1788`, `2059`, `2453` |
| two log READMEs cite sections by heading, the others only the file | all ten that name the file read |
| `recovery_run.R` names the notes in a printed string | `data-raw/recovery_run.R:77` |
| unmarked 1.5.2; crate's issue 73 open; 0.28.0 as read on 2026-12-30 | CRAN; GitHub (0.29.0 came out on 2026-12-31 UTC, with no such schema in its notes) |
| private text in the added lines | none found: home paths, host names, private repository names |
