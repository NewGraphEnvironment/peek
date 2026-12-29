# Plan review for #162, 2026-12-27

Blockers raised: 4
Owner forks: 2

One review by a planning agent, before the baseline. Each finding was probed on the made-up and
example bundles or read in the code before it was folded in. The two owner forks are parts of findings
1 and 23, written into open decision 2, which the plan already asked; the review added no new question.

| # | kind | finding | verdict |
|---:|---|---|---|
| 1 | Blocker | A name at two times is in every run that covers it, so "one fix for each stretch" is no remedy | folded: decision 3, open decision 2 |
| 2 | Blocker | Every time in the made-up bundle ends `:00`, so the check could not see the planted run | confirmed by probe; folded: Phase 1 helper |
| 3 | Blocker | The example's names follow the order it was simulated in; the longest stretch forward in time is 11 rows | confirmed by probe; folded: Phase 3 |
| 4 | Blocker | d1's last row is its earliest picture, so names in row order go back | confirmed by probe; folded: Phase 1 helper |
| 5 | Gap | The checks read times a `timestamp` fix has moved, which would hide the pair | confirmed in the code; folded: decision 10, Phase 2 |
| 6 | Gap | Names equal in number and different in zeros were undefined | folded: decision 2, Phase 1 |
| 7 | Gap | Videos, other endings and renamed copies are other series, unsaid | folded: decision 5 |
| 8 | Gap | A clock reset inside a run is refused; the remedy and its cost under one run a deployment were unsaid | folded: decision 3, open decision 2 |
| 9 | Gap | Distinct file names undercount across deployments | folded: decision 9, Phase 1 |
| 10 | Gap | Orphan pictures in the check, and `drop` as the other remedy | folded: decision 10, Phase 2 |
| 11 | Gap | A name of spaces or the text "NA" | folded: decision 5 |
| 12 | Gap | A run and a `drop` on one deployment must be tested before the drops | confirmed in the code; folded: decision 6 |
| 13 | Gap | `drop` also takes the deployment's days | folded: decision 6 |
| 14 | Ordering | The change breaks the mutation row `wi-shift-twice` | confirmed in the script; folded: Phase 1 |
| 15 | Ordering | A second line like the source of `wi-shift-dropped` would stop the script | confirmed in the script; folded: Phase 1 |
| 16 | Assumption | The list of checks that may differ was open-ended | folded: Phase 1, the exact list |
| 17 | Assumption | `NEWS.md` has no development heading | confirmed; folded: Phase 3 |
| 18 | Acceptance | Most long numbers one apart differ as numbers too, so the test could not fail | confirmed by probe; folded: the pair is named |
| 19 | Acceptance | Tests of empty input have no mutation row that can turn them red | folded: Phase 4 |
| 20 | Open decisions | Decision 1 did not say what a later rename costs | folded |
| 21 | Open decisions | Decision 2 promised what 1 and 8 disprove | folded |
| 22 | Open decisions | Decision 3 did not say whether it can be undone | folded |
| 23 | Open decisions | "Decided at the gate" holds what was decided while planning; the owner should see that a run takes the deployment's own pictures too | the second folded: open decision 2; the heading kept, as its first line says who decided and when |

## Files the plan names

R/records-wi.R
R/pk_records_wi.R
R/records-wi-checks.R
man/pk_records_wi.Rd
tests/testthat/test-pk_records_wi.R
tests/testthat/helper-wi.R
data-raw/recovery_mutate.R
data-raw/wi_example.R
data-raw/logs/recovery_run/README.md
inst/extdata/wi_example
vignettes/wildlife-insights.Rmd
research/records.md
research/lessons.md
NEWS.md
planning/backlog.md
