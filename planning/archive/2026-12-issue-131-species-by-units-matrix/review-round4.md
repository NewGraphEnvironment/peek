# Code-check round 4, branch 131-backlog-move-14-the-species-by-units-mat at d985b3a

The enumeration round. Reviewed at d985b3a. The refit, the render and the planted defect ran at its parent, d52ae7e. `git diff d52ae7e d985b3a` touches `R/pk_history_build.R` and its `.Rd` only, and rewraps one `@seealso` line: with white space and the roxygen marker set aside, both files hold the same words in the same order at both commits. Neither file is in the richness digest.

## Checklist read

- `code-check-python.md`: in full. No Python in the diff.
- `code-check.md`: the prose of all 14 H3 under "Mechanisms", table rows and evidence blocks skipped. The other H3 not read.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: 0 headings read. Rounds 1 to 3 read those the diff calls for, and no claim here turned on one.

index, diff and changed files read from file. The index was read as its copy in the project instructions, plus its first lines from the file.

## Findings

Three, all wording. No bug, security problem or data loss, and no number is wrong.

- **[severity: fragile]** vignettes/richness.Rmd:841-842: "Visiting again finds the species that are there and tells nothing of the species that are somewhere else." This is true with each visit as a unit, and the branch's new paragraph at :908 contradicts it with a site as the unit: "it is those visits that bring the average close". With 15 sites, 23.3 of the 30 species are expected at the sites. The estimates average 15.7 with one visit to each, and 29.1 with ten visits taken together, so the added visits do inform the estimate of the species that are elsewhere. What a further visit cannot do is detect them. The branch rewrapped this sentence and did not write it. Suggested: "Visiting again finds more of the species that are there, and never one that is somewhere else."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** research/lessons.md:321-322: the row "would have failed every test of visits of days on a missing object". d52ae7e wrote this, on round 3's suggestion, and that suggestion was too wide. Planted again: 17 of the 37 blocks of `test-pk_history_build.R` go red, all 17 on `object 'silent' not found`. Two blocks that build a history of days and read its cells stay green: "a detection with no time is placed only where its unit holds one visit" and "one name spelled in Latin-1 and in UTF-8 sorts in one place, whichever comes first". The object is an argument that is only evaluated where some unit did not detect the taxon. The blocks that only refuse such visits stay green too. Suggested: "would have failed 17 tests on a missing object".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** research/recovery.md:2290-2291: "what repeat visits cost shows only with few sites", and the title at tests/testthat/test-recovery-richness.R:116, "repeat visits cost nothing with many sites". Both are true of the average and not of the interval. In the recovery bundle the interval holds the truth in 0.922 of surveys at 60 sites by 10 visits, against 0.9485 at 600 sites visited once: 3.4 Monte Carlo errors apart. The branch's new table shows the same cost at 60 sites, 0.9215 by visit and 0.9560 by site. Both sentences are on main and outside this diff. They are here because the new table, 115 lines below the first, now contradicts them. The least weighty of the three. Suggested: "what repeat visits cost the average shows only with few sites", and the title likewise.
  - **Rule:** code-check.md "A proxy is not the property"

## Contradictions across files

Read against each other: the article, NEWS, `recovery.md`, `records.md`, `lessons.md`, the help pages, the script, the tests' comments and both log READMEs. Findings 1 and 3 are the only two pairs that disagree. The average, spread, root mean square error, share closer, interval, width and flags are stated alike wherever they appear. "Not measured" is said of unequal effort in the help page, `recovery.md` (twice) and the article, and of other numbers of visits in `recovery.md` and the article.

## What d52ae7e changed in guards and logs

- `units-guards`, reworded comment: each clause has a comparison beside it (`cover`, `width`, `sd`, `rmse`, `closer` over 0.55 at 15 sites). It ran in a render, as did every other guard.
- "the larger error comes from the large misses" (article :903, and `lessons.md`:230 in other words) has no guard, and the bundle cannot give it one. The refit supports it. At 15 sites the mean square errors differ by 49.4, the top tenth of the misses gives 54.0 of that, and the other nine tenths together favour the pooled form. Without the largest tenth of each, the root mean square errors are 7.72 by visit and 7.39 by site.
- `data-guards`, new line: every design has 1 or 10 visits. It reads the 13 designs. The range run is one visit a site, so the sentence holds for that too.
- test-recovery-bundle.R:728, reworded comment: the assertion under it reads `sd`, `rmse` and `width`.
- recovery_run/README.md, new paragraph: true of the log. The table's rows, sourced, give 71, 26 and 16 for the three files and one for the designs, and the log's 114 ids are the same set. Commit, workers, cores and 2 minutes 17 seconds match. The 73 tests listed are of six files that those rows name, and none of the 12 tests the branch added is among them.

