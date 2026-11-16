# Review round 5: the fixes made since round 4

Reviewed: `git diff b2ba6e7 78fe491` (planning files left out), at 78fe491. Work was done in two
detached worktrees and one scratch clone, all removed; the checkout was not written to except
this file. While the review ran, HEAD moved to 23723dc ("Rebuild the recovery bundle at
7e26076"); that bundle was read with `git show` only (item 3).

Started 2026-11-16T03:09Z, written 03:33Z. R 4.5.2, unmarked 1.5.2, testthat 3.3.2, waldo 0.6.2.
Probe scripts and logs: `/private/tmp/claude-501/-Users-airvine-Projects-repo-peek/de366382-ddcf-4999-a413-0e6a1d984911/scratchpad/cc/r5/`.

## Checklist read

- `checklist_index.md`: all four indexes (Python, R, Shell, Spatial) and `code-check.md`'s, in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (evidence tables left out).
- `code-check-r.md`, in full: "A library call that dispatches on a global option is not a pure
  function"; "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file";
  "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default";
  "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it
  looks"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package";
  "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is
  undeclared".
- Earlier rounds: `review-round4.md` consulted for what each fix answered.

## 1. Visit covariates at visits not made (`fill_unmade()`)

Ran `r5/probe_fill.R`: 150 sites x 5 visits, 22% of visits not made, the first site's first visit
not made, 39 fits. Each was compared with (a) `unmarked::occu()` on the user's own data where it
can fit, and (b) an independent likelihood maximised with `optim()` on a design built from the
visits made only.

- Agree with both to optimiser noise (log-likelihood within 1e-5, fitted p within 3e-4): a plain
  double, with the covariate complete, NA at visits not made, and -999 there; `poly(x, 2)` in all
  three; `poly(raw = TRUE)`; `I(x^2)`; `log()` (a placeholder that would be a log of a negative
  number never reaches it); `cut()` with given breaks; integer; `factor()` of an integer, with NA
  and with a placeholder 99; logical; character with NA and with a placeholder level; a constant
  covariate (standard error not finite, as it should be); `elev * temp` with a site covariate; a
  visit column never made (its `factor()` level is dropped, 4 coefficients); sites with no visit.
- `predict()` after `poly()` and `scale()` matches `unmarked::predict()` on new data (estimates
  within 2e-4), and `predict()` at the covariate's own values returns the fitted p exactly
  (0 for `scale()`, 5e-16 for `ns()`), so peek's design, unmarked's design and the stored
  `predvars` are one basis. unmarked's `getDesign()` builds its detection design over every
  site-by-visit row of `obsCovs`, the rows peek's `long` has, so the two cannot disagree.
- The goodness-of-fit check runs on a `poly()` fit with visits missing (19 surveys refitted).
- Restored defect: row `visit-fill-na` turns the new test red (an error from `poly()`), and
  `levels-visit` turns red both that test and "a factor level that occurs only where there is no
  data costs the fit nothing".
- **Not the same as before the fix:** every term whose basis is computed from the column's
  values. Finding 1.
- `poly()` when the first value made is far from the rest: the same model, a worse-conditioned
  basis. Forced to 6 or 8 sd, the optimiser stops 0.02 to 0.37 short and the optimiser check
  flags it in 3 of 4 runs (`r5/probe_fill2.R`). On a skewed covariate with nothing forced (200
  surveys, lognormal) peek's `poly()` fell short in 7 and `occu()`'s own `poly()` in 7, every one
  of peek's flagged, so this is `poly()` on skewed data and not the fill. Not a finding.
- The fill's own property (from a visit that was made) has no red arm. Finding 5.

## 2. The goodness-of-fit test with missing visits

- Correct code, the test's count over 24 seeds (57, 1 to 23): 0, 1 or 2 rejected of 20, never
  more; at the test's own seed, 0.
- `sim[is.na(y)] <- NA_integer_` deleted (seeds 57, 1, 2): 20 of 20 each time.
- The test file against the deleted line: 2 failures in that block, the `is.na()` comparison at
  line 109 and **`Expected rejected <= 6. Actual comparison: 20.0 > 6.0` at line 121**. The count
  assertion fires on its own, and 6 sits 4 above the worst correct run and 14 below the defect.

Clean.

## 3. The code digest

- **`devtools::test()`**, worktree and the mutation script's worktree: compared, and passes on a
  bundle rebuilt there (`recovery_run.R` at 400 replicates, the goodness-of-fit loop cut down).
- **`R CMD check`** on a tarball of that tree: `SKIP 1 ... not run from a source tree (1):
  'test-recovery-bundle.R:8:3'`, `FAIL 0 | PASS 498`, Status OK. `peek.Rcheck/` holds
  `00_pkg_src`, `peek`, `tests` and no `R/`, so `test_path("..", "..")` cannot find a source file
  there. It cannot fail a check on CI.
- **Stable between sessions:** the building session (`Rscript`, root `.`), a later `--vanilla`
  session and the test session (root `tests/testthat/../..`) all gave `8a747c38...`; so did
  `LC_ALL=C`. `digits`, `OutDec`, `width`, `keep.source`, `useFancyQuotes` and `encoding` do not
  move it. **`scipen` does.** Finding 3.
- **What moves it** (`r5/digest_claims.R`): a comment, a blank line, a roxygen line, a reflowed
  call, `0.90` to `0.9`, and a file outside the list leave it the same; a number, a default
  argument, an error message's text, and the run script's `seed` or `gof_datasets` change it. As
  claimed.
- **Rows:** `bundle-hard-moved` turns red the digest test alone, as it is meant to. The five
  older `bundle-*` rows and `bundle-scenario-size` turn red both the digest test and the
  behaviour test, so the test that runs on CI is still shown red by its own rows.
- **The bundle now committed (23723dc):** digest `8a747c38...`, equal to the digest of that
  commit's sources. It records commit 7e26076; no listed source differs between 7e26076 and HEAD.
- **The digest is read when the run ends, and for the script it reads the repo's copy.**
  Finding 2.
- **The skip under another R** is an escape hatch, and a visible one: after an R upgrade the
  exact check prints a skip until the next logged run, and the mutation script refuses to start
  on any skip. Not a finding.
- Not measured: Windows. The digest is the md5 of a text file `writeLines()` writes, so its line
  ending is the platform's.

## 4. The goodness-of-fit scenarios held whole

`bundle$gof_scenarios` is identical to `peek:::recovery_gof_occupancy()` on the rebuilt bundle,
under `devtools::test()` and under `R CMD check`. Row `bundle-scenario-size` (200 sites to 150)
turns the behaviour test red. The scenarios are literals, so `identical()` holds across platforms.

Clean.

## 5. One reader of citation keys

- On the article as it stands, `cited_keys()` returns the 8 keys of `occupancy.bib`, no more and
  no fewer. The only other `@` in the file is inside the setup chunk (line 24), which is left out.
- A key missing from the `.bib` stops the build with `all(cited %in% in_bib) is not TRUE`:
  under `rmarkdown::render()` as `[@k]`, `[@a; @k]`, narrative `@k`, `[see @k, p. 3]` and
  `[-@k]`; under `R CMD build` as `[@k]`, `[@a; @k]`, narrative and with a locator. The
  unchanged article renders and builds.
- `R CMD check` on the built tarball: "checking for unstated dependencies in vignettes ... OK",
  "re-building of vignette outputs ... OK", Status OK. `peek:::` in the vignette is not a problem.
- `keys-yaml` turns `test-utils.R` red.
- Seen and not a finding: a key cited inside a caption string built in a chunk is cited by
  pandoc (`Citeproc: citation nokey2020Missing not found`, and the build goes on) and is not read
  by `cited_keys()`. The article has no such citation.

Clean.

## 6. The mutation script

- Ran 21 rows in a clone holding a rebuilt bundle: the 13 added after round 4, the 3 rewritten,
  and the 5 older `bundle-*` rows. All 21 NOTICED, each with at least one named test red and no
  crash. None is an equivalent mutation.
- `harness-mcse` is noticed by the changed assertion of item 7.
- Test names as a key: no description repeats within a file (parsed, 13 files), the key carries
  the file, and the six tests made in a loop carry the design's name. A test that errors is
  counted red; one skipped under a mutation, or not reached, stays on the "under none" list.
- **`base$all` holds the tests of the files a row names, and two files are named by no row.**
  Finding 4.

## 7. The changed assertion

`waldo:::num_equal()` divides by the mean of `|y|` over the elements that differ only when that
mean is above the tolerance, so the weakness needs a tolerance larger than the numbers compared.
Every other tolerance under `tests/testthat/` is 1e-4 or smaller (39 lines), against fitted
probabilities, coefficients, log-likelihoods and counts; where a compared value is 0 the
comparison is absolute at 1e-8 or tighter, which is strict. No other assertion has it.

Clean.

## Findings

- **[bug]** `R/pk_fit_occupancy.R:179` and `:204` — a formula term whose basis is computed from
  the covariate's values is now computed over a column in which every visit not made repeats one
  value, so the coefficient, or the model, is no longer the one the formula names or the one
  `unmarked::occu()` gives. **INSIDE fix 1.**
  - Measured (`r5/scale_by_commit.R`, `r5/probe_fill4.R`): 150 sites x 5 visits, 30% of visits
    not made, the covariate complete, the first value made an ordinary one.

    | term | peek at 78fe491 | `occu()` on the same data | peek at 479fc9b (round 2) |
    |---|---|---|---|
    | `scale(temp)`, coefficient | 0.656 | 0.766 | 0.766 |
    | `I(temp > median(temp))`, log-likelihood | -236.25 | -241.28 | -241.28 |
    | `splines::ns(temp, df = 3)`, log-likelihood | -232.337 | -232.280 | -232.280 |

  - Why: the sd of the filled column is 2.41 against 2.88 over the visits made; its median is
    9.02, which is the fill value itself, against 9.84; the spline's knots are 9.02 and 9.89
    against 8.66 and 11.03. With the first value made 4 sd out, the `scale(temp)` coefficient is
    1.50 against `occu()`'s 0.69. The same holds with the covariate NA at visits not made (0.656
    against 0.786 from the visits made).
  - What still holds: for `scale()` the log-likelihood, the fitted p and `predict()` are right,
    since the centre and scale are stored; it is the number in `fit$coefficients`, labelled
    `scale(temp)`, that changed. For the median split, `ns(df = )` and a term such as
    `habitat:poly(temp, 2)` the fitted model itself differs.
  - Why the new test is green: it asserts the log-likelihood and fitted p of `poly()`, which are
    the same in any basis.
  - One way out, offered: build the detection design once from the visits made and hand unmarked
    its columns, so neither a fill value nor NA reaches a formula function.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A fixture that cannot reach the failure mode"

