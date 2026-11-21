# Code-check round 3: branch `11-multi-scale-occupancy-for-edna-that-show`

Reviewed `git diff 9d854e8...f759a91` and, hardest, the round-2 fixes (`git diff 7bd4c06..f759a91 -- R tests
data-raw vignettes`). Written 2026-11-18T17:44Z. Every probe ran in a detached worktree of `f759a91` under the
session scratchpad (`r3wt`, removed with `git worktree remove --force`; no prune), or on frames built in R's
tempdir. Nothing in the checkout was edited but this file. The other worktrees (`lint_base`, `prov`,
`peek_mutate`, `peek-22`) were left alone.

**Verdict: no bug found. Three fragile items, one of them inside a round-2 fix.** Both round-2 code fixes
(`keep_others()` order and type conversion) were run and hold.

## Checklist read

- `code-check-python.md`: in full. The diff holds no Python.
- `code-check-r.md`: by heading, 34 of 122 read in full, evidence blocks included; 88 not read. Read: "Read-back
  shape must match write-back shape"; "Moving prose into a code chunk hides it from tools that scan the
  document"; "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source tree,
  not the installed package"; "Regenerated binaries churn git even when nothing changed"; "Tests that silently
  do not run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only
  its own `test_that()` block"; "`expect_gt()` and friends take no `info` argument"; "A duplicate knitr chunk
  label fails the build, and reading the diff will not find it"; "`$` on a list partial-matches, so a longer
  sibling key answers for a missing one"; "Inserting a helper between a roxygen block and its function rebinds
  `@export`"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`strsplit()` drops a
  trailing empty field, so a trailing separator vanishes"; "`identical()` on two reader results tests the
  reader, not the file"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package"; "CSV
  whitespace: `trim_ws` and `strip.white` do not do what the name suggests"; "`sort()` and `order()` collate by
  `LC_COLLATE`, so a canonical form is locale-dependent"; "A scalar helper called from `glue()` or `mutate()`
  recycles instead of erroring"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names included";
  "`package_version()` errors on a pre-release version string"; "`match()` treats NA as a matchable VALUE, so
  two unknowns join to each other"; "`as.integer("NaN")` is `0`, and `as.integer(NaN)` is `NA`";
  "`expect_false(identical(x, y))` cannot fail when the two are different types"; "`unlist()` prefixes a
  `split()` group's name, so reassembling by name silently yields all-NA"; "`tolerance` in testthat is
  RELATIVE, so it pins a published figure far more loosely than it looks"; "`[[` on a named ATOMIC vector with
  an absent key is an error, not `NULL`"; "`data.frame()` recycles a scalar against a zero-length column";
  "`tempfile()` lives in the session tempdir, so a path printed in an error names a file R is about to delete";
  "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "A `pkg::` call in
  a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "`system2(stdout = TRUE)`
  warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"; "`c(name = x)`
  keeps `x`'s own name, so a value from a named vector becomes `name.X`"; "`ifelse()` with an all-NA test
  returns a logical vector, whatever `yes` and `no` are".
