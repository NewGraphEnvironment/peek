## Checklist read

Round 4 of `/code-check branch` on `14-richness-and-coverage-that-show-they-rec`, and narrow:
one commit, `eca0dd1` ("Code review round 3 for #14"), read as `git diff 220dc5d..eca0dd1`
with `planning/active/review-round3.md` in full and the brief in full. Read by a reviewer with
no prior context. Everything run was run in a detached worktree of `eca0dd1` under `/tmp`
(R 4.5.2, iNEXT 3.0.2, Apple M1 Max), with planted defects in `rsync` copies of that worktree;
all of it is removed. Nothing in this checkout was edited or run but this file. The checkout
moved from `eca0dd1` to `da7e95b` while this was read (`115ab9c`, the logged runs and
`research/recovery.md`; `da7e95b`, progress). Every line number below is of `eca0dd1`, but
those of `research/recovery.md`, which are of `da7e95b`.

- `code-check-python.md`: in full (9 headings). The commit holds no Python; nothing applies.
- `code-check-r.md` (130 headings): 8 read, 122 not read. Read: "`tolerance` in testthat is
  RELATIVE, so it pins a published figure far more loosely than it looks" (to 4,500 of its
  5,201 bytes); "Moving prose into a code chunk hides it from tools that scan the document";
  "A duplicate knitr chunk label fails the build, and reading the diff will not find it";
  "`sub()` takes one replacement, not one per element"; "`[[` on a named ATOMIC vector with an
  absent key is an error, not `NULL`"; "`$` on a list partial-matches, so a longer sibling key
  answers for a missing one"; "`\<` and `\>` are word boundaries in R's default regex, not
  escaped `<` and `>`"; "`vapply(..., USE.NAMES = FALSE)` strips ALL dimnames, row names
  included".
- `code-check-shell.md` (73 headings): none read. The commit holds no shell.
- `code-check-spatial.md` (96 headings): none read. The commit uses no spatial tool.
- `code-check.md` (38 headings): 17 read, 21 not read. The prose of all 14 under
  `## Mechanisms` (table rows skipped), and in full "Documentation Staleness", "An assertion
  that matches an interpolated value cannot see the claim around it" and "A pluralisation
  marker takes the quantity of whatever was substituted last". None of `## Security` or
  `## Spreadsheets and PDFs`.

## Findings

Two, both in sentences this commit wrote to close a round 3 finding, and both of the kind
rounds 2 and 3 found: the fix is right for the case it was written on and wrong one member
over. Neither is a wrong number from a fit or a script. Every other row of the table below
holds (37 rows, 35 hold, 3 of those loosely).

To read the article against numbers, `Rscript data-raw/recovery_run.R richness` was run in the
review copy (2,000 surveys a design, under 3 minutes, every standard design meets the bar; its
rows in the three CSVs are the same bytes as the richness rows `115ab9c` committed), the copy
installed to a scratch library, and `vignettes/richness.Rmd` rendered from that install: it
builds, and every `stopifnot()` holds. "The logged run" below is that run.

