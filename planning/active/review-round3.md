## Checklist read

Round 3 of `/code-check branch` on `14-richness-and-coverage-that-show-they-rec`, commit
`220dc5d`, diff against the merge-base with `origin/main` (`eac8ed0`), read whole with
`planning/active/review-round1.md`, `review-round2.md` and `git show 220dc5d`. Read by a
reviewer with no prior context. Everything run was run in a detached worktree of `220dc5d`
under `/tmp` (R 4.5.2, iNEXT 3.0.2, testthat 3.3.2, Apple M1 Max), removed afterwards with its
scratch library. Nothing in this checkout was edited or run but this file. The checkout moved
to `050c61d` while this was read; every line number below is of `220dc5d`.

- `code-check-python.md`: in full (9 headings). The diff holds no Python; nothing applies.
- `code-check-r.md` (130 headings): 32 read, 98 not read. Each rule's lead and body was read;
  the evidence blocks of the longer ones were cut at about 40 lines. Read: "A `data-raw/`
  script must load the source tree, not the installed package"; "Tests that silently do not
  run"; "testthat counts an uncaught error under `error`, not `failed`"; "A `skip_if_not()`
  skips only its own `test_that()` block"; "`$` on a list partial-matches, so a longer sibling
  key answers for a missing one"; "`paste()` with a zero-length argument returns length ONE,
  not zero"; "Under `R CMD check`, tests run from a temp dir against the INSTALLED package";
  "`package_version()` errors on a pre-release version string"; "`tolerance` in testthat is
  RELATIVE, so it pins a published figure far more loosely than it looks"; "`data.frame()`
  recycles a scalar against a zero-length column"; "A `function(...)` mock hides arguments the
  real callee no longer accepts"; "`strsplit()` drops a trailing empty field, so a trailing
  separator vanishes"; "A `pkg::` call in a test passes `devtools::test()` and fails
  `R CMD check` if `pkg` is undeclared"; "`system2(stdout = TRUE)` warns on a non-zero exit
  instead of raising, so a `tryCatch(error =)` around it never fires"; "Rscript reads a script
  as it runs, so never edit a script while a run of it is in flight"; "A scalar helper called
  from `glue()` or `mutate()` recycles instead of erroring"; "A library call that dispatches on
  a global option is not a pure function"; "Moving prose into a code chunk hides it from tools
  that scan the document"; "A duplicate knitr chunk label fails the build, and reading the
  diff will not find it"; "`ifelse()` with an all-NA test returns a logical vector, whatever
  `yes` and `no` are"; "Read-back shape must match write-back shape"; "Regenerated binaries
  churn git even when nothing changed"; "`load_all()` refuses an installed dependency below
  the `Imports:` floor, so measure old-against-new from a frozen worktree"; "`c(name = x)`
  keeps `x`'s own name, so a value from a named vector becomes `name.X`"; "`vapply(...,
  USE.NAMES = FALSE)` strips ALL dimnames, row names included"; "`[[` on a named ATOMIC vector
  with an absent key is an error, not `NULL`"; "`chk::chk_whole_number()` passes `Inf` and
  near-whole doubles"; "`expect_gt()` and friends take no `info` argument"; "Base name
  shadowing in formal args"; "Inserting a helper between a roxygen block and its function
  rebinds `@export`"; "`kable()` with no `format` writes a pipe table, and `kable_styling()`
  rebuilds it without `table.attr`"; "`sort()` and `order()` collate by `LC_COLLATE`, so a
  canonical form is locale-dependent".
- `code-check-shell.md` (73 headings): 1 read, 72 not read. Read: "Git plumbing calls whose
  default answers a different question" (the scripts' `git status --porcelain
  --untracked-files=all` guard). The diff holds no shell script.
- `code-check-spatial.md` (96 headings): none read, 96 not read. The diff uses no spatial tool.
- `code-check.md` (38 headings): 17 read, 21 not read. The prose of all 14 under
  `## Mechanisms` (table rows skipped), and in full "Documentation Staleness", "An assertion
  that matches an interpolated value cannot see the claim around it" and "A pluralisation
  marker takes the quantity of whatever was substituted last". None of `## Security` or
  `## Spreadsheets and PDFs`.

## Findings

Six. None is a wrong number in what a fit returns, and none is in a script's run: every script
the brief names for mechanism (c) was run for richness and did what it should (the tables
below). Five are sentences that say more than the code or the bundle holds; one is inside
round 2's fix to the reference list. Ranked by what a reader would get wrong.

To read the prose against the numbers, `Rscript data-raw/recovery_run.R richness` was run in
the review copy (2,000 surveys a design, 3 minutes, every standard design meets the bar), the
copy installed to a scratch library, and `vignettes/richness.Rmd` rendered from that install:
it builds, and every `stopifnot()` in it holds. "The logged run made here" below is that run.

- **[severity: bug]** `NEWS.md:16` — the entry ends "with fewer units, a longer tail of rare
  species or repeat visits to a few sites it runs low, and no check sees it". A check sees a
  good share of the first, in the logged run made here:

  ```
         design share.any share.coverage share.seen_twice    richness, of the truth
      few_units    0.5070           0.44           0.1615      52.3%   (15 units)
          sixty    0.1445           0.00           0.1445      81.6%   (60 units)
     repeat_few    0.0760           0.00           0.0760      80.7%   (15 sites, 10 visits)
  second_survey    0.0055           0.00           0.0055      90.4%   (the longer tail)
      one_fifty    0.0415           0.00           0.0415     100.5%   (150 units)
   four_hundred    0.0170           0.00           0.0170     104.1%   (400 units)
  ```

  The article the entry links says it the other way in its answer ("The checks flag little of
  this. A survey of 15 units fails a check in 51% of cases"). "No check sees it" is the
  closing phrase of the entry above (overlap's, `NEWS.md:15`), where it is what was measured;
  here it holds for the longer tail and not for "fewer units". And "with fewer units ... it
  runs low" holds at 15 and 60 units and not at 150 and 400, which are fewer than the range's
  600 and run 0.5% and 4.1% high. NEWS is typed, so nothing guards it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `vignettes/richness.Rmd:709-711`, with its guard at `:584` — the
  page prints "the fit reports the estimate, which lands within 0.02 percentage points of the
  surveys' own coverage on average at every size". The number is
  `sprintf("%.2f", 100 * max(cam$gap))`, which rounds a bound to the nearest and here rounds
  it down, and the guard is `max(cam$gap) < 0.001`, five times looser than the sentence:

  ```
  100 * max(cam$gap) = 0.0245702 printed as 0.02 at 100 units; its Monte Carlo error 0.02812 points
  largest Monte Carlo error of a gap, in points: 0.04411 at 60 units
  ```

  So the largest gap is not within the 0.02 the page prints, and the figure is finer than the
  run can resolve. The other bundle the same page reads has the same community at two of the
  same sizes, from another seed (the coverage rows of the logged run made here):

  ```
         design points_off mc_error_points
          sixty     0.0411          0.0439
      one_fifty     0.0447          0.0218
  ```

  Both are twice the 0.02. The range run is being made again from its own seed, so the page
  will print 0.02 again. What both runs support is "within a tenth of a percentage point";
  a bound wants `ceiling()` at the precision printed, and a guard on the printed value.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `R/pk_fit_richness.R:38-41` (so `man/pk_fit_richness.Rd:61-64`) and
  `vignettes/richness.Rmd:658-663`, with `R/pk_fit_richness.R:72-74` — rounds 1 and 2's
  finding once more, one clause over. iNEXT adds no species in its third branch, which has two
  parts: no species detected in exactly one unit, **or one and none in exactly two**. The page
  states both parts at `:46-47`. Three sentences state the first part only:
  - help page, `:39-41`: "a survey that has found every species, with some still detected in
    a single unit, gets an interval that is wholly above the truth" (round 2's rewording of
    "with one still detected");
  - article, `:658-663`: "For one that has found them all, and still has species detected in
    a single unit, the estimate is above the truth and so is the whole interval. ... With very
    many, no species is left detected in a single unit, the estimate adds nothing";
  - help page, Diagnostics, `:72-74`: "With no species detected in exactly one unit, or one,
    the estimate is the count observed". This one holds only if "none in exactly two" is
    carried over from the sentence before it.

  With one species detected in one unit and none in two, iNEXT adds nothing and its interval
  starts at the species observed and holds the truth. Measured on the camera spread, 1,500
  surveys a size (seed 20261203), among surveys that found all 30 species and still had one
  or more detected in a single unit:

  ```
  units  such surveys  of them: one in one unit, none in two   iNEXT's lower end above 30
    400     0.014            0.000                                  1.000
    600     0.069            0.000                                  1.000
   1000     0.370            0.005                                  0.995
   2000     0.336            0.329                                  0.671
  ```

  At the range's ceiling a third of the surveys the two sentences describe get an interval
  that starts at the truth. And for the Diagnostics sentence read alone:

  ```
  > pk_fit_richness(detected_in(c(1, 2, 2, 5, 9), 20))     # the test file's helper: one species once, two twice
    richness 5.237, lower 5, upper 9.561;  seen_twice value 2, pass TRUE;  5 observed
  ```

  No number is wrong by this. `data-raw/richness_range.R` reads iNEXT's own lower end, so
  `cover_inext` is right in every branch. The condition that is true in all three sentences is
  the one the page already uses two lines up: "where its estimate adds species".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `CLAUDE.md:25-27` and `R/recovery-richness.R:54-55` — round 2's
  second fix did not reach two places that carry the sentence it corrected. Its commit says
  "What the page, the article, NEWS and CLAUDE.md said of iNEXT's lower end was true of two of
  `ChaoRichness()`'s three branches"; `git show 220dc5d -- CLAUDE.md` changes the bullet under
  "What peek#14 added" (`:291-296`) and not the first bullet of "Repository Context", which
  still reads "richness's interval starts at the species observed, where iNEXT's starts above
  them", with no "wherever its estimate adds species". And `R/recovery-richness.R` was not in
  the commit: its comment still opens the range run with "iNEXT's interval for richness held
  the truth less often the more units a survey had", the phrase round 2 measured as not what
  the bundle's column shows (it rises to 250 units and again from 1,000 to 2,000, which round 2's
  own test now asserts, `tests/testthat/test-recovery-bundle.R:385-386`).
  Found by `grep -rn -i 'less often the more\|starts above'` over the tree outside
  `planning/`: these are the only two left.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** `vignettes/richness.Rmd:806-807` and `:801-802`, and
  `CLAUDE.md:301-303` — three sentences about what a test or the data holds, each holding
  less.
  - `:806-807` "The package's tests hold `iNEXT`'s numbers to the formulas of the papers,
    worked by hand." That is the estimate in each form, the standard error and upper end of
    the first form, and the coverage. In the third branch the standard error and upper end are
    held to iNEXT's own source, and the test file's header says why
    (`test-pk_fit_richness.R:8-10`: "in none of those papers: they are written out below from
    iNEXT 3.0.2's source"); the help page says the same (`R/pk_fit_richness.R:47-48`). In the
    second form `chao2_by_hand()` has `variance <- NA_real_` (`:27`), so its standard error
    and upper end are held to nothing by hand, only `expect_gt(est$upper, est$estimate)`
    (`:136`); and the four surveys of "richness and coverage are iNEXT's own numbers" are all
    of the first form (seeds 3 to 6: 3 to 5 species detected twice in each).
  - `:801-802` "The shares of units each species is detected in are those of two published
    camera-trap surveys." Of the 13 kinds of survey, 10 use those two; `many_rare` (2 kinds)
    joins the camera survey's ten largest shares to twenty at its smallest, and `even` is 30
    species at 3% (`R/recovery-richness.R:28-29`). The article says so itself at `:757-760`
    and `:786-787`.
  - `CLAUDE.md:301-303` "`data-raw/richness_range.R` now makes both, and its bundle test
    holds what the help page says of them." For the first measurement it does, both ends
    (`test-recovery-bundle.R:383-384`). For the second the page says "about three times in
    four" (also `NEWS.md:16`, `CLAUDE.md:299`, `R/pk_fit_richness.R:190`) and the test is
    `holds_own + 2 * holds_own_mcse < 0.9` (`:396`), which a share of 0.3 passes. The numbers
    are 0.78, 0.73 and 0.70, so the sentence stands today.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `data-raw/vignette_bib.R:65-70` (round 2's fifth fix) — the rule
  that puts "(Hill numbers)" right takes any tag holding one letter as a word's first letter
  and drops the white space after it. A one-letter word set in a tag of its own, which is how
  a title writes a symbol, is then joined to the next word. The two `gsub()` lines on made-up
  titles, beside what the script wrote before the fix:

  ```
  new: Estimating Nfrom repeated counts        old: Estimating N from repeated counts
  new: The pvalue and its interval             old: The p value and its interval
  new: A test of Fstatistics                   old: A test of F statistics
  new: ... species diversity (Hill numbers)    old: ... species diversity ( H ill numbers)
  ```

  No entry in the five `.bib` files has the shape today (the script was not run here: it
  reads Crossref), so nothing printed is wrong. The comment above the line states the
  assumption as a fact ("A tag of one letter is the second"), and the next symbol in a title
  meets it with no word: the file says "do not edit". A one-letter tag cannot tell the two by
  shape; what can is what follows it in Crossref's text, a lower-case letter with no word
  break in the source ("\n ill" after `</scp>` against " from"), or naming this title as the
  two authors' names are named at `:75-76`.
  - **Rule:** code-check.md "A proxy is not the property"

## The mechanisms, and every place each reaches

The three the brief offers, each tested, with what this round would change in its wording.

**(a) holds, narrower than stated.** After round 2 no `stopifnot()` in the article passes
beside a sentence it cannot see, but for one (the 0.02 above). What is left is of three
kinds, none of them a guard's blindness: a summary written from a longer text that gained a
quantifier on the way (NEWS from the article, the article's "Data" line, CLAUDE.md's "holds
what the help page says"); a condition with two parts restated with one (iNEXT's third
branch, for the third round running); and a bound printed by rounding to the nearest.

**(b) holds for the version floor and for the scripts; the requirement that did not reach
its siblings is round 2's own sentence** (the fourth finding).

**(c) does not produce a finding.** Every assumption found was run for richness and holds.

### (a) Every quantified or numeric claim, by file

`R/pk_fit_richness.R` roxygen (so `man/pk_fit_richness.Rd`):

| line | claim | holds | evidence |
|---|---|---|---|
| 12-16 | observed plus `(T-1)/T * Q1^2/(2*Q2)`; plus `(T-1)/T * Q1*(Q1-1)/2` where none in two; the count observed where none in one | holds | iNEXT 3.0.2's `ChaoRichness()` read in source; `test-pk_fit_richness.R:111-161` by hand, passes. With one in one unit and none in two the second form adds 0, which is the third branch |
| 16-17 | coverage is Chao et al. (2014), from the same counts and the detections | holds | `coverage_by_hand()` to 1e-12 on 4 seeded and 3 built surveys |
| 28-31 | a lower bound; "not a bound in every survey, or on average in every design" | holds | range rows: the camera mean is above the truth at 150 to 2,000 units |
| 35-37 | iNEXT's standard error; upper end log-normal (Chao 1987) | holds of the first two branches; `:46-52` gives the third | source |
| 37-38 | "The lower end is iNEXT's only where its estimate adds no species" | holds, but for iNEXT's rounding | first two branches: `D + t/K > D`. To 3 decimals it can print `D`: one species once and 25 twice of 600 units gives 30.02 with lower end 30 |
| 38-41 | found every species, some still in a single unit: interval wholly above the truth | **does not hold** where one is in one unit and none in two | finding 3 |
| 41-43 | iNEXT's held the truth in 61 to 91% by size; the fit's in 86 to 97% | holds | camera rows: 0.6105 to 0.913; 0.865 to 0.9735. `test-recovery-bundle.R:383-384` |
| 43-44 | iNEXT rounds to 3 decimals | holds | `out[-1] <- round(out[-1], 3)` |
| 46-49 | none in one unit, or one and none in two: estimate is the species observed; a normal interval, short | holds | source; `:139-160` of the test; round 1 measured how short |
| 50-52 | variance below zero there: estimate, no standard error or interval | holds | test `:275-285`. Only the third branch reaches it: 819 second-branch surveys on a grid (2 to 600 units, 2 to 40 species once), none with a standard error or upper end that is not finite |
| 54-56 | coverage: no standard error, no interval; iNEXT's held a survey's own "about three times in four" | holds (0.78, 0.73, 0.70) | `research/recovery_range_theirs.csv`; guard one-sided, finding 5 |
| 67-68 | `coverage` fails under 0.9 | holds | `:227`, `>=` |
| 70-72 | `seen_twice` fails where none in two and two or more in one; the second form | holds | `:228`; test `:331-355`, five cases |
| 72-74 | "no species detected in exactly one unit, or one": the count observed, and the row passes | holds only with the sentence before it | finding 3 |
| 75-77 | convergence and goodness-of-fit rows not run, each saying why; no boundary row | holds | test `:298-320`; the rendered fit prints the four reasons |
| 79-83, 85-90 | what `y` must be; a row of zeros changes nothing; `level`; what is returned | holds | tests `:67-109`, `:212-265` |
| 113 | the example runs where iNEXT is 3.0.0 or later | holds | a third copy of the floor, pinned by `test-utils.R:34` |

`R/pk_sim_richness.R` roxygen, `R/pk_diag_sample.R:23-26`, `R/fit-object.R:130,143,151`:

| line | claim | holds | evidence |
|---|---|---|---|
| sim 9-11 | present at a share `psi` of the sites, drawn for each site on its own | holds | `:105`, `rbinom()` a site, `psi` recycled down each column of species |
| sim 13-14 | with one visit a species is detected in `psi * p` of the units | holds | `test-recovery-richness-designs.R:61-64` |
| sim 17-23 | the three truths; "a common species missed costs more coverage than a rare one" | holds | `:111-117`; coverage is weighted by `psi * p` |
| sim 33-39 | 0 and 1; a row of zeros; units in the order of the sites, a site's visits together; `coverage` `NA` where none can be detected | holds | `:106-107`, `:116`; `test-pk_sim_richness.R`, 47 pass |
| diag 23-26 | coverage at least 0.9; `seen_twice` at least 1 where two or more in one | holds | the fit's `:227-228` |
| fit-object | a count's rows; `NA` likelihood; nothing to predict | holds | test `:89-97` |

`vignettes/richness.Rmd`, the rendered page read against both bundles. "guard" is the
`stopifnot()` that holds the sentence:

| line | claim | holds | evidence |
|---|---|---|---|
| 167-172 | three kinds, right on average; 600 to 2,000 units, a site each, the camera spread; 31.0 where the truth is 30; intervals 95% to 97% | holds | guard `:137-142`; 31.04; 0.9485 to 0.967 |
| 173-179 | 24.5 at 60 units, 15.7 at 15; 15.1 then 34.8 where most are rare, "too few, then too many"; 24.2 with 15 sites visited 10 times | holds | guard `:144-157` |
| 180-183 | 15 units fail a check in 51%; "found half the species of a community of rare ones" is never flagged as incomplete | holds; "half" is loose | 0.507; coverage flag 0 of 2,000. The survey observes 12.2 of 30 (41%); it is the estimate that is half (15.1), which is what the guard reads (`rare$mean < 0.6 * rare$truth`) |
| 185-187, 203-210 | thirteen kinds; the figure's marks and colours | holds | 3 + 10; figure looked at: circle, dot, line, cross, two colours, each named |
| 236-264 | a detection counts once; the square of the first count over twice the second, less a correction for the units; the second form; none in one adds nothing | holds | source |
| 266-269 | a lower bound, "not always a bound" | holds | as the help page |
| 274-277 | "Wherever its estimate adds species, iNEXT's interval starts above them ... it can sit wholly above the truth" | holds | round 2's wording; "can" |
| 309-315 | 30 species; six in a fifth of the units or more, up to 50%; six in 0.2%, one unit in 500 | holds | guard `:301-304` |
| 346-350, 392-397 | the example: 28 of 30, four once, three twice, two missed; 30.7, from 28 to 46.8; coverage 99.7% where it is 99.6% | holds | seed 11; guards `:340-343`, `:384-389` |
| 421 | the interval holds the truth in 30 of the 30 | holds | computed |
| 450, 458-466 | six checks, four not run, each says why; what the two fail on; "surveys that pass both and miss half the community" | holds | guard `:445`, `:455`; `many_rare`: 0.622 of surveys pass both and their estimates average 14.3 of 30 (2,000 surveys, seed 20261203) |
| 501-508 | the three bars; 28.5 to 31.5; 97.8% to 100% | holds | guard `:497`; the coverage is 99.8%, so its upper bound is past 100% |
| 552-556 | every kind meets all three; above the truth, by 3.5% at most, closer the more units; 94.8% at the least; up to 5.7% fail a check, each for none in two units | holds | guard `:544-549`; 3.46%, 0.9485, 0.057; coverage flag 0 in all three |
| 594-601 | eight sizes, 60 to 2,000, 2,000 surveys a size; inside with twice the Monte Carlo error to spare; the smallest size inside with every larger one | holds | `recovery_range_inside()`, `recovery_range_choose()` |
| 603-622 | the table's eight columns and its caption | holds | each column is the row's; "its standard error" is `off_mcse` as a percent |
| 624-629 | starts at 600; at 400 4.2% above, less than two errors to spare; 150 and 250 inside on their own; 100 without the room | holds | guard `:576-591`; (0.05 - 0.04202) / 0.00519 = 1.54 |
| 631-635 | low with few units, a little high in the middle, settles with many | holds | guard `:586` |
| 637-640 | three others chose nothing; the second camera community inside from 400; with both needed inside, the same range | holds | guard `:580-583`, round 2's |
| 656-663 | where iNEXT's lower end is, and for which surveys | **does not hold** for one in one unit and none in two | finding 3. "With very many, no species is left detected in a single unit": at 2,000 units a third of surveys still have one |
| 663-668 | last column but one; 91.3% at its best, 61.1% at 1,000 units where the fit's holds 97.4%; same surveys, same upper end | holds | guard `:646-653`; the script's `stopifnot()` on the upper end |
| 681-689 | 50 bootstrap surveys; 500 surveys at three sizes; 70% to 78%; 88% to 96% | holds | guard `:674-678`; 50 is iNEXT's default, `test-recovery-richness-designs.R:49` |
| 709-711 | within 0.02 percentage points at every size | **does not hold** | finding 2 |
| 736 | each miss one or two of the conditions | holds | guard `:730`, round 2's |
| 746-755 | 16.1 observed, about 8 more, 24.5; six rarest at one unit in 500, no trace of most; half at 15 units, 51% flagged, the ones that pass further off; 150 and 400 meet the bars, outside "only because the range was read with room to spare" | holds | guards `:718-720`, `:733`; 1 - 0.998^60 = 0.11; without the room the floor is 100, so both would be inside |
| 757-767 | ten and 20; 15.1 of 30, interval 50%; coverage 98.4% and right; 34.8 at 400; "divides by a count that is often 1" | holds; "often 1" is loose | guards `:722`, `:726`. At 400 units of `many_rare` the species detected in exactly two units are 1 in 0.156 of surveys, 0 in 0.040 and 2 in 0.252; their mean is 2.85 (3,000 surveys) |
| 769-773 | 62 species, 20 at about one unit in 1,000; 56.0 at 250 units; 0.5% flagged | holds | computed |
| 775-784 | 60 sites 10 times as close as 600 once; 23.3 of 30 at the sites; 24.2, between the two; coverage 1.3 points high, its largest miss in the table | holds | 101.1% against 103.5%; guard `:726`, `:155-157` |
| 786-790 | 88% fail the coverage check; in no other kind this often; the estimate holds | holds | guard `:728`, round 2's |
| 794-797 | four things not tried; every community 30 or 62 species | holds | four listed; spreads of 30, 62, 30, 30 |
| 801-803 | shares are those of two published surveys; built on one date | first **does not hold** for 3 of 13 kinds | finding 5. The date and `iNEXT`'s version (`:805`) are the logged run's; nothing holds the range bundle's to them (both 2026-11-23 and 3.0.2 today) |
| 806-807 | the tests hold iNEXT's numbers to the papers' formulas | **does not hold** in two of three branches for the standard error and upper end | finding 5 |

`README.md`, `NEWS.md:16`, `CLAUDE.md`:

| place | claim | holds | evidence |
|---|---|---|---|
| README 19-20, 80-82, 96-97, 120-127 | what richness is estimated from; needs iNEXT, `pak::pak("iNEXT")`; the article's title; the papers and "an interval that starts at the species observed" | holds | the route installs the current iNEXT, past the floor; no floor is stated |
| NEWS, "fifth estimate" to "say why" | fifth; iNEXT 3.0.0 or later; Chao (1987), Chao et al. (2014); no likelihood | holds | `richness_inext` |
| NEWS, "Two things" | iNEXT's starts above them wherever its estimate adds species; 61 to 91%, 86 to 97%; about three in four | holds | as the help page |
| NEWS, last clause | 600 to 2,000 units; "with fewer units ... it runs low, and no check sees it" | first holds; second **does not hold** | finding 1 |
| CLAUDE 12 | three models and two estimators | holds | occupancy, multi-scale, removal; overlap, richness |
| CLAUDE 24-28 | second fit that wraps a package; "where iNEXT's starts above them"; a rule approved before its run | second **does not hold** in the third branch | finding 4 |
| CLAUDE 291-296 | 2 to 4% above from about 150 units (the prototype); as few as 61% | holds | `findings.md:266`; the range run has 2.7, 2.4, 4.2, 3.8 and 2.2% at 150 to 1,000 units and 0.2% at 2,000 |
| CLAUDE 297-300 | about three times in four | holds | 0.70 to 0.78 |
| CLAUDE 301-303 | the bundle test holds what the help page says of both | **does not hold** for the second | finding 5 |
| CLAUDE 304-311 | checks failing on the best surveys; 600 because 400 is half an error short | holds | 1.54 errors inside where 2 are asked |
| CLAUDE 312-315 | `many_rare`'s expected coverage is 98% | holds | 0.9827 |

### (b) A requirement and its siblings

iNEXT and its floor:

| place | what it asks | holds | evidence |
|---|---|---|---|
| `DESCRIPTION:34` | `iNEXT (>= 3.0.0)` | holds | `test-utils.R:27-35` holds it to `richness_inext` |
| `R/pk_fit_richness.R:128` | `check_backend("iNEXT", richness_inext)`, before the survey is read | holds | test `:287-295` |
| `R/pk_fit_richness.R:113` | the example's condition, a literal `"3.0.0"` | holds | pinned by `test-utils.R:34`; `devtools::document()` changes nothing |
| `test-pk_fit_richness.R:11`, `test-recovery-richness.R:13`, `test-recovery-richness-designs.R:48` and `:221`, `test-recovery-bundle.R:73` | skip under the floor | holds | each `minimum_version = peek:::richness_inext`; no other test file calls the fit or iNEXT (`grep -rn iNEXT tests`) |
| `vignettes/richness.Rmd` | calls the fit when it builds, with no condition | holds as its siblings do | `occupancy.Rmd` has none for unmarked; the workflows install `Suggests` |
| `README.md:80-82`, `NEWS.md:16` | name the package; NEWS names the floor | holds | above |
| `data-raw/richness_range.R:81`, `:86`, `:179` | the fit first, then `ChaoRichness()` and `iNEXT()$iNextEst$size_based` | holds | the fit refuses an older iNEXT before either is reached |
| `data-raw/recovery_run.R:67`, `:259`; `recovery_run-fits.R:107`, `:117` | `packageVersion("iNEXT")` for every model | holds | each stops before a fit where iNEXT is absent, as it already did for unmarked |
| `data-raw/recovery_tables.R:126-128` | every model's bundle has `built$inext` | accepted (the brief) | stops on a bundle of an older run |

iNEXT's three branches (first: some in one unit and some in two; second: two or more in one
and none in two; third: none in one, or one and none in two):

| place | which branches it is true of | holds | evidence |
|---|---|---|---|
| `R/pk_fit_richness.R:192-216`, the fit | no branch of its own: iNEXT's numbers through, the lower end set, no interval where the standard error or upper end is not finite | holds | 168 expectations pass |
| `:227-228`, the check | fails in the second branch exactly | holds | test `:331-355` |
| help `:12-16`, `:46-52`, `:70-72`; article `:260-264`, `:275-276`, `:461-464`; `pk_diag_sample.R:23-26`; NEWS; CLAUDE `:291-296`; `data-raw/richness_range.R:19-21`; the test's header | all three | holds | rows above |
| help `:38-41`, `:72-74`; article `:658-663` | the third branch's first part only | **does not hold** | finding 3 |
| `CLAUDE.md:25-27`; `R/recovery-richness.R:54-55` | the first two only | **does not hold** | finding 4 |
| `R/pk_fit_richness.R:183-186` (a comment), `test-pk_fit_richness.R:143` (a comment) | "where it adds none, its lower end is the species observed" | holds in every survey measured, not in general | iNEXT's is `max(D, D/(1-P) - z*se/(1-P))`: 3 species in both of 2 units gives lower end 3.138 on an estimate of 3; 30 species in exactly two of 50 units gives 33.327 on 32. The fit's is the species observed in both. No public sentence says it this way |
| tests, by hand | estimate: all three. Standard error and upper end: the first by the papers, the third by iNEXT's source, the second by nothing | holds as tests; the article's sentence about them does not | finding 5 |
| `data-raw/richness_range.R:84-96` | reads iNEXT's own lower end, so right in every branch | holds | read; `is.finite()` on it, and the upper end held equal to the fit's |

### (c) Scripts written for fits with a likelihood, numeric columns and unmarked

Each was run for richness in the review copy, on the bundle built there.

| place | what it assumes | holds | evidence |
|---|---|---|---|
| `recovery_run.R:86-97` | a summary's columns can be rounded and printed; some checks ran | holds | `is.numeric` picks the columns; "of the 2 of 6 checks run", "not run on any fit: optimiser, hessian, standard_errors, gof" |
| `recovery_run.R:118` | a refused row prints with its scale | holds | read |
| `recovery_run.R:150-185` | a model has scenarios | holds | `recovery_no_gof`: no table, "the model has no goodness-of-fit check" |
| `recovery_run.R:190-210` | a fit has a start | holds | `convergence$start` is `NULL` for `list(none = )`, and "start" is no prefix of "none"; "the fit has no starts to compare" |
| `recovery_run.R:219-248` | the CSVs take a new model's rows | holds | 130 lines added to three files, none removed; the other three not written |
| `recovery_run-fits.R:39-52`, `:141-152` | a fit has a start, a code, a likelihood and coefficients | holds | a line is `1`, two empty fields, `none`, `yes, no`, `NA`, an empty field, `22.14600, 0.96054`: 8 fields, the last never empty, and the lines tally to the run's shares |
| `recovery_run-fits.R:158-176` | the rows compared are numbers | holds | round 1's fix: "the logged run's rows for this design: reproduced" for `sixty` at 2,000 surveys |
| `recovery_run-fits.R:180-187` | everything the bundle records is held | holds | "the logged run's: code, reps, seed, unmarked, inext, r, machine, not the logged run's: nothing" |
| `recovery_run-fits.R:230-241`, `:281-289` | a likelihood to read and compare | holds | round 2's fix: `compare` of the output with itself ends "log-likelihoods: the fits have none to compare", exit 0 |
| `recovery_run-fits.R:13-15`, `recovery_run-merge.R:4-5` | (usage comments) | stale by one word each | the first lists what is held without iNEXT, the second names four directories and not `rich/` |
| `recovery_run-merge.R:15-48` | a clone's six CSVs each hold the model's rows | holds | run on a `rich/` directory: the three files it wrote are byte for byte what the run wrote (`cmp`); the three with no richness rows are skipped |
| `recovery_tables.R:137-166` | a row has a coverage | holds | the coverage rows read "no interval" in both columns; richness's rows carry `bias / truth` |
| `recovery_tables.R:167-183` | checks that ran and failed | holds | 18 rows |
| `recovery_tables.R:185-220` | a model has rows for `gof`, `starts`, `states` | holds (it stops) | with none, `data.frame()` stops on "differing number of rows: 1, 0" before the script's own "no rows for"; the same for overlap and removal, and only if a marker asks |
| `recovery_tables.R:107-128` | every bundle has `inext` | accepted (the brief) | `built` builds for richness |
| `recovery_tables.R:267-296` | the range CSVs and bundle are of one run | holds | `range` 32 rows, `range_theirs` 3, `same_rows()` holds each |
| `richness_range.R:83`, `:122` | a fit has a row for each check named | holds | a missing row is `NA`, and `!anyNA(rows)` stops the run |
| `richness_range.R:88-96` | a fit has an interval | holds | the `stopifnot()` takes a fit with none; `covered` and `covered_inext` count it as not holding |
| `richness_range.R:89-92`, `:110` | the two flags are columns 8 and 9 | holds | seven named values, then the flags in the order of `checks` |

### Round 2's fixes, each run again at `220dc5d`

| fix | holds | evidence |
|---|---|---|
| the article's "same range", "one or two", and the check at 15 units | holds | the article renders from an install with a bundle built here; every guard passes |
| the lower-end sentences | holds in the four places changed; two not reached | finding 4; and one clause left, finding 3 |
| the bundle test's two ranges | holds | passes on the committed bundle: `c(61, 91)`, `c(86, 97)` |
| `recovery_run-fits.R compare` | holds | run, above |
| the skips, the example, the test moved to `test-utils.R` | holds | `test-utils.R`: 3 tests, 12 pass; the row `rich-fit-inext-floor` names `utils` and applies once |
| the reference list | holds for this title; the rule is wider than its case | finding 6 |
| the log's name | holds | `20261123_i14_bayesian_alignment_check.txt` |
| lines cited by `research/bayesian_alignment.md` after the fix | holds | `Rscript data-raw/bayesian_alignment_check.R` in the review copy, with the two PDFs: `PASS`, 53 rows for 53 choices |

## Checked, and not a finding

- **The tests at `220dc5d`.** `test-pk_fit_richness.R` (13 tests, 168 expectations),
  `test-pk_sim_richness.R` (47), `test-utils.R` (12), `test-recovery-richness-designs.R`
  (136), `test-recovery.R` (163), the live `test-recovery-richness.R` (113),
  `test-pk_diag_sample.R`, `test-fit-object.R`, `test-names.R`, `test-peek-package.R`: no
  failure, error or skip. `test-recovery-bundle.R` with the bundle built here: 423 pass and
  the 8 digest tests the brief names fail, nothing else.
- **All 536 mutation rows** apply exactly once at `220dc5d`, the planted file parses, each
  names a test file that exists, and no id is twice (replayed outside the script). Of the 32 rows
  on `R/recovery-richness.R`, 29 name the designs' file alone, so they cost seconds.
- **`devtools::document()`** changes nothing.
- **The logged-run script for richness, whole**: the numbers round 2 gives (3.5%, 1.9% and
  0.2% above the truth; 0.9485, 0.964, 0.967), from the same seed.
- **The figures**: the first and third were looked at. Each mark is named in its caption.
- **The reference list prints "Biometrics 43 (4): 783."** for Chao (1987), where the help
  page has 783-791. Crossref's record has the first page only, and `removal.bib` has carried
  the same entry since #12.
- **"Published"** in "a published camera-trap survey" has no citation on the page. Decision 18
  keeps the set's name out of the repo, so it was not checked and is not a finding.

## Not checked

- `R CMD check`, `lintr` and `pkgdown::check_pkgdown()` were not run, and the whole suite was
  not timed: the plan's Phase 5 has each.
- The whole mutation table was not run; that every row applies was replayed.
- `data-raw/richness_range.R` was read and not run: round 1 ran a cut copy, and since then
  only a comment in it has changed. `data-raw/vignette_bib.R` was not run (it reads Crossref);
  its two `gsub()` lines were run on titles written for the purpose.
- `recovery_tables.R` was not run whole (the brief says why): its table functions were called
  for richness from a copy cut before the rewrite.
- The rendered article was read as text, and at one width. The pkgdown site was not built.
- `research/recovery.md`'s richness section is not written yet, so CLAUDE.md's "The owner is
  told what was not taken (`research/recovery.md`)" has nothing to be read against.
