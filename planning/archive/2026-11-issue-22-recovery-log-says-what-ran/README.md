## Outcome

The recovery log now says what ran. `recovery_run()` counts the fits on which each check ran
(`ran`), and a check that no fit ran gets no share (NA), where it used to get 0. A 0 read as a
check that ran 2,000 times and never failed, which is what goodness of fit showed on every
design, because recovery fits use `nsim = 0`. A new predicate, `recovery_refused()`, stops the
logged run when a standard design misses the bar or has a fit that raised an error. Before, the
refusal never read the error count. The tables script prints `not run` and a `checks run`
column. The article says its shares cover eight checks, held by a `stopifnot()` on the bundle.
`research/recovery.md` and the alignment review (`research/bayesian_alignment.md`) say the same.
In the review, `recovery_gof_off` moves to "no bearing" and `bar_errors_left_out` to "aligned".
Three mutation rows hold the new code.

Two things learned:

- **Run the logged run before the mutation table.** The table's baseline runs the whole suite,
  and that includes the bundle tests. Those fail after any change to `recovery_sources` until
  the bundle is rebuilt.
- **`n_pages` counts citations, not distinct pages.** In the alignment check, a page already
  listed still adds one when it is cited again.

The plan review caught both (`review-plan.md`). The settled findings are in
`research/recovery.md` (the harness section) and `research/bayesian_alignment.md`.

## Measurement

- **Logged run at `0448619`** (2,000 surveys a design, 15 min). Every standard design meets the
  bar, and no fit raised an error. `recovery.csv`, `recovery_gof.csv`, `recovery_starts.csv`
  and `recovery_designs.csv` are byte-identical to `main`.
- **`recovery_flags.csv`.** Every key and every share but goodness of fit's are unchanged.
  Goodness of fit goes from 0 to empty. `ran` is 2,000 for the other checks and 0 for goodness
  of fit, on all 11 designs.
- **The bundle's `summary`.** It differs from the previous build by at most 7.2e-11 (`mean`,
  `bias`, `bias_rest`) and 2.1e-12 (`mcse`). The code did not change, so this is floating-point
  variation between runs, below the CSVs' five digits.
- **Mutation table at `c87d6e4`** (33 min). 83 of 83 defects were noticed, and 98 of the 105
  tests turned red. The other 7 are the classes with stated reasons.
- **Alignment check.** The first run with `MD=` set had 9 failures, all expected: `n_pages` 124
  where 123 was pinned, and eight `file:line` cells that had moved. After the fixes it passed at
  `c427d7f` with the tree as committed. The tally is should change 4, aligned 28, no bearing 3.
- **`/code-check branch`.** Three rounds. Round 1 found that the article's number word would
  print NA past ten checks, and that is fixed. Rounds 2 and 3 were clean.

## Evidence

- `data-raw/logs/recovery_run/20261116_02_*`
- `data-raw/logs/bayesian_alignment/20261116_bayesian_alignment_check_recovery-log.txt`

Closed by: PR for #22 (branch `22-the-recovery-log-says-what-ran-a-check-n`)
