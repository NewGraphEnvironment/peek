## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: 15 headings read, the prose of the 14 under Mechanisms (tables and evidence blocks skipped) and
  "Documentation Staleness"; 24 not read.
- `code-check-shell.md`: 2 headings read, each in part ("`gh` CLI" and "Git plumbing calls whose default answers a
  different question"); 77 not read.
- `code-check-r.md`: 0 headings read, 142 not: the diff holds no R.
- `code-check-spatial.md`: 0 headings read, 103 not: the diff holds nothing spatial.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/active/task_plan.md:103 (Orders outside the moves) — "These singles would edit a file of a
  new move, and each waits on an answer" is wrong in two ways. The list leaves out #51, whose body has it add a test's name to
  rows of `data-raw/recovery_mutate.R` (moves 22, 24, 26 and 27) and take that test off the list of exceptions in
  `research/recovery.md`, the list move 26 turns into one. And neither #51 nor #29, which is listed, waits on an answer: by
  "The singles that stay" in the same file, #51 waits on an unmarked release and #29 on a schema in crate. That the moves go
  first still holds, and no wait, count or batch in `planning/backlog.md` changes. Not an edit of an earlier round.
  - **Rule:** code-check.md "One fact derived twice"

No finding in `planning/backlog.md`. Noted there and not raised, since a build loses nothing by them: sentences 96, 103 and
121 below.

## The set

Taken by script: the 2026-12-30 paragraph, Moves rows 22 to 29, Order rows 27 to 34, batch sections 27 to 34 without their
`**Touches:**` lines, the #29 single, and all of `task_plan.md`, split at the end of a sentence, a list item or a ` · `.
Size: 258 pieces, each with a verdict; neighbours with one verdict and one source share a row, which quotes the first.
V is the Verified paragraph, M a Moves row, O an Order row, B a batch, S the single, "plan" a section of `task_plan.md`.

One is false, and it is the finding. Re-derived here from outside the tree: the weir's counts, the source formats, CRAN's
unmarked, crate's issue and releases. Not re-derived: the comparison counts in #27's body, which the file does not repeat, and
the sweep's own process steps. Private text in the added lines: none found (home paths, host names, private repository names;
the one bare name that may stand in `planning/` occurs once, in the resume block).

