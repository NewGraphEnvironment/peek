# Progress — Carry the probability that a site holds the species on the fit (#20)

## Session 2026-11-17

- Plan-mode exploration — phases approved by user
- Gate: four questions answered by the owner (place and name, interval, #19 merged, no share
  of sites); a read-only probe of the interval is in `findings.md`
- Created branch `20-carry-the-probability-that-a-site-holds` off origin/main at `f3ccce6`
- Scaffolded PWF baseline from issue #20 with approved phases
- Next: start Phase 1
- Phase 1: tests written and run red before any code under `R/` changed (02:40 UTC): the
  summary reporter stopped at its first ten failures, all in "a fit carries its unseen states"
  and "the state table has one row per fitted site" (`fit$states` is NULL)
- Plan review (Plan agent) returned in about six minutes: one blocker, confirmed and fixed
  (the `@export` tag), and G1 taken as a change to the rule; verdicts in `findings.md`
- Phase 2 and the harness half of Phase 3 in `0697518`: `fit$states$site`, `state_checked()`,
  the `states` summary of `recovery_run()`; the three test files green
- Next: the designs' `states` and their live tests (Phase 3)
