# Code-check enumeration, branch review (#79), 2026-12-15

Round 3 found a defect inside round 1's fix (a blank `by` value passed the refusal round 1 had
written for a missing number), so the loop ends on an enumeration, not a clean round.

**Mechanism** (round 3's naming): an absence carried into a second form, then tested in that
form, which cannot hold it: `NA` written as the text "NA", a blank that is not `NA`.

**The candidate set, by construction:** every argument of the branch's two functions and every
column `pk_history_units()` reads, each given every form of absence or out-of-range value it can
take (missing `NA` of each type, `NaN`, empty and white-space text, zero length, `NULL`,
infinite, wrong type, zero rows), run at d847ed5 by a probe script (not kept), 49 cases. Each
was refused with a message naming it, or returned what the help says. No case was let through
as a value it is not.

Case and outcome, as the probe printed them:

```
== pk_history_units(by =): the column's absent forms
event[2] = NA_character_                       REFUSED: 1 row has no `event`, so no unit to be in.
event[2] = NA_real_                            REFUSED: 1 row has no `event`, so no unit to be in.
event[2] = NA_integer_                         REFUSED: 1 row has no `event`, so no unit to be in.
event[2] = NaN                                 returns 2 rows; sites P01 / 2021, P02 / NaN
event[2] = ""                                  REFUSED: 1 row has no `event`, so no unit to be in.
event[2] = " "                                 REFUSED: 1 row has no `event`, so no unit to be in.
event[2] = " "                                REFUSED: 1 row has no `event`, so no unit to be in.
event[2] = "\t"                                REFUSED: 1 row has no `event`, so no unit to be in.
event[2] = NA                                  REFUSED: 1 row has no `event`, so no unit to be in.
logical with NA                                REFUSED: 1 row has no `event`, so no unit to be in.
factor with NA                                 REFUSED: 1 row has no `event`, so no unit to be in.
Date with NA                                   REFUSED: 1 row has no `event`, so no unit to be in.
number Inf                                     returns 2 rows; sites P01 / Inf, P02 / 1
by = NA_character_                             REFUSED: `by` must be a string (non-missing character scalar).
by = ""                                        REFUSED: `x` has no column ``.
by = character(0)                              REFUSED: `by` must be a string (non-missing character scalar).
zero rows                                      returns 0 rows; sites 
== pk_history_units(cuts =)
cuts = NA_character_                           REFUSED: `cuts` must not have any missing values.
cuts = ""                                      REFUSED: `cuts` are days of the year, written "MM-DD" such as "04-01": not "".
cuts = " "                                     REFUSED: `cuts` are days of the year, written "MM-DD" such as "04-01": not " ".
cuts = character(0)                            REFUSED: `cuts` must not be empty (zero length).
cuts = c("04-01", NA)                          REFUSED: `cuts` must not have any missing values.
cuts = c("04-01", "")                          REFUSED: `cuts` are days of the year, written "MM-DD" such as "04-01": not "".
cuts = "00-01"                                 REFUSED: `cuts` must be days of every year, and "00-01" is not.
cuts = "13-01"                                 REFUSED: `cuts` must be days of every year, and "13-01" is not.
cuts = "04-00"                                 REFUSED: `cuts` must be days of every year, and "04-00" is not.
cuts = "02-29"                                 REFUSED: `cuts` must be days of every year, and "02-29" is not.
cuts = 401                                     REFUSED: `cuts` must be character.
cuts = NULL                                    REFUSED: Give exactly one of `by` and `cuts`.
zero rows                                      returns 0 rows; sites 
start/end NA                                   REFUSED: 2 survey units have no `start`, so no cut can be placed in them, for example s / P01 / d1 / NA.
effort NA (shared by time)                     returns 4 rows; sites P01 / 2020-04-01, P01 / 2021-04-01, P02 / 2020-04-01, P02 / 2021-04-01
untimed detection across a cut                 REFUSED: 1 detection has no `time`, in a survey unit the cuts divide, so it cannot be placed in one part, for 
no-taxon NA row                                returns 4 rows; sites P01 / 2020-04-01, P01 / 2021-04-01, P02 / 2020-04-01, P02 / 2021-04-01
extra column all NA                            returns 4 rows; sites P01 / 2020-04-01, P01 / 2021-04-01, P02 / 2020-04-01, P02 / 2021-04-01
extra list column                              returns 4 rows; sites P01 / 2020-04-01, P01 / 2021-04-01, P02 / 2020-04-01, P02 / 2021-04-01
== pk_history_build(min_share =)
min_share = NA_real_                           REFUSED: `min_share` must be a number (non-missing numeric scalar).
min_share = NaN                                REFUSED: `min_share` must be a number (non-missing numeric scalar).
min_share = NULL                               REFUSED: `min_share` must be a number (non-missing numeric scalar).
min_share = numeric(0)                         REFUSED: `min_share` must be a number (non-missing numeric scalar).
min_share = Inf                                REFUSED: `min_share` must be between 0 and 1, not Inf.
min_share = -Inf                               REFUSED: `min_share` must be between 0 and 1, not -Inf.
min_share = TRUE                               REFUSED: `min_share` must be a number (non-missing numeric scalar).
min_share = "0.5"                              REFUSED: `min_share` must be a number (non-missing numeric scalar).
min_share = c(0, 1)                            REFUSED: `min_share` must be a number (non-missing numeric scalar).
zero rows, min_share 0.5                       returns matrix 0x0
zero-length units, 0.5                         REFUSED: `x` is not a detection-record table:
visit 1e308, 0.5                               returns matrix 2x1
visit = "visit", min_share 0                   returns matrix 2x2
```

Read: `event[2] = NaN` is a character column, where `NaN` is the text "NaN", a value; the
numeric `NaN` is refused (test-pk_history_units.R). `number Inf` is a value written with its
digits. `zero-length units, 0.5` is refused for the probe's own detection outside its unit; the
zero-length unit itself is site `g` of the `min_share` test, a visit `NA` at any share above 0.
The text and key comparisons the mechanism also reaches were walked by round 3 (every piece,
cell and period key, the label clash check, `units_agree()`, the script's keys): none turns an
absence into a value.