| # | where | starts | verdict | source |
|---|---|---|---|---|
| 1 | V | **Verified:** 2026-12-30 against 19 open issues, no move open | held | 19 issues in the frozen set; Moves rows 1 to 21 ticked on `origin/main` |
| 2 | V | **Produced by:** a read of every open issue's body and comments. | held | a process record; the bodies and #107's one comment read here say what the paragraph says of them |
| 3-4 | V | This file already placed all of them but this pass's own: | held | `origin/main`'s Singles lines, listed: 27, 28, 104, 29, 5, 4, 38, 47, 51, 65, 56, 80, 83, 81, 107, 97, 139 (17); #9 a track; #176 absent |
| 5 | V | probed against `origin/main` `d5d6356` (peek 0.11.1), after moves ... | held | `DESCRIPTION` 0.11.1; Moves rows 18 to 21; the four pull requests' merge times, 12-29 to 12-31 |
| 6 | V | nine singles leave for moves: each waits on nothing outside this ... | held | nine members: 27, 28, 47, 56, 65, 80, 81, 83, 104; each body read |
| 7 | V | #27 and #28 had their gates answered on 2026-11-27. | held | both bodies, 'Decided at this issue's gate (owner, 2026-11-27)' |
| 8 | V | #104 follows #27's reader. | held | #104: 'built on #27's long reader once that exists' |
| 9 | V | #65 waited on move 20, merged. | held | row 20 ticked; no body names move 20 now |
| 10 | V | #47, #81 and #83 each need an answer from the owner, and each has ... | held | #47 by a file under `inst/extdata/`; #81 by a help line (digest leaves comments out); #83 by an edit of notes |
| 11 | V | #56 and #80 leave the singles for a move each, 28 and 29, one ... | held | #176's body, both the question and the answer; Moves rows 28 and 29 |
| 12 | V | #27's premise holds: 30 sites of 4 samples and 3 PCRs, every id ... | held | run: 30 x 120 x 360 and 30 x 4 x 3 |
| 13 | V | #28's holds: its file of weir counts has 2,520 rows dated ... | held | the published file counted: 89,280 rows, 2,520 on the seven dates |
| 14 | V | #47's holds: deer photographed at 68% of sites, fitted at 72%, ... | held | the article's code run: 0.683, 0.725, 0.783 |
| 15 | V | #81's holds: neither help page names DNA that is likelier in some ... | held | both help blocks read whole; the nearest lines name occupancy, replicates and removal |
| 16 | V | the other singles stay, each for the reason it gives: unmarked ... | held | CRAN's DESCRIPTION for unmarked reads 1.5.2; crate's issue 73 is open |
| 17 | V | #4 and #5 each have a stem to ask the owner for; | held | #4 and #5, 'plan gate'; `research/boundary.md`, questions 3 and 4 |
| 18 | V | #38 is a single by the owner's word (2026-11-26); | held | `origin/main`'s Singles line for #38 |
| 19 | V | #97 and #107 each wait on the owner's answer, where a yes is a ... | held | #97 'Proposed Solution', #107 'To settle', #139 'What each costs' |
| 20 | V | the research check flagged `research/recovery.md` (24,282 words, ... | held | the research check run: 24,282, 4,838, 3,221, 3,069, and no other flag; earlier paragraphs carry 4,838 and 3,221 and never this file; 2,977 at move 21's merge, 3,069 at move 20's |
| 21-22 | V | no closure proposed | held | no closure in the file; #176 |
| 23-30 | M22 | / - [ ] 22 / #27 / 27: the eDNA readers (1 issue) / open / A / — / ... | held | state, lane, waits, model and count agree with the Order row, the section, `task_plan.md` and the member's last line; `members`, `free` and `list` run |
| 31 | O27 | / 27 / #27 / the eDNA readers: #27 / 1 / the two readers' names; ... | held | #27's four decisions leave the names and the input open |
| 32 | O28 | / 28 / #47 / Get started, built around what a survey missed: #47 / ... | held | no option but the body's second needs `R/` |
| 33 | O29 | / 29 / #28 / the fish camera readers: #28 / 1 / the three readers' ... | held | #28's two decisions leave these open; the workbook is an `.xlsx` |
| 34 | O30 | / 30 / #177 / two questions the reads left: #81, #83 / 2 / #81: a ... | held | #81's options 2 and 1; #83's two rows |
| 35 | O31 | / 31 / #65 / the recovery notes, cut to what holds: #65 / 1 / a ... | held | 24,282 is the largest flagged; five model sections |
| 36 | O32 | / 32 / #104 / a digital PCR laboratory's results: #104 / 1 / the ... | held | #104 |
| 37 | O33 | / 33 / #56 / activity overlap against the two books: #56 / 1 / — / ... | held | #56, 'Its own pull request' (2026-11-25); #176 for 2026-11-26 |
| 38 | O34 | / 34 / #80 / richness against the two books: #80 / 1 / — / likely ... | held | #176's body |
| 39 | B27 | - [ ] Carried by move 22, #27 | held | carry lines agree with Moves rows 22 to 29 |
| 40 | B27 | #27: a long reader (one row per PCR, its columns named by ... | held | #27, decisions 1 and 3 |
| 41-42 | B27 | The file names above are free to change. | held | counts re-taken: six things in 27, five in 29, four in 31 |
| 43 | B27 | The array's dimension names change, and tests in ... | held | `tests/testthat/test-pk_history_build.R`, `h["a", "s1", ]` and `dimnames(h)` |
| 44 | B27 | The goby survey is an Excel file, and `DESCRIPTION` lists no ... | held | the goby files are `.xls` and `.xlsx`; `DESCRIPTION`; readxl is in no row of the survey |
| 45 | B27 | The family is defined as reading files on disk, and both readers ... | held | `CLAUDE.md:98` and `331`, `_pkgdown.yml:8`, `R/records-columns.R:124`, `research/boundary.md:15`; no other file says it; `pk_records_fdis()` and `pk_records_wi()` check paths |
| 46 | B27 | The counts #27 names are compared by a script on the published ... | held | #27's Plan, step 3; `data-raw/records_fdis_compare.R`; no such file in the tree |
| 47 | B27 | And `vignettes/peek.Rmd` says eDNA results have no reader yet and ... | held | `vignettes/peek.Rmd:242`; `research/public.md:23` |
| 48 | B27 | `research/lessons.md` is a word under the research check's 3,000, ... | held | the research check: 2,999 |
| 49 | B27 | If the move is more than one pull request, the long reader goes ... | held | #104; batch 32 |
| 50 | B27 | A new reader is listed in `records_readers` ... | held | `records_readers`, `recovery_sources_none` and `recovery_sources`, read |
| 51 | B27 | **Gate:** the two readers' names, and what a reader takes: a path, ... | held | three options, none built or ruled out; both built readers take a path |
| 52-53 | B27 | Members: | held | members agree with the `members` listing |
| 54 | B28 | - [ ] Carried by move 23, #47 | held | carry lines agree with Moves rows 22 to 29 |
| 55 | B28 | #47: the first page opens with the share of sites where the ... | held | #47, 'Proposed Solution' |
| 56 | B28 | Its body has four ways for the reader to get the records. | held | #47 lists four ways, numbered; none is a plain file under `inst/extdata/` |
| 57 | B28 | There is a fifth: a file under `inst/extdata/` read in one line, ... | held | `man/`: records check, events, effort, history build, history days (5) |
| 58 | B28 | That file is too small to use here: 12 sites and 4 weeks, on which ... | held | run: 12 sites by 4 visits; 0.0006 to 1.000 for the deer |
| 59 | B28 | A second one, drawn by a script in `data-raw/` from the facts of ... | held | `R/recovery-occupancy.R:78`; `pkgdown` selects help topics, and a file has none |
| 60 | B28 | The design is chosen before its result is seen, never the seed. | held | #47 |
| 61 | B28 | Batches 27, 29 and 32 change what the page's last section says ... | held | `vignettes/peek.Rmd`, 'What does it not do?' |
| 62 | B28 | With the suggested answer no file under `R/` changes, so there is ... | held | #47, ways 1 and 2 |
| 63 | B28 | **Gate:** how a reader gets the table: a second file under ... | held | #47 lists four ways, numbered; none is a plain file under `inst/extdata/` |
| 64-65 | B28 | Members: | held | members agree with the `members` listing |
| 66 | B29 | - [ ] Carried by move 24, #28 | held | carry lines agree with Moves rows 22 to 29 |
| 67 | B29 | #28: a reader of Darwin Core archives, which takes both ... | held | #28, decision 1 |
| 68-69 | B29 | The file names above are free to change. | held | counts re-taken: six things in 27, five in 29, four in 31 |
| 70 | B29 | `research/records.md` says how the weir's hours fill the table and ... | held | `research/records.md:198-211`; searched as bait, BRUV, video, underwater, camera with fish: only the weir |
| 71 | B29 | The underwater camera's data are an Excel workbook, so batch 27's ... | held | the published workbook; the gate line agrees |
| 72 | B29 | A Darwin Core archive names its columns in an XML file, and ... | held | both archives hold `meta.xml` and text files with a header row; `DESCRIPTION` |
| 73 | B29 | The 2,520 rows dated 2021-02-21 to 02-27 are left out and named in ... | held | #28, decision 2 |
| 74 | B29 | And `research/boundary.md` and `research/public.md` say the ... | held | `research/boundary.md:85`, `92`; `research/public.md:23`; `vignettes/peek.Rmd:240`, 'two sources' |
| 75 | B29 | Three readers may be more than one pull request holds: the plan ... | held | the file's own rule for a split |
| 76 | B29 | Readers are in `records_readers`, outside every model's digest, so ... | held | `records_readers`, `recovery_sources_none` and `recovery_sources`, read |
| 77 | B29 | **Gate:** the three readers' names; whether xml2 joins `Suggests`; ... | held | three options open; none in the code |
| 78-79 | B29 | Members: | held | members agree with the `members` listing |
| 80 | B30 | - [ ] Carried by move 25, #177 | held | carry lines agree with Moves rows 22 to 29 |
| 81 | B30 | #81: multi-scale's goodness-of-fit check does not see DNA that is ... | held | `research/recovery_gof.csv`, multiscale: 0.02 and 0.045, 200 surveys each |
| 82 | B30 | The article says so and the two help pages do not. | held | `vignettes/multiscale.Rmd:1398-1399`; both help blocks |
| 83 | B30 | #83: two rows of the pattern's file, a false detection and a run ... | held | the rows `bar_refuses` and `no_false_positive`; multi-scale's file has the second name only |
| 84 | B30 | A help line moves no model's digest, so the suggested answer costs ... | held | `recovery_code_digest()` parses and deparses, and its test holds it; anchors on both files in the two notes; line numbers in the record's notes |
| 85 | B30 | `research/references.md` counts six rows as outside the books, ... | held | `research/references.md:140`; six rows counted in the pattern's table |
| 86 | B30 | A new page or quote changes the counts the check pins for each file. | held | `n_quotes` and `n_pages`, one pair an entry |
| 87 | B30 | #83 reads each passage on its printed page before its verdict is ... | held | #83, 'with the page open' |
| 88 | B30 | The reads of #56 and #80 meet the same question, a rule fixed ... | held | #56 (the smoothing's rule), #80 (the range's rule), #83 (p. 555) |
| 89 | B30 | **Gate:** for #81, a sentence in `?pk_diag_gof` and ... | held | #81's two options; the per-model statistic sits in multi-scale's own sources since #109 |
| 90 | B30 | For #83, the verdict of each row, from the options in its body, ... | held | #83: three options for one row, two for the other; none taken by the code |
| 91-92 | B30 | Members: | held | members agree with the `members` listing |
| 93 | B31 | - [ ] Carried by move 26, #65 | held | carry lines agree with Moves rows 22 to 29 |
| 94-95 | B31 | #65: | held | the research check; its limit is 3,000 |
| 96 | B31 | Counted with its tables, the occupancy section is about 12,400 ... | held, with a limit | counted with tables: 12,420, 7,965, 7,612, 3,614, 3,296. By the check's own count, without tables: 7,823, 5,317, 4,940, 2,308, 2,108, so removal and overlap would fit as they stand. #65 orders the cut in every section, so the instruction is right |
| 97-98 | B31 | The new files above are the suggested answer's, beside the CSVs of ... | held | counts re-taken: six things in 27, five in 29, four in 31 |
| 99 | B31 | `data-raw/recovery_tables.R` writes the tables between markers in ... | held | `data-raw/recovery_tables.R:7`, `25`, `367-375` |
| 100 | B31 | `CLAUDE.md`, the notes and the two log READMEs above cite sections ... | held | `CLAUDE.md:198`; six notes; the READMEs of `multiscale_samples` and `multiscale_starts` |
| 101 | B31 | Comments in the files above under `R/`, `tests/` and `data-raw/` ... | held | 19 comment lines outside the logged run (11 in tests, 5 under `R/`, 3 in scripts), all in the files named; the digest test plants a comment and it does not move |
| 102 | B31 | `data-raw/recovery_run.R` names it in a string it prints, which is ... | held | `data-raw/recovery_run.R:77`, inside `cat()`; the script is in all five source lists |
| 103 | B31 | And the tests no mutation row turned red, each with its reason, ... | held | headings at lines 525, 1788, 2059, 2453 (multi-scale's tests are in the first); the reason for the 23-sample test is also given at 990-994; the script names the file, not the section |
| 104 | B31 | Prose only, so no logged run. | held | no code of a digest in the batch; the script's own file is left |
| 105 | B31 | **Done when:** no reason, verdict or table a reader is sent to is ... | instruction |  |
| 106 | B31 | **Gate:** a file per model, with `research/recovery.md` as the ... | held | #65's two options |
| 107-108 | B31 | Members: | held | members agree with the `members` listing |
| 109 | B32 | - [ ] Carried by move 27, #104 | held | carry lines agree with Moves rows 22 to 29 |
| 110 | B32 | #104: one row per well, with a retest or a cleaned rerun kept and ... | held | #104, its four bullets |
| 111 | B32 | It is built on batch 27's long reader and takes its input the same ... | held | #104; Moves row 27 |
| 112 | B32 | The file name above is free to change. | held | counts re-taken: six things in 27, five in 29, four in 31 |
| 113 | B32 | Tested on rows made up in the export's shape; the comparison with ... | held | #104, last paragraph of its solution |
| 114 | B32 | The help says that the goodness-of-fit check cannot simulate a ... | held | #104; #38, batches at a laboratory |
| 115 | B32 | A reader is outside every model's digest, so no logged run. | held | `records_readers`, `recovery_sources_none` and `recovery_sources`, read |
| 116 | B32 | **Gate:** the reader's name, how the user states the threshold, ... | held | open in #104 |
| 117-118 | B32 | Members: | held | members agree with the `members` listing |
| 119 | B33 | - [ ] Carried by move 28, #56 | held | carry lines agree with Moves rows 22 to 29 |
| 120 | B33 | #56: a row and a verdict for every choice in `pk_fit_overlap()` ... | held | #56; `models` holds the three |
| 121 | B33 | The check takes its numbers from five CSVs, and overlap's ... | held | `csvs` in the check's body holds five; `recovery_smoothing.csv` and `recovery_interval.csv` are not among them. Neither has the `model` column that script filters on, so naming them there is not enough by itself |
| 122 | B33 | It starts from what the review of removal's read found, as #56 says. | held | #56, its last decision; that archive's README exists |
| 123 | B33 | The check reads the two books' PDFs, so it runs on a machine that ... | held | the check's `books` and INPUT lines |
| 124 | B33 | A row whose verdict is that something should change is filed as an ... | held | #97 was filed by removal's read, as its body says |
| 125 | B33 | The new file stays under the research check's 3,000 words where it ... | held | the research check: 3,221 |
| 126 | B33 | No gate. | held | neither body leaves a question for the owner |
| 127-128 | B33 | Members: | held | members agree with the `members` listing |
| 129 | B34 | - [ ] Carried by move 29, #80 | held | carry lines agree with Moves rows 22 to 29 |
| 130 | B34 | #80: the same read for `pk_fit_richness()` and ... | held | five `pk_fit_*()`; three read, overlap first |
| 131 | B34 | It follows batch 33, one read after the other (owner, 2026-11-26), ... | held | #176's body |
| 132 | B34 | The check's entry, the file's length and what is done with a row ... | held | batch 33, sentences 120, 121, 124, 125 |
| 133 | B34 | No gate. | held | neither body leaves a question for the owner |
| 134-135 | B34 | Members: | held | members agree with the `members` listing |
| 136 | S29 | - #29: the record schema registered in crate, with a crate upgrade ... | held | crate's issue 73 open; the trees of 0.28.0 and 0.29.0 (out since) hold no schema for detections |
| 137-142 | plan: Task: Backlog sweep 20 | **If we do it:** this repo's `planning/backlog.md` places every ... | held | #176's body |
| 143 | plan: Task: Backlog sweep 20 | Sweep: 8 moves, 8 batches, 0 closures, 19/19 placed | held | 8 rows, 8 sections, 9 members, 8 singles |
| 144-145 | plan: Decided at the gate | Explored and drafted on 2026-12-30 (31 in UTC) in a session a ... | held | the process record; #176's 'Open at park' |
| 146-147 | plan: Decided at the gate | - Every earlier move is ticked and every open issue was placed, so ... | held | as 3, 4 and 6 |
| 148 | plan: Decided at the gate | - Seven of the eight moves are one issue each, with the issue as ... | held | the `members` listing: only #177 has two |
| 149 | plan: Decided at the gate | - #81 and #83 share a move: both turn on the same two alignment ... | held | as 34 |
| 150-152 | plan: Decided at the gate | - #104 waits on move 22, since it is built on that move's long reader. | held | Moves column `waits on`; `lanes` run |
| 153 | plan: Decided at the gate | - #38 stays a single on the owner's word (2026-11-26). | held | as 18 |
| 154 | plan: Decided at the gate | The Plan review found that the first draft made moves of #56 and ... | held | `review-plan.md`, B1 |
| 155-156 | plan: Decided at the gate | - #97 and #107 stay singles: a yes to either is a design and ... | held | as 19; the two copies agree |
| 157-158 | plan: Decided at the gate | - `research/lessons_results.md` is 69 words over the research ... | held | as 20 |
| 159-162 | plan: Decided at the gate | - The report counts 0 closures. | held | the process record; #176's 'Open at park' |
| 163-164 | plan: Decided at the gate | (a), yes** (the owner's answer at the plan gate, 2026-12-31, in ... | held | #176, 'Answered at the plan gate' |
| 165 | plan: Decided at the gate | The counts are 8 moves, 8 batches, 9 batched, 8 singles. | held | 8 rows, 8 sections, 9 members, 8 singles |
| 166 | plan: Proposed closures | None. unmarked 1.5.2 is still CRAN's latest (#51), and no open ... | held | as 16; the bodies of all 17 working issues read, each with work open |
| 167-190 | plan: The moves and their ba | - **Move 22, umbrella #27**, batch 27, the eDNA readers. | held | each number, batch, model, gate and wait against the Moves and Order rows |
| 191 | plan: The moves and their ba | **Moves 22 to 26 can start once this merges**, and 28. | held | `free` lists 22 to 26 and 28 |
| 192 | plan: Ranked top three | 1. | no claim |  |
| 193 | plan: Ranked top three | Move 22 (#27): most of its decisions were made on 2026-11-27, and ... | held | #27, #28, gate of 2026-11-27; batch 32 |
| 194 | plan: Ranked top three | 2. | no claim |  |
| 195 | plan: Ranked top three | Move 23 (#47): the first page a user opens, public, leaves its ... | held | #47, 'The payoff is last'; `vignettes/peek.Rmd` |
| 196 | plan: Ranked top three | 3. | no claim |  |
| 197 | plan: Ranked top three | Move 24 (#28): most of its decisions were made on 2026-11-27 too. | held | #27, #28, gate of 2026-11-27; batch 32 |
| 198 | plan: Ranked top three | No issue filed since the last pass names a failure that came back, ... | held | issues filed since that pass: #170 (closed), #176 and #177 |
| 199-200 | plan: The singles that stay | - #38, #97, #107, #139: each asks the owner whether a fit should ... | held | the four bodies |
| 201 | plan: The singles that stay | - #4 and #5: each has a function family's stem to ask the owner ... | held | as 17; #5's output is a survey file |
| 202-203 | plan: The singles that stay | - #29: needs a schema in crate, whose own issue for it (73) is open. | held | as 16 |
| 204-205 | plan: The waits, and what cl | No move was open, so no row waits and no branch but this one holds ... | held | no open pull request; the branches are `main`, `gh-pages` and this one |
| 206 | plan: The waits, and what cl | The re-read calls #29, #81 and #83 tracked, by the label of #9. | held | `findings.md`, its GO-TRACKED lines; the label on all three |
| 207 | plan: The waits, and what cl | #9's body says the order of its open members is this file's, so ... | held | #9: 'the order of the open members is `planning/backlog.md`'s' |
| 208-209 | plan: Other repos' open work | Searched for the readers' and the schema's subjects in the repos ... | held as far as searched | two searches of the organisation's open issues, on detection records and on eDNA, read by title: crate's issue 73 is the only one on the table. That nothing elsewhere edits a file here was not re-derived |
| 210-214 | plan: The lanes the pass mak | Two pairs are ordered: 27 after 22, and 29 after 28. | held | `lanes` run: 27 after 22 and 29 after 28 ordered, three pairs free, no unknown; no index file printed |
| 215 | plan: The lanes the pass mak | In `CLAUDE.md` the reader moves (22, 24, 27) add to one passage ... | held | readers in `CLAUDE.md:50-53` and `118-122`, the reads in `278-280`; 22 and 24 unordered |
| 216 | plan: The lanes the pass mak | No document takes a section per move. | held | nothing in the Touches lines against it; #65 |
| 217 | plan: Orders outside the mov | These singles would edit a file of a new move, and each waits on ... | **false** | the finding above |
| 218 | plan: Orders outside the mov | #38, #97, #107 and #139 (the fits, `R/pk_diag_gof.R`, the ... | held | #38 (its Plan names the alignment row), #97, #107, #139 |
| 219 | plan: Orders outside the mov | #29 (`R/records-columns.R`, `research/dependencies.md`, ... | held | #29's Plan, steps 2 and 3 |
| 220-221 | plan: Research issues | None to file. | held | nothing in the Touches lines against it; #65 |
| 222-230 | plan: The umbrella for move  | Title: | held | #177's title, head and batch, compared by paragraph |
| 231-235 | plan: Edits to members' bodi | Each line goes at the end of the issue's body. | held | the last lines of the ten bodies; #29 and #65 name move 20 nowhere |
| 236-239 | plan: The placed count | Frozen set: 19 open issues. | held | the frozen set in `findings.md`; 9 + 8 + 1 + 1 = 19 |
| 240-253 | plan: The placed count | public repo: the file, the umbrella's body and the body edits will ... | process record | not re-derived, but for what 148, 204 and 210 cover; the unticked boxes are the steps still to come |
| 254-257 | plan: Validation | - [ ] No code changes (`planning/` only): the pull request's check ... | to come |  |
| 258 | plan: Validation | The coverage check places all 19 frozen issues (#176 exempt); the ... | held | `members` and `lanes` run; tick not run, by the brief |
