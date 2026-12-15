# Findings — Units larger than a deployment, and short first and last visits, in detection histories (#79)

## Issue context

**If we do it:** a camera survey's history can take a unit larger than a deployment, such as a camera position in one season or a place in one year, and can leave out a first or last period a camera covered for only a day or two. **If we never do:** each caller cuts deployments into units by hand before `pk_history_build()`. A two-day first week also stays a visit like any other.

## Problem

`pk_records_wi()` (#25) reads each Wildlife Insights deployment as one visit at its place, unchanged. Two questions from #25's gate are about histories, not the reader, and were moved here (owner, 2026-11-25):

1. **Units larger than a deployment.** One survey the first user reports on cuts each deployment into summer (1 April to 30 September) and winter pieces. Its unit is a camera position in one season, and it pairs a bush camera with a road camera at one position. Another survey's unit is a place in one sampling year, from the bundle's `event_name`. Today `pk_history_build()` has one row per site and nothing to name a row by a site and a period. `attr(x, "deployments")` from `pk_records_wi()` now carries `event_name` for this.
2. **A short first or last visit.** `pk_history_build(visit = 7)` makes a visit of any period a unit was out for part of, so a camera set two days before a week ends gives a visit of two days. Should a minimum share of the period be an argument?

## Proposed Solution

At this issue's gate, decide each question:

- For units, either `pk_history_build()` gains a way to name rows (a column of the records, or a rule for periods within a site), or a function in the `history` family cuts records into units first.
- For short visits, decide whether a minimum share is an argument, and its default. `pk_effort_tally(by = "day")` already measures the share.

Measure both on the two surveys before choosing.

## Decisions

Settled, and not re-asked here:

1. **The estimator inputs are functions of their own** in the `history` family (owner, 2026-12-01, at the gate of move 6, #71): #55's times of day are `pk_history_times()` and #59's matrix will be `pk_history_matrix()`. Whether `pk_history_build()` gains a way to name rows, or a function of the family cuts records into units first, stays this issue's own gate question.
2. **Before #59** (owner, 2026-12-01): #59's unit turns on this issue's answer, so this pull request comes first. Split from move 6's pull request, which built #55.

Relates to #25, #2

## Measured while planning, 2026-12-15

By a throwaway prototype in R 4.5.2 on peek 0.3.0's source, over both bundles read with
`pk_records_wi()`, the fixes applied. Phase 4's script is the kept producer; these are what it is
expected to find. Weeks are `visit = 7`; days out are the union of a site's units in the week.

Place-year survey (a unit is `site / event_name`), 582 units, fits with no covariates:

| species | share kept | visits | units with a visit | units losing every detection | occupancy | weekly detection |
|---|---|---|---|---|---|---|
| collared peccary | any | 2,951 | 582 | 0 | 0.521 | 0.488 |
| | half | 2,419 | 562 | 7 | 0.517 | 0.550 |
| | full | 1,808 | 550 | 25 | 0.505 | 0.589 |
| Central American agouti | any | 2,951 | 582 | 0 | 0.304 | 0.377 |
| | half | 2,419 | 562 | 4 | 0.302 | 0.436 |
| | full | 1,808 | 550 | 23 | 0.282 | 0.471 |

Season survey (a unit is a place from each 1 April or 1 October), 1,255 units:

| species | share kept | visits | units with a visit | units losing every detection | occupancy | weekly detection |
|---|---|---|---|---|---|---|
| mule deer | any | 17,253 | 1,255 | 0 | 0.780 | 0.359 |
| | half | 16,057 | 1,243 | 14 | 0.798 | 0.371 |
| | full | 14,912 | 1,229 | 39 | 0.796 | 0.378 |
| black bear | any | 17,253 | 1,255 | 0 | 0.351 | 0.160 |
| | half | 16,057 | 1,243 | 6 | 0.362 | 0.168 |
| | full | 14,912 | 1,229 | 18 | 0.357 | 0.177 |

- With log days out on detection and every visit kept, occupancy is 0.797 for mule deer and 0.366
  for black bear.
- "Full" was taken as 99.99% of the week, since an end read as 23:59:59 leaves a second out. Hence
  the rule that an `end` is counted to the end of its second.
- Two deployments of the place-year survey start and end at one instant. Each is a visit today, with
  no time out; the prototype dropped them at first, and its count then disagreed with the history's.
- The same 594,222 detections are in the season survey before and after the cut.

## Weeks counted from each unit's own start (2026-12-15)

The first user's own plan for its place-year report counts weeks from each unit's start, with log
days out on detection, where `pk_history_build()` counts every site's from the survey's first day.
With one calendar a unit can have a short week at both ends; from its own start, only at the last.
The gate's plan leaves this out (mechanism, reported). The Plan review should weigh it: if it is
wanted, it is another issue beside the days-out matrix, not a change to the default.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The log-days covariate was refused on the place-year survey: log of 0 days is not finite | The two zero-length deployments; not refitted. The days-out matrix's issue has to say what such a visit is |
| `pk_history_units()` example: a cut piece with `end` before `start` | Rows spread over every piece took their first piece from a vector recycled, not repeated; the hand tests had one deployment's rows spread each, so recycling read right. A test with deployments that begin in different periods reaches it |

## Mutation rows, 2026-12-15

81 rows run by id at 5b7c074 (log `data-raw/logs/recovery_run/20261215_i79_recovery_mutate_rows.txt`):
every row whose file is `R/pk_history_build.R`, `R/records-columns.R` or `R/pk_history_units.R`,
34 new or repaired (one from code-check round 1) and 47 older, all noticed. A first run at 62e5cef
of the 80 then written had noticed all 80; the log was rerun once round 1 added its row. Before the rows were written, a check of every row's
source over the tree found the two the plan review predicted moved (`history-own-row-ignored`,
`records-steps-missing`) and no other. Two checks of `cuts` were removed while writing the rows,
since R refuses what they caught: `$` does not match before a trailing newline, and `as.Date()`
gives `NA` for 31 April.

Filed from this branch: #122 (days out per visit, for a detection covariate) and #123 (periods
from each unit's own start), both on the umbrella's track. #59's body already holds what a unit
is (its decision 7, from this issue's gate).
