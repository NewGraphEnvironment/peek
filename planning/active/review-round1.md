## Checklist read

- code-check-python.md: in full.
- code-check-r.md: index in full. Sections read: "Moving prose into a code chunk hides it from tools that scan the document"; "A `data-raw/` script must load the source tree, not the installed package"; "A duplicate knitr chunk label fails the build, and reading the diff will not find it"; "Regenerated binaries churn git even when nothing changed" (in part); "Tests that silently do not run"; "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks"; "Numeric routines that err at their edge, and `round()`"; "knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt` copies it" (in part). 8 of about 145 headings read, the rest not.
- code-check-shell.md: headings only, no section read (the diff has no shell).
- code-check-spatial.md: headings only, no section read (the diff has no spatial code).
- code-check.md: the prose of all 14 H3 under `## Mechanisms`, table rows and evidence blocks skipped; also "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". The other headings not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** R/pk_fit_overlap.R:76-77 (copy: man/pk_fit_overlap.Rd, "Diagnostics") — "At 100, some pairs with a true overlap from about 65% up also ran low" gives 65% as where running low begins, and the run it is taken from does not show that. 65% is only where the miss passes the 2-percentage-point bar: the guard's `low_100` keeps rows with `bias < -b$bar[["bias"]]`, and the help never mentions that bar. In research/recovery_smoothing.csv at 100 detections and smoothing 1.5, pairs below 65% also average low, by many Monte Carlo errors:
  - late / dusk_uneven: truth 56.7%, mean 55.0% (-1.69 points, standard error 0.16)
  - evening / dusk_even: truth 59.4%, mean 58.3% (-1.10, 0.16)
  - morning / dusk_uneven: truth 41.5%, mean 40.2% (-1.33, 0.15)

  The pair that sets the 65% is late / dusk_even: truth 65.4%, bias -2.16, one standard error past the bar. A user with 100 detections and an estimate near 55% would read the sentence as saying the lean does not reach them. The guard (vignettes/overlap.Rmd:689-699) passes because it applies the bar the sentence leaves out. Saying the size fixes it, for example "also ran more than 2 percentage points low"; the guard then holds the sentence as written.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/bayesian_alignment_richness.md:3 — the "Verified" line says which rows were read on 2027-01-02 (`visits_independent`, `interval_from_observed`, `interval_none_added`, `sample_checks`) and dates every other row 2027-01-01. The diff also rewrites `unflagged_worse` (line 228), which now says "The fit's help says it of the design with many rare species at 60 units (#188)". That help text did not exist on 2027-01-01, so the header's date is wrong for that row. The row itself is true. Low impact: add the row's name to the list.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked and found to hold

- iNEXT 3.0.2, called directly:
  - The lower end rounds onto the species observed when up to about 0.023 of a species is added at level 0.95 (0.0227 to 0.0235 over 5, 40 and 1,000 units and 1, 5 or 10 species found once). It is 0.008 at 0.8, 0.05 at 0.99 and 0.1 at 0.999, so "about 0.02 at the default level" is right and the qualifier is needed.
  - The 35-species case gives 35.639 to 43.547; 28 species with 28.02 estimated gives a lower end of 28.
  - The no-species-added branch is short with many units a species and long with many species in two, and its variance can be NaN.
  - `Chat.Sam` uses another form where none is found in exactly two units.
  - The variance carries the units' factor once on its first term and squared on the other two.
- Every quoted average matches research/recovery.csv and recovery_flags.csv: 79.4, 75.1 and 77.0%, no fit flagged; 15.1 and 14.3 of 30.
- Run on a copy of HEAD: test-pk_fit_richness.R, test-references.R and test-recovery-bundle.R, no failure, error or skip (the bundle digests still match, so nothing a fit computes changed); both articles render with their guards against an install of the branch; `roxygenise()` reproduces the three .Rd files byte for byte.
- `bayesian_alignment_check.R overlap richness` passes on the copy, so the re-read line numbers and anchors hold. All 150 anchors of references.csv are on exactly one line.
- The 138 edit strings of recovery_mutate.R aimed at overlap, richness and pk_diag_sample files are each still found exactly once.
- Copies of the changed facts in CLAUDE.md, NEWS.md, R/, man/, vignettes/, research/, tests/ and data-raw/ agree, apart from the two findings above.
- Private text: the diff was read for host names, home paths, private repository links and client or course names. None found.
- Not checked: the full test suite, `R CMD check`, and the papers' PDFs behind the "no paper read gives" sentences.
