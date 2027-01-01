# Review round 5 (terminal enumeration over what happened after round 4's read): branch `177-backlog-move-25-two-questions-the-reads`

Read at commit `0d21d54`, between 05:20 and 05:34 UTC on 2027-01-01. Nothing in the checkout was
changed but this file. Probes that write (`devtools::document()`, a test file) were run on a copy
of the tree at `0d21d54` made outside the checkout with `git archive`. Neither log was
regenerated: the check was run one model a call, which writes no log.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and in
  full "Documentation Staleness", "An assertion that matches an interpolated value cannot see
  the claim around it" and "Do not edit files a long test run is reading"; 22 headings not read.
- `code-check-r.md`: 8 headings read in full ("A `data-raw/` script must load the source tree,
  not the installed package", "`lintr` also resolves against the installed package, not the
  source tree", "Regenerated binaries churn git even when nothing changed", "Tests that
  silently do not run", "testthat counts an uncaught error under `error`, not `failed`", "A
  `skip_if_not()` skips only its own `test_that()` block", "Inserting a helper between a
  roxygen block and its function rebinds `@export`", "Rscript reads a script as it runs, so
  never edit a script while a run of it is in flight"); 136 not read.
- `code-check-shell.md`: 7 headings read in full, for the merge and for this round's own probes
  ("`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "git pathspec
  excludes: use the long form", "On this Mac `stat` and `date` are GNU, so the same flag letter
  means something else", "Git plumbing calls whose default answers a different question", "A
  verification command can be shadowed by a shell function or alias", "`grep -c` prints the
  count AND exits 1 when it is zero", "A failed `git fetch` leaves the comparison you make next
  reading stale refs"); 74 not read.
- `code-check-spatial.md`: no heading read (the diff uses no spatial tool); 103 not read.
- index, diff and changed files read from file

## Enumeration

Sizes: **F 69, G 30, H 13, I 6** (118 members). Holds: F 61, G 30, H 13; seven of F's 61 hold
in the part that can be measured and say so in their verdict (F2 to F4, F40, F41, F58, F65), and
so does G29. Does not hold: F 3 (F14, F20, F32), each a finding. Not measured: F 5 (F15, F39,
F42, F54, F60), each with its reason in its row. Of I's six: two were fixed and now hold, one
was cut and its replacement is a finding, three are left and each place that names them says
what is true.

### What changed outside the branch while this round read

- **The default branch moved at 05:25:54 UTC**, from `0821878` to `89138f1` (pull request 200,
  a pass over the backlog). Its twelve commits touch `planning/backlog.md` and a new folder
  under `planning/archive/`, and nothing else. None of the 22 files this branch changes is among
  them, and no file either log names. In `planning/backlog.md` they add move 33 (#198, which
  carries #182); they change nothing of move 25 or batch 30. `NEWS.md` is untouched, so H2
  still holds against the new tip. The plan's last step ("If its default branch moved onto a
  file a log names, merge and make this part's runs again") is not triggered.
- #81, #83, #177, #182, #198 and #201 are open; the pull request for #80's read (199) is open.

### How each kind was measured

- **check**: `Rscript data-raw/bayesian_alignment_check.R <model>`, one model a call, at
  `0d21d54`: all four PASS, and each model's block (every `ok` line and every count) is byte
  for byte its block of the committed log.
- **git**: `git show <commit>:<file> | md5`, `git diff --no-renames --name-only`, `git log`,
  `git ls-files -u`; file comparisons with `cmp`, searches with the system's `grep` called
  past the shell's wrapper.
- **code**: the code read, or run with the package loaded from the source tree.
- **bundle**: `inst/vignette-data/samples_multiscale.rds` at HEAD, read with `readRDS()`.
- **GitHub**: the REST API, read-only, 05:26 UTC on 2027-01-01.
- **words**: lines that do not start with `|`, joined and split on white space.
- **copy**: a copy of the tree at `0d21d54` outside the checkout.

`f` is `planning/active/findings.md`, `t` is `task_plan.md`, `p` is `progress.md`, `L1` is
`data-raw/logs/bayesian_alignment/20270101_i177_bayesian_alignment_check.txt`, `L2` is
`…_check_planted-defects.txt` beside it.

### F: every sentence, row or tick on a `+` line since round 4's read, outside the two logs

| id | where | the claim | measured against | verdict |
|---|---|---|---|---|
| F1 | `NEWS.md:10` | the heading `# peek 0.12.0` | the default branch's `NEWS.md`; `DESCRIPTION` reads 0.12.0 on both | holds |
| F2 | `NEWS.md:12-19` | the bullet on `pk_history_build(replicate = TRUE)` | the default branch's text, byte for byte (H2); the claim is release 0.12.0's and was not measured again | holds, as a copy |
| F3 | `NEWS.md:20-24` | the bullet on the two PCR readers | as F2 | holds, as a copy |
| F4 | `NEWS.md:25-26` | the bullet on `pk_records_wi()` | as F2 | holds, as a copy |
| F5 | `research/README.md:22` | 36 choices, 24 the pattern's made again, 12 its own | the check's entry for multi-scale: 36 ids, 24 in its `pattern` list, 12 left | holds |
| F6 | `research/README.md:22` | "among them" the likelihood on the log scale, its gradient and optimiser, the second unseen state, the four hard designs | the 12: `likelihood_product`, `log_scale`, `gradient_analytic`, `optimiser_limits`, `sample_state`, and four `_case` rows whose designs are the four of kind hard; "the form its search is made on" is gone | holds |
| F7 | `research/README.md:22` | the row that should change at the first read, the rule, read again for #92 and aligned | the row `standard_rule`: aligned; check: 0 rows should change; the file's header dates the row's second read to #92 | holds |
| F8 | `research/README.md:22` | the question it filed of its check, answered: one statistic, as now (#81) | GitHub: #177's answer 1 | holds |
| F9 | `research/README.md:22` | held by the same check, as its second model | `models` in the check: the second is multiscale | holds |
| F10 | `f:71-72` | two of the twelve rows of `research/references.csv` anchored on `research/references.md`'s table begin `no_false_positive` and `bar_refuses` | the file parsed: 12 rows have that file, one begins with each name | holds |
| F11 | `f:73` | the count of twelve is round 4's; the line first read as if the two were all | `review-round4.md`, E78 and its fourth finding; `590a659`'s line | holds |
| F12 | `f:184-185` | the survey was drawn after `set.seed(3)` | code run: `set.seed(3)`, 40 sites, 5 samples, 6 replicates at the goodness-of-fit scenario's values (psi 0.5, theta 0.6, p 0.4): the statistic is 1.982111, and 1.982111 with the 200 samples dealt to other sites | holds |
| F13 | `f:185` | the probe's script is not kept | `git grep` for the statistic's function: the package, its tests, the mutation table and planning files, no probe | holds |
| F14 | `f:185-186` | "rounds 1 to 3 of the review each showed the same on a survey of their own" | the three round files: round 1 ran one (9.094451), round 3 ran one (6.129249), round 2 ran none and lists the two seeded statistics under "Not checked"; round 4 ran one (5.262379) | **does not hold** (finding 1) |
| F15 | `f:249` | the second search's hits were each read; its count is cut | the count is gone (round 4 could not measure it). **Not measured**: that each hit was read is the session's account | not measured |
| F16 | `f:257-259` | the family is abbreviated, and a count of hits turns on its exact form, so none is given | round 4's E117: 58 matches with the family as written, 81 with one word shortened; the sentence beside it names a phrase the family as written does not find | holds |
| F17 | `f:298`, second cell | the header's clause was cut; it was found short twice (round 1: #33, closed; round 2: #182, open) | `review-round1.md`, `review-round2.md`; GitHub: 182 open | holds |
| F18 | `f:298`, third cell | GitHub was asked at each round that found it short, and the four round files hold what each saw | round 1 (#33 closed), round 2 (#182 open), round 3 (its row C63, a list of six), round 4 (its row D7, seven issues and a pull request) | holds |
| F19 | `f:298`, third cell | no list is kept here | the cell | holds |
| F20 | `f:298`, third cell | round 4 found the list short "of an issue filed twenty minutes before" | GitHub: #198 filed at 04:20:01 UTC; `590a659`, which wrote the list, committed at 04:25:27; round 4 read from 04:26 and measured this row at 04:54 (`review-round4.md`) | **does not hold** (finding 2) |
| F21 | `f:298`, fourth cell | cut in round 2, and its list here cut in round 4 | `0ad4a4b` removes the clause from the pattern's header; `eeb9dc5` removes the list | holds |
| F22 | `f:311` | multi-scale's "Thirty-six choices" is a count of rows, kept | the file's line 32; check: 36 rows | holds |
| F23 | `f:312` | the two counts are of the samples run, in the part this branch added a sentence to | the part at lines 167 to 192; the branch's diff adds its sentence on p. 555 there | holds |
| F24 | `f:312` | first kept as counts of surveys, without being held to the bundle | `590a659`'s row; round 4's E134 | holds |
| F25 | `f:312` | the bundle, rebuilt for #109, has 102 kinds, 49 inside the rule and 12 outside that meet by 2 errors or more | bundle: 102, 49 (all meet, the least margin 3.33), 16 outside meet, 12 of them by 2 or more; built 2026-12-02 by the commit for #109 | holds |
| F26 | `f:312` | the sentence predates this branch | the file at the first merge-base has both counts | holds |
| F27 | `f:312` | left, and filed as #201 | GitHub: 201 open, filed 05:02:41 UTC; I4 | holds |
| F28 | `f:313` | the search on a form is the pattern's row since #93, as multi-scale's "In brief" says | the file's lines 33 to 34, under "In brief"; the pattern's row `search_form` | holds |
| F29 | `f:313` | the check's entry for multi-scale lists `search_form` for neither | the name is in neither that entry's ids nor its `pattern` list; the check has it once, in the pattern's entry | holds |
| F30 | `f:313` | cut from the row in round 4; it predates this branch | `eeb9dc5`; the row at the first merge-base has the phrase | holds |
| F31 | `f:342` | written before the review's last round | `0d21d54`, 05:18:55 UTC; this round read from 05:20 | holds |
| F32 | `f:342-343` | "each line names the commit it was measured at" | the nine bullets below it: seven name one; the bullet on move 28's verdict and the bullet on `references_check.R` name none; the scan's second side is named by a branch that has since moved | **does not hold** (finding 3) |
| F33 | `f:345-346` | the default branch moved to 0.12.0 while the review ran, and was merged at `48dd47b` | `0821878`, 04:25:55 UTC, between round 3's fix and round 4's read; the merge commit's parents | holds |
| F34 | `f:346-347` | `NEWS.md` conflicted; the development section sits above `# peek 0.12.0`; below it the file is the default branch's byte for byte | H2, H3 | holds |
| F35 | `f:347-348` | under `research/` the merge touched five files | git: exactly `boundary.md`, `dependencies.md`, `lessons.md`, `public.md`, `records.md` | holds |
| F36 | `f:348-350` | it touched neither file under `R/` this branch edits, no alignment file, not the check, its body, its page reader or its runner, not `test-references.R` | git: none of those nine files is among the 51 the merge brought | holds |
| F37 | `f:350-352` | no row was renumbered again; the references rows' lines are as recorded (77 to 79; 146 to 149; 151 to 154) | check: every anchor on its line for four models; the three entries printed from the two files at HEAD; the table at `f:207-214` | holds |
| F38 | `f:353-356` | overlap's `smoothing_rule` and `interval_rule` are aligned on p. 555, the page and verdict the pattern's and multi-scale's `standard_rule` and the pattern's `bar_refuses` carry | the five rows: each aligned, each cites p. 555 | holds |
| F39 | `f:357-358` | the suite at `48dd47b`: 0 failed, 0 warnings, 6,713 passed, 4 skipped | **not measured**: the suite is not run in a review round. Nothing under `tests/` or `R/` changed after `48dd47b` | not measured |
| F40 | `f:358-360` | three skips need a newer copy of the package that reads the electrofishing files; the fourth is a multi-scale test that skips on the installed `unmarked` by its own rule | the tests: three ask for that package at 0.22.0 or later and 0.19.0 is installed; one multi-scale test skips at `unmarked` 1.5.2 or before and 1.5.2 is installed. That these four and no others skipped in the run was not measured | holds, by the rules |
| F41 | `f:360-361` | the recovery bundle tests passed with no logged run made | code run: each of the five models' bundles carries the digest the code gives at HEAD; the merge touched no file of any model's sources. The tests' short run was not made | holds, for the digest |
| F42 | `f:361-362` | at `4f6ae4c`: 0 failed, 6,519 passed, the same 4 skipped | **not measured**: as F39. The merge added 190 expectation lines under `tests/` and removed 18, the size of the difference | not measured |
| F43 | `f:363-364` | lints of the two files at `48dd47b`: 0 and 0, as before any edit | lintr at HEAD (the files are unchanged since): 0 and 0; the baseline at `f:175` | holds |
| F44 | `f:364` | `pkgdown::check_pkgdown()`: no problems found | run at HEAD: no problems found | holds |
| F45 | `f:364` | `devtools::document()`: no change | copy: the 32 files under `man/` with `NAMESPACE` have the same md5 before and after | holds |
| F46 | `f:365-367` | the check for every model at `48dd47b`, the tree as committed: PASS, its log committed as `29cf4aa` | G3, G5, G16; `29cf4aa` adds that one file | holds |
| F47 | `f:367` | the md5 it gives each of the four alignment files is that file's at `29cf4aa` | G7 to G10 | holds |
| F48 | `f:368-369` | the planted defects at `29cf4aa`, the tree as committed: 125 defects, 125 failed as expected | G20, G23, G29 | holds |
| F49 | `f:369-370` | 68 of the 70 failures were seen red; the two that were not are the two the runner lists as unplantable | G27, G28 | holds |
| F50 | `f:370-371` | 4 minutes 18 seconds (05:11:52 to 05:16:10 UTC) | the start is L2's first line; the end is recorded nowhere else and is before `e346474`'s commit at 05:16:25; the difference is 4 minutes 18 seconds | holds |
| F51 | `f:371-373` | written outside the tree, copied in, committed as `e346474` | `e346474` adds that one file; L2's head says the tree, untracked files included, was as committed | holds |
| F52 | `f:373` | the md5 it gives the check, its body and the page reader is each file's at `e346474` | G19, G21, G22 | holds |
| F53 | `f:374-375` | `references_check.R` was not run: no row changed its page or quote; three rows changed a line number in their claim | the file parsed at the merge-base and at HEAD: 150 rows each; `claim` differs in three rows, every other column in none | holds |
| F54 | `f:376-378` | the public-text scan at `e346474` and at the default branch: the same counts by kind | **not measured**: the scan's terms are kept outside the repository. This round read the `+` lines (the two logs and the new section among them) for home paths, scratch paths, host names, account names and private repository names: none | not measured |
| F55 | `f:379-380` | words outside tables at `e346474`: the pattern's 5,345 (4,865 at the merge-base, up 480); multi-scale's 2,848; overlap's 2,998 | words: 5,345, 2,848 and 2,998 at `e346474` and at HEAD; 4,865 at both merge-bases | holds |
| F56 | `p:109-110` | the review ran four rounds, each with its fixes committed (four commits named) | the four commits' subjects | holds |
| F57 | `p:110-111` | the default branch, at 0.12.0 by then, was merged (`48dd47b`) | F33 | holds |
| F58 | `p:111-112` | the suite, the lints, `check_pkgdown()` and `document()` were run on the merged tree | F43 to F45 measured again; the suite as F39 | holds, but the suite |
| F59 | `p:112` | the check's log (`29cf4aa`) and the planted defects' (`e346474`) are committed | git | holds |
| F60 | `p:113` | the public-text scan found nothing the default branch lacks | **not measured**: as F54 | not measured |
| F61 | `p:113-114` | `findings.md`, "After the review", has each result | the merge, the suite, the lints, `check_pkgdown()`, `document()`, both logs and the scan each have a bullet | holds |
| F62 | `p:114` | one thing found that predates this branch was filed as #201 | GitHub: 201; of what the rounds found that predates the branch, one was filed there, one was cut, one was already #182 and one heading is named for the pull request | holds |
| F63 | `p:115-116` | next: the last round, its verdict, the archive, the pull request | `t:219`, `t:232-240`, unticked | holds |
| F64 | `t:214` | ticked: commit, fetch, merge; after a merge that touched the named files, renumber and print again; read move 28's verdict | F33 to F38: the merge touched none of the named files, and the lines and the verdict are recorded | holds |
| F65 | `t:220` | ticked: the suite; the lints against Part A's baseline; `check_pkgdown()`; `document()` | F39 to F45 | holds, but the suite |
| F66 | `t:223` | ticked: the check for every model, PASS; its log committed | F46 | holds |
| F67 | `t:225` | ticked: the planted defects from the tree as committed, written outside and copied in; every defect fails as expected; timed | F48 to F51 | holds |
| F68 | `t:229` | ticked: that log committed; each log's md5 lines held to the files as committed | F47, F52 | holds |
| F69 | `t:230` | ticked: `references_check.R` only if a row changed its page or quote | F53 | holds |

### G: the two logs, each held to the tree

| id | where | the claim | measured against | verdict |
|---|---|---|---|---|
| G1 | L1's name | `20270101_i177_bayesian_alignment_check.txt` | the rule in the check's header: the UTC date, then `i<N>` on a branch named `<N>-…` | holds |
| G2 | `L1:1` | run at 05:11:28 UTC | after the merge (05:03:42) and before the commit that adds it (05:11:52) | holds |
| G3 | `L1:2` | commit `48dd47b…` | it is the merge commit, and the parent of `29cf4aa` | holds |
| G4 | `L1:2` | models occupancy, multiscale, removal, overlap | `models` in the check | holds |
| G5 | `L1:3` | the working tree is as committed | `29cf4aa` adds the log alone; the four files' md5 at `48dd47b` are the log's | holds |
| G6 | `L1:4` | R 4.5.2; pdftotext 26.08.0 | this round's runs print the same | holds |
| G7 | `L1:5` | the pattern's file, md5 `6c3d02d5…` | git: the file at `48dd47b`, `29cf4aa` and HEAD | holds |
| G8 | `L1:41` | multi-scale's, md5 `52128256…` | as G7 | holds |
| G9 | `L1:54` | removal's, md5 `63ffb97e…` | as G7 | holds |
| G10 | `L1:67` | overlap's, md5 `b9ce570b…` | as G7 | holds |
| G11 | `L1:5-40` | occupancy: 27 quotes on their pages; Rethinking 25 cited and listed, BDA3 30 and 30; 140 citations; 30 numbers; 58 rows; 24 settings; 0 rows to change | check at HEAD: the block is identical, 36 lines | holds |
| G12 | `L1:41-53` | multiscale: 4 quotes; 15 and 15, 15 and 15; 61 citations; 17 numbers; 36 rows; 30 settings | check at HEAD: identical, 13 lines | holds |
| G13 | `L1:54-66` | removal: 4 quotes; 8 and 8, 21 and 21; 71 citations; 11 numbers; 36 rows; 21 settings | check at HEAD: identical, 13 lines | holds |
| G14 | `L1:67-81` | overlap: 6 quotes; 10 and 10, 15 and 15; 58 citations; 12 numbers; 33 rows; 18 settings; 1 row to change, 1 named | check at HEAD: identical, 15 lines | holds |
| G15 | `L1:38,51,64,79` | the verdicts of each model sum to its rows | 35+10+4+5+4 is 58; 24+6+3+2+1 is 36; 23+3+4+4+2 is 36; 11+12+1+8+1 is 33 | holds |
| G16 | `L1:82` | PASS | four runs at HEAD, each PASS with exit 0 | holds |
| G17 | L2's name | `20270101_i177_bayesian_alignment_check_planted-defects.txt` | the rule, with the segment the folder's README gives a planted-defects run | holds |
| G18 | `L2:1` | run from 05:11:52 UTC | the second `29cf4aa` was committed | holds |
| G19 | `L2:2` | the check's md5 `15600a6f…` | git: the file at `29cf4aa`, `e346474` and HEAD | holds |
| G20 | `L2:2` | HEAD `29cf4aa…` | it resolves, and is the parent of `e346474` | holds |
| G21 | `L2:3` | the check's body, md5 `5755a99f…` | as G19 | holds |
| G22 | `L2:4` | the page reader, md5 `ae124521…` | as G19 | holds |
| G23 | `L2:5` | the working tree is as committed | `e346474` adds the log alone | holds |
| G24 | `L2:6-284` | 131 cases, each "as expected": 125 that exit 1 and 6 clean ones that exit 0 with PASS | counted; the cases' names and order are those of the last planted-defects log before it | holds |
| G25 | `L2:6-284` | the 125 are planted in a file, the check's settings or the code | 78, 33 and 14 | holds |
| G26 | `L2:188-202` | the three models' pins: 4, 4 and 6 quotes; 61, 71 and 58 page citations | L1's counts | holds |
| G27 | `L2:285` | 70 failures the check can report (66 `bad()` calls and 4 reasons a quote fails); 68 seen red | 66 lines of the check and its body call `bad()`; the runner lists 4 reasons; 70 less the two of G28 | holds |
| G28 | `L2:286-287` | two not seen red, each with why it cannot be planted | the runner's two entries | holds |
| G29 | `L2:288` | 125 defects, 125 failed as expected | G24. That each fails as its line says cannot be measured again without the run | holds, as logged |
| G30 | both logs | no private text | read for home paths, scratch paths, host names, account names and private repository names: none; the one temporary path is printed as `<tmp>` | holds |

### H: the merge

| id | where | the claim | measured against | verdict |
|---|---|---|---|---|
| H1 | `48dd47b` | one file resolved by hand | the merge's parents are `eeb9dc5` and `0821878`; git's own merge differs from the commit in `NEWS.md` alone | holds |
| H2 | `NEWS.md:10` to the end | the default branch's text byte for byte | `cmp` with `git show origin/main:NEWS.md`, at `0821878` and at `89138f1`: identical | holds |
| H3 | `NEWS.md:1-9` | the development section holds this branch's one bullet and nothing of a released version | the heading, one bullet of six lines (#81), a blank line | holds |
| H4 | the tree | no conflict marker | `git grep` for the three marker lines: none; the same pattern finds three in a made-up conflict | holds |
| H5 | the index | nothing unmerged | `git ls-files -u`: empty | holds |
| H6 | the 51 files the merge brought | none changes a line an alignment row cites | check: all four models PASS at HEAD, every anchor on the line its row names | holds |
| H7 | `research/references.csv`, three rows | the lines they name | `R/pk_diag_gof.R` 77 to 79 and `R/pk_fit_multiscale.R` 146 to 149 and 151 to 154 hold the three entries; lines 12 and 10 and the simulator's 41 to 44 hold what the three rows left alone say | holds |
| H8 | `research/references.csv`, every anchor | on one line of its file after the merge | copy: `tests/testthat/test-references.R` with `NOT_CRAN=true`, 295 passed, none failed, errored or skipped | holds |
| H9 | the lines the default branch added | none holds an old form of a fact this branch changed | the added lines searched for the rows' names, the verdict, the page and the two issues: five hits, none about a verdict or a count of rows | holds |
| H10 | the recovery bundles | no digest moved | F41 | holds |
| H11 | `DESCRIPTION` | the version is the default branch's; the branch changes none | 0.12.0 on both | holds |
| H12 | the branch's diff from its merge-base | the branch's own 22 files, none of the merge's | `git diff --name-only origin/main...HEAD` | holds |
| H13 | the default branch since this round was spawned | moved to `89138f1`; touches none of this branch's files | see "What changed outside the branch" | holds |

### I: what round 4 listed as not holding, measured again at HEAD

| id | round 4's member | now | verdict |
|---|---|---|---|
| I1 | D7, `f:294` then: a list of the open issues naming the pattern's file, short of #198 | the list is cut (`f:298`: "No list is kept here"). The sentence that replaced it gives a time that the record does not (F20) | cut; its replacement is finding 2 |
| I2 | E13, `research/README.md:22`: "the form its search is made on" among multi-scale's own choices | cut from the row (`eeb9dc5`); the four kinds left are each among the 12 (F6); `f:313` records it truly (F28 to F30) | now holds |
| I3 | E34, the pattern's row `gof_refit`: "p. 96 names the bootstrap only" | left: the row still says it (`research/bayesian_alignment.md:417`). GitHub: #182 is open and says five more pages have it; #198 is open and lists #182 as a member. No file of this branch says anything else of it | left, and named on GitHub truly |
| I4 | E52, multi-scale's "31 of the 78 the script measures" | left in the research file. `f:312` gives the bundle's counts (F25). #201's body: 102 kinds; 49 inside, all meeting, the least by 3.33; 16 outside meet, 12 by 2 or more, five at occupancy 0.5, three at 0.6 and four at 0.7; rebuilt for #109 on 2026-12-02; a survey above 0.5 is inside the rule on a higher floor. Bundle: each of those | left, and named truly in `f:312` and in #201 |
| I5 | E78, `f:71-72`: "Two rows … are anchored" read as the whole | reworded to two of the twelve (F10, F11) | now holds |
| I6 | E134, `f:307` then: "Nine outside it meet too" kept as a count of surveys | the row is rewritten (`f:312`) and says the count was not held to the bundle, and what the bundle has (F24, F25) | left in the research file, and named truly |

## Findings

- **[severity: fragile]** `planning/active/findings.md:185-186` — "rounds 1 to 3 of the review
  each showed the same on a survey of their own" is not true of round 2. (Round 4's fix wrote
  this parenthesis, in answer to its member E103.) `review-round1.md` ran a survey through the
  statistic (9.094451 both ways) and `review-round3.md` did (6.129249, its row A6).
  `review-round2.md` ran none: it read `multiscale_chisq()` and the rows of
  `research/recovery_gof.csv`, and lists "the two seeded statistics `findings.md` reports
  (1.982111 and 3.510723), whose seed is not recorded" under "Not checked". Round 4 ran one too
  (5.262379, its row E4), so the rounds that showed it are 1, 3 and 4. The rest of the
  parenthesis holds: `set.seed(3)` with the goodness-of-fit scenario's values gives 1.982111,
  dealt or not. A range written for the set the author had in mind, not walked member by member.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/findings.md:298` — "round 4 found the one this cell
  held short too, of an issue filed twenty minutes before". (This cell was written by round 2's
  fix, rewritten by round 3's and again by round 4's; it is the fifth time a sentence here about
  that list is not borne out.) Nothing in the record is twenty minutes after the issue. GitHub
  has #198 filed at 04:20:01 UTC. The list it was missing from was committed at 04:25:27 UTC
  (`590a659`), five minutes after, which is how `review-round4.md` puts it ("five minutes before
  round 3's fix was committed"); round 4 began reading at 04:26 and measured this row at 04:54,
  six and thirty-four minutes after. The number has no source in the tree and disagrees with the
  round file the same cell points the reader to. The cut itself holds, and so does the rest of
  the cell.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "The probe is broken before the world is"

- **[severity: fragile]** `planning/active/findings.md:342-343` — "each line names the commit
  it was measured at" holds of seven of the section's nine bullets. The bullet on move 28's
  verdict (`f:353-356`) names no commit, and neither does the bullet on
  `data-raw/references_check.R` (`f:374-375`), whose "three rows changed a line number in their
  claim" is a measurement of the branch's diff. A third is half named: the public-text scan
  (`f:376-378`) was read "at `e346474` and at origin's default branch", and that branch moved at
  05:25:54 UTC, seven minutes after the sentence was committed, so the side it was compared with
  is no longer identified by the words (it was `0821878`). Each of the three bullets is true at
  HEAD where it can be measured (F38, F53); what does not hold is the sentence that stands for
  all nine.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "One fact derived twice"

All three are in `planning/active/findings.md`, which neither log names: a fix to them moves no
md5 line of either log and no file the check reads.

## Checked and found as written

- **The two logs** agree with the tree in every line that can be held to it: the commits they
  name, the seven md5 lines at the commits that hold them and at HEAD, each model's block
  against a run of that model at HEAD, the counts of cases, and the file names.
- **The merge** left `NEWS.md` below the development section as the default branch has it, no
  marker and no unmerged entry, and brought no change to a line that a row of an alignment file
  or of `research/references.csv` cites.
- **What round 4 found** is fixed, cut, or left with a true account of it in `findings.md` and
  on GitHub (#182, #198, #201).
- **Private text**: the `+` lines since round 4's read, the two logs among them, and this file
  were read for home paths, scratch paths, host names, account names and private repository
  names: none.

## Not checked

The test suite and its two counts (F39, F42), the planted defects beyond what their log holds
(G29), `data-raw/public_scan.py` (F54, F60), `data-raw/references_check.R`,
`data-raw/recovery_run.R` and `R CMD check` (none run); that each hit of the second search was
read (F15); the claims of the three bullets of release 0.12.0, which are the default branch's
(F2 to F4); `review-plan.md` and the four earlier round files, which are each reader's
statements at the commit it read.
