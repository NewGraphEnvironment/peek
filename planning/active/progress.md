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
