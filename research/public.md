# Going public: the bar a release clears first, and the flip

**Verified:** 2026-11-23, at `eac8ed0` on `main` · **Issues:** #8 (the bar and the flip), #9
(the umbrella), #60 (the literature check) · **Produced by:** the artifact each row names, and
the commands in "How the review was made" · **Status:** the bar is not met: five of its ten
rows are not met, each waiting on work still open; nothing has been flipped.

peek stays private until it releases something well tested that sets a high bar for showing its
outputs are valid (owner, 2026-11-14). This file says what clears that bar, row by row, what was
found when every surface that turns public at the flip was read, and the steps of the flip.

## The bar

A row is met when the artifact it names shows it. "Waits on" is what has to land first.

| row | what clears it | state on 2026-11-23 | artifact | waits on |
|---|---|---|---|---|
| Occupancy recovers known values | every standard design inside the bar set at #3's gate: mean estimate within 0.02 of the truth for a probability (5% of the truth for a count), 95% interval covering it in at least 90% of fits; each hard design asserts what it is measured to do | met: 6 standard designs, 17 quantities, all inside; 6 hard designs | `research/recovery.md`, "Occupancy"; `inst/vignette-data/recovery_occupancy.rds`, built at `413bfde` on 2026-11-22, 2,000 surveys a design | |
| Multi-scale occupancy recovers known values | the same bar | met: 5 standard designs, 17 quantities, all inside; 3 hard designs | `research/recovery.md`, "Multi-scale occupancy"; `inst/vignette-data/recovery_multiscale.rds`, the same build | |
| Removal recovers known values | the same bar | met: 3 standard designs, 6 quantities, all inside; 2 hard designs | `research/recovery.md`, "Removal"; `inst/vignette-data/recovery_removal.rds`, the same build | |
| Activity overlap recovers known values | the same bar | met: 4 standard designs, 4 quantities, all inside; 5 hard designs | `research/recovery.md`, "Activity overlap"; `inst/vignette-data/recovery_overlap.rds`, the same build | |
| Richness and coverage recover known values | the same bar | not met: the model is not built | its section of `research/recovery.md` and its bundle, when they exist | #14 |
| Every method's references and each article read against the literature | each citation checked against the page that says it, and each row #18 left `outside the books`, closure, unseen species and the penalty given a verdict with a source | not met: not started | #60 | #60; #14 for its article |
| Each reader checked against the real tables | the reader's output compared with the tables the owner uses now, and every difference explained | not met: no reader is built | the comparison step of each reader's issue: #25 step 5, #26 step 4, #27 step 3, #28 step 3 | #25, #26, #27, #28 |
| Every guard shown red | one full run of `data-raw/recovery_mutate.R`, at a named commit, after #14 merges: every defect noticed, and each test on its "no row turned red" list given a reason in `research/recovery.md` | not met, though it holds through activity overlap: at `910b471` on 2026-11-22 all 466 defects were noticed and 374 of 387 tests turned red, and the 13 that did not each have a reason in `research/recovery.md`, "Activity overlap", "Each guard shown red" (`data-raw/logs/recovery_run/20261122_i13_recovery_mutate_overlap.txt`). The per-model logged runs under `data-raw/logs/recovery_run/` are not this row | the log of that run, named here when it is made | #14, and any reader that adds rows |
| A release tagged, with NEWS describing it | a version tag on `main` and a NEWS section under that version, made by the merge's release bookkeeping; the version number is the owner's | not met: `DESCRIPTION` is `0.0.0.9000`, no tag exists, and `NEWS.md` holds only the development section | `DESCRIPTION`, `NEWS.md`, `git tag` | every row above |
| Every dependency public | each package in `Imports` and `Suggests` is on CRAN or in a public repository | met: `chk`, `activity`, `bookdown`, `FSA`, `ggplot2`, `knitr`, `overlap`, `rmarkdown`, `testthat` and `unmarked` are on CRAN; `stats` and `utils` ship with R; there is no `Remotes:` field. Checked against CRAN's package index on 2026-11-23 | `DESCRIPTION`; the check is `available.packages()` on `https://cloud.r-project.org` | re-checked whenever `DESCRIPTION` gains a package |

The dependency row reads `DESCRIPTION`, not `research/dependencies.csv`: the survey measured
candidates, and has no row for `bookdown`, `ggplot2`, `knitr`, `rmarkdown` or `testthat`. A
package that is public but not on CRAN keeps peek off CRAN while it is imported, and does not
keep peek private.
