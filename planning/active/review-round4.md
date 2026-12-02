# Code-check round 4 (#55, `pk_history_times()`)

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md` (read by heading), 15 of 136 headings read: "Cross-function consistency for label/string normalization", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`paste()` with a zero-length argument returns length ONE, not zero", "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent", "A library call that dispatches on a global option is not a pure function" (opening), "`match()` treats NA as a matchable VALUE, so two unknowns join to each other", "`expect_false(identical(x, y))` cannot fail when the two are different types", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "`data.frame()` recycles a scalar against a zero-length column", "`c()` dispatches on its first argument, so `c(NULL, <Date>)` is a plain number", "`bind_rows()` of all-`NULL` is a 0 x 0 tibble...", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "`sub()` takes one replacement, not one per element", "A `skip_if_not()` skips only its own `test_that()` block", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package". The other 121 I did not read, because their tool or shape is not in this diff.
- `code-check-spatial.md` (read by heading), 1 of 99 read: "`atan2(0, 0)` is 0, so two points at one place have a bearing of due north", because of `circular_mean()`. 98 not read: the diff uses no terra, sf, GDAL or bcdata.
- `code-check-shell.md` (read by heading), 0 of 76 read: the diff has no shell code.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, without the `|` table rows and without the `<!-- evidence -->` blocks. I read no heading outside Mechanisms.

## Enumeration

### (1) Each point where a value from the caller is converted, compared, matched, sorted, pasted or used in arithmetic (R/pk_history_times.R at f6dfa1b)

I ran the cases marked "run" in a scratch worktree at HEAD.

| line | value | input types | verdict |
|---|---|---|---|
| 103-104 | `time` | character "sun"/"mean_solar"; factor, NA, other string, numeric | right value passes; every other input stops with chk's error. Holds |
| 105-108 | `taxon` | character in UTF-8, latin1, unknown; factor; numeric; NA; duplicates; `character(0)` | factor, numeric, NA and duplicates stop. `character(0)` returns an empty named list. Any encoding works in a UTF-8 locale (run). In a C locale, unknown non-ASCII text **fails**: see finding 1 |
| 110 | `sites` | data.frame, tibble; matrix, character | data frames pass; the rest stop. Holds |
| 111 | `x` | data.frame, tibble | `pk_records_check()` returns a data.frame with character text columns and UTC POSIXct times (tibble run). Holds |
| 115 | `setdiff(taxon, x$taxon)` | any encoding | `match()` translates encodings. Holds |
| 125 | `x$detected %in% 1L` | integer (after the check) | Holds |
| 126-127 | `enc2utf8(d$taxon)`, `enc2utf8(d$site)` | ASCII, UTF-8, latin1; unknown in a UTF-8 locale; unknown non-ASCII in a C locale | holds for all but the last. In a C locale the bytes are rewritten as escape text `<c3><a9>` (run): **finding 1** |
| 128 | `sort(unique(d$taxon), method = "radix")` | after 126 | holds in a UTF-8 locale. In a C locale it sorts the escaped text (finding 1) |
| 129-130 | `event` (extra column), with `ifelse()` and `paste()` | integer, double | holds (run) |
| | | factor with no NA, factor with NA | `ifelse()` returns the level codes, which are still one per level, so the grouping holds (run, 2 events from 3 rows both ways) |
| | | logical all-NA | every detection is its own event. Holds |
| | | POSIXct, Date | `ifelse()` drops the class but the values stay distinct, so the grouping holds (run) |
| | | list column | elements are deparsed and the grouping holds (run) |
| | | character, ASCII | holds, except a value spelled `row<k>`, which collides with the key made for an `NA` event: **finding 3** (run) |
| | | character, UTF-8 non-ASCII | holds |
| | | character, unknown non-ASCII, with ASCII `taxon`/`site` | the radix `order()` stops with "Character encoding must be UTF-8, Latin-1 or bytes" (run): **finding 2** |
| 131 | `order(group, as.numeric(d$time), method = "radix")` | see 129-130 | as above |
| 140, 144 | `longitude * 240`, `as.Date(floor(local / 86400), origin = )` | double, integer longitude | integer times double gives double, and `as.Date` does not depend on the session time zone (the test holds it under three zones). Holds |
| 175 | `names(sites)` | any | Holds |
| 180-181 | `sites$site` | character in any encoding (UTF-8 locale); factor; integer; double | holds. A non-whole double printed to a common width is the accepted edge |
| | | logical NA, Date, POSIXct, list | turned into text that names no site, so the call stops with "no row in `sites`". Loud. Holds |
| 182 | `data.frame(site, latitude, longitude)` | list-column latitude | `data.frame()` stops. Loud. Holds |
| 183 | `setdiff()` and radix `sort()` of missing sites | UTF-8 or ASCII after 126/181 | holds in a UTF-8 locale. In a C locale both sides are escaped the same way, so the match still holds and only the text in the message changes |
| 190-192 | `number()` on latitude and longitude | double, integer | pass |
| | | logical all-NA, character all-NA, factor all-NA | reach the "no `latitude`" message (round-3 fix; logical run) |
| | | character, factor, Date, POSIXct | stop with "must be numbers" (character run) |
| 194, 200 | `is.na()`, `abs() > 90/180` | NA, NaN, ±Inf | NA and NaN are reported as blank; ±Inf as off the globe. Holds |
| 205 | `duplicated(s$site)` after `unique()` | equal doubles; different doubles | equal doubles count as one position, different doubles stop. Holds |
| 165-168 | `d$taxon == tx`, `order(inst)`, `setNames(out, wanted)` | taxon in any encoding (UTF-8 locale) | holds. In a C locale, **finding 1** |

### (2) Each sentence the diff wrote about what the code does

- Roxygen, description ("radians, 0 at midnight and up to but not including `2 * pi`"; UTC instant read against the site's position): **holds**. Both branches return a value of `%% (2 * pi)` or `(local %% 86400) / 86400 * 2 * pi`.
- "Which time of day", `"sun"` (share of the interval laid on the mean anchors; a detection at sunrise comes back at the mean sunrise; the means are taken over every timed detection of every taxon, one per event; choosing a taxon changes none of its times): **holds**. The tests hold it, and so does the `activity::transtime()` oracle at 1e-12. Detections on a polar day are timed but have no anchor, so they set no mean; this follows from "no sunrise", not a contradiction.
- `"mean_solar"` (4 minutes a degree): **holds**. Line 140 uses 240 s a degree.
- "Neither needs a time zone", "A detection's day is its site's mean-solar date", "horizon at 90.833": **hold**. Lines 144 and 226; the time-zone test.
- "What is left out" (untimed rows, and polar days when `time = "sun"`, are dropped and counted for the taxa asked for): **holds**. Lines 152-161.
- "Events" (one time per event of a taxon at a site, the earliest; an `NA` event is its own event; with no column, every detection gives a time): **holds**, apart from finding 3's `row<k>` collision. `pk_events_group()` numbers events across the whole table (a `cumsum`), so grouping by taxon and site never joins two of its events.
- `@param sites` ("Every site with a timed detection needs one ... A site given more than once must have one position"): **holds**. `needed` is taken after the event step and before the taxon is chosen.
- `@param taxon` (an unnamed taxon warns): **holds**, by `setdiff()` over every row.
- `@return` (in the order of the instants; text order when `taxon = NULL`; `numeric(0)` for a taxon with no time): **holds**, in a UTF-8 locale. In a C locale the names are escape text (finding 1).
- `sun_times()` header comment (two passes; half a minute at an equinox): **holds**. At HEAD the gap to suntools' reference values is 0.0027 min (run).
- `anchor_average()` comment (as activity's `transtime(type = "average")`): **holds**. Compared with activity 1.3.4's body line by line.
- R/records-columns.R `records_steps` comment, the R/recovery.R comment, the test-recovery-bundle comment: **hold**.
- research/records.md "Local time" bullet: **holds**.
- research/records.md "Times of day from records":
  - the three ways and the quotes: taken on the rows' word. They were read from abstracts, an accepted tradeoff.
  - the average-anchoring paragraph (both anchors from the detection's own day; means by circular mean over every timed detection after the event step and before the taxon is chosen): **holds**.
  - NOAA's equations, the two passes, the agreement with suntools to 0.003 min: **holds** (0.0027 measured).
  - "half a minute" at 49°: taken from the test comment's 0.52, not re-run.
  - activity's fixed obliquity of 23.45° and two-term equation of time: **holds**. Read in `activity:::get_suntimes`.
  - "its `transtime()` given our anchors and means is held to ours exactly": **holds** in effect. The test gives only the anchors and transtime computes the same means itself, agreeing at 1e-12.
  - "poleward of about 66°", and polar days dropped and counted: **holds**.
- NEWS.md: **holds**.
- vignettes/overlap.Rmd: **holds**.
- CLAUDE.md: **holds**.
- research/references.csv, the claims of the four new rows: the content **holds**. "The @references entry (lines 56 to 58)" and "(lines 60 to 62)" **do not hold** at HEAD: **finding 4**.
- research/references.md changed counts: **hold**. Recounted from the CSVs: 118 non-`.bib` places outside research/references.md, 20 `.bib` rows, 138, 150, 140 supported or naming the work plus 10 in part, and 25 of 28 works with a PDF. NEWS.md at HEAD cites no work, so dropping its three rows is right.
- tests/testthat/test-pk_history_times.R comment "at most 10.2 minutes apart on these days and latitudes, measured 2026-12-01": **does not reproduce** at HEAD: **finding 5**.

## Findings

- **[severity: bug]** R/pk_history_times.R:126-127, 128, 152-153, 165-168. The round-3 fix uses `enc2utf8()`, which in a non-UTF-8 (C) locale rewrites unknown-encoded non-ASCII text as escape text. `read.csv()` gives exactly that text, and `Rscript` in a container with no `LANG` runs in a C locale. Run under `LC_ALL=C` with `taxon` `"élan"` (unknown) at site `"Rivière"`:
  - `pk_history_times(x, s)` returns a list named `"<c3><a9>lan"`, so `times[["élan"]]` is `NULL`.
  - `pk_history_times(x, s, taxon = "élan")` returns `élan = numeric(0)` with **no warning**, though the table has a timed detection of it. `setdiff()` at line 115 finds the taxon, so the "never names" warning does not fire. `d$taxon == tx` then compares escape text with the caller's bytes, and the untimed and polar counts miss the same way.
  - Before round 3 this input stopped loudly. Now it returns a wrong answer in silence.
  - The checklist names this exact remedy as wrong ("not `enc2utf8()`, which rewrites them under C"). Its fix: take the order from a copy whose non-ASCII unknown strings are marked `"bytes"`, and index the original.
  - The round-3 test cannot reach this: `skip_if_not(l10n_info()[["UTF-8"]])` skips the only locale where it fails.
  - **Rule:** code-check-r.md "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; also code-check.md "A fixture that cannot reach the failure mode".
- **[severity: bug]** R/pk_history_times.R:129-131. Round 3 made `taxon` and `site` UTF-8 but not the caller's extra `event` column, which `paste()` puts into `group`, the first key of the radix `order()`. With ASCII taxon and site (`"deer"`, `"a"`) and an `event` column of non-ASCII text in an unknown encoding (`"séq1"`, as `read.csv()` gives a sequence or burst id), the call stops: `Error in order(group, ...): Character encoding must be UTF-8, Latin-1 or bytes` (run, UTF-8 locale). This is the R3 defect, one column over. The brief puts "any extra `event` column of any type" in scope.
  - **Rule:** code-check-r.md "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent".
- **[severity: fragile]** R/pk_history_times.R:130. An `NA` event becomes the text key `paste0("row", k)`, where k is the row's position in `d`. That key lives in the same space as the caller's own event values, so a character event spelled `"row1"` joins the `NA`-event detection at position 1 of the same taxon and site into one event. Run: `event = c(NA, "row1", "zzz")` over 3 detections gives 2 times where the help page promises 3. One time is dropped with no warning. The input is unusual but the answer is wrong, and the help page says "A detection whose `event` is `NA` is its own event" without exception.
  - **Rule:** code-check-r.md "`match()` treats NA as a matchable VALUE, so two unknowns join to each other" (a key built with `paste0()` turns an absent value into one that matches).
- **[severity: fragile]** research/references.csv, the two new rows whose claims are "The @references entry (lines 56 to 58) describes Nouvellet et al. (2012) correctly" and "(lines 60 to 62) describes Vazquez et al. (2019) correctly". Round 3's help-page edit (f6dfa1b) added two lines above `@references`. At HEAD, Nouvellet is at R/pk_history_times.R lines 58-60 and Vazquez at 62-64 (`git show 3c1f36f:` puts Nouvellet at 56, f6dfa1b at 58). So the rows cite lines that hold the Nouvellet entry's tail and the gap between the two entries. `test-references.R` holds anchors, not these numbers, so nothing caught it.
  - **Rule:** code-check.md "One fact derived twice" ("A line number is a derived fact too ... re-derive every one you cite against one commit").
- **[severity: fragile]** tests/testthat/test-pk_history_times.R, test "our sunrise is activity's coarser one, to within minutes". Its comment says activity and ours are "at most 10.2 minutes apart on these days and latitudes, measured 2026-12-01". The test's own loop at HEAD gives at most 9.57 minutes (sunset at 55°; sunrise at most 8.45, at -50°), the same under TZ UTC, Pacific/Auckland and America/Vancouver. The 15-minute bound still holds; the measured figure it rests on does not reproduce.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a justification "never measured", or measured on another tree, has no tell).

index, diff and changed files read from file
