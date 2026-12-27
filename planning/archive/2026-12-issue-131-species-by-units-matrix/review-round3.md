# Code-check round 3, branch 131-backlog-move-14-the-species-by-units-mat at 2e1cff8

## Checklist read

- `code-check-python.md`: in full. No Python in the diff.
- `code-check.md`: the prose of all 14 H3 under "Mechanisms", table rows and evidence blocks skipped. The other H3 not read.
- `code-check-r.md`: 12 headings read, the rest not: A `skip_if_not()` skips only its own `test_that()` block; `expect_false(identical(x, y))`; `tolerance` in testthat is RELATIVE; Moving prose into a code chunk; knitr and pandoc rewrite a caption; Numeric routines that err at their edge, and `round()`; Two renders of one Rmd at the same time; `kable()` with no `format`; A `data-raw/` script must load the source tree; `ifelse()` with an all-NA test; `match()` treats NA as a matchable VALUE; `sort()` and `order()` collate by `LC_COLLATE`.
- `code-check-shell.md`: 0 headings read; the diff's only shell is two `git` calls from R, read in round 1.
- `code-check-spatial.md`: 0 headings read. Nothing spatial in the diff.

index, diff and changed files read from file

## The mechanism

A sentence true of the one case, or the one statistic, its author had in mind, written in words that cover more. Rounds 1 and 2 met it over cases (15 sites by 10 visits said of any few sites). What is left is mostly the same thing over statistics: the root mean square error is what was measured, and the words say "typical". The guard beside each sentence holds the measured quantity, not the word, so it passes.

## Findings

- **[severity: fragile]** vignettes/richness.Rmd:900 (also :883 and :889-890, the table's column and caption) — with a site as the unit, one estimate's "typical miss is larger" in both kinds of survey. With 15 sites that is false of a typical survey. I refitted the script's 2,000 surveys at its seed (means and root mean square errors equal the bundle's):

  | 15 sites, 10 visits: how far one estimate is from 30 | a visit | a site |
  |---|---|---|
  | median | 7.9 | 7.1 |
  | 75th percentile | 10.5 | 10.5 |
  | 90th percentile | 12.5 | 14.3 |
  | 95th percentile | 13.8 | 22.2 |
  | mean | 7.8 | 8.4 |
  | root mean square | 8.9 | 11.4 |

  Up to the 75th percentile the pooled miss is no larger. The root mean square error is larger because of the few surveys that miss by a lot. The next sentence, which round 2's fix added, says the pooled estimate is the closer in 61% of surveys, so the paragraph now contradicts itself. With 60 sites the medians are 2.4 and 2.4. The caption does name the root mean square error, but glosses it as "how far one estimate lands from the truth". `units-guards` holds `rmse` only, so it cannot see this. Suggested: call the column "Root mean square error, in species", say in the caption that it weighs large misses most, and write "its largest misses are larger, so its root mean square error is too". This sentence is in a paragraph round 2 changed.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** tests/testthat/test-recovery-bundle.R:728 — the comment says one pooled estimate "is further off in a typical survey". With 15 sites it is the closer in 60.6% of surveys, by the bundle's own `closer`, and its median miss is the smaller (7.1 against 7.9). The assertion under it reads `rmse`. Suggested: "has the larger root mean square error". `research/recovery.md`:2413 ("its error is larger") has the same reach, beside the 61%; "its root mean square error is larger" closes it, and round 2 changed that paragraph.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** research/lessons.md:320-321 — the row "would have failed any test on a missing object". Round 2's fix wrote this. I planted it as described (`history_by_days(x, ui, detected, silent, visit` in `pk_history_build()`): 17 of the 37 blocks of `test-pk_history_build.R` fail, each on `object 'silent' not found`, and 20 pass, as do all 10 of `test-pk_history_matrix.R`. Only a test that asks for visits of a number of days reaches the line. Suggested: "would have failed every test of visits of days on a missing object". The advice stands.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** vignettes/richness.Rmd:918 — "What was not tried?" answers "Four things", and numbers of visits other than 1 and 10 are a fifth. `research/recovery.md`:2415-2416 says so ("other numbers of visits were not run"), and the paragraph round 2 added at :906 rests the gain on the 10 visits. A reader with 3 visits a site finds nothing here that says theirs was not run. The weakest of the four. Suggested: "Five things", with "sites visited any number of times but once or 10".
  - **Rule:** none

