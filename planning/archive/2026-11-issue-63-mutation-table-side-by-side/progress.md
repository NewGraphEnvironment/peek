# Progress — Run the mutation table's rows side by side (#63)

## Session 2026-11-24

- Plan-mode exploration — phases approved by user
- Created branch `63-run-the-mutation-table-s-rows-side-by-si` off origin/main
- Scaffolded PWF baseline from issue #63 with approved phases
- Next: start Phase 1
- Plan review (Plan agent, after the baseline): no blocker; the exit-file race and the TEST line's order folded in (`review-plan.md`)

## Phases 1 to 3, 2026-11-24

- Phase 1, the side-by-side driver: `f8b0f16`, with the plan review's fixes `8402612`
- Phase 3, the comparison script: `f34fede`
- Phase 2, chosen rows three ways on the M1 Max (a first attempt at nine rows outrun by a loaded M1 Max,
  stopped, and used to show the interrupt guard), then twelve fast rows: SAME three ways, and a
  killed row read as stopped: `fabd08e`

## Phase 4, 2026-11-24 to 2026-11-25

- `/code-check branch`: round 1 two findings (`3337bb3`), rounds 2 and 3 clean (`5ba512b`, `06c5ff5`)
- Pushed `06c5ff5`; on the M4 Max, the side-by-side run (130.5 min) then `main`'s serial script
  at `4d14dbb` (268.5 min); both 537 of 537, the logs SAME row by row: `f276e84`, `1653038`
- The docs after the runs, reviewed: round 4 four findings and `main` merged in at `38da9ef`
  (#67's two rows run by id there), round 5 one, round 6 three, one inside round 5's fix; ended
  on round 6's enumeration of 15 anchored statements: `4975f66`, `ffa203d`, `bbd12f8`

## Phase 5, 2026-11-25

- `research/recovery.md`, `research/public.md` (the guard row met), `CLAUDE.md`, the log README
- Next: `/planning-archive`, then `/gh-pr-push`
