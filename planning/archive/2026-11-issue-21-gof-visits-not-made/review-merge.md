# Review of the merge of `main` (#35) into the branch for #21

Reviewed at `e581372` (merge `b322960`, parents `1536685` and `7824e91`), 2026-11-20, in two
detached worktrees of that commit, both removed afterwards. Nothing in the checkout was edited
but this file.

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: 38 headings read in full, 84 not read. Read: "Read-back shape must match
  write-back shape"; "`on.exit()` at a script's top level never fires"; "A `data-raw/` script
  must load the source tree, not the installed package"; "Regenerated binaries churn git even
  when nothing changed"; "Tests that silently do not run"; "testthat counts an uncaught error
  under `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block";
  "`$` on a list partial-matches, so a longer sibling key answers for a missing one";
  "`nzchar(NA)` is TRUE"; "`paste()` with a zero-length argument returns length ONE, not zero";
  "`strsplit()` drops a trailing empty field"; "`identical()` on two reader results tests the
  reader, not the file"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED
  package"; "CSV whitespace"; "`sort()` and `order()` collate by `LC_COLLATE`"; "A library call
  that dispatches on a global option is not a pure function"; "`identical(-0, 0)` is TRUE in R";
  "Never name a durable artifact by a hash the library reserves the right to change";
  "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames"; "`deparse(body(f))` excludes formal
  defaults"; "`deparse()` re-encodes non-ASCII"; "`tryCatch(warning = )` DISCARDS the value";
  "`match()` treats NA as a matchable VALUE"; "`expect_false(identical(x, y))` cannot fail when
  the two are different types"; "`unlist()` prefixes a `split()` group's name"; "`tolerance` in
  testthat is RELATIVE"; "`[[` on a named ATOMIC vector with an absent key is an error";
  "`data.frame()` recycles a scalar against a zero-length column"; "`tempfile()` lives in the
  session tempdir"; "testthat's failure snapshots land in `tests/`"; "Verify a float-formatting
  fix in its consumer"; "Rscript reads a script as it runs"; "`bind_rows()` of all-`NULL`";
  "`system2(stdout = TRUE)` warns on a non-zero exit"; "`c(name = x)` keeps `x`'s own name";
  "`read.delim()` quotes by default"; "`load_all()` runs every `.R` file at the top of a
  package's `data/`"; "`ifelse()` with an all-NA test returns a logical vector".
- `code-check-shell.md`: 5 headings read, 67 not read. Read: "`git diff a..b` compares TIPS";
  "git pathspec excludes: use the long form"; "`git checkout <path>` restores from the index";
  "Git plumbing calls whose default answers a different question"; "`git worktree prune`
  deregisters every missing worktree in the repo, not only yours".
- `code-check-spatial.md`: 0 headings read, 94 not read (nothing spatial in this merge).
- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and 4 more
  in full: "Do not edit files a long test run is reading"; "Documentation Staleness"; "A link
  to a repo-hosted artifact must be *tracked*, not merely present"; "An assertion that matches
  an interpolated value cannot see the claim around it". 20 not read (the rest of "Rules that
  stand alone", "Security", "Spreadsheets and PDFs").

## Findings

No defect in the code. The two changes work together, run end to end (below). Four findings,
all prose, all in text the hand resolution wrote or chose.

- **[severity: fragile]** `data-raw/logs/recovery_run/README.md:54-55` — "From 2026-11-18 the
  header of a run or a penalised run names the machine it was made on" was true on `main`
  and is not true of the merged directory: `20261118_02_recovery_run_occupancy.txt`, which the
  next paragraph (`:57`) introduces, started 2026-11-18T16:15:49Z at `7a4e84e` and its header
  (lines 1 to 9) has no `platform`, `os`, `cpu`, `blas` or `lapack` line. So a reader cannot
  tell from the date which pattern a file follows, and `:59` ("It was made on the Apple M1
  Max") states a fact the log it describes does not carry. It needs "from peek#35's run of
  2026-11-18 (`20261118_recovery_run_occupancy.txt`)", or a clause that the `_02` run of that
  day predates it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/recovery.md:58-59` — "The logged run every table in this
  section but the penalised ones is from" is `main`'s sentence, kept by the resolution, and it
  restates the claim round 4 of this branch's review found false and fixed in the header
  (`progress.md`, round 4, item 1: "a ninth, the boundary rule's, is from #19's probes"). The
  resolution took `main`'s header, which dropped the fixed wording ("the six tables … not the
  two penalised tables, nor the table of the boundary rule"), so the over-claim is back: the
  table at `research/recovery.md:247` ("Fits flagged, of 60 seeded surveys a row") is in
  "## Occupancy", is not a penalised one and is not from the logged run.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/recovery.md:499-512` — this branch's mutation paragraph,
  put back after `main`'s (`:485-497`), now reads against it in two places. (1) `:506-507`,
  "The run took 3 hours 29 minutes by its own stamps, where the one before it took 89 minutes":
  the run the text now gives just before it is #35's, of 108 minutes (`:488`); the 89 minutes
  is #20's (`20261117_02_recovery_mutate_occupancy.txt`, 04:28:13Z to 05:57:04Z). (2) `:503`,
  "all 232 defects", follows "all 230 defects" (`:487`) and "#21 added six rows" (`:499`):
  230 and 6 do not give 232. Each count is true of its own branch (226 rows before either,
  230 at `39f26ef`, 232 at `b7b5038`; the logs' own headers say so) and neither run held the
  other's rows, which the log README says (`:64-65`, "before `main` was merged in") and this
  paragraph does not. The two runs also overlapped (16:45Z to 20:14Z and 17:39Z to 19:27Z, on
  the two machines). The merged table has 236 rows and has not been run, so the paragraph is
  due an edit when it is; name #20's run for the 89 minutes and say which table each count
  is of.
  - **Rule:** none (the nearest is agent-operations §3, "A relative descriptor is meaningless
    without its anchor", which is not one of the checklist files)

- **[severity: fragile]** `planning/archive/2026-11-issue-21-gof-visits-not-made/` — the two
  logs were renamed and this archive, which the merge did not touch, still names them by the
  plain names, which now hold #35's runs, so each pointer resolves, to the wrong file:
  `README.md:71` ("## Evidence": `data-raw/logs/recovery_run/20261118_*`, which now matches 9
  files, 2 of them this issue's, `20261118_02_*`); `task_plan.md:142` and `:147` (the logged
  run "logged to `…/20261118_recovery_run_occupancy.txt`", the mutation run to
  `…/20261118_recovery_mutate_occupancy.txt`: those are now `dda8c19`'s run and `39f26ef`'s
  230 rows); and, as a record of what was checked, `review-round3.md:86`, `:133` and
  `review-round4.md:123`, `:183`, `:202`, `:302`, `:310` (row L9 says "232 mutations at
  `b7b5038`" of a name whose file now says 230 at `39f26ef`). `progress.md` has no entry for
  the merge or the rename. The review files are a record and are better left as written; the
  README's evidence line and a `progress.md` entry giving the rename are what a later reader
  needs. The reverse holds once: `planning/archive/2026-11-issue-35-recovery-run-names-its-machine/README.md:74-76`
  cites `20261118_*` with "the logged run (`_recovery_run_occupancy.txt`) and the mutation
  table (`_recovery_mutate_occupancy.txt`)", and that glob and those suffixes now match
  `20261118_02_*` as well.
  - **Rule:** code-check.md "Written data outlives the fix"

Nothing else in the tracked tree names the two plain log names meaning this branch's runs:
`research/recovery.md:489` and `:504` and the log README `:57`, `:63`, `:64` each name the
right file.

## What the rerun's outputs will meet (checked, not findings)

Run on this machine (Apple M1 Max, macOS 15.6.1, R 4.5.2, unmarked 1.5.2), in a worktree of
`e581372`.

- **One run, end to end.** A copy of `data-raw/recovery_run.R` with only `gof_datasets <- 3L`
  and `gof_nsim <- 9L` changed, at 400 surveys a design: exit 0, six CSVs and the bundle
  written, the `NOTE` about replacing another machine's bundle printed (the bundle it replaced
  was `main`'s, of the M4 Max). `recovery_gof.csv` came out with `stop` as `TRUE`/`FALSE`,
  `ran` as `3` and `0`, and the fifth row's `rejected` and `median_p` empty.
- **`one_run()` returns TRUE for a bundle and CSVs of one run.** `data-raw/recovery_tables.R`
  then ran unchanged: "rewrote 9 tables", the `built` table of the new bundle, the gof table
  with six columns and the fifth row `| … | 3 | 0 | 9 | not run |  |`. The logical column
  goes through `as.character()` on both sides, the integer and the two `NA`s through the
  numeric arm.
- **And FALSE when they are not.** Four edits to that `recovery_gof.csv`, one at a time, each
  confirmed to have changed the file: `stop` `TRUE` to `FALSE`; `ran` 0 to 1; the empty
  `rejected` to 0; a `median_p` 0.2 to 0.21. Each stopped the tables script with "the bundle
  of occupancy and research/recovery_gof.csv are not of one run"; restored, it ran again.
- **The bundle test.** `tests/testthat/test-recovery-bundle.R` against that bundle: 2 of 4
  tests red, both because the run was cut down (the digest is of the cut-down copy; 400 is
  under 2,000). The test holding the scenarios, `stop`, `ran` and the two `NA`s (28
  expectations) and `main`'s machine assertions passed.
- **The digest the rerun must record** if it runs at `e581372` under R 4.5.2:
  `bde8f78b2a19189c4a4f2bb8d8034614` (its log's `code digest` line). Printed by
  `recovery_code_digest("occupancy")` here and by the per-fit script's header.
- **`data-raw/recovery_run-fits.R`** (a copy with only `bundle_path` taken out of its
  clean-tree list, since the new bundle was uncommitted in the copy): `camera_weeks` and
  `split` at the bundle's 400 surveys, exit 0, "the logged run's rows for this design:
  reproduced", "the logged run's: reps, seed, unmarked, r, machine | not the logged run's:
  code" (the cut-down copy's digest, as it should say). Compare mode on one output against
  itself: 0 differences. Nothing it reads of the bundle (`built`, `digest`, `summary`,
  `flags`) was changed by #21.
- **`data-raw/recovery_run-penalised.R 20`** at `e581372`, clean tree: exit 0, the machine in
  its header, "a short run … nothing is written". It reads `recovery.csv` and
  `recovery_flags.csv` only, whose columns #21 did not change.
- **`helpers = FALSE`.** The logged run's block for #21 uses `pk_fit_occupancy()` (exported)
  and `recovery_gof_simulate`, `recovery_gof_occupancy` (fetched from the namespace); nothing
  from `tests/testthat/helper-*.R`. `git status -- … data …` with no `data/` exits 0.
- **The mutation table.** Parsed from `data-raw/recovery_mutate.R`: 236 rows, every row with
  the same five fields, no duplicate id, every edit a pair, every source text found exactly
  once in its file at `e581372` (the script's own `count_fixed()`), every `tests` filter
  matching a test file. Six rows run with the script itself, three of each change
  (`gof-skip-only-pure`, `gof-skip-none-left`, `gof-skip-default`, `machine-host`,
  `machine-blas-whole`, `home-neighbour`): base 36 tests clean, 6 of 6 noticed, each by the
  test it is for. Rows naming `recovery-bundle` cannot run until the bundle is rebuilt.
- **The suite but its 20-minute file** (16 files, with the cut-down bundle): 185 tests, 0
  errors, 0 skips, red only the two bundle tests above.
- **The alignment check** (`data-raw/bayesian_alignment_check.R`) at `e581372`: PASS, 53 rows,
  34 numbers. Again with `main`'s `recovery.csv`, `recovery_flags.csv` and `recovery_states.csv`
  put in the copy, which is what a rerun on the M4 Max should write for `split`: PASS. Each of
  the 54 distinct `file:line` citations in `research/bayesian_alignment.md` names the same
  line text at `e581372` as at the branch's parent, but `data-raw/recovery_run.R:116`, which
  `e581372` renumbered on purpose (line 116 is the `stop()` it means).
- **NEWS.md**: both bullets, each once. **CLAUDE.md**: both changes' sentences, no overlap.
- **The `_02` logs** are byte-identical to the branch's two logs under their old names, and
  the plain names hold `main`'s, byte-identical to `main`'s. Of the log README's new paragraph
  (`:57-65`), read against the logs: the first run for #21 at `7a4e84e`; the fifth scenario
  not run on any of 200; the four before it 0.040, 0.545, 1.000, 0.130 as in `20261117_02_…`;
  `split`'s three shares 0.949, 0.947, 0.6585 and no other printed number different from
  `20261117_02_…`; made on 2026-11-18, the day before `main` took #35 (PR #41, 2026-11-19);
  232 mutations at `b7b5038`. All hold.

## For the commit that brings the rerun in (the tables script does not rewrite prose)

- `data-raw/logs/recovery_run/README.md:61-62`, "Its CSVs and bundle were replaced by the run
  made after `main` was merged in": true once that run is committed; it names no log yet.
- `research/recovery.md:365-366` gives `20261117_02_recovery_run_occupancy.txt` as the log
  behind `recovery_states.csv`, and the header's "Verified" is 2026-11-18: both `main`'s, both
  older than the rerun.
- `main`'s prose gives `split` as 0.658, 0.949, 0.948 and 0.986 (`:167-168`, `:339`) and says
  the penalised tables' unpenalised rows are `recovery.csv`'s, reproduced (`:574-575`). Those
  hold only if the rerun is on the M4 Max; the logged run prints its `NOTE` if it is not.
- The merged mutation run is of 236 rows; see the third finding for the paragraph it lands in.

## Addendum: the rerun's outputs reached the checkout while this was being written

The checkout read clean at 2026-11-20T00:25:36Z, after both of my worktrees were removed. At
00:27Z it held, uncommitted and not made by this review, a new log
`data-raw/logs/recovery_run/20261120_recovery_run_occupancy.txt` and changes to the bundle,
`research/recovery.csv`, `recovery_flags.csv`, `recovery_states.csv` and `research/recovery.md`
(file times 00:26Z). Read only, as they stood at 00:27Z:

- The log's header: commit `b322960`, code digest `bde8f78b2a19189c4a4f2bb8d8034614` (the
  digest predicted above; `e581372` differs from `b322960` in `research/bayesian_alignment.md`
  alone, which is not a source of the digest), 2,000 surveys, Apple M4 Max on macOS 26.6.2,
  no `NOTE`, started 00:08:18Z and finished 00:24:51Z. Its gof lines: 0.040, 0.545, 1.000,
  0.130, and "the check was not run on any of 200 surveys".
- `recovery.csv`, `recovery_flags.csv`, `recovery_states.csv`, `recovery_starts.csv` and
  `recovery_designs.csv` in the working tree are byte-identical to `main`'s (`7824e91`), and
  `recovery_gof.csv` is unchanged from the branch's. So the inference listed under "Not
  checked" below holds as measured: #21 moved no design's number, and `main`'s prose for
  `split` is true of these CSVs.
- `research/recovery.md`'s only changes are the two tables the script rewrites: `built` now
  gives `b322960` and 2026-11-20T00:24:51Z, and the gof table has its six columns and the
  fifth row, `| 200 |   0 | 99 | not run |  |`. So `one_run()` passed on the real outputs.
- The four findings stand as written; none is touched by these outputs. The second section
  above ("For the commit that brings the rerun in") now applies: the log to name is
  `20261120_recovery_run_occupancy.txt`.
- Not run against these outputs: the bundle test, the suite, the article. The tree was not
  mine to run in, and it may still be changing.

## What I ran, and what I could not check

Ran: the cut-down logged run (about 2 minutes); `data-raw/recovery_tables.R` six times (one
good, four planted, one restored); `test-recovery-bundle.R` and every other test file but
`test-recovery-occupancy.R`; `recovery_run-fits.R` twice and its compare mode;
`recovery_run-penalised.R 20`; six rows of `recovery_mutate.R`; the alignment check twice; a
parse of the mutation table; `git grep` for the log names and for `file:line` citations; the
heads and summary lines of the four logs of 2026-11-18 and a diff of the two logged runs
against `20261117_02_…`.

Not checked:

- `tests/testthat/test-recovery-occupancy.R` and the full logged run, as asked.
- The full mutation table on the merged code, and its count of tests (the 236 rows are
  counted; the suite's total is not, since the 20-minute file was not run).
- The article (`vignettes/occupancy.Rmd`) built against a merged bundle: not rendered, since a
  cut-down bundle fails its guards for reasons of size. `main` did not change the article and
  it reads nothing of `built$machine`.
- `R CMD check`, pkgdown, lintr.
- That the rerun's numbers for the twelve designs equal `main`'s: inferred from #21 changing
  no design, not measured (it needs the M4 Max).
- One thing older than the merge, noted and not a finding of it: `research/recovery.md:514`,
  "Six of the new rows restore a guard …", is about #2's rows and sat directly after "#21
  added six rows" on the branch too, and after #35's paragraph on `main`.
