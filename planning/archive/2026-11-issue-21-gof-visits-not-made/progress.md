# Progress — The goodness-of-fit check assumes the visits not made were fixed in advance (#21)

## Session 2026-11-18

- Plan-mode exploration — phases approved by user; three gate decisions (scope, the row, no
  warning), recorded in `task_plan.md`
- Created branch `21-the-goodness-of-fit-check-assumes-the-vi` off origin/main (`9d854e8`)
- Scaffolded PWF baseline from issue #21 with approved phases
- Phase 1: the tests, red. `devtools::test(filter = "pk_diag_gof|recovery-bundle")` gave four
  errors (no `occupancy_stopped()`, no `gof_skip()`, no `stops` scenario, no `stop` field). The
  quantity the scenario's test reads, measured on the code as it stood (seed 61, 40 surveys of
  100 sites, 5 visits, psi 0.5, p = 0.4, visits stopped at a first detection, 39 simulated
  surveys): the check ran on 40 and rejected 40
- The row's test draws its survey from the `stops` scenario, which Phase 3 adds, so it goes
  green there and not at the end of Phase 2
- Plan review (a `Plan` agent, spawned 15:32Z, back 15:39Z): ten findings, each probed, in
  `review-plan.md`. Folded into `task_plan.md`: the scenario moves to the head of Phase 2; the
  code is linted and reviewed before the long runs; the logged run is committed before the
  mutation run (which stops unless the suite passes clean at its commit, and took 89 minutes
  for #20); four mutation rows, not three; two more places in the alignment research file
- Two findings measure the edges of the rule the owner approved and change no decision: the
  pattern shows with no stopping rule in 107 of 2,000 surveys of a 60-site design that visits
  half its sites once (psi 0.3, p = 0.3), and one site visited again after a detection hides
  it (12 of 12 run and rejected). Both go in the documentation, the new issue and the final
  report
- Phase 2: the scenario `stops`, `occupancy_stopped()`, `gof_skip` and its two methods, the
  documentation of `pk_diag_gof()` and `pk_fit_occupancy()`, the pattern line in `CLAUDE.md`.
  `test-pk_diag_gof.R` passes whole; `test-recovery-occupancy.R` passed whole but for one
  assertion of the new test that compared an integer `dim()` with a double, fixed and re-run
  green (21 expectations). Of 40 `stops` surveys the check ran on none; the other three counts
  are as they were. The bundle's tests wait on the logged run
- MacKenzie and Royle (2005) read in the PDF before it was cited: it names the design that
  halts at a first detection a removal design, gives occupancy's variance under it, and says
  its data "provide less flexibility for modelling, particularly for exploring potential
  sources of variation in detection probability" (p. 1112). Cited for that, not for more
- Filed #38 (the argument that names a stopping rule), attached to the `track:detection`
  umbrella; #21's body carries its `## Decisions`
- Phase 3, the scripts: `recovery_run.R` logs `stop` and `ran` per scenario and gives a
  scenario the check ran on none of no rate; `recovery_tables.R` prints `not run` for it; six
  mutation rows; NEWS. The logged run's goodness-of-fit block was dry-run in memory at 4
  surveys a scenario and its table round-tripped through a CSV (`ran` 4, 4, 4, 4, 0; the last
  row's rates empty). Its red by hand follows the logged run, against the bundle's test
- Lint against `origin/main`, per file, linter and line: two new. One line over 120 characters
  in `recovery_mutate.R`, wrapped. One `object_usage_linter` on `occupancy_after_detection()`,
  which lintr resolves against the installed package and which is new on this branch: it goes
  when the branch is installed for the article, and is re-read then
- `/code-check branch`, round 1, on the code at `7a4e84e` (base `9d854e8`): a reviewer spawned
  2026-11-18T16:16Z, working in its own worktree, findings to `review-round1.md`
- The logged run started 16:16Z at `7a4e84e`, from a copy of the script, beside round 1 rather
  than after it: a run is 16 minutes, and a finding in the package's code only repeats it. The
  mutation run waits for the bundle's commit and for the review of the package's code
- Round 1 back at 16:32Z, one finding, fragile, real: `?pk_fit_occupancy` and NEWS restated the
  rule with one of its two conditions (a survey with every visit made and every detection on
  the last occasion fits the short form, and its check runs). Both now say "and some site had
  an occasion left", as do the drafts of the article and the alignment file. It found no bug in
  the rule, the scenario, the scripts, the mutation rows or the tests, and showed all six new
  rows red in a copy. The fix is to comments, which the code digest does not read, so the
  logged run in flight stands
- Round 2 spawned 16:33Z at `adb5dbf`, findings to `review-round2.md`
- The logged run: 16:15:49Z to 16:43:16Z at `7a4e84e` (slower than #20's 16 minutes, with a
  reviewer running beside it). Every standard design meets the bar, no fit raised an error.
  The four earlier scenarios are as they were (0.040, 0.545, 1.000, 0.130); `stops`: the check
  ran on 0 of 200. Against `20261117_02_recovery_run_occupancy.txt`, timings aside, one thing
  moved: `split`, in the three shares #35 is about (coverage 0.948 to 0.949, optimiser 0.949
  to 0.947, boundary 0.658 to 0.6585) and its sites with no interval (0.98648 to 0.9865).
  This machine is the second of #35's two; the last bundle was built on the first. Not the
  code: #35's table has exactly these numbers for this machine. `research/recovery.md` now
  says its tables are from the second machine and that the penalised tables are still from
  the first. #35 has a branch in flight in another session that changes the same script,
  tests and notes: whichever merges second brings the other in
- The script's `ran` and `NA` logic shown red by hand, against the bundle test's three new
  assertions as predicates: all hold on the bundle; `ran` set to every survey fails the first,
  a rate of 0 the second, a median the third
- `test-recovery-bundle.R` and `test-pk_diag_gof.R` pass on the rebuilt bundle
- Round 2 back at 16:45Z: Clean, at `adb5dbf`. It checked round 1's fix, the order of the two
  not-run branches, that dropping sites with no visit cannot change the rule's answer, that
  the earlier counts cannot have moved, and that each added test is turned red by a row. One
  of its notes acted on: the six new mutation rows now sit before the record-table rows, as
  the script's header says a model's do
- The mutation run started 16:45:53Z at `b7b5038`, 232 rows, from a copy of the script
- Phase 4: the article's goodness-of-fit bullet says what the check assumes of the visits not
  made, and its table has the fifth survey, reading "not run". The branch was installed to a
  scratch library and the article rendered from it (as #20 did), and the passage read in the
  rendered page. The new guard shown red by hand on seven wrong bundles: the check counted as
  run on `stops`, a rate of 0 there, `stops` not marked, another scenario with surveys not
  run, another marked as stopping, no `stops` row, and two detection values, each stopped by
  its own condition; the bundle as built passes
- Phase 5, the alignment file (`363c7e8`): the `gof_keeps_missing` row is `differs` (the
  simulation still keeps the data's missing visits; whether a fit should name a rule is #38),
  with a second anchor on the skip; "In brief", "What should change" (now no row), the
  goodness-of-fit section, the `heterogeneity_case` row and the #11 and #12 paragraphs say what
  #21 did. 43 line citations renumbered at once from the check's own list of 23 moved anchors;
  the six citations in those files it did not list sit above the edits and stand. The check
  passes: 53 rows, 9 `differs`, 0 `should change`, 124 page citations, none added or removed.
  The header keeps its 2026-11-16 date and says what was verified again on 2026-11-18
- The alignment check's planted defects, at `7f61078`: 104 defects, 104 failed as expected,
  57 of the 59 failures the check can report seen red and the same two as before not plantable
- The bodies of #11 and #12 say a model gives `gof_skip` where its check does not apply; #11's
  stopping-rule bullet now sends what it measures to #38, since #21 has decided occupancy's
- Lint with the branch installed in the scratch library: 2 lints, both long lines in the
  article that `origin/main` has. The `object_usage_linter` line on the new helper is gone, as
  are the two `main` carried on `new_pk_fit()`: all three were the installed package's
- Round 3 spawned 16:49Z at `7f61078`, over the whole branch (the article, the research files
  and the logged run's outputs had been read by no reviewer), findings to `review-round3.md`
- Round 3 back at 17:02Z: five findings, all fragile, none in the code, tests, scripts or
  mutation rows. It named the mechanism behind round 1 (one fact with a home in the code,
  retyped by hand in prose that nothing reads back) and tabled every place it reaches. Each
  probed and fixed:
  1. `research/recovery.md` printed `split`'s share of sites with no interval three ways
     (0.987 in the table, which rounds the CSV's five decimals again; 0.986 in a bullet not
     re-read after the run; 0.9865 in the `split` paragraph). The bullet now gives the CSV's
     0.9865 and says the table prints 0.987
  2. `research/bayesian_alignment.md` had a short-form citation, `:289`, that the renumbering
     missed (it only matched whole `file:line`), and one to `R/recovery.R:131` stale since
     before this branch. Every line citation was then listed against the line it names: the
     table's are held by the check, and of the prose's only these two named a wrong line.
     Now `:337` and `R/recovery.R:194`; the file's limits say prose citations are held by nothing
  3. `research/recovery.md`'s header and one "Produced by" still named 2026-11-16 and the
     2026-11-17 log for tables the 2026-11-18 run rewrote. Both corrected, and the sentence
     that the penalised tables' unpenalised rows are `recovery.csv`'s now excepts `split`
  4. #38's body opened with one of the rule's two conditions (it was filed before round 1's
     fix). Edited
  5. The alignment check's log was of a tree with uncommitted files. It is run once more, last,
     on a clean tree
- `devtools::check()` at `5983d70`: 0 errors, 0 warnings, 0 notes. Nothing under `R/` or
  `tests/` has changed since
- The mutation run: 16:45:53Z to 20:14:59Z at `b7b5038`. Its no-mutation baseline was the whole
  suite, 200 tests, 0 failed, 0 errors, 0 skipped. 232 of 232 defects noticed, the six new
  rows among them (11, 10, 2, 4, 1 and 13 expectations failed). 193 of 200 tests turned red;
  the 7 under no row are the seven `research/recovery.md` already gives reasons for, so no test
  of #21's needs a row
- Round 4 (spawned 20:16Z at `ad69e6f`, back 20:30Z): three findings and one older one beside
  them, all fragile, all prose; one inside a round 3 fix. It also enumerated every number,
  date, commit, issue, file name, log name, line citation and count in the lines this branch
  added to the two research files and the two log READMEs: 140 items, 133 hold, 4 hold once
  the planning files are archived and #21 merges, 3 fail. The three, and the older one, each
  fixed and checked against its source by a count:
  1. inside round 3's fix: the header of `research/recovery.md` said every table but the
     penalised ones was from the 2026-11-18 run. The file marks 8 tables for the tables script,
     6 from the run's CSVs and 2 penalised, and a ninth, the boundary rule's, is from #19's
     probes. The header now says the six
  2. the alignment logs' README said every line the table cites was renumbered: 23 of the 53
     had moved (the check's own list). It now says so
  3. the mutation paragraph said three reviews ran beside the run: one did (round 3), with the
     package check and the planted defects. It now says that, and that what took the rest of
     the 3 hours 29 minutes was not looked for
  4. older than the branch: the alignment file said its check counts "four sets of words"; the
     check's `mentions` has had three since #20. Corrected
- `/code-check branch` ends here, on round 4's enumeration, since a round had found a defect
  inside a fix: 4 rounds, 9 findings and the older one, all fixed, none accepted, none in the
  package's code after round 1's documentation sentence. With the plan review that is five
  reviewer agents for this task
- A readability pass of the article's new passage was made on the rendered page before the
  rounds (the lead-in to the table moved below the new paragraph) and its text is as rendered
  then: no round changed the article
- The alignment check on the tree as committed, at `1a6b6c9`: PASS, and its log says so
- The rendered article sent to the owner as a file for review on a phone (rendered from the
  scratch library's install of the branch; the article has not changed since)
- `research/recovery.md` keeps the plan probe's result (the rule simulated: 2 of 60 sound
  surveys rejected, 1 of 60 with detection of 0.6 and 0.1), and `CLAUDE.md` says the mutation
  table is run after the logged run's bundle is committed
- `origin/main` has not moved since the branch was cut (`9d854e8`). #35's branch, in another
  session, edits `data-raw/recovery_run.R`, `data-raw/recovery_tables.R`, `research/recovery.md`,
  `tests/testthat/test-recovery-bundle.R` and `planning/active/`: whichever merges second
  merges `main` in and re-runs the logged run
- Archived; the PR is next
- The pull request is #42. Review copy: https://claude.ai/artifact/12UEbDznkR1HRNPKktUWe1 (vignettes/occupancy.Rmd),
  a new artifact: the one recorded for #20 could not be opened from this login

## Session 2026-11-20 (after the archive: `main` moved before the merge)

- `/gh-pr-merge` stopped before merging: `origin/main` had taken #35 (PR #41, the machine a
  logged run records) since the pull request opened, and the PR read `CONFLICTING`. This branch
  was the second of the two, so it took `main` in, as its own notes said the second would
- The merge (`b322960`, a merge and not a rebase). Seven files conflicted. Both NEWS bullets and
  both sets of mutation rows are kept (236 rows). The recovery notes are `main`'s with this
  branch's goodness-of-fit and mutation passages put back; everything this branch had written
  about the two machines is dropped for #35's account. `main`'s bundle was taken, to be rebuilt.
  **The two logs of 2026-11-18 this branch had written are now
  `20261118_02_recovery_run_occupancy.txt` and `20261118_02_recovery_mutate_occupancy.txt`**:
  #35 logged a run and a table the same day under the plain names, and `main` had them first.
  `task_plan.md`, `review-round3.md` and `review-round4.md` here name them as they were named then
- `main` also brought a rule: rebuild on the machine the bundle names (an Apple M4 Max). This
  branch's first logged run, on 2026-11-18, was made on the Apple M1 Max on a branch that did
  not have that rule (it was written on #35's branch that day, and `main` took it on
  2026-11-19), which is why `split`'s three shares had moved. That was a wrong turn only in
  hindsight; its log is kept under its `_02` name
- The alignment check failed on the merged code for a reason that came with `main`: #35 moved
  the refusal the row `bar_refuses` is anchored to in `data-raw/recovery_run.R` from line 103
  to 116, and the check, which is not a test, had not been run there. Renumbered (`e581372`)
- The logged run on the merged code, on the M4 Max, as #35 ran its own: the branch pushed, a
  fresh clone under `/tmp` there (not that machine's checkout), the script run from a copy
  under `nohup caffeinate -i` with its exit status beside it. 2026-11-20T00:08:18Z to
  00:24:51Z at `b322960`, exit 0. The six CSVs, the bundle and the log copied back with md5
  equal at both ends, 8 of 8. Five of the six CSVs are byte for byte `main`'s;
  `recovery_gof.csv` has the fifth scenario and its two columns, as on the branch. The check
  ran on 0 of 200 `stops` surveys. `data-raw/recovery_tables.R` then rewrote 9 tables, and
  against `main` only the table of the logged run and the goodness-of-fit table differ
- The mutation table on the merged code, the same way: 00:27:41Z to 02:29:30Z at `7cf4d3e`
  on the M4 Max (122 minutes), exit 0, its log copied back with equal md5. Its no-mutation
  baseline is the whole suite: 202 tests, 0 failed, 0 errors, 0 skipped. 236 of 236 defects
  noticed; 195 of 202 tests turned red, and the 7 under no row are the seven the notes give
  reasons for. Both clones on the M4 Max were removed; nothing under `/tmp/peek-21-*` is left
- Here: `devtools::check()` at `8d41265`, 0 errors, 0 warnings, 0 notes; the alignment check's
  planted defects at `f7a46be`, 104 of 104 as expected; lint with the merged branch in the
  scratch library, the same 2 long lines of the article; the article rendered from the new
  bundle, and the review copy republished at the same link (its build date is the one change)
- The merge was reviewed in rounds of its own (`review-merge*.md`). Round 1 ran the logged run
  cut down, the tables script, #35's new per-fit script, the penalised script it changed and six
  mutation rows in a copy: no
  defect in the code, and four slips in prose the resolution wrote or kept. Round 2: no defect
  in the code or the run's outputs, and three slips inside round 1's fixes (a pointer to the
  wrong table, "predates" where the code simply lacked the lines, and an evidence paragraph
  written ahead of two of its logs). Each fixed
- Round 3 of the merge's review ended it by enumeration: 198 facts in the prose the merge
  wrote and in the pull request's body, 168 hold, 24 cannot be checked from this machine or
  without running again (what was done on the M4 Max, the by-hand reds), 6 fail. The six are
  five slips, each fixed against its source: "before that rule existed", of the first logged
  run, where the rule was written on #35's branch 11 minutes earlier and this branch simply
  did not have it (here and in the PR body); "the four `review-round*.md` files", where two
  name the logs; "both new scripts of #35", where it added one; the notes' header, which no
  longer excepted the boundary rule's table from "written by the tables script"; and "Six of
  the new rows", about #2's rows, which now sat under #21's six. No defect was found in the
  code in any of the merge's three rounds. With the plan review and the branch's four rounds
  that is eight reviewer agents for this task
- Merged 2026-11-20T03:27Z as `182f97d` (PR #42), on a head whose three checks were green
  (`96c5557`). No release: an untagged development version, and the merge carried its NEWS
  line. Post-merge: R-CMD-check and pkgdown green on `182f97d`, and `gh-pages` built from it
- The owed check: the served article
  (`https://newgraphenvironment.github.io/peek/articles/occupancy.html`, fetched 03:43Z, HTTP
  200) carries the new paragraph, the table's fifth row reading "not run", its caption's new
  sentence and the build date 2026-11-20
- #11's branch (PR #43, open) owes a `gof_skip` method for a multi-scale fit now that the
  generic is on `main`: the task is in #11's body and in #21's, unticked, for that merge
