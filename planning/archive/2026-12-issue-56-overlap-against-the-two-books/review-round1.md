# Review round 1: the check and what it holds (#56)

One reviewer, on 2026-12-31, in a clone of the branch at `b4050e3` named `peek`, and six more
clones for the guards taken out. Nothing in the checkout was edited but this file.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and in
  full "Documentation Staleness", "An assertion that matches an interpolated value cannot see the
  claim around it" and "Do not edit files a long test run is reading". 22 headings not read.
- `code-check-r.md`: 6 headings read in full: "`source()`ing a config into the render environment
  leaks it into the next render", "Numeric routines that err at their edge, and `round()`", "`$` on
  a list partial-matches, so a longer sibling key answers for a missing one", "Rscript reads a
  script as it runs, so never edit a script while a run of it is in flight", "A `data-raw/` script
  must load the source tree, not the installed package", "`deparse(body(f))` excludes formal
  defaults, so a body scan cannot see a default". 136 not read.
- `code-check-shell.md`: none read, 79 not read: the only shell the diff adds is the resume block a
  skill wrote into `planning/active/progress.md`.
- `code-check-spatial.md`: none read, 103 not read: the diff has no spatial code.
- index, diff and changed files read from file.

## What was run

| what | result |
|---|---|
| `Rscript data-raw/bayesian_alignment_check.R <model>`, each of the four, one at a time | PASS each: 58, 36, 36 and 33 rows; 24, 30, 21 and 18 settings; overlap 6 quotes, 54 citations, 12 numbers |
| the four in one run with `overlap` moved to second in `models`, the body printing the files it read whole | occupancy none, overlap `recovery_interval.csv`, multiscale none, removal none: the setting does not stay behind for the model after |
| `python3 data-raw/bayesian_alignment_mutate.py`, tree as committed | 129 runs; 123 defects, 123 as expected; 70 failures the check can report, 68 seen red, the 2 excused; the three `csvs_own` cases 7, 7 and 6 FAIL lines, each for the reason it plants |
| the runner with the whole guard on a file that is not there taken out of the body | NOT AS EXPECTED, "a file of a model's own run that is not there" (the read stops on R's error) |
| the runner with only that guard's `bad()` line taken out | NOT AS EXPECTED, the same case (6 lines, none the setting's) |
| the runner with the whole guard on a `model` column taken out | NOT AS EXPECTED, "... that has a column of models" (6 lines: none of the six numbers is in `recovery.csv` read whole) |
| the runner with only that guard's `bad()` line taken out | NOT AS EXPECTED, the same case |
| the runner with the file read whatever the entry says | NOT AS EXPECTED, all three cases (each passes) |
| the runner with the arm `basename(f) != f` taken out | **ALL AS EXPECTED, 123 of 123**: finding 1 |
| 13 other values of `csvs_own` on overlap's own file | findings 1 and 4 |
| each of the file's 12 numbers walked to its cells in the pool | each is a cell of the run and design its sentence names (below) |
| a fit of each of the five models: its checks, `pk_diag_boundary()`, `predict()`, `convergence`; `recovery_fingerprint()` of overlap, richness and removal; a 3-survey `recovery_run()` of overlap | the pattern file's four new or changed rows hold of the code run, but for finding 3 |
| the issue numbers the branch cites (#13, #14, #83, #93, #95, #177, #179 to #182) resolved by title | each is about what its sentence says |
| the branch's added lines searched for private text | none found of these kinds: home paths, absolute paths of a machine, host names, addresses and ports, credentials, another repository's `owner/name` or `name#N`. Bare names of private repositories were not checked: this reviewer does not hold the list |

## Findings

### Each token, what it is computed from, and what it does not cover (asked for first)

| token | computed from, for overlap | what it is meant to hold | measured | not covered, and whether the header says so |
|---|---|---|---|---|
| a row owns a setting when the value is in its text | the setting's number matched against every number token of the owner row's third cell, or a check's name in backticks | the row states that setting | all 18 match in the phrase that states them; 16 match once, `0.05` twice (the pattern's `gof_alpha`) and `400` twice (`standard_rule`, both of the floor) | that the number is said of that setting: said ("whether a value a row holds is said of the right thing"). `peaks = 2` and `kappa = 5` are held by any bare 2 or 5 in the row: covered by the same sentence |
| the denominator, 18 settings | 2 defaults of the one export in overlap's own files that has any (`pk_fit_overlap()`'s `level` and `nboot`; `pk_sim_overlap()` has none) and 3 of two exports in shared files (`pk_diag_gof()`, `pk_diag_boundary()`); 2 of `recovery_bar`; 5 of `recovery_rule_overlap`; 6 check names, from one fit at 60 and 60 detections with `nboot = 0` and from the logged flags (the same six; a fit with resamples gave the same six) | what a review of the estimator must not miss | 18, as the plan predicted | the estimator's own tuned values are none of these: **finding 5** |
| `n_pages`, 54 | matches of the one citation form above "## The pages read", code spans and checked quotes' words blanked | every page citation is read | counted again by another expression: 48 with book and chapter and 6 with a citekey, 54; 10 and 13 distinct pages, equal to the two lists | a page written another way: said. The chapter of Rethinking p. 555 (2 citations) is not held, its running head having the folio last: said ("where the page's running head gives one"); it is chapter 17 on the page |
| `n_quotes`, 6 | the checked form | every quotation | 12 straight quote marks in the file and no curly one, all 12 in the six checked forms | nothing new |
| the number pool | 941 finite numeric cells of the five CSVs in overlap's rows (196) and occupancy's (745), and all 75 numeric cells of `recovery_interval.csv` (its `resamples`, `mcse`, `width` and `reps` with its `coverage`) | each of the 12 numbers is a cell of the run its sentence names | all 12 are: 0.933, 0.0035, 0.043, 0.024, 0.018 and 0.9145 in overlap's rows of `recovery.csv` (`identical`, `hundred`, `two_hundred`, `few`); 0.908, 0.930, 0.8865, 0.8885, 0.934 and 0.9155 in `recovery_interval.csv` alone. 0.0035 and 0.018 would also pass from occupancy's cells. Overlap's rows with the interval file cover 0.056 of the 1,001 values from 0.000 to 1.000; the pool covers 0.176 | the design and quantity: said. Which file an entry may name, and how far the pool may grow: **finding 4** |
| `mentions`, `aic` at 3 | code lines, comments left out, of the 10 files under `R/` the package lists for overlap | no line compares fits by AIC | the 3 lines are the entry comment's: one of the fit, two of `R/fit-object.R`. The pattern's other two tripwires over the 3 files that are overlap's alone: 0 and 0 | code in other words: said. One roxygen line of the fit has `aic` and is not counted: said (comments left out) |
| the three conditions on a file named in `csvs_own` | `basename(f) != f`, `file.exists()`, a column named `model` | the file is one under `research/`, there, with no `model` column | the second and third each go red when taken out; the first does not | **finding 1** |

