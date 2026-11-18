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
- Plan review spawned 2026-11-18T15:32Z (a `Plan` agent, in the background); findings go to
  `planning/active/review-plan.md`
- Next: Phase 2
