# Code-check round 1, branch 71-backlog-move-6-estimator-inputs-from-rec (#55, #71)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (all 14), table rows skipped; of the
  rules that stand alone, "An assertion that matches an interpolated value cannot see the claim
  around it". Not read: the other stand-alone, Security and Spreadsheets headings (none names a
  tool or shape this diff uses).
- code-check-r.md, read by heading (11): "`sort()` and `order()` collate by `LC_COLLATE`, so a
  canonical form is locale-dependent"; "as.POSIXct on a Date pins UTC midnight; on a character it
  uses the machine zone"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes`
  and `no` are"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more
  loosely than it looks"; "Tests that silently do not run"; "Under `R CMD check`, tests run from a
  temp dir against the INSTALLED package"; "A `pkg::` call in a test passes `devtools::test()` and
  fails `R CMD check` if `pkg` is undeclared"; "`match()` treats NA as a matchable VALUE, so two
  unknowns join to each other"; "Numeric routines that err at their edge, and `round()`";
  "`data.frame()` recycles a scalar against a zero-length column"; "A library call that
  dispatches on a global option is not a pure function". Not read: the other headings of the
  file (about 120).
- code-check-spatial.md, read by heading (1): "`atan2(0, 0)` is 0, so two points at one place have
  a bearing of due north". Not read: the other headings (about 125).
- code-check-shell.md: no heading read (the diff has no shell); about 115 not read.

What was run, in a detached worktree of HEAD under the scratchpad (removed afterwards; the
checkout was not touched):

- `test-pk_history_times.R`: 18 tests, 0 failed, 0 errors, 0 skipped (activity 1.3.4 installed).
- Every `times-*` row of `data-raw/recovery_mutate.R` (25 rows) planted one at a time in the copy
  (source string counted exactly once, planted file parsed), then the named test file run: all 25
  noticed. `times-sites-columns` is noticed by an error, not a failure: testthat 3e passes the
  unmatched "no row in `sites`: b" error through `expect_error(..., "latitude")`, which is the
  defect surfacing, not an unrelated crash. `times-no-wrap` is noticed by test 5 (anchored mapping)
  as well as the activity oracle, so it does not rest on a skippable test alone.
- `test-references.R`, `test-names.R`, `test-recovery-bundle.R`: 0 failed, 0 errors, 0 skipped.
- The four suntools reference values in the NOAA test recomputed from suntools 1.1.0 independently:
  they match to the printed 0.001 minute, so that test is not built from `sun_times()`'s output.
- The roxygen example run alone: runs, 60 times a taxon, overlap 0.417.
- references.csv counts recomputed: 150 rows, 140 supported or naming the work, 10 in part, 20 bib
  rows; 118 + 20 = 138; as research/references.md now says.

## Findings

- **[severity: fragile]** research/records.md:259 — The new section says sunrise and sunset are
  NOAA's equations "evaluated at that date's local noon". The code does not do that:
  `sun_times()` (R/pk_history_times.R:206-210 comment, and the second `event()` calls) takes the
  sun's declination and equation of time at mean noon and then again at each event's first
  estimate, and the test comment and the mutation row `times-one-pass` exist precisely because
  noon alone puts the equinox sunrise at 49 degrees about 0.52 minutes off. A reader re-deriving
  the method from the research file builds the one-pass version the tests reject. Reword to the
  two passes, as the function's own comment states them.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No other finding. The function's logic (event step, mean-solar day, NOAA terms, polar handling,
anchoring against activity's `transtime()`, warning counts, output order) was read line by line
and held against the tests and the planted defects above; the mutation rows' replacements are
each seen by the tests they name.

index, diff and changed files read from file