### The findings

1. **[severity: fragile]** `data-raw/bayesian_alignment_check-model.R:262`, `data-raw/bayesian_alignment_mutate.py:394-401` — the arm `basename(f) != f` of the first `csvs_own` guard is shown red by no case. With `if (basename(f) != f || !file.exists(path)) {` changed to `if (!file.exists(path)) {` in a clone, the runner printed `123 defects, 123 failed as expected; ALL AS EXPECTED` and the same 70 and 68. The plan's Phase 3 lists three things the body holds of a file named (under `research/`, there, no `model` column) and Phase 4 planted two; the runner's docstring says in general that it does not show every arm of a condition is needed, but nothing says this arm was left. The case that reaches it, run here on overlap's own file: `csvs_own <- "../research/recovery_interval.csv"` gives 7 FAIL lines with the arm and would be read whole without it; `c("recovery_interval.csv", "../DESCRIPTION")` gives the one line. The message is also untrue in the first of those: it says the name "is not a file under research/" of a file that is one, named by a path.
   - **Rule:** code-check.md "Restore the bug and prove the guard fires"

2. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:52-53` — "its smoothing run, which would take the pool from 0.16 to 0.52 of the three-decimal values between 0 and 1" pairs two pools that differ by two files. Measured with the check's own rounding on the committed CSVs: 0.158 with neither file, 0.176 as the entry stands (the interval file in), 0.500 with the smoothing file and not the interval file, 0.516 with both. So the smoothing run takes the pool the entry has from 0.18 to 0.52, or the pool before either file from 0.16 to 0.50; 0.16 to 0.52 is what the two files do together, as the plan's own sentence had it ("with both files added whole it would cover 0.515"). `research/bayesian_alignment_overlap.md:226` says of the same number that the whole file "would let most mistyped numbers pass": 0.52 of the values is about half.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

3. **[severity: fragile]** `research/bayesian_alignment.md:401` (`recovery_no_gof`) — "an estimate with no model behind it has no survey to simulate (#13, #14)" is written of both models and is the comment's sentence at `R/recovery.R:84-86`, nearly word for word. Run: an overlap fit's `gof` row says "the estimate has no model of the detections behind it, so there is no survey to simulate"; a richness fit's says "the estimate fits no detection probability to any species, so there is no survey to simulate", and its help says "No detection probability is fitted to any species, so there is no likelihood". Elsewhere in the tree only overlap is called an estimate with no model behind it (`CLAUDE.md:21`, `research/recovery.md:1818`; richness is "Like activity overlap it has no likelihood", `research/recovery.md:2089`). The row gives richness a reason its fit does not give, before richness is read (#80), and then says "why each has no check is read in its own file". The rest of the row holds when run: `recovery_gof.csv` has rows for occupancy, multiscale and removal only, and `recovery_fingerprint()` returns no statistic and no `gof` for overlap and for richness, and both for removal.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

4. **[severity: fragile]** `data-raw/bayesian_alignment_check-model.R:259-271`, `data-raw/bayesian_alignment_check.R:49-53` — any file under `research/` with no column named `model` passes as a model's own run, and the header does not say the check cannot see which. Run on overlap's own file, each PASS with no FAIL line: `recovery_interval.csv` with `recovery_smoothing.csv` (the file the header says does not belong; the pool is then 0.52), with `recovery_range.csv` (richness's run), and with `references.csv` (no run at all). The header states the rule ("only a small one belongs") beside the setting, and for the like case of an owner written `pattern:<row>` it says the check does not check it and the review reads it; here it says neither, and "WHAT IT CANNOT SEE" has no clause for it. Lesser, and failing the right way: a name that is empty, `.`, or a file that is no CSV stops the run on R's own error (exit 1, no `FAILED` line) where a FAIL line was meant, and `NA` is refused only because `NA || TRUE` is `TRUE`.
   - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

5. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:73` — the denominator asks nothing of the values this read is about. The estimator's tuned choices are top-level constants of its own files, not defaults of an export or elements of the rule: `overlap_switch`, `overlap_smooth`, `overlap_interval`, `overlap_kappa_max`, `overlap_nu_max`. Each is held because a row anchors its line by hand, which is the author's list the denominator exists to stand behind. Of the 9 top-level constants in the three files that are overlap's alone, 3 have no anchor on their first line: `recovery_interval_overlap` (`R/recovery-overlap.R:152`, the 999 resamples and the design the row `resamples_in_designs` quotes), `recovery_smoothing_overlap` (`:20`; only its `smooth =` line is anchored, so its `sizes`, which the row `standard_rule` reads as "the largest number that run held", and its ten patterns, the "45 pairs", are held by nothing) and `overlap_kappa_table` (`R/pk_fit_overlap.R:261`, a starting grid). Of the defaults of functions that are not exported, `order = c("percentile", "basic", "moved")` (`R/recovery-overlap.R:165`, what `interval_rule`'s "a tie to the simplest" rests on) and `rule = recovery_rule_overlap` are on no anchored line. A new top-level constant in `R/pk_fit_overlap.R` would ask for no row. The header says this of "a constant inside a function body" only, and the file's own "Limits of this read" lists what the check fails on without saying a constant of the estimator is not among them.
   - **Rule:** code-check.md "A proxy is not the property"

