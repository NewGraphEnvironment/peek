# #161: several taxa read as one species

## Outcome

`pk_records_pool(x, taxa, name)` takes a table of detection records and gives it back with several names read as one
species, for a survey that could not always tell them apart. The owner chose a function over an argument of
`pk_history_build()`, its name, and that the pool's rows take the place of the names' own. The rule is one equality:
the pool's history is its names' own histories put together, cell by cell, for every kind of visit. Held to it, the
rule in the issue turned out to drop something needed: where a camera saw one name and cannot say of the other, its
unknown row stays beside the timed detections, or the weeks that saw neither read as misses. Nothing in a model's
sources changed, so no bundle was rebuilt. The lessons are in `research/lessons.md` ("Readers"), and the rule in
`research/records.md` ("Several taxa as one species").

## Measurement

- **The unknown row.** Dropped, as the issue had it, 78 histories by days over 150 drawn tables differed from the names'
  own put together; kept, none did.
- **A name the survey never holds** turned a known "not caught" into "cannot say" in the first design; the plan's review
  found it, and such a name is now left out.
- **By brute force**, in review: 1,800 pools drawn from every mix of a unit's states, no departure from the rule.
- **Speed:** 100,000 rows of three names in 1.2 seconds of processor time.
- **Tests:** 16 of the function's own, all red without it; the whole suite 713 tests, 0 failed; 159 of 159 mutation
  rows on the files touched noticed. On the first run 3 of 35 went unnoticed: one planted no defect and was removed,
  and the tests were made to reach the other two.
- **Review:** four rounds, 7, 3, 2 and 3 findings, all fixed. Two were defects of the code or its tests that a user could
  meet (a column that is an array of one dimension stopped the pool; no test held the first table check); most of the rest
  were sentences that claimed more than the code does. It ended on a verdict for each of 531 sentences.

## Evidence

`data-raw/logs/recovery_run/20261229_i161_*`, `data-raw/logs/bayesian_alignment/20261229_i161_*`

Closed by: the pull request for branch 161-read-several-taxa-as-one-species-should
