## Outcome

`pk_history_matrix()` makes the species by units matrix `pk_fit_richness()` takes from the
detection-record table (#59, batch 18 of the backlog, move 14). A column is a site with all its visits
read together, since the estimate takes units as independent and visits to one site are not; any other
unit is made the table's `site` first, with `pk_history_units()`. An unknown cell refuses the table, or
its site is left out with a count; the rows are the taxa the caller names. What a survey unit says of a
taxon is read in one place, `history_state()`, lifted out of `pk_history_build()`, whose histories did
not change: 1,580 of them, 330 being refusals, were identical before and after. The richness article
gained the two repeat-visit surveys fitted both ways, and its definition of a unit is now the
function's. What was learned is in `research/lessons.md` (three lessons marked #59): most of what the
review found was one mistake in several forms, a sentence true of the one survey or the one statistic
its author had in mind, written over a wider set.

`main` moved to 0.8.0 (#155) after the pull request opened and conflicted in four files. Both sides were
kept, round 5 reviewed the resolution and found nothing, and the verdict was extended over it.

## Measurement

2,000 simulated surveys of each design, 30 species, 10 visits a site, each fitted with a visit and
with a site as the unit (`research/recovery.md`, "Repeat visits"):

| design | a unit is | average estimate | root mean square error | interval holds 30 |
|---|---|---|---|---|
| 15 sites | a visit | 24.1 species | 8.9 species | 77.5% |
| | a site | 29.1 | 11.4 | 90.5% |
| 60 sites | a visit | 30.2 | 4.7 | 92.2% |
| | a site | 31.4 | 6.1 | 95.6% |

It settled the columns: a site, for the estimate's assumption and for how often the interval holds the
truth, not for accuracy. The plan's first draft read the average alone and would have called the pooled
form the better estimate; the plan review measured the root mean square error. A later wording called
that error a "typical miss", which is wrong too: at 15 sites the pooled estimate is the closer of the
two in 61% of surveys, and its large misses make the error.

114 mutation rows on the files touched, 29 of them new, were all noticed in 2 minutes 17 seconds. The
suite, 679 tests in 40 files, passed in 15 minutes split into eight groups; one test is skipped, as
expected.

## Evidence

- `data-raw/logs/richness_units/20261226_i131_*`
- `data-raw/logs/recovery_run/20261226_i131_*`
- `review-round*.md` and `review-verdict.md` here

Closed by: the pull request for branch 131-backlog-move-14-the-species-by-units-mat