- **[fragile]** `data-raw/recovery_run.R:158` (with `:35` to `:41`) — the digest is read from
  disk when the run ends, about 30 minutes after the clean-tree check and `load_all()`, and for
  the script it reads the repo's copy, not the copy that is running. A source file changed
  during the run, or a run from an edited copy, gives a bundle whose digest matches code that
  did not make its numbers, and both bundle tests pass. **INSIDE fix 3.**
  - Shown: started the run at 78fe491, then turned `if (turnover > 0) {` into `if (FALSE) {` in
    `R/pk_sim_occupancy.R` after the first design logged. The bundle carries digest `6197036e...`
    (the edited tree) where the code that ran has `8a747c38...`; its closure rows show turnover
    (psi 0.78 against 0.5); `test-recovery-bundle.R` passes its digest and behaviour tests on the
    edited tree.
  - Shown: the bundle built here by a copy of the script with `gof_datasets` 4 and `gof_nsim` 19
    passes the digest test.
  - It is not hypothetical here: the run that built the committed bundle started 03:04:23Z at
    7e26076, and 78fe491 was committed at 03:06:52Z. That commit touched no listed source, so
    this bundle is right.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[fragile]** `R/recovery.R:155` — `deparse()` writes numbers by the session's `scipen`, so
  the digest is not the same in every session on one machine. With `options(scipen = 999)` set,
  `devtools::test(filter = "recovery-bundle")` fails the digest test on a bundle that is current
  (`f27c3b72...` against `8a747c38...`); `scipen = -5` moves it too. A profile that sets it
  reaches `Rscript data-raw/recovery_run.R` and `devtools::test()` and not the mutation script's
  `--vanilla` runs, so its baseline would refuse. This machine's profile does not set it.
  **INSIDE fix 3.**
  - **Rule:** code-check-r.md "A library call that dispatches on a global option is not a pure function"

- **[fragile]** `data-raw/recovery_mutate.R:534` to `:535` and `:569` to `:572` — the ending
  counts the tests of the files some row names. `test-names.R` (2 tests) and
  `test-peek-package.R` (1) are named by no row, so those 3 of the suite's 95 tests are on
  neither list: the count will read "of 92", and the header's "the naming scheme" as a reason for
  staying on the list describes tests the list never shows. A new test file with no row is left
  out the same way, which is the case the ending was added to catch. **INSIDE fix 6.**
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `tests/testthat/test-pk_fit_occupancy.R:278` to `:338`, for
  `R/pk_fit_occupancy.R:179` — no test tells a fill taken from a visit that was made from one
  taken from the first cell. `v[made][1]` changed to `v[1]` leaves all 18 tests green, because
  none of the 11 fits with a visit covariate (7 with a visit not made) has its first cell not
  made. On a history that starts with a visit not made, that change puts the placeholder level
  or the NA back. The code as written is right there (item 1). **INSIDE fix 1.**
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "Restore the bug and prove the guard fires"
