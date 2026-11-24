## Checklist read

Round 2 of `/code-check branch` on `14-richness-and-coverage-that-show-they-rec`, commit
`8b2998a`, diff against the merge-base with `origin/main` (`eac8ed0`), read whole with
`planning/active/review-round1.md` and `git show af464b5`. Read by a reviewer with no prior
context. Everything run was run in a detached worktree of `8b2998a` under `/tmp`
(R 4.5.2, iNEXT 3.0.2, testthat 3.3.2, Apple M1 Max), removed afterwards with its scratch
libraries. Nothing in this checkout was edited or run but this file.

- `code-check-python.md`: in full (9 headings). The diff holds no Python; nothing applies.
- `code-check-r.md` (130 headings): 25 read, 105 not read. A few evidence paragraphs written as
  one line longer than about 1,100 characters were cut at that length; every rule's lead and
  body was read. Read: "Moving prose into a code chunk hides it from tools that scan the
  document"; "A duplicate knitr chunk label fails the build, and reading the diff will not find
  it"; "`kable()` with no `format` writes a pipe table, and `kable_styling()` rebuilds it
  without `table.attr`"; "`paste()` with a zero-length argument returns length ONE, not zero";
  "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it
  looks"; "`package_version()` errors on a pre-release version string"; "Under `R CMD check`,
  tests run from a temp dir against the INSTALLED package"; "A `function(...)` mock hides
  arguments the real callee no longer accepts"; "A `pkg::` call in a test passes
  `devtools::test()` and fails `R CMD check` if `pkg` is undeclared"; "Tests that silently do
  not run"; "ggplot2 legends and labels: a key for an unused factor level, and ggrepel labels
  that must avoid each other"; "`ifelse()` with an all-NA test returns a logical vector,
  whatever `yes` and `no` are"; "`$` on a list partial-matches, so a longer sibling key answers
  for a missing one"; "A `data-raw/` script must load the source tree, not the installed
  package"; "Read-back shape must match write-back shape"; "`sort()` and `order()` collate by
  `LC_COLLATE`, so a canonical form is locale-dependent"; "A scalar helper called from `glue()`
  or `mutate()` recycles instead of erroring"; "`load_all()` refuses an installed dependency
  below the `Imports:` floor, so measure old-against-new from a frozen worktree"; "testthat
  counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()` skips only its own
  `test_that()` block"; "A URL handed to a reader goes through R's 60 s connection timeout";
  "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a
  `tryCatch(error =)` around it never fires"; "Regenerated binaries churn git even when nothing
  changed"; "A library call that dispatches on a global option is not a pure function";
  "`data.frame()` recycles a scalar against a zero-length column".
- `code-check-shell.md` (73 headings): 1 read, 72 not read. Read: "Git plumbing calls whose
  default answers a different question" (the scripts' `git status --porcelain
  --untracked-files=all` guard), its bullets and the first of its evidence. The diff holds no
  shell script.
- `code-check-spatial.md` (96 headings): none read, 96 not read. The diff uses no spatial tool.
- `code-check.md` (38 headings): 17 read, 21 not read. The prose of all 14 under
  `## Mechanisms` (table rows skipped), and in full "An assertion that matches an interpolated
  value cannot see the claim around it", "Documentation Staleness" and "A pluralisation marker
  takes the quantity of whatever was substituted last". None of `## Security` or
  `## Spreadsheets and PDFs`: the diff holds no credential and no document of those kinds (its
  one network call, Crossref by DOI in `data-raw/vignette_bib.R`, is unchanged but for three
  DOIs).

## Findings

Six. None is a wrong number in what a fit returns. Round 1's six fixes each do what the commit
says (run again here, under "Checked, and not a finding"); two of them stop one step short,
and those are findings 2 to 4. The other three are in what round 1 did not read: the article,
its `.bib`, and the log the last commit added.

To read the article against the code, a copy of `data-raw/recovery_run.R` was run for
richness at its own 2,000 surveys inside the review copy, the copy installed to a scratch
library with that bundle, and `vignettes/richness.Rmd` rendered from the install: it builds,
and every `stopifnot()` in it holds. What follows is what the rendered page says.

