# Progress — Multi-scale occupancy for eDNA that shows it recovers the truth (#11)

## Session 2026-11-18

- Plan-mode exploration — phases approved by user
- Created branch `11-multi-scale-occupancy-for-edna-that-show` off origin/main (`9d854e8`)
- Scaffolded PWF baseline from issue #11 with approved phases
- Gate decisions written into #11's body. Plan review spawned 2026-11-18T15:38:12Z (background, Plan type; findings go to `planning/active/review-11.md`)
- Phase 1: simulator tests shown red (9 of 9 errored with no simulator), then `pk_sim_multiscale()`; 61 expectations pass
- `tests/testthat/test-recovery-bundle.R`, "the occupancy bundle was built from the code as it is now", is red from this commit until Phase 7 rebuilds the bundle: `R/recovery.R` gained `recovery_sources$multiscale`, which moves occupancy's code digest
- Phase 2: `pk_fit_multiscale()`. The likelihood is kept on the log scale and has an analytic gradient (the score is the two state probabilities less what the model expects), so `optim()`'s Hessian is taken from gradients, not from differences of differences. Measured against `goccu()` 1.5.2 at 5 samples: log-likelihood equal, coefficients within 1.4e-4, standard errors within 2e-6. One fit of the 39 x 23 x 6 design takes 31 ms from both starts (mean of 20)
- Departed from red-first here: the fit was drafted before its test file, then the tests were written against the loop likelihood and `goccu()`; 258 expectations pass, the 23-sample test skips on unmarked 1.5.2. Each test is shown red in Phase 8
- `diag_sample.pk_multiscale` landed with the fit, since a fit cannot return without it; its tests are Phase 4's
- Found while testing: calling a `goccu()` fit's `nllFun` at other parameter values and then `vcov()` fails inside the test (`dimnames` length), so the helper reads the standard errors first
- Phase 3: `fit$states$site` and `fit$states$sample`, each held to the loop formula and to a finite-difference gradient. Plan correction: the plan said `state_checked()` needed no change. It did, by one arm: a state table's `parameters` may now be a list with a set per row, because an empty sample beside a positive one is computed from theta and p only, and a table-wide set would take its interval whenever occupancy is at a boundary (measured on a covariate that splits the sites: 99 such samples keep their interval, 236 at sites with no positive lose it). Occupancy's table passes one set as before; its mutation row `state-boundary-kept` was re-pointed at the new line
- Phase 4: the sample check's tests and the three goodness-of-fit methods. The statistic is held to a version that writes out every pattern of a sample's replicates. On one pair of surveys of 150 x 4 x 6 it is under 20 where the model holds and over 100 where half the samples have p 0.9 and half 0.15
- Phase 5: `pk_history_build(replicate = TRUE)`, tests red first (4 of 15 errored), then green. It lays the array's first two dimensions end to end and reuses `history_fill()` unchanged, so #2's mutation rows on that function still match. `vignettes/records.Rmd` no longer says the three-level shape is not built
- Plan review returned 2026-11-18T15:59Z (spawned 15:38:12Z). Its findings and the verdict of each are in `planning/active/review-11.md`. Two blockers confirmed by reading the code: the mutation script stops on any skipped test, and the 23-sample test is one; the goodness-of-fit CSV cannot hold two models. Phase 5 broke two of #2's history mutation rows (their source now occurs twice). Corrections are folded into Phase 6 and Phase 10 as checkboxes
- Next: Phase 6, the designs and the live recovery test
