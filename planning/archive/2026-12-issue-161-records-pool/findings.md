# Findings — Read several taxa as one species: should the history builder pool them? (#161)

## Issue context

**If we do it:** a survey whose crews could not always tell two species apart can be read for the two together, in one call that keeps the difference between "not caught" and "cannot say". **If we never do:** each user pools by hand, and the easy ways to do it write a miss where one of the two was caught.

## Question

Should `pk_history_build()` take several taxa and read them as one?

In electrofishing records, bull trout (`BT`) and Dolly Varden (`DV`) are often recorded interchangeably, or under a joint code. Asked for one of them, the builder reads a pass that caught only the other as a miss, unless the code table says that code hides the species:

```r
library(peek)
t0 <- as.POSIXct("2020-07-01 09:00", tz = "UTC")
x <- data.frame(survey = "s", site = c("a", "a", "b", "b"), visit = c("a1", "a1", "b1", "b1"), replicate = c("1", "2", "1", "2"),
                start = t0, end = t0 + 600, effort = 600, effort_unit = "s", time = as.POSIXct(NA, tz = "UTC"),
                taxon = c("DV", "BT", "DV", NA), detected = c(1L, 1L, 1L, 0L), count = c(2, 1, 3, NA))
pk_history_build(x, "BT", visit = "replicate")
#>        1 2
#> a / a1 0 1
#> b / b1 0 0
```

Read as char, all but the last cell should be 1.

Renaming the codes before the call does not do it either: a pass that caught both then holds two rows for one taxon, and a pass where one code was caught and the other hidden (`detected` is `NA`) holds a 1 and an `NA`.

## What we do outside the package

One row is added per pass that has a row for any of the codes, under a new name:

- caught (1) where any of the codes was caught, with the sum of their counts, or no count where a caught one has none;
- cannot say (`NA`) where none was caught and one was hidden;
- no row otherwise, so the pass stays what its other rows say.

## Options

1. `taxon` takes several names, and a name for the group, in `pk_history_build()`.
2. A small function beside the readers, records in and records out, so counts, richness and histories all see the pooled species.
3. Leave it to the caller, and say in the help what goes wrong when it is done by renaming.

Option 2 fits what we needed: the same pooled rows feed the history, the counts and the tables.


## Comments on the issue

- 2026-12-26: move 19 of the backlog, read batch 23 first; move 14 has merged. Taken in: the plan reads
  `history_state()` name by name, which settles the cases the batch names.
- 2026-12-27: the claim. Nothing asked.

## What the code does today (at `d339964`, peek 0.9.0)

- #161's example gives the misses its body shows.
- `history_state()` given two names: both caught 1; one caught and one unknown 1; one unknown `NA`; one unknown and one 0 `NA`;
  a 0 for one name beside a no-taxon `NA` row 0; a 0 for both beside one 0; only a no-taxon `NA` `NA`.
- Renaming both codes to one: where a pass caught both, `pk_records_check()` refuses the table ("repeat a
  taxon at one `time`"), since passes have no times.
- `history_by_days()` reads `rest`, what a unit says where it did not detect the taxon, for every period
  with no detection. So an unknown row beside a timed detection matters to every other period.
- `pk_history_times()` takes its mean sunrise and sunset over every timed detection of every taxon,
  one for each event, so rows added beside the names' own weigh those detections twice.
- `pk_events_group()` numbers events by site and taxon, so events made before pooling are wrong for the pool.
- `pk_records_check()` returns the table without a reader's attributes (`deployments`, `checks`, `dropped`),
  so this step does too, as `pk_history_units()` does.

## Prototype (2026-12-27)

150 tables drawn at random (three sites, two visits, two replicates, four names, each 0, 1, `NA` or with no row, a
no-taxon row of 0 or `NA` on some; half with times over 14 days, half with none), the pool's history against its names' own put
together, over visits, replicates, the three-way array, 3-day visits, 7-day visits from each site's start with `min_share` 0.5 on the timed half, and catches:

| rule for a unit that caught one name and cannot say of another | histories that differ |
|---|---|
| unknown row kept beside timed detections | 0 |
| unknown row dropped (#161's rule) | 78, all in the histories of days |

106,200 rows, three names: 0.6 seconds, of which the table check is about 0.2 a call. The prototype
did not compare `pk_history_matrix()` or cuts by `pk_history_units()`; Phase 1's tests do.

## Plan review's probes, run again (2026-12-27)

- A pass with `BT` 0, `DV` 0 and a no-taxon `NA` row pools to 0, and to `NA` once `BT/DV`, which the table never holds, is among the names.
- Renaming, over the 47 one-unit tables of two names and a no-taxon row that pass the table check: 27 refused, 2 read
  "cannot say" as a miss, none read a catch as a miss, 18 right.
- One name caught (2) and the other unknown: the pooled catch is 2, where the unknown name's own cell is `NA`.
- One name caught at an offset of -7 beside the other's 0 row at -8: the history is refused before pooling and ran after it.
- A count of 4 on an unknown row passes the table check; the pooled count is `NA`.
- A third species' two times of day, events grouped: 21.640 and 7.490 with the names apart, 21.629 and 7.517 with the
  pooled rows in place, 21.639 and 7.500 beside. So both ways move them.
