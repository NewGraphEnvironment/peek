# #25: Read Wildlife Insights bundles into detection records, with their checks

## Outcome

peek has its second reader, `pk_records_wi()`. It reads a camera-trap project's Wildlife
Insights download (projects, cameras, deployments, images, split image files included) into
the detection-record table: one survey unit per deployment, at its place or as its own site
where it has no place name; an end written at midnight read as the end of that date; one row
per taxon and second, its count summed within an image and the largest kept across the images
of that second; what has no place in a deployment dropped and counted. The checks that need
no network come back as `attr(x, "checks")`, the deployments as `attr(x, "deployments")`.
Three of the gate's questions went to the owner with counts from the real bundles (midnight
ends, the same-second merge, and the history questions to the follow-up #79). #26 merged
during the gate, so the name and return value followed its pattern before the baseline. The
plan review found the image key needed the file where ids are empty, and an unknown label is a
check row, not a stop. The code review ran five rounds and ended on an enumeration: its
mechanism was guards that test one form of "missing" or "malformed" rather than the property,
and the reader now reads a CSV only when every line of its bytes is accounted for as a record
(`review-round1.md` to `review-round5.md`, `review-enumeration.md`, `review-verdict.md`). The
research verdict is `research/records.md`'s Wildlife Insights section.

## Measurement

- Before the gate, on the four bundles held for the first user: Volcán Barva, 5,958 of 53,533
  pictures not blank fall outside their deployment's times (5,759 set-up shots, 139 wild mammal
  rows); SIMDeer BC 11,961 wild mammal rows outside, up to 2,055 on an end date written at
  midnight. Rows repeating a taxon in a second: 8,136 of 53,533 and 53,704 of 662,273. One
  500,000-row file: `read.csv` 3.0 s against readr 1.4 s, so no readr.
- Against the report's tables (two bundles, their fixes applied): no difference without a
  cause in deployments, places, dates, blanks, drops, merges, detections by deployment and
  taxon, or single-picture counts. Effort is 0.16 to 1.57 days under the report's whole dates
  where times are real, one second under on all 618 SIMDeer deployments.
- The byte checks of review round 3 took SIMDeer BC's read from 43 s to 65 s on the M4 Max.
- Wrong turns kept: the example bundle first had no real-time deployment, because
  `as.POSIXct()` chose one format for a mixed vector (the article's guard caught it); three
  tests planted nothing their guard catches, found by unnoticed mutation rows; a guard called
  unreachable was reached by carriage-return line ends.
- Mutation rows: 53 of 53 noticed. Whole suite: 482 tests, 17.5 minutes on the M4 Max.

## Evidence

- `data-raw/logs/records_wi_compare/20261125_i25_*`
- `data-raw/logs/recovery_run/20261125_i25_recovery_mutate_wi.txt`
- `data-raw/logs/bayesian_alignment/20261125_i25_*`

Closed by: the pull request for branch `25-read-wildlife-insights-bundles-into-dete`
