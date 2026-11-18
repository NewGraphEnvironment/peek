# Progress — Multi-scale occupancy for eDNA that shows it recovers the truth (#11)

## Session 2026-11-18

- Plan-mode exploration — phases approved by user
- Created branch `11-multi-scale-occupancy-for-edna-that-show` off origin/main (`9d854e8`)
- Scaffolded PWF baseline from issue #11 with approved phases
- Gate decisions written into #11's body. Plan review spawned 2026-11-18T15:38:12Z (background, Plan type; findings go to `planning/active/review-11.md`)
- Phase 1: simulator tests shown red (9 of 9 errored with no simulator), then `pk_sim_multiscale()`; 61 expectations pass
- `tests/testthat/test-recovery-bundle.R`, "the occupancy bundle was built from the code as it is now", is red from this commit until Phase 7 rebuilds the bundle: `R/recovery.R` gained `recovery_sources$multiscale`, which moves occupancy's code digest
- Next: Phase 2, the fit