- **[severity: fragile]** `vignettes/richness.Rmd:717-718`, with its bound and guard at
  `:678-685` — round 3's second finding again, at the size its fix brought in. The page now
  prints "the fit reports the estimate, which lands within 0.1 percentage points of the
  surveys' own coverage on average at every size". The bound is the largest gap of the range
  run's eight sizes and of the logged run's seven designs of the camera spread with one visit
  (`same_community`), rounded up to a tenth. One of the seven is `few_units`, 15 units, and it
  sets the bound with a Monte Carlo error larger than the bound it prints:

  ```
         design   gap, points   Monte Carlo error, points
    six_hundred      -0.0008        0.0050
       thousand      +0.0072        0.0025
   two_thousand      +0.0036        0.0007
          sixty      +0.0411        0.0439
      one_fifty      +0.0447        0.0218
   four_hundred      -0.0091        0.0081
      few_units      +0.0756        0.1524    gap_bound = ceiling(0.756) / 10 = 0.1
  the range run's largest: 0.0246 at 100 units (0.0281)
  ```

  The same design from eight other seeds, 2,000 surveys each, with the simulator and the fit
  of `eca0dd1` (`richness_survey(camera, n_site = 15)`, the estimate less
  `attr(y, "truth")$coverage`):

  ```
  seed 1: mean gap -0.0488 points, Monte Carlo error 0.1526; the article would print 0.1
  seed 2: mean gap -0.1406 points, Monte Carlo error 0.1557; the article would print 0.2
  seed 3: mean gap -0.1684 points, Monte Carlo error 0.1556; the article would print 0.2
  seed 4: mean gap -0.1505 points, Monte Carlo error 0.1519; the article would print 0.2
  seed 5: mean gap -0.0161 points, Monte Carlo error 0.1509; the article would print 0.1
  seed 6: mean gap +0.1037 points, Monte Carlo error 0.1554; the article would print 0.2
  seed 7: mean gap +0.0982 points, Monte Carlo error 0.1545; the article would print 0.1
  seed 8: mean gap -0.0664 points, Monte Carlo error 0.1529; the article would print 0.1
  ```

  So at 15 units "within 0.1" is this seed's draw: four seeds of eight print 0.2. Round 3's
  words for the 0.02 apply to the 0.1 at this size: "the figure is finer than the run can
  resolve". The guard that holds the printed value, `gap_bound <= 0.2`, sits 0.8 of a Monte
  Carlo error above what it measured (0.0756 against 0.2, error 0.1524; seed 3 is at 0.17).
  The logged run's seed is fixed, so the page prints 0.1 today and will until a change under
  `R/` moves the random stream; then the build prints 0.2 or stops at this guard, for a reason
  that is not the change. CLAUDE.md has the rule from #13: "Assert a hard case well inside
  what it measured."

  At 60 units and more every gap in both runs is under 0.05 points with an error under 0.05.
  What the two runs support is either the sentence with its sizes named ("from 60 units"), or
  a bound that carries the error (the largest of gap plus twice its error is 0.38 points, at
  15 units), with the guard on that number.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `NEWS.md:16` — round 3's first finding had two halves, "no check
  sees it" and "with fewer units ... it runs low", which held at 15 and 60 units and not at
  150 and 400. The fix gave the first clause its size: "with 60 units or fewer of the same
  community". The clause beside it has the same shape and was left: "a longer tail of rare
  species ... it runs low". That is the logged design `second_survey`, the second camera
  spread at 250 units (56.0 of 62, 90.4%). The range run has the same spread at eight sizes
  (`inst/vignette-data/range_richness.rds`, 2,000 surveys a size):

  ```
     spread size  mean, of 62   as a percent of the truth   inside
  camera_62   60     38.3            61.8%                   FALSE
  camera_62  100     47.8            77.1%                   FALSE
  camera_62  150     52.9            85.3%                   FALSE
  camera_62  250     56.4            91.0%                   FALSE
  camera_62  400     60.0            96.7%                   TRUE
  camera_62  600     62.1           100.2%                   TRUE
  camera_62 1000     62.9           101.4%                   TRUE
  camera_62 2000     63.0           101.7%                   TRUE
  ```

  From 600 units, the range the same sentence has just named, a longer tail does not run
  low, and from 400 it is inside the bar with room. The article says so at `:637-639` ("A
  second camera-trap survey's community, of 62 species with a longer tail of rare ones, is
  inside from 400 units") and names its row "A longer tail, 250 units". A reader of NEWS with
  1,000 units of such a community is told the estimate runs low. The third clause carries its
  condition ("repeat visits to a few sites": 80.7% with 15 sites, 101.1% with 60). NEWS is
  typed, so nothing guards it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Outside the commit, and so not a finding against it: `research/recovery.md`, a draft when the
brief was written and committed since (`115ab9c`), still carries two sentences the commit
corrected elsewhere.

- `:1595-1597` "**By hand:** the estimate in each of its three forms, the standard error, the
  upper end of the interval and the coverage are written out again from the papers' formulas,
  and equal the fit's to 1e-4". This is round 3's fifth finding, first part, as the article had
  it before `eca0dd1`. The standard error and upper end are from the papers in the first form
  only; the test file now says so for the second (`:6`, `:27`) and already did for the third
  (`:8-10`), and the standard error of each of those is held to 1e-3, not 1e-4 (`:139`, `:156`).
- `:1581-1584` "The standard error is Chao's (1987) variance with the units' factor carried
  through its terms ... With no species detected in exactly one unit iNEXT uses another
  variance and a normal interval". The first is true of the first form; the second is the
  third branch by its first half, round 3's third finding (the paragraph at `:1631-1641` gives
  both halves).

