# Review of 7bd0a00: the multi-scale rows read again after #68

## Read

- `git show 7bd0a00` (all three files), and the file as it was at `7bd0a00^`, row by row.
- `research/bayesian_alignment_multiscale.md`, whole, at `7bd0a00`.
- `R/pk_fit_multiscale.R` lines 1 to 720 (help page, `design_kept()`, `multiscale_data()`,
  `multiscale_terms()`, `multiscale_start()`, `design_search()`, `multiscale_keep()`,
  `multiscale_core()`, `multiscale_states()`, `diag_sample`), `R/recovery-multiscale.R` whole,
  `R/utils.R` 40 to 80, `R/pk_diag_convergence.R` 1 to 40.
- `git diff d13a138 7bd0a00` for `R/pk_fit_multiscale.R`, `R/recovery-multiscale.R`, `R/utils.R`,
  `R/fit-object.R`, `R/pk_diag_convergence.R` (changed lines), and the stat for the rest of `R/`.
- `research/recovery.md` 756 to 1242 (all of "Multi-scale occupancy"); `research/recovery.csv`
  and `research/recovery_starts.csv` read in R; `research/README.md` rows 18 and 19;
  `research/bayesian_alignment.md` rows `offset_refused`, `no_pooling`, `hessian_limit`, its
  sections on the refusals, "The models" and "Limits".
