## Outcome

#79 gave detection histories units larger than a deployment and a way to leave out short
visits, the two questions moved here from #25's gate. `pk_history_units()` renames each row's
`site` as its unit before a history is built: `by` names a place in one round by a column (such as
a Wildlife Insights event name, joined from the reader's `deployments` by `visit`), and `cuts` cuts
each deployment at days of the year at midnight UTC, keeping the place and the period in new
columns. `pk_history_build(min_share =)`, default 0, leaves out a visit of a number of days that a
site was out for less than that share of, detected or not. Both were settled at the gate (owner,
2026-12-15); the mechanism under them was reported. What was learned: a hand test with one
deployment's rows spread could not see a recycled vector, which the example on real data found;
an absence has several forms (`NA` formatted as "NA", a blank), and the review ended on an
enumeration of 49 of them; and one calendar for every row makes each unit's history as wide as the
survey and doubles the short weeks at season cuts, now #123. The days-out matrix for a detection
covariate is #122. Lessons: `research/lessons.md` (#79's three).

## Measurement

On both Wildlife Insights surveys the first user reports on, through the exported functions
(`research/records.md`, "Units larger than a deployment, and short visits"):

- Place-year survey: 582 units by event name from 582 deployments at 281 places; 39,991 of 39,991
  detections kept; 2,951 weeks, 532 under half covered; histories 472 weeks wide.
- Season survey: 1,255 units from 1,332 pieces cut at 1 April and 1 October, the report's own units
  piece for piece; 594,222 of 594,222 detections and 112,650 of 112,650 days out kept; short weeks
  487 of 16,544 by place, 1,196 of 17,253 by unit; histories 203 weeks wide.
- Leaving out weeks under half: weekly detection rises (collared peccary 48.8% to 55.0%, mule deer
  35.9% to 37.1%), occupancy moves at most 1.8 percentage points; full weeks only, at most 2.2, and
  up to 39 units lose every detection.

Every number matched the throwaway prototype measured at planning to the third decimal, so the
plan's table was confirmed rather than moved. The mutation table: 81 rows on the three files the
branch touched, then round 3's three, all noticed.

## Evidence

`data-raw/logs/history_units_measure/20261215_i79_*` and
`data-raw/logs/recovery_run/20261215_i79_recovery_mutate_rows.txt`.

Closed by: the pull request for branch 79-units-larger-than-a-deployment-and-short