## 1. Every sentence, comment, test expectation and line of code the commit adds or changes

37 rows: 34 of the diff and 3 of the commit's message. 35 hold, 3 of them loosely (rows 14,
23, 26) and 1 with a part not checked (row 16); 2 do not hold (rows 4 and 31, the findings).
Lines only re-wrapped, with no word changed, are not rows: "Over simulated surveys of one
community ..." (`R/pk_fit_richness.R:40`), "The range of sizes it is held to" (`CLAUDE.md:28`),
"The convergence rows and the" (`R/pk_fit_richness.R:74`), "The last column but one of the
table above shows it" (`richness.Rmd:662`), "The simulation results were built on"
(`richness.Rmd:817`).

"The branch run" is 1,500 surveys of the camera spread at each of the range's eight sizes
(seed 20261204), each fitted and handed to `iNEXT::ChaoRichness()`:

```
 size found_all third_branch all_and_adds  of those, iNEXT's lower end above 30  third: lower is D  third: seen_twice passes
   60    0.0000      0.0093       0.0000         -                                  1                   1
  100    0.0000      0.0027       0.0000         -                                  1                   1
  150    0.0000      0.0027       0.0000         -                                  1                   1
  250    0.0000      0.0013       0.0000         -                                  1                   1
  400    0.0040      0.0027       0.0040         1                                  1                   1
  600    0.0753      0.0187       0.0753         1                                  1                   1
 1000    0.3913      0.1340       0.3573         1                                  1                   1
 2000    0.8967      0.7507       0.2293         1                                  1                   1
in every survey: the estimate adds species exactly where the survey is not in the third branch;
where it adds species iNEXT's lower end is above the species observed; the fit's lower end is the species observed
```

