# Review of the merge, round 3: every checkable fact in the prose the merge wrote

Reviewed at `ae675bf`, 2026-11-20 02:34Z to 02:53Z, on the Apple M1 Max (macOS 15.6.1), in one
detached worktree of `ae675bf` and, for one check, a second of `b322960`, both under the
session's scratch directory and both removed afterwards with `git worktree remove --force`
(`peek-23` and the checkout untouched). One scratch clone outside the repository replayed the
merge. Nothing in the checkout was edited but this file. `origin` fetched first: `origin/main`
is `7824e91`, and the branch on origin is `ae675bf`.

This round ends the review by enumeration: the table below has one row for every checkable
fact in the lines the brief names, each held to its source.

## Checklist read

- `code-check-python.md` (8 headings): in full.
- `code-check.md` (38 headings): the prose of all 14 H3 under "Mechanisms" (table rows
  skipped), and 5 more in full: "Do not edit files a long test run is reading";
  "Documentation Staleness"; "A link to a repo-hosted artifact must be *tracked*, not merely
  present"; "An assertion that matches an interpolated value cannot see the claim around it";
  "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong
  numbers" (the alignment check reads `pdftotext` output). 19 not read: the other 10 under
  "Rules that stand alone", the 6 under "Security", 3 under "Spreadsheets and PDFs".
- `code-check-r.md` (124 headings): 8 read in full: "Read-back shape must match write-back
  shape"; "A `data-raw/` script must load the source tree, not the installed package";
  "Regenerated binaries churn git even when nothing changed"; "Tests that silently do not
  run"; "testthat counts an uncaught error under `error`, not `failed`"; "`identical()` on two
  reader results tests the reader, not the file"; "testthat's failure snapshots land in
  `tests/` and ride in on `git add -A`"; "Rscript reads a script as it runs, so never edit a
  script while a run of it is in flight". 116 read as index lines only: the change since the
  merge is prose, logs, six CSVs and a bundle, and no line of `R/`, `tests/` or a script
  differs between `b322960` and `ae675bf`.
- `code-check-shell.md` (72 headings): 7 read in full: "`git diff a..b` compares TIPS; a
  change on `a` shows up as the branch's"; "Git plumbing calls whose default answers a
  different question"; "A verification command can be shadowed by a shell function or alias"
  (`ls` and `grep` are wrappers here, so every listing and count below was made with
  `command ls`, `command grep` and `command diff`); "`git worktree prune` deregisters every
  missing worktree in the repo, not only yours"; "`grep -c` prints the count AND exits 1 when
  it is zero"; "On this Mac `stat` and `date` are GNU, so the same flag letter means something
  else"; "`gh` CLI". 65 read as index lines only.
- `code-check-spatial.md` (94 headings): none; nothing spatial in the merge.

## Findings

No defect in the code: nothing under `R/`, `tests/`, `data-raw/*.R`, `vignettes/`, `man/`,
`DESCRIPTION` or `NAMESPACE` differs between `b322960` and `ae675bf`, the five test files run
here pass, the tables script writes exactly the committed notes, and the alignment check
passes. Three slips in prose written since round 2, all in one entry of `progress.md` and one
of them also in the pull request's body; and two older sentences, known to rounds 1 and 2 and
left, that are in or directly under the lines this round was asked to enumerate and are not
true as they read at `ae675bf`.