- `code-check-shell.md`: by heading, 3 of 72 read in full, 69 not read: "`git diff a..b` compares TIPS; a change
  on `a` shows up as the branch's", "A destructive setup and its undo must not share one timeout-able command"
  and "`git worktree prune` deregisters every missing worktree in the repo, not only yours" (the last two for
  this round's own worktree). The diff adds no shell.
- `code-check-spatial.md`: by heading, 0 of 94 read in full. The diff holds no spatial code.
- `code-check.md`: by heading, 20 of 38 read, 18 not read. The prose of all 14 H3 under `## Mechanisms` (table
  rows skipped), and in full "Do not edit files a long test run is reading", "Test the cold/create path of
  idempotent code, not just the warm no-op", "Documentation Staleness", "An ordered dispatch makes severity
  ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see
  the claim around it" and "A pluralisation marker takes the quantity of whatever was substituted last".
- Every index line of all five files was checked against the diff.

## The mechanism

The eight earlier findings are two shapes of one assumption: **what was checked is what the reader gets**.

- **M1. One value, two forms.** The code holds and checks a value; a writer or a printer gives the reader
  another form of it: a CSV field (blank against `NA`, quoted text against a number), a block's place in a
  file, a number rounded to nearest, a row name riding on a table. Round 1's blank field and row names, round
  2's rounded bounds and block order. The guard read the first form and the reader got the second.
  (`code-check.md` "One fact derived twice" and "Serialization loses meaning silently"; `code-check-r.md`
  "Read-back shape must match write-back shape".)
- **M2. A claim wider than what is computed under it.** A sentence, a comment, a test's or a mutation row's
  name states a mechanism or a population, and the guard beside it holds a number or a narrower set. Round 1's
  unnoticed row and "any other skip stops the script", round 2's "every sample at a site with a positive had
  one" and the two captions. (`code-check.md` "A guard's scope, escape hatches, and remedies", "An assertion
  that matches an interpolated value cannot see the claim around it", "A fixture that cannot reach the failure
  mode".)

Both candidate sets are enumerated below, member by member. Three members do not hold cleanly; they are the
findings.

## Findings

- **[severity: fragile]** `vignettes/multiscale.Rmd:686-689` — **inside the round-2 fix** (the sentence that
  replaced "every sample at a site with a positive had one"). "In `r pct(flag("theta_high", "boundary:
  theta"))` of these surveys DNA in a sample is fitted at 1: the few empty samples at sites with a positive are
  no more than the replicates alone would be expected to miss, so nothing in the data says a sample ever lacked
  the DNA." The wording is round 2's own, adopted and not computed: no chunk or `stopifnot()` holds it.
  Executed here on 600 surveys of the `theta_high` design (`set.seed(20261115)`, the design's own `simulate()`
  and `fit()`), with E the empty samples at sites with a positive, N the samples at those sites and the
  expected miss N x (1 - fitted p)^3: 196 fits flagged (32.7%). In the 129 of them with `theta` above 0.9999,
  E is at or under the expected miss in 129 of 129, and in the 404 not flagged in 0 of 404, so the mechanism is
  the right one. The other 67 flagged fits (a third of what the percentage counts, 11% of surveys) have `theta`
  between 0.990 and 0.9999, and in 65 of those 67 E is *above* the expected miss, by up to 1.3 samples: the
  check's 0.01 of a boundary, not a fit at 1. So the clause is true of about two thirds of the surveys the
  number beside it counts (21.5% of surveys here, against the 32.7% flagged, which is the share the article
  prints from its bundle), and nearly true of the rest. The same number is "fitted at 1" at `:140-141` with no
  mechanism attached, which round 2 read as correct to two decimals. Reproduced.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `R/pk_fit_multiscale.R:126-127` (the first lines of `@examples`, so the reference page)
  — `mean(apply(y, 1, sum) > 0) # the share of sites with a positive understates occupancy` prints `0.5` for a
  survey drawn with `psi = 0.5`; the fit two lines down gives 0.501. In this draw (`set.seed(1)`) 30 of the 60
  sites hold the species and all 30 have a positive, so the output shows the share equal to occupancy, not
  under it. The survey cannot show what the comment says: with 5 samples, `theta` 0.6, 3 replicates and `p`
  0.7 a site that holds the species is missed with probability (1 - 0.6 x 0.973)^5 = 0.012, 0.4 sites in 30.
  The article's example does show it (0.39 of sites with a positive against an estimate of 0.49, 80 sites of 3
  samples). Reproduced by running the example. Not inside a round fix.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `data-raw/bayesian_alignment_check.R:511-516` (a file the diff does not change; the
  diff changes what it reads) — the check's number tripwire pools every numeric cell of
  `research/recovery.csv`, `recovery_flags.csv`, `recovery_gof.csv`, `recovery_starts.csv` and
  `recovery_states.csv`, with no filter on `model`, while the review it guards is of `models <- "occupancy"`
  (`:97`; its other read of those files, `:693-697`, does filter). Until this branch those files held one
  model. Once the multi-scale logged run has written its rows, a number in `research/bayesian_alignment.md` is
  accepted if any multi-scale cell rounds to it. Measured on the committed files and on the same files after a
  multi-scale run cut down to 30 surveys: 734 numeric cells become 1,454, and the three-decimal magnitudes
  below 1 that some cell rounds to go from 130 of 1,000 to 205 (130 again with the files read for occupancy
  alone). Of the five reads of those files this is the one that does not take a model's rows:
  `keep_others()`, `data-raw/recovery_tables.R`, `data-raw/recovery_run-penalised.R` (`read()`) and the check's
  own flags read all do (no test reads them; the article and the bundle tests read a bundle, one a model). The
  check's header says the pool is
  "every cell of five files", so this is its stated scope widening under it, the owner's to weigh at the
  alignment gate (CLAUDE.md, "a model's issue decides at its gate"). Read and measured; the check itself was
  not run. Not inside a round fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The round-2 fixes

Each was run, and none reproduces its defect.