| # | file:line | what it now says or does | holds | evidence |
|---|---|---|---|---|
| 1 | `CLAUDE.md:26-28` | richness's interval starts at the species observed, "where iNEXT's starts above them wherever its estimate adds species" | holds | iNEXT 3.0.2's source: `D + t / K` with `t > 0` in its first two branches. The branch run: above in every survey that adds species, 12,000 surveys. To iNEXT's 3 decimals it can print the species observed (one species once and 25 twice of 600 units: estimate 30.02, lower end 30, run here); round 3's row, and no simulated survey reaches it |
| 2 | `CLAUDE.md:303-304` | the range script makes both measurements "and its bundle test holds the numbers the help page gives for each" | holds | `test-recovery-bundle.R:383-384` holds `c(61, 91)` and `c(86, 97)`; `:398` holds each of 0.78, 0.73, 0.70 to within 0.1 of 0.75. The help page gives no other number for either |
| 3 | `NEWS.md:16` | "with 60 units or fewer of the same community ... it runs low" | holds | the logged run: 81.6% of the truth at 60 units, 52.3% at 15. The range run: 83.1% at 60 |
| 4 | `NEWS.md:16` | "a longer tail of rare species ... it runs low" | **does not hold** from 600 units | finding 2 |
| 5 | `NEWS.md:16` | "repeat visits to a few sites it runs low" | holds | 80.7% with 15 sites visited 10 times; 101.1% with 60, which "a few" leaves out |
| 6 | `NEWS.md:16` | "often with every check passing" | holds | fits with no failed check: 49.3% at 15 units, 85.6% at 60, 99.5% for the longer tail, 92.4% for 15 sites visited again; their estimates average 40.2%, 79.6%, 90.0% and 80.2% of the truth (`bias_rest`) |
| 7 | `R/pk_fit_richness.R:38-40` | "Where it adds some, iNEXT's interval starts above the species observed, so a survey that has found every species gets an interval that is wholly above the truth" | holds | the branch run: 999 surveys that found all 30 with an estimate that adds species, iNEXT's lower end above 30 in each. The rounding corner of row 1 applies. `devtools::document()` changes nothing, so the `.Rd` is this text |
| 8 | `R/pk_fit_richness.R:71-73` | "Where the estimate adds no species to those observed (none detected in exactly one unit, or one and none in exactly two), the row passes" | holds | `:227`, `twice >= 1 \|\| once < 2`; the parenthesis is iNEXT's third branch in full. Surveys of (1,3,3,8,12) and (2,3,3,8,12) of 20 units both pass; (1,1,3,8,12) fails. The branch run: every third-branch survey passes |
| 9 | `R/pk_fit_richness.R:73-74` | "that is what a survey with nothing left to find looks like, and no check here can tell it from one that missed every rare species" | holds | the other check passes there too: the coverage estimate is 1.0000 in both parts of the branch (the same two surveys) |
| 10 | `R/recovery-richness.R:54-56` | "iNEXT's interval for richness held the truth in as few as 61% of surveys, and the estimate is no lower bound from about 150 units" | holds | `cover_inext` 0.6105 at 1,000 units; the camera mean is above the truth from 150 to 2,000 units (the article's guard, `:586`) |
| 11 | `data-raw/vignette_bib.R:65` | tags removed, then white space folded, as before round 2 | holds | `bib_crossref()` taken from the script and run for the 20 DOIs of `literature`: each of the 25 Crossref entries in the five `.bib` files is byte for byte what the script writes now |
| 12 | `data-raw/vignette_bib.R:66-69` | a tag is a whole word or a word's first letter, the two cannot be told apart by shape, "So the one title that comes back broken is named, as the two authors below are" | holds | Crossref's raw titles: 2 of 20 hold a tag (`<scp>DNA</scp>` in schmidt2013, `<scp>H</scp>` in hsieh2016) and one comes back broken; two authors are named at `:75-76` |
| 13 | `data-raw/vignette_bib.R:70` | `sub("( H ill numbers)", "(Hill numbers)", title, fixed = TRUE)` | holds | hsieh2016's entry is the committed one; `fixed = TRUE`, one replacement, and no other title holds the string |
| 14 | `test-pk_fit_richness.R:4-5` | "Chao (1987): the variance of the first form, with the same factor on each term" | holds, loosely | every term carries (T - 1) / T, two of them squared (`:24`, `k * r^2 / 2 + k^2 * r^3 + k^2 * r^4 / 4`); the test's own comment at `:126-127` says it better. Chao (1987) was not re-read |
| 15 | `test-pk_fit_richness.R:6` | "The second form's variance is iNEXT's, from its source." | holds | `:28-29` is `ChaoRichness()`'s second branch term for term, `S_Chao1` as `n$observed + unseen` |
| 16 | `test-pk_fit_richness.R:27` | "this form's variance is in none of the papers read: it is iNEXT 3.0.2's, from its source" | second half holds; first half not checked | no paper was read in this round |
| 17 | `test-pk_fit_richness.R:28-29` | the second form's variance, in place of `NA_real_` | holds | for (1,1,1,4,6,10) of 20 units it gives a standard error of 4.208 and an upper end of 29.46, the fit's |
| 18 | `test-pk_fit_richness.R:136-137` | the estimate against `by_hand[["estimate"]]`, as before, from a named value | holds | passes; 170 expectations in the file, 168 before |
| 19 | `test-pk_fit_richness.R:138-140` | "its standard error and upper end, by iNEXT's own variance for this form": two expectations, at 1e-3 and 1e-4 | holds, and fires | shown red twice in copies: the by-hand variance without its last term (4.21 against 4.45, 29.5 against 31.1), and the fit's standard error and upper end 2% high in the second form only (4.292 against 4.208, 30.05 against 29.46). In the second, these two are the only failures in the file: nothing else holds this form's standard error or upper end |
| 20 | `test-recovery-bundle.R:397` | "\"about three times in four\", as the help page has it: each size within a tenth of that" | holds | `R/pk_fit_richness.R:55` has the words; three sizes of three |
| 21 | `test-recovery-bundle.R:398` | `expect_true(all(abs(theirs$holds_own - 0.75) < 0.1))` | holds, and fires | with 0.30 planted at 600 units in a copy of the bundle this line fails and `:396` passes, which was round 3's point. 0.70 is 2.4 Monte Carlo errors (0.0205) inside 0.65; the run made again at `115ab9c` has the same three numbers |
| 22 | `richness.Rmd:659-660` | "For one that has found them all, the estimate is then above the truth and so is the whole interval." | holds | "then" is "wherever the estimate adds species"; row 7 |
| 23 | `richness.Rmd:660` | "That is commonest at the sizes in the middle." | holds, loosely | words unchanged, subject changed. The branch run: 0 at 60 to 250 units, 0.004 at 400, 0.075 at 600, 0.357 at 1,000, 0.229 at 2,000. Commonest at the second largest of eight sizes and next at the largest; what the guard holds is "lowest at neither end" (`:650-652`). The next sentence gives the size |
| 24 | `richness.Rmd:660-661` | "With few units a survey has not found every species." | holds | none of 1,500 at 60 to 250 units, 0.4% at 400 |
| 25 | `richness.Rmd:661` | "With very many, the estimate more often adds nothing" | holds | third branch: 0.1 to 1.9% of surveys to 600 units, 13.4% at 1,000, 75.1% at 2,000 |
| 26 | `richness.Rmd:661-662` | "and `iNEXT`'s interval then starts at the species observed as the fit's does" | holds on these surveys, not in general | every third-branch survey of the branch run. iNEXT's lower end there is `max(D, ...)`: 30 species each in exactly two of 50 units gives an estimate of 30 and an interval from 31.34 (run here; round 3's row) |
| 27 | `richness.Rmd:678-679` | the comment: the largest gap in either run of this community, in percentage points, rounded up to a tenth | holds | it is what `:680-681` compute |
| 28 | `richness.Rmd:680` | `same_community`: the coverage rows of the designs on the camera spread with one visit | holds | 7 rows (15, 60, 150, 400, 600, 1,000 and 2,000 units). `cov$design` is character (`:53`), so `f[[d]]` is by name; `$spread` and `$visits` are exact names of a design's facts |
| 29 | `richness.Rmd:681` | `gap_bound <- ceiling(1000 * max(cam$gap, abs(same_community$bias))) / 10` | holds as arithmetic | 0.1: `cam$gap` is absolute in the script (`richness_range.R`, `abs(mean(gap))`), the logged bias is signed and wrapped in `abs()`, and both are against each survey's own coverage (`truth$coverage`) |
| 30 | `richness.Rmd:682-685` | the guard: 7 rows, both runs under the bound, the bound at most 0.2 | fires | the article run as a script with one value planted: a bias of +0.003 or -0.003 at `sixty` stops on `gap_bound <= 0.2`; `few_units` left out stops on `nrow(same_community) == 7`. The middle two conditions are true by `ceiling()`. How close 0.2 is to what was measured is finding 1 |
| 31 | `richness.Rmd:717-718` | "lands within 0.1 percentage points of the surveys' own coverage on average at every size" | **does not hold** at the precision printed, at 15 units | finding 1 |
| 32 | `richness.Rmd:808-811` | the chunk `data-guards`: 10 of 13 kinds on a camera spread, and `many_rare`'s first ten shares the camera's | holds, and fires | the label is once in the file; `even`'s spread set to "camera" stops on `sum(real_spread) == 10`, one share of `many_rare` moved stops on the `identical()` |
| 33 | `richness.Rmd:813-817` | "In ten of the thirteen kinds of survey the shares ... are those of two published camera-trap surveys; the other three are built from the first of them or set by hand, as \"Where does it break?\" says." | holds | 9 designs on `camera` and 1 on `camera_62`; `many_rare` twice and `even` once (`R/recovery-richness.R:28-29`); that section says both at `:764-766` and `:793-794`. "Published" was not checked (decision 18) |
| 34 | `richness.Rmd:821-823` | "The package's tests work the estimate of richness, in each of its forms, and the sample coverage by hand from the papers' formulas, and hold `iNEXT`'s numbers to them." | holds | `test-pk_fit_richness.R:113-166`: the three forms and the case of one species once and none twice, each by arithmetic written in the test; `coverage_by_hand()` at `:37-46`. The sentence no longer claims the standard error or the interval |
| 35 | the message | "No code under R/ changed but comments and roxygen: every model's digest is what it was before these fixes" | holds | `recovery_code_digest()` for each of the five models on the sources of `220dc5d` and of `eca0dd1`: equal, five of five (it digests the parsed code) |
| 36 | the message | "every .bib is as it was" | holds | no `.bib` is in the commit, and row 11 |
| 37 | the message | "the second form's standard error and upper end are now held, by iNEXT's own variance" | holds | row 19 |