- `tests/testthat/test-recovery-multiscale.R` 1 to 230, `test-recovery-multiscale-designs.R` whole.
- `planning/archive/2026-11-issue-68-multiscale-open-questions/review-round1.md` (the scan's counts).
- Issue #88's body, and the titles and states of #38, #39, #40, #44, #49, #68, #81, #83, #85, #86.
- Rethinking pp. 61, 111, 254 and BDA3 pp. 293, 313, 356, 357 (top), 366 on their pages; `pg.py`
  searches of both books for orthogon, orthonormal, QR, collinear, standardi[sz], cent(er|re),
  rescal, reparameteri[sz], glitch, numerical, ill-condition.
- Run, in a clone at `/tmp/peek-review-reread/peek` (checked out at `7bd0a00`, since removed):
  `design_search()` on `~ x + I(x^2)` with x around 30; a fit of that formula against
  `poly(x, 2)`; `multiscale_keep()` on three inputs; each design's site detection by the test's
  own `meets_rule()` arithmetic; the Hessian the convergence check reads against the Hessian of
  the coefficients as written. Nothing was edited, staged or run in `peek-23`.

## Findings

- **`research/bayesian_alignment_multiscale.md:163`, "The rule was written before any result,
  which is the pattern's practice".** False since #68, and unchanged by this commit (item 6).
  One number of the rule was chosen after results: `R/recovery-multiscale.R:1-4` ("fixed in the
  plan ... before any recovery result of this code existed, but for one: the floor on site
  detection") and `:23-24` ("is not a number written before any result as the rest of the rule
  is"); `research/recovery.md:820` ("One number of it is not from #11's plan"). The same
  paragraph goes on to say so three lines later, and the row `standard_rule` (line 213) says
  "All but the first of those chances were written before the results", so the paragraph's
  opening sentence now contradicts its own row.

- **`research/bayesian_alignment_multiscale.md:57-61`, "the boundary and convergence checks ...
  are the pattern file's rows, and this model changes nothing in them".** Overstated since #40
  (item 6; the commit edited this sentence to add the refusals and left this clause). The check's
  code is shared, but which matrix it reads is now a choice made in this model's own file:
  `R/pk_fit_multiscale.R:473-477` ("The scale is chosen for the Hessian check, whose limit is
  one number") and `:551-552` ("The Hessian stays the search's (`convergence$hessian`): that is
  the scale its check reads"); the shared help page now carves the model out
  (`R/pk_diag_convergence.R:11-14`). Run on one survey of `psi ~ x + I(x^2)`, x around 30, 150
  sites: the `hessian` row reads 7.757 (the search's), where the Hessian of the coefficients the
  fit reports (the inverse of `fit$vcov`) has a smallest eigenvalue of 0.00021. The pattern's
  row `hessian_limit` says the standard error "comes from" the matrix the check reads; for this
  model the check reads one matrix and the reported standard errors are of another basis. No
  row of the multi-scale file says the convergence check reads the searched form: `search_form`
  gives the scaling ("a mean square of 1") and not what it was chosen for, and
  `covariance_from_hessian` says only that the covariance is carried back.

- **`research/bayesian_alignment_multiscale.md:242-245`, "each row's line was set again, and the
  rows whose code or rule had changed were read again (the search's form, the two starts, the
  covariance, the rule and its floor, the design made a hard case, and the two refusals ...)".**
  Two quantifiers that do not hold as written (item 5). (a) "each row's line": 32 of the 35
  rows carried over had their line changed; `no_false_positive` (`R/pk_sim_multiscale.R:125`),
  `sim_truth` (`:134`) and `visits_independent` (`R/pk_fit_multiscale.R:11`) have the line they
  had at `7bd0a00^` (compared row by row; the commit message itself says 32). (b) "the rows
  whose code ... had changed": the anchored line of `likelihood_no_prior` changed too (`d = d`
  to `d = searched`; its entry in `data-raw/bayesian_alignment_check.R` was edited in this
  commit) and it is not in the list. Its text ("searched by `optim()`") is still true, so this
  is the list being short, not the row being wrong.

- **`research/bayesian_alignment_multiscale.md:106-110`, "What is searched over matters too:
  ... and BDA3 computes a linear regression through the QR factorisation of its design".** The
  page is read correctly ("Compute the QR factorization, X = QR, where Q is an n × k matrix of
  orthonormal columns and R is a k × k upper triangular matrix", p. 356), but it does not
  support the lead-in it sits under. BDA3 gives the factorisation "To be computationally
  efficient", as a direct solve of a linear regression; nothing on the page is about a search or
  about accuracy. The row's own wording ("BDA3 computes a linear regression through the same
  factorisation") claims no more than the page says and stands. Same sentence, smaller:
  "large values and their squares give mistaken estimates even in well-known software" drops the
  book's hedges: "there are sometimes numerical glitches. Even well-known statistical software
  can suffer from these glitches, leading to mistaken estimates" (Rethinking p. 111).

## Checked and found true

Item 1, `search_form` and the new sentences of "Is the optimiser believed":
- Two or more columns are searched on Q of the QR over the rows with data times sqrt(n), sign
  fixed; one column, or rank short, is searched as it is (`design_search()`, lines 482-493; run:
  `crossprod(form) / n` is the identity, the first column is the column of ones, the second is x
  standardised by its population sd, `r` is NULL for one column and for a repeated column).
  Coefficients and covariance are carried back by `back` (lines 517, 553, 555). "the book's
  standardising, done inside the fit" holds for the linear term exactly.
- "a covariate squared without being centred gets the fit `poly()` gives": one survey run,
  log-likelihood equal to 12 digits; `recovery.md:1089-1091` has the 120.
- "the Hessian check failed in each of the 120 fits measured", "stopped short from both starts":
  `recovery.md:1070-1074`.
- "The coefficients of a covariate and of its square still move together, and the help page says
  so": help lines 87-88.
- Rethinking p. 111 is chapter 4 and says to standardise the predictor before a polynomial, for
  numerical glitches from large values and their squares or cubes. BDA3 p. 356 is chapter 14.
- **"aligned" is a fair verdict.** What the fit does achieves what Rethinking asks, for the
  reason Rethinking gives, and goes further (orthogonal, and carried back to the formula as
  written, which the book does not do). BDA3's page shows the factorisation is a standard way
  to compute a regression and no more. Other passages that bear, none contradicting the row:
  Rethinking p. 254 ("the large values on the raw scale will make optimization difficult", of an
  outcome scaled before `quap`), the closest thing in either book to "what is searched over
  matters"; BDA3 p. 293 ("The simplest way to reparameterize is by a linear transformation of
  the parameters", for an efficient Gibbs sampler, "The same arguments apply to Metropolis
  jumps"); BDA3 p. 366 (near-collinear data "supply little information about some linear
  combinations of the β's" and the coefficients' variance is high), which is the row's last
  sentence; BDA3 pp. 415-416 standardise inputs for a default prior ("It is the input variables,
  not the predictors, that are standardized"), about a prior's scale and not a search.

Item 2:
- `two_starts`: kept rule and the dropped start (`multiscale_keep()`, lines 499-501, 543; run:
  within the margin keeps "default", beyond it "data", a lone "data" is kept); 0 of 2,000 on
  each of the four standard designs and occupancy's 0.049 on `long_weak`
  (`recovery_starts.csv`); 46 of 600 (`recovery.md:1060-1063`; `review-round1.md:41-43`, theta
  0.9, 0.99, 0.997 and 1). "either search can stop at the ceiling short of the other":
  `recovery.md:1059-1060`.
- `covariance_from_hessian`: lines 553-558; states and `estimates` read the carried-back
  covariance on the designs as written (`multiscale_states()`, `at_mean()`).
- "the largest bias is +0.004 and the lowest coverage 0.943": from `recovery.csv`, over the 14
  rows of the four standard designs, max |bias| 0.00352 (theta, `stop_after_positive`), min
  coverage 0.9430 (p, `theta_covariate`). It holds with the states counted too (+0.004, 0.946).
- "35 sites with two samples a site ... on coverage" and "three samples a site at a site
  detection of 0.93": `recovery.md:1143-1162` (-3.0 at 0.96, theta's coverage 0.896 and the
  sample state's 0.891; +3.3, +5.9, +16.7 at 0.93). The 35-site survey is inside every part of
  the rule (theta solves to 0.855, sample detection 0.936).
- "a chance of 0.84": computed 0.8372. "the one standard design below it": computed site
  detection of the five once-standard designs, 0.974, 0.984, 0.988, 0.986 and `long_weak`'s
  0.837. "the tests name that floor as the one condition it breaks":
  `test-recovery-multiscale.R:93`. "psi +0.008 high", all three rows `meets_bar` TRUE.

Item 3: the row, the prose at 163-175, "What should change" and the header agree with
`recovery.md` "The floor on site detection" and with #88's body (two surveys, the same two; "A
rule of two parts" is its Proposed Solution; #88 open, #49 and #40 closed, #38 open).

Item 4: no sentence, list or count still names the two rows in the multi-scale file, the
pattern file, `research/README.md` or the check (grep for both names, for offset, pooling,
random-effect, and for the old counts twenty-six, eleven, 26, 11). The pattern's rows cite
`R/utils.R:61` and `:64`, which are the two `if` lines of `check_terms()`; "one helper both fits
call" is true (`pk_fit_occupancy.R:180-181`, `pk_fit_multiscale.R:234`, no other caller). Pages
357, 408 and 115 left the page list with them. One thing is left unsaid, not contradicted: the
removed `no_pooling` row carried a sentence of this model's own, "A site's samples share its
state, which is the model's own structure and not pooling across sites", and the removed
`offset_refused` "in each of the three formulas"; neither is in either file now, and the
pattern's two rows speak of occupancy's history (#3's review round).

Item 5: 37 rows, 24 under names the pattern file has and 13 not (computed from both tables);
verdicts 24, 5, 3, 2, 2, 1; four hard designs, three that miss and `long_weak` ("Three ... a
fourth"); "none of the logged fits on a standard design" (4 designs, 0 of 2,000 each); "most
rows" (35 of 37 are anchored in the three files #68 edited). README row 19 matches ("the four
hard designs" are four of the 13).

Item 6: beside the two findings above, nothing else read as stale. The rows anchored below line
600 of the fit file moved by a constant and their code did not change; `start_from_data` still
holds on the searched form (an intercept is the column of ones there, checked by the run).

/private/tmp/claude-501/-Users-airvine-Projects-repo-peek-23/caac0ba7-0df3-4ec6-9fe1-3b840c7edaf9/scratchpad/review-reread.md