No bug, security problem or data loss found. All four are wording; no number is wrong.

## Every sentence written or changed

"Run" means run in a detached worktree at 2e1cff8, since removed. Pages under `man/` are generated: `devtools::document()` changed nothing, so each has its source's verdict.

### Sentences round 2's fix changed

| file:line | first words | verdict | evidence |
|---|---|---|---|
| NEWS.md:9-11 | With 15 sites visited 10 times each | holds | bundle: bias -5.87 and -0.94; standard deviation 6.7 and 11.3 |
| research/lessons.md:319-321 | One row's replacement named | finding 3 | planted and run |
| research/lessons.md:323-325 | `warning()` escapes text | holds | run in a C locale, Latin-1 and UTF-8 names: `warning()` writes `<e8>` or `<U+00E8>`; `abort_chk()` keeps the character of a Latin-1 name only through `records_text()` |
| research/records.md:320 | `pk_history_units()` makes a round | holds | `units_by()`, `units_cut()`; the test of the three units |
| research/recovery.md:2411-2412 | With 15 sites the pooled average | holds | (31.5 - 31.357) / 0.134 = 1.07 errors |
| research/recovery.md:2412-2414 | One pooled estimate is not more accurate | finding 2 on "its error is larger"; the shares hold | `closer` 0.606 and 0.4955 |
| research/recovery.md:2414-2415 | So a site is the unit because | holds | cover 0.956 over 0.9215, 0.905 over 0.775 |
| research/recovery.md:2415-2416 | Both designs make 10 visits | holds | designs' facts |
| test-pk_history_matrix.R:50-51 | whatever order the table is in | holds | all seven rows are in the reorder; test passes |
| richness.Rmd:172 | with a site as the unit the 15 | holds | guard ran in the render |
| richness.Rmd:198-200 | With each site's visits taken together | holds | rendered: 24.2, then 29.1; both comparisons are of the average and the spread |
| richness.Rmd:857 | its interval holds the truth more often | holds of `rmse`, which it guards | bundle |
| richness.Rmd:865 | the same number of sites visited once | holds | facts: 15 sites, 1 visit, same spread |
| richness.Rmd:899 | One estimate is not more accurate | holds by root mean square and mean miss; by the median it is slightly better at 15 sites | table in finding 1 |
| richness.Rmd:899-900 | In both kinds of survey it varies more | holds for the spread and the interval's width; finding 1 for "typical miss" | bundle; refit |
| richness.Rmd:901-902 | it is the closer of the two in | holds | rendered 61%; 95th percentile of the miss 22.2 against 13.8 |
| richness.Rmd:902-904 | more fits fail a check | holds | 0.151 of 0.1835 for sample coverage |
| richness.Rmd:906-907 | Both kinds of survey make | holds | same sites visited once: 15 sites 15.7, 60 sites 24.5; visited 10 times and pooled 29.1 and 31.4 |
| richness.Rmd:907-908 | With 15 sites visited once each | holds | rendered 15.7 |

### Help pages and comments in R/