- **`keep_others()`: rows stay in the file's model order** (`data-raw/recovery_run.R:186-187`). Run end to end
  from a copy of the script cut down to 30 (20) surveys a design and 6 goodness-of-fit surveys of 9, its two
  refusals turned to warnings, in the worktree: multiscale, multiscale, occupancy, multiscale, occupancy. All
  seven `research/recovery*.csv` are byte-identical (`/usr/bin/cmp`) between runs 1 and 2, between 3 and 4, 3
  and 5, and 4 and 5: a model run again leaves the file as it was whichever model ran before it, as the comment
  now says. The committed occupancy rows come through the first multi-scale run byte for byte in five files,
  and in `recovery_gof.csv` but for the four empty fields of the new columns. `recovery_penalised.csv` is
  untouched. Control: the same sequence on `keep_others()` as it was at `7bd4c06`, on frames built to the
  script's shape, changes the file when the other model runs in between (red), and on `f759a91` does not
  (green). The cold path (no file), then the warm one: same file, for either model first.
- **`type.convert()` on text columns** (`:188-189`). No value written today changes: the text columns are
  `model`, `design`, `kind`, `description`, `parameter`, `check`, `scenario`, `what`, `state`, and `p` and
  `theta` of the goodness-of-fit file, and none holds only number-like or logical-like values (`p` and `theta`
  hold `"0.9, 0.2"`, so `"0.4"` stays quoted text and reads back as text). What it would change, measured on a
  made-up file: a text column in which *every* row of the file looks like a number or a logical is rewritten,
  `"007"` to `7`, `"1e3"` to `1000`, `"0x1A"` to `26`, `"T"` to `TRUE`; one name of plain text keeps the whole
  column as it was (`"007"`, `"goby"`). That is no new exposure: `read.csv()` does the same to the other
  models' rows on the way in (the read alone gives `7`, `10`, `TRUE`, `1000`, `26`), and did before this fix,
  so the line brings the model just run into step with what the read already did to the rest.
