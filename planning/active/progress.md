# Progress — Activity overlap that shows it recovers the truth (#13)

## Session 2026-11-22

- Plan-mode exploration — phases approved by user (three gate questions answered: the split, `a` and `b`, 200 resamples; a model recommendation asked for and added to the plan)
- Created branch `13-activity-overlap-that-shows-it-recovers` off origin/main (`14855f3`), in the worktree `peek-23` on m1; #13 claimed for it
- Scaffolded PWF baseline from issue #13 with approved phases
- Next: start Phase 1

## Phase 1, 2026-11-22 (open: two decisions before the owner)

- Completed: the machine change (overlap 0.3.9, suntools 1.1.0 on m1) and `Suggests`; the Plan
  review, returned and verified (`review-13.md`); Ridout and Linkie read in full; the prototype
  against both oracles and the recovery of the proposed designs (`findings.md`).
- Found: the percentile interval is kept by decision 10's rule; the paper's estimator misses
  the 0.02 bar on two of three standard designs; the paper gives no count for small against
  large samples; `pk_diag_boundary()` stops on a fit with no design.
- Commits: `c46a78f` (Suggests), this one (the record).
- Next: Phase 4's shared pieces, which do not depend on the owner's answer; then the question
  (the bias, the small and large count, the split issue's draft); #13's body after the answer.

## Phase 2, 2026-11-22

- Completed: `pk_sim_overlap()` with its tests, red first (56 expectations).
- Commits: `9a11754`.
