# Review round 6 (#121): the merge of main, the clock's mutation rows, their log

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped); of the
  stand-alone rules, none applied beyond "Documentation Staleness" (index line). 
- code-check-r.md: 8 of 136 headings read in full: "testthat counts an uncaught error under
  `error`, not `failed`", "`nzchar(NA)` is TRUE", "`ifelse()` with an all-NA test returns a
  logical vector", "`match()` treats NA as a matchable VALUE", "Rscript reads a script as it
  runs", "as.POSIXct on a Date pins UTC midnight", "A duplicate knitr chunk label fails the
  build", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package";
  128 not read (index only).
- code-check-shell.md: 0 headings read (no shell in these changes); index only.
- code-check-spatial.md: 0 headings read (the longitude / 15 check uses no spatial tool); index
  only.

What was run, in a detached worktree of HEAD (543ae6d), since removed: the examples of
`pk_records_wi()`, `pk_history_units()` and `pk_history_times()` (all run); `devtools::document()`
(no change to `man/`); every test file but the five live recovery files (558 tests, 0 failed,
0 errors); `pk_history_units()` on a read with `utc_offset = -6`, by `cuts` and by `by` (every
row, the added no-taxon rows included, keeps -6), and without (NA throughout); each of the 21
new rows' `from` string counted in its file (each exactly once); the mutants of rows
`wi-offset-finite` and `wi-offset-partly-named` applied to a copy of `wi_offset_read()` and
called on NA, NaN, Inf, -Inf and partly named vectors. Added lines over 120 characters in `R/`
or `tests/` on the branch: none. `origin/main` gained one commit since the merge (76659e2), which
touches only `CLAUDE.md`.

## Findings

- **[fragile]** data-raw/recovery_mutate.R:6595 and :6622 — two rows' `what` says the mutant
  lets the input through, and it does not. `wi-offset-finite` ("an offset that is missing or not
  finite let through") removes the `is.finite()` test, but every non-finite input still stops:
  NA, NaN and a partly NA vector at `if (out[1] < -12 ...)` with "missing value where TRUE/FALSE
  needed", Inf and -Inf at the range check ("it holds Inf."). `wi-offset-partly-named` ("an
  offset with no name among named ones let through") removes the blank-name test, and the read
  still stops, at the unknown-name check, as "`utc_offset` names a deployment the bundle lacks: ."
  (or ": NA."). Both mutants are real defects (a stop with a message that names the wrong cause),
  and the log shows each noticed only as an uncaught error (0 failed, 1 error), which is what a
  changed message gives an `expect_error(..., regexp)` in testthat 3e. So the rows are sound and
  their descriptions are false; the log (lines 684, 698) repeats them. Row `wi-offset-unnamed`
  already words the same shape correctly ("let through to an unclear stop"). Reword both, e.g.
  "an offset that is missing or not finite stopped with no message of its own" and "an offset
  with no name among named ones stopped as a deployment the bundle lacks".
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[fragile]** research/records.md:327 — #79's Units section, kept as it was by the merge,
  still says "where a reader keeps a camera's local clock as UTC (#121), a cut falls at local
  midnight". After this branch no reader keeps the clock as UTC: `pk_records_wi()` without an
  offset marks the rows `utc_offset` `NA`, which this file's own column note (lines 61-62) defines
  as "a camera's clock not placed in UTC", and with an offset the cut falls at UTC midnight (18:00
  on a camera six hours behind). The sentence cites #121 as the issue that leaves the clock
  labelled UTC, where #121 is the change that ends that. The merge updated the other sentences
  naming the steps that count UTC days (help, NEWS, the clock section's last bullet) and missed
  this one, which states the same fact from #79's side. The local-midnight half stays true of a
  read with no offset; the fix is to say so ("where a reader leaves a camera's clock unmoved, its
  `utc_offset` `NA`, a cut falls at the camera's midnight").
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness" (its
    paragraph on grepping main's added lines for the invariant's old form after a merge)

Checked and clean: the merged `@examples` of `pk_records_wi()` run and say true things (the
example bundle's 8 deployments have no event name; its sites are at about 84° W, 10° N, Costa
Rica); the merged deployments paragraph and the clock section's list of day-cutting steps hold
of the code; `pk_history_units()` keeps `utc_offset` on every piece and added row; records.md
reads in order (times of day, the cameras' clock, then units and short visits) with no lost or
repeated text, and its header names #79, #121 and #125; NEWS's development entry sits above
0.4.0 and its added "units" is true of `cuts`. The other 19 new rows each make a real defect,
are described by their `what`, and name the test files that noticed them; every test the branch
added is red under at least one row in the log, and the log names no host or home path.

index, diff and changed files read from file