- **The ordering line** `order(match(new$model, unique(c(old$model, model))))`: `order()` is stable, so rows
  keep their order within a model; a model already in the file takes the place of its first row and one new
  to it goes last; an empty file (header only) and a file with no other model both pass through (`rbind()`
  drops a zero-row frame, so the new frame's types are its own). No `NA` reaches `match()`.
- **`up()`, `floor()`, `ceiling()` in the article** (`:89`, `:134-136`, `:607-611`): each bound is rounded
  outward, so it holds as printed for any bundle that passes the guards above it.
- **The added guards** (`low_psi$bias_rest > 0.02` at `:127`, the three `all(g$... == g$...[1])` at `:635`):
  each reads what its sentence names. The rewritten bullet at `:686-689` is the first finding.
- **The renamed test** (`test-pk_fit_multiscale.R:934`): its name now says what its expectations hold. The
  three touched test files at `f759a91`, `NOT_CRAN=true`: 73 tests, 0 failed, 0 errors, 1 skipped (the
  expected one).

## The candidate sets, member by member

### M1: a value written or printed, and its reader

| where it is written | who reads it back | holds? |
|---|---|---|
| `research/recovery*.csv` (six files), `keep_others()` | `keep_others()` on the next run | yes: run, five runs, above |
| the same | `data-raw/recovery_tables.R` `csv()` | yes: with markers added for multiscale in the worktree, all 14 tables build; occupancy's gof table has no `theta`, multiscale's reads `40 sites, 5 samples, 6 replicates, psi 0.5, theta 0.9, 0.2, p 0.4` |
| the same | `data-raw/recovery_run-penalised.R` `read()` | yes, by reading: takes its model's rows, compares numbers by value and text as text, and the multi-scale rows add no column to `recovery.csv` or `recovery_flags.csv` |
| the same | `data-raw/bayesian_alignment_check.R` | flags read: yes. Number pool: no, third finding |
| `inst/vignette-data/recovery_multiscale.rds` | the article; `test-recovery-bundle.R` | yes. The bundle's `gof` is the frame before any CSV round trip (`stop` logical, `p` and `theta` text). The test writes a mixed column's single values with `format()` and the script leaves them to `rbind()`'s coercion: the same text for every value a scenario holds today (they part only past 7 significant digits) |
| goodness-of-fit values joined as `"0.9, 0.2"` | the article's `two()` | yes: guarded to split in two |
| a design's `facts` | the bundle, then the article's tables | yes: held `identical()` by the bundle test |
| the mutation script's `TEST` and `RESULT` lines; `expected_skips`' key | its own parser; the test's name at `test-pk_fit_multiscale.R:640` | yes: the key is that name, character for character |
| detection records (`records_from_array()`) | `pk_history_build(replicate = TRUE)` | yes: cell for cell in the test, and the roxygen example runs |
| the four attributes `multiscale_states()` sets | `state_checked()` | yes: read and removed; rows of `inputs` index the tables as built |
| `fit$fitted` with `NA` where there is no data | `gof_simulate()`, `multiscale_chisq()`, `gof_refit()` | yes: `NA` is set to 0 before the simulator and only cells with data are read |
| the simulator's `truth` | `states_multiscale()`, the tests, the article | yes for every sample taken. At a slot a site did not take, `truth$a` and `truth$theta` still hold a draw: `pk_sim_multiscale(4, c(1, 3, 5, 2), 2, psi = 1, theta = 1, p = 1)` has 11 samples taken and `sum(truth$a)` 20, though the return value is documented as "1 where the sample held its DNA" (`R/pk_sim_multiscale.R:32`). Nothing in the diff reads `a` there, and a share of it is still unbiased; a count of it is not. Not raised as a finding |
| `vignettes/multiscale.bib` | the article's setup chunk | yes (round 2) |
| numbers printed in the article (every inline value) | the reader | bounds (`:134`, `:136`, `:607-611`): rounded outward, hold as printed. `:583` "at most x in 1,000": exact at the 2,000 surveys the logged run uses (a share is k/2000), nearest at any other count. `:318-319` "0.49 ... still below 0.5": holds (0.4875; the guard is on the unrounded value). `:395-396` "8 times in 10 and one 4 times in 10": true of the code beside it; held by the estimates' intervals covering `c(0.8, 0.4)`, typed again in the guard at `:409`, not by `attr(y3, "truth")$p` as the first example's values are at `:250`. Every other value is a share or a count stated as itself |

### M2: a sentence, a comment or a name, and what is computed under it

`vignettes/multiscale.Rmd`, every sentence that states a mechanism, a number or a quantifier:

- `:131-144` the answer: within, 93 to 97 times, "a check catches the first every time and the other two some
  of the time", the two percentages. Each guarded at `:113-128`. Holds.
- `:202-205`, `:207-217` what separates the three, the assumptions, the citation: the model as coded. Holds.
- `:223-227`, `:254-258`, the caption at `:276-281`: sites, samples, replicates and the three chances held
  exactly at `:250`; the counts computed; "sites with more positive samples are nearer the top" is the order
  at `:261`. Holds.
- `:314-320`: each interval holds its value, the estimate well above the share with a positive and below 0.5.
  Guarded at `:308-310`. Holds.
- `:343`, `:347` "eleven": `nrow(d) == 11`. `:349-357` what goodness of fit counts, the bootstrap, the
  boundary rule: the code's. Holds.
- `:365-370`, `:388-392`: the levels a covariate may come from, "every sample run twice", one more check for
  the number with a covariate. Guarded at `:381-384`, `:427`. Holds.
- `:448-453` and the caption at `:461-465`: lower than the fitted chance, the two groups, "two empty
  replicates", 95%. Guarded at `:424-433`. Holds.
- `:506-521` the rule and the two worked chances (0.94, 0.98): read from `b$rule`, arithmetic held at `:498`.
  Holds.
- `:583-585`, `:587-589`: every row meets the bar, the checks run, the stopped survey "as sound". Guarded at
  `:571-580`; the reason given is the likelihood's. Holds.
- `:605-611` the states: guarded at `:597-602`, bounds rounded outward. The phrase "of a survey's sites or
  samples or more" for a mean over surveys is the occupancy article's own (`occupancy.Rmd:521`). Holds.
- `:680-685` one sample a site: product recovered, the same value for both (round 2: largest gap 6e-15 over
  300 fits; the test holds the means equal), the two checks. Holds.
- `:686-692` DNA in nearly every sample: first finding for the clause; "most of why coverage is" guarded at
  `:638`. 
- `:693-698` low detection: 39% computed; "fitted at 1" is again the share within 0.01 (round 2: every flagged
  fit of 300 above 0.99). Holds to two decimals.
- `:699-708` and the table and caption at `:711-729`: about 1 in 20, sees replicates too alike, does not see
  `theta` that differs among sites (the pooled count of positives within a sample depends on the mean of
  `psi * theta` alone, so the reason given is sound), fails a stopped survey because `gof_simulate()` keeps
  the cells not run. Guarded at `:633-641`; "half the samples" and "half the sites" held by
  `test-recovery-multiscale.R:293-311`. Holds.
- `:732-734` three things not tried: no design has turnover, a false positive or a covariate on `p`. Holds.
- `:738-741`: every survey is `pk_sim_multiscale()`'s (the goodness-of-fit simulator calls it). Holds.

`README.md`: two models; what multi-scale occupancy takes and adds; "need no other package" (by `grep`:
`unmarked` is called only in `R/pk_fit_occupancy.R` and `R/recovery-occupancy.R`, and the imports are `chk`,
`stats` and `utils`; not run with unmarked uninstalled); "tested on every build" (skipped on CRAN only). Holds.

`NEWS.md`: the functions and tables named exist; "in milliseconds" for 23 samples a site (round 2: tens of
them); `pk_history_build(replicate = TRUE)` builds the array. Holds.

`R/pk_fit_multiscale.R` roxygen, sentence by sentence against the code: the description and assumptions; the
four sample rows and what one sample or one replicate leaves unseparated (`diag_sample.pk_multiscale()`); both
state tables, their columns, the formula for an empty sample beside a positive, "times the probability that
the site holds the species", `site` as the row of `y` with a gap; the three ways a state loses its interval and
the sample beside a positive that keeps it (`multiscale_states()`, `state_checked()`); the data each formula
is read against and "missing included" (`multiscale_data()` checks a site covariate after the unsampled sites
are gone, a sample covariate where taken, a replicate covariate where run); offset and `|` refused; the two
starts, the three shares and the 0.001 (`multiscale_start()`, `multiscale_core()`); every `@param` and the
`@return`. All hold. The examples run; their first comment is the second finding.

`R/pk_sim_multiscale.R` roxygen: each sentence and `@param` holds; `a` in `@return` as in the M1 table. The
examples run.

`R/pk_history_build.R` additions and `R/fit-object.R`'s reworded lines: hold (the new example runs and prints
the 2 x 2 x 2 array).

