# Code review, round 2 (branch, at 424b320)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under `## Mechanisms`, table rows skipped, and
  "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim
  around it" and "A pluralisation marker takes the quantity of whatever was substituted last". 22
  headings not read.
- `code-check-r.md`, 31 headings, 106 not read: as.POSIXct on a Date; as.POSIXct on character;
  `identical(-0, 0)`; `chk_whole_number()`; `strsplit()`; testthat `tolerance`; `ifelse()` with an
  all-NA test; range total as a difference; `match()` and NA; `data.frame()` recycling; `sort()` and
  `LC_COLLATE`; tests that silently do not run; testthat `error` and `failed`; `skip_if_not()`;
  cross-function consistency; duplicate chunk label; `expect_message()` first condition; helper
  between a roxygen block and its function; prose moved into a chunk; `data-raw/` script and the
  source tree; tests under `R CMD check`; `c()` dispatch; `nzchar(NA)`; `expect_false(identical())`;
  `pkg::` in a test; `$` partial matching; `unlist()` and `split()` names; zero-length `paste()`;
  Reproducibility; `tryCatch(warning = )`; `vapply(USE.NAMES = FALSE)`.
- `code-check-shell.md`: "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE". 76 not read: the
  diff has no shell but one usage comment.
- `code-check-spatial.md`: 0 of 103 read: no spatial code in the diff.
- Index, diff and changed files read from file. The index was skimmed in part; the headings were
  chosen from the checklist files. Changed files were read in the repository, not the bundled copy.

## Findings

No defect in the code. Three false sentences, one of them in the help.

- **[severity: bug]** R/pk_history_build.R:43 (copy at man/pk_history_build.Rd:106) — "a site has a
  short visit wherever a camera went out or came down part way through a period" is false where
  another of the site's cameras was out: cameras are counted together, so a swap or an overlap
  inside a period leaves a whole visit. The package's own example shows it.
  - Reproduced on the example bundle, `pk_history_days(wi, 7)["P01", ]`. P01's first camera came
    down on Thursday 15 April 2021 at 23:59:59 and its second went out that day at 00:00, both part
    way through the week of Monday 12 April. All 13 of P01's weeks print 7, that one included.
    Site `d` of tests/testthat/test-pk_history_days.R, swapped mid-week, is held to 7 as well.
  - True if it is about the site and not a camera: a short visit where the site had no camera out
    for part of a period.
  - This sentence is new on the branch and is not one of those reworded after round 1.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** research/records.md:351 — "so a unit out without a break has one short week,
  its last" is false for a unit out a whole number of weeks, which has none. The table under it
  shows this: the season survey has 1,091 weeks not whole for 1,255 units, so at least 164 units
  have no short week. The help, NEWS and the article all say "one short visit [week] at most".
  - Reproduced from the season survey's `20261224_i130_*` log: `from each site  1255  27  16647
    566  1091`. In the example, P01's row above has no short week either.
  - The next sentence's "582 are, one a unit" is right for the place-year survey: 582 units, each
    one piece.
  - **This sentence was already reworded once, after round 1**: that round added "out without a
    break", and "at most" is what is still missing.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** tests/testthat/test-pk_history_days.R:11 and :38 — two comments give
  figures the fixture contradicts. The assertions beside them are right.
  - Line 11, "three days, not five": the cameras are out 3 days and 1 day, so counting both gives
    4, not 5.
  - Line 38, "the second site has two full weeks and no short one": it is out 12.5 days, and
    `pk_history_days(weeks_out(), 7, "site")["b", ]` prints `7.000000 5.500012 NA`. That is one
    full week and one short one, which is what line 41 asserts.
  - **Rule:** code-check.md "Documentation Staleness"

## Checked, with nothing to report

- **The other sentences reworded after round 1:** the paragraph on short weeks in
  research/records.md (1.8, 2.2, 14, 39 and 0.3 each match the logs, on the calendars its table
  shows), the article's, "Short visits" in the help and the example comment in
  R/pk_history_days.R. All hold.
- **Every other sentence the diff changed**, against the code or the logs: NEWS, the help of the
  five functions, both articles, both research files, the logs' README, CLAUDE.md and the comments.
  Every cell of the two new tables in research/records.md matches its log.
- **Stale copies elsewhere:** R/, vignettes/, research/, README.md, the pkgdown configuration and
  data-raw/ searched for UTC, midnight, weeks and column dates. None contradicts the change.
- **Both articles** rendered from the branch's source with every `stopifnot()` passing. The article
  prints 5 short weeks of 88, against 12 of 90.
- **Tests:** the four changed test files and the names test pass, 740 expectations, none failed,
  errored or skipped. No assertion found that cannot fail; where a test compares the days with the
  history, which share code, values worked by hand stand beside it.
- **Refusals and odd tables:** a tibble, an integer offset, one row, all units with no start, a
  factor site, an offset held as a list or a time difference, a bad offset with visits by label,
  two offsets in one unit and in two, and each wrong `from` and `visit`. Each gave the right answer
  or a refusal with the right count and name. For two or more units the two-offsets message reads
  "survey units have ... so its times": grammar only.
- **Names in two spellings, in a C locale:** the history and its days have the same row names, byte
  for byte, whichever spelling comes first and on both calendars.
- **data-raw/history_units_measure.R** on the example bundle: no offset, no fixes, no report, one
  taxon and two, units by a column, by a cut and by neither, with sites that never saw the taxon.
  All exit 0. A taxon named in only one unit was not run through the script, since the bundle has
  none; a history with a single detection fits without stopping.
- **Interplay:** units by a column and by cuts, then `from = "site"`; times of day from a table with
  an offset; and `pk_fit_occupancy()` on columns "1", "2", ... with log days, its site states,
  `predict()` and goodness of fit. `pk_fit_multiscale()` takes a three-way array, which visits of
  days never make, so it cannot meet these columns.
- **research/records.md** has 4,418 words by a plain count, against 4,479 on main.
- **Private text:** no home path, address, login or credential among the lines the diff adds.
