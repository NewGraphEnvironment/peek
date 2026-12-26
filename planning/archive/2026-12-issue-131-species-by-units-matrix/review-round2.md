# Code-check round 2, branch 131-backlog-move-14-the-species-by-units-mat at faf4e2d

## Checklist read

- `code-check-python.md`: in full. No Python in the diff.
- `code-check.md`: the prose of all 14 H3 under "Mechanisms", table rows skipped; also "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". The other H3 not read.
- `code-check-r.md`: 12 headings read, the rest not: A `skip_if_not()` skips only its own block; `expect_false(identical(x, y))`; `tolerance` in testthat is RELATIVE; `ifelse()` with an all-NA test; Moving prose into a code chunk; `paste()` with a zero-length argument; knitr and pandoc rewrite a caption; Numeric routines that err at their edge, and `round()`; `vapply(..., USE.NAMES = FALSE)`; A `data-raw/` script must load the source tree; `match()` treats NA as a matchable VALUE; `sort()` and `order()` collate by `LC_COLLATE`. Round 1 read 24.
- `code-check-shell.md`: 0 headings read; the diff's only shell is two `git` calls from R, read in round 1.
- `code-check-spatial.md`: 0 headings read. Nothing spatial in the diff.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** vignettes/richness.Rmd:896-898 — "What taking the visits together gives is an average that does not fall far short where sites are few" is written of any survey with few sites, and is measured on one: 15 sites visited 10 times. It is false of others. Same community of 30, same simulator and fit, 1,000 surveys each, not kept (the two bundled designs, run the same way at 2,000 surveys, gave 30.25 and 31.36 at 60 sites, the bundle's own numbers):

  | sites x visits | average, a visit as the unit | average, a site as the unit | root mean square error, visit / site |
  |---|---|---|---|
  | 15 x 2 | 19.1 | 19.8 | 13.4 / 13.1 |
  | 15 x 3 | 20.6 | 22.1 | 12.2 / 12.1 |
  | 15 x 5 | 23.0 | 25.3 | 11.0 / 11.1 |
  | 8 x 10 | 19.5 | 24.5 | 12.0 / 11.6 |
  | 5 x 10 | 15.6 | 19.6 | 15.1 / 13.4 |

  With few sites the pooled average can still fall a third short. The article's own 15-unit survey, 15 sites visited once, averages about half the community, and pooling changes nothing there. The same table shows the reason given two sentences before ("With fewer units it varies more from survey to survey, so its typical miss is larger") is not general either: at 5 and 8 sites the pooled typical miss is the smaller. The `stopifnot()` in `units-guards` holds only the two designs, so it cannot see either. Suggested: tie the passage to what was run, such as "In these two kinds of survey, taking the visits together gives an average that does not fall far short with 15 sites, ...", and say that both have 10 visits a site.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** NEWS.md:9-10 — "With 15 sites the estimates average much closer to the truth than with each visit as a unit" leaves out the 10 visits, and the entry is read without the article. With 15 sites visited twice the averages are 19.8 and 19.1 of 30, not much closer. Suggested: "With 15 sites visited 10 times each". `research/recovery.md`:2411 ("With few sites the pooled average is much the closer") has the same reach but sits under its table; "With 15 sites" would close it.
  - **Rule:** none
- **[severity: fragile]** vignettes/richness.Rmd:200 — In the answer, the estimates with a site as the unit are "closer on average, though one estimate varies more". Read as it is usually read, "closer on average" says the average distance from the truth is smaller. It is larger: at 15 sites the mean absolute miss is 8.3 species pooled and 7.8 with visits as units (2,000 surveys), and the bundle's root mean square error is 11.4 against 8.9. What is closer is the average of the estimates. This is the confusion the branch's own first new lesson warns of. The guard (`abs(pooled_few$bias) < abs(visits_few$bias) - 3`) holds the average, not the sentence as it reads. Suggested: "an average closer to the truth, though one estimate is typically further from it".
  - **Rule:** none
- **[severity: fragile]** research/lessons.md:319-322 — The second new lesson reports something that did not happen in the committed code: "One row's source still matched after the lift, but its replacement named a variable now out of scope". The row is `history-own-row-ignored`, whose source was `history_by_days(x, ui, detected, rest, visit`. The lift (`eae48b1`) changed that line to `detected, says$rest, visit`, so the source matched nothing from that commit on, and the check that each source is found once would have stopped on it. `git log -S` on the string shows `eae48b1` as the commit that removed it. The sentence is the plan's prediction of the lift, not its result. Suggested: "would still have matched had the lift kept the name `rest`". The advice in the lesson stands.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** research/lessons.md:323-325 — The third new lesson says `records_text()` "does nothing in a warning". Measured in a C locale on R 4.5.2: `warning()` writes a Latin-1 e-grave as `<e8>` without it and as `<U+00E8>` with it. The first half of the lesson holds (the text is escaped either way, and `chk::abort_chk()` keeps the characters only with `records_text()`), and so does its advice. Suggested: "and only changes the escape in a warning".
  - **Rule:** none
- **[severity: fragile]** research/records.md:320 — "`pk_history_units()` makes any other unit the table's `site` first" is wider than the code. It makes a unit of a column that holds one value a survey unit, or of days of the year. A visit within a season is refused (run: "`x` already has a column `place`"), as the new help page says, and a period of a number of days has no route, as the plan decided. Suggested: "makes a round, a season or a visit the table's `site` first".
  - **Rule:** none

None of the six is in a sentence round 1 changed. The two `@seealso` sentences it changed are true of the code. No bug, security problem or data loss found.

## What was checked and held

- **Help page of `pk_history_matrix()`**, sentence by sentence against `history_state()`, `history_fill()`, `units_by()`, `units_cut()` and the checks: the three routes to another unit, the refusal after `cuts`, the three cell states and their order, the row of zeros for an unseen name, the order of rows and columns, the empty table.
- **Article:** "What does it estimate?" does say why visits are not independent, under the three things taken as given. "Four things" are four. "The table above" in the new caption is the table of the other surveys. "A little above the truth either way", the interval, the width and the flagged shares match the bundle, and 0.151 of the 0.1835 flagged at 15 sites fail for coverage.
- **Guards:** each number or comparison in the changed passages has a `stopifnot()` that would stop on the opposite result in the two designs. The first and third findings are about reach and wording, not a missing guard.
- **`research/recovery.md`:** the new table and paragraph agree with the bundle; 4.5% is 1.07 Monte Carlo errors inside the bar.
- **Cuts from `research/records.md`:** nothing lost that is said nowhere else. The `NA` row a reader owes is under the three states; pictures outside their deployment under Wildlife Insights; the move to UTC and the stop on an `NA` offset under "The columns" and "The cameras' clock"; why 143 areas differ in the row for `effort` and in `lessons.md`; the counts and the decision's origin in #26's archive.
- **Tests:** `test-pk_history_matrix.R` passes at HEAD, 10 blocks, 82 expectations, none skipped. No block can pass without reaching its claim: the drawn tables assert that rows differ and that some sites are dropped and some kept, and the simulated survey asserts its all-zero species and that a pooled zero exists. One slip that changes no result: the reordered hand table, `x[c(6, 3, 5, 1, 4, 2), ]`, leaves out the seventh row (moose, a taxon not asked for), so it is not quite the same table.
- **Units bundle tests:** each assertion reads the bundle, the designs' facts or the recovery bundle as its comment says.
- **Mutation rows:** all 34 new or re-pointed rows were applied in memory. Each source is found once, each planted file parses, each replacement names only what is in scope, and each plants what its `what` says. The four `records-steps-*` rows, which round 1 could not show red, each leave exactly the file or files they name out of the lists, so the `expect_setequal()` that reads them fails.

Not run: the full suite, the recovery test files, a render of the article, and `lintr`.