## 2. Round 3's six findings

Each grep was over the worktree of `eca0dd1` outside `planning/` and `data-raw/logs/`, and
then over `research/recovery.md` and `research/dependencies.md` in the checkout.

| # | round 3's finding | closed as stated | elsewhere in the tree | grep |
|---|---|---|---|---|
| 1 | NEWS: "runs low, and no check sees it" | yes for both halves it named | the clause beside the one fixed: finding 2. "no check sees it" is left only in overlap's entry and test, where it was measured. `README.md:97` says "where the estimate runs low" and names no condition | `no check sees it`, `runs low`, `fewer units`, `every check passing` |
| 2 | the article's "within 0.02 percentage points" | no: the bound now rounds up and the guard holds the printed value, but the size the fix brought in has an error larger than the bound | finding 1. No other sentence states the gap: `:505-506` is the bar, `:790` is `repeat_few`'s 1.3 points. `research/recovery.md:1830` says "within 0.0001" of the three standard designs (largest 0.00007, errors to 0.00005) | `own coverage`, `percentage point`, `%.2f`, `gap` |
| 3 | iNEXT's third branch by its first half, in three sentences | yes, all three | nothing in the committed tree at `eca0dd1`. `research/recovery.md:1583-1584` has the first half only (above). `test-pk_fit_richness.R:179` "these surveys have species seen once, so iNEXT adds some" is of four surveys that each have species seen twice, and `R/pk_fit_richness.R:48` "With no species detected once" names its own case | `single unit`, `left detected`, `still detected`, `exactly one`, `seen once`, `detected once`, `adds no`, `adds nothing` |
| 4 | round 2's fix not in `CLAUDE.md:25-27` or `R/recovery-richness.R:54-55` | yes, both | every "starts above" outside `planning/` now carries the condition: `NEWS.md:16`, `CLAUDE.md:27` and `:295`, `R/pk_fit_richness.R:38-39`, `richness.Rmd:275`, `data-raw/richness_range.R:20`, `research/dependencies.md:34`. "less often the more" is left only as `test-recovery-bundle.R:385`'s "not less often the more units" | `less often the more`, `starts above` |
| 5 | three sentences claiming more than a test or the data holds | yes, all three; and the second form's standard error and upper end are now held (row 19) | `research/recovery.md:1595-1597` (above). `test-pk_fit_richness.R:1-2` opens "so the tests do not read iNEXT's code" and the same comment now names the two places they do | `formulas`, `by hand`, `papers`, `published`, `three (times\|surveys) in four`, `holds what`, `holds the numbers` |
| 6 | the bib script's one-letter rule | yes: the rule is gone and one title is named | no other rule in the script reads a tag's shape. A next title with a one-letter tag comes back with a stray space and nothing stops the script; the comment says why shape cannot tell, and the cost is a space in a reference list | `H ill`, `[A-Za-z]</`, the script read whole |