| file:line | first words | verdict | evidence |
|---|---|---|---|
| pk_fit_richness.R:111 | [pk_history_matrix()] to make `y` | holds | the fit takes the matrix (test at line 167) |
| pk_history_build.R:122 | for several taxa at once | holds | read |
| pk_history_build.R:288-293 | What each survey unit says | holds | `history_state()` read; both callers use it |
| pk_history_build.R:302 | where the unit did not detect it | holds | moved unchanged |
| pk_history_matrix.R:3-5 | Turns a table; A unit is a site | holds | hand table |
| :8-11 | Each `site` of the table; The estimate takes | holds | row by row agreement with the pooled history |
| :13-20 | To have another unit; `by`; `cuts`; `by = "visit"` | holds | `pk_history_units()` read: a table with `place` is refused |
| :22 | Units of several rounds | holds | by the definition above it |
| :24-26 | A site visited more often | holds | no design has unequal effort |
| :29-32 | The table holds each taxon; List; A genus | holds | the example bundle holds `Setup_Pickup` |
| :34-35 | A name in no row; It adds nothing | holds | run: two rows of zeros leave estimates, checks and counts identical |
| :38-41 | A cell is 1; The estimate has no place | holds | rows `matrix-unknown-*` go red |
| :43-46 | Leave the taxon out; `drop_unknown`; Those sites | holds | test of the unknown cell |
| :49-54 | the three `@param` | holds | tests of names, the check and the flag |
| :56-58 | An integer matrix; A site that detected none; A table with no rows | holds | tests; `drop_unknown` leaves sites out, as its own entry says |
| :60-61 | see also | holds | read |
| :64-73, :87 | the examples' comments | holds | run: 7 places, `Setup_Pickup`, 8 visits; 15 of 20 species seen, 2 stations with nothing |
| :107-108 | a name the table never holds | holds | row `matrix-unseen-unknown` goes red |
| :111, :132 and between | the two warnings and two refusals | holds | tests read each |
| :138-139 | The taxa asked for | holds | test in both locales |
| :144 | bytes that are not valid text | holds | row `matrix-name-bytes` goes red |
| pk_history_units.R:60 | see also | holds | read |
| pk_sim_richness.R:52-53 | [pk_history_matrix()] for a matrix | holds | the simulator has a column for each visit |

### Scripts, log README, CLAUDE.md, NEWS

| file:line | first words | verdict | evidence |
|---|---|---|---|
| CLAUDE.md:114-115 | and `pk_history_matrix()`; All four are listed | holds | `records_steps` has the four |
| NEWS.md:3-7 | New `pk_history_matrix()`; A unit is; A table in which | holds | as the help page |
| NEWS.md:8-9 | The article on richness measures | holds | the article's table |
| richness_units.R:1-13 | What the richness estimate gives; The two designs | holds | code read; refit at the seed gives the bundle |
| :15-17 | The visits are pooled by arithmetic | holds | `rowsum()`; the named test exists and passes |
| :19-21 | Each survey's own sample coverage | holds | code; the `stopifnot()` against the simulator's coverage |
| :23-27 | It stops where; It prints | holds | code |
| :29-32 | Writes inst/vignette-data | holds | `bundle` list read |
| :34-36 | It loads the source tree | holds | code |
| :48, :65, :69, :82, :93, :115, :151 | comments in the code | holds | read against the line under each |
| richness_units/README.md:1-22 | What produced these; The question; The filename; Why; Naming | holds | each number of the recovery table was found in the log by eye |
| runs_compare.R:12-13 | it, and for the two multi-scale | holds | `keys` read |
| runs_list.tsv:12 | units | holds | paths and names match the script and bundle |
| recovery_mutate.R:34-35 | the calendar's and the matrix's rows | holds | order of the list |
| recovery_mutate.R | `what` of the 27 matrix rows and 2 re-pointed history rows | holds | all 29 run: each source found once, each goes red, none on a missing object |
| recovery_mutate.R | `what` of the 4 `records-steps-*` rows and `rich-units-facts` | holds by reading | their tests are in a recovery file, not run |

### Research files

