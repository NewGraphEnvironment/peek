# Code review round 6 for #14: fe53349..HEAD (a9f6fa5)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under "## Mechanisms" (table rows skipped); of
  "Rules that stand alone", Security and Spreadsheets, 0 headings read beyond the index (none
  names a tool or shape this diff uses).
- code-check-r.md: read "testthat counts an uncaught error under `error`, not `failed`",
  "A `skip_if_not()` skips only its own `test_that()` block", "Tests that silently do not
  run", "Rscript reads a script as it runs, so never edit a script while a run of it is in
  flight"; 126 headings not read.
- code-check-shell.md: 0 read, 73 not (the diff has no shell).
- code-check-spatial.md: 0 read, 96 not (nothing spatial).

## Findings

- **[severity: bug]** research/recovery.md:1897 — "Richness added 70 rows" is now false of
  the tree. Measured by parsing `mutations` at each commit: `origin/main` has 466 rows,
  `115ab9c` 536 (70 new ids), HEAD 537 (71 new ids: `rich-range-theirs-resamples` is this
  diff's). The paragraph this diff adds says "a new row does", so the section now states 70
  in its opening sentence and adds a 71st four paragraphs later. The dated sentence "all 536
  defects were noticed" at `115ab9c` stays true; the undated "Richness added 70 rows" does
  not. Fix: 71, or say "70 rows, and one more after the whole table ran".
  - **Rule:** code-check.md "Written data outlives the fix" (when a derived value changes,
    enumerate every artifact quoting it)

- **[severity: fragile]** data-raw/recovery_mutate.R:3729 — `rich-design-coverage-truth` now
  runs `recovery-bundle`, whose digest tests ("the richness bundle was built from the code as
  it is now", "the range bundle was built from the richness estimate and its script as they
  are now") go red on any edit to `R/recovery-richness.R`. The by-id log at `51552a4` shows
  exactly that: 4 red, two of them digest-only. So this row's NOTICED no longer depends on
  its `what`: if both tests that catch the coverage truth (the designs test "a design
  simulates the survey its facts describe..." and the bundle's fingerprint test) were later
  weakened, the row would still report NOTICED. The repo's own precedent for a row that names
  the bundle tests (`machine-no-cpu`, data-raw/recovery_mutate.R:1966, and
  research/recovery.md:512-514 for #35) says beside the row, and in the research paragraph,
  that it "is read by its `red:` lines, which must name the two tests it is for". This row
  carries no such comment and the new paragraph does not say it. Reading the test block, the
  fingerprint test is red for the stated reason: nothing else it asserts (descriptions, bar,
  rule, facts, gof) depends on the edited line, and `recovery_fingerprint()`'s summary holds
  the coverage target's truth. So the claim "both turn their test red" holds today; what is
  missing is the note that makes the next run read this row by its `red:` lines.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires" (a mutation table can
    count a row noticed while it tests nothing; count it noticed only by the tests it names)

## Verified, no finding

- Log `data-raw/logs/recovery_run/20261123_i14_recovery_mutate_richness.txt`: commit
  `115ab9c`, 536 mutations, 536 NOTICED and 0 UNNOTICED lines, "536 of 536", "420 of 436
  tests ... 16 under none". Started 17:19:57Z, finished 21:30:28Z: 4 h 10 min 31 s, so
  "4 hours 10 minutes" holds. The machine is not in the log; progress.md records the M4 Max.
- The 16: fit prints (2, test-fit-object.R), naming scheme (2, test-names.R), the tagline (1),
  same-seed (8: pk_diag_gof, pk_fit_overlap, pk_sim_multiscale, pk_sim_occupancy,
  pk_sim_overlap, pk_sim_removal, pk_sim_richness, recovery), goccu at 23 samples (1, the
  expected skip) = 14; the other two are the richness bundle's fingerprint test and "the
  smaller run draws the resamples iNEXT draws by default". "richness's simulator's among
  them" is test-pk_sim_richness.R. "the kinds above" match the kinds given at
  research/recovery.md:475, 551, 1258, 1530.
- "No richness row ran the bundle's tests": at `115ab9c` none of the 66 `rich-*` rows nor the
  four other richness rows (`backend-version-unasked`, `point-held-to-coverage`,
  `point-any-bias`, `scale-unknown`) names `recovery-bundle`.
- `resamples = 50L,` occurs once in R/recovery-richness.R (line 75, followed by ` seed`);
  the mutated `facts$theirs$resamples` (200) differs from `formals(iNEXT::iNEXT)$nboot` (50,
  iNEXT 3.0.2 here), so the nboot test goes red for the row's stated reason; it also reddens
  the literal pin at test-recovery-richness-designs.R:42, which is the same fact.
- "Run by id at `51552a4`, both turn their test red": the by-id log names commit `51552a4`,
  2 of 2 noticed, and the two target tests among the `red:` lines.
- Every one of HEAD's 537 rows still finds its source exactly once and parses with the
  mutation applied (checked by evaluating only the `mutations` list, nothing run). The R/
  and tests/ changes between `115ab9c` and HEAD are comment and roxygen only
  (R/pk_fit_richness.R, tests/testthat/test-pk_fit_richness.R), so no row's source moved.
- NEWS.md, CLAUDE.md, vignettes/richness.Rmd: no row count or mutation-table claim the new
  row makes false (searched with line breaks folded).