## 3. The three mechanisms, in this commit

**(a) A quantifier or a number true of some cases, beside a guard on the number.** Once:
"at every size", with 0.1 (finding 1). The guard is on the printed value, as round 3 asked;
what it cannot see is that one of the sizes cannot resolve the value. The two other new
guards hold their sentences: `:398` holds "about three times in four" both ways, and
`data-guards` holds "ten of the thirteen" and "built from the first of them". Row 23's
"commonest at the sizes in the middle" is the nearest other: its guard holds "lowest at
neither end", and the measurement puts the peak at the second largest size.

**(b) A corrected sentence that did not reach its siblings.** Twice. In NEWS the correction
reached one clause of a list of three and the next has the same fault (finding 2). And the
corrections to the article and the help page did not reach `research/recovery.md`, which was
being drafted beside them (the two sentences above).

**(c) A rule written from one example that reaches cases it was not written for.** Once, and
it is finding 1 seen from the rule: "the larger of both runs' gaps, rounded up to a tenth" was
sized on the two gaps round 3 printed (60 and 150 units, errors of 0.02 to 0.04 points), and
`same_community` then took in the 15-unit design, whose error is 0.15. The bib script went the
other way, from a rule to a named case, and reaches nothing else (rows 11 to 13).

## Checked, and not a finding