| file:line | first words | verdict | evidence |
|---|---|---|---|
| lessons.md:3 | header | holds | #59 added |
| lessons.md:227-230 | An average closer; Pooling; The plan's first draft; report | holds | bundle; `review-plan.md` item 2 |
| lessons.md:321-322 | After a lift, check | holds | advice |
| records.md:3 | header | holds | read |
| records.md:163-171 | Against the first-user repo's own; Four differences; The whole province | holds | same facts as the text it replaces |
| records.md:229 | No source above needed | holds | unchanged claim |
| records.md:243-245 | It moves with; Nouvellet; Dropped | holds | same claim and quote as before |
| records.md:263, :282 | the means; Not corrected | holds | cuts only; the stop on an `NA` offset is under "The cameras' clock" |
| records.md:315-316 | Verified, Produced by | holds | read |
| records.md:318-319 | A column is a site | holds | as the help page |
| records.md:321-323 | An unknown cell; On electrofishing passes | holds | line 155 of the same file |
| records.md:324-326 | Rows are the taxa; The table holds text; A name in no row | holds | row `matrix-unseen-unknown` |
| recovery.md:13, :24, :29 | header additions | holds | paths exist |
| recovery.md:2398-2402 | Those count each visit; fits 2,000; The truth is 30 | holds | log |
| recovery.md:2404-2409 | the table | holds | log |
| recovery.md:2416-2417 | Units of unequal effort | holds | designs' facts |

### Tests

| file:line | first words | verdict | evidence |
|---|---|---|---|
| helper-records.R:109-113 | A many-species survey | holds | code read |
| test-pk_history_matrix.R:1-3 | Each site's state | holds | code read |
| :11-12 | A table drawn at random | holds of sites, not of visits | 20 tables drawn: 71% of sites and 46% of visits have a no-taxon row, 9% of those `NA`. "most" is ambiguous; no assertion rests on it |
| :31-38, :62-85, :102, :114, :162, :167, :182, :206 | comments beside a row or an assertion | holds | file run: 10 blocks, 82 expectations, none failed or skipped |
| test-recovery-bundle.R:655-658 | What repeat visits to a site give | holds | blocks read |
| :678, :694, :703, :709 | every design; derived columns; one survey; the recovery run | holds | assertions read |
| :715-716, :724, :730 | What the article says; with many; more pooled fits | holds | bundle |
| :728 | one pooled estimate varies more | finding 2 | bundle; refit |

### Article, the rest

| file:line | first words | verdict | evidence |
|---|---|---|---|
| richness.Rmd:16-17 | the setup comment | holds | three bundles read |
| :96-97 | the kinds of survey that visit sites again | holds | guard ran |
| :255-260 | A unit is one piece; In the data; The estimate; Repeat visits | holds | as the help page |
| :341-342 | `pk_history_matrix()` makes it | holds | as the help page |
| :831-833 | The two kinds of survey; The estimate takes units | holds | line 316 says why |
| :833-844 | With 60 sites; 23.3 of the 30; The same number; Visiting again; The coverage estimate | holds | rendered: 23.3, 24.2, 30.1, 1.3 points |
| :854, :861 | guard comments | holds | bundle |
| :871-872 | Taking each site's visits; The table below | holds | read |
| :883, :888-891 | column head and caption | finding 1 on "typical miss"; the rest holds | rendered; 24.1 against 24.2 |
| :896-899 | With 15 sites the average; With 60 | holds | 30.2 and 31.4 |
| :918-922 | Four things; No survey; None; And every community | finding 4 on the count; the rest holds | spreads have 30, 62, 30 and 30 species |
| :936-937 | The simulation results were built on | holds | rendered "2026-12-02 and 2026-12-26", the three bundles' dates |

Run: a render of the article (every guard passed), `test-pk_history_matrix.R`, `test-pk_history_build.R` (37 blocks, 394 expectations) and `test-references.R` (7 blocks, 295), none failed or skipped. Not run: the full suite, the recovery test files, `lintr`, `R CMD check`.