Comments that state a property: `data-raw/recovery_run.R:172-177` (four claims about `keep_others()`, each
run above); `data-raw/recovery_tables.R:16`, `:94-95`; `data-raw/recovery_mutate.R:2471-2474`, `:2558-2560`;
`R/recovery-multiscale.R:1-16`, `:126-128`, `:173-177`; the test header at `test-recovery-multiscale.R:1-9`
("each several Monte Carlo standard errors inside what is asserted": about 3 to 10, worked here from the
measured values its comments give, not re-run). All hold.

Test names against their expectations, read one by one: `test-pk_fit_multiscale.R` (49),
`test-pk_sim_multiscale.R` (9), the four added or changed in `test-pk_history_build.R`,
`test-recovery-multiscale.R` (13) and the three loops of `test-recovery-bundle.R`. Each name is held by its
expectations. Two with a premise in a comment and not in an expectation, both covered elsewhere: `:558`
"where the two starts stop at different places" (nothing asserts they differ; the `ms-one-start` row is
noticed) and `:963` "but a sample beside a positive" (its `beside` rows are not shown to sit at a site whose
occupancy is stuck; `:910` holds that case).

## Probed, nothing found

So the next round need not repeat them. Each was run, not read, unless it says so.

- `data-raw/recovery_run.R` end to end five times (above), and `data-raw/recovery_tables.R` on what it wrote.
- `keep_others()` taken from the script's text and run on built frames: cold then warm; occupancy then
  multiscale and each again in either order; multiscale first; a file of number-like names; the `7bd4c06`
  version as the control.
- The roxygen examples of `pk_fit_multiscale()`, `pk_sim_multiscale()` and the new one of
  `pk_history_build()`; the article's three worked examples' printed values (0.49, 0.39, 41 and 31 of 80, 11
  checks all passing, `litres` 0.5 to 2).
- `print()`, `pk_diag_gof()`, `pk_diag_boundary()`, `pk_diag_convergence()` and `pk_diag_sample()` on a
  multi-scale fit with dimnames on `y`, a covariate, replicates not run, unequal samples and a site left out;
  and on a fit of one sample a site, whose print names the three failed checks. No row name or name leaks.
- The `theta_high` mechanism on 600 surveys (first finding).
- `$` on every list and frame the diff reads (`scenario$p` beside `psi`, `truth$p`, `d$p`, `fit$fitted$p`,
  `f$low_p$p`, `sim$planned`, `x$state`): each key is there whole, so none answers by partial match. Read.
- `grep` for `expect_gt|lt|gte|lte(... info =` in `tests/`: none. Chunk labels of the article: unique. No
  mutation row edits a file under `data-raw/`, so the round-2 edit to `recovery_run.R` stales none.
- A note for whoever probes next: in this shell `diff` is a function over `git diff`, so a byte comparison
  wants `/usr/bin/cmp`.
