# Code-check round 4 (#12): the whole branch, weighted on what changed after 9973bd6

## Checklist read

- code-check-python.md, read in full (nothing in this diff is Python).
- code-check.md: the prose of every H3 under `## Mechanisms`, rows skipped; read closely "A guard
  that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the
  property", "Restore the bug and prove the guard fires", "One fact derived twice", and from the
  standalone rules "Documentation Staleness".
- code-check-r.md, full sections: "`tolerance` in testthat is RELATIVE...", "testthat counts an
  uncaught error under `error`, not `failed`", "`sub()` takes one replacement, not one per
  element", "`ifelse()` with an all-NA test...", "Serialization"-adjacent CSV rules
  ("`read.delim()` quotes by default...", "CSV whitespace..."), "Under `R CMD check`, tests run
  from a temp dir against the INSTALLED package".
- code-check-shell.md and code-check-spatial.md: no heading's tool, shape or pattern is used by
  this diff (no shell scripts, no spatial code); index only.

How checked (all in a detached worktree of HEAD `93a73f7` under the session scratchpad; the
checkout was not edited except this file):

- Installed the branch into a scratch library and rendered `vignettes/removal.Rmd`; every
  `stopifnot()` held. Read the rendered text against the bundle
  (`inst/vignette-data/recovery_removal.rds`) and `research/recovery*.csv`.
- `data-raw/recovery_tables.R` re-run in the worktree: `research/recovery.md` unchanged (tables in
  step with the CSVs).
- Occupancy and multi-scale rows of all six CSVs compared with 9973bd6: identical in every earlier
  column (the merge script's claim and the research header's hold).
- `test-recovery-bundle.R` (12 tests) and `test-pk_fit_removal.R` (20 tests, FSA installed):
  0 failed, 0 errors, 0 skipped. No file under `R/`, `tests/` or `DESCRIPTION` changed since the
  bundles' commit `524ae86`. `pkgdown::check_pkgdown()`: no problems.
- Sources checked against the PDFs in Zotero storage: Chao (1987) eq. 12 is on p. 787 (log(N − S)
  normal); Peterson et al. (2004) p. 462 abstract says capture efficiency "decreased considerably
  (mean, 1.71 times lower) with successive passes" and removal underestimated abundance; Hedger
  et al. (2013) accepted manuscript lines 94–96 restate Riley and Fausch's 30-fish threshold and
  compare Zippin, Seber and Carle & Strub. All three citations hold.
- Every mutation row parsed from `data-raw/recovery_mutate.R` at HEAD and at 9973bd6 and compared
  row by row: 388 rows each, none added or removed, one changed (below).

## Findings

- **[severity: bug]** data-raw/recovery_mutate.R:533-536 — the line-wrapping in `524ae86` moved
  the replacement `""` of row `boundary-interval-kept` inside `paste0()`:

  ```r
  edits = list(c(
    paste0(
      "  fit$estimates[fit$estimates$parameter %in% flagged | (derived & length(flagged) > 0),",
      " interval_cols] <- NA_real_\n", ""
    )
  )),
  ```

  so the edit is a length-1 vector and `e[2]` is `NA`. The pre-check (line 2998) reads only `e[1]`
  and passes (found once). Then line 3033, `sub(e[1], NA, text, fixed = TRUE)`, returns `NA` for
  the whole file, and `writeLines()` writes `R/fit-object.R` as the single line `NA` (reproduced:
  "file now: NA"). Every function in that file (`fit_checked()`, `boundary_flagged()`, ...) is
  gone, so every test in `pk_fit_occupancy|fit-object|recovery-occupancy` errors: the row reads
  NOTICED whatever the guard does, the defect it names (a flagged parameter keeping its interval)
  is never tested, and `reddened` takes in nearly every test of those three files, so tests no
  real row turns red drop off the "under none" list the run ends with. At 9973bd6 the row was a
  correct pair; it is the only one of 388 rows the rewrap changed. The full mutation table now
  running on the other machine is affected if it started at or after `524ae86`, and the planned
  "tests no mutation row turned red" subsection of research/recovery.md would be written from it.
  Fix: close `paste0(...)` before `""`; and the pre-check could refuse any edit that is not two
  non-NA strings, since this failure reads as success.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" ; code-check.md "A guard that fails toward pass"

- **[severity: bug]** vignettes/removal.Rmd:133-136 and 543; research/recovery.md, the
  `falling_p` bullet ("No check flags it") — the article says "**The checks flag only the
  first.**" and, of a capture probability that falls by pass, "No check flags it." The
  recovery fits behind those sentences ran six of the seven checks (Table 3's caption: "every one
  but goodness of fit"; the research flags table: "every design | gof | not run"), and the
  goodness-of-fit check, measured on that very survey, fails it in 12% of surveys (0.115 in
  `recovery_gof.csv`) against 4% (0.045) where the model holds, as the answer's own next clause and
  Table 4 say. A reader takes "No check flags it" as a statement about all the checks the fit
  returns, and the article's own table contradicts it. The sentences are true only of the six
  checks the recovery ran; "no check but goodness of fit, which fails 12% of them" (or
  equivalent) is what the bundle supports.
  - **Rule:** code-check.md "A proxy is not the property" (the guard `flag("falling_p") == 0`
    reads the six checks the recovery ran, and the sentence claims all seven)

- **[severity: fragile]** research/dependencies.md:173 (written from
  data-raw/dependencies_tables.py:51) — the FSA row's verdict still reads "build, tested against
  it (provisional, peek#12)", while the same file's header now says "removal is confirmed as our
  own by its recovery test (#12)" and "What was decided" says removal met the bar and FSA is in
  Suggests as its oracle. Occupancy's row was updated the same way at #3 and #11 ("wrap: confirmed
  for occupancy (peek#3); multi-scale is our own (peek#11)"); removal's was not, so the file says
  both provisional and confirmed. The verdict string lives in the .py's map, so editing the
  table by hand would be overwritten.
  - **Rule:** code-check.md "Documentation Staleness" ; code-check.md "One fact derived twice"

No other finding. Checked and sound: every number in the rendered article against the bundle
(answer bullets, the three tables, the worked survey's 1157 / 572 / 316 / 132 / 137, 29 of 30
intervals, the bar's worked bounds, 99.99%, 3.6 fish, 14.5 fish, 68%, 87%); the research section's
prose against its tables (0.130, 14.5, 0.917, 0.680, 12.6% low, 34.98, 0.586, one fish in 125,
the nearest margin 9.1 MC errors); NEWS, README, CLAUDE.md lines (log times: 00:23:15Z to
01:00:24Z, 37 minutes; FSA in Suggests; the alignment check names its log by date alone);
`recovery_run-merge.R` (verified by result: the other models' rows are byte-identical in value);
`recovery_tables.R` (re-run, no change); `vignette_bib.R` (the empty-author filter). Nothing
public names a client, project or private repo.
