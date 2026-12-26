# Code-check round 1, branch 131-backlog-move-14-the-species-by-units-mat at 11e17be

## Checklist read

- `code-check-python.md`: in full. No Python in the diff.
- `code-check.md`: the prose of all 14 H3 under "Mechanisms", table rows skipped; also "Do not edit files a long test run is reading", "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". The other 22 H3 not read.
- `code-check-r.md`: 24 of 138 headings read, 114 not: Moving prose into a code chunk; A `data-raw/` script must load the source tree; Regenerated binaries churn git; Tests that silently do not run; A `skip_if_not()` skips only its own block; `expect_gt()` and friends take no `info`; A duplicate knitr chunk label; Inserting a helper between a roxygen block and its function; `paste()` with a zero-length argument; Under `R CMD check`, tests run from a temp dir; `sort()` and `order()` collate by `LC_COLLATE`; A scalar helper called from `glue()` or `mutate()`; `vapply(..., USE.NAMES = FALSE)`; `kable()` with no `format`; `match()` treats NA as a matchable VALUE; `expect_false(identical(x, y))`; `tolerance` in testthat is RELATIVE; Rscript reads a script as it runs; A `pkg::` call in a test; `system2(stdout = TRUE)` warns; `c(name = x)` keeps `x`'s own name; `ifelse()` with an all-NA test; Numeric routines that err at their edge, and `round()`; knitr and pandoc rewrite a caption.
- `code-check-shell.md`: 3 of 77 headings read, 74 not: `git diff a..b` compares TIPS; Git plumbing calls whose default answers a different question; macOS `/usr/bin/awk` aborts. The diff's only shell is two `git` calls from R.
- `code-check-spatial.md`: 0 of 103 headings read. Nothing spatial in the diff.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** R/pk_sim_richness.R:52 (and man/pk_sim_richness.Rd) — The published help says `pk_history_matrix()` gives "the same matrix from a survey's records". That holds only with one visit a site. This page defines a unit as "one visit to one site" and returns a column per visit (`pk_sim_richness(3, 2, n_visit = 3, p = 0.5)` is 3 x 6), while `pk_history_matrix()` returns a column per site (it would be 3 x 2). With 15 sites and 10 visits the two forms average 24.1 and 29.1 species, which is the difference this branch exists to state. Suggested: "for the matrix from a survey's records, with a column for each site".
  - **Rule:** none
- **[severity: fragile]** R/pk_history_build.R:122 (and man/pk_history_build.Rd) — The published help points to `pk_history_matrix()` "for every taxon at once". It does not return every taxon: `taxa` is required and has no default, by the plan's decision, because a table's labels include some that are not species. Nor is the result this page's history for several taxa: the visits are read together, so there is no visit dimension. Suggested: "for several taxa at once, with a site's visits read together".
  - **Rule:** none

No bug, security problem or data loss found. Both findings are one-line wording changes in roxygen; neither moves a digest, since comments are left out of it.

## What the units bundle's digest covers

The digest is `recovery_code_digest("richness", script = data-raw/richness_units.R)`: the ten `R/` files of `recovery_sources$richness`, deparsed, and the script in the place of `data-raw/recovery_run.R`.

| input the script reads | in the digest | what else holds it |
|---|---|---|
| the script itself | yes | |
| simulator, fit, checks, designs, spreads, `recovery_machine()` | yes | functions reached from the script's entry points were traced by name: every one is in a listed file (S3 dispatch is not traced, but the `diag` files are listed) |
| seed, surveys a design, designs' facts | yes (script and `R/recovery-richness.R`) | the second test compares the facts with the designs |
| R's version | no | recorded; the digest test skips under another R |
| iNEXT's version | no | recorded; the article stops unless its three bundles name one version; no test compares it with the installed one |
| `DESCRIPTION`, `NAMESPACE` | no | the script refuses to run with changes to them uncommitted; a later change is not seen |
| BLAS, OS, CPU | no | recorded as `built$machine` |
| `inst/vignette-data/recovery_richness.rds` | no | printed only, never written to the bundle; the test holds the two within 4 errors |
| the session's random number kind | no | the script sets the seed only |

None of the uncovered inputs makes a published statement false today, so none is a finding. The range bundle has the same gaps.

## What was checked and held

- The measurement was run again at HEAD in a copy: `cells` are `identical()` to the committed bundle, the digest and machine are the same, and every printed number equals the log's.
- Every number in `research/recovery.md`'s new table and paragraph, NEWS, the log's README and the article's changed passages was held to the bundle: means, errors, root mean square errors, intervals, widths, shares flagged, 61% and 50% closer, 4.5% above the truth and 1.07 Monte Carlo errors inside the bar.
- The article renders against a private install of the branch, and its two build dates, new table and changed sentences read as the bundle has them.
- `pk_history_matrix()` on inputs the tests lack: names holding `%` and braces, the text "NA", a trailing space, a zero-width character, a named or matrix `taxa`, a tibble, a logical `detected`, one site, names of mixed encodings (unmarked, Latin-1, UTF-8, bytes) in a UTF-8 and a C locale, one unit left after `drop_unknown`, a taxon left with no detection after it, and 179,377 rows by 60 taxa (1 second). All gave the right matrix or a clear refusal.
- The help's claims: the example has seven sites and five species, `by = "visit"` after `cuts` is refused, and a row of zeros changes neither the estimates nor the checks.
- Of the 910 mutation rows, 34 were planted in the copy. The 27 `matrix-*` rows, `history-own-row-ignored`, `history-unknown-over-detected` and `rich-units-facts` each turned their test red, and every planted file parsed. The four `records-steps-*` rows were not shown red by the test: my harness could not select that block. Its condition was evaluated by hand for the units, days and matrix files, and is false with each one missing.
- `test-pk_history_matrix.R`, `test-pk_history_build.R`, `test-references.R`, `test-names.R` and the two units blocks of `test-recovery-bundle.R` pass with nothing skipped. `pkgdown::check_pkgdown()`, `roxygenise()` (no file changed), `runs_collect-check.sh` (9 of 9), `runs_compare.R` on the new key and `bayesian_alignment_check.R` pass.
- `research/records.md` is 15 words shorter than on `origin/main`, though 5 lines longer.
- Added lines were searched for home paths, addresses, ports, credentials and email addresses: nothing found.

Not run: the full suite and the recovery test files, as the brief asks, and `lintr`.
