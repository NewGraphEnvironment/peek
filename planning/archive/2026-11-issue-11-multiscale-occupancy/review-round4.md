# Code-check round 4: branch `11-multi-scale-occupancy-for-edna-that-show`

Reviewed `git diff f759a91..af5f7e4` (what changed after round 3), hardest the typed prose of
`research/recovery.md`, "## Multi-scale occupancy". Written 2026-11-18T19:37Z. Every probe ran in a detached
worktree of `af5f7e4` under the session scratchpad (`r4wt`, removed with `git worktree remove --force`; no
prune). Nothing in the checkout was edited but this file. The worktrees `lint_base`, `prov`, `peek_mutate`
(the mutation run in flight) and `peek-22` were left alone. Nothing was timed.

**Verdict: one statement of fact that the code contradicts (bug), four fragile. No defect in `R/`, the
tests, the mutation rows, the vignette or the alignment check.** Every number the prose takes from a CSV, a
log, a test or the code matched its source. Every finding is a sentence whose only source is another
sentence.

## Checklist read

- `code-check-python.md`: in full. The diff holds no Python.
- `code-check-r.md`: by heading, 9 of 122 read in full this round, 113 not read: "`tolerance` in testthat is
  RELATIVE, so it pins a published figure far more loosely than it looks"; "`$` on a list partial-matches, so
  a longer sibling key answers for a missing one"; "Rscript reads a script as it runs, so never edit a script
  while a run of it is in flight"; "A `data-raw/` script must load the source tree, not the installed
  package"; "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default"; "A duplicate
  knitr chunk label fails the build, and reading the diff will not find it"; "as.POSIXct on a Date pins UTC
  midnight; on a character it uses the machine zone" (one long evidence line cut at 600 characters);
  "`paste()` with a zero-length argument returns length ONE, not zero"; "`data.frame()` recycles a scalar
  against a zero-length column".
- `code-check-shell.md`: by heading, 0 of 72 read in full. The diff adds no shell. Two index lines governed
  this round's own commands: "A verification command can be shadowed by a shell function or alias"
  (`/usr/bin/diff` used) and "`git worktree prune` deregisters every missing worktree in the repo, not only
  yours".
- `code-check-spatial.md`: by heading, 0 of 94. No spatial code.
- `code-check.md`: by heading, 18 of 38 read, 20 not read: the prose of all 14 H3 under `## Mechanisms`
  (table rows skipped), and in full "Do not edit files a long test run is reading", "Documentation
  Staleness", "An assertion that matches an interpolated value cannot see the claim around it" and "A
  pluralisation marker takes the quantity of whatever was substituted last".
- Every index line of all five files was checked against the diff.

## The mechanism

Round 3's M2 (a claim wider than what is computed under it) has one shape in this diff, and it accounts
for all five findings: **prose whose producer is prose.** The section's claims divide by where each came
from, and the split is clean.

| producer of the claim | claims checked | did not hold |
|---|---|---|
| a CSV of the logged run, or its log | every number, share, count and quantifier in "Inside the range", "Outside it", "The two unseen states", "Goodness of fit" and the starts table's sentence (about 60 values) | 0 |
| the fit-time log | the table's 5 rows, the commit, "median of 20", 4.8e-4 and 1.4e-6 | 0 |
| a test or the code | tolerances, counts of parameter vectors, the rule's 8 numbers, both state formulas, the statistic, the margin 0.001 | 0 |
| a hand note (`planning/active/findings.md`) or the plan reviewer's report (`review-11.md`) | 23, listed below | 5 |

A sentence carried from a note keeps the note's quantifier ("each time", "each floor", "the two starts
agree") or gains a number (0.81), and nothing was run for the sentence itself. The checklist names it in
`code-check.md` "A guard's scope, escape hatches, and remedies": "A justification that was never measured
is a third state with no tell", and "A reviewer's prescribed wording is an unexecuted claim too, so execute
it rather than adopting it". The set is finite and is enumerated in full under "The candidate set" below.

M1 (one value in two forms) reaches this diff in six places, listed there too. All hold.

## Findings