- **[severity: bug]** `vignettes/richness.Rmd:635`, with its guard at `:579` — the page says of
  the second camera survey's community: "is inside from 400 units, so it would have set the
  same range." It would not have: the range is 600 to 2,000, and the package's own rule on the
  committed bundle's rows gives 400 for that spread.

  ```
  > for each spread k: peek:::recovery_range_choose(rg$cells, chooses = k)
  camera    : floor 600  ceiling 2000
  camera_62 : floor 400  ceiling 2000
  many_rare : floor 2000 ceiling 2000
  even      : floor 100  ceiling 2000
  ```

  The guard beside the sentence is `two_first <= floor_units` (400 <= 600), which holds for
  any spread that is inside by the floor, so it passes on the sentence's number and cannot see
  its conclusion. The run is being made again from the same seed, and `camera_62` at 400 is
  inside by more than rounding (off 0.0329 + 2 x 0.0065 against 0.05; interval 0.927 - 2 x
  0.0058 against 0.90), so the sentence will print the same. What the rows support is that the
  range chosen lies inside the one this community would have set; if "the same range" is
  wanted, the guard is `two_first == floor_units`, and it fails.

  Two more sentences of the same page say what the package's rule or the bundle does not, each
  with no guard:
  - `:723` "The surveys in the table below each miss one of the conditions" (and `:187`,
    `:470`, "surveys that miss one"). By `recovery_in_rule_richness()` five of the ten miss two:
    `repeat_few` (visits, units), `many_rare`, `many_rare_400`, `second_survey` and `even`
    (spread, units), as `test-recovery-richness-designs.R:262-266` asserts.
  - `:776` "This is the one kind of survey where the check fails often". The coverage check
    fails in 0.44 of the 15-unit surveys (0.8845 of `even`'s) in the run made here, and the
    chunk above it asserts `flag("few_units", "coverage") > 0.3`.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

- **[severity: fragile]** `R/pk_fit_richness.R:37-41` (so `man/pk_fit_richness.Rd:60-64`),
  `vignettes/richness.Rmd:275-276` and `:650-654`, `data-raw/richness_range.R:20`, and the test
  at `tests/testthat/test-pk_fit_richness.R:170` — round 1's fourth finding, one sentence over.
  That fix made the page say what iNEXT's standard error and upper end are in the third
  branch of `ChaoRichness()` (no species detected in exactly one unit, or one and none in
  exactly two). The sentences about its **lower** end, on the same page and in the article,
  still describe the other two branches as all three:
  - help page: "The lower end is not iNEXT's. Its interval starts above the species observed
    ... over simulated surveys it held the truth less often the more units a survey had";
  - article: "`iNEXT`'s interval starts above them, so once a survey has found every species
    it cannot hold the truth"; "so its lower end is always above the species observed"; "The
    more units a survey has, the more often that happens".

  In the third branch iNEXT's lower end is `max(D, D / (1 - P) - z * se / (1 - P))` (3.0.2,
  read in source), which is the species observed, so there the fit's lower end is iNEXT's:

  ```
  > iNEXT::ChaoRichness(c(20, 2, 3, 3, 8, 12), datatype = "incidence_freq")
    Observed Estimator Est_s.e. 95% Lower 95% Upper
  1        5         5    0.442         5     6.157
  ```

  Measured on the camera spread, 400 surveys a size (seed 20261201):

  ```
  units  third branch  iNEXT's lower end == species observed  iNEXT's holds the truth: third branch / the others
    600     0.0125        0.0125                                 0.20 / 0.85
   1000     0.15          0.15                                   0.73 / 0.61
   2000     0.76          0.76                                   0.96 / 0.07
  ```

  So at the range's ceiling iNEXT's lower end is the species observed in three fits in four,
  and its interval holds the truth in 0.96 of those, most of them surveys that have found
  every species. "Less often the more units" is not what the committed bundle's own column
  shows either (`cover_inext`, camera, by size): 0.8605, 0.8955, 0.898, 0.913, 0.8805, 0.825,
  0.6105, 0.7465. It rises to 250 units, and rises again from 1,000 to 2,000, which the
  article's table prints (61.1% then 74.7%) two lines under "the more units a survey has, the
  more often that happens"; the chunk's own comment has it right ("theirs rises, then falls").
  The test that holds the claim, `expect_gt(theirs[[4]], theirs[[1]])`, runs on four surveys
  of 50 units with 20 rare species, all in the first branch, so it cannot reach the case. No
  number a fit returns is wrong by this, and the decision (19) stands on the bundle's rows:
  iNEXT's interval is under the bar from the floor up. The sentences are public, and are the
  reason the page gives for the change.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug]** `data-raw/recovery_run-fits.R:230-235` (the branch edits this script at
  `:107`, round 1's fix is at `:163-164`, and the defect is older than the branch: it holds for
  overlap since peek#13) — the script's second mode refuses every output its first mode writes
  for richness. `read_output()` stops on a log-likelihood that is not finite, and a fit with
  no likelihood prints `NA` there in every line. With round 1's fix the run half now ends as
  it should (a cut copy, the bundle's path out of `depends`, at the bundle's own 2,000
  surveys):

  ```
  $ Rscript fits_cut.R richness sixty > fits_sixty.out
  # the logged run's rows for this design: reproduced
  # the logged run's: code, reps, seed, unmarked, inext, r, machine | not the logged run's: nothing
  # finished 2026-11-23T16:15:05Z
  $ Rscript data-raw/recovery_run-fits.R compare fits_sixty.out fits_sixty.out
  Error in read_output(args[[2]]) :
    fits_sixty.out has a log-likelihood or an estimate that is not a finite number
  ```

  Round 1 wrote that without its fix "`compare` refuses its output"; with it, `compare` still
  does, for this reason. The header also prints `# unmarked` (`:116`) and no line for iNEXT,
  though `now` holds its version, so two outputs made under two iNEXTs would list the same
  things about themselves. A model named in `recovery_no_gof` has no likelihood to compare:
  the refusal is for a number that should be finite and is not.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `tests/testthat/test-pk_fit_richness.R:11`,
  `test-recovery-richness.R:13`, `test-recovery-richness-designs.R:48` and `:221`,
  `test-recovery-bundle.R:73`, and `R/pk_fit_richness.R:111` (`@examplesIf`) — round 1's third
  and fifth findings, where they meet. The fit now asks for iNEXT 3.0.0
  (`check_backend("iNEXT", richness_inext)`), and every skip and the example still ask only
  whether iNEXT is installed. With an older one the suite is red where it should skip.
  Reproduced with a stand-in package named iNEXT at version 2.0.20 (CRAN's release until
  2022-08-29) first on the library path:

  ```
  iNEXT seen: 2.0.20
  test-pk_fit_richness.R            tests 14  failed 1  error 12  skipped 0  passed 5
  test-recovery-richness-designs.R  tests 10  failed 0  error 1   skipped 0  passed 126
  test-recovery-richness.R          tests 10  failed 0  error 10  skipped 0  passed 0
  > pk_fit_richness(y)
  This fit needs iNEXT 3.0.0 or later, and 2.0.20 is installed. Update it with `pak::pak("iNEXT")`.
  ```

  With no iNEXT at all the same files skip (0 errors; 1, 2 and 1 skips), so round 1's fix
  holds for the case it was written for. `skip_if_not_installed("iNEXT", minimum_version =
  peek:::richness_inext)` closes the tests; the one failure is the test that holds the two
  floors together, which is right to fail and would then be skipped with its file, so it
  wants to sit outside the skip or in `test-utils.R`. The example's condition is the same
  question.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** `vignettes/richness.bib:47`, written by `data-raw/vignette_bib.R:65`
  — the article's reference list prints "iNEXT: an R package for rarefaction and extrapolation
  of species diversity ( H ill numbers)". Crossref's record of the DOI holds the title as

  ```
  'iNEXT: an R package for rarefaction and extrapolation of species diversity (\n   <scp>H</scp>\n   ill numbers)'
  ```

  and `gsub("\\s+", " ", gsub("<[^>]+>", "", title))` takes the tags out and turns the line
  breaks around them into spaces. It is in the rendered page's References as written above.
  The file says "do not edit", so the fix is in the script, where two authors' names are
  already put right by hand (`:70-71`): drop white space next to a tag that was removed
  inside a word, or name this title.
  - **Rule:** none

- **[severity: fragile]** `data-raw/logs/bayesian_alignment/20261123_bayesian_alignment_check.txt`
  (added by `8b2998a`; logs are left out of the diff file) — the branch's run of the alignment
  check is committed under the name a run on `main` takes. The directory's README
  ("From 2026-11-22 a log made on a feature branch carries its issue as `i<N>`"), CLAUDE.md
  ("a branch run renames it before commit: written under a date main already has, it
  overwrites main's log") and the plan's Phase 5 ("its log renamed with `i14`", unticked) each
  ask for `20261123_i14_bayesian_alignment_check.txt`; the same day's log of #13 is
  `20261123_i13_...`. `origin/main` has no log of that date yet, so nothing is overwritten
  today: a check run on `main` dated 2026-11-23, or another branch that forgets the same way,
  meets this file at the merge. The log itself is good evidence (it names `af464b5` and says
  the tree was as committed). Running the check in the review copy rewrote that same file
  there, which is how it was seen.
  - **Rule:** none

## Checked, and not a finding

What was run in the review copy at `8b2998a`, so a later round need not repeat it.

- **Round 1's fixes, each run.**
  - `logged()` in `recovery_run-fits.R`: reproduced above, "reproduced" at the bundle's own
    count for `sixty` and `two_thousand`, where it stopped with an error before.
  - The range table's two columns: `recovery_tables.R:278-279` read; the two shares are under
    their own names and are the CSV's `flag_coverage` and `flag_seen_twice`.
  - The designs test's skips: with no iNEXT on the library path the file runs 10 tests, 0
    errors, 2 skips, 120 passed.
  - The help page's third branch and its test: `no_trace_by_hand()` is iNEXT 3.0.2's source
    formula (`var_obs` over the units, `D / (1 - P)` as the centre), and the test passes on
    three surveys and two levels.
  - The version floor: `check_backend()` refuses by name below the floor; the four mutation
    rows the fix added or changed (`rich-fit-backend`, `rich-fit-backend-version`,
    `rich-fit-inext-floor`, `backend-version-unasked`) were run by id with
    `rich-fit-lower-inext`: 5 of 5 noticed, each by the test it names.
  - The alignment check: `Rscript data-raw/bayesian_alignment_check.R` in the review copy,
    with the two PDFs: `PASS`, 53 rows for 53 choices.
- **All 536 mutation rows** apply exactly once and the planted file parses (replayed outside
  the script), with no duplicated id.
- **The tests.** `test-pk_fit_richness.R` (164 expectations), `test-pk_sim_richness.R` (47),
  `test-recovery-richness-designs.R` (136), `test-recovery.R` (163), `test-utils.R` (10),
  `test-names.R`, `test-peek-package.R`, `test-fit-object.R`, `test-pk_diag_sample.R`: no
  failure, error or skip. `test-recovery-bundle.R`, with a richness bundle built in the review
  copy: only the eight digest tests the brief names fail (four models, the samples, smoothing,
  interval and range bundles); the richness bundle's two tests and the range bundle's content
  test (99 expectations) pass.
- **The logged-run script for richness, whole, from a copy**: 2,000 surveys a design, 3
  minutes, every standard design meets the bar (richness 3.5%, 1.9% and 0.2% above the truth,
  intervals 0.9485, 0.964, 0.967; the nearest margin, `six_hundred`'s bias, is 4.6 Monte Carlo
  errors inside 5%). It wrote only inside the review copy.
- **The article renders** from an install holding that bundle and the committed range bundle,
  with no warning; its 25 chunk labels are unique; it has no footnote and no `\@ref`; every
  key it cites is in `richness.bib` (7 entries, in the order the script sorts them). Every
  number in its prose was read against the two bundles and the tables beside it; apart from
  the first two findings they agree. `number_words[...]` is asked for 4, 3 and 2 in the
  worked example (seed 11) and for 3, 6, 8, 10 and 13 elsewhere, all in range.
- **`b$gof`, `b$bar`, `rg$choice$floor`, `near_cover$n`** and the article's other `$` reads
  have an exact name in the list or frame they read (`gof` is a key of the bundle, set to
  `NULL`, beside `gof_scenarios`; `n` is a column beside `n_rest`), so none is answered by a
  longer sibling.
- **README.md**: the three additions say what the code does; the article's title and link are
  the article's; `pkgdown::check_pkgdown()` finds no problem (the two exports are selected by
  `starts_with()`); `tools:::.check_packages_used_in_tests()` prints nothing;
  `devtools::document()` changes nothing.
- **`pk_sim_richness()` given whole numbers as integers** past a matrix's size
  (`pk_sim_richness(100000L, 100000L, p = 0.5)`) stops with "missing value where TRUE/FALSE
  needed" and an overflow warning, where doubles get the message written for it. It stops
  either way, so it is said here and not above.

## Not checked

- `R CMD check` and `lintr` were not run, and the whole suite was not timed: the plan's
  Phase 5 has each. The live `test-recovery-richness.R` was not run again; no file it reads
  changed since round 1 but `R/pk_fit_richness.R`'s backend line.
- The whole mutation table was not run, only the five rows above.
- `data-raw/richness_range.R` was read and not run: round 1 ran a cut copy and replayed its
  second measurement, and the file has not changed since.
- `data-raw/vignette_bib.R` was read and not run (it rewrites every article's `.bib`); the
  Crossref record behind the fifth finding was fetched by its DOI alone.
- The rendered article was read as text and its first figure looked at; the other two figures
  and the page at phone width were not.
- `NEWS.md` and `research/recovery.md`, which the brief says are not written yet, and the
  planning files, read only for what the code is meant to do.
