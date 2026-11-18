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
- Next: the three additions to Phase 2, then Phase 3
