# Code-check round 2: branch `3-models-that-show-they-recover-the-truth` at 2a02b1f (base ffdc876)

Reviewed 2026-11-16, 01:15 to 01:35 UTC. Nothing in the checkout was changed. Every run below was
made in a detached worktree of HEAD under a temp dir (removed afterwards), with the bundle's
fingerprint rebuilt there by `peek:::recovery_fingerprint("occupancy")` so that
`test-recovery-bundle.R` was green before any defect was restored. Probe scripts and their logs
are in `/private/tmp/claude-501/-Users-airvine-Projects-repo-peek/de366382-ddcf-4999-a413-0e6a1d984911/scratchpad/r2/`
(`set1.log`, `set2.log`, `mut.R`, `probe_mut.R`, `probe_fp.R`, `descr.R`, `described.R`, `edge.R`,
`linux/arm64.log`).

## Checklist read

- `code-check-python.md`: in full (8 headings).
- `code-check-r.md`: 20 headings read in full, 101 not read. Read: "A `data-raw/` script must
  load the source tree, not the installed package"; "Regenerated binaries churn git even when
  nothing changed"; "Tests that silently do not run"; "testthat counts an uncaught error under
  `error`, not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block";
  "`expect_gt()` and friends take no `info` argument"; "A duplicate knitr chunk label fails the
  build, and reading the diff will not find it"; "`$` on a list partial-matches, so a longer
  sibling key answers for a missing one"; "Inserting a helper between a roxygen block and its
  function rebinds `@export`"; "Under `R CMD check`, tests run from a temp dir against the
  INSTALLED package"; "A library call that dispatches on a global option is not a pure function";
  "`stats::aggregate()` has three separate silent behaviours, and each fails in a different
  direction"; "`tryCatch(warning = )` DISCARDS the value the expression produced"; "`tolerance` in
  testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "`[[` on a
  named ATOMIC vector with an absent key is an error, not `NULL`"; "`data.frame()` recycles a
  scalar against a zero-length column"; "Rscript reads a script as it runs, so never edit a script
  while a run of it is in flight"; "A `pkg::` call in a test passes `devtools::test()` and fails
  `R CMD check` if `pkg` is undeclared"; "`system2(stdout = TRUE)` warns on a non-zero exit
  instead of raising, so a `tryCatch(error =)` around it never fires"; "`ifelse()` with an all-NA
  test returns a logical vector, whatever `yes` and `no` are".
- `code-check-shell.md`: 6 headings read in full, 65 not read. Read: "Git plumbing calls whose
  default answers a different question"; "An apostrophe in a comment inside a single-quoted
  program closes the program"; "`a && b || c` runs `c` when any step before the `||` fails";
  "`git worktree prune` deregisters every missing worktree in the repo, not only yours"; "macOS
  `/usr/bin/awk` aborts when a regex meets a byte slice that cuts a multibyte character"; "BSD vs
  GNU sed/grep portability (macOS hits this constantly)".