- **[severity: bug]** `research/recovery.md:842-845` — "With `psi ~ x + I(x^2)` and x drawn around 30, of
  120 surveys the data's start ended more than 0.001 ahead in 21 and the start of zeros in 25, by up to
  0.24 and 0.35 in log-likelihood, each time with convergence code 0 and no check failing." The counts and
  both maxima reproduce exactly; the last clause is false on every one of those surveys. Run here at
  `af5f7e4` on seeds 1 to 120 of the test's design (150 sites, 3 samples, 3 replicates, x normal with mean
  30 and sd 1, psi `plogis(1.5 * (x - 30))`, theta 0.6, p 0.6): the data's start ahead in 21, the start of
  zeros in 25, by up to 0.2399 (seed 30) and 0.3539 (seed 71), so these are the hand measurement's surveys.
  On them:
  - **The kept fit fails a check in 120 of 120**, and in 46 of the 46 where the two ends differ. `hessian`
    and `standard_errors` fail in all 120 (at seeds 30 and 71 the smallest eigenvalue is -0.0077 and
    -0.0030, and 3 standard errors are missing); `optimiser` fails in 17 (11 of the 46); `boundary_fitted:
    psi` in 6 (4 of the 46).
  - **Convergence code 0 is not "each time".** Both starts' `optim()` report code 0 in 28 of the 46; in the
    other 18 at least one start ends on code 1. The kept fit's code is 0 in 35 of the 46 and 1 in 11.
  - Seed 30 is the first survey of the test ("where the two starts stop at different places, the better one
    is kept") and the one issue #40's snippet shows: the data's start ends on code 1, is kept, and the fit
    comes back with `optimiser`, `hessian` and `standard_errors` failed.

  So the sentence says a fit can stop short with nothing telling the reader, and the fit tells the reader
  every time: a negative eigenvalue of the Hessian is what a search that stopped short of a maximum looks
  like, and the check that reads it fails. The source is `planning/active/findings.md:93` ("each time with
  convergence code 0. So ... with no check failing"); the fit code has not changed since the measurement
  (`git diff e87e84e..HEAD -- R/pk_fit_multiscale.R` is one `unname()`). The same two claims are the title
  of issue #40 ("... with every check passing"), its "If we never do" line, and its snippet's comment
  ("both report code 0"), and line 846 points there as "the problem". What #40 proposes (a check that reads
  the gradient) is argued from a silence that does not exist on these surveys. Reproduced.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/recovery.md:851-852` — "Each floor of the rule is exercised alone: the
  designs with 39 and 40 sites have a site detection of 0.97 or more, and the one at 0.84 has 60 sites."
  The second half holds (0.974, 0.984 and 0.986 at 39, 40 and 40 sites; 0.837 at 60). "Each floor" does
  not: the rule has eight, the sentence shows two, and the designs come near three. Computed here with the
  test's own `meets_rule()` arithmetic on each standard design:

  | floor | rule | the five standard designs | approached |
  |---|---|---|---|
  | sites | at least 35 | 39, 40, 40, 60, 60 | yes |
  | psi, low and high | 0.3 to 0.7 | 0.5 in every design | neither |
  | theta, low | at least 0.1 | 0.15 (`long_weak`), then 0.57 and up | yes |
  | theta, high | at most 0.9 | 0.75 at most | no |
  | site detection | at least 0.8 | 0.837 (`long_weak`), then 0.974 and up | yes |
  | a sample's replicates show its DNA | at least 0.8 | 0.902, 0.936, 0.936, 0.953, 1.000 | no |
  | sites with two or more samples | at least half | 0.923, then 1 | no |

  And not "alone": `long_weak` is the design near the theta floor and the design near the site-detection
  floor, the first being why it is near the second. The wording is the plan reviewer's (`review-11.md`, A2:
  "The designs exercise each floor alone"), adopted and not computed. The paragraph's conclusion (two
  floors meeting is not measured) understates what is not shown: five of the eight floors are not
  approached at all.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/recovery.md:726-727` — "The two starts agree and leave psi equal to
  theta, so psi reads +0.043 and theta -0.057." The two starts agree in log-likelihood and in nothing
  else. On 60 surveys of `one_sample` (the design's own `simulate()` and `fit()`): the two ends are within
  3.7e-11 in log-likelihood; the start of zeros ends with psi equal to theta (largest gap 3.9e-15); the
  start from the data ends with theta at 0.98, the clamp it started from, and psi near 0.3 (median gap
  between them 0.67, smallest 0.49); the fit kept is the start of zeros in 60 of 60. So psi equals
  theta because the start of zeros is symmetric in the two and the rule keeps the first start on a tie,
  not because the data or both searches say so. The biases "+0.043 and -0.057" are of that choice: with
  the other end kept they would read about -0.2 and +0.38. The source is `findings.md:86` ("since the two
  starts agree"); the same words are the comment at `tests/testthat/test-recovery-multiscale.R:205-206`,
  whose `expect_equal(row("psi")$mean, row("theta")$mean, tolerance = 1e-3)` holds the tie rule's outcome
  and reads as holding a property of the model. This is the one place the accepted "the second start
  rarely ends anywhere but where the first does" is counted by a proxy: `kept_from_data` counts a second
  start that ended more than 0.001 higher, which is 0 here though it ends somewhere else in every fit.
  Reproduced.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `research/recovery.md:853-854` — "put a survey of 35 sites and site detection
  0.81 at a psi bias of +0.018 and a site-state bias of +0.037". The two biases match `review-11.md` (A2).
  0.81 is in no artefact: the report says "35 sites and detection near 0.8", and `grep` finds `0.81` in
  `planning/active/` and in issue #11's body nowhere. The sentence is labelled as the reviewer's probe, as
  the convention asks; the number it adds to the probe is not the probe's.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/recovery.md:846-847` — "Measured by hand on 2026-11-18; the code is in
  #11's findings, archived under `planning/archive/`." `planning/active/findings.md` holds no code for
  either hand measurement of "The two starts": lines 91 and 93 give the formula and the mean of x, and
  neither the survey's size, the truth of psi, the seeds, nor which "five other weak or unscaled designs"
  were tried. The quadratic measurements could be rebuilt here only because the test and issue #40 carry
  one survey's code and seeds 1 to 120 and 1 to 150 happened to reproduce the counts (21 and 25 of 120; 1
  of 150 at mean 10, ahead by 0.0022). The five designs of "0 of 150 on each" cannot be rebuilt from
  anything in the repo.
  - **Rule:** none

## What changed after round 3, part by part

1. **`research/recovery.md`.** The five findings above. Everything else in the prose matched; the list is
   under "The candidate set". The generated tables agree with the CSVs at a glance.
2. **`data-raw/logs/recovery_run/README.md`.** Each new statement holds. "It reproduced every number in the
   CSVs": the occupancy rows of all six files at `HEAD` are those of `f759a91` line for line, but for the
   four empty fields the new columns add to `recovery_gof.csv`. "The multi-scale run made again": the two
   multi-scale logs differ in the times, the commit, the digest and "1 samples" against "1 sample", and in
   no number (`/usr/bin/diff`). "The run the bundle and `research/recovery.md` are from": the bundle's
   `built` is commit `0a4ab2f`, 2026-11-18T19:05:55Z, the second log's, and no file under `R/` changed
   after it. Not raised: the bullet still lists three of the six CSVs the script writes (text from before
   this branch; the research file's header lists all six).
   **`data-raw/logs/multiscale_time/README.md`** (from before round 3; its log is new): each statement
   holds against `data-raw/multiscale_time.R` and the log.
3. **`data-raw/recovery_mutate.R`.** Four rows were added after round 3 (`ms-lik-log-scale`,
   `ms-gof-none`, `ms-sim-truth`, `ms-sim-psi-length`); `ms-rows-named` is from round 1's fixes. All five
   were run by id from the worktree: 5 of 5 noticed, each in the test file its row names, each source
   string found once. `ms-lik-log-scale` reddens "the likelihood stays a number where a probability is as
   good as 0 or 1"; `ms-gof-none` three goodness-of-fit tests; `ms-sim-truth` four simulator tests;
   `ms-sim-psi-length` "arguments that make no survey are refused"; `ms-rows-named` the history test. Each
   replacement is the defect its `what` says.
4. **The test removed** ("the fit kept is never worse than the fit from either start alone"). Nothing it
   held is unheld. It asserted that the kept fit's log-likelihood is no more than 0.001 below each start's
   alone, on 15 surveys of a design with a covariate on theta (not re-run here; the commit that dropped it
   says the starts end together there, where no kept-the-wrong-start defect could fail it). The test
   kept holds the same bound (`expect_gte(fit$loglik, max(alone) - 1e-3)`), the start the rule names and
   that start's own log-likelihood, on two surveys where the ends differ by 0.24 and 0.35 (re-measured:
   0.2399 with the data's start ahead, 0.3539 with zeros ahead, so each direction of the rule is held
   once).
5. **`R/recovery-multiscale.R`**: "1 sample" reaches the CSV, the bundle, the research table and the
   second log; `grep` finds "1 samples" only in the first log and `progress.md`, both as history.
   **Roxygen and examples**: the new `pk_fit_multiscale()` example prints 0.3875 for the share of sites
   with a positive, on a survey whose truth has the species at 41 of 80 sites, so its comment holds; the
   `pk_sim_multiscale()` and `pk_history_build()` examples run; the longest example line is 99 characters;
   `a` in `@return` now says what a slot not taken holds, which the code does.
   **`data-raw/bayesian_alignment_check.R`**: every one of the five files has a `model` column, the
   numeric columns are the same with or without the multi-scale rows, and the check's log after the change
   (`20261118_bayesian_alignment_check.txt`) ends in PASS with 34 numbers read.
6. **`vignettes/multiscale.Rmd`.** The boundary sentences now state what the check computes: the check
   fails an estimate nearer than `distance` to 0 or 1, every fit calls it with the default, and
   `formals(pk_diag_boundary)$distance` is the number 0.01 (`$distance` matches exactly; a numeric default,
   so `is.numeric()` holds). "Stuck at the edge of its range" (line 140) is the article's own name for what
   the `boundary` rows ask (lines 329-331). `up()` rounds outward (0.00812 prints 0.009, 0.0175 and 0.01707
   print 0.018). Both added guards hold as written: the first two replicates' `truth$p` are 0.8 and 0.4 in
   every cell. No chunk label is duplicated.

## The candidate set, member by member

### Prose in `research/recovery.md` whose producer is a note, a review or another repo (23)

| # | claim | source | holds? |
|---|---|---|---|
| 1 | decided at the gate, owner, 2026-11-18: own likelihood, `goccu()` the oracle, the argument and table names, the review its own issue | `task_plan.md`, "Decided at the gate" | yes |
| 2 | `goccu()` 1.5.2 sums over 2^samples patterns | read here: its body builds `expand.grid(rep(list(c(0, 1)), ...))` | yes |
| 3 | began as `gocc_fit()` in the first-user repo's `goby_occupancy.R`, at `9f3efd3` | the commit and the function exist (GitHub API) | yes |
| 4 | the development version has the product form; no release did on 2026-11-18 | CRAN's DESCRIPTION is 1.5.2 today; upstream `main` is 1.5.2.9001 (its `goccu()` not read here) | yes |
| 5 | the reviewers' full enumeration, and the gradient to `numDeriv` (2e-9) | `review-round1.md:113-116`, `review-round2.md:131-134` | yes, as recorded; not re-run |
| 6 | their reports are in #11's archive | they are in `planning/active/` until the archive step | holds once archived |
| 7 | the rule written in the plan before any result | `R/recovery-multiscale.R:1-2`, issue #11's body | yes |
| 8 | stopping rule: "for occupancy it was measured in #18's review" | `research/bayesian_alignment.md:283-287` (200 surveys, 0.505, coverage 0.945) | yes |
| 9 | `one_sample`: "The two starts agree and leave psi equal to theta" | `findings.md:86` | **no: third finding** |
| 10 | the probe put `long_weak` at about +0.019, a miss at three or four seeds in ten | `review-11.md`, A1; labelled as the probe | yes |
| 11 | occupancy's `long_weak` sits in the same place (+0.017) | `recovery_states.csv`: 0.01675 | yes |
| 12 | `state_checked()` took one set of parameters for a whole table until #11 | `main`'s `R/fit-object.R:95` | yes |
| 13 | 99 empty samples beside a positive kept their interval, 236 lost it (one survey, in the tests) | the test asserts more than 20 of each; run here: 99 of 99 kept, 236 of 236 lost | yes |
| 14 | blind to theta among sites "is algebra" | derived here from the three score equations of the constant model: the positive samples number N J psi theta (1 - q) at the maximum | yes |
| 15 | found in the plan review; #39 reads the statistic against the books | `review-11.md`, G1; #39's title | yes |
| 16 | the same was measured for occupancy, and #21 | `bayesian_alignment.md` (12 of 12); #21's title | yes |
| 17 | one sample in a class expecting 0.008 adds over 100 | (1 - 0.008)^2 / 0.008 = 123; `review-11.md`, G3 | yes |
| 18 | at test size the counts were 0, 40, 2 and 40 of 40 | `findings.md:87`; re-run here with the test's seed: 0, 40, 2, 40 | yes |
| 19 | 0 of 400 `theta_high`; 0 of 150 on each of five designs; 1 of 150 around 10 | `findings.md:91`. Run here: 0 of 400 `theta_high` (another seed); 1 of 150 at mean 10, by 0.0022 (seeds 1 to 150). The five designs cannot be rebuilt | yes for what could be run |
| 20 | 21 and 25 of 120, by up to 0.24 and 0.35 | reproduced, seeds 1 to 120 | yes |
| 21 | "each time with convergence code 0 and no check failing" | `findings.md:93` | **no: first finding** |
| 22 | two of those surveys are a test; the problem is #40; "the code is in #11's findings" | seeds 30 and 71 are the two maxima; #40 exists; the findings hold no code | **no for the last: fifth finding** |
| 23 | "Each floor of the rule is exercised alone"; the probe's 35 sites, "0.81", +0.018, +0.037 | `review-11.md`, A2 | **no for "each floor" and for 0.81: second and fourth findings** |

### Prose whose producer is the logged run, a log, a test or the code

Each was held to its source at the precision written. None failed.

- **"The likelihood, and what it is held to"**: ten random parameter vectors, 1e-10, a central difference
  to 1e-6 (`test-pk_fit_multiscale.R:121-143`); 8 samples, the three fits, the likelihood at the estimates
  and ten vectors to 1e-9, coefficients 1e-3, standard errors 1e-2 (`:55-67`, `:584-619`); the skip
  (`:621-633`) and its key in `expected_skips`; the fit-time table against the log, row by row.
- **"The designs, and the rule"**: the eight numbers of `recovery_rule_multiscale`.
- **"Inside the range"**: every row `meets_bar`; +0.008 is 0.00812, the largest; 0.943 the lowest;
  `any` is 0 on all five; ten checks run and eleven with the covariate; +0.000, +0.004, +0.003 and 0.949.
- **"Outside it"**: -0.000 (0.002), +0.043, -0.057, 1.000, 0.994, 0.844; 0.316, 0.617, 0.902, -0.002,
  -0.015, 0.049, and "all of them fits the boundary check also flags" (`any` and `boundary: theta` are both
  632 of 2,000); 0.39 (0.386), +0.039, +0.037, 0.207, +0.060, -0.024. One note, not raised: "among the
  rest" at line 737 follows "flagged at its boundary in 0.207 of fits" and is the 1,552 fits with no
  failed check (0.776), not the 0.793 with theta unflagged; for `theta_high` the two are one set.
- **"The two unseen states"**: both formulas are `multiscale_states()`'s and `states_multiscale()`'s; the
  rule is `recovery_states_meet()` over rows with `detected` false; every standard row meets it; +0.0175
  (0.0017), +0.0171 (0.0021); "about one and a half standard errors" is 1.5.
- **"Goodness of fit"**: the statistic is `multiscale_chisq()`'s; "held to a version that writes out every
  pattern" is `chisq_by_hand()`; 1.000, 0.020 against 0.045, 1.000, and the size 0.045.
- **"The two starts"**: zero and a crude estimate from the data, margin 0.001, as `R/pk_fit_occupancy.R`
  has it; 0 of 2,000 on each of the five standard designs.
- **The header**: every file and log it names exists; #11, #39 and #40 resolve to these subjects.

### M1: a value written or printed, and its reader

| where it is written | who reads it | holds? |
|---|---|---|
| the six CSVs | `data-raw/recovery_tables.R`, then the typed prose | yes. Four shares are exact half-thousandths (0.0485, 0.2075, 0.0195, 0.0655) and print as 0.049, 0.207, 0.019, 0.066, the way the double falls; the prose takes the table's form |
| the two logs of 2026-11-18 | the directory's README | yes |
| a design's description | the CSV, the bundle, the table, the log | yes ("1 sample" in all four) |
| the bundle's digest and `built` | `test-recovery-bundle.R`; the README's "the run the bundle is from" | yes: built at `0a4ab2f`, and `R/` is unchanged since |
| the five CSVs, a model's rows | the alignment check's number pool | yes |
| `formals(pk_diag_boundary)$distance`; a bound through `up()` | the article's inline text | yes |

## Probed, nothing found

Each was run, not read, unless it says so.

- The three touched test files at `af5f7e4` with `NOT_CRAN=true` (the mutation script's unmutated run):
  72 tests, 0 failed, 0 errors, 1 skipped (the expected one).
- `Rscript data-raw/recovery_mutate.R` with the five ids, from the worktree; it made and removed its own
  copy under its own R temp directory and left the run in flight alone.
- The examples of `pk_fit_multiscale()`, `pk_sim_multiscale()` and `pk_history_build()`.
- The rule's six measures on all eight designs (the table in the second finding; the hard cases break the
  floors the test names).
- `sprintf("%.3f")` on the four tied shares.
- `git diff 801745d..af5f7e4` touches only `planning/`, so nothing the mutation run in flight reads
  changed under it.
- Not run: the full mutation table (in flight), the article's build, the alignment check itself (its
  log of 19:06Z was read), and unmarked's development `goccu()`.
