# Code-check round 2: pk_history_times() (#55, #71)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (tables and evidence blocks skipped); the 25 other headings not read.
- code-check-r.md: 15 headings read ("`on.exit()` at a script's top level never fires", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block", "Cross-function consistency for label/string normalization", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone", "`paste()` with a zero-length argument returns length ONE, not zero", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "A library call that dispatches on a global option is not a pure function", "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "Numeric routines that err at their edge, and `round()`"); 121 not read.
- code-check-spatial.md: 1 heading read ("`atan2(0, 0)` is 0, so two points at one place have a bearing of due north"); 98 not read.
- code-check-shell.md: none read (the diff has no shell); 76 not read.

## What was probed (in a detached worktree of HEAD, removed afterwards)

- `sun_times()` against suntools 1.1.0 over every day of 2024: within 0.0027 min at 49 deg, 0.0054 at 60, 0.008 at 65; at 66 deg one day near the solstice that suntools gives a sunrise is polar in ours (the documented left-out case at the threshold).
- Latitude exactly +90 and -90: `cos(pi/2)` is 6e-17, not 0, so `cos_ha` stays finite, and the polar-day / polar-night split falls at a declination of -0.833 deg / +0.833 deg as the 90.833 deg horizon implies.
- Detection exactly at sunrise or sunset over a year at 60 N: comes back at the mean anchor within 2e-11 rad. `anchor_average()` handles a negative sunrise or a sunset past 1440 min (wrapped differences), and its result stays below 2 pi.
- Date line: a site at 179.9 E and one at 179.9 W at one UTC instant give 00:59:36 and 01:00:24 on different mean-solar dates, as intended.
- Factor `site` in `sites`, a tibble `sites`, character `event`, `taxon = character(0)`, all-polar survey, empty and detection-free tables: all as documented.
- Code digests of all five models still equal their bundles; test-pk_history_times, test-references and test-names pass; `check_pkgdown()` clean; `tools:::.check_packages_used_in_tests` empty; the roxygen example runs.
- references.md counts (118 places, 138 + 12 = 150 rows, 140 supported or naming, 10 in part) re-derived from research/references.csv: they hold.

## Findings

- **[severity: fragile]** R/pk_history_times.R:237 (`times_positions()`), with :239 and :242. `site = as.character(sites$site)` turns a numeric site column into scientific text for round values: `as.character(c(100000, 2e5))` is `"1e+05" "2e+05"`. A `sites` table read with `readr::read_csv()` from a CSV whose site codes are numbers (readr reads them as double) therefore never matches `x$site` (`"100000"`), and the call stops with "2 sites with a detection have no row in `sites`: 100000, 200000." while those rows are in the table. Integer and factor columns are fine. It is a loud refusal, not a wrong number, but the message points at the wrong cause. Every test fixture (`at()` in tests/testthat/test-pk_history_times.R:957) builds `site` as character, so no test reaches this.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** research/records.md:831-832 says each detection lies "between the day's sunrise and sunset (or sunset and the next sunrise)". `anchor_average()` (R/pk_history_times.R:321-331, as activity's `transtime()`) takes both anchors from the detection's own mean-solar day. A detection before dawn is placed between that day's sunset (later the same day) and its sunrise, not the previous evening's sunset. An evening detection gets that morning's sunrise, not the next morning's. The share is off by the change in sunset or sunrise from one day to the next, which is a few minutes at 60 deg near an equinox, more toward the polar threshold. The roxygen ("between its sunset and sunrise", :76) states what the code does. The research file's "the next sunrise" does not.
  - **Rule:** none

No other issue found.

index, diff and changed files read from file
