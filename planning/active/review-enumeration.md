# Review of #14: the enumeration that ends the loop

Rounds 2, 3 and 4 each found a defect inside the previous round's fix, so no quiet round can
end the loop. This is the enumeration that does.

**The set.** Round 3 walked every quantified claim and requirement of the branch at `220dc5d`
(117 rows, `review-round3.md`); six did not hold and were fixed in `eca0dd1`. Round 4 walked
every sentence, comment, expectation and code line of `eca0dd1` (37 rows,
`review-round4.md`): 35 hold, two do not, two siblings in `research/recovery.md` carried
sentences already corrected elsewhere, and three rows hold only loosely. The rows below are
every sentence the fixes to those nine change: 11 rows, each with the evidence run on the tree
that holds the fix and the logged run's bundles.

| # | where | what it now says | holds | evidence |
|---|---|---|---|---|
| 1 | `vignettes/richness.Rmd`, "Why does sample coverage have no interval?" | from 60 units up the estimate lands within 0.2 percentage points of the surveys' own coverage on average | yes | largest gap plus two Monte Carlo errors: 0.088 points over the range run's eight cells (60 to 2,000 units), 0.129 over the logged run's six designs of that community at 60 units and more; the chunk's `stopifnot()` holds both under the printed bound, the six designs, the smallest size at 60, and the bound at 0.3 or less |
| 2 | the same chunk's comment | at 15 units the gap is smaller than its error, so that size is left out | yes | `few_units`: bias 0.000756, Monte Carlo error 0.001524; the guard holds error above gap |
| 3 | `vignettes/richness.Rmd`, "How close does it come?" | with very many units the estimate more often adds nothing, and iNEXT's interval can then start at the species observed | yes | of 3,000 random surveys, 75 had an estimate that adds none, and iNEXT's lower end was the species observed in all 75; "can", because 30 species each in 2 of 50 units gives an estimate of 30 and a lower end of 31.34 |
| 4 | the same paragraph | "commonest at the sizes in the middle" is gone | yes | nothing asserted; the next sentence gives the size from the bundle, held by the guard above it |
| 5 | `NEWS.md` | it runs low with 60 units or fewer of the same community, with 250 units of a community with a longer tail of rare species, or with repeat visits to a few sites | yes | logged run: `sixty` 24.5 of 30, `few_units` 15.7 of 30, `second_survey` 56.0 of 62, `repeat_few` 24.2 of 30. The longer tail carries its size because the range run has it at 100% to 102% of the truth from 600 units |
| 6 | `R/pk_fit_richness.R`, "The interval, and what has none" | where iNEXT's estimate adds species its interval takes the species not observed as log-normal and starts above the species observed | yes | `iNEXT:::ChaoRichness` branches 1 and 2; of 3,000 random surveys 2,925 had an estimate that adds species, and the lower end was above the species observed in all 2,925 |
| 7 | the same paragraph | the sentence "the lower end is iNEXT's only where its estimate adds no species" is gone | yes | it was false: row 3's example |
| 8 | `tests/testthat/test-pk_fit_richness.R`, header comment | reflowed under 120 characters, words unchanged | yes | `git diff` |
| 9 | `research/recovery.md`, "The estimator, and what it is held to" | where its estimate adds no species iNEXT uses another variance and a normal interval, which no paper read gives, as none gives the second form's variance | yes | the test file's header and `chao2_by_hand()`, `no_trace_by_hand()` |
| 10 | the same section, "By hand" | which numbers are from the papers and which from iNEXT's source, and the tolerances | yes | the test file: estimate, first form's standard error and upper end from the papers; second form's variance and the third's interval from the source; tolerances 1e-4, 1e-3 on two standard errors, 1e-12 on coverage, each relative |
| 11 | `research/recovery.md`, "What iNEXT's intervals did" | in the third branch the interval is a short normal one, cut off below at the species observed | yes | the source's `max(D, ...)`; row 3's example |

**Siblings, by grep over the tree outside `planning/` and `data-raw/logs/`:** `starts there`,
`starts at the species observed`, `start at the species observed`, `at every size`,
`less often the more`, `always above`, `no check sees`. Every hit is either the fit's own
interval, which starts at the species observed in every fit (`fit$estimates$lower` is
`ChaoRichness()`'s `Observed`), or iNEXT's with the one condition "wherever its estimate adds
species".

**Also checked after the fixes:** `devtools::document()` rewrites one help page; the fit's
tests (13, 170 expectations) and the bundle tests (24, 432) pass; the article renders from an
install of the tree with every guard holding; no line of the three files is over 120
characters; no code under `R/` changed but roxygen, so every model's digest stands and the
bundles hold.

**Not checked by anyone in round 4:** "in none of the papers read" and the equation numbers,
since no paper was read that round; they rest on Phase 1's reading (`findings.md`).
