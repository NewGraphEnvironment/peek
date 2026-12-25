## Outcome

Days, weeks and cuts now begin at midnight on the cameras' clock where a table says what that clock
was (#125), a site's visits can be counted from its own first start (#123, `from = "site"`), and
`pk_history_days()` gives the days out in each visit, for detection that depends on them (#122).
One helper gives the clock and one gives the periods, so the history, the days out, the tally and
the cuts cannot disagree on where a day or a visit begins. A table read with an offset under 0.6.0
gives a different history, tally and cut now, which `NEWS.md` says first. No model's source changed.

What was learned is in `research/lessons.md`: a rule two functions share is written once; a refusal
is tested with every kind of missing value; an edge is held by a case written to sit on it; and a
sentence true of the example, or of an unbroken survey, was published as true of every site. Five
review rounds found no defect in the code and nine findings in the sentences about it, in the help,
the article, the research file and test comments. The claim that a site has one short visit at most
was found short in three rounds (a gap, a whole number of weeks, two clocks at one site) and was cut
for what holds by construction.

## Measurement

Three surveys, on three calendars, each fitted three ways (`research/records.md`, "Where a row's
weeks begin" and "Days out as a covariate"):

- Counting from each unit's start took the weeks out for less than half from 532 to 254 on the
  place-year survey and from 1,196 to 566 on the season survey, and the weeks not wholly out from
  1,143 to 582 and from 2,341 to 1,091. The start is to the second because, from midnight, 1,139 of
  the place-year weeks were not whole.
- Short weeks lower weekly detection and move occupancy by up to 1.8 percentage points at half a week
  and 2.2 at a full one. Leaving them out costs up to 14 and 39 units their every detection; the log
  of days out keeps every week, with occupancy within 0.3 points on the two calendars. So the help
  offers the covariate beside `min_share`, and neither default changed.
- 210 results on tables with no offset were `identical()` before and after.
- 149 mutation rows on the touched files, 149 noticed. One row went unnoticed first, on a branch that
  guarded nothing (adding and taking off an offset is exact for times from 2004 to 2038): the branch
  was removed, not the test.

## Evidence

- `data-raw/logs/history_units_measure/20261224_i130_*`
- `data-raw/logs/recovery_run/20261224_i130_*`

Closed by: the pull request for branch 130-backlog-move-13-a-history-s-calendar-on
