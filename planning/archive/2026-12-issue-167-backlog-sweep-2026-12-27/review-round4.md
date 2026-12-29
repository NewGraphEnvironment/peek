# Review round 4, list A: every sentence added to the move order and to the issues (#167)

Read on 2026-12-29 at `4d51dff`, with `origin/main` at `9d79bf0`. No call to GitHub.

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: by index only (no heading's full text; the diff holds no R).
- code-check-shell.md: by index only (the diff holds no shell script).
- code-check-spatial.md: by index only (nothing spatial in the diff).
- code-check.md: its index; in full text "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "One fact derived twice" and "Documentation Staleness"; the start of "A guard's scope, escape hatches, and remedies". The other 8 H3s under Mechanisms were read by first sentence only.
- Index, diff and changed files read from file. Earlier rounds' review files were not opened as sources.

## Findings

- **[severity: fragile]** planning/backlog.md:308 (A051, batch 26's Order row; the same words in planning/active/backlog_edits.py) — "most branches add to `research/lessons.md`, and those that change a reader or a history step to `research/records.md`" is written over a set and is true of most of it, not all. Since `research/lessons.md` exists (2026-11-29), nine merged branches changed a reader or a history step for its own sake: #119, #124, #128, #150, #157, #158 and #163 changed `research/records.md`; #138 (text keys before a sort) and #144 (Latin-1 names in the history steps) changed `R/pk_history_build.R` and others and did not. This is text an earlier round's fix wrote, and it has the shape that fix was for. A session that uses it to decide which open branch clashes with move 21 names one that need not. Smallest fix: "most of those that change a reader or a history step to `research/records.md`".
  - **Rule:** none
- **[severity: fragile]** issue #170's head, and its copy at planning/active/task_plan.md under "The umbrella for move 20" (A122) — "values go on the wrong sites wherever a site had no visit" drops the condition #145 gives: only values the caller matches to its own table by row number go wrong. #145 says the fit gives each value's row in `fit$states$site$site`, and that adding `fitted$psi` as a column usually stops with an error. As written it reads as a defect in what the fit returns, on a public issue whose suggested remedy is help text alone. Smallest fix: "values matched to sites by row number go on the wrong ones where a site had no visit".
  - **Rule:** none

Checked and clean:

- **The script against the file.** `backlog_edits.py` run on a copy of origin's `planning/backlog.md`, with the stand-in replaced by #170, equals `planning/backlog.md` byte for byte; a second run refuses, exit 1.
- **#170's batch sections** equal the file's title, reason and text for batches 24 and 25.
- **Touches lines.** Batch 24: no file the work must edit is missing. `research/bayesian_alignment_removal.md` cites no line of the three files; `research/references.csv` is there for the line numbers its notes give; `research/references.md` is needed only if a citation is added, which the text says is not so. Batch 25: none missing; its removal row of `research/references.csv` that names a line names one above the edited sentence. Batch 26: none missing; `research/records.md`'s sections are named outside `planning/` only in the units log's README, and the topics of `research/lessons.md` only in `CLAUDE.md` and `research/README.md`.

## Every sentence, with its verdict

| ids | source read | verdict |
|---|---|---|
| A001 | the frozen set in findings.md (26 numbers), the move table (18 and 19 not ticked) | held |
| A002 | findings.md, "What was measured"; #166's body. The count of comments is findings.md's, not read again | held |
| A003 | `git diff --stat 4198f48 89a39d5` (nothing under `R/` or `vignettes/`), `DESCRIPTION`, #160's merge | held |
| A004 | #166's example run at `4d51dff`: p 0.02, the same chi-square and c-hat, 116 histories, 102 seen once | held |
| A005 to A006 | findings.md's table: seen once at least 0.82 at 10 visits and 0.3; c-hat 0.71 to 1.50; 0.00 to 503 | held |
| A007 | `recovery_code_digest()` of all five models on a copy, one line changed at a time: help none, note all five, each warning its own model | held |
| A008 | the pass of 2026-11-27 in backlog.md, the move table, both branches at origin (a plan, no code), #99, #137 and #145 | held |
| A009 | #160 (merged 2026-12-27); the plans on both branches, which name the two files | held |
| A010 to A011 | the singles list; the bodies of #27 and #28 (gates answered 2026-11-27) | held |
| A012 | first clause held: the first-user repo's issue 77 closed 2026-12-28 and names #166. The search of other repos | not re-read |
| A013 | unmarked's version on CRAN | not re-read |
| A014 | the conventions repo's length check run here: the same five files flagged, the same five counts; the pass before it for the last two | held |
| A015 to A016 | #167; the closed section | held |
| A017 to A018 | table cells | no claim |
| A019 | the four members of #170 | held |
| A020 to A025 | table cells | no claim |
| A026 | #132, batch 26 | held |
| A027 to A032 | table cells | no claim |
| A033 | the bodies of #145 and #166 | held |
| A034 | table cell | no claim |
| A035 | `recovery_sources`, the digests above | held |
| A036 | table cell | no claim |
| A037 | the line citations in the two alignment files; the digests above | held |
| A038 to A039 | table cells | no claim |
| A040 | the bodies of #99 and #137 | held |
| A041 | table cell | no claim |
| A042 | #99; the digest of the upper end's line in `R/pk_fit_removal.R` (removal's alone) | held |
| A043 | table cell | no claim |
| A044 | batch 25's files, none in `recovery_sources` | held |
| A045 to A046 | table cells | no claim |
| A047 | #132 | held |
| A048 to A050 | table cells | no claim |
| A051 | the files changed by each merge to `main` that touched a reader or a history step | false |
| A052 to A054 | headings and the carry line | no claim |
| A055 | the tree, `git grep` of each file's citations, the alignment check's anchors | held |
| A056 | label | no claim |
| A057 to A058 | `occupancy_core()`, `occupancy_states()`, `R/pk_fit_multiscale.R`; both fits run with sites left out; the test of a site with no visit, which holds only the size of `fitted$p` | held |
| A059 | label | no claim |
| A060 | `R/pk_diag_gof.R`, lines 12 to 15 | held |
| A061 to A063 | findings.md's table; #166 | held |
| A064 | instruction | no claim |
| A065 | `recovery_code_digest()` and the digests above | held |
| A066 | the digests; `fit$data$rows` read on a multi-scale fit, absent on an occupancy fit; #145 | held |
| A067 to A069 | `recovery_sources`; findings.md's table (seen once at least 0.70 at 10 visits; largest term 0.15 to 1 and up to 0.65) | held |
| A070 | the note's line in `R/pk_diag_gof.R`; the digests | held |
| A071 | #166; a warning added to the copy of `R/pk_fit_occupancy.R` changes occupancy's digest alone | held |
| A072 | `gof_statistic.pk_occupancy()` in `R/pk_fit_occupancy.R`; `CLAUDE.md` on `gof_sites` | held |
| A073 | the bodies of #38, #81, #107 and #139 | held |
| A074 | the line citations; `research/references.md`, row `gof_chat` | held |
| A075 | #81, option 2, which names the two help pages | held |
| A076 | the bodies of the six, read as the singles that edit these help pages or the alignment files | held |
| A077 to A081 | labels, headings and the carry line | no claim |
| A082 | the tree; `git grep` of each statement | held |
| A083 | `vignettes/removal.Rmd:527`, `research/recovery.md:1683` | held |
| A084 | #99's example run: 30 of 30 intervals of width 0, each at its catch | held |
| A085 | the guard above the sentence in `vignettes/removal.Rmd` | held |
| A086 | label | no claim |
| A087 | `research/boundary.md`, lines 76 and 81 | held |
| A088 | `CLAUDE.md:322`; `research/dependencies.md`, lines 13 and 289 to 291; `DESCRIPTION`; #29 | held |
| A089 | instruction | no claim |
| A090 | #29's plan | held |
| A091 | #99; the digest of `R/pk_fit_removal.R`'s upper end | held |
| A092 to A096 | labels, headings and the carry line | no claim |
| A097 | the tree; `git grep` of the two files' names and sections | held |
| A098 | label | no claim |
| A099 | length check (limit 3,000) | held |
| A100 to A102 | instructions | no claim |
| A103 | `CLAUDE.md`, "What each branch learned"; `research/README.md`, its row | held |
| A104 to A105 | the test in `tests/testthat/test-pk_records_check.R`; the row `rec-meaning` of `data-raw/recovery_mutate.R` | held |
| A106 | `data-raw/logs/history_units_measure/README.md` | held |
| A107 | the plans of moves 18 and 19 on their branches | held |
| A108 | `recovery_sources` lists neither file | held |
| A109 | #132 asks no question | held |
| A110 to A111 | labels | no claim |
| A112 to A114 | #65; `research/recovery.md`'s sentence of #99 | held |
| A115 to A116 | #81 | held |
| A117 to A118 | #97; the first-user repo's issue 6 (closed 2026-12-24, its title) | held |
| A119 to A120 | #160 and #151 (both closed 2026-12-27) | held |
| A121 | #145, #166, #99, #137 | held |
| A122 | #145 | false |
| A123 | batches 24 and 25 compared by script | held |
| A124 to A125 | instructions | no claim |
| A126 | move 20's row | held |
| A127 to A130 | the four issues' titles, compared by script | held |
| A131 to A134 | findings.md's table | held |
| A135 | `recovery_sources`; the digests above | held |
| A136 | move 21's row and batch 26 | held |
| A137 | the plans of moves 18 and 19 on their branches | held |
| A138 | length check; neither file changed since `89a39d5` | held |
| A139 | `research/recovery.md:1683`, in "Removal" | held |
| A140 | batch 25; `research/dependencies.md` | held |

140 ids: 85 held, 2 false, 51 no claim, 2 not re-read (A012 in its second half only); covered once each, by script.
