# Progress — The logged recovery run gives different third decimals on the two machines, on the split design (#35)

## Session 2026-11-18

- Plan-mode exploration — phases approved by user
- Two decisions taken at the gate: record the machine and commit the measured cause; name the
  machine by platform, OS, CPU, BLAS and LAPACK, never by host name
- Created branch `35-the-logged-recovery-run-gives-different` off origin/main
- Scaffolded PWF baseline from issue #35 with approved phases
- Phase 1: the tests, red at 15:37 UTC under `devtools::test(filter = "recovery$|recovery-bundle")`:
  `test-recovery-bundle.R:115` and `test-recovery.R:263` with `object 'recovery_machine' not found`,
  `test-recovery.R:276` with `object 'home_tilde' not found`; 157 expectations passed. The path
  helper has a test of its own, so the plan's one test in `test-recovery.R` is two
- Plan review spawned at 15:33 UTC (background, findings to `planning/active/review-35.md`)
- Phase 2: `recovery_machine()`, `machine_cpu()` and `home_tilde()` in `R/recovery.R`; the run
  and penalised scripts print the five fields, the run stores them as `built$machine`, and
  `recovery_tables.R` has a `built` table at a new marker under `research/recovery.md`'s header.
  The harness tests pass (15:42 UTC). The bundle's two stay red until Phase 5, as planned: its
  digest (`1a308d64...` now, `b345a61f...` in the bundle) and `built$machine` is NULL
- Shown red by hand: `Rscript data-raw/recovery_tables.R` against `main`'s bundle stops with
  "the bundle of occupancy does not say which machine made it", exit 1, `recovery.md` untouched
- Plan review back at about 15:43 UTC: no blocker, 17 findings, each probed and answered in
  `review-35.md`; 16 taken, one declined. The plan changed in Phases 2, 3, 5, 6 and 7, each
  change marked with its finding. Two are more than wording: the fits script's per-fit
  outputs for `split` are committed (the approved plan kept them out), and `recovery_run.R`
  says so when the bundle it replaces was made on another machine
- Phase 2's additions (`1d4290a`): `recovery_machine(home = )` with a test of its paths; the
  logged run's note when the bundle it replaces names another machine; both machines printed
  at the penalised run's "does not reproduce" stop. The penalised script run short
  (`5 hessian 100 camera_weeks`, 15:47 UTC): header prints the five fields, "nothing is
  written", tree clean after
- Phase 3: `data-raw/recovery_run-fits.R` (`300a16b`), which runs a design through
  `recovery_run()` itself and prints a line as the harness asks for each fit's quantities, so
  the guard is built in: its trailer is the run's own shares. Compare mode takes two outputs
  and runs nothing (the plan had it fit and then compare)
