## Outcome

The backlog pass of 2026-12-19: every one of the 32 open issues is placed in `planning/backlog.md`
(#146, the pass itself, is named only in its paragraph). One issue was new, #145 (which sites
`fitted$psi` holds where a site with no visit was left out), and it is a single; no move, batch or
closure was proposed. No move can start until pull request #128 merges, which frees move 13. The
bodies of #145 and #130 were corrected: #145's said the fit names no kept row, and it does; #130's
still waited on move 15, which had merged.

What was learned came from the review, whose findings were one step taken again and again: one member
is measured, and the sentence is then written for the whole set. `fitted$psi` stood for all of
`fitted`, both fits for the one a remedy changes, and a join by row number for every way to bind a
column. Listing every sentence, rather than reading for wrong ones, is what ended it.

## Measurement

- #145's premise holds in part. With 3 of 60 sites never visited, `fitted$psi` has 57 values and no
  names, and `states$site$site` gives each one's row of `y`; with 2 of 40 never sampled,
  `pk_fit_multiscale()` gives 38 the same way. So its smallest remedy is help text, with no logged
  run, where the issue had asked for a change to what the fit returns.
- The tests hold `fitted$psi` to that order in both fits: reversed, it fails one test in each. They do
  not hold occupancy's `fitted$p`: with its rows reversed, all 51 tests of `test-pk_fit_occupancy.R`
  pass. #145 now asks for that one expectation.
- A value joined or indexed by row number lands on the wrong site with no error (55 of 57, with sites
  3, 17 and 40 left out); added as a column it stops, unless the number kept divides the number of sites.
- Four review rounds: 1, 1, 3 and 0 findings. Round 1 asked for no new test of `fitted$psi`, since each
  fit has one; its correction then claimed that for all of `fitted`, which round 2 found wrong.

Closed by: the pull request for branch 146-backlog-sweep-2026-12-19