6. **[severity: fragile]** `data-raw/bayesian_alignment_check.R:505-509` — the entry's comment says of the four checks not run that "the shared code that reads it is the pattern's row `checks_no_optimiser`". That is so of three. The reason for no goodness-of-fit check is read by `pk_diag_gof()` (`R/pk_diag_gof.R:96-99`), which `checks_no_optimiser` does not anchor or describe (its two anchors are in `R/pk_diag_convergence.R`), and no pattern row anchors those lines. The owners themselves are sound as far as the check can hold them: each of the four names is in its owner row's text, and `research/bayesian_alignment_overlap.md:176` makes the claim of the three convergence rows only.
   - **Rule:** code-check.md "A guard that fails toward pass"

### Read and found sound

- `csvs_own`: read by `exists(..., inherits = FALSE)` as `pattern` is; the three models whose entries do not set it pass; it does not stay behind for a later model (the loop's `rm()` of every entry's names, shown above); a file with a `model` column and a file that is not there are each refused with the six numbers failing beside the setting; `NULL` and the setting left out both give the six numbers alone.
- `reviews$overlap`: every anchor is one whole line once and each row cites the first (the check); `pattern` lists the 11 names the two share; `mentions` is the count the comment gives; `tiny_fit` returns the six checks; `n_quotes` 6 and `n_pages` 54 by a second count; `numbers_other` is rightly empty (the file's smoothing numbers are in points or to two decimals).
- The pattern's `choices`: `checks_no_optimiser` at `R/pk_diag_convergence.R:45` with the `not_run` line, `recovery_no_gof` at `R/recovery.R:89` with the fingerprint's line, and the second anchors of `boundary_reads_headline` (`:92`) and `interval_follows_parameter` (`R/fit-object.R:204`), each there once.
- `research/bayesian_alignment.md`, run: an overlap and a richness fit each say they have no optimiser and come back with the three convergence rows not run, `pass` `NA`, each with the fit's reason; a removal fit names `optimiser` alone; a run's flags give a row not run no share and `ran` 0; both fits with no design get 0 rows from `pk_diag_boundary()` and a refusal from `predict()`. "Fifty-eight", the header's two rows and two sentences, "The models", and the tallies in "In brief" (four by design, nine more) agree with the check's 58 rows and its verdict counts; no other file counts the pattern's rows but the overlap file's 58 (11, 14, 5 and 28, which sum).
- `research/README.md`: 58, 36, 36 and 33 are the tables'; 24 and 12, 17 and 19, 11 and 22 are the entries' `pattern` lists and the remainders.
- `CLAUDE.md` and `research/lessons.md`: each changed sentence holds (the models the check covers; `csvs_own` read whole into one model's pool; the anchor that held a call named `bad(`, which the runner's scan reads; two of four issue drafts narrowed, by the findings' record).
