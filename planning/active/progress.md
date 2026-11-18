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
- Next: the suite's result, `/code-check branch`, merge `main`, then Phase 5
