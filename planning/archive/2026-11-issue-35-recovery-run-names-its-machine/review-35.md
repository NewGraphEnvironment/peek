# Plan review for #35

A `Plan` subagent, spawned 2026-11-18 15:33 UTC, reported at about 15:43 UTC; it read the
plan, the issue and the code and ran nothing. No blocker; 17 findings. Each is below with what
was checked and what was done. Line numbers are the reviewer's, at `8043055`.

| # | kind | finding | checked | verdict |
|---|---|---|---|---|
| 1 | Ordering | Phase 7 edits comments in `R/recovery.R` and the penalised script after both long runs and after the review; a comment that repeats a mutation row's source stops the next table (`recovery_mutate.R:1473`). `test-recovery-bundle.R:86-89` says the same thing and was in no phase | The digest ignores comments (`R/recovery.R:231`), so no run is owed; the rest is as said | **Taken**: the comment pass moves into Phase 3, with the test file's comment |
| 2 | Ordering | Phase 3's committed log needs the M4 to hold the branch (`recovery_machine()` is only here), and is made before the review can change the script | True | **Taken**: Phase 3 pushes and makes the M4's worktree; its logs are made again at the reviewed tip if the review touches the script or `R/recovery.R` |
| 3 | Ordering | The two new mutation rows first run inside the 89-minute table; chosen rows cannot run before Phase 5 (`recovery_mutate.R:1484`) | Read `main()`: ids on the command line run only those rows, on the files they name | **Taken**: Phase 6 opens with the new rows by id |
| 4 | Ordering | The `built` marker is needed in Phase 2, not Phase 7 | Already so in `5b6524f` | **Taken**: wording |
| 5 | Acceptance | A clean `git status` cannot tell copied-and-identical from never-copied | True | **Taken**: checksums at both ends, the log's `wrote` lines, `built$commit` against the pushed tip, `digest` against the log's line |
| 6 | Acceptance | `identical()` on the unrounded elements needs the M4 bit-for-bit what it was on 2026-11-17, and the plan had no branch for a failure | Today's probe on the M4 gave `main`'s three `split` counts, which is evidence for one design | **Taken**: constants and computed elements compared apart; if a computed element or a CSV moves, the M4's numbers are committed with the record and the penalised run is owed |
| 7 | Acceptance | The penalised script is edited and never executed | A short run prints the header and writes nothing (`:233-238`) | **Taken**: Phase 2 |
| 8 | Acceptance | NOTICED proves nothing for a row naming `recovery-bundle`: any edit to a source reddens the digest test | True (`test-recovery-bundle.R:16-18`) | **Taken**: acceptance is the row's `red:` lines naming the intended tests |
| 9a | Acceptance | `recovery_machine()` passing its paths through `home_tilde()` has no expectation that can go red on either Mac | True: neither has a library under home | **Taken**: a `home` argument, tested with the BLAS's own directory |
| 9b | Acceptance | The host-name expectation has no row | True | **Taken**: a row |
| 9c | Acceptance | "NA, never empty" can only fail where a library has no name | True | **Declined**: an expectation inside a test other rows redden, on a branch no machine of ours reaches; said here |
| 10 | Assumption | The M4's worktree is dirty when Phase 6 moves it | True: the run rewrites the bundle there | **Taken**: a fresh worktree a run |
| 11 | Assumption | The ssh environment is not the one that made `main`'s bundle | Today's non-login ssh run on the M4 reproduced `main`'s `split` counts | **Taken**: a login shell on the M4, and the locale and thread variables in `progress.md` |
| 12 | Assumption | Refusing two outputs "made at different commits" blocks comparing a later machine with today's output | True | **Taken**: the refusal is on the code digest, design, seed and surveys; the script refuses a dirty tree as the run scripts do |
| 13 | Gap | The per-fit outputs are the compare mode's only input, and an OS update makes today's unrepeatable | True | **Taken**, in part: `split`'s two outputs are committed; a design whose two outputs are byte-identical is recorded by its checksum in the comparison log |
| 14 | Gap | Phase 7 did not update "Each guard shown red" (`recovery.md:379`), nor name the log of a row added after the table | The section exists and narrates each table run | **Taken** |
| 15 | Gap | Removing the "first machine" sentences leaves the penalised tables with no statement of machine; "the tables here" over-claims; the header says every table is from the CSVs | True | **Taken**: the `built` table goes under "## Occupancy", worded as the logged run's; one sentence keeps the penalised tables' machine, from its log |
| 16 | Gap | Nothing speaks up when a rebuild happens on another machine | The penalised guard's stop says nothing of machines (`:274-279`) | **Taken**: `recovery_run.R` prints a line when the bundle it replaces names another machine, and the penalised stop prints both machines. Decided before Phase 5, since `recovery_run.R` is a source |
| 17a | Scope | `home_tilde()` hides a login name, not a host | It is a bundle that ships | **Kept** |
| 17b | Scope | Phase 3 measures no design whose fits sit at psi = 1, so it cannot be read against the eigenvalue comment | True | **Taken**: `low_p` is a third design in Phase 3 |

Checked by the reviewer with nothing found: what is in `recovery_sources`; what the bundle
tests compare; the penalised guards while the CSVs stay identical; the tables script's marker
handling; run-before-table order; that a copied-back bundle's commit and digest are consistent
with this checkout; that the tests pass on Linux, macOS and Windows under `R CMD check`; the
exact-match form of the host-name test; that nothing public gains a page.