- **Tests at `eca0dd1`.** `test-pk_fit_richness.R` (170 expectations), `test-utils.R` (12),
  `test-pk_sim_richness.R` (47), `test-recovery-richness-designs.R` (136),
  `test-pk_diag_sample.R` (12), `test-names.R`, `test-peek-package.R`: no failure, error or
  skip. `test-recovery-bundle.R` with the bundle built here: 424 pass and the 8 digest tests
  the brief names fail, nothing else.
- **All 536 mutation rows** still apply exactly once and their planted files parse (replayed
  outside the script); 55 of them are on the two files under `R/` the commit changed.
- **`research/bayesian_alignment.md`** cites no line of a file this commit changed (its
  `file:line` cells name 11 files, none of them), so no citation moved.
- **`devtools::document()`** changes nothing.
- **Two lines the commit wrote are over the 120 characters `.lintr` allows**, where neither
  file had one at `220dc5d`: `R/pk_fit_richness.R:40` (140) and
  `tests/testthat/test-pk_fit_richness.R:6` (161). `lintr::lint()` on each file reports them;
  the plan's Phase 5 runs lintr.
- **The logged run's richness rows** made here on an M1 Max are the same bytes as those
  `115ab9c` committed, in all three CSVs, and the range bundle made again there has the same
  gaps, the same 0.78, 0.73 and 0.70, and the same `cover_inext`.

## Not checked

- No paper was read, so "in none of the papers read" (row 16) and the equation numbers in the
  test's header stand on rounds 1 to 3.
- `R CMD check` and the whole suite were not run; the live `test-recovery-richness.R` was not
  run, since no code it runs changed (row 35).
- `data-raw/vignette_bib.R` was not run whole: its Crossref half was, by its own function;
  its package entries were not.
- `data-raw/richness_range.R` and `data-raw/recovery_mutate.R` were read, not run.
- The rendered article was read as text, at one width.
