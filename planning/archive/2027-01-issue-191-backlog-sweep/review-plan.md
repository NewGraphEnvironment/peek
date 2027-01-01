# Plan review: #191, backlog sweep 2027-01-01

Blockers raised: 0
Owner forks: 0

Two reviewers, on 2026-12-31 (2027-01-01 in UTC), read the plan side by side, each with a share: batches 35 to 38, and
batch 39 with the report. A third then read the reworded batches, and batches 40 and 41, which were added after the first
two had read. They gave their results as tables: Touches, each factual sentence, the gates, the waits, the
singles, the umbrellas and the placed count. They did not open the two books, and did not run the organisation-wide
search again. Each finding was checked against the file it names before it was folded. All 36 held.

| finding | verdict |
|---|---|
| 35, Gap: the suggested answer leaves `research/lessons_results.md` over its line | held; the gate asks about each file |
| 35, Acceptance: "room for the next lessons" has no number | held; 300 words under the line |
| 36, Assumption: `research/references.csv` is anchored by text, not renumbered | held; reworded |
| 36, Gap: nothing says what a failing third row does to a user | held; in the gate |
| 32 on 31, Ordering: a new row is split off, so the stated reason for the wait fails | held; such an issue is built with move 32, which is now the reason |
| 37, Gap: whether the new patterns are standard designs or a run of their own is not asked, and standard ones enter the run that chooses the package's interval | held; in the gate, a run of its own suggested, its files added |
| 37 and 38, Gap: the truth each design is held against is not asked | held; in both gates |
| 37 and 38, Gap: a design that breaks an assumption may sit inside the standard range, which two guards and two sentences refuse | held; in both batches, with occupancy's wording as the precedent |
| 37, Gap: `R/pk_fit_overlap.R` and the simulator are not in Touches | held; added with their help pages and the simulator's test |
| 37, Assumption: more than three places count the designs | held; listed |
| 38, Assumption: the article stops before it prints `NA` | held; reworded |
| 37 and 38, Acceptance: both articles' lists of what was not tried go false | held; a done-when in each |
| 32, Scope: #180's two parts share a file and no decision | held; its first part is the piece to split off |
| 39, Gap: an anchor is a whole line that is in its file once, and `margin = 2` is there twice | held; the walk holds a repeated line by its constant |
| 39, Gap: the overlap file has no words left once move 29 merges | held; 3,000 on that branch |
| Report, Gap: move 26's branch does not name #180 to #183 | held; its diff adds no such line. The tool read lines already on `main` |
| Report, Gap: five research files are over their line, not three | held |
| #185, Gap: the new title leaves the body saying seven | held; the body's counts are edited with it |
| #186, Gap: the added count contradicts the sentence before it | held; the sentence is replaced |
| Build, Gap: nothing says to set the Verified paragraph right where a move merges first | held; in Phase 1 |
| 39, Gap: one file missing from Touches, and three listed with no reason | held; added, with reasons |
| 32 and 33, Ordering: once the walk is in the check, a later design's constant needs a row | held; said in batch 39 |
| 39, Assumption: whether the line that opens a constant needs a row is undecided | held; in the gate |
| Singles, Assumption: why #5 and #107 stay is not said | held; said under "Decided at the gate" |
| Lanes, Scope: move 30 shares the two index files as well | held; added |
| 39, Acceptance: no finish line | held; a done-when |
| Third reader: 29, Gap: move 24's batch still lists the two readers split from it | held; that move is being built, so its batch is left to its plan and batch 40 says what holds |
| 40, Ordering: the strict CSV reader it would use is changed on move 22's branch | held; said, and the file added |
| 40 and 41, Gap: no fixture or helper in Touches, and two files listed that need no edit | held |
| 41, Gap: the gate has two bad answers and suggests none | held; a third, by the share not annotated, suggested |
| 38, Assumption: the design test does not say each hard design misses one condition | held; reworded |
| 39, Acceptance: the finish line asks for more pages than the prose | held; cut to match |
| Report, Assumption: three sentences on the claimed branches and the label | held; corrected |
| Lanes, Scope: moves 34 and 35 share the lessons file as well | held; added |
| Build, Ordering: move 24 brings in a sentence this pass makes untrue | held; in Phase 1 |
| 39, Gap: richness's count is left out | held; added |

One more, outside the classes: move 33's umbrella now names the two books.

After the folds the edit script was run over origin's file: it applies once and refuses a second run, the lanes print no
move as unknown, and the coverage check leaves only this pass's own issue unplaced.

## Files the plan names

planning/backlog.md
CLAUDE.md
data-raw/bayesian_alignment_check-model.R
data-raw/bayesian_alignment_check.R
data-raw/bayesian_alignment_mutate.py
data-raw/logs/bayesian_alignment
data-raw/logs/overlap_interval
data-raw/logs/overlap_smoothing
data-raw/logs/recovery_run
data-raw/logs/richness_range
data-raw/logs/richness_units
data-raw/recovery_mutate.R
data-raw/recovery_tables.R
data-raw/runs_list.tsv
inst/vignette-data/interval_overlap.rds
inst/vignette-data/range_richness.rds
inst/vignette-data/recovery_overlap.rds
inst/vignette-data/recovery_richness.rds
inst/vignette-data/smoothing_overlap.rds
inst/vignette-data/units_richness.rds
man/pk_diag_sample.Rd
man/pk_fit_overlap.Rd
man/pk_fit_richness.Rd
man/pk_sim_overlap.Rd
man/pk_sim_richness.Rd
NEWS.md
R/pk_diag_sample.R
R/pk_fit_overlap.R
R/pk_fit_richness.R
R/pk_sim_overlap.R
R/pk_sim_richness.R
R/recovery-overlap.R
R/recovery-richness.R
research/bayesian_alignment_multiscale.md
research/bayesian_alignment_overlap.md
research/bayesian_alignment_removal.md
research/bayesian_alignment.md
research/lessons_results.md
research/lessons.md
research/public.md
research/README.md
research/recovery_designs.csv
research/recovery_flags.csv
research/recovery_interval.csv
research/recovery_range_theirs.csv
research/recovery_range.csv
research/recovery_smoothing.csv
research/recovery.csv
research/recovery.md
research/references.csv
research/references.md
tests/testthat/test-pk_sim_overlap.R
tests/testthat/test-pk_sim_richness.R
tests/testthat/test-recovery-bundle.R
tests/testthat/test-recovery-overlap-designs.R
tests/testthat/test-recovery-overlap-hard.R
tests/testthat/test-recovery-overlap.R
tests/testthat/test-recovery-richness-designs.R
tests/testthat/test-recovery-richness.R
vignettes/overlap.Rmd
vignettes/richness.Rmd
R/records-wi.R
tests/testthat/helper-records.R