- The branch pushed at `300a16b` and cloned on the M4 into `/tmp/peek-35-run.6CkzmS/peek` (a
  clone, not a worktree: nothing of the M4's own checkout is touched). Under `bash -lc` both
  Macs have `LANG` and `LC_ALL` `en_US.UTF-8`, no thread variable and no `R_PROFILE_USER` set,
  and `Sys.getlocale()` the same; the M4's `Rscript` is `/usr/local/bin/Rscript`
- The three designs on both Macs, 15:50 to 16:01 UTC (M4: 20 to 40 s a design; here 2 to 6 min
  under load). `split`: this Mac's trailer is 0.947, 0.6585, 0.949 and the M4's 0.949, 0.658,
  0.948, the logged runs' numbers, so the lines are the logged run's fits. 579 of 2,000 fits
  differ in a column (551 in the log-likelihood at 5 decimals, 148 by more than 0.001, 65 by
  more than 0.01, the largest 0.49976; 421 in a coefficient at 4 figures; 248 in the estimate
  of p, 23 by more than 0.001, the largest 0.00639; start 9, code 10, failed checks 11,
  covered 2); 22 differ in a start, code, check or coverage. `camera_weeks` and `low_p`: the
  two outputs are the same line for line (md5 `e32a8430...` and `0213ed19...`)
- Shown red by hand, each exit 1: compare of two designs' outputs ("not of the same code,
  design, seed and surveys"); an output with no `finished` line ("its run did not end"); a
  run with `R/utils.R` edited ("commit the changes to R, DESCRIPTION, ... first")
- The comments on why a hard design differs by platform: none is contradicted (`low_p`, the
  psi = 1 design, is the same on both Macs, and the comments speak of another platform); each
  gains the measured case of `split`
- Phase 4: four mutation rows (`c462145`); every R file the branch changed lints clean (one
  long line of mine in `recovery_tables.R`, rewrapped); `devtools::document()` writes nothing
- Phase 7 brought forward where it does not wait on a run, so the review of the branch reads
  it: `research/recovery.md` (header, the `built` table under "## Occupancy", the cause in
  `split`'s bullet, the penalised tables' machine), the logs README, `CLAUDE.md`, `NEWS.md`.
  Left for after the runs: the generated table itself, and "Each guard shown red"
- The whole suite at `d56fcf6`, 16:02 to 16:15 UTC: 198 tests, 2 red, both the bundle's
  (`test-recovery-bundle.R:18`, the digest; `:116`, `built$machine` is NULL), 0 skipped
- `/code-check branch`, base `origin/main` at `9d854e8`. Each round's file is
  `planning/active/review-round<N>.md`
  - Round 1 (16:06 to 16:20 UTC, at `d56fcf6`): no bug; 3 fragile, all in
    `data-raw/recovery_run-fits.R`: a fit one output lacks dropped from every count, and
    lines never held to the surveys; "the same code" not covering the script's line format;
    the seed typed a third time. Fixed in `5bf84e0`: fits in one output only are listed and
    an output whose lines are not its surveys less its errors is refused; `fit_line()` is
    digested into the header; the seed and count come from the bundle, and the footer says
    whether the run reproduced the logged run's rows
  - The three designs run again on both Macs at `5bf84e0` (16:22 to 16:24 UTC): the same
    comparison (579; 22), and the footer reads "reproduced" on the M4 for all three and on
    this Mac for `camera_weeks` and `low_p`, "not reproduced" here for `split`
  - Round 2 (16:23 to 16:36 UTC, at `5bf84e0`): no bug; 2 fragile, both inside round 1's
    fix: the dirty-tree refusal did not name the bundle and CSVs the fix began to read; a
    line cut short was padded by `read.delim()` and compared. Fixed in `6b3e32c`, with one
    more of the first kind found by listing the script's inputs (`recovery_run.R`, which
    the code digest reads), numbers required in the two numeric columns, and the footer
    saying whether the code is the logged run's
  - Shown red by hand at `6b3e32c`, each exit 1: a fit's line lost ("1999 fit lines for 2000
    surveys"); another lines digest; a CSV edited and uncommitted ("commit the changes
    to ..."); a line cut to three fields (the read stops); a fit numbered 6.7; a
    log-likelihood of `x`. Whole outputs still compare to 579 and 22
  - Round 3 (16:37 to 16:50 UTC, at `6b3e32c`): no bug; 5 fragile, 3 inside round 2's fix. It
    named the mechanism (a claim about a whole, held by a hand-kept list of parts written
    apart from the code that reads or prints) and listed 36 places it reaches: 26 held, 6 did
    not, 1 fired late, 3 agreed with nothing holding them. Closed in `e630e50` by taking the
    second list away: a checksum of the lines; the logged rows from the bundle; the code, R,
    unmarked and machine each held to the bundle; the lines tallied to the harness's shares;
    every header line shown; `load_all(helpers = FALSE)` and `NAMESPACE`, `data` named in all
    three run scripts; the tables script holding its bundle to the CSVs
  - Round 4 (16:54 to 17:10 UTC, at `e630e50`): walked the 36 (34 hold, 0 do not, 2 no longer
    apply) and added 11: 2 did not hold, both inside round 3's fix (the checksum covered the
    fit lines and not the `#` lines; the tables script held 2 of the 6 CSVs), 3 agreed
    unguarded, 6 held. Closed in `cd4579a` and the commit after it: the last line is a
    checksum of every line before it; all six CSVs are held, and a seventh source stops the
    script; every field the bundle records is compared by name and an unknown one stops the
    run; every number in a line is written by `sprintf()`
  - Shown red by hand at `cd4579a`, each exit 1: a `# cpu` line, a `# share` line and the
    logged-rows sentence edited, an estimate cut, the checksum line gone, a line added after
    it (all: "its last line is not the checksum of the lines before it"); in a scratch copy,
    each of the six CSVs moved by one value ("are not of one run"), and a bundle with a field
    `blas_threads` ("this script holds no value to it"). A 40-fit `covariates` output compares
    with itself as the same, line for line
  - How the loop ended: on an enumeration, not a quiet round, since rounds 2, 3 and 4 each
    found something inside the fix before. The set is round 3's 36 rows and round 4's 11.
    After the last commit: 45 hold and 2 no longer apply. The candidate sets of the last
    fix, each listed by grep and not recalled: the `cat()` calls in run mode (2: `say()` and
    the checksum line); the values `fit_line()` writes (5 numbers, all `sprintf()`); the
    sources the tables script reads (7: six held, the penalised file another run's, an
    eighth a stop); the fields the logged run writes into `built` (7: commit and date set
    aside, the rest compared, an eighth a stop); the dirty-tree lists (3, the same four
    package paths in each). No round 5: five reviewer agents is the task's bound, and the
    last fix is covered by the lists above and by Phases 5 and 6, which run all four scripts
    to their end
  - One row is a stated limit, not closed (A5): what `load_all()` reads is named by hand
    (`R`, `DESCRIPTION`, `NAMESPACE`, `data`), and a package with compiled code or a
    configure script would have more to name. peek has neither, and the scripts say so
