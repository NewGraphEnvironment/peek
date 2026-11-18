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
- Next: Phase 2
