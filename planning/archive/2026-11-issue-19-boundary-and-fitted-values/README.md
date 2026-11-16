## Outcome

A fit no longer reports a precision it cannot measure at a boundary, and with covariates the
boundary check sees what the headline row does not. An estimate the boundary check flags keeps
its value and has `NA` for `se`, `lower` and `upper`, in `fit$estimates` and from `predict()`;
`fit$coefficients` keeps what the search returned. A parameter with a covariate has a second
row, `boundary_fitted`, which reads every fitted value: one within the check's distance of 0 or
1 whose interval, at the fit's level, reaches past one half fails. `predict()` holds each value
it returns to the same rule (`fitted_ratio()` in `R/utils.R`), so a stuck value has no interval
and the rest keep theirs. Every fit function ends in `fit_checked()`, the one place the checks
run and a flagged estimate is emptied. The headline row with covariates and the column name
`pass` both stay, with what each is said in the documentation. A hard design, `split`, holds
the rule live and in the logged run. The settled account is in `research/recovery.md` ("The
boundary, and what a fit reports there") and the alignment review's rows `se_delta` and
`boundary_reads_headline`, now aligned.

The owner decided the rule three times in one day, and each change came from a measurement:

- **At the gate**, the issue's wording (a slope's standard error larger than a multiple of its
  estimate) could not tell a runaway slope from one near zero. A probe showed it, and the owner
  chose a slope's standard error times its column's standard deviation.
- **After the plan review**, that rule was shown to miss a runaway level of a factor (433 of
  660 runaway fits flagged), because a dummy column's spread falls with the level's share of
  the survey. The owner chose the rule on fitted values.
- **After code-check round 2**, a test no mutation could redden led to a sound steep effect
  fitted with a quadratic, which the rule flags in up to half of fits at 150 sites. The flag is
  true of a site in the tail; the plan had blanked the whole parameter for it. The owner chose
  to blank the values that are stuck, not the parameter.

Three things learned:

- **A rule tried on one kind of covariate is not tried.** The gate probe used a continuous
  covariate only. A factor and a polynomial each broke a rule the probe had passed.
- **Run `/code-check branch` before the mutation table, and merge `main` before both.** A fix
  under `R/` after the long runs costs them again, and so does a merge that touches
  `recovery_sources`. Three mutation runs were started and stopped for those reasons before the
  one that counts.
- **A scripted edit that replaces "up to the next heading" deletes what sits between.** Two
  paragraphs of the alignment review went that way and were caught by review round 1.

## Measurement

- **The first rule against the kept one** (60 seeded surveys a row, 30 at 2,000 sites). On
  twelve runaway constructions the first rule flagged 433 of 660 fits and the kept rule 649.
  The kept rule misses 9 of 30 fits of `p ~ pass` at 2,000 sites. On 520 sound fits it flagged
  3, of which 2 are fits the headline row flags too; the question put to the owner said 460, a
  miscount of the same rows. At a slope of 3 on 60 sites it flagged 5 of 60.
- **A sound steep effect with a quadratic** (true slope 2.5, fitted `x + I(x^2)`): the
  `boundary_fitted` row failed in 29 of 60 fits at 150 sites, 12 of 60 at 300, 1 of 60 at
  1,000; fitted with the slope alone, 0 of 360 at slopes of 2.5 to 6. This changed what a
  failed row does: it blanks values, not the parameter.
- **Logged run at `61b569c`** (2,000 surveys a design, 16 min, with `main` merged in). No fit
  raised an error and every standard design meets the bar: largest bias 0.007, lowest coverage
  0.942, at most 0.0005 of fits flagged. Coverage of occupancy fell where fits sit at a
  boundary, since those rows now have no interval and count as misses: `low_p` 0.9165 to
  0.6350, `small` 0.986 to 0.9685, `rare` 0.9775 to 0.9635, `closure` 0.0525 and 0.5515 to
  0.0290 and 0.5280, `falling_p` 0.9945 to 0.9905, `falling_p_by_pass` 0.954 to 0.9535. Bias is
  unchanged. The plan review's own 2,000-survey probe gave the same coverages before the code
  was final, and three runs of the branch (at `b395688`, `267339b` and `61b569c`) agree.
- **The `split` design**: the fitted-value row flagged 1.000 of 2,000 fits, the headline row
  0.658 and the optimiser's code 0.949. Detection: bias -0.00002, coverage 0.948.
- **Mutation table at `401dad3`** (48 min): 96 of 96 defects noticed, 116 of 123 tests red
  under at least one; the other 7 are the classes `research/recovery.md` gives a reason for.
  Thirteen rows are this issue's.
- **Alignment check**: passes at `401dad3` with the tree as committed. Should change 2,
  differs by design 4. Its planted defects are 105 of 105 as expected, after one case's
  expectation gained the second guard that now sees it.
- **`/code-check branch`**: three rounds, 17 findings, 17 taken. Round 1, nine, none in the
  logic of `R/`. Round 2, three, two of them defects in `R/` (`predict()` with no rows on a
  flagged fit; a coefficient that is not a finite number), and the third the test that led to
  the per-row decision. Round 3, asked for the mechanism, five in prose and planning text; it
  ended on an enumeration of every sentence that states what loses its interval.
- **`R CMD check`**: 0 errors, 0 warnings, 1 note (future file timestamps). 123 tests pass.

Wrong turns kept: the gate's recommended rule was mine and was wrong for factors; the plan's
"a parameter with any failed boundary row loses every interval" was mine and was too wide; I
overwrote #18's alignment log of the day and restored it from `main`.

## Evidence

- `data-raw/logs/recovery_run/20261116_03_*`
- `data-raw/logs/bayesian_alignment/20261116_bayesian_alignment_check_boundary.txt`
- `data-raw/logs/bayesian_alignment/20261116_bayesian_alignment_check_planted-defects-boundary.txt`
- The three probes' code and output: `findings.md` here.

## Owed

- #11's body: its paragraph from "What this means for each model", saying the headline row, the boundary check and the boundary row are settled and how
- `/gh-pr-merge` is the owner's, one pull request at a time beside #22, #23 and #2

Closed by: PR for #19 (branch `19-what-a-fit-reports-at-a-boundary-and-wha`)