- The per-fit logs are made a last time after Phase 5, not before it: the script now refuses
  while the bundle or the CSVs are uncommitted, and its footer says whether the code is the
  logged run's, which is true only once the bundle is rebuilt
- `origin/main` had not moved at 17:13 UTC (`9d854e8`), so there was nothing to merge
- Phase 5: pushed `dda8c19`; the logged run started on the M4 at 17:14 UTC in a fresh clone
  (`/tmp/peek-35-run.2ZnGUe/peek`), under `nohup caffeinate -i`, log and exit status beside it
- The run ended at 17:35 UTC, exit 0, 21 minutes, with its seven `wrote` lines. A fresh clone,
  not a worktree, so the M4's own checkout was not touched
- The copy is the run's: md5 of the six CSVs, the bundle and the log equal at both ends (8 of
  8); `built$commit` is the pushed tip `dda8c19`; `digest` is the log's `code digest` line
  (`652becd8...`)
- No number moved. On the M4, `git status` after the run showed one file changed, the bundle:
  the six CSVs came out byte for byte as committed. Here, the bundle's constants
  (`descriptions`, `facts`, `rule`, `bar`, `gof_scenarios`) and its computed elements
  (`summary`, `flags`, `states`, `gof`, `starts`, `fingerprint`) are each `identical()` to
  `main`'s, 11 of 11; only `built` and `digest` differ
- `Rscript data-raw/recovery_tables.R`: 9 tables rewritten, and the diff of
  `research/recovery.md` is the 13 lines of the `built` table alone (Apple M4 Max, macOS
  Tahoe 26.6.2). The bundle and harness tests pass
- The run committed and pushed as `39f26ef`
- Phase 6, first the four new rows by id, on the M4 in a fresh clone of `39f26ef` (17:36 to
  17:38 UTC): 25 tests clean with no mutation, 4 of 4 noticed, and each row's `red:` lines
  name the tests it is for. `machine-no-cpu`: the machine test in `test-recovery.R`, the
  bundle's "says where it came from", and the digest test (which any edit to a source
  reddens). `machine-host` and `machine-blas-whole`: the machine test. `home-neighbour`: the
  home-directory test. That log is not kept: the full table prints the same lines
- The full table started on the M4 at 17:39 UTC (`/tmp/peek-35-mutate.paftFX`)
- The per-fit logs, a last time, at `39f26ef` on both Macs (17:37 to 17:39 UTC), replacing the
  ones of 15:50 UTC. The same comparison: `split` 579 fits differ in a column (start 9, code
  10, failed 11, covered 2, log-likelihood 551, coefficients 421, estimates 248; 148 and 65
  log-likelihoods apart by more than 0.001 and 0.01, the largest 0.49976; 23 estimates by
  more than 0.001, the largest 0.00639), 22 in a start, code, check or coverage;
  `camera_weeks` and `low_p` the same line for line. The fit lines' checksums are those of
  the first runs, so no number in the prose moves. Each output's footer: on the M4, the
  logged run's rows "reproduced" for all three and nothing "not the logged run's"; on this
  Mac, `split` "not reproduced" and `camera_weeks`, `low_p` "reproduced", with code, reps,
  seed, unmarked and R the logged run's and the machine not
- Shown by hand in a scratch copy on this Mac at `39f26ef`: the logged run's header prints its
  NOTE that the bundle it replaces was made on another machine, with that machine's five
  fields (stopped after its header; nothing written)
- The whole suite here at `39f26ef` (17:39 to 17:48 UTC): 198 tests, 0 failed, 0 skipped.
  `pkgdown::check_pkgdown()`: no problems. `devtools::check()` at `264376c` (17:48 to 17:57
  UTC): 0 errors, 0 warnings, 1 note (future file timestamps, a clock check)
- Phase 6: the mutation table on the M4 at `39f26ef`, 17:39 to 19:27 UTC (108 minutes): 198
  tests clean with no mutation, 230 of 230 noticed, 191 of 198 tests red under at least one
  row. The 7 under none are the seven `research/recovery.md` gives reasons for (a fit's print,
  three seeds, two of the naming scheme, the tagline): neither test of this branch is on the
  list. The log copied back whole (md5 equal at both ends); the M4's clone removed, and no
  `/tmp/peek-35-*` is left there
- Phase 7: "Each guard shown red" has the run. The rest of Phase 7 was written before the
  review of the branch, and its numbers were read against the final logs: none moved
- Phase 8: archived as `planning/archive/2026-11-issue-35-recovery-run-names-its-machine/`;
  PR #41 opened into `main` at 19:3x UTC, with the R&D line resolved from the tracking
  issues' titles
