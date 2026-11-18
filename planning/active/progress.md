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
- Next: Phase 2
