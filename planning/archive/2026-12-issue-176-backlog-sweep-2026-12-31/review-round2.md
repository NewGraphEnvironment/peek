## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: 15 headings read, the prose of the 14 under Mechanisms and "Documentation Staleness"; 24 not read.
- `code-check-shell.md`: 2 headings read, each in part ("`gh` CLI" and "Git plumbing calls whose default answers a
  different question"); 77 not read.
- `code-check-r.md`: 0 headings read, 142 not: the diff holds no R.
- `code-check-spatial.md`: 0 headings read, 103 not: the diff holds nothing spatial.

index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/backlog.md:780 and 830 (batches 27 and 29, moves 22 and 24) — both `**Touches:**` lines name the
  dependency survey's files for a new suggested package (readxl, xml2) and leave out `data-raw/dependencies_tables.py`, which
  has to change with them. That script writes the tables of `research/dependencies.md` and holds a verdict for each package by
  hand (`VERDICT`, line 28): it stops when a row of `research/dependencies.csv` has none. Shown on a copy, with one readxl row
  added to the CSV: `verdicts out of step with the CSV: missing ['readxl'], extra []`, exit 1, no table written. `knowledge`
  got its line there the same way when it was measured (pull request #136). So a build that keeps to the line cannot finish the
  survey step, and the clash check does not show that moves 22 and 24, which nothing orders, both edit that list. Both batches
  need the file under the suggested answer to the workbook question, and batch 29 for xml2 as well. The same two lines are in
  `planning/active/backlog_edits.py` (59 and 109). Not one of round 1's edits.
  - **Rule:** code-check.md "One fact derived twice"
- **[severity: fragile]** planning/active/task_plan.md:104-108 (round 1's fix 5) — "Each move edits its own line there" is not so
  of `CLAUDE.md`. The readers are named in one sentence (lines 119 and 120: "The first reader is ... the second is ...", and
  again at 50 to 53), which moves 22, 24 and 27 each add to; the models the alignment check covers are one sentence (lines 279 and
  280), which moves 28 and 29 each add to. 27 waits on 22 and 29 on 28, but 22 and 24 are unordered, so whichever merges second
  meets a conflict there that this list says cannot happen, and `lanes` leaves index files out by name, so nothing else shows it.
  The list also still leaves out files that `lanes` prints as shared: `NAMESPACE` and `data-raw/logs/recovery_run/` (22, 24, 27)
  and `DESCRIPTION` (22, 24), though line 219 says the lanes print "the clashes above". No wait changes.
  - **Rule:** code-check.md "One fact derived twice"

## Checked and held

| claim | source |
|---|---|
| the edit script over `origin/main`'s file, stand-in replaced by #177, equals `planning/backlog.md` | run on a copy, compared byte for byte |
| fix 1: 19 open issues, #9 a track, 17 singles, #176 this pass's own | the 17 Singles lines of `origin/main`'s file; GitHub's open issues |
| fix 2: #139's ways and costs, in the paragraph, the Singles line and `task_plan.md` | #139's body, "What each costs" |
| fix 2: #97 and #107 wait on an answer, a yes is runs of its own | both bodies. #107's names no new recovery design, only choices about the check; not raised, since it stays a single either way |
| fix 3: the family is defined as files on disk in four files and no other | searched: `CLAUDE.md:98` and `331`, `_pkgdown.yml:8`, `R/records-columns.R:124`, `research/boundary.md:15` |
| fix 4: every tracked file that names `research/recovery.md` is on batch 31's line, but the ones left on purpose | searched outside `planning/`: 10 test files, 4 under `R/`, 3 scripts, `CLAUDE.md`, 9 notes, 2 log READMEs; `data-raw/recovery_run.R` and the other log READMEs left out |
| fix 4: some of those comments name it as the file with the tables or the long run | `R/recovery-multiscale.R:37`; eight recovery test files |
| the Moves, Order, batch, `task_plan.md` and issue body copies of each wait, count, gate and model | compared row by row; the member and model checks agree |
| batch 30 in the file, in #177's body and in `task_plan.md` | the section is held whole by both |
| no reader move but 27 needs `_pkgdown.yml` | it selects `starts_with("pk_records_")` |
| `records_readers` and its mutation row both change with a reader | `R/records-columns.R:130`; `data-raw/recovery_mutate.R:5477`; both files on the lines of 27, 29 and 32 |
| tests that pick array cells by label are in one file; the pool's test holds with an added attribute | `tests/testthat/test-pk_history_build.R`; `put_together()` in `tests/testthat/test-pk_records_pool.R` assigns with `out[]` |
| `R/pk_history_build.R` and the readers are in no model's sources | `R/recovery.R`, `recovery_sources_none`; `R/records-columns.R` |
| what the notes say of unbuilt readers, and the page's "two sources" | `vignettes/peek.Rmd:240-243`; `research/public.md:23`; `research/boundary.md:85`, `92`; `research/records.md:11` |
| `research/records.md` has the weir's hours, nothing of baited video or the underwater camera | its section headings, and a search |
| no gate option is one the code already takes | `inst/extdata/`, `DESCRIPTION`, both help pages, the check's five CSVs |
| `long_weak` is 60, 12, 0.5, 0.15; five help pages read `records_example.rds` | the design's facts, loaded; `man/` |
| a help line moves rows of the references record too | its notes on `R/pk_diag_gof.R` and `R/pk_fit_multiscale.R` cite lines; move 20, which added help lines, changed 6 of its rows |
| 2% and 4.5% | `research/recovery_gof.csv`, lines 9 and 7 |
| the article says it, neither help page does | `vignettes/multiscale.Rmd`, "What does the goodness-of-fit check see?"; both help blocks |
| six rows outside the books; the first of #83's in multi-scale's file too | the pattern's table; `research/bayesian_alignment_multiscale.md:227` |
| the planted-defects script needs no edit for a new model or a changed verdict | it reads `models` and each entry's pins from the check |
| four sections headed "Each guard shown red"; two log READMEs cite sections by heading | `research/recovery.md`; the READMEs |
| section lengths, and the four files the research check flags | counted: 12,420, 7,965, 7,612, 3,614, 3,296; the check run: 24,282, 4,838, 3,221, 3,069, and 2,999 for the lessons |
| what `lanes` prints against `task_plan.md`, but for the second finding | run; two pairs ordered, three free |
| private text in the added lines | none found: home paths, host names, private repository names |
| not re-derived: the counts in the published fish files, CRAN's and crate's releases, the article's 68%, 72% and 78% | taken from round 1 and `findings.md` |