- **[severity: fragile]** `planning/archive/2026-11-issue-21-gof-visits-not-made/progress.md:184-185`
  and the pull request's body, "Notes", first paragraph — "was made on the Apple M1 Max before
  that rule existed" and "made on the other machine before that rule existed" are not true by
  the clock. The rule ("To keep the numbers as they are, rebuild on the machine the table
  names", with "(owner, 2026-11-18)" beside it) was committed into the notes on #35's branch
  at `d56fcf6`, 2026-11-18T16:04:45Z (author and committer date). `git log --all -S'rebuild
  on'` finds it earlier still as a task of #35's plan, at its baseline `3dd5190`, 15:32:49Z
  ("rebuild on the machine the bundle's `built` names"), and the hook that makes the logged
  run say so is `1d4290a`, 15:47:28Z. This branch's first run started at 16:15:49Z, 11 minutes
  after `d56fcf6`, at `7a4e84e` (committed 16:14:30Z). What is true is that the branch did not have it: `git merge-base --is-ancestor
  d56fcf6 7a4e84e` exits 1, and `main` took it with PR #41 on 2026-11-19T18:15:24Z. The same
  fact is written correctly in `data-raw/logs/recovery_run/README.md:62-63` ("before `main`
  carried the rule"). It is the slip round 2's second finding fixed in that README ("predates"
  where the code simply lacked the lines), made again about the rule instead of the header.
  - **Rule:** code-check.md "One fact derived twice"; inside a fix: yes for `progress.md`
    (the entry is the one round 1's fourth finding asked for, written after round 2), no for
    the pull request's body

- **[severity: fragile]** `planning/archive/2026-11-issue-21-gof-visits-not-made/progress.md:182`
  — "`task_plan.md` and the four `review-round*.md` files here name them as they were named
  then": two of the four do. `task_plan.md:142`, `:147`, `review-round3.md:86`, `:133` and
  `review-round4.md:123`, `:183`, `:202`, `:302`, `:310` name the two logs by their plain
  names. `review-round1.md` and `review-round2.md` name no log at all (`command grep -c` for
  `20261118`, for `logs/recovery_run` and for `_occupancy.txt`: 0 in each; they were written
  at `adb5dbf` and `b7b5038`, before the mutation run ended). Round 1's fourth finding listed
  the two files; the entry that answers it says four.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a restatement
    that gained a quantifier); inside a fix: yes (round 1's fourth finding)

- **[severity: fragile]** `planning/archive/2026-11-issue-21-gof-visits-not-made/progress.md:207-208`
  — "Round 1 ran … both new scripts of #35": #35 added one script,
  `data-raw/recovery_run-fits.R` (`git diff --name-status 9d854e8 7824e91 -- data-raw/`: one
  `A`). The other one round 1 ran, `data-raw/recovery_run-penalised.R`, is #23's, added at
  `a95f7f1` on 2026-11-16, and #35 changed it (`M`). Round 1's own file names the two scripts
  and calls neither new.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (an attribution
    widened to a second instance); inside a fix: yes (the same entry)

Known to earlier rounds and left; listed because the enumeration reaches them:

- **[severity: fragile]** `research/recovery.md:13-15` (the header) — "the tables below are
  written from those by `data-raw/recovery_tables.R`, and one, of where the logged run was
  made, from the run's bundle" is said of every table below and is true of nine of the ten in
  "## Occupancy": the script writes the nine between markers ("rewrote 9 tables"), and the
  boundary rule's table (`:251`) is typed from #19's probes. Round 2 listed it under "Older
  than the merge": the words were on both branches. What the merge changed is that the
  header's other sentence, which on this branch named the exception ("not the two penalised
  tables, nor the table of the boundary rule, which is from #19's probes"), went with `main`'s
  header, so at `ae675bf` the header nowhere excepts that table; `:60-62` does, since round
  1's fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"; inside a fix: no
    (it is the half of round 1's second finding its fix did not reach)

- **[severity: fragile]** `research/recovery.md:525` — "Six of the new rows restore a guard
  whose input a later line then refuses in other words (a table that is not a data frame, a
  missing column, …)" is about #2's 101 rows and is unchanged, but the paragraph the merge
  wrote directly above it now ends its count with "#35's four and #21's six among them"
  (`:516-517`), so "six of the new rows" reads as #21's six. Round 1 noted it as older than the
  merge. On `main` it followed "#35 added 4 rows"; on the branch, "#21 added six rows".
  - **Rule:** none (agent-operations §3, "A relative descriptor is meaningless without its
    anchor", is not one of the checklist files); inside a fix: no (the line is older; the
    paragraph above it is round 1's third fix)

## The enumeration

198 rows: 168 hold, 6 fail, 24 unchecked. The 6 that fail are the five findings above: the
first is two rows (P15 and PR21), then P12, P45, H8, and M27, a row of context. Of the 24
unchecked, 15 are facts about the other machine or about a session's own steps that no file
here can show (M4, M16, M22, L26, R6, R18, P1, P23, P25, P26, P33, P35, P38, P42, PR19), 8 are
things this round did not run again or that no log shows (M9, M18, M28, L6, R13, P39, PR5,
PR13), and 1 turns on the findings above being closed (PR27). Four rows hold with a note in
the verdict cell (H4, R20, P41, PR25).

Sources, by short name: **log20 run** `data-raw/logs/recovery_run/20261120_recovery_run_occupancy.txt`;
**log20 mut** `…/20261120_recovery_mutate_occupancy.txt`; **log18 run / mut** the plain
`20261118_…` pair (#35's); **log18_02 run / mut** the `20261118_02_…` pair (#21's first);
**log17_02** `20261117_02_recovery_run_occupancy.txt`; **bundle**
`readRDS("inst/vignette-data/recovery_occupancy.rds")` at `ae675bf`; **blob** `git rev-parse
<commit>:<path>`; **parse** the `mutations` list of `data-raw/recovery_mutate.R` evaluated at
the commit named; **tables** `Rscript data-raw/recovery_tables.R` in the copy, then
`git status`.

### `research/recovery.md`: the header (`:3-18`)

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| H1 | "Verified: 2026-11-18" | `:3` | `origin/main`'s header; #35's run of that date (log18 run) | holds |
| H2 | "the logged run made again on 2026-11-20 for #21" | `:3` | log20 run: started 2026-11-20T00:08:18Z, commit `b322960` | holds |
| H3 | "on the machine the table in the Occupancy section names" | `:3-4` | log20 run's five machine lines = bundle `built$machine` = `:73-77` | holds |
| H4 | "every CSV but the goodness-of-fit one byte for byte as it was" | `:4-5` | blob: `recovery.csv` `1acd707`, `recovery_flags.csv` `ceda8ef`, `recovery_states.csv` `0224735`, `recovery_starts.csv` `f931e11`, `recovery_designs.csv` `fd6914c` at `ae675bf` and at `origin/main`; `recovery_gof.csv` `e7295eb` against `959be6f` | holds (against `main`, the state "Verified" names) |
| H5 | the issues named and what each is said to be: #3, #19, #2, #20, #21, #38, #23, #11 to #14, #31, #35 | `:5-10` | `gh issue view`, each title | holds |
| H6 | `data-raw/recovery_run.R <model>` writes the six CSVs listed | `:10-12` | log20 run's six `wrote research/…csv` lines | holds |
| H7 | `data-raw/recovery_run-penalised.R` writes `recovery_penalised.csv` | `:12-13` | the script at `ae675bf`; not run | holds |
| H8 | "the tables below are written from those by `data-raw/recovery_tables.R`, and one … from the run's bundle" | `:13-15` | tables: "rewrote 9 tables"; ten tables under "## Occupancy" | **fails** (fourth finding; known to round 2) |
| H9 | `data-raw/recovery_run-fits.R` prints one design's fits a line each and compares two machines' | `:15` | the two kept outputs (2,030 lines: 2,000 fits, header, two closing lines) and three comparison logs | holds |
| H10 | "Log: `data-raw/logs/recovery_run/*_occupancy*.txt`" | `:16-17` | `command ls`: the glob matches all 28 `.txt` files there | holds |
| H11 | "inside the bar on every standard design; four models to come" | `:17-18` | log20 run `:224` "every standard design meets the bar at 2000 replicates, with no fit that raised an error"; #11 to #14 open | holds |

### `research/recovery.md`: the head of "## Occupancy", and the `built` table (`:60-82`)

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| O1 | every table in the section is from the logged run, "bar the penalised ones and the boundary rule's (which is from #19's probes)" | `:60-62` | ten tables: seven of the logged run (`built`, `designs`, `list`, `flags`, `states`, `gof`, `starts`), two penalised, one typed at `:251` | holds |
| O2 | commit `b322960` | `:67` | bundle `built$commit` `b32296047662…`; log20 run `commit` line | holds |
| O3 | date 2026-11-20T00:24:51Z | `:68` | bundle `built$date`; log20 run `finished` line | holds |
| O4 | 2000 surveys a design, seed 20261115 | `:69-70` | bundle `built$reps`, `$seed`; log20 run "reps 2000 seed 20261115" | holds |
| O5 | R 4.5.2 (2025-10-31), unmarked 1.5.2 | `:71-72` | bundle `built$r`, `$unmarked`; log20 run | holds |
| O6 | platform, os (macOS Tahoe 26.6.2), cpu (Apple M4 Max), blas, lapack | `:73-77` | bundle `built$machine`; log20 run lines 9 to 13 | holds |
| O7 | the table is exactly what the script writes from the committed bundle | `:64-78` | tables: exit 0, "rewrote 9 tables", `git status` clean, `research/recovery.md` still blob `2425d51` | holds |
| O8 | "one design's numbers are the machine's: `split` … ("Outside it"). The tables under "A penalised fit" are from another run, whose machine is said there" | `:80-82` | headings at `:149` and `:553`; `:561-563` names the Apple M4 Max | holds |

### `research/recovery.md`: the goodness-of-fit table (`:379-387`)

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| G1 | five scenarios, 200 surveys each, 99 simulated surveys each | `:382-386` | `research/recovery_gof.csv` (`datasets`, `nsim`); bundle `$gof` | holds |
| G2 | the check ran on 200, 200, 200, 200 and 0 | `:382-386` | CSV `ran`; log20 run "not run on any of 200 surveys" | holds |
| G3 | rejected 0.040, 0.545, 1.000, 0.130, and "not run" | `:382-386` | CSV `rejected` 0.04, 0.545, 1, 0.13, empty; log20 run | holds |
| G4 | median p 0.50, 0.04, 0.01, 0.27, and none | `:382-386` | CSV `median_p`; log20 run | holds |
| G5 | each scenario's sites, visits, psi and p as written | `:382-386` | CSV `what`, `sites`, `visits`, `psi`, `p`, `turnover` | holds |
| G6 | the table is exactly what the script writes | `:379-387` | as O7 | holds |

### `research/recovery.md`: the states section's "Produced by" (`:368-371`)

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| S1 | `data-raw/recovery_run.R` writes `research/recovery_states.csv` | `:368` | log20 run "wrote research/recovery_states.csv" | holds |
| S2 | "first logged in `…/20261117_02_recovery_run_occupancy.txt`" | `:368-369` | of the eight run logs, the four with that `wrote` line are `20261117_02`, `20261118_02`, `20261118`, `20261120`; the CSV's first commit is `a89daa1` | holds |
| S3 | "byte for byte the same from the run the table … names" | `:369-370` | blob `0224735` at `a89daa1` and at `ae675bf` | holds |
| S4 | the pointer: "the table at the head of "## Occupancy"" | `:370` | the `built` table (`:64-78`) is the first under that heading and names the run | holds |

### `research/recovery.md`: "Each guard shown red" (`:490-525`)

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| M1 | "#35 added 4 rows", and what each restores | `:490-492` | parse: `7824e91` has four ids the merge base `9d854e8` has not (`machine-no-cpu`, `machine-host`, `machine-blas-whole`, `home-neighbour`), each row's `what` | holds |
| M2 | "At `39f26ef` on 2026-11-18 all 230 defects were noticed" | `:492-493` | log18 mut: commit `39f26ef…`, started 2026-11-18T17:39:22Z, "230 of 230 mutations noticed" | holds |
| M3 | "in 108 minutes" | `:493` | 17:39:22Z to 19:27:39Z: 108 min 17 s | holds |
| M4 | "on the Apple M4 Max" (#35's table) | `:493` | a mutation log names no machine; #35's `progress.md:162` says so | unchecked (the other machine) |
| M5 | the log's path | `:494` | `command ls`; tracked | holds |
| M6 | "191 of the suite's 198 tests turned red" | `:494-495` | log18 mut: baseline "198 tests", "191 of 198" | holds |
| M7 | "The 7 that did not are the seven above" | `:495` | the log's seven: a fit's printing (1), the naming scheme (2), the tagline (1), the same seed twice (3), as `:457-459` | holds |
| M8 | the first of the four names the bundle's tests too and is read by its `red:` lines, "the machine's own test and the bundle's record of where it came from" | `:495-497` | parse: `tests = "recovery$|recovery-bundle"`; log18 mut `:706-710`: three `red:` lines, the digest test and those two | holds |
| M9 | #35's guards that are not tests were each shown red by hand, in its `progress.md` | `:497-502` | the file is there; none shown red again this round | unchecked (not run again) |
| M10 | "#21 added six rows", and what each restores | `:504-507` | parse: `1536685` has six ids the merge base has not (`gof-skip-never`, `gof-skip-any-missing`, `gof-skip-only-pure`, `gof-skip-none-left`, `gof-skip-default`, `gof-scenario-no-stop`), each row's `what` | holds |
| M11 | "Its branch and #35's were open at once" | `:508` | #35's commits 2026-11-18T15:32Z to 19:30Z, merged 2026-11-19; #21's `7a4e84e` and `b7b5038` on 2026-11-18, PR #42 opened 20:33Z | holds |
| M12 | "each first ran its table without the other's rows: the 226 before either and its own" | `:508-509` | parse: 226 at `9d854e8`, 230 at `39f26ef`, 232 at `b7b5038` | holds |
| M13 | "at `b7b5038` on 2026-11-18, all 232 defects were noticed", and the `_02` path | `:509-510` | log18_02 mut: commit, started 2026-11-18T16:45:53Z, "232 of 232" | holds |
| M14 | "193 of that branch's 200 tests turned red" | `:511` | log18_02 mut: baseline "200 tests", "193 of 200" | holds |
| M15 | "3 hours 29 minutes by its own stamps" | `:511-512` | 16:45:53Z to 20:14:59Z: 3 h 29 min 6 s | holds |
| M16 | "on the Apple M1 Max" (#21's first table) | `:512` | no machine in the log. Consistent: the planted-defects log of 16:48:38Z lists this log as untracked in the checkout it ran in | unchecked |
| M17 | "the alignment check's planted defects running beside it" | `:512-513` | `20261118_bayesian_alignment_check_planted-defects-gof-skip.txt` started 2026-11-18T16:48:38Z, inside the stamps | holds |
| M18 | "a review, a package check … running beside it" | `:512` | this archive's `progress.md:144` (one review, round 3) and `README.md:59` (`devtools::check()` at `5983d70`, committed 17:04:30Z); no log of either | unchecked (no log) |
| M19 | "the table has 236 rows, #35's four and #21's six among them" | `:516-517` | parse at `ae675bf` and `7cf4d3e`: 236 rows, 236 ids, the union of the two parents' | holds |
| M20 | "At `7cf4d3e` on 2026-11-20 all 236 were noticed" | `:517` | log20 mut: commit `7cf4d3e…`, started 2026-11-20T00:27:41Z, "236 of 236 mutations noticed" | holds |
| M21 | "in 122 minutes" | `:517` | 00:27:41Z to 02:29:30Z: 121 min 49 s | holds |
| M22 | "on the Apple M4 Max" (the merged table) | `:517` | no machine in the log | unchecked (the other machine) |
| M23 | the log's path | `:518` | `command ls`; tracked; blob `fdb6353` at `687aa76` and `ae675bf` | holds |
| M24 | "195 of the suite's 202 tests turned red" | `:518-519` | log20 mut: "no mutation: 202 tests, 0 failed, 0 errors, 0 skipped", "195 of 202". By the source: `command grep -c 'test_that('` gives 197 over 17 files, and one call sits in a loop over the six standard designs (`tests/testthat/test-recovery-occupancy.R:111-112`), so 202 | holds |
| M25 | "The 7 that did not are the seven above" | `:519` | log20 mut's seven are the seven of log18 mut and log18_02 mut, name for name | holds |
| M26 | "each test #21 or #35 added goes red under a row" | `:519-520` | all seven unreddened tests were already in the suite on 2026-11-17 (the list of `20261117_02_recovery_mutate_occupancy.txt`) | holds |
| M27 | (context, unchanged) "Six of the new rows restore a guard …" directly under "#21's six among them" | `:525` | the rows it describes are #2's | **fails** as it now reads (fifth finding; known to round 1) |
| M28 | "Three guards of #21 … on seven wrong bundles; … three new assertions, on three" | `:520-523` | this archive's `progress.md:84` (seven) and `:71` (three); not shown red again | unchecked (not run again) |

### `data-raw/logs/recovery_run/README.md` (`:43-76`)

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| L1 | the `-fits` logs are `data-raw/recovery_run-fits.R` in compare mode (peek#35), the same 2,000 surveys of one design on two machines | `:43-46` | the three comparison logs: "fits 2000" twice in each | holds |
| L2 | a segment naming a CPU (`_apple-m1-max`, `_apple-m4-max`) is one machine's output, a line a fit | `:46-47` | the two files; their headers' `cpu` lines | holds |
| L3 | "On 2026-11-18 `split` differed in 579 fits" | `:48-49` | `…-fits_occupancy_split.txt:58` | holds |
| L4 | `camera_weeks` and `low_p` the same line for line, their outputs not kept, each comparison recording the checksum the two share | `:49-50` | each log `:58`, and one md5 at `:30` and `:55`; no kept output for either | holds |
| L5 | "An output's last line is a checksum of every line before it" | `:50-51` | md5 of lines 1 to 2,029 of each kept output equals its last line (`23c01603…`, `fe181f2d…`) | holds |
| L6 | "the comparison refuses one that does not give it" | `:51-52` | the script; round 1 ran its compare mode; not run again | unchecked (not run again) |
| L7 | from #35's runs of 2026-11-18 a run's header names the machine by R platform, OS, CPU, BLAS and LAPACK (`recovery_machine()`) | `:54-55` | log18 run and log20 run: those five lines; `R/recovery.R:262` | holds |
| L8 | "and never by its host name" | `:55-56` | the test "the machine a run was made on is named by what can move its numbers, and not by its host" passed here | holds |
| L9 | "`20261118_02_…` started earlier that day on code without those lines, and its header names none" | `:56-57` | 16:15:49Z against 17:14:23Z; `recovery_machine` 0 times in `7a4e84e:data-raw/recovery_run.R`; its header, lines 1 to 9 | holds |
| L10 | the first run for peek#21, a fifth scenario, "the check ran on none of its 200 surveys" | `:59-61` | log18_02 run: commit `7a4e84e`; no earlier log has the scenario | holds |
| L11 | "the four before it are as they were" | `:61` | `command diff` against log17_02, seconds masked: the four `gof:` blocks do not differ | holds |
| L12 | "made on the Apple M1 Max (peek#21's archive says so" | `:61-62` | the archive's `README.md:76`, `:85-86`; its `split` rows read 0.949, 0.9470, 0.6585, the M1 Max's three (`research/recovery.md:173-176`) | holds |
| L13 | "the code it ran did not have the lines that name a machine" | `:62` | as L9 | holds |
| L14 | "before `main` carried the rule to rebuild on the machine the bundle names" | `:62-63` | PR #41 merged 2026-11-19T18:15:24Z; the run was 2026-11-18 | holds |
| L15 | "`split`'s three shares read as that machine's; nothing else moved against `20261117_02_…`" | `:63-64` | the same diff: the header, `split`'s coverage and two shares, the fifth scenario's lines, `finished` | holds |
| L16 | "Its CSVs and bundle were replaced by the run made after `main` was merged in" | `:64-65` | `7cf4d3e` | holds |
| L17 | "The `_02` is because `20261118_recovery_run_occupancy.txt` is peek#35's run of the same day" | `:65-66` | blob `6a30c76` at `ae675bf` and `origin/main`; its commit line `dda8c19` | holds |
| L18 | `20261118_02_recovery_mutate…` is the full table on that branch's code, six rows for peek#21, before `main` was merged in | `:67-68` | log18_02 mut: 232 at `b7b5038`; parse | holds |
| L19 | `20261120_recovery_run…` is the run for peek#21 on the code with `main` (peek#35) merged in | `:70-71` | log20 run: commit `b322960`, a merge of `1536685` and `7824e91` | holds |
| L20 | "made on the Apple M4 Max" | `:71` | log20 run `cpu Apple M4 Max` | holds |
| L21 | "the machine the bundle it replaced names" | `:71` | the bundle at `b322960` is `origin/main`'s (blob `1981b0f`): built at `dda8c19`, macOS Tahoe 26.6.2, Apple M4 Max | holds |
| L22 | "The check ran on none of the 200 surveys of the fifth goodness-of-fit scenario" | `:71-72` | log20 run | holds |
| L23 | "`recovery_gof.csv` gained that row and two columns" | `:72-73` | against `origin/main`'s header: `stop` and `ran`, and the row `stops` | holds |
| L24 | "the other five CSVs came out byte for byte as `main` had them" | `:73` | as H4 | holds |
| L25 | `20261120_recovery_mutate…` is the full table on that merged code, "236 rows with peek#35's four and peek#21's six" | `:74-75` | log20 mut " 236 mutations" at `7cf4d3e`; parse; no code differs between `b322960` and `7cf4d3e` | holds |
| L26 | "also run on the Apple M4 Max" | `:75` | no machine in the log | unchecked (the other machine) |
| L27 | "a mutation log's header names no machine" | `:75-76` | log20 mut, lines 1 to 4: name, `started`, `commit`, the count | holds |
| L28 | "so that is said here and in peek#21's archive" | `:76` | the archive's `README.md:87-88`, `progress.md:198-199` | holds |

### `data-raw/logs/bayesian_alignment/README.md` (`:37-41`)

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| A1 | `20261120_bayesian_alignment_check.txt` is the check run after `main` (with #35) was merged into #21's branch | `:37-38` | the log: 2026-11-20T02:32:38Z, commit `687aa76`, "the working tree is as committed", `PASS` | holds |
| A2 | "#35 had moved one line the table cites in `data-raw/recovery_run.R`" | `:38` | the refusal's `stop()` is line 103 at `9d854e8` and `1536685`, line 116 at `7824e91` and `b322960`; the file's other citation of that script, `:31`, names the same line throughout | holds |
| A3 | "that citation was renumbered first" | `:39` | `e581372`, 2026-11-20T00:09:51Z, before the log | holds |
| A4 | `…_planted-defects-merged.txt` is the planted defects run on that merged code | `:40-41` | the log: 2026-11-20T00:40:30Z, HEAD `f7a46be`, "104 defects, 104 failed as expected" | holds |
| A5 | both files are there and tracked | `:37`, `:40` | `command ls`; `git status` clean | holds |
| A6 | the check passes on this tree | (the claim the log stands for) | run here at `ae675bf`: exit 0, `PASS`, 27 quotes, 124 page citations, 34 numbers, 53 rows for 53, 0 rows to change; the research file's md5 `be32da25…`, the log's | holds |

### `planning/archive/2026-11-issue-21-gof-visits-not-made/README.md` (`:69-103`)

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| R1 | "#35 merged first" | `:71` | PR #41 merged 2026-11-19T18:15:24Z; PR #42 open | holds |
| R2 | "and edits the same script, test, mutation table and notes" | `:71` | `data-raw/recovery_run.R`, `tests/testthat/test-recovery-bundle.R`, `data-raw/recovery_mutate.R` and `research/recovery.md` each differ from `9d854e8` on both sides | holds |
| R3 | "this branch took `main` in (`b322960`)" | `:71-72` | parents `1536685`, `7824e91` | holds |
| R4 | "both long runs were made again on the merged code" | `:72` | log20 run at `b322960`, log20 mut at `7cf4d3e` | holds |
| R5 | "on the Apple M4 Max": the logged run | `:72-73` | log20 run `cpu` line | holds |
| R6 | "on the Apple M4 Max": the mutation table | `:72-73` | no machine in the log | unchecked (the other machine) |
| R7 | "the machine `main`'s rule says to rebuild on" | `:73` | `research/recovery.md:196-197`; L21 | holds |
| R8 | "Logged run at `b322960`, 2026-11-20: every standard design meets the bar" | `:73-74` | log20 run `:224` | holds |
| R9 | "the check ran on 0 of 200 `stops` surveys" | `:74` | CSV `ran` 0 of `datasets` 200 | holds |
| R10 | "five of the six CSVs are byte for byte `main`'s, so #21 moved no design's number" | `:75` | as H4; the five hold every design's numbers | holds |
| R11 | "the `split` cells this branch's first run had moved were that run's machine, an Apple M1 Max" | `:75-76` | log18_02 run's three shares are the M1 Max's of `research/recovery.md:173-176`, and log20 run's are `main`'s | holds |
| R12 | "Mutation table at `7cf4d3e`: 236 of 236 defects noticed, 195 of 202 tests red, the same seven under none" | `:77-78` | as M20, M24, M25 | holds |
| R13 | "`devtools::check()` at `8d41265`: 0 errors, 0 warnings, 0 notes" | `:78` | not run here (it runs the 20-minute file). Beside it: the R-CMD-check workflow passed on `ae675bf` (run 44661646231) and on `7cf4d3e` | unchecked (not run again) |
| R14 | "The merge had its own review rounds, which found no defect in the code" | `:78-79` | `review-merge.md`, `review-merge-round2.md`, this file | holds |
| R15 | "`progress.md`'s last session has the steps" | `:79-80` | "Session 2026-11-20" is the last heading | holds |
| R16 | the four logs named under `data-raw/logs/recovery_run/` | `:84-87` | `command ls`: all four, tracked | holds |
| R17 | "the branch's own run and table, on the Apple M1 Max": the run | `:85-86` | as R11 | holds |
| R18 | the same: the table | `:85-86` | as M16 | unchecked |
| R19 | "given `_02` at the merge: the plain names of that day are #35's" | `:86` | blob: the first parent's plain run log `0e008fc` and table `93761dc` are the `_02` files at `ae675bf`; the plain names hold `origin/main`'s `6a30c76` and `4b5d112` | holds |
| R20 | "(both again on the merged code, on the Apple M4 Max)" | `:87-88` | as R4, R5; the table's machine as R6 | holds (the table's machine: R6) |
| R21 | "the two `20261118_bayesian_alignment_check*` files of the branch and the two of 2026-11-20 on the merged code" | `:88-90` | `command ls`: two and two; at `1a6b6c9` and `7f61078`, at `687aa76` and `f7a46be` | holds |
| R22 | "The verdict is `research/recovery.md`, "Goodness of fit", and the row `gof_keeps_missing`" | `:90-92` | heading at `:373`; the row at `research/bayesian_alignment.md:474` | holds |
| R23 | "Done 2026-11-20: #35 merged first, so this branch merged `main` in and both runs were made again" | `:98-99` | `b322960` committed 2026-11-20T00:07:14Z; the two logs | holds |
| R24 | "#38 carries both edges" (unchanged line) | `:100-101` | #38 is open, "Name a stopping rule, so the goodness-of-fit check can simulate it", and its body gives the planned-visits counts and the site visited again | holds |

### `planning/archive/2026-11-issue-21-gof-visits-not-made/progress.md` (`:170-212`)

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| P1 | "`/gh-pr-merge` stopped before merging" | `:172` | a session's step | unchecked |
| P2 | "`origin/main` had taken #35 (PR #41, the machine a logged run records) since the pull request opened" | `:172-173` | PR #42 opened 2026-11-18T20:33:17Z; PR #41 merged 2026-11-19T18:15:24Z, "Record the machine a logged recovery run was made on, and why split differs between two" | holds |
| P3 | "the PR read `CONFLICTING`" | `:173` | the merge replayed in a scratch clone (`git merge-tree --write-tree 1536685 7824e91`): exit 1 | holds |
| P4 | "the second of the two, so it took `main` in, as its own notes said the second would" | `:173-174` | the "Owed" line the merge replaced: "Whichever of the two merges second merges `main` in first, and re-runs the logged run" | holds |
| P5 | "`b322960`, a merge and not a rebase" | `:175` | two parents; the branch's earlier hashes stand | holds |
| P6 | "Seven files conflicted" | `:175` | the replay names seven: `NEWS.md`, the two plain logs of 2026-11-18, the logs' `README.md`, `data-raw/recovery_mutate.R`, the bundle, `research/recovery.md` | holds |
| P7 | "Both NEWS bullets and both sets of mutation rows are kept (236 rows)" | `:175-176` | `NEWS.md:10`, `:11`; parse | holds |
| P8 | the recovery notes are `main`'s with this branch's goodness-of-fit and mutation passages put back, and what the branch wrote about the two machines dropped | `:176-178` | `git diff origin/main ae675bf -- research/recovery.md`: the header, the Occupancy sentence, the `built` table's two cells, the states pointer, the goodness-of-fit section, the two #21 paragraphs; nothing else | holds |
| P9 | "`main`'s bundle was taken, to be rebuilt" | `:178` | blob `1981b0f` at `b322960` and `origin/main` | holds |
| P10 | the two logs are now the `_02` names | `:179-180` | as R19 | holds |
| P11 | "#35 logged a run and a table the same day under the plain names, and `main` had them first" | `:181` | log18 run and mut, on `main` since `7824e91` | holds |
| P12 | "`task_plan.md` and the four `review-round*.md` files here name them as they were named then" | `:182` | `command grep`: `task_plan.md`, `review-round3.md`, `review-round4.md` name them; `review-round1.md` and `review-round2.md` name no log | **fails** (second finding) |
| P13 | "`main` also brought a rule: rebuild on the machine the bundle names (an Apple M4 Max)" | `:183` | `research/recovery.md:196-197`; L21 | holds |
| P14 | "This branch's first logged run, on 2026-11-18, was made on the Apple M1 Max" | `:183-184` | as R11 | holds |
| P15 | "before that rule existed" | `:184-185` | `d56fcf6`, 2026-11-18T16:04:45Z, holds the rule (and #35's plan at `3dd5190`, 15:32:49Z); the run started 16:15:49Z | **fails** (first finding) |
| P16 | "which is why `split`'s three shares had moved" | `:185` | as L15 | holds |
| P17 | "its log is kept under its `_02` name" | `:186` | `command ls` | holds |
| P18 | "The alignment check failed on the merged code for a reason that came with `main`" | `:187` | run here at `b322960` in a second worktree: exit 1, "FAILED: 1 problems", `bar_refuses` "cites data-raw/recovery_run.R:103 but its anchor is at data-raw/recovery_run.R:116" | holds |
| P19 | "#35 moved the refusal … from line 103 to 116" | `:187-189` | as A2 | holds |
| P20 | "the check, which is not a test, had not been run there" | `:189` | `origin/main`'s research file cites `:103` twice with the anchor at 116, so it fails there; `main` has no alignment log after 2026-11-17 | holds |
| P21 | "Renumbered (`e581372`)" | `:189` | that commit: two lines of `research/bayesian_alignment.md` | holds |
| P22 | "as #35 ran its own" | `:190` | #35's `progress.md:123-125`: a fresh clone under `/tmp`, `nohup caffeinate -i`, the exit status beside it | holds |
| P23 | "the branch pushed, a fresh clone under `/tmp` there (not that machine's checkout), the script run from a copy under `nohup caffeinate -i` with its exit status beside it" | `:190-192` | the other machine. Consistent: the workflow runs for `b322960` were created at 00:08:09Z, nine seconds before the run started | unchecked (the other machine) |
| P24 | "2026-11-20T00:08:18Z to 00:24:51Z at `b322960`" | `:192-193` | log20 run | holds |
| P25 | "exit 0" (the logged run) | `:193` | the status file is on the other machine; the log has its seven `wrote` lines and `finished` | unchecked (the other machine) |
| P26 | "The six CSVs, the bundle and the log copied back with md5 equal at both ends, 8 of 8" | `:193-194` | six, one and one are eight; the other end is the other machine | unchecked (the other machine) |
| P27 | "Five of the six CSVs are byte for byte `main`'s" | `:194` | as H4 | holds |
| P28 | "`recovery_gof.csv` has the fifth scenario and its two columns, as on the branch" | `:195` | blob `e7295eb` at `ae675bf` and at `1536685` | holds |
| P29 | "The check ran on 0 of 200 `stops` surveys" | `:195-196` | as R9 | holds |
| P30 | "`data-raw/recovery_tables.R` then rewrote 9 tables" | `:196` | tables | holds |
| P31 | "against `main` only the table of the logged run and the goodness-of-fit table differ" | `:196-197` | the nine marked tables of `origin/main` and `ae675bf` compared line by line: `built` (2 lines) and `gof` differ, the other seven do not | holds |
| P32 | "The mutation table …: 00:27:41Z to 02:29:30Z at `7cf4d3e`" | `:198` | log20 mut | holds |
| P33 | "on the M4 Max" | `:199` | no machine in the log | unchecked (the other machine) |
| P34 | "(122 minutes)" | `:199` | as M21 | holds |
| P35 | "exit 0, its log copied back with equal md5" | `:199` | the other machine; the log ends "236 of 236 mutations noticed" and `finished` | unchecked (the other machine) |
| P36 | "Its no-mutation baseline is the whole suite: 202 tests, 0 failed, 0 errors, 0 skipped" | `:199-200` | log20 mut, line 6; as M24 | holds |
| P37 | "236 of 236 defects noticed; 195 of 202 tests turned red, and the 7 under no row are the seven the notes give reasons for" | `:200-202` | as M20, M24, M7 | holds |
| P38 | "Both clones on the M4 Max were removed; nothing under `/tmp/peek-21-*` is left" | `:202` | the other machine | unchecked (the other machine) |
| P39 | "Here: `devtools::check()` at `8d41265`, 0 errors, 0 warnings, 0 notes" | `:203` | as R13 | unchecked (not run again) |
| P40 | "the alignment check's planted defects at `f7a46be`, 104 of 104 as expected" | `:203-204` | as A4 | holds |
| P41 | "lint with the merged branch in the scratch library, the same 2 long lines of the article" | `:204-205` | `lintr::lint("vignettes/occupancy.Rmd")` here: 2 lints, both `line_length_linter` (`:65`, `:144`); the package's other files not linted | holds for the article; the rest unchecked |
| P42 | "the article rendered from the new bundle, and the review copy republished at the same link (its build date is the one change)" | `:205-206` | a session's step; the copy before it is not here | unchecked |
| P43 | "The merge was reviewed in rounds of its own (`review-merge*.md`)" | `:207` | the files | holds |
| P44 | "Round 1 ran the logged run cut down, the tables script, … and six mutation rows in a copy" | `:207-208` | `review-merge.md`, "What the rerun's outputs will meet" | holds |
| P45 | "both new scripts of #35" | `:208` | `git diff --name-status 9d854e8 7824e91 -- data-raw/`: one script added, `recovery_run-fits.R`; `recovery_run-penalised.R` is `a95f7f1`'s (#23) | **fails** (third finding) |
| P46 | "no defect in the code, and four slips in prose the resolution wrote or kept" | `:208-209` | `review-merge.md`: four findings | holds |
| P47 | "Round 2: no defect in the code or the run's outputs, and three slips inside round 1's fixes (a pointer to the wrong table, "predates" …, and an evidence paragraph written ahead of two of its logs)" | `:209-212` | `review-merge-round2.md`: those three, and a fourth that was the rest of round 1's fourth | holds |
| P48 | "Each fixed" | `:212` | each of round 1's four and round 2's four read at `ae675bf`: logs' `README.md:54-57`, `:62`; `research/recovery.md:60-62`, `:370`, `:504-523`; this archive's `README.md:84-90` and this entry; #35's `README.md:77-78` | holds |
| P49 | the session's date, 2026-11-20 | `:170` | the UTC dates of `b322960` to `ae675bf` (00:07Z to 02:33Z) | holds |

### `planning/archive/2026-11-issue-35-recovery-run-names-its-machine/README.md` (`:77-78`)

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| T1 | "The two `20261118_02_*` files there are not this issue's" | `:77` | the glob matches exactly two files | holds |
| T2 | "they are #21's first run and mutation table" | `:77-78` | their commit lines: `7a4e84e`, `b7b5038` | holds |
| T3 | "given those names when `main` was merged into its branch" | `:78` | `b322960` | holds |

### `research/bayesian_alignment.md`, and `NEWS.md`

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| B1 | `data-raw/recovery_run.R:116`, in the prose | `:329` | line 116 at `ae675bf` is the `stop("a standard design misses the bar or has a fit that raised an error …` | holds |
| B2 | `data-raw/recovery_run.R:116`, in the row `bar_refuses` | `:487` | the same line; the check holds the row to it and passes | holds |
| N1 | #35's bullet, once | `NEWS.md:10` | read | holds |
| N2 | #21's bullet, once | `NEWS.md:11` | read | holds |

### The pull request's body (#42, read 2026-11-20T02:40Z; head `ae675bf`)

| # | the fact | where | source | verdict |
|---|---|---|---|---|
| PR1 | the table's five rows: 200 surveys; ran on 200, 200, 200, 200, 0; rejected 0.040, 0.545, 1.000, 0.130, not run | "What it is measured to do" | `research/recovery_gof.csv` | holds |
| PR2 | "The four earlier rows are as they were" | under the table | `origin/main`'s CSV: 0.04, 0.545, 1, 0.13 | holds |
| PR3 | "Every standard design meets the bar at 2,000 surveys" | under the table | log20 run `:224` | holds |
| PR4 | "40 of 40 before this change"; 107 of 2,000 surveys of 60 sites, 7 of 2,000 at 120; 12 of 12 | the paragraphs beside the table | `research/recovery.md:398`, `:407-410` | holds |
| PR5 | "`devtools::check()`: 0 errors, 0 warnings, 0 notes" | Test plan, 1 | as R13 | unchecked (not run again) |
| PR6 | "`pkgdown::check_pkgdown()` clean" | Test plan, 1 | run here at `ae675bf`: "No problems found" | holds |
| PR7 | "The rule against twelve histories written out by hand" | Test plan, 2 | `tests/testthat/test-pk_diag_gof.R:130-156`: twelve expectations, a history each | holds |
| PR8 | "the row, its note and the printed fit on a stopped survey; no survey simulated for it" | Test plan, 2 | the tests at `:158` and `:227` of that file; the file passes here (72 expectations) | holds |
| PR9 | "Mutation table on the merged code: 236 defects, each noticed, six of them this branch's" | Test plan, 3 | as M19, M20, M10 | holds |
| PR10 | "the 7 tests no defect turns red are the 7 `research/recovery.md` gives reasons for" | Test plan, 3 | as M7, M25 | holds |
| PR11 | the alignment check "passes with the row `gof_keeps_missing` as `differs` and no row left to change" | Test plan, 4 | run here: `PASS`, "What should change: 0 rows"; the row's verdict cell at `:474` is `differs` | holds |
| PR12 | "its 104 planted defects each fail as expected" | Test plan, 4 | as A4 | holds |
| PR13 | "The article builds against the installed branch, and its new guard stops on seven wrong bundles" | Test plan, 5 | this archive's `progress.md:84`; not built here | unchecked (not run again) |
| PR14 | "Links to issues and PRs checked (titles match)"; "Fixes #21", "Relates to #38, #35", the R&D tracking issue | Test plan, 6; Related Issues | `gh issue view`: all four are there, each about this work | holds |
| PR15 | "`main` took #35 (a logged run records its machine) while this was open" | Notes, 1 | as P2 | holds |
| PR16 | "both edit the logged-run script, the tables script, the bundle's test, the mutation table and the recovery notes" | Notes, 1 | each of the five differs from `9d854e8` on both sides | holds |
| PR17 | "`main` is merged in, and both long runs were made again on the merged code" | Notes, 1 | as R3, R4 | holds |
| PR18 | "on the machine the bundle names (an Apple M4 Max), as `main`'s rule asks": the logged run | Notes, 1 | as L20, L21 | holds |
| PR19 | the same: the mutation table | Notes, 1 | as R6 | unchecked (the other machine) |
| PR20 | "Five of the six CSVs are byte for byte `main`'s; `recovery_gof.csv` gains the fifth scenario and two columns" | Notes, 1 | as H4, L23 | holds |
| PR21 | "This branch's first run, made on the other machine before that rule existed" | Notes, 1 | as P15 | **fails** (first finding) |
| PR22 | "is kept as `20261118_02_recovery_run_occupancy.txt`" | Notes, 1 | `command ls` | holds |
| PR23 | "One line citation in `research/bayesian_alignment.md` that #35 had moved is renumbered here" | Notes, 2 | one `file:line`, written at `:329` and `:487`; `e581372` | holds |
| PR24 | "so its check passes on the merged tree" | Notes, 2 | A1, A6 | holds |
| PR25 | "Review ran four rounds over the branch and three over the merge" | Notes, 3 | `review-round1.md` to `review-round4.md`; `review-merge.md`, `review-merge-round2.md` and this file | holds, with this file |
| PR26 | "No defect was found in the package's code after the first round's documentation sentence; the rest were in documentation or research prose" | Notes, 3 | the findings of the four branch rounds by path: `R/pk_fit_occupancy.R:27-29` (roxygen) in round 1, then research files, logs and an issue's body; the three merge rounds: prose | holds |
| PR27 | "none left open" | Notes, 3 | turns on the findings above being closed | unchecked (true once they are) |

## What I ran, and what I could not check

Ran, in the copy unless said:

- `Rscript data-raw/recovery_tables.R`: exit 0, "rewrote 9 tables", `git status` clean.
- `NOT_CRAN=true Rscript -e 'devtools::test(filter = "recovery-bundle|recovery$|pk_diag_gof|fit-object|names")'`:
  5 files, 54 `test_that()` blocks, 320 expectations passed, 0 failed, 0 errors, 0 warnings,
  0 skipped (`test-fit-object.R` 12 blocks and 54; `test-names.R` 2 and 4;
  `test-pk_diag_gof.R` 15 and 72; `test-recovery-bundle.R` 4 and 57; `test-recovery.R` 21 and
  133). 32 seconds. The digest test passes on this machine against the M4 Max's bundle.
- `MD=research/bayesian_alignment.md Rscript data-raw/bayesian_alignment_check.R` at `ae675bf`:
  exit 0, `PASS` (row A6); it wrote no log. The same at `b322960` in a second worktree: exit
  1, one problem (row P18).
- `pkgdown::check_pkgdown()`: no problems. `lintr::lint("vignettes/occupancy.Rmd")`: 2 lints.
- A parse of `data-raw/recovery_mutate.R` at `ae675bf`, `7cf4d3e`, `9d854e8`, both parents,
  `b7b5038`, `39f26ef` and `a89daa1`, with each side's added ids.
- `readRDS` of the bundle at `ae675bf` and at `origin/main`; `read.csv` of
  `research/recovery_gof.csv`.
- In the checkout, reading only: `git fetch`; `git log`, `git show --stat`, `git diff`,
  `git rev-parse <commit>:<path>` for the six CSVs, the bundle and the six logs of 2026-11-18
  and 2026-11-20; `git merge-base --is-ancestor`; `git log --all -S'rebuild on'`;
  `command ls`, `command grep` and `command diff` over the logs and both archives; md5 of the
  two kept per-fit outputs; `gh issue view` for fifteen issues and the R&D tracking issue, `gh pr view` for
  #41 and #42, `gh pr checks 42` (at 02:48Z all three pass on `ae675bf`: R-CMD-check, pkgdown,
  noindex).
- In a scratch clone outside the repository: `git merge-tree --write-tree` of the two parents
  (seven conflicts) and `git show --remerge-diff b322960` for what the resolution wrote in
  `NEWS.md` and `data-raw/recovery_mutate.R`.

Not run, as asked: `tests/testthat/test-recovery-occupancy.R`, the logged run, the mutation
table. Not run for that reason: `devtools::check()`.

Could not check from here (the 15 rows marked for the other machine or a session's step):
that the two runs were made in fresh clones under `/tmp` on the M4 Max under
`nohup caffeinate -i`, their exit statuses, the checksums at that end, that the clones were
removed, and which machine each of the three mutation tables ran on, since a mutation log
names none; that `/gh-pr-merge` stopped; that the review copy of the article was republished
with its build date the one change.

Seen in passing, outside the lines this round was given, and older than the merge:
`data-raw/logs/recovery_run/README.md:8-10` lists three of the six CSVs the run writes (round
2 noted it), and `:19` gives "2026-11-15, the first file here" where the first file is
`20261116_recovery_run_occupancy.txt`, started 2026-11-16T04:14:14Z.
