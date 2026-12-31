## Checklist read
No checklist file was named for this round. Read: the diff under review; the old `research/lessons.md` at 7da2e43 (the #11 and #14 bullets on a quoted number's producer); the bullet in `research/lessons_results.md`; `man/pk_fit_richness.Rd`; `tests/testthat/test-recovery-bundle.R` (the two range-bundle tests); the head of `data-raw/richness_range.R`; the camera-spread values in `inst/vignette-data/range_richness.rds`. The tests were not run.

## Findings

## Clean
No issues found.

## Set
The set is the one changed bullet: 2 sentences (plus its issue and date parenthesis).

| # | sentence | verdict |
|---|---|---|
| 1 | "A number a help page or article quotes has one producer, a `data-raw/` script and its bundle, a prototype's numbers included, never a simulation in the article beside a log of the same survey." | ok. It merges the old #11 bullet (one producer, script and bundle, no simulation beside a log) with the old #14 bullet (help page or article, prototypes included). |
| 2 | "Hold a help page's numbers with a test of their bundle, as `test-recovery-bundle.R` holds richness's." | ok. The range-bundle test asserts the three measured figures on the richness help page (61 to 91%, 86 to 97%, about three in four), and the committed bundle's values agree with them. The test reads the bundle, not the help page, which is what the sentence says. |

The parenthesis (#11, 2026-11-21; #14, 2026-11-23) matches the two source bullets.