## The set, and how it was taken

A script read 167 tracked files at d985b3a (R, Rmd, md, sh, tsv, yml, bib and DESCRIPTION; not `planning/`, `.txt` logs or the generated `man/`). It joined wrapped lines, comments and long strings into sentences, and kept:

- every sentence on a line d52ae7e added or changed;
- every sentence that speaks of visits, pooling, repeat or unequal visits, or the same sites, where it is in a richness file, in the richness section of `recovery.md`, on a line the branch changed, or names richness or independence.

That gives **206 sentences: 31 from d52ae7e, 87 from the rest of the branch, 88 on main.** 122 make a claim in scope and have a row each. The other 84 matched on a word and say nothing of what the unit does to the estimate. They are listed below the table, and none was found false when read. A first pass gave 143, and was widened when it missed two passages found by eye.

Its limits: a sentence that says none of those words is not seen, and a table row counts as one or more sentences. A sentence split at an inline value can be cut short in "first words".

"Refit" is the script's 2,000 surveys of each design from its seed. The means, root mean square errors and shares closer equal the bundle's.

| how far one estimate is from 30 | 60 x 10, a visit | 60 x 10, a site | 15 x 10, a visit | 15 x 10, a site |
|---|---|---|---|---|
| median | 2.4 | 2.4 | 7.9 | 7.1 |
| 75th percentile | 4.0 | 4.2 | 10.5 | 10.5 |
| 90th percentile | 6.2 | 7.9 | 12.5 | 14.3 |
| 95th percentile | 9.5 | 12.3 | 13.8 | 22.2 |
| root mean square | 4.7 | 6.1 | 8.9 | 11.4 |