- `code-check-spatial.md`: 0 of 94 read. The diff has no spatial code.
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms` (table rows skipped). Under
  "Rules that stand alone", 6 read in full and 8 not: "Do not edit files a long test run is
  reading"; "Documentation Staleness"; "An assertion that matches an interpolated value cannot see
  the claim around it"; "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1"; "A link
  to a repo-hosted artifact must be *tracked*, not merely present"; "A pluralisation marker takes
  the quantity of whatever was substituted last". Under "Security", 2 read ("Process Visibility",
  "Secrets in Committed Files") and 4 not. "Spreadsheets and PDFs": 0 of 4.

## Findings

Seven. The first two decide what `data-raw/recovery_mutate.R` prints when it is re-run after this
review: as committed, with a rebuilt bundle, two of its 38 rows come back UNNOTICED
(`unused-covariates`, `bundle-gof-moved`) and it exits 1. Eight of its rows were run here, the six
new ones among them; the other 30 were not re-run at this commit.

- **[severity: bug]** `tests/testthat/test-recovery-bundle.R:21` with `R/recovery.R:93-113` (and
  the claim at `CLAUDE.md:90`, `R/recovery.R:100`, `data-raw/recovery_run.R:129`) — the bundle's
  fingerprint cannot see a change to the goodness-of-fit statistic. **INSIDE round 1's fix 3.**
  The only thing the fingerprint keeps of the statistic is a p-value from 19 simulated surveys,
  which is its rank among them; the statistic and c-hat are in `note`, which the test leaves out
  of the comparison. Restored defect, the script's own row `bundle-gof-moved`
  (`data-raw/recovery_mutate.R:231`, the term `+ (length(i) - sum(expected))` removed from
  `occupancy_chisq()`): `test-recovery-bundle.R` stays green, 0 failed and 0 errors of 2. The
  fingerprint before and after: p 0.75 and 0.75, `note` "chi-square 228.6, c-hat 0.92" against
  "chi-square 198.1, c-hat 0.90"; `summary`, `flags` and `diagnostics` equal. The statistic
  doubled (`2 * total`) is unseen the same way. The other two bundle rows do go red
  (`bundle-check-moved` 3 failed, `bundle-design-moved` 3 failed), and three other changes to the
  bootstrap moved the p-value and would be seen (no refit 0.70, simulating with psi 1 0.85,
  `(O - E)^2` without the division 0.55): so the test sees a goodness-of-fit change only when it
  reorders the observed statistic among 19 draws. The rebuilt bundle will carry the same
  fingerprint as the one measured here (the function seeds itself), so the sentence "fails when a
  design, a fit or a check has changed" is not true of the statistic the article's rejection
  rates rest on. Carrying the statistic itself in the fingerprint as a number (and comparing it)
  closes it.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** `tests/testthat/test-pk_fit_occupancy.R:210-251` and
  `data-raw/recovery_mutate.R:101-109` — the tests that came with the text-covariate fix do not go
  red when the defect is restored for a covariate the model **uses**, and the mutation row written
  for the fix changes no behaviour. **INSIDE round 1's fix 2.** At HEAD the defect is gone: a
  fit with a text site covariate and a text visit covariate in the formulas, three unused columns
  (text with NA, numeric with NA, an all-NA matrix) and `nsim = 5` raises 0 warnings. Restored,
  one line each:
  - `site[] <- lapply(site, as_factor)` removed (`R/pk_fit_occupancy.R:173`): unmarked warns
    "siteCovs contains characters. Converting them to factors." 6 times (the fit and each of 5
    refits); every test under `pk_|fit-object|recovery-bundle` stays green, 0 failed, 0 errors of 63.
  - `as_factor()` removed from line 190: "obsCovs contains characters…" 6 times; green, 0 of 63.
  - Both halves of round 1's defect together (whole `site` passed on and no conversion): red, 1
    failed. So the only guarded case is an **unused** text column, through the subsetting.
  The new test's text column (`id`) is unused, and the one test with a used text column
  (line 231) wraps the call in `expect_warning()` for a different warning, so a second warning is
  not a failure there. And the row `unused-covariates` (`site <- site`, `visit <- visit`) is an
  equivalent mutation: with the conversion still in place, the fit, its log-likelihood, the
  goodness-of-fit row and the warning count are identical to HEAD on the input above, so no test
  could notice it and the script will report it UNNOTICED. The row that restores something is the
  conversion removed, for a covariate in the formula, under `expect_no_warning()`.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `vignettes/occupancy.Rmd:50-51, 353-356, 424-426` with
  `R/recovery-occupancy.R:34-120` and `CLAUDE.md:93` — the guard added for the article's survey
  descriptions checks less than the sentence beside it says, in three ways. **INSIDE round 1's
  fix 7.**
  1. `described()` is set membership of numbers with no role. Measured against the bundle's
     descriptions: "Rare species: occupancy 0.3, 175 sites, 3 visits" passes (psi is 0.1; 0.3 is
     p), "…detection 0.5" passes for `low_p` (p is 0.1; 0.5 is psi), and "3 sites, 100 visits"
     passes. It refuses only a number that appears nowhere in the description (0.2: FALSE).
  2. The description it checks against is itself typed beside the design's arguments, and nothing
     compares the two. Restored: `camera_weeks` given 120 sites with its description left at "100
     sites" (`R/recovery-occupancy.R:34`), fingerprint rebuilt as the stale-bundle test would
     force: `recovery-bundle` and `recovery$` green (0 failed, 0 errors of 11), the bar met, and
     the article's table would print "Camera weeks: 100 sites, 8 visits" for a 120-site survey.
     `tests/testthat/test-recovery-bundle.R:12` holds the bundle's descriptions to the package's
     descriptions, not either to the designs.
  3. Numbers of the same kind are still typed with no guard: "half the sites have a detection of
     0.6 and half 0.1" and "0.95 and 0.05" (lines 457-458; `b$gof$scenario` carries all four, and
     `gof_rate()` matches only the words before them), and "simulate 199 surveys" (line 284; the
     default is pinned in `test-pk_diag_gof.R:130`, not in the article). `CLAUDE.md:93` states
     "Every number in its prose is held by a `stopifnot()`", which these do not meet.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `tests/testthat/test-recovery-occupancy.R:41-59` — the test block added
  for the range rule fits a model at line 58 (`d$falling_p$fit(...)`) with no
  `skip_if_not_installed("unmarked")`. **INSIDE round 1's fix 7.** unmarked is in `Suggests`, and
  `pk_fit_occupancy()` aborts without it (`check_backend()`), so this block errors on any run
  without unmarked, where every other block of the file that fits a model skips. A parse of the
  test files finds it to be the only such block. CI installs Suggests, so it is green there.
  - **Rule:** code-check-r.md "A `skip_if_not()` skips only its own `test_that()` block"

- **[severity: fragile]** `.github/workflows/pkgdown.yaml:35` — the awk guard remembers the last
  2-space key across a new top-level key, so one misplacement still passes. **INSIDE round 1's
  fix 4.** Twelve variants of `_pkgdown.yml` were run through the program under `/usr/bin/awk`:
  the file as written passes; no line, `noindex: false`, a commented line, the line under
  `template:` at 2 spaces, under another top-level key's `params:`, and under another 2-space key
  of `template:` all fail; CRLF endings pass. The hole: `navbar:` / `  params:` / `template:` /
  `    noindex: true` exits 0, and `yaml::read_yaml()` gives `template$params$noindex` as NULL,
  so pkgdown would write no robots tag. It needs a 4-space child directly under `template:` after
  an earlier `params:`, which nobody writes by accident; `{ top = $0; mid = "" }` closes it.
  Only macOS awk was available here; the runner's awk was not run.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: bug]** `R/pk_sim_occupancy.R:15-16` (and `man/pk_sim_occupancy.Rd:44-45`, a page of
  the public site) — the documentation says that with `turnover` "a fit that assumes closure
  estimates the larger number", the share of sites used at some point. The package's own
  measurement says it does not: on the `closure` design the estimate is 0.066 below that share
  (0.840) with 0.551 coverage, `research/recovery.md:100-103` records "The plan expected it to be
  close to the second; it is not", and the article says the estimate "is neither of the two
  things it might be read as". The reference page and the article disagree. Elsewhere, not in a
  round 1 fix.
  - **Rule:** none (nearest: code-check.md "A guard's scope, escape hatches, and remedies", its
    paragraph on executing every claim a diff makes about behaviour)

- **[severity: fragile]** `R/pk_fit_occupancy.R:161, 170-173, 190` — a factor level that exists
  only where peek itself leaves data out costs the fit every standard error. Elsewhere; it runs
  through the lines fix 2 rewrote. Two measured cases: a `factor` site covariate whose level
  occurs only at a site with no visit (the site is dropped at line 161, its level stays), and a
  text visit covariate holding a placeholder such as "none" only at a visit that was not made.
  Both return with a zero column in the design: all four standard errors `NA`, no intervals,
  `hessian` and `standard_errors` failed. The same site covariate given as text fits normally
  (2 coefficients, finite standard errors), because text is converted after the drop. It is not
  silent, the checks report it, but the cause is not named and the input is ordinary. Dropping
  unused levels after line 161, and taking a visit covariate's levels from the visits made, would
  make the three inputs agree.
  - **Rule:** none

## Probed and held

- **Fix 1 (helper column):** the `helper-column` row goes red, 3 failed in `pk_fit_occupancy`.
  No other helper column is added to the design data, and `predict()` builds its frame from
  `newdata` alone.
- **Alignment rows after the rewrite:** `visit-flatten` 8 failed, `site-order` 3 failed,
  `dropped-site-covariates` 1 error, visit covariates not subset with a dropped site 1 error,
  site covariates reversed in the long frame 1 failed.
- **Fix 3 otherwise:** the fingerprint takes 4 s, is identical on a second run, and was repeated
  in a Linux container (R 4.5.2, aarch64, OpenBLAS, unmarked 1.5.1) against the macOS one:
  `summary`, `flags`, `diagnostics` and the compared goodness-of-fit columns all equal at the
  test's tolerances, largest difference in a mean 3e-9. x86_64, which CI runs, was not measured.
- **Fix 4 otherwise:** `template: params: noindex` and top-level `llm-docs: false` are the keys
  pkgdown 2.2.0 reads (`BS5/templates/head.html:65`, `build_llm_docs()`), and the shared workflow
  at `flows@v1` does delete `CLAUDE.md`, refuse an undeclared root page and deploy with
  `clean: true`, as the comment says.
- **Fix 6:** four hand calculations in `test-pk_diag_gof.R`; the log glob matches both logs; the
  prose of `research/recovery.md` agrees with its tables, number by number (apart from the
  mutation sentence, which is an accepted tradeoff).
- **Fix 8:** `--untracked-files=all` with the script in the pathspec; the run's own log is not
  in the pathspec, so the check does not fire on itself.
- **Fix 9:** no other `$` in `data-raw/vignette_bib.R` has a longer sibling key to match.
- **Fix 10:** the README's block equals a fresh run line for line, and prints the same under
  `options(digits = 3)`.
- **Statistics read and not faulted:** `occupancy_chisq()` (the remainder term is the expected
  count of unobserved histories), the bootstrap p-value and c-hat, `wald_logit()`, `se_linear()`,
  the two-start rule, `recovery_run()`'s denominators.
- **Not findings, for the record:** `site` and `visit` members the formulas do not use are still
  validated before they are "ignored" (a wrong-shaped unused visit matrix, or a name in both, is
  refused); `psi = ~0` errors with unmarked's message; `predict()` given a number for a factor
  errors as "non-conformable arguments".
