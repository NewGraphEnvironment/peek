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
- Phase 6 so far: the eight designs and both state truths in `R/recovery-multiscale.R`; `data-raw/recovery_run.R` finds a model's scenarios, simulator and fit by name, and `research/recovery_gof.csv` takes the union of the models' columns; `data-raw/recovery_tables.R` rewrote occupancy's 8 tables with no change (`git diff --stat research/recovery.md` empty); the live recovery test passes (317 expectations, 323 s). First-run numbers are in `findings.md`
- The mutation script takes a named list of expected skips, and 92 rows were added for the model, the row-wise state rule and the history array; three of #2's history rows were re-pointed. All 318 rows match their source once
- In flight since 2026-11-18T16:28Z: the 96 new and re-pointed mutation rows by id (a copy of the script, its own worktree; baseline 146 tests, 0 failed, 1 skip, the expected one); `/code-check branch` round 1, reviewer spawned 16:29:33Z, findings to `planning/active/review-round1.md`
- While they run: `data-raw/bayesian_alignment_check.R` passes on the branch; lint compared per file with `origin/main` shows 10 new lints, 8 of them names the installed peek does not have yet and 2 object names over 30 characters (`recovery_gof_simulate_<model>`), to be renamed once the reviewer is not reading the files
- A short provisional run of both models in a throwaway worktree (`recovery_run.R` with fewer goodness-of-fit surveys) showed the generalised script works end to end: occupancy's bundle has the same names, columns and types as the committed one, and the goodness-of-fit CSV holds both models
- The article is drafted against that provisional bundle (`vignettes/multiscale.Rmd`, with its `.bib`), and renders; it cannot build in the checkout until Phase 7 writes the real bundle. README, NEWS, CLAUDE.md and `_pkgdown.yml` name the second model
- `/code-check branch`, three rounds, each a fresh reviewer with its findings in `planning/active/review-round<N>.md`:

  | Round | Findings | Fixed | Accepted | Inside previous fix? |
  |---|---|---|---|---|
  | 1 (`e87e84e`) | 4: 1 bug, 3 fragile | 3 | 1 (the history array's shape, documented; the owner's to weigh) | n/a |
  | 2 (`7bd4c06`) | 4: 1 bug, 3 fragile | 4 | 0 | no |
  | 3 (`f759a91`) | 3 fragile | 3 | 0 | yes, 1: the article sentence round 2 rewrote |

  The loop ended on round 3's enumeration, not on a clean round: it named two mechanisms (one value in two forms; a claim wider than what is computed under it) and listed every member of each in the diff (`review-round3.md`, "The candidate sets, member by member"); the three that did not hold are its findings, and the one inside a fix now states only what the boundary check computes. With the plan review that is four reviewer agents on this task
- The by-id mutation run at `e87e84e` found one row unnoticed, `ms-state-inputs-own`, the same one round 1 found; a test now reaches that arm. Round 2 ran the other 75 new rows and all were noticed
- Lint with the branch installed in a scratch library: no lint the base does not have. `data-raw/bayesian_alignment_check.R` passes. `devtools::check()` waits for the bundles, which its tests read
- Filed #39 (the review of multi-scale against the two books) and #40 (a fit that stops short of its maximum on an uncentred polynomial, every check passing), both attached to #9's track
- Phase 7 started 2026-11-18T17:49Z at `d8c902b`: `recovery_run.R occupancy` then `multiscale`, from a copy of the script, logs `data-raw/logs/recovery_run/20261118_recovery_run_<model>.txt`. Nothing under `R/`, `DESCRIPTION` or `data-raw/recovery_run.R` is touched until both finish
- Next: read both logs; `git diff research/` after occupancy's run is saved to the scratchpad for the "occupancy did not move" check