| file:line | first words | speaks of | evidence | verdict | from |
|---|---|---|---|---|---|
| NEWS.md:4 | A unit is a site with all its | what a unit is | help page, code | holds | branch |
| NEWS.md:8 | The article on richness measures what that choice | the article's table | rendered | holds | branch |
| NEWS.md:9 | With 15 sites visited 10 times each, the | average and spread; 15 x 10 | bias -5.87 and -0.94; sd 6.7 and 11.3 | holds | branch |
| R/pk_fit_richness.R:24 | Repeat visits to the same sites are not | a species absent from every site visited | simulator: `held` drawn once a site | holds | main |
| R/pk_history_build.R:122 | @seealso [pk_history_matrix()] for several taxa at once, a | pointer | d985b3a rewraps it: same words | holds | branch |
| R/pk_history_matrix.R:8 | Each `site` of the table is one unit, | pooling rule | `history_state()`, `history_fill()` read; test of the pooled matrix run | holds | branch |
| R/pk_history_matrix.R:9 | The estimate takes units as independent, and repeat | independence; survey size | 600 against 60 units, 150 against 15 | holds | branch |
| R/pk_history_matrix.R:18 | \item `by = "visit"`: each visit a unit | `by = "visit"` | `pk_history_units()` refuses a table it has made | holds | branch |
| R/pk_history_matrix.R:18 | It must be the first step, since `pk_history_units()` | `by = "visit"` | `pk_history_units()` refuses a table it has made | holds | branch |
| R/pk_history_matrix.R:24 | A site visited more often, or for longer, | unequal effort; not measured | designs' facts: every design has equal visits | holds | branch |
| R/pk_history_matrix.R:24 | The matrix does not say which those are, | unequal effort; not measured | designs' facts: every design has equal visits | holds | branch |
| R/pk_history_matrix.R:69 | # each visit a unit, which the estimate | `by = "visit"` | example, read | holds | branch |
| R/pk_sim_richness.R:8 | A survey has `n_site` sites, each visited `n_visit` | a unit is a visit | code read | holds | main |
| R/pk_sim_richness.R:11 | With one visit to each site every unit | one visit a site | code read | holds | main |
| R/pk_sim_richness.R:14 | With several visits to a site its units | visits share the site's species | code read | holds | main |
| R/pk_sim_richness.R:52 | @seealso [pk_fit_richness()], and [pk_history_matrix()] for a matrix from | columns are sites, not visits | code read | holds | branch |
| R/pk_sim_richness.R:68 | # the same sites visited five times each: | absent from every site | code read | holds | main |
| R/recovery-richness.R:33 | A share is split evenly between presence and | the split of a share | code read | holds | main |
| R/recovery-richness.R:35 | With one visit a site, it is detected | one visit a site | psi * p = share | holds | main |
| R/recovery-richness.R:125 | "Standard" is a rule, read on a design's | the rule | read | holds | main |
| data-raw/logs/recovery_run/README.md:198 | `20261226_i131_recovery_mutate_matrix.txt` is 114 rows, run by id: every | which rows were run | the table's rows sourced: 71 + 26 + 16 name the three files, and 1; the same 114 ids in the log | holds | last |
| data-raw/logs/recovery_run/README.md:200 | At `2e1cff8`, with 8 workers on 16 cores, | the run | log: commit, 8 of 16 cores, 114 noticed, 16:07:11 to 16:09:28 | holds | last |
| data-raw/logs/recovery_run/README.md:201 | The tests it lists as turned red by | the list of 73 tests | all six files match a `tests` pattern of the 114 rows; none of the 12 tests the branch added is on it | holds | last |
| data-raw/logs/richness_range/README.md:6 | `data-raw/richness_range.R` simulates 2,000 surveys of each of four | one visit a site | its script | holds | main |
| data-raw/logs/richness_units/README.md:1 | # Repeat visits: a visit as the unit, | title | log and script read | holds | branch |
| data-raw/logs/richness_units/README.md:3 | Logs of what `pk_fit_richness()` gives where the same | both forms | log and script read | holds | branch |
| data-raw/logs/richness_units/README.md:6 | `data-raw/richness_units.R` simulates 2,000 surveys of each of the | 60 and 15 sites x 10; 2,000 surveys | log and script read | holds | branch |
| data-raw/logs/richness_units/README.md:8 | It prints, for each design and form, the | what is printed | log and script read | holds | branch |
| data-raw/logs/richness_units/README.md:14 | What `pk_history_matrix()` making each site one unit does | the question | log and script read | holds | branch |
| data-raw/recovery_mutate.R:7832 | the few sites visited again made 16, where | 15 sites, not 16 | designs' facts; row noticed in the log | holds | branch |
| data-raw/richness_units.R:1 | What the richness estimate gives where sites are | both forms | code read | holds | branch |
| data-raw/richness_units.R:8 | The estimate takes units as independent, and visits | independence | simulator read | holds | branch |
| data-raw/richness_units.R:9 | The two designs of the recovery run that | 2 designs, one seed, same surveys | refit from the seed gives the bundle's means, rmse and `closer` | holds | branch |
| data-raw/richness_units.R:15 | The visits are pooled by arithmetic on the | pooled by arithmetic | `rowsum()`; the named test run, passes | holds | branch |
| data-raw/richness_units.R:20 | A visit detects a species with probability psi | expected detections of a unit | algebra; the script's own `stopifnot()` | holds | branch |
| data-raw/richness_units.R:23 | It stops where the two forms of a | species observed | bundle: equal in both forms | holds | branch |
| data-raw/richness_units.R:24 | It prints its visits-as-units means beside those of | against the recovery run | log: -0.46 and -0.37 errors apart | holds | branch |
| data-raw/richness_units.R:82 | The rows of one design: each visit a | code | read | holds | branch |
| data-raw/richness_units.R:91 | observed other species once its visits were pooled | code | read | holds | branch |
| data-raw/richness_units.R:93 | the visit form's own coverage is the simulator's, | code | read | holds | branch |
| data-raw/richness_units.R:144 | \neach design with a visit as the unit | print heading | log | holds | branch |
| data-raw/richness_units.R:158 | \na visit as the unit, here and in | print heading | log | holds | branch |
| research/lessons.md:227 | Pooling a site's visits moved the average at | average and root mean square error; 15 x 10 | 24.13, 29.06, 8.94, 11.38 | holds | last |
| research/lessons.md:229 | The plan's first draft read only the average; | advice | the plan's own claim was checked in round 3 | holds | last |
| research/lessons.md:230 | Nor is that error a typical miss: the | share closer; large misses; 15 x 10 | `closer` 0.606; refit: the top tenth of the misses gives 54.0 of the 49.4 by which the mean square errors differ, and without it the pooled error is the smaller (7.39 against 7.72) | holds | last |
| research/lessons.md:320 | One row's replacement named a variable the lift | tests of visits of days | planted and run | **finding 2** | last |
| research/lessons.md:322 | After a lift, check that each replacement names | advice | n/a | holds | last |
| research/records.md:315 | `pk_history_matrix()` and `data-raw/richness_units.R` (`recovery.md`, "Repeat visits", has its | pointer | section exists | holds | branch |
| research/records.md:318 | - A column is a site, its visits | pooling rule | as the help page | holds | branch |
| research/records.md:319 | The richness estimate takes units as independent, and | independence | simulator read | holds | branch |
| research/records.md:320 | `pk_history_units()` makes a round, a season or a | units | `pk_history_units()` read | holds | branch |
| research/recovery.md:2159 | The simulator, `pk_sim_richness()`, draws which sites hold each | a unit is a visit | code read | holds | main |
| research/recovery.md:2160 | With one visit a site the units are | one visit a site | code read | holds | main |
| research/recovery.md:2162 | With several visits a site they are not. | several visits a site | code read | holds | main |
| research/recovery.md:2217 | So the range of sizes was chosen by | range run | range bundle's facts | holds | main |
| research/recovery.md:2284 | The rule for a standard design (`recovery_rule_richness`): the | the rule | code read | holds | main |
| research/recovery.md:2287 | A share is split evenly between presence at | the split | code read | holds | main |
| research/recovery.md:2288 | The designs were fixed after that run and | when designs were fixed | not checked: history | holds | main |
| research/recovery.md:2290 | `repeat_visits`, 60 sites visited 10 times, met the | what repeat visits cost; 60 x 10 | interval 0.922 against 0.9485 | **finding 3** | main |
| research/recovery.md:2294 | The rule first written at the gate was | the first rule | not checked: history | holds | main |
| research/recovery.md:2392 | Repeat visits. | 60 x 10, by visit | bias 0.320 (1.07%), interval 0.922 | holds | main |
| research/recovery.md:2392 | 60 sites visited 10 times each meet the | 60 x 10, by visit | bias 0.320 (1.07%), interval 0.922 | holds | main |
| research/recovery.md:2393 | 15 sites visited 10 times each do not: | 15 x 10, by visit | mean 24.20, interval 0.7715, table: flagged 0.076 | holds | main |
| research/recovery.md:2398 | Those count each visit as a unit, as | both forms | code read | holds | branch |
| research/recovery.md:2398 | `pk_history_matrix()` (#59) makes each site one unit, its | both forms | code read | holds | branch |
| research/recovery.md:2406 | `repeat_visits` a visit | 60 x 10, both rows | bundle `units_richness.rds`, every cell | holds | branch |
| research/recovery.md:2408 | `repeat_few` a visit | 15 x 10, both rows | bundle `units_richness.rds`, every cell | holds | branch |
| research/recovery.md:2411 | With 15 sites the pooled average is much | average; both | (31.5 - 31.357) / 0.134 = 1.07 errors | holds | last |
| research/recovery.md:2412 | The pooled estimates have the larger root mean | rmse, share closer, large misses; both | rmse 4.74 and 6.14, 8.94 and 11.38; 0.606 and 0.4955; refit: 95th percentile of the miss 9.5 and 12.3, 13.8 and 22.2 | holds | last |
| research/recovery.md:2414 | So a site is the unit because the | interval; both | 0.9215 and 0.9560, 0.7750 and 0.9050 | holds | last |
| research/recovery.md:2416 | Both designs make 10 visits a site; other | 10 visits only | designs' facts | holds | last |
| research/recovery.md:2417 | Units of unequal effort, such as sites visited | unequal effort | designs' facts | holds | last |
| research/recovery.md:2608 | No community here has five species or five | what was not simulated | designs' facts | holds | main |
| tests/testthat/test-recovery-bundle.R:655 | What repeat visits to a site give with | the bundle | read | holds | branch |
| tests/testthat/test-recovery-bundle.R:670 | the units bundle is of the two designs | both designs | designs' facts | holds | branch |
| tests/testthat/test-recovery-bundle.R:678 | every design of the recovery run that visits | designs with more than one visit | designs' facts | holds | branch |
| tests/testthat/test-recovery-bundle.R:709 | the recovery run counted each visit as a | by visit | log | holds | branch |
| tests/testthat/test-recovery-bundle.R:715 | With few sites the pooled average is much | average and interval; `repeat_few` | bundle `units_richness.rds` | holds | branch |
| tests/testthat/test-recovery-bundle.R:728 | pooled estimates vary more, with a larger root | sd, rmse, width; both | assertion under it reads those three columns, and all four pairs agree | holds | last |
| tests/testthat/test-recovery-bundle.R:730 | more pooled fits are flagged with few sites, | flagged; both | 0.063 and 0.1835, 0.036 and 0.0135 | holds | branch |
| tests/testthat/test-recovery-richness.R:3 | The range that makes a design standard was | when designs were fixed | not checked: history | holds | main |
| tests/testthat/test-recovery-richness.R:116 | repeat visits cost nothing with many sites, and | cost of repeat visits; 60 x 10 | interval 0.922 against 0.9485 | **finding 3**, same words | main |
| tests/testthat/test-recovery-richness.R:118 | 60 sites, 10 visits each: | 60 x 10 | not run: a recovery test | holds | main |
| tests/testthat/test-recovery-richness.R:130 | 15 sites, 10 visits each: | 15 x 10 | not run: a recovery test | holds | main |
| vignettes/richness.Rmd:96 | the kinds of survey that visit sites again, | both forms | guard ran | holds | branch |
| vignettes/richness.Rmd:165 | a longer tail: short at 250 units , | average; 60 and 15 x 10 | bias 0.32 and -5.80; the guard beside it reads the average only, which is what it says | holds | main |
| vignettes/richness.Rmd:172 | with a site as the unit the 15 | average and spread; 15 x 10 | guard ran | holds | branch |
| vignettes/richness.Rmd:197 | Where the same `f$repeat_few$sites` sites are visited | average; 15 x 10, by visit | rendered 24.2 | holds | branch |
| vignettes/richness.Rmd:199 | With each site's visits taken together as one | average and spread; 15 x 10, by site | rendered 29.1; sd 11.3 and 6.7 | holds | branch |
| vignettes/richness.Rmd:255 | In the data `pk_history_matrix()` makes from a survey's | what a unit is | as the help page | holds | branch |
| vignettes/richness.Rmd:259 | Repeat visits to one site are not, so | independence | as the help page | holds | branch |
| vignettes/richness.Rmd:317 | Repeat visits to one site are not such | absent from every site | simulator read | holds | main |
| vignettes/richness.Rmd:831 | The same sites visited again. | by visit | code read | holds | branch |
| vignettes/richness.Rmd:831 | The two kinds of survey in the table | by visit | code read | holds | branch |
| vignettes/richness.Rmd:832 | The estimate takes units to be independent, and | independence | line 317 says why | holds | branch |
| vignettes/richness.Rmd:833 | With `f$repeat_visits$sites` sites visited `f$repeat_visits$visits` times | close as 600 sites once | average 30.3 and 31.0; my own 2,000 surveys of `six_hundred`: rmse 4.78 against 4.74 | holds | branch |
| vignettes/richness.Rmd:836 | With `f$repeat_few$sites` sites it is not. | 15 x 10 | 24.2 | holds | branch |
| vignettes/richness.Rmd:839 | The same number of units at sites of | 150 sites once | rendered 30.1 | holds | branch |
| vignettes/richness.Rmd:841 | Visiting again finds the species that are there | what another visit tells | 15.7, 24.1 and 29.1 at 15 sites | **finding 1** | branch |
| vignettes/richness.Rmd:842 | The coverage estimate runs `sprintf("%.1f", 100 row("repeat_few", | sample coverage | rendered 1.3; largest of the 13 | holds | branch |
| vignettes/richness.Rmd:854 | with 15 sites the pooled average is much | guard: average | ran | holds | branch |
| vignettes/richness.Rmd:857 | its interval holds the truth more often, and | guard: interval, spread, rmse, closer | ran; each clause has its own comparison | holds | last |
| vignettes/richness.Rmd:866 | the same number of sites visited once each, | guard: 15 sites once | ran | holds | branch |
| vignettes/richness.Rmd:872 | Taking each site's visits together makes each site | pooling | test run | holds | branch |
| vignettes/richness.Rmd:889 | The two kinds of survey that visit sites | caption: 2,000 each, both ways | script | holds | last |
| vignettes/richness.Rmd:890 | The truth is species. | caption: truth; root mean square error | 30; squares weigh large misses most | holds | last |
| vignettes/richness.Rmd:890 | The root mean square error sums up how | caption: truth; root mean square error | 30; squares weigh large misses most | holds | last |
| vignettes/richness.Rmd:891 | The width is the median, in species. | caption: median width | script: `median()` | holds | last |
| vignettes/richness.Rmd:892 | These surveys were drawn apart from those in | caption: drawn apart | two seeds | holds | last |
| vignettes/richness.Rmd:898 | With `f$repeat_few$sites` sites the average is much | average and interval; 15 x 10 | 24.1 and 29.1; 0.775 and 0.905 | holds | branch |
| vignettes/richness.Rmd:899 | With `f$repeat_visits$sites` sites the average is a | average; 60 x 10 | 30.2 and 31.4 | holds | last |
| vignettes/richness.Rmd:901 | In both kinds of survey the estimates vary | spread, rmse, width; both | sd, rmse and median width of both; refit: mean width and quartile range agree | holds | last |
| vignettes/richness.Rmd:902 | With `f$repeat_few$sites` sites the estimate with a | share closer; large misses; 15 x 10 | 0.606; refit as for the lesson | holds | last |
| vignettes/richness.Rmd:905 | With `f$repeat_few$sites` sites more fits fail a | flagged; 15 x 10 | 0.151 of 0.1835 | holds | last |
| vignettes/richness.Rmd:908 | Both kinds of survey make `ways$visits[1]` visits | average; both | same sites visited once: 15.7 and 24.5; ten times and pooled: 29.1 and 31.4 | holds | branch |
| vignettes/richness.Rmd:909 | With `f$few_units$sites` sites visited once each, a | 15 sites once | rendered 15.7 | holds | branch |
| vignettes/richness.Rmd:920 | Five things. | the count, and unequal units | five listed; designs' facts | holds | last |
| vignettes/richness.Rmd:920 | No survey here has units of different sizes, | the count, and unequal units | five listed; designs' facts | holds | last |
| vignettes/richness.Rmd:921 | None has species mistaken for one another. | species told apart | simulator has no such error | holds | last |
| vignettes/richness.Rmd:922 | None has a community that changes while the | closed community; 1 or 10 visits | facts; the new guard ran; the range run is one visit a site | holds | last |
| vignettes/richness.Rmd:922 | None visits each site a number of times | closed community; 1 or 10 visits | facts; the new guard ran; the range run is one visit a site | holds | last |
| vignettes/richness.Rmd:923 | And every community has 30 or 62 species: | community sizes | spreads: 30, 62, 30, 30 | holds | last |

### Matched, and making no claim in scope (84)

`CLAUDE.md`: 105; `NEWS.md`: 105; `R/pk_diag_gof.R`: 6; `R/pk_fit_occupancy.R`: 9; `R/pk_fit_richness.R`: 94; `R/pk_history_matrix.R`: 72; `R/pk_sim_richness.R`: 9, 25, 29, 34, 95, 105; `R/recovery-richness.R`: 148, 195; `data-raw/bayesian_alignment_check.R`: 167; `data-raw/recovery_mutate.R`: 31, 4622, 7552, 7555, 7601; `data-raw/richness_range.R`: 75; `research/bayesian_alignment.md`: 154, 414, 468; `research/boundary.md`: 27; `research/lessons.md`: 231; `research/records.md`: 3, 166, 171; `research/recovery.md`: 12, 14, 2322, 2323, 2324, 2325, 2326, 2327, 2328, 2329, 2330, 2331, 2332, 2333, 2334, 2356, 2357, 2358, 2359, 2434, 2435, 2543; `research/references.md`: 43; `tests/testthat/helper-records.R`: 109; `tests/testthat/test-pk_history_matrix.R`: 1, 11, 31, 34, 64, 67, 90, 129, 149, 162, 184; `tests/testthat/test-pk_sim_richness.R`: 16, 20, 35, 42, 46, 50; `tests/testthat/test-recovery-richness-designs.R`: 60, 69, 77, 89, 207, 259, 261, 274; `vignettes/occupancy.Rmd`: 279; `vignettes/richness.bib`: 3

Run: the refit, 2,000 surveys of `six_hundred`, a render of the article, the planted defect against four test files, `test-pk_history_matrix.R` (10 blocks, 82 expectations) and `test-references.R` (7 blocks, 295), none failed or skipped in the last two. Not run: the full suite, the recovery test files, `lintr`, `R CMD check`. Verdicts marked "not checked: history" or "not run" rest on reading alone.
