# Progress — Occupancy that shows it recovers the truth, and the pattern every model follows (#3)

## Session 2026-11-15

- Plan-mode exploration — phases approved by user. The first plan (five models, one PR) was
  rejected as too large; the approved plan narrows #3 to occupancy and the pattern, and files
  four issues for the other models.
- Created branch `3-models-that-show-they-recover-the-truth` off origin/main (`ffdc876`)
- Scaffolded PWF baseline from issue #3 with approved phases
- Next: start Phase 0
- Plan review spawned in the background at 23:03 UTC (Plan agent, findings to
  `planning/active/review-plan.md` when it reports).
- Phase 0 done: knowledge#216's body gained 13 sources, each resolved against Crossref; #3
  retitled and narrowed; #11 to #14 filed and attached to #9; #9's table reordered (#3, #11 to
  #14, #2, #5, #4, #8: the order of #11 to #14 against #2 is mine, not the owner's); #8's bar
  names the five issues, and its flip step 3 is now "remove `noindex`".
- Phase 1 done: `pk_sim_occupancy()`, the fit object (`R/fit-object.R`: constructor, `print()`,
  `predict()`), `pk_fit_occupancy()`. Tests written first and seen red ("could not find
  function"), then 126 passing; lintr 0; `check_pkgdown()` clean with a "The fit object" section.
  Two departures from the plan's wording, both small: the diagnostics table has a `parameter`
  column (a boundary check is per parameter), and a site with no visit at all is left out of a
  fit with a warning (unmarked drops it silently).
- Phase 2 done: `pk_diag_convergence()`, `pk_diag_boundary()`, `pk_diag_sample()`,
  `pk_diag_gof()`; every fit carries all nine rows. Tests first and seen red; 278 passing,
  lintr 0, `check_pkgdown()` clean.
- Plan review reported (4 blockers, 9 gaps, 5 ordering, 5 assumption, 2 scope, 5 acceptance):
  `review-plan.md`, with each finding's check and outcome in `findings.md`. B2 reproduced and
  fixed (two starting points). Phase 3 rewritten with fixed design numbers before any recovery
  result; live replicates raised from the gate's 300 to 1,000, the bar unchanged (to report).
- Next: Phase 3.
- Phase 3 done: the harness (`R/recovery.R`), eleven occupancy designs
  (`R/recovery-occupancy.R`), `test-recovery.R` (the harness on a stub with known bias and
  coverage) and `test-recovery-occupancy.R` (live, 1,000 replicates a design). 399 tests pass
  in 3 min 32 s. Every standard design meets the bar.
