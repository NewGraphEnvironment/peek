# Code-check round 4, by enumeration: branch `13-activity-overlap-that-shows-it-recovers` (14855f3...413bfde)

## Checklist read

- The index (`checklist_index.txt`): whole, 1,073 lines and 346 headings (9 Python, 130 R, 73
  shell, 96 spatial, 38 `code-check.md`).
- `code-check.md` (38 headings): the prose of all 14 H3 under `## Mechanisms` (table rows and
  `<!-- evidence -->` blocks skipped); under "Rules that stand alone", "Documentation Staleness"
  and "An assertion that matches an interpolated value cannot see the claim around it" (the
  second with its evidence). Not read in full: 12 stand-alone, 6 Security, 4 Spreadsheets and
  PDFs.
- `code-check-r.md` (130 headings): four in full, with evidence: "`tolerance` in testthat is
  RELATIVE, so it pins a published figure far more loosely than it looks"; "Moving prose into a
  code chunk hides it from tools that scan the document"; "Rscript reads a script as it runs, so
  never edit a script while a run of it is in flight"; "A `data-raw/` script must load the source
  tree, not the installed package". The other 126 by the index's heading and first sentence.
- `code-check-python.md` (9), `code-check-shell.md` (73), `code-check-spatial.md` (96): by the
  index only. Nothing in the diff is Python or spatial.

Everything run was run in a clone of the checkout at 413bfde under `/tmp` (removed when done),
with `devtools::load_all()` or an install into a scratch library, and each planted defect in a
detached worktree of that clone. Nothing in the checkout was touched but this file.
`tests/testthat/test-recovery-overlap.R` was not run. The article was built as the brief says,
and a number given as "printed" is from that build. The fast test files (`pk_sim_overlap`,
`pk_fit_overlap`, `recovery-overlap-designs`, `pk_diag_convergence`, `pk_diag_boundary`,
`pk_diag_sample`, `pk_diag_gof`, `fit-object`, `recovery`, `names`, `peek-package`) have no
failure, error or skip; `recovery-bundle` has 8 red, all known (seven digests and the smoothing
bundle's `scores`).

## The enumeration

**How the list was built.** One script (`enumerate.py`, in the session's scratchpad; its rules
are these), run on the checkout at 413bfde:

1. For each file of the brief but the article, the lines the branch added or changed, by their
   line number at HEAD: `git diff -U0 14855f3...HEAD -- <file>`, each `+` line numbered from its
   hunk header.
2. Of those, the lines that are prose: a roxygen line, a comment (whole-line or trailing), a
   `test_that("...")` name, or, in a `.md`, any line of text. Adjacent prose lines are one block;
   a test name is a block of its own. `CLAUDE.md` is cut at "# Agent Operating Rules".
3. A block is a candidate where it matches one of five patterns: a number (digits, or a number
   word from one to ten, twice, half, hundred, thousand); a scope word (every, each, all, both,
   only, none, no, never, always, any, either, neither, nothing, whole, whatever, at least, at
   most, more than, fewer than, less than, up to, all but, from ... to ...); an equality with a
   package or a paper (equals, agrees, same, identical, gives, matches, a package's or an
   author's name); a verdict (meets, misses, inside, outside, narrowly, clearly, holds, covers,
   flags, fails, passes, within, past, reaches, clears); a direction (high, low, above, below,
   up, down, sharper, narrower, smaller, larger, nearest, before, after, first, last).
4. The article is walked whole, not by its diff (the file is new): every sentence of prose
   outside a chunk, split at sentence ends; inside a chunk every comment and every string of
   twelve characters or more that holds words (the captions, the column heads, the row names and
   the texts `words()` and `peaks()` build). A unit is a candidate by the same five patterns, or
   where it carries an inline `` `r ...` `` value.
5. The mutation rows are every `id = ..., what = ...` between the two section comments the brief
   names, on lines the branch added; each was then read by evaluating the script's `mutations`
   list in R, with the count of times each edit's source is found in its file (once, for all 75:
   70 named `ovl-*` and 5 for the shared pieces).

The script saw 575 blocks and kept 494. The 81 it dropped match no pattern: 38 units of the
article, 43 blocks elsewhere (three of them the whole of `data-raw/recovery_run-merge.R`'s
added comments, read and true of its code). A block that makes several claims was split by
hand into one row a claim (`119a`, `170c`), which makes 525 rows. Not in the brief's set, and
read anyway: the condition messages of the two new R files and of `predict()`, each against the
test that matches it.

**The count, by file and verdict.** A verdict is HELD (true, and a guard holds it over the set,
unit and direction it names), TRUE-UNGUARDED (true as checked here, no guard, and about fixed
code or a dated record), TRUE-UNGUARDED (data) (true as checked here, no guard, and about
numbers a run produces: each is written out under Findings), FAILS, or NO CLAIM (the pattern
matched and nothing is asserted: a definition, a heading, a reference, a usage line).

| file | blocks the script kept | claims | held | true, unguarded | true, unguarded, data | fails | no claim |
|---|---|---|---|---|---|---|---|
| `vignettes/overlap.Rmd` | 166 | 168 | 104 | 27 | 6 | 5 | 26 |
| `R/pk_fit_overlap.R` | 40 | 52 | 36 | 6 | 2 | 2 | 6 |
| `R/pk_sim_overlap.R` | 18 | 18 | 10 | 3 | 0 | 0 | 5 |
| `R/recovery-overlap.R` | 11 | 11 | 9 | 2 | 0 | 0 | 0 |
| `R/pk_diag_sample.R` | 1 | 1 | 1 | 0 | 0 | 0 | 0 |
| `R/pk_diag_gof.R` | 1 | 1 | 1 | 0 | 0 | 0 | 0 |
| `R/pk_diag_convergence.R` | 2 | 2 | 2 | 0 | 0 | 0 | 0 |
| `R/pk_diag_boundary.R` | 3 | 3 | 3 | 0 | 0 | 0 | 0 |
| `R/fit-object.R` | 5 | 5 | 4 | 1 | 0 | 0 | 0 |
| `R/recovery.R` | 1 | 1 | 1 | 0 | 0 | 0 | 0 |
| `data-raw/overlap_smoothing.R` | 9 | 12 | 6 | 4 | 0 | 0 | 2 |
| `data-raw/overlap_interval.R` | 7 | 7 | 4 | 1 | 0 | 0 | 2 |
| `data-raw/recovery_run.R` | 1 | 1 | 1 | 0 | 0 | 0 | 0 |
| `data-raw/recovery_tables.R` | 5 | 5 | 0 | 5 | 0 | 0 | 0 |
| `data-raw/vignette_bib.R` | 2 | 2 | 0 | 2 | 0 | 0 | 0 |
| `data-raw/logs/overlap_smoothing/README.md` | 3 | 3 | 0 | 2 | 0 | 0 | 1 |
| `data-raw/logs/overlap_interval/README.md` | 3 | 3 | 0 | 2 | 0 | 0 | 1 |
| `NEWS.md` | 1 | 6 | 6 | 0 | 0 | 0 | 0 |
| `README.md` | 4 | 4 | 3 | 1 | 0 | 0 | 0 |
| `CLAUDE.md` | 5 | 11 | 4 | 6 | 0 | 0 | 1 |
| `tests/testthat/test-pk_sim_overlap.R` | 14 | 14 | 12 | 1 | 0 | 1 | 0 |
| `tests/testthat/test-pk_fit_overlap.R` | 51 | 51 | 47 | 2 | 0 | 2 | 0 |
| `tests/testthat/test-recovery-overlap.R` | 15 | 18 | 8 | 9 | 0 | 1 | 0 |
| `tests/testthat/test-recovery-overlap-designs.R` | 32 | 32 | 28 | 2 | 0 | 0 | 2 |
| `tests/testthat/test-recovery-bundle.R` | 11 | 11 | 9 | 2 | 0 | 0 | 0 |
| `tests/testthat/test-recovery.R` | 1 | 1 | 1 | 0 | 0 | 0 | 0 |
| `tests/testthat/test-pk_diag_convergence.R` | 2 | 2 | 2 | 0 | 0 | 0 | 0 |
| `tests/testthat/test-pk_diag_boundary.R` | 2 | 2 | 2 | 0 | 0 | 0 | 0 |
| `tests/testthat/test-fit-object.R` | 2 | 2 | 2 | 0 | 0 | 0 | 0 |
| `tests/testthat/helper-fits.R` | 1 | 1 | 0 | 1 | 0 | 0 | 0 |
| `data-raw/recovery_mutate.R` | 75 | 75 | 73 | 0 | 0 | 2 | 0 |
| all | 494 | 525 | 379 | 79 | 8 | 13 | 46 |

## Every claim

`A:<n>` is a line of a `stopifnot()` in `vignettes/overlap.Rmd`; `T:<file>:<n>` a line of
`tests/testthat/test-<file>.R`; "its lines" are the test file the row is in. "Run here" and "read
here" are this round's own.

| id | file:line | the claim | what holds it | verdict |
|---|---|---|---|---|
| 1 | `vignettes/overlap.Rmd:4` | front matter: what the article covers | nothing asserted | NO CLAIM |
| 2 | `vignettes/overlap.Rmd:15-17` | comment: bundled by three scripts, 2,000 surveys a kind, example built live | A:36 holds the count the page prints; the comment's 2,000 is typed and is the bundle's | TRUE-UNGUARDED |
| 3 | `vignettes/overlap.Rmd:22-24` | comment: every cited key is in the .bib | A:28 | HELD |
| 4 | `vignettes/overlap.Rmd:45-49` | nine short names: three hours apart, twice the detections, 25, 100, 200, the same pattern | A:51 (the names are the bundle's designs), A:131-134 and A:138; T:recovery-overlap-designs:17-26 holds each design's facts | HELD |
| 5 | `vignettes/overlap.Rmd:66-67` | comment: a share is written as a percent | the code beside it | TRUE-UNGUARDED |
| 6 | `vignettes/overlap.Rmd:81` | comment: a peak's width at half its height | the formula: exp(k (cos t - 1)) = 1/2 | TRUE-UNGUARDED |
| 7 | `vignettes/overlap.Rmd:86` | `peaks()`: one peak at, peaks at, by the hour | the facts; every peak of every design is on a whole hour (0, 3, 4, 5, 6, 19, 20), so `clock()` rounds none | HELD |
| 8 | `vignettes/overlap.Rmd:101-111` | a camera trap records when | nothing asserted | NO CLAIM |
| 9 | `vignettes/overlap.Rmd:101-111` | times of day add up to a pattern | nothing asserted | NO CLAIM |
| 10 | `vignettes/overlap.Rmd:101-111` | why overlap matters to a decision | nothing asserted | NO CLAIM |
| 11 | `vignettes/overlap.Rmd:101-111` | 100% where active at the same times, 0% where never | T:pk_sim_overlap:77-79 | HELD |
| 12 | `vignettes/overlap.Rmd:101-111` | the method of Ridout and Linkie with one change | A:228 (`delta4 == 1.5`, `delta1 == 1.25`); T:pk_fit_overlap:106, 433-434 | HELD |
| 13 | `vignettes/overlap.Rmd:101-111` | checks run on every fit | `fit_checked()`; T:pk_fit_overlap:336-357 | HELD |
| 14 | `vignettes/overlap.Rmd:101-111` | each check passes or fails | the `pass` column | TRUE-UNGUARDED |
| 15 | `vignettes/overlap.Rmd:129` | comment: every fit flagged, three times as loose | A:130 (the guard is 2.5 times; the page prints the rounded ratio) | HELD |
| 16 | `vignettes/overlap.Rmd:132` | comment: below the floor, low, past the bar, nothing flagged | A:135-136 | HELD |
| 17 | `vignettes/overlap.Rmd:137` | comment: a truth of 100%, the interval almost never holds it | A:138 | HELD |
| 18 | `vignettes/overlap.Rmd:143-144` | 2,000 of each kind, every one fitted | A:36 (`reps`, `errors == 0`) | HELD |
| 19 | `vignettes/overlap.Rmd:146-153` | four kinds, right on average; 400 detections, 40% to 80%, one or two peaks, about 4 hours | A:55, A:127 (the farthest is 8.7 MCSE inside the bar), A:139; 4.07 hours computed | HELD |
| 20 | `vignettes/overlap.Rmd:146-153` | 77.9% at their farthest where the truth is 79.4% | computed from `far`; A:127 | HELD |
| 21 | `vignettes/overlap.Rmd:146-153` | the intervals hold the truth in 91% to 94% | computed; A:127 (the lowest, 0.9095, is 1.5 MCSE above 90%: 'narrowly' is said at line 505) | HELD |
| 22 | `vignettes/overlap.Rmd:154-161` | about 3 times as scattered with 25 detections | A:130-131 (3.44) | HELD |
| 23 | `vignettes/overlap.Rmd:154-161` | 100 or 200 detections: 75.1% and 77.0% where the truth is 79.4% | A:133-136 reads `hundred$a` and `two_hundred$b` only; T:recovery-overlap-designs:20-23 holds both patterns of both | HELD |
| 24 | `vignettes/overlap.Rmd:154-161` | the same pattern: 93.3% at 400, the interval holds the truth in 0.4% | computed; A:138 | HELD |
| 25 | `vignettes/overlap.Rmd:162-164` | the checks flag the first and not the others; fewer than 50 is flagged | A:130, A:136, A:138; T:pk_fit_overlap:347-351 | HELD |
| 26 | `vignettes/overlap.Rmd:162-164` | no check can see an estimate low because the truth is high | no check reads a truth; A:136, A:138 | HELD |
| 27 | `vignettes/overlap.Rmd:162-164` | a fit can pass every check and still be off | A:135-136 | HELD |
| 28 | `vignettes/overlap.Rmd:166-168` | nine kinds of survey in the two tables | A:51, A:55 (4 and 5) | HELD |
| 29 | `vignettes/overlap.Rmd:172-173` | legend labels | nothing asserted | NO CLAIM |
| 30 | `vignettes/overlap.Rmd:184-188` | figure 1's caption: open circle the truth, filled dot the average over 2,000, blue and red | the chunk's shapes (1, 16) and colours by `kind`; A:36 | HELD |
| 31 | `vignettes/overlap.Rmd:211` | four words | four bullets follow | TRUE-UNGUARDED |
| 32 | `vignettes/overlap.Rmd:213` | a detection | a definition | NO CLAIM |
| 33 | `vignettes/overlap.Rmd:214-215` | a time of day | a definition | NO CLAIM |
| 34 | `vignettes/overlap.Rmd:214-215` | 23:00 and 01:00 are two hours apart | arithmetic | TRUE-UNGUARDED |
| 35 | `vignettes/overlap.Rmd:216-217` | an activity pattern | a definition | NO CLAIM |
| 36 | `vignettes/overlap.Rmd:218-221` | overlap is the area under the lower of the two patterns | T:pk_sim_overlap:72-88 | HELD |
| 37 | `vignettes/overlap.Rmd:218-221` | 100% where the patterns are the same, 0% where never active together | T:pk_sim_overlap:77-79 | HELD |
| 38 | `vignettes/overlap.Rmd:218-221` | its name is the coefficient of overlapping | the paper's term (its text read here) | TRUE-UNGUARDED |
| 39 | `vignettes/overlap.Rmd:223-225` | 60% is 0.6; 06:00 is 2 * pi * 6 / 24 | arithmetic | TRUE-UNGUARDED |
| 40 | `vignettes/overlap.Rmd:231-241` | two steps | the code's two steps | TRUE-UNGUARDED |
| 41 | `vignettes/overlap.Rmd:231-241` | each detection a hump, the humps added | T:pk_fit_overlap:66-76 | HELD |
| 42 | `vignettes/overlap.Rmd:231-241` | the width from Taylor's rule as Ridout and Linkie apply it | T:pk_fit_overlap:100-116; the paper's equation 6 and its largest of three concentrations (read here) | HELD |
| 43 | `vignettes/overlap.Rmd:231-241` | then the overlap is read off | the code's second step | TRUE-UNGUARDED |
| 44 | `vignettes/overlap.Rmd:231-241` | fewer than 50 of either: the area the two patterns share | T:pk_fit_overlap:137-144; A:94 | HELD |
| 45 | `vignettes/overlap.Rmd:231-241` | 50 or more of each: read at the detections | T:pk_fit_overlap:147-156 | HELD |
| 46 | `vignettes/overlap.Rmd:231-241` | the paper: the first for small samples, the second for large, no count; 50 is the overlap package's | the paper ('generally best to use the first for small sample sizes and the fourth for large') and the help page of `overlapEst()` ('recommended if both samples are larger then 50'), both read here. At exactly 50 that wording gives estimator 1 and peek gives 4 (decision 17) | TRUE-UNGUARDED |
| 47 | `vignettes/overlap.Rmd:243-246` | one thing differs from the paper | row 48 | HELD |
| 48 | `vignettes/overlap.Rmd:243-246` | the rule's measure of narrowness times 1.5, where the paper uses it as it is | A:228; T:pk_fit_overlap:106; the paper's c = 1.0 for its fourth estimator (read here) | HELD |
| 49 | `vignettes/overlap.Rmd:243-246` | a pointer to the section below | nothing asserted | NO CLAIM |
| 50 | `vignettes/overlap.Rmd:248` | three things taken as given | three bullets follow | TRUE-UNGUARDED |
| 51 | `vignettes/overlap.Rmd:250` | each detection its own event | an assumption, stated | NO CLAIM |
| 52 | `vignettes/overlap.Rmd:251-253` | one pattern over places and dates | an assumption, stated | NO CLAIM |
| 53 | `vignettes/overlap.Rmd:251-253` | pooling places makes two species look more alike (Ridout and Linkie) | the paper: 'pooling the data across sites substantially overestimates the extent of overlap within areas' (read here) | TRUE-UNGUARDED |
| 54 | `vignettes/overlap.Rmd:257-262` | no model behind this estimate, unlike the others | T:pk_fit_overlap:53-60 | HELD |
| 55 | `vignettes/overlap.Rmd:257-262` | Gelman et al. p. 96: the less satisfactory way | research/bayesian_alignment.md:616 quotes the sentence, and data-raw/bayesian_alignment_check.R holds the quote and the page | HELD |
| 56 | `vignettes/overlap.Rmd:257-262` | the only way an estimate of this kind allows | an argument | NO CLAIM |
| 57 | `vignettes/overlap.Rmd:264` | heading | nothing asserted | NO CLAIM |
| 58 | `vignettes/overlap.Rmd:266-269` | the data are two lists of times of day | T:pk_sim_overlap:9-15 | HELD |
| 59 | `vignettes/overlap.Rmd:266-269` | one species at midnight, the other at dawn and dusk, 400 of each | A:290-291 | HELD |
| 60 | `vignettes/overlap.Rmd:266-269` | the first six detections of each | `head()` | TRUE-UNGUARDED |
| 61 | `vignettes/overlap.Rmd:296-299` | 269 and 96 in the six hours around midnight | computed (hours 21 to 02); A:292 | HELD |
| 62 | `vignettes/overlap.Rmd:296-299` | the two patterns overlap by 51.5% | computed; A:291 | HELD |
| 63 | `vignettes/overlap.Rmd:303-304` | figure 2's caption | computed; A:290 | HELD |
| 64 | `vignettes/overlap.Rmd:317` | the fit takes the two lists and nothing else | the signature | TRUE-UNGUARDED |
| 65 | `vignettes/overlap.Rmd:341-352` | 56.3% where the truth is 51.5%, 51.0% to 61.7% | computed; A:333-334 | HELD |
| 66 | `vignettes/overlap.Rmd:341-352` | a bootstrap, 999 times | A:334 | HELD |
| 67 | `vignettes/overlap.Rmd:341-352` | between the 2.5% cut-offs, moved by how far the average sits from the estimate | T:pk_fit_overlap:229-232 | HELD |
| 68 | `vignettes/overlap.Rmd:341-352` | the draws mostly sit a little below the estimate | T:pk_fit_overlap:230, one fit. Run here: the draws' mean is below the estimate in 59 of 60 fits of this survey (58% of draws) and 60 of 60 at the top of the range (72%) | TRUE-UNGUARDED (data) |
| 69 | `vignettes/overlap.Rmd:341-352` | a pointer | nothing asserted | NO CLAIM |
| 70 | `vignettes/overlap.Rmd:341-352` | the interval changes from run to run unless a seed is set | T:pk_fit_overlap:312-322 | HELD |
| 71 | `vignettes/overlap.Rmd:362` | comment: the curve closed at 24:00 | the code beside it | TRUE-UNGUARDED |
| 72 | `vignettes/overlap.Rmd:366` | comment: a share of the day's activity in each hour | the code beside it | TRUE-UNGUARDED |
| 73 | `vignettes/overlap.Rmd:373-377` | figure 3's caption: 57.2% shaded, the estimate 56.3% read at the detections | computed from what is shaded; A:369 | HELD |
| 74 | `vignettes/overlap.Rmd:393` | each asks one question | nothing asserted | NO CLAIM |
| 75 | `vignettes/overlap.Rmd:397-402` | the six questions; at least 50 detections | computed from `switch_at`; A:404 | HELD |
| 76 | `vignettes/overlap.Rmd:408-409` | the six checks returned | A:335 | HELD |
| 77 | `vignettes/overlap.Rmd:413-418` | four of the six are not run, each says why in its row | A:335; T:pk_fit_overlap:343-355 (the `note`, which the article's table does not show) | HELD |
| 78 | `vignettes/overlap.Rmd:413-418` | the first three ask about a search | A:404 (their order) | HELD |
| 79 | `vignettes/overlap.Rmd:413-418` | the last has no model to produce data | T:pk_fit_overlap:355 | HELD |
| 80 | `vignettes/overlap.Rmd:413-418` | the two counts pass here | A:335 | HELD |
| 81 | `vignettes/overlap.Rmd:413-418` | what a pass means | nothing asserted | NO CLAIM |
| 82 | `vignettes/overlap.Rmd:413-418` | 'Where does it break?' has surveys that pass both and run low | A:135-136 | HELD |
| 83 | `vignettes/overlap.Rmd:422-426` | one survey says little | nothing asserted | NO CLAIM |
| 84 | `vignettes/overlap.Rmd:422-426` | each kind simulated 2,000 times, 200 draws a fit | A:36, A:76 | HELD |
| 85 | `vignettes/overlap.Rmd:422-426` | two numbers summarise the result | nothing asserted | NO CLAIM |
| 86 | `vignettes/overlap.Rmd:428-431` | bias: any one survey high or low by chance | a definition | NO CLAIM |
| 87 | `vignettes/overlap.Rmd:428-431` | over 2,000 surveys the chance cancels | a definition | NO CLAIM |
| 88 | `vignettes/overlap.Rmd:428-431` | the tables put the truth and the average side by side | the tables' columns | TRUE-UNGUARDED |
| 89 | `vignettes/overlap.Rmd:432-434` | coverage defined | a definition | NO CLAIM |
| 90 | `vignettes/overlap.Rmd:432-434` | it should be near 95% | a definition | NO CLAIM |
| 91 | `vignettes/overlap.Rmd:432-434` | well below, well above | a definition | NO CLAIM |
| 92 | `vignettes/overlap.Rmd:442` | the conditions are a rule about the survey | A:139; T:recovery-overlap-designs:35-39 | HELD |
| 93 | `vignettes/overlap.Rmd:444` | at least 400 detections | A:139 | HELD |
| 94 | `vignettes/overlap.Rmd:445` | a true overlap from 40% to 80% | A:139 | HELD |
| 95 | `vignettes/overlap.Rmd:446-447` | one or two peaks, none narrower than about 4 hours | A:139, A:439 | HELD |
| 96 | `vignettes/overlap.Rmd:449-451` | the range and the limits on the peaks were set before any result | the plan at its baseline commit 728c732 has both | HELD |
| 97 | `vignettes/overlap.Rmd:449-451` | the number of detections came from the measurement, by a rule written before it | the plan at 773a0ff; the rule in code at 061330f, the commit the run's log names | HELD |
| 98 | `vignettes/overlap.Rmd:453-459` | the surveys in the table below meet those conditions | T:recovery-overlap-designs:42-44; A:55 | HELD |
| 99 | `vignettes/overlap.Rmd:453-459` | within 2 percentage points: 49.5% to 53.5% | computed; A:128, A:439 | HELD |
| 100 | `vignettes/overlap.Rmd:453-459` | not 2% of the truth: 50.5% to 52.6% | computed | HELD |
| 101 | `vignettes/overlap.Rmd:453-459` | coverage at least 90% | computed from the bar | HELD |
| 102 | `vignettes/overlap.Rmd:470-473` | table 2's row names | as row 4 | HELD |
| 103 | `vignettes/overlap.Rmd:481-482` | table 2's caption: each simulated 2,000 times | A:36 | HELD |
| 104 | `vignettes/overlap.Rmd:489` | comment: how far inside the coverage bar | the code beside it | TRUE-UNGUARDED |
| 105 | `vignettes/overlap.Rmd:494` | comment: the two are of different surveys | the code beside it; data-raw/overlap_interval.R:87-89 | TRUE-UNGUARDED |
| 106 | `vignettes/overlap.Rmd:502-514` | every row meets both bars, no failed check | A:488 | HELD |
| 107 | `vignettes/overlap.Rmd:502-514` | leans up below 70% (three surveys), down near 80% | A:488; each lean is 8.6 to 24 MCSE from none | HELD |
| 108 | `vignettes/overlap.Rmd:502-514` | coverage clears its bar narrowly: 91.0% | the adverb is computed (1.48 MCSE) and the sentence reads true with either | HELD |
| 109 | `vignettes/overlap.Rmd:502-514` | 200 draws here, 999 unless told otherwise | A:76, A:228, A:497 | HELD |
| 110 | `vignettes/overlap.Rmd:502-514` | the first survey again with 999: 93.4% against 91.5% of another set at 200 | A:497 | HELD |
| 111 | `vignettes/overlap.Rmd:502-514` | 1.8 times its standard error, short of 2; the interval holds at the larger number | A:498 (a difference of 2 or more stops the build; at 999 the coverage is 4.3 MCSE above the bar) | HELD |
| 112 | `vignettes/overlap.Rmd:516` | heading | nothing asserted | NO CLAIM |
| 113 | `vignettes/overlap.Rmd:529` | comment: the values of c inside the bar from the floor up | A:547 | HELD |
| 114 | `vignettes/overlap.Rmd:533-534` | comment: the rule's tie, twice the larger Monte Carlo standard error | R/recovery-overlap.R:62, the same expression | HELD |
| 115 | `vignettes/overlap.Rmd:539` | comment: the pairs at 200 detections, in range | A:546 | HELD |
| 116 | `vignettes/overlap.Rmd:549` | comment: the paper's worst pair low at 100, high at 200 and 400 | A:550 | HELD |
| 117 | `vignettes/overlap.Rmd:551` | comment: at 400 past the bar by less than two standard errors | A:552 | HELD |
| 118 | `vignettes/overlap.Rmd:562-573` | with the paper's smoothing the estimate is overlap's and the pattern activity's | T:pk_fit_overlap:413-420, 429-434, 451-452. Run here at c = 1 against `overlapEst()`'s default: 0.49993 both | HELD |
| 119a | `vignettes/overlap.Rmd:562-573` | past 140 detections in all, overlap reads 128 times of day | overlap's source, read here: `n > n.grid * 1.1` on both samples together. Run here: 5e-07 apart at 140, 1e-04 to 4.5e-04 at 141 | TRUE-UNGUARDED |
| 119b | `vignettes/overlap.Rmd:562-573` | then the fourth decimal for patterns like those above, the third for sharp peaks | T:pk_fit_overlap:439-440 and 446-447, one survey each. Run here, 60 surveys each: the standard designs 3e-05 to 5.8e-04; the article's own Sharp peaks survey 2.4e-04 to 7.3e-04, never 1e-03; two sharp patterns an hour apart 1.4e-03 to 3.6e-03. True as the size at its largest | HELD |
| 119c | `vignettes/overlap.Rmd:562-573` | it also misses the bar above | A:544 (`!any(paper$inside)`); T:recovery-bundle:311-312; the margin is said at line 589 | HELD |
| 120 | `vignettes/overlap.Rmd:562-573` | 45 pairs, 1,000 surveys, 100, 200 and 400 detections, each estimated four times | A:543-547; data-raw/overlap_smoothing.R:76-80 | HELD |
| 121 | `vignettes/overlap.Rmd:562-573` | for the 25 pairs from 40% to 80%, the worst pair | A:543; T:recovery-bundle:296-305 | HELD |
| 122 | `vignettes/overlap.Rmd:578` | a column head | nothing asserted | NO CLAIM |
| 123 | `vignettes/overlap.Rmd:581-583` | table 3's caption | A:544; `cell()` | HELD |
| 124 | `vignettes/overlap.Rmd:588-607` | the paper's worst pair more than 2 points off at every number, at 400 only just | A:546, A:552 (2 standard errors or more at 400 stops the build) | HELD |
| 125 | `vignettes/overlap.Rmd:588-607` | at 200 and 400 a pair the estimate puts too high | A:550 | HELD |
| 126 | `vignettes/overlap.Rmd:588-607` | narrower humps bring that down, and push the estimate low where the overlap is high | no guard. The bundle: `night_2` x `dusk_uneven` falls with c at every size (0.0206, 0.0155, 0.0120, 0.0074 at 400) and `dusk_even` x `dusk_wide` from -0.0066 to -0.0174, on the same surveys | TRUE-UNGUARDED (data) |
| 127 | `vignettes/overlap.Rmd:588-607` | at 100 the worst pair is one of those, low at every smoothing | A:550; it is one pair at all four, with a true overlap of 0.794 | HELD |
| 128 | `vignettes/overlap.Rmd:588-607` | the rule: some smoothing puts every pair within the bar | A:545 reads `sm$worst`, which is built from the 25 pairs in range. Of the 45 simulated, 44 are within the bar at 400 and 1.5 | FAILS |
| 129 | `vignettes/overlap.Rmd:588-607` | 400 detections, where three of the four smoothings are within the bar; 1.5, 1.3 points off | A:545-547, on the 25 in range. On the 45, one of the four is | FAILS |
| 130 | `vignettes/overlap.Rmd:588-607` | that choice was made narrowly: just past what the rule counts as a tie | A:547 holds `tie_clear > 0` and not `< 2`: the adverb is computed and the words after it are not | FAILS |
| 131 | `vignettes/overlap.Rmd:588-607` | at 200: 24 of the 25 within the bar; two species with two peaks each, 79.4%, 76.7% | A:546 holds the count, the direction and a truth above 79%; which pair it is has no guard (it is `dusk_even` x `dusk_wide`, two peaks each) | TRUE-UNGUARDED (data) |
| 132 | `vignettes/overlap.Rmd:609-611` | with 50 or more, not the number overlap gives for the same estimator by default | A:228; `overlapEst()`'s default `adjust` of 1 for it, read here | HELD |
| 133 | `vignettes/overlap.Rmd:609-611` | overlap gives it with adjust = 1 / 1.5, but for its grid | T:pk_fit_overlap:433-447 | HELD |
| 134 | `vignettes/overlap.Rmd:617-619` | the three intervals named | A:623; T:pk_fit_overlap:251-257 | HELD |
| 135 | `vignettes/overlap.Rmd:631` | comment: the reflected interval's misses | the code beside it | TRUE-UNGUARDED |
| 136 | `vignettes/overlap.Rmd:638-642` | three were tried on the four surveys in the table above, 2,000 of each, separate from the one behind that table | A:623, A:627 hold the surveys and the count. The table above this sentence is table 3 | FAILS |
| 137 | `vignettes/overlap.Rmd:638-642` | the rule written first: lowest coverage highest, among those that reach 90% on every one | plan decision 10 at 728c732; T:recovery-overlap-designs:185-209. The tie step it leaves out chose nothing here | HELD |
| 138 | `vignettes/overlap.Rmd:647` | column heads | nothing asserted | NO CLAIM |
| 139 | `vignettes/overlap.Rmd:649-650` | table 4's caption: three intervals from the same draws, four kinds of survey | A:623; data-raw/overlap_interval.R:72-75 | HELD |
| 140 | `vignettes/overlap.Rmd:655-659` | only the last reaches 90% on all four, narrowly; the one a fit reports | A:624-625, A:95; the adverb computed (1.2 MCSE) | HELD |
| 141 | `vignettes/overlap.Rmd:655-659` | the second misses on two of the four, narrowly too, so the choice could go the other way | A:635 holds two misses; nothing holds either adverb at 'narrowly', which 'too' and 'so' need | FAILS |
| 142 | `vignettes/overlap.Rmd:655-659` | the first falls to 82.1% near the top of the range, where the estimate and the draws both lean low | A:626 and A:488 hold the survey and the estimate. The draws have no guard: run here, their mean is below the estimate in 60 of 60 fits | TRUE-UNGUARDED (data) |
| 143 | `vignettes/overlap.Rmd:670` | each row below misses at least one condition | T:recovery-overlap-designs:45-51; A:55 | HELD |
| 144 | `vignettes/overlap.Rmd:674-676` | table 5's row names | A:131-134 | HELD |
| 145 | `vignettes/overlap.Rmd:678` | sharp peaks: 400 of each, species b's two peaks about 1.6 hours across | T:recovery-overlap-designs:24-25 (both at a concentration of 30, 400 and 400) | HELD |
| 146 | `vignettes/overlap.Rmd:681` | the same pattern twice: 400 of each, both with one peak at 00:00 | T:recovery-overlap-designs:26 | HELD |
| 147 | `vignettes/overlap.Rmd:693` | table 5's caption | A:36 | HELD |
| 148 | `vignettes/overlap.Rmd:697-703` | few: 53.4% where the truth is 51.5%; about 10 points against 3 | computed; A:131 | HELD |
| 149 | `vignettes/overlap.Rmd:697-703` | every one of these fits is flagged by the counts | A:130 | HELD |
| 150 | `vignettes/overlap.Rmd:704-712` | the two patterns of the last row of the table of surveys that meet the conditions | T:recovery-overlap-designs:20-23; A:475 | HELD |
| 151 | `vignettes/overlap.Rmd:704-712` | low by more the fewer there are: 75.1% at 100, 77.0% at 200 | A:135 | HELD |
| 152 | `vignettes/overlap.Rmd:704-712` | no check flags either | A:136 | HELD |
| 153 | `vignettes/overlap.Rmd:704-712` | not every pair does this: 24 of the 25 within the bar at 200 | A:546 | HELD |
| 154 | `vignettes/overlap.Rmd:713-715` | sharp peaks did no harm here: 22.9% where the truth is 22.1% | A:665 holds the average and the flags. The coverage beside it in the table, 92.1%, has no guard (3.5 MCSE above 90%) | TRUE-UNGUARDED (data) |
| 155 | `vignettes/overlap.Rmd:716-721` | an overlap that is truly 100% is below it in every survey | no guard, and the bundle keeps no largest estimate. Run here: 400 surveys, largest 0.972 | TRUE-UNGUARDED (data) |
| 156 | `vignettes/overlap.Rmd:716-721` | the interval holds 100% in 0.4% of surveys | computed; A:138 | HELD |
| 157 | `vignettes/overlap.Rmd:716-721` | no check can flag it | A:138 | HELD |
| 158 | `vignettes/overlap.Rmd:716-721` | at 400 detections, near 93% with an interval short of 100% | computed, from one pattern. Run here on the ten patterns of the smoothing run and the sharp one: 91.7% to 93.7% | HELD |
| 159 | `vignettes/overlap.Rmd:729-734` | four things | four sentences follow | TRUE-UNGUARDED |
| 160 | `vignettes/overlap.Rmd:729-734` | no survey has detections in bursts | the simulator draws each detection alone | TRUE-UNGUARDED |
| 161 | `vignettes/overlap.Rmd:729-734` | none pools places or seasons | each design has one pattern a species | TRUE-UNGUARDED |
| 162 | `vignettes/overlap.Rmd:729-734` | none has three or more peaks | T:recovery-overlap-designs:120 and the designs' facts | TRUE-UNGUARDED |
| 163 | `vignettes/overlap.Rmd:729-734` | the interval checked only on the nine kinds, none below 22%; the smoothing down to 7% | A:726; the lowest truth is 0.2205 | HELD |
| 164 | `vignettes/overlap.Rmd:738-739` | every survey is simulated by `pk_sim_overlap()` | the three scripts and the chunk call it | TRUE-UNGUARDED |
| 165 | `vignettes/overlap.Rmd:738-739` | the date the results were built | computed | HELD |
| 166 | `vignettes/overlap.Rmd:740-745` | checked against overlap (the same number, or the third or fourth decimal) and activity | T:pk_fit_overlap:408-452 | HELD |
| 167 | `R/pk_fit_overlap.R:1` | title | nothing asserted | NO CLAIM |
| 168 | `R/pk_fit_overlap.R:3-6` | the overlap is the area the two patterns share | true where the scarcer species has fewer than 50 detections (T:pk_fit_overlap:137-144). With 50 or more the estimate is read at the detections: 56.3% against an area of 57.2% in the article's survey | FAILS |
| 169a | `R/pk_fit_overlap.R:8-18` | a von Mises kernel at every detection, by Taylor's rule at the largest of three concentrations | T:pk_fit_overlap:66-76, 100-116 | HELD |
| 169b | `R/pk_fit_overlap.R:8-18` | below 50: the area on 512 times of day; 50 or more: read at the detections | T:pk_fit_overlap:72, 137-156 | HELD |
| 169c | `R/pk_fit_overlap.R:8-18` | the count of 50 is the overlap package's; the paper states none | both read here (row 46) | TRUE-UNGUARDED |
| 170a | `R/pk_fit_overlap.R:20-29` | the concentration is 1.5 times Taylor's rule; the paper uses the rule as it is | T:pk_fit_overlap:106 | HELD |
| 170b | `R/pk_fit_overlap.R:20-29` | the paper's value: 0.02 or more from the truth for some pairs at 100, 200 and 400 | A:546, the same bundle (0.0292, 0.0253, 0.0206). At 400 it is 0.61 MCSE past 0.02: true to the two decimals written across two standard errors either way | HELD |
| 170c | `R/pk_fit_overlap.R:20-29` | at 1.5 every pair from 0.4 to 0.8 averaged within 0.014 at 400 | nothing: the number is typed here and in man/. The bundle has 0.01308, 1.0 MCSE inside 0.014 | TRUE-UNGUARDED (data) |
| 170d | `R/pk_fit_overlap.R:20-29` | `overlapEst()` gives this with adjust = 1 / 1.5, and the paper's with its default, at each detection | T:pk_fit_overlap:433-434 | HELD |
| 170e | `R/pk_fit_overlap.R:20-29` | past 140 in all it reads 128 times of day: the fourth decimal, the third for sharp peaks | as row 119b | HELD |
| 171 | `R/pk_fit_overlap.R:31-32` | times of day are radians: 0 and 2 * pi are midnight | T:pk_fit_overlap:93-97 | HELD |
| 172a | `R/pk_fit_overlap.R:36-44` | one row; the standard deviation of the draws; quantiles moved and kept inside 0 and 1 | T:pk_fit_overlap:227-232, 292-309 | HELD |
| 172b | `R/pk_fit_overlap.R:36-44` | the draws' estimates mostly sit below the estimate | as row 68 | TRUE-UNGUARDED (data) |
| 172c | `R/pk_fit_overlap.R:36-44` | `nboot = 0` gives the estimate alone; a seed reproduces the interval | T:pk_fit_overlap:312-331 | HELD |
| 173 | `R/pk_fit_overlap.R:48-52` | no likelihood: `loglik` and `aic` are `NA`, nothing to predict, no goodness-of-fit check | T:pk_fit_overlap:53-60, 355 | HELD |
| 174a | `R/pk_fit_overlap.R:56-61` | `detections_a` and `detections_b` fail below 50 | T:pk_fit_overlap:347-351 for species b. Species a failing is held only by the live file (T:recovery-overlap:179) and A:130: see the finding on `ovl-check-floor` | HELD |
| 174b | `R/pk_fit_overlap.R:56-61` | the convergence rows and the goodness-of-fit row are not run and each says why; no boundary row | T:pk_fit_overlap:343-345, 355 | HELD |
| 174c | `R/pk_fit_overlap.R:56-61` | an overlap that is truly 1 is estimated below 1, and no check sees it | T:recovery-overlap:228-231 (the live file) | HELD |
| 175 | `R/pk_fit_overlap.R:63-67` | the arguments: radians from 0 to 2 * pi, two or more, none missing; 999 draws | T:pk_fit_overlap:369-399 | HELD |
| 176 | `R/pk_fit_overlap.R:69-73` | what a fit returns | T:pk_fit_overlap:39-59, 70-74, 217 | HELD |
| 177 | `R/pk_fit_overlap.R:75-78` | reference: Ridout and Linkie | the DOI is the one data-raw/vignette_bib.R resolves | NO CLAIM |
| 178 | `R/pk_fit_overlap.R:80-82` | reference: Taylor | the DOI is the one data-raw/vignette_bib.R resolves | NO CLAIM |
| 179 | `R/pk_fit_overlap.R:84-93` | see also; the example | run by `R CMD check` | NO CLAIM |
| 180 | `R/pk_fit_overlap.R:95-96` | example comment | run by `R CMD check` | NO CLAIM |
| 181 | `R/pk_fit_overlap.R:98-99` | example comment | run by `R CMD check` | NO CLAIM |
| 182 | `R/pk_fit_overlap.R:107-108` | comment: with fewer, the tail holds less than one resample | T:pk_fit_overlap:395-400; 39 x 0.025 is 0.975 | HELD |
| 183 | `R/pk_fit_overlap.R:132-133` | comment: a positive `nsim`, so the row gives the model's own reason | T:pk_fit_overlap:355 | HELD |
| 184 | `R/pk_fit_overlap.R:137-138` | comment: times checked; 2 * pi is midnight | T:pk_fit_overlap:93-97, 369-382 | HELD |
| 185 | `R/pk_fit_overlap.R:162-164` | comment: the count is the overlap package's; the paper gives a direction and no count | T:pk_fit_overlap:150; both read here | HELD |
| 186a | `R/pk_fit_overlap.R:167-172` | comment: 1.25 for estimator 1 is the paper's | T:pk_fit_overlap:105-106; the paper's 'c = 1.25' (read here) | HELD |
| 186b | `R/pk_fit_overlap.R:167-172` | comment: at the paper's 1 the mean was 0.02 or more for some pair at every number tried | A:546 (as row 170b) | HELD |
| 186c | `R/pk_fit_overlap.R:167-172` | comment: 1.5 chosen by a rule written before the run, held by the bundle test | T:recovery-bundle:307-310; the plan and the log's commit | HELD |
| 187 | `R/pk_fit_overlap.R:175-181` | comment: the three intervals; the last is overlap's `basic0`; the last two kept inside 0 and 1 | T:pk_fit_overlap:251-265; `overlap::bootCI()` read here: `basic0` is the percentile less the draws' bias | HELD |
| 188 | `R/pk_fit_overlap.R:192-195` | comment: the one a fit reports, by a rule written before any was measured; the highest lowest coverage | plan decision 10 at 728c732; T:recovery-bundle:358-360 | HELD |
| 189 | `R/pk_fit_overlap.R:198-200` | comment: past about 1.5e5 R returns a scaled Bessel function of 0 | run here: `besselI(x, 0, expon.scaled = TRUE)` is 0.00126 at 1e5 and 0 at 100,001 and above | FAILS |
| 190 | `R/pk_fit_overlap.R:204-205` | comment: A_k is the kth moment's length | the identity | TRUE-UNGUARDED |
| 191 | `R/pk_fit_overlap.R:210-214` | comment: Newton from a table, then `uniroot()` for any not settled | T:pk_fit_overlap:119-134 | HELD |
| 192 | `R/pk_fit_overlap.R:216-217` | comment: the slope of A_k | derived here: A_(k-1) - (k / kappa) A_k - A_k A_1 | TRUE-UNGUARDED |
| 193 | `R/pk_fit_overlap.R:259-260` | comment: where Newton's method starts | the code beside it | TRUE-UNGUARDED |
| 194 | `R/pk_fit_overlap.R:266-268` | comment: Taylor's rule times `smooth`; the Bessel scales cancel | T:pk_fit_overlap:107-109; the paper's equation 6 (read here) | HELD |
| 195 | `R/pk_fit_overlap.R:275-276` | comment: terms under 1e-12 are left out | exp(-27.7) is 9.4e-13; T:pk_fit_overlap:75-76 | HELD |
| 196 | `R/pk_fit_overlap.R:281-283` | comment: the basis, grown once for all that follow | T:pk_fit_overlap:198-217 | HELD |
| 197 | `R/pk_fit_overlap.R:311-313` | comment: the moments by each detection's weight | T:pk_fit_overlap:204-207 | HELD |
| 198 | `R/pk_fit_overlap.R:318-324` | comment: the series equals the kernel sum to rounding; six concentrations in one call | T:pk_fit_overlap:75-76 | HELD |
| 199 | `R/pk_fit_overlap.R:335` | comment: the basis grows and the moments are taken again | T:pk_fit_overlap:75-76, 204-207 (the by-hand tests that caught it, findings.md) | HELD |
| 200 | `R/pk_fit_overlap.R:348-349` | comment: both densities at a set of times | the code beside it | TRUE-UNGUARDED |
| 201 | `R/pk_fit_overlap.R:357-360` | comment: estimator 1 by the trapezoidal rule, estimator 4 capped at 1 | T:pk_fit_overlap:141-152 | HELD |
| 202 | `R/pk_fit_overlap.R:367-369` | comment: read only at the detections a resample drew | T:pk_fit_overlap:204-217, 281 | HELD |
| 203 | `R/pk_fit_overlap.R:382-383` | comment: right to about 1e-12, so held at 0 and 1 | T:pk_fit_overlap:275-289; the planted defect here gives -4.6e-13 | HELD |
| 204 | `R/pk_fit_overlap.R:388-390` | comment: a resample carried as counts | T:pk_fit_overlap:198-217 | HELD |
| 205 | `R/pk_fit_overlap.R:398` | comment: three terms to read the moments from | the code beside it | TRUE-UNGUARDED |
| 206 | `R/pk_fit_overlap.R:437-438` | comment: no fitted model, so no survey to simulate | T:pk_fit_overlap:355 | HELD |
| 207 | `R/pk_sim_overlap.R:1` | title | nothing asserted | NO CLAIM |
| 208 | `R/pk_sim_overlap.R:3-6` | draws two species' times where the truth is known | T:pk_sim_overlap:4-20 | HELD |
| 209 | `R/pk_sim_overlap.R:8-13` | radians; a von Mises peak; a concentration of 0 is even; `weight` the share | T:pk_sim_overlap:23-39, 51-57 | HELD |
| 210 | `R/pk_sim_overlap.R:15-20` | the true overlap: the area under the lower density, 1 and 0, on 65,536 times, as 1 less half the area between | T:pk_sim_overlap:72-96; `n_grid = 2^16` | HELD |
| 211 | `R/pk_sim_overlap.R:22-25` | the arguments | T:pk_sim_overlap:109-129 | HELD |
| 212 | `R/pk_sim_overlap.R:27-30` | times from 0 up to but not 2 * pi; the `truth` attribute | T:pk_sim_overlap:15-19 | HELD |
| 213 | `R/pk_sim_overlap.R:32-34` | reference: Best and Fisher | nothing asserted | NO CLAIM |
| 214 | `R/pk_sim_overlap.R:36-38` | reference: Ridout and Linkie | nothing asserted | NO CLAIM |
| 215 | `R/pk_sim_overlap.R:40-47` | example: dawn and dusk (05:00 and 19:00) | 2 * pi * c(5, 19) / 24 | TRUE-UNGUARDED |
| 216 | `R/pk_sim_overlap.R:49-51` | example comment | run by `R CMD check` | NO CLAIM |
| 217 | `R/pk_sim_overlap.R:53-54` | example comment | run by `R CMD check` | NO CLAIM |
| 218 | `R/pk_sim_overlap.R:73-74` | comment: a pattern checked | T:pk_sim_overlap:117-127 | HELD |
| 219 | `R/pk_sim_overlap.R:110` | comment: a pattern's density | T:pk_sim_overlap:81-88 | HELD |
| 220 | `R/pk_sim_overlap.R:119-124` | comment: exactly 1 against itself; a peak too sharp, or past about 1e5, is refused | T:pk_sim_overlap:77-78, 129; the Bessel function is 0 from just past 1e5 (run here) | HELD |
| 221 | `R/pk_sim_overlap.R:137` | comment: each detection belongs to one peak, by the shares | T:pk_sim_overlap:51-69 | HELD |
| 222 | `R/pk_sim_overlap.R:149-151` | comment: Best and Fisher's sampler; a tiny concentration drawn as uniform | T:pk_sim_overlap:23-39; the steps read against the published algorithm | HELD |
| 223 | `R/pk_sim_overlap.R:169` | comment: rounding can leave `f` outside [-1, 1] | the code beside it | TRUE-UNGUARDED |
| 224 | `R/pk_sim_overlap.R:175` | comment: a remainder can round up to 2 * pi | T:pk_sim_overlap:15, 45 | TRUE-UNGUARDED |
| 225 | `R/recovery-overlap.R:9-15` | comment: the paper's estimator agrees with both packages and misses the bar, high in the middle of the range and low near 1; the run's rule written before it | the oracle tests; the bundle at c = 1 and 400 detections: 20 of the 25 pairs in range run high, and the three pairs above 0.80 run low at every size; the plan at 773a0ff | HELD |
| 226 | `R/recovery-overlap.R:17-19` | comment: ten patterns no sharper than the rule allows, all 45 pairs | T:recovery-overlap-designs:102-129 | HELD |
| 227 | `R/recovery-overlap.R:40-42` | comment: the table of the worst pair | T:recovery-bundle:296-305 | HELD |
| 228 | `R/recovery-overlap.R:44-49` | comment: the rule: inside, the floor, the smallest largest `worst`, a tie within 2 standard errors to the nearest the paper's | T:recovery-overlap-designs:132-173 | HELD |
| 229 | `R/recovery-overlap.R:65-66` | comment: `scores` is every c inside from the floor up | T:recovery-overlap-designs:162-163 | HELD |
| 230 | `R/recovery-overlap.R:73-79` | comment: standard is a rule; the range and the peaks at the plan gate; the floor by the run; the bundle test holds it | T:recovery-overlap-designs:35-67; T:recovery-bundle:310; the plan at 728c732 | HELD |
| 231 | `R/recovery-overlap.R:81-82` | comment: the tests hold every design to the rule and the article prints it | T:recovery-overlap-designs:42-51; A:139 | HELD |
| 232 | `R/recovery-overlap.R:85` | comment: which parts of the rule a design meets | the code beside it | TRUE-UNGUARDED |
| 233 | `R/recovery-overlap.R:96-100` | comment: the designs fixed once the run had set the floor, before any recovery run | the plan ('The designs, fixed again') and the order of commits f6ccbd1 and a40b262 | TRUE-UNGUARDED |
| 234 | `R/recovery-overlap.R:147-151` | comment: the interval run; its seed is neither the live tests' nor the logged run's | T:recovery-overlap-designs:212-216; 20261124 against 20261123 and 20261115 | HELD |
| 235 | `R/recovery-overlap.R:157-163` | comment: the interval rule, written at the plan gate | T:recovery-overlap-designs:185-209; plan decision 10 at 728c732 | HELD |
| 236 | `R/pk_diag_sample.R:19-21` | `pk_diag_sample()`: each species at least 50 | T:pk_fit_overlap:347-352 | HELD |
| 237 | `R/pk_diag_gof.R:19-21` | `pk_diag_gof()`: not run at any `nsim`, says why, or at 0 that none was asked for | run here at 0, 1 and 99; T:pk_fit_overlap:355 | HELD |
| 238 | `R/pk_diag_convergence.R:14-15` | `pk_diag_convergence()`: three rows, not run, each note says why | T:pk_diag_convergence:60-67; T:pk_fit_overlap:343-344 | HELD |
| 239 | `R/pk_diag_convergence.R:36-37` | comment: not run is not failed | T:pk_diag_convergence:60-75 | HELD |
| 240 | `R/pk_diag_boundary.R:10-14` | `pk_diag_boundary()`: abundance and the overlap have no design, so no row | T:pk_diag_boundary:207-215; T:pk_fit_overlap:345 | HELD |
| 241 | `R/pk_diag_boundary.R:54-57` | it has no rows for a fit with no such parameter | T:pk_diag_boundary:207-210 | HELD |
| 242 | `R/pk_diag_boundary.R:91` | comment: a fit with no such row searched for nothing | T:pk_diag_boundary:207-215 | HELD |
| 243 | `R/fit-object.R:10-11` | comment: `loglik` and `aic` are NA for a model with no likelihood | T:pk_fit_overlap:53-54 | HELD |
| 244 | `R/fit-object.R:14-15` | comment: `convergence$none` | T:pk_diag_convergence:60-71 | HELD |
| 245 | `R/fit-object.R:142-143` | `pk_fit`: a fit with no likelihood has `NA` for both | T:pk_fit_overlap:53-54 | HELD |
| 246 | `R/fit-object.R:150-152` | `predict()` has nothing to predict and says so | T:fit-object:161-165; T:pk_fit_overlap:60 | HELD |
| 247 | `R/fit-object.R:154-156` | a model that takes an interval another way says so on its own page | the pages of `pk_fit_removal()` and `pk_fit_overlap()`, read here | TRUE-UNGUARDED |
| 248 | `R/recovery.R:68-72` | comment: no table and no statistic; every model not named is held to both | T:recovery-bundle:81-87, 127-142; T:recovery:327-339 | HELD |
| 249 | `data-raw/overlap_smoothing.R:1-2` | header of overlap_smoothing.R | nothing asserted beyond the rows below | NO CLAIM |
| 250 | `data-raw/overlap_smoothing.R:4-6` | usage | nothing asserted | NO CLAIM |
| 251a | `data-raw/overlap_smoothing.R:8-16` | c = 1 is overlap's number, within its grid's error past 140, on activity's density, and misses the bar high in the middle | the oracle tests; A:544; the bundle at c = 1 | HELD |
| 251b | `data-raw/overlap_smoothing.R:8-16` | the paper found the best c rises with the number of detections | the paper: 'the optimal choice of c increases with sample size' (read here) | TRUE-UNGUARDED |
| 251c | `data-raw/overlap_smoothing.R:8-16` | the rule and the surveys written before the first run | the plan at 773a0ff; code at 061330f, the commit in the log | HELD |
| 251d | `data-raw/overlap_smoothing.R:8-16` | ten patterns, 45 pairs, three sizes, 1,000 surveys from one seed, the same surveys at every c | T:recovery-overlap-designs:102-116; lines 69-80 | HELD |
| 252 | `data-raw/overlap_smoothing.R:18-20` | what it prints | the script's last block run here on the bundle's table: the choice, and 'the next, c = 1.25, has a worst pair 0.0155, 0.59 MCSE past the tie line' | HELD |
| 253 | `data-raw/overlap_smoothing.R:22-27` | what it writes, and the digest the bundle test holds | T:recovery-bundle:257-266; `names()` of the bundle | HELD |
| 254 | `data-raw/overlap_smoothing.R:68` | comment: each survey estimated at every c from one set of cosines and sines | lines 76-80 | TRUE-UNGUARDED |
| 255 | `data-raw/overlap_smoothing.R:93` | comment: the worst pair in range | the code beside it | TRUE-UNGUARDED |
| 256 | `data-raw/overlap_smoothing.R:110` | comment: the pairs outside the range choose nothing | the code beside it | TRUE-UNGUARDED |
| 257 | `data-raw/overlap_smoothing.R:126` | comment: the unit the rule ties in | `unit` is the larger standard error and the line twice it, as R/recovery-overlap.R:62; the 0.59 printed is the article's `tie_clear` | HELD |
| 258 | `data-raw/overlap_interval.R:1-2` | header of overlap_interval.R | nothing asserted beyond the rows below | NO CLAIM |
| 259 | `data-raw/overlap_interval.R:4-6` | usage | nothing asserted | NO CLAIM |
| 260 | `data-raw/overlap_interval.R:8-13` | three intervals; the rule written at the plan gate before any was measured; a tie to the simplest | plan decision 10 at 728c732; T:recovery-overlap-designs:185-209 | HELD |
| 261 | `data-raw/overlap_interval.R:15-19` | every standard design, 2,000 surveys, each fitted once at 200, all three from that fit; one design at 999 | T:recovery-overlap-designs:212-216; T:recovery-bundle:340-356; lines 70-75 | HELD |
| 262 | `data-raw/overlap_interval.R:21-23` | what it prints | the committed log | HELD |
| 263 | `data-raw/overlap_interval.R:25-29` | what it writes | T:recovery-bundle:329-336; `names()` of the bundle | HELD |
| 264 | `data-raw/overlap_interval.R:64-65` | comment: one design, each interval from that fit's resamples at its level | lines 70-75 | TRUE-UNGUARDED |
| 265 | `data-raw/recovery_run.R:149` | recovery_run.R: a model with no check has no scenarios and no table | T:recovery-bundle:81-87; findings.md (shown both ways by hand) | HELD |
| 266 | `data-raw/recovery_tables.R:8-9` | recovery_tables.R: the eleven kinds of table | the names of `tables`, read here | TRUE-UNGUARDED |
| 267 | `data-raw/recovery_tables.R:15-17` | `smoothing` and `interval` read their CSVs, each held to its bundle | `same_rows()` | TRUE-UNGUARDED |
| 268 | `data-raw/recovery_tables.R:34-35` | comment: the same rows to the five decimals the CSV keeps | `round_cols(digits = 5)` in both scripts | TRUE-UNGUARDED |
| 269 | `data-raw/recovery_tables.R:224-226` | comment: the smoothing table | the code beside it | TRUE-UNGUARDED |
| 270 | `data-raw/recovery_tables.R:244-245` | comment: the interval table | the code beside it | TRUE-UNGUARDED |
| 271 | `data-raw/vignette_bib.R:67` | vignette_bib.R: a book has a publisher and no journal | vignettes/overlap.bib, the `@book` entry | TRUE-UNGUARDED |
| 272 | `data-raw/vignette_bib.R:77` | comment: in braces, one publisher | vignettes/overlap.bib:14 | TRUE-UNGUARDED |
| 273 | `data-raw/logs/overlap_smoothing/README.md:3-4` | logs/overlap_smoothing/README.md: what the logs are | nothing asserted beyond the row below | NO CLAIM |
| 274 | `data-raw/logs/overlap_smoothing/README.md:6-20` | what produced them: 1,000 surveys, 45 pairs, three sizes, four values of c; the UTC date; every number research/recovery.md states from it | T:recovery-overlap-designs:102-112; the log's own head (started 2026-11-22T17:35:57Z, its commit and machine). research/recovery.md has no overlap section yet (the plan's Phase 7), so it states none | TRUE-UNGUARDED |
| 275 | `data-raw/logs/overlap_smoothing/README.md:22` | naming from 2026-11-22, the first file here | one file, dated 20261122 | TRUE-UNGUARDED |
| 276 | `data-raw/logs/overlap_interval/README.md:3-4` | logs/overlap_interval/README.md: what the logs are | nothing asserted beyond the row below | NO CLAIM |
| 277 | `data-raw/logs/overlap_interval/README.md:6-19` | what produced them: every standard design, 2,000 surveys, three intervals, one design at 999 | T:recovery-overlap-designs:212-216; the log. research/recovery.md as in row 274 | TRUE-UNGUARDED |
| 278 | `data-raw/logs/overlap_interval/README.md:21` | naming from 2026-11-22, the first file here | one file, dated 20261122 | TRUE-UNGUARDED |
| 279a | `NEWS.md:15` | NEWS: the fourth estimate; a bootstrap interval and a check on each species' detections | T:pk_fit_overlap:39-59, 347-351 | HELD |
| 279b | `NEWS.md:15` | the first with no model: no likelihood, nothing to predict, rows not run that say why | T:pk_fit_overlap:53-60, 343-355 | HELD |
| 279c | `NEWS.md:15` | overlap's number at each detection, the third or fourth decimal off its grid, activity's density | T:pk_fit_overlap:408-452 | HELD |
| 279d | `NEWS.md:15` | with theirs, 2 percentage points or more for some pair at every number tried | A:546 (2.9, 2.5 and 2.1; at 400 0.61 MCSE past 2, true to the whole point written) | HELD |
| 279e | `NEWS.md:15` | set by a logged run, which put the conditions at 400 detections | T:recovery-bundle:307-310 | HELD |
| 279f | `NEWS.md:15` | with 100 or 200 detections of two patterns that nearly coincide it runs low and no check sees it | A:135-136; T:recovery-overlap:192-204 | HELD |
| 280 | `README.md:18-20` | README: also estimates activity overlap; each is tested on every build | T:recovery-overlap (skipped on CRAN only) | HELD |
| 281 | `README.md:77-79` | none of the three needs another package | DESCRIPTION has overlap and activity under Suggests; the two functions call chk and stats | TRUE-UNGUARDED |
| 282 | `README.md:91-92` | the article's link text: an estimate with no model behind it | T:pk_fit_overlap:53-60 | HELD |
| 283 | `README.md:110-114` | as Ridout and Linkie estimate it, by Taylor's rule made sharper than theirs | A:228; T:pk_fit_overlap:106 | HELD |
| 284 | `CLAUDE.md:12` | CLAUDE.md: three models and one estimator | the exports | TRUE-UNGUARDED |
| 285 | `CLAUDE.md:20-23` | the first with no model; its smoothing, floor and interval each chosen by a rule written before its run | rows 96, 97 and 137 | HELD |
| 286 | `CLAUDE.md:25` | one more model (peek#14) | issue 14 is open, read here | TRUE-UNGUARDED |
| 287 | `CLAUDE.md:251` | heading with its date | nothing asserted | NO CLAIM |
| 288a | `CLAUDE.md:253-275` | the paper gives a direction and no count; the number was a help page | row 46 | TRUE-UNGUARDED |
| 288b | `CLAUDE.md:253-275` | each choice has a rule, a script, a log and a bundle, and a test holds the constant to the bundle's choice | T:recovery-bundle:307-310, 358-360 | HELD |
| 288c | `CLAUDE.md:253-275` | a floor of 400, not 200 | plan decision 19 | TRUE-UNGUARDED |
| 288d | `CLAUDE.md:253-275` | `recovery_no_gof` is read by the logged-run script, the fingerprint and the bundle test | data-raw/recovery_run.R:150, R/recovery.R:236, T:recovery-bundle:83 | HELD |
| 288e | `CLAUDE.md:253-275` | twelve minutes, 9,000 fits | 712 s by the session's two timestamps; nine designs of 1,000 | TRUE-UNGUARDED |
| 288f | `CLAUDE.md:253-275` | two more bundles follow overlap's sources | T:recovery-bundle:257-266, 318-327 | HELD |
| 288g | `CLAUDE.md:253-275` | a hard case set at 4.0 Monte Carlo errors failed on the next run | findings.md:233 and the run's output kept beside it | TRUE-UNGUARDED |
| 289 | `tests/testthat/test-pk_sim_overlap.R:4` | name: two vectors of times in radians, the truth attached | its lines 9-20 | HELD |
| 290 | `tests/testthat/test-pk_sim_overlap.R:23` | name: each peak at the place and the concentration put in | its lines 26-35 | HELD |
| 291 | `tests/testthat/test-pk_sim_overlap.R:31` | comment: four standard errors either side | true of lines 32-33. Line 34 allows 4 x sqrt(0.5 / n): 4.0 standard errors at a concentration of 0.5, 4.4 at 2 and 31 at 30 | FAILS |
| 292 | `tests/testthat/test-pk_sim_overlap.R:36` | comment: no concentration is no peak | its lines 37-39 | HELD |
| 293 | `tests/testthat/test-pk_sim_overlap.R:51` | name: two peaks drawn in the shares given | its line 57 | HELD |
| 294 | `tests/testthat/test-pk_sim_overlap.R:54` | comment: peaks at 06:00 and 18:00 | pi / 2 and 3 * pi / 2 | TRUE-UNGUARDED |
| 295 | `tests/testthat/test-pk_sim_overlap.R:60` | name: each of two peaks at its own concentration | its lines 67-69 | HELD |
| 296 | `tests/testthat/test-pk_sim_overlap.R:63-64` | comment: half of the broad peak's own half-day share | its lines 67-69 | HELD |
| 297 | `tests/testthat/test-pk_sim_overlap.R:72` | name: the true overlap is the area under the lower density | its lines 77-96 | HELD |
| 298 | `tests/testthat/test-pk_sim_overlap.R:75-76` | comment: the same pattern twice exactly 1, whatever the pattern | its lines 77-78, eleven patterns; the area between a density and itself is 0 for any | HELD |
| 299 | `tests/testthat/test-pk_sim_overlap.R:89` | comment: moving both patterns leaves it | its line 91 | HELD |
| 300 | `tests/testthat/test-pk_sim_overlap.R:92-93` | comment: a known answer of a half | its line 96 | HELD |
| 301 | `tests/testthat/test-pk_sim_overlap.R:99` | name: the same seed, the same survey | its line 106 | HELD |
| 302 | `tests/testthat/test-pk_sim_overlap.R:109` | name: arguments that make no survey are refused | its lines 112-129 | HELD |
| 303 | `tests/testthat/test-pk_fit_overlap.R:1-4` | header: the estimator written out by the kernel sum and R's own root-finder | its lines 5-30 | TRUE-UNGUARDED |
| 304 | `tests/testthat/test-pk_fit_overlap.R:39` | name: a pk_fit with one estimate, its interval, no likelihood | its lines 43-63 | HELD |
| 305 | `tests/testthat/test-pk_fit_overlap.R:66` | name: each density is the mean of a kernel at each detection | its lines 75-76 | HELD |
| 306 | `tests/testthat/test-pk_fit_overlap.R:77` | comment: nowhere below 0, area 1 | its lines 78-80 | HELD |
| 307 | `tests/testthat/test-pk_fit_overlap.R:84` | comment: as dense just before midnight as just after | its line 90 | HELD |
| 308 | `tests/testthat/test-pk_fit_overlap.R:91` | comment: denser at midnight than at noon | its line 92 | HELD |
| 309 | `tests/testthat/test-pk_fit_overlap.R:93` | comment: 2 * pi is midnight | its lines 96-97 | HELD |
| 310 | `tests/testthat/test-pk_fit_overlap.R:100` | name: Taylor's rule at the largest of three, times c | its lines 107-116 | HELD |
| 311 | `tests/testthat/test-pk_fit_overlap.R:105` | comment: the paper's c for estimator 1, the run's for estimator 4 | its line 106; T:recovery-bundle:309 | HELD |
| 312 | `tests/testthat/test-pk_fit_overlap.R:110` | comment: a two-peaked sample's second moment is the long one | its lines 113-116 | HELD |
| 313 | `tests/testthat/test-pk_fit_overlap.R:119` | name: the root of the Bessel ratio, at every length | its lines 120-134: ten lengths for each of three moments, and the four edges | HELD |
| 314 | `tests/testthat/test-pk_fit_overlap.R:128-129` | comment: no length, rounding, as long as can be | its lines 130-134 | HELD |
| 315 | `tests/testthat/test-pk_fit_overlap.R:137` | name: with a scarce species, the area under the lower density | its lines 140-144 | HELD |
| 316 | `tests/testthat/test-pk_fit_overlap.R:142` | comment: the sum of the lower of the fit's two densities | its line 144 | HELD |
| 317 | `tests/testthat/test-pk_fit_overlap.R:147` | name: with 50 or more it is read at the detections | its lines 150-156 | HELD |
| 318 | `tests/testthat/test-pk_fit_overlap.R:159` | name: the same whichever species is a, and at whatever hour the day starts | its lines 164-165 for 50 or more. Below 50 lines 171-172 hold a turn of whole grid steps, and one other turn to a tolerance of 1e-4 | FAILS |
| 319 | `tests/testthat/test-pk_fit_overlap.R:166-167` | comment: it moves in the sixth decimal for any other turn | line 172 (tolerance 1e-4) on one survey, where it moves 2.4e-06. Run here on 60 surveys of that kind: 1e-05 or more in 25, at most 3.2e-05; 2.5e-04 with 10 and 12 detections of sharp peaks | FAILS |
| 320 | `tests/testthat/test-pk_fit_overlap.R:175` | name: a species against itself wholly, two that never meet not at all | its lines 177-181 | HELD |
| 321 | `tests/testthat/test-pk_fit_overlap.R:184` | name: all at one time, or spread evenly, still estimated | its lines 187-195 | HELD |
| 322 | `tests/testthat/test-pk_fit_overlap.R:185` | comment: one instant each, no overlap | its line 187 | HELD |
| 323 | `tests/testthat/test-pk_fit_overlap.R:190` | comment: eight even times have no first three moments | its lines 193-194 | HELD |
| 324 | `tests/testthat/test-pk_fit_overlap.R:198` | name: a resample is the detections drawn again | its lines 205-217 | HELD |
| 325 | `tests/testthat/test-pk_fit_overlap.R:208` | comment: the fit's resamples are those | its line 217 | HELD |
| 326 | `tests/testthat/test-pk_fit_overlap.R:228` | comment: the resamples sit below the estimate, the interval moved up | its lines 230-233, this fit | HELD |
| 327 | `tests/testthat/test-pk_fit_overlap.R:247` | name: the three intervals as defined, the fit reports the one chosen | its lines 251-272 | HELD |
| 328 | `tests/testthat/test-pk_fit_overlap.R:254` | comment: reflected about the estimate | its line 255 | HELD |
| 329 | `tests/testthat/test-pk_fit_overlap.R:256` | comment: moved by the resamples' mean, here below it | its lines 257-258 | HELD |
| 330 | `tests/testthat/test-pk_fit_overlap.R:259` | comment: the last two held inside 0 and 1, the first the quantiles | its lines 253, 261-265 | HELD |
| 331 | `tests/testthat/test-pk_fit_overlap.R:266` | comment: the fit's is the one the rule chose | its lines 267-272; T:recovery-bundle:360 | HELD |
| 332 | `tests/testthat/test-pk_fit_overlap.R:275` | name: the estimate and every resample stay inside 0 and 1 | its lines 280-289; each end restored here turns it red | HELD |
| 333 | `tests/testthat/test-pk_fit_overlap.R:276-277` | comment: an overlap of nothing came out that far below 0 before it was held | the hold removed here: -4.6e-13 and -3.5e-13 | HELD |
| 334 | `tests/testthat/test-pk_fit_overlap.R:283` | comment: one instant against itself came out as far above 1 | the hold removed here: 1.0000000000000013 | HELD |
| 335 | `tests/testthat/test-pk_fit_overlap.R:292` | name: the interval's ends are held at 0 and at 1 in a fit | its lines 299-301 and 307-309; with the lower hold removed line 301 is red, with the upper line 308 | HELD |
| 336 | `tests/testthat/test-pk_fit_overlap.R:293-294` | comment: here the resamples sit above the estimate and the move would go below 0 | its lines 299-300 (the draws' mean 5.1e-06 over an estimate of 4.1e-06; the end before the hold -9.9e-07) | HELD |
| 337 | `tests/testthat/test-pk_fit_overlap.R:302` | comment: one species against itself, the upper end held | its lines 307-308 | HELD |
| 338 | `tests/testthat/test-pk_fit_overlap.R:312` | name: the same seed, the same interval; the estimate needs none | its lines 318-322 | HELD |
| 339 | `tests/testthat/test-pk_fit_overlap.R:325` | name: with no resamples the estimate comes back alone | its lines 328-333 | HELD |
| 340 | `tests/testthat/test-pk_fit_overlap.R:342` | comment: no search, so nothing converged or failed to | its lines 343-345 | HELD |
| 341 | `tests/testthat/test-pk_fit_overlap.R:346` | comment: the detections against the count the estimator changes at | its lines 347-351 | HELD |
| 342 | `tests/testthat/test-pk_fit_overlap.R:353` | comment: the row says there is no model, not that none was asked for | its line 355 | HELD |
| 343 | `tests/testthat/test-pk_fit_overlap.R:360` | name: an overlap of 1 keeps its interval | its lines 364-366 | HELD |
| 344 | `tests/testthat/test-pk_fit_overlap.R:374` | comment: hours of the day, or degrees, are outside it | its line 375, hours with one past 2 * pi; degrees are not asserted, and hours all before 06:17 pass | TRUE-UNGUARDED |
| 345 | `tests/testthat/test-pk_fit_overlap.R:383` | comment: shares of a day pass for radians before 03:49 | its lines 384-386; 1 radian is 3.82 hours | HELD |
| 346 | `tests/testthat/test-pk_fit_overlap.R:389` | name: a level or a number of resamples that gives no interval is refused | its lines 391-400 | HELD |
| 347 | `tests/testthat/test-pk_fit_overlap.R:395` | comment: 39 hold less than one in a 2.5% tail | its lines 396-400 | HELD |
| 348 | `tests/testthat/test-pk_fit_overlap.R:403-407` | comment: bandwidths to 1 part in 100,000; a grid of 128 past 140; the fourth decimal, the third for sharp peaks | its lines 413-414, 429, 439-447. Run here on 30 surveys: the bandwidths differ by at most 2.0e-05 of themselves | HELD |
| 349 | `tests/testthat/test-pk_fit_overlap.R:423` | name: the density, the bandwidth and both estimators are overlap's | its lines 429-452 | HELD |
| 350 | `tests/testthat/test-pk_fit_overlap.R:432` | comment: on 130 detections, where overlap reads the density at each | its lines 425, 433-434 | HELD |
| 351 | `tests/testthat/test-pk_fit_overlap.R:435` | comment: past 140, the same to the third decimal | its lines 439-440 (0.00024 on its survey; 0.00058 at most over 240 surveys of the standard designs here) | HELD |
| 352 | `tests/testthat/test-pk_fit_overlap.R:441` | comment: to the second for two peaks an hour apart of concentration 30 | its lines 446-447 (0.0022 on its survey; 0.0014 to 0.0036 over 60 here) | HELD |
| 353 | `tests/testthat/test-pk_fit_overlap.R:448` | comment: estimator 1 on a grid as fine as ours | its lines 449-452 | HELD |
| 354a | `tests/testthat/test-recovery-overlap.R:1-7` | header: each design live, 1,000 seeded surveys of 200 resamples | its lines 143 and the designs' facts | HELD |
| 354b | `tests/testthat/test-recovery-overlap.R:1-7` | the rule at the plan gate but for its floor; the designs fixed after the run | the plan and its commits (rows 96, 97, 233) | TRUE-UNGUARDED |
| 354c | `tests/testthat/test-recovery-overlap.R:1-7` | the hard cases assert their first run's numbers, each well inside | findings.md:196-204. Inside by 3.6 standard errors (`few`), 2.0 (`two_hundred`, as the fix recorded at findings.md:233 set it) and 4 or more (the rest) | TRUE-UNGUARDED |
| 354d | `tests/testthat/test-recovery-overlap.R:1-7` | research/recovery.md has the 2,000-replicate run, which uses another seed | research/recovery.md has no overlap section or row (the plan's Phase 7 writes it). The seeds do differ: 20261115 and 20261123 | FAILS |
| 355 | `tests/testthat/test-recovery-overlap.R:9-11` | comment: 712 s on an M1 Max; skipped on CRAN, run everywhere else | the session's two timestamps; `skip_on_cran()` in each | TRUE-UNGUARDED |
| 356 | `tests/testthat/test-recovery-overlap.R:30-31` | comment: measured on the first run, four means and four coverages | findings.md:196-199 | TRUE-UNGUARDED |
| 357 | `tests/testthat/test-recovery-overlap.R:33-34` | comment: the checks that ran are the two counts; the rest not run, which is not a share of 0 | its lines 165-169 | HELD |
| 358 | `tests/testthat/test-recovery-overlap.R:44` | name: with 25 the estimate is three times as loose, every fit flagged | its lines 179-181 and 189 (0.08, against a typed 0.028) | HELD |
| 359 | `tests/testthat/test-recovery-overlap.R:48` | comment: the sample check fails for both species on every survey | its lines 179-180 | HELD |
| 360 | `tests/testthat/test-recovery-overlap.R:54-55` | comment: measured 0.0189 above, an error of 0.0031, coverage 0.916 | findings.md:200 | TRUE-UNGUARDED |
| 361 | `tests/testthat/test-recovery-overlap.R:58` | comment: a spread of 0.098 against 0.028 at 400 | findings.md; 0.0968 and 0.0282 in the preview bundle | TRUE-UNGUARDED |
| 362 | `tests/testthat/test-recovery-overlap.R:62` | name: below the floor the estimate runs low and no check says so | its lines 201-203 | HELD |
| 363 | `tests/testthat/test-recovery-overlap.R:64` | comment: the pair that keeps 200 detections out of the range | A:546 (the one pair outside at 200) | HELD |
| 364 | `tests/testthat/test-recovery-overlap.R:69-70` | comment: measured 0.0414 and 0.0248 below, 13 and 4.0 past the bar | findings.md:201-202 | TRUE-UNGUARDED |
| 365 | `tests/testthat/test-recovery-overlap.R:77` | name: sharp peaks recovered about as well as inside the range | its lines 214-217 | HELD |
| 366 | `tests/testthat/test-recovery-overlap.R:82-83` | comment: measured 0.0085 above a truth of 0.221, coverage 0.914 | findings.md:203 | TRUE-UNGUARDED |
| 367 | `tests/testthat/test-recovery-overlap.R:90` | name: a truth of 1 estimated low, almost never held, no check sees it | its lines 228-231 | HELD |
| 368 | `tests/testthat/test-recovery-overlap.R:96-97` | comment: measured 0.934, 6 of 1,000 intervals | findings.md:204 | TRUE-UNGUARDED |
| 369 | `tests/testthat/test-recovery-overlap-designs.R:1-4` | header: the designs and rules, without running them | nothing asserted beyond its tests | NO CLAIM |
| 370 | `tests/testthat/test-recovery-overlap-designs.R:8` | name: the designs are the ones the plan fixed | its lines 10-32 | HELD |
| 371 | `tests/testthat/test-recovery-overlap-designs.R:35` | name: every standard design meets the rule, every hard one breaks it | its lines 42-51 | HELD |
| 372 | `tests/testthat/test-recovery-overlap-designs.R:49` | comment: sharp peaks are outside the rule twice | its line 50 | HELD |
| 373 | `tests/testthat/test-recovery-overlap-designs.R:52` | comment: each part of the rule at its edge | its lines 55-63 | HELD |
| 374 | `tests/testthat/test-recovery-overlap-designs.R:61` | comment: the same pattern above the range, two that never meet below | its lines 62-63 | HELD |
| 375 | `tests/testthat/test-recovery-overlap-designs.R:64` | comment: one standard design at the top of the range, where the estimate runs lowest | its lines 66-67 hold the truth; A:488 the one negative lean | HELD |
| 376 | `tests/testthat/test-recovery-overlap-designs.R:70` | name: a design's survey is its facts', its target the overlap against its truth | its lines 74-90 | HELD |
| 377 | `tests/testthat/test-recovery-overlap-designs.R:93-94` | comment: each line of the smoothing rule can choose and can fail to | its lines 135-173 | HELD |
| 378 | `tests/testthat/test-recovery-overlap-designs.R:102` | name: the run's patterns, sizes and values of c as written before it | its lines 104-116; the plan at 773a0ff | HELD |
| 379 | `tests/testthat/test-recovery-overlap-designs.R:117` | comment: one or two peaks no sharper than 5 | its line 120 | HELD |
| 380 | `tests/testthat/test-recovery-overlap-designs.R:122` | comment: the 45 pairs put a fair number inside the range | its lines 126-129 (25 and 20) | HELD |
| 381 | `tests/testthat/test-recovery-overlap-designs.R:132` | name: the floor is the smallest size at which a c is inside there and above | its lines 135-153 | HELD |
| 382 | `tests/testthat/test-recovery-overlap-designs.R:134` | comment: the order of the table's cells | `expand.grid()` | TRUE-UNGUARDED |
| 383 | `tests/testthat/test-recovery-overlap-designs.R:137` | comment: inside at every size for 1.5 only | its line 139 | HELD |
| 384 | `tests/testthat/test-recovery-overlap-designs.R:140` | comment: inside at 200 and 400, the floor is 200 | its line 142 | HELD |
| 385 | `tests/testthat/test-recovery-overlap-designs.R:143` | comment: inside at 200 but outside at 400 | its line 145 | HELD |
| 386 | `tests/testthat/test-recovery-overlap-designs.R:146` | comment: inside by the worst pair and two standard errors | its lines 148-150 | HELD |
| 387 | `tests/testthat/test-recovery-overlap-designs.R:156` | name: the smallest worst case, a tie to the paper's | its lines 160-173 | HELD |
| 388 | `tests/testthat/test-recovery-overlap-designs.R:158` | comment: 1.5 is clearly better | its lines 160-161 | HELD |
| 389 | `tests/testthat/test-recovery-overlap-designs.R:162` | comment: the answer carries what it chose among | its line 163 | HELD |
| 390 | `tests/testthat/test-recovery-overlap-designs.R:164` | comment: within two standard errors, the one nearer 1 | its lines 166-167 | HELD |
| 391 | `tests/testthat/test-recovery-overlap-designs.R:168` | comment: the score is the largest over the sizes | its line 170 | HELD |
| 392 | `tests/testthat/test-recovery-overlap-designs.R:171` | comment: the paper's own value where nothing is clearly better | its line 173 | HELD |
| 393 | `tests/testthat/test-recovery-overlap-designs.R:176` | comment: the rule that chooses the interval | nothing asserted beyond its test | NO CLAIM |
| 394 | `tests/testthat/test-recovery-overlap-designs.R:185` | name: the interval kept covers the bar on every design, the highest lowest coverage | its lines 191-209 | HELD |
| 395 | `tests/testthat/test-recovery-overlap-designs.R:187` | comment: as first measured, the percentile misses on one design, the basic on three | findings.md:196-199, the fixture's twelve numbers | TRUE-UNGUARDED |
| 396 | `tests/testthat/test-recovery-overlap-designs.R:192` | comment: below the bar on one design is out | its line 194 | HELD |
| 397 | `tests/testthat/test-recovery-overlap-designs.R:195` | comment: none at the bar on every design, no choice | its line 196 | HELD |
| 398 | `tests/testthat/test-recovery-overlap-designs.R:197` | comment: the highest lowest coverage wins where clear | its line 199 | HELD |
| 399 | `tests/testthat/test-recovery-overlap-designs.R:200` | comment: within two standard errors, the simplest | its line 202 | HELD |
| 400 | `tests/testthat/test-recovery-overlap-designs.R:203` | comment: a simpler one tied but below the bar is not in the running | its line 205 | HELD |
| 401 | `tests/testthat/test-recovery-bundle.R:81-82` | comment: no scenarios and no table for a model named; every other held to both | its lines 83-85 | HELD |
| 402 | `tests/testthat/test-recovery-bundle.R:137` | comment: the p-value is a rank among 19 simulated surveys | `nsim = 19` in `recovery_fingerprint()` (a line the branch re-indented) | TRUE-UNGUARDED |
| 403 | `tests/testthat/test-recovery-bundle.R:250-256` | comment: what the two smoothing-bundle tests hold, and that they do not hold the rows | its lines 257-312 | HELD |
| 404 | `tests/testthat/test-recovery-bundle.R:280` | comment: a row for every pair, size and c | its lines 281-293 | HELD |
| 405 | `tests/testthat/test-recovery-bundle.R:295` | comment: the worst pair read again from the rows | its lines 296-304 | HELD |
| 406 | `tests/testthat/test-recovery-bundle.R:311` | comment: the paper's own value is outside the bar at every size | its line 312 | HELD |
| 407 | `tests/testthat/test-recovery-bundle.R:315-317` | comment: the interval bundle held as the smoothing bundle is | its lines 318-362 | HELD |
| 408 | `tests/testthat/test-recovery-bundle.R:339` | comment: a row for each standard design and interval at the designs' resamples | its lines 343-347 | HELD |
| 409 | `tests/testthat/test-recovery-bundle.R:350` | comment: the three intervals are the same width | line 351 asserts a width above 0 only. The bundle: one width a design (0.1088, 0.1135, 0.0929, 0.1077) for all three | TRUE-UNGUARDED |
| 410 | `tests/testthat/test-recovery-bundle.R:352` | comment: one design again at the default resamples | its lines 353-356 | HELD |
| 411 | `tests/testthat/test-recovery-bundle.R:361` | comment: at 999 the interval kept still covers the bar | its line 362 | HELD |
| 412 | `tests/testthat/test-recovery.R:327` | name: a model has scenarios and a statistic, or is named | its lines 330-338 | HELD |
| 413 | `tests/testthat/test-pk_diag_convergence.R:60` | name: a fit with no optimiser has three rows, not run, each saying why | its lines 61-67 | HELD |
| 414 | `tests/testthat/test-pk_diag_convergence.R:68` | comment: the reason is the fit's own | its lines 69-75 | HELD |
| 415 | `tests/testthat/test-pk_diag_boundary.R:207` | name: no boundary row, and stops nothing | its lines 208-210 | HELD |
| 416 | `tests/testthat/test-pk_diag_boundary.R:211` | comment: an estimate at 1 with no design | its lines 212-214 | HELD |
| 417 | `tests/testthat/test-fit-object.R:161` | name: `predict()` says there is nothing to predict | its lines 162-164 | HELD |
| 418 | `tests/testthat/test-fit-object.R:167` | name: printing shows its estimate and its checks | its lines 168-175 | HELD |
| 419 | `tests/testthat/helper-fits.R:9-11` | comment: a fit with no model behind it, built by hand | the helper beside it | TRUE-UNGUARDED |
| 420 | `data-raw/recovery_mutate.R:2314` | `ovl-sim-wrap`: a time drawn past midnight left outside 0 to 2 pi | the edit plants what the text names (read against the source; found once) | HELD |
| 421 | `data-raw/recovery_mutate.R:2323` | `ovl-sim-one-side`: every draw put after its peak, none before | the edit plants what the text names (read against the source; found once) | HELD |
| 422 | `data-raw/recovery_mutate.R:2332` | `ovl-sim-accept-all`: the sampler's envelope drawn from with nothing rejected | the edit plants what the text names (read against the source; found once) | HELD |
| 423 | `data-raw/recovery_mutate.R:2341` | `ovl-sim-shares`: two peaks drawn in equal shares whatever their weights | the edit plants what the text names (read against the source; found once) | HELD |
| 424 | `data-raw/recovery_mutate.R:2350` | `ovl-sim-first-kappa`: every peak drawn at the first peak's concentration | the edit plants what the text names (read against the source; found once) | HELD |
| 425 | `data-raw/recovery_mutate.R:2359` | `ovl-truth-upper`: the true overlap less the whole area between the densities, not half | the edit plants what the text names (read against the source; found once) | HELD |
| 426 | `data-raw/recovery_mutate.R:2368` | `ovl-truth-first-peak`: the true overlap computed from each pattern's first peak alone | the edit plants what the text names (read against the source; found once) | HELD |
| 427 | `data-raw/recovery_mutate.R:2377` | `ovl-truth-sharp`: a peak too sharp to integrate let through | the edit plants what the text names (read against the source; found once) | HELD |
| 428 | `data-raw/recovery_mutate.R:2386` | `ovl-sim-weight-sum`: shares that do not sum to 1 let through | the edit plants what the text names (read against the source; found once) | HELD |
| 429 | `data-raw/recovery_mutate.R:2395` | `ovl-sim-truth-swapped`: the truth's two patterns given to the wrong species | the edit plants what the text names (read against the source; found once) | HELD |
| 430 | `data-raw/recovery_mutate.R:2404` | `ovl-sim-lengths`: species b drawn with species a's number of detections | the edit plants what the text names (read against the source; found once) | HELD |
| 431 | `data-raw/recovery_mutate.R:2413` | `ovl-switch-count`: the estimator changed at 60 detections, not 50 | plants it, and moves the sample check's limit with it (one constant) | HELD |
| 432 | `data-raw/recovery_mutate.R:2422` | `ovl-switch-larger`: the estimator chosen by the commoner species | the edit plants what the text names (read against the source; found once) | HELD |
| 433 | `data-raw/recovery_mutate.R:2431` | `ovl-smooth-paper`: estimator 4's kernel left at the paper's c | the edit plants what the text names (read against the source; found once) | HELD |
| 434 | `data-raw/recovery_mutate.R:2440` | `ovl-smooth-delta1`: estimator 1's kernel at Taylor's rule with no c | the edit plants what the text names (read against the source; found once) | HELD |
| 435 | `data-raw/recovery_mutate.R:2449` | `ovl-kappa-first`: the kernel's concentration from the first moment alone | plants it for species b's kernel; the same edit on species a's turns T:pk_fit_overlap:107-108 red (run here) | HELD |
| 436 | `data-raw/recovery_mutate.R:2458` | `ovl-taylor-power`: Taylor's rule raised to one half | the edit plants what the text names (read against the source; found once) | HELD |
| 437 | `data-raw/recovery_mutate.R:2467` | `ovl-taylor-n`: Taylor's rule without the number of detections | the edit plants what the text names (read against the source; found once) | HELD |
| 438 | `data-raw/recovery_mutate.R:2476` | `ovl-series-short`: the density's series cut at three terms | the edit plants what the text names (read against the source; found once) | HELD |
| 439 | `data-raw/recovery_mutate.R:2485` | `ovl-series-half`: the series' terms at half their size | the edit plants what the text names (read against the source; found once) | HELD |
| 440 | `data-raw/recovery_mutate.R:2494` | `ovl-series-sine`: the sine terms multiplied by the cosines of the times | the edit plants what the text names (read against the source; found once) | HELD |
| 441 | `data-raw/recovery_mutate.R:2503` | `ovl-series-nu`: species b's kernel given species a's concentration | the edit changes the concentration the fit reports for species b (`nu = nu[[1]]` in the list returned) and leaves the kernel, which is built two lines up from `nu[[which]]` | FAILS |
| 442 | `data-raw/recovery_mutate.R:2512` | `ovl-delta1-upper`: estimator 1 summed under the higher density | the edit plants what the text names (read against the source; found once) | HELD |
| 443 | `data-raw/recovery_mutate.R:2521` | `ovl-delta4-uncapped`: estimator 4's ratio not capped at 1 | the edit plants what the text names (read against the source; found once) | HELD |
| 444 | `data-raw/recovery_mutate.R:2530` | `ovl-delta4-one-species`: estimator 4 read at species a's detections alone | the edit plants what the text names (read against the source; found once) | HELD |
| 445 | `data-raw/recovery_mutate.R:2539` | `ovl-delta4-own`: estimator 4's ratio taken the wrong way up | plants it at species a's detections; the same on species b's turns T:pk_fit_overlap:152 red (run here) | HELD |
| 446 | `data-raw/recovery_mutate.R:2548` | `ovl-resample-b`: species b not drawn again in a resample | the edit plants what the text names (read against the source; found once) | HELD |
| 447 | `data-raw/recovery_mutate.R:2557` | `ovl-interval-unmoved`: the interval left at the resamples' quantiles | the edit plants what the text names (read against the source; found once) | HELD |
| 448 | `data-raw/recovery_mutate.R:2566` | `ovl-interval-unclipped`: an estimate or an interval let past 0 or 1 | the edit plants what the text names (read against the source; found once) | HELD |
| 449 | `data-raw/recovery_mutate.R:2575` | `ovl-interval-none`: a fit with no resamples given an interval | the edit plants what the text names (read against the source; found once) | HELD |
| 450 | `data-raw/recovery_mutate.R:2584` | `ovl-interval-tail`: the whole of 1 - level put in each tail | the edit plants what the text names (read against the source; found once) | HELD |
| 451 | `data-raw/recovery_mutate.R:2593` | `ovl-interval-basic`: the basic interval's two ends the wrong way round | the edit plants what the text names (read against the source; found once) | HELD |
| 452 | `data-raw/recovery_mutate.R:2602` | `ovl-interval-reported`: a fit reporting the percentile interval, not the one chosen | the edit plants what the text names (read against the source; found once) | HELD |
| 453 | `data-raw/recovery_mutate.R:2611` | `ovl-se-other`: the standard error not the resamples' standard deviation | the edit plants what the text names (read against the source; found once) | HELD |
| 454 | `data-raw/recovery_mutate.R:2620` | `ovl-nboot-few`: too few resamples for the interval's ends let through | the edit plants what the text names (read against the source; found once) | HELD |
| 455 | `data-raw/recovery_mutate.R:2629` | `ovl-times-range`: times past 2 pi let through | the edit plants what the text names (read against the source; found once) | HELD |
| 456 | `data-raw/recovery_mutate.R:2638` | `ovl-times-negative`: times below 0 let through | the edit plants what the text names (read against the source; found once) | HELD |
| 457 | `data-raw/recovery_mutate.R:2647` | `ovl-times-shares`: shares of a day passed as radians not warned of | the edit plants what the text names (read against the source; found once) | HELD |
| 458 | `data-raw/recovery_mutate.R:2656` | `ovl-times-midnight`: 2 pi not read as midnight | the edit plants what the text names (read against the source; found once) | HELD |
| 459 | `data-raw/recovery_mutate.R:2665` | `ovl-times-two`: a single detection let through | the edit plants what the text names (read against the source; found once) | HELD |
| 460 | `data-raw/recovery_mutate.R:2674` | `ovl-kappa-cap`: a moment longer than the largest concentration gives read as none | the edit plants what the text names (read against the source; found once) | HELD |
| 461 | `data-raw/recovery_mutate.R:2683` | `ovl-kappa-rounding`: a moment that is only rounding read as a concentration | the edit plants what the text names (read against the source; found once) | HELD |
| 462 | `data-raw/recovery_mutate.R:2692` | `ovl-check-floor`: the detections check passing whatever the count | the edit is to `detections_b`'s row alone. The same edit to `detections_a`'s turns no test of the nine fast files red (run here) | FAILS |
| 463 | `data-raw/recovery_mutate.R:2701` | `ovl-check-species`: species b's check counting species a's detections | the edit plants what the text names (read against the source; found once) | HELD |
| 464 | `data-raw/recovery_mutate.R:2710` | `ovl-conv-searched`: the fit saying an optimiser converged | the edit plants what the text names (read against the source; found once) | HELD |
| 465 | `data-raw/recovery_mutate.R:2719` | `ovl-gof-asked`: the goodness-of-fit row saying none was asked for | the edit plants what the text names (read against the source; found once) | HELD |
| 466 | `data-raw/recovery_mutate.R:2728` | `ovl-data-kept`: the fit keeping species a's times for both | the edit plants what the text names (read against the source; found once) | HELD |
| 467 | `data-raw/recovery_mutate.R:2737` | `conv-none-read`: a fit with no optimiser read as one that failed | plants it: `optimiser` and `hessian` then read as failed (`standard_errors` passes, with no coefficient) | HELD |
| 468 | `data-raw/recovery_mutate.R:2746` | `conv-none-reason`: the rows not run without the fit's reason | the edit plants what the text names (read against the source; found once) | HELD |
| 469 | `data-raw/recovery_mutate.R:2755` | `boundary-no-design`: the boundary check stopping on a fit with no design | the edit plants what the text names (read against the source; found once) | HELD |
| 470 | `data-raw/recovery_mutate.R:2764` | `predict-no-design`: predict() on a fit with no design not saying so | the edit plants what the text names (read against the source; found once) | HELD |
| 471 | `data-raw/recovery_mutate.R:2773` | `no-gof-unnamed`: no model named as having no goodness-of-fit check | the edit plants what the text names (read against the source; found once) | HELD |
| 472 | `data-raw/recovery_mutate.R:2782` | `ovl-rule-floor`: the rule's floor at 200 detections | the edit plants what the text names (read against the source; found once) | HELD |
| 473 | `data-raw/recovery_mutate.R:2791` | `ovl-rule-commoner`: the floor read on the commoner species | the edit plants what the text names (read against the source; found once) | HELD |
| 474 | `data-raw/recovery_mutate.R:2800` | `ovl-rule-top`: the rule with no top to its range | the edit plants what the text names (read against the source; found once) | HELD |
| 475 | `data-raw/recovery_mutate.R:2809` | `ovl-rule-bottom`: the rule with no bottom to its range | the edit plants what the text names (read against the source; found once) | HELD |
| 476 | `data-raw/recovery_mutate.R:2818` | `ovl-rule-peaks`: the rule not counting peaks | the edit plants what the text names (read against the source; found once) | HELD |
| 477 | `data-raw/recovery_mutate.R:2827` | `ovl-rule-sharp`: the rule not reading species a's concentration | the edit plants what the text names (read against the source; found once) | HELD |
| 478 | `data-raw/recovery_mutate.R:2836` | `ovl-design-resamples`: the designs fitted with 100 resamples | the edit plants what the text names (read against the source; found once) | HELD |
| 479 | `data-raw/recovery_mutate.R:2845` | `ovl-design-pair`: the design at the top of the range given another pair | the edit plants what the text names (read against the source; found once) | HELD |
| 480 | `data-raw/recovery_mutate.R:2854` | `ovl-design-truth`: the estimate held against itself, not the truth | the edit plants what the text names (read against the source; found once) | HELD |
| 481 | `data-raw/recovery_mutate.R:2863` | `ovl-design-order`: the two species' detections swapped in a design's survey | plants it as the two numbers of detections swapped; the patterns stay | HELD |
| 482 | `data-raw/recovery_mutate.R:2872` | `ovl-design-fit-resamples`: a design's fit ignoring its number of resamples | the edit plants what the text names (read against the source; found once) | HELD |
| 483 | `data-raw/recovery_mutate.R:2881` | `ovl-choose-errors`: a cell inside the bar by its worst pair alone, with no Monte Carlo error | the edit plants what the text names (read against the source; found once) | HELD |
| 484 | `data-raw/recovery_mutate.R:2890` | `ovl-choose-larger`: the floor not needing the larger sizes inside | the edit plants what the text names (read against the source; found once) | HELD |
| 485 | `data-raw/recovery_mutate.R:2899` | `ovl-choose-nearest`: a tie not going to the paper's c | the edit plants what the text names (read against the source; found once) | HELD |
| 486 | `data-raw/recovery_mutate.R:2908` | `ovl-choose-score`: a c scored by its best size, not its worst | the edit plants what the text names (read against the source; found once) | HELD |
| 487 | `data-raw/recovery_mutate.R:2917` | `ovl-choose-tie`: no tie among the values of c | the edit plants what the text names (read against the source; found once) | HELD |
| 488 | `data-raw/recovery_mutate.R:2926` | `ovl-smoothing-pattern`: one of the smoothing run's patterns changed | the edit plants what the text names (read against the source; found once) | HELD |
| 489 | `data-raw/recovery_mutate.R:2935` | `ovl-smoothing-sizes`: the smoothing run without its largest size | the edit plants what the text names (read against the source; found once) | HELD |
| 490 | `data-raw/recovery_mutate.R:2944` | `ovl-hour`: an hour of the day taken as a twelfth of the circle | the edit plants what the text names (read against the source; found once) | HELD |
| 491 | `data-raw/recovery_mutate.R:2953` | `ovl-interval-bar`: an interval kept that misses the bar on a design | the edit plants what the text names (read against the source; found once) | HELD |
| 492 | `data-raw/recovery_mutate.R:2962` | `ovl-interval-lowest`: an interval scored by its best design, not its worst | the edit plants what the text names (read against the source; found once) | HELD |
| 493 | `data-raw/recovery_mutate.R:2971` | `ovl-interval-tie`: no tie among the intervals | the edit plants what the text names (read against the source; found once) | HELD |
| 494 | `data-raw/recovery_mutate.R:2980` | `ovl-interval-run`: the interval run with a tenth of its surveys | the edit plants what the text names (read against the source; found once) | HELD |

## Findings

Thirteen rows fail, in nine findings; the eight rows that are true of data with no guard are the
tenth. None is a number the page prints wrongly today. Seven say more than the set, the size or
the place their guard holds; two would become false on a run that moved a margin; two are
mutation rows whose text and edit differ; one is a comment's number that is not R's; one waits
on the logged run.

- **[bug]** `vignettes/overlap.Rmd:595-600` (rows 128, 129) — "the smallest number of
  detections at which some smoothing puts every pair within the bar ... It gave 400 detections,
  where three of the four smoothings are within the bar". The pairs simulated are 45, and the
  paragraph before says so; the rule reads the 25 whose true overlap is from 40% to 80%, and
  this sentence does not say which.
  - From `smoothing_overlap.rds`, 400 detections, by `abs(bias) + 2 * mcse > 0.02`: at the
    chosen 1.5, 44 of the 45 are within the bar and `dusk_even` x `dusk_uneven` (truth 0.878) is
    0.0215 low; at 2 one pair is outside too; at the paper's, four in range are; at 1.25 none of
    the 45 is. So read on the 45, one smoothing of the four is within the bar at 400, and it is
    1.25: the sentence describes a rule that would have chosen otherwise.
  - The guard (`chosen$inside`, `nrow(inside_c) == 3`, line 545-547) reads `sm$worst`, which the
    script builds from the rows in range. The roxygen names the set ("every pair simulated with
    a true overlap from 0.4 to 0.8"), and so does line 605 ("24 of the 25 pairs"). Round 2 found
    the same set in "all but one of the pairs tried".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `vignettes/overlap.Rmd:601-604` (row 130) and `:655-657` (row 141) — an adverb
  is computed and the sentence round it is written for one of its two values.
  - Line 656: "The second misses it on two of the four, `` `r basic_narrow` `` too, so the
    choice between those two could go the other way on other surveys." `basic_narrow` is
    "clearly" once either miss is 2 Monte Carlo standard errors below the bar, and they are 1.63
    and 1.90. With two fewer of the 2,000 `unequal` surveys covered by the reflected interval
    (0.8855 for 0.8865) that miss is 2.04 below, and the page prints "clearly too, so the choice
    between those two could go the other way", beside "narrowly" for the interval kept. "too"
    also needs `iv_narrow` to be the same word. Nothing stops the build: line 635 holds the
    count of misses and that each is below the bar.
  - Line 601: "That choice was made `` `r smooth_narrow` ``: the next ... just past what the
    rule counts as a tie". At `tie_clear` of 2 or more the page prints "made clearly ... just
    past what the rule counts as a tie". It is 0.59 now, and line 547 holds only that it is
    above 0.
  - The other two computed adverbs read true either way (line 505, and line 655 up to its
    comma). The two fixed phrases beside a margin are guarded: "though at 400 only just" by line
    552, and "short of the 2" by line 498.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

- **[fragile]** `vignettes/overlap.Rmd:638-640` (row 136) — "three were tried on the four
  surveys in the table above, in a run of 2,000 surveys of each, separate from the one behind
  that table." The table above this sentence is table 3, the smoothing run's: three numbers of
  detections by four smoothings, 1,000 surveys. The four surveys are table 2's, two tables and
  a subsection up. Round 3's sixth finding was this reference by position ("the next two
  tables"), and its fix named the tables at lines 423 and 705; this sentence kept "the table
  above". Table 4's caption does name them.
  - **Rule:** none

- **[fragile]** `R/pk_fit_overlap.R:5-6` (and `man/pk_fit_overlap.Rd`, the description; row
  168) — "The detections of each species are smoothed into a pattern of activity round the
  clock, and the overlap is the area the two patterns share." That is the estimate where the
  scarcer species has fewer than 50 detections. With 50 or more it is read at the detections and
  is not that area: 56.3% against 57.2% in the article's survey, which figure 3's caption now
  says in so many words (round 2's first finding). The page's second paragraph has it right;
  its first still says what the caption said.
  - **Rule:** code-check.md "A proxy is not the property"

- **[fragile]** `R/pk_fit_overlap.R:198-200` (row 189) — "past about 1.5e5 R returns a scaled
  Bessel function of 0". It is past 1e5.
  - Ran `besselI(x, 0, expon.scaled = TRUE)`: 0.00126 at 1e5, and 0 at 100,001, 1.2e5 and
    above. `overlap_nu_max <- 1e5` is therefore at the last value that works, not two thirds of
    the way to it, and a cap raised to anything the comment allows gives 0 / 0 in `overlap_a()`.
    `R/pk_sim_overlap.R:123` says "past about 1e5" of the same function.
  - **Rule:** code-check.md "One fact derived twice"

- **[fragile]** `data-raw/recovery_mutate.R:2692` `ovl-check-floor` (row 462) and `:2503`
  `ovl-series-nu` (row 441) — two rows whose text names more than, or other than, their edit
  plants.
  - `ovl-check-floor`, "the detections check passing whatever the count": the edit sets `pass`
    to `TRUE` on `detections_b`'s row alone. Ran the same edit on `detections_a`'s row against
    the nine fast files (`pk_fit_overlap`, `pk_sim_overlap`, `recovery-overlap-designs`,
    `pk_diag_sample`, `pk_diag_gof`, `pk_diag_convergence`, `pk_diag_boundary`, `fit-object`,
    `recovery`): no test is red, and a fit of 25 detections of each then has `detections_a`
    passing. The only tests that hold species a's row failing are in the live file
    (`tests/testthat/test-recovery-overlap.R:179`, by reading; not run) and the article's
    `flag("few", "detections_a") == 1`. `tests/testthat/test-pk_fit_overlap.R:337-349` has 120
    and 49 detections, so species a never fails there.
  - `ovl-series-nu`, "species b's kernel given species a's concentration": the edit is `nu =
    nu[[1]]` in the list `overlap_kernels()` returns, which is only what
    `fit$fitted$concentration` reports. The kernel's coefficients are built two lines above from
    `nu[[which]]` and do not change. The row is noticed (lines 76, 109, 414, 431, each comparing
    against the reported concentration), so what it shows red is a wrong report, not a wrong
    kernel.
  - The other three rows that plant one species' half of what they name are covered: the same
    edit on the other half was run here and is noticed (`ovl-kappa-first` at lines 107-108,
    `ovl-delta4-own` at line 152).
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[fragile]** `tests/testthat/test-pk_fit_overlap.R:159` and `:166-167` (rows 318, 319) — the
  test is named "the overlap is the same ... at whatever hour the day starts", and its comment
  says the small-sample estimator "moves in the sixth decimal for any other" turn than a whole
  step of its grid. The sixth decimal is this one survey at this one turn.
  - Ran `pk_fit_overlap(..., nboot = 0)` before and after a turn of 2.3 radians: 2.4e-06 on the
    test's survey; over 60 surveys of the same kind (30 and 45 detections) a median of 7.4e-06,
    1e-05 or more in 25 and at most 3.2e-05; with 10 and 12 detections of two sharp peaks,
    2.5e-04. The assertion (line 172) allows 1e-4 of the estimate, so it holds neither the size
    the comment gives nor the name's "the same".
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[fragile]** `tests/testthat/test-pk_sim_overlap.R:31` (row 291) — "four standard errors
  either side of the first two trigonometric moments about the peak". Lines 32 and 33 are that.
  Line 34 allows `4 * sqrt(0.5 / n)` for the second moment, where 0.5 is its variance only for
  a flat pattern: 4.0 standard errors at a concentration of 0.5, 4.4 at 2 and 31 at 30. The
  first moment still holds the concentration at 30, so nothing is unguarded; the comment gives
  the third line a width it does not have.
  - **Rule:** none

- **[fragile]** `tests/testthat/test-recovery-overlap.R:7` (row 354d) — "research/recovery.md
  has the 2,000-replicate run, which uses another seed." `research/recovery.md` has no word of
  overlap yet: its section is the plan's Phase 7, after the logged run. The seeds do differ
  (20261115, 20261123). The two log READMEs lean on the same section ("every number
  `research/recovery.md` states from it", rows 274 and 277), where it reads as what a log is
  for and is not false. Listed so that Phase 7 closes it.
  - **Rule:** none

- **[fragile]** eight rows are true as checked here, are about numbers a run produces, and have
  no guard. The first is 1.0 Monte Carlo standard error from its line; the rest are far from
  theirs. The bundles are to be built again.
  - `R/pk_fit_overlap.R:23-24` and `man/pk_fit_overlap.Rd:48` (row 170c): "at 1.5 every pair
    ... averaged within 0.014 of it at 400 detections". The bundle has 0.01308 (MCSE 0.00089),
    1.0 standard error inside the number typed. The article computes its own (1.3 points); the
    bundle test holds the choice and not this. The only typed result of a run in the package's
    pages with nothing behind it.
  - `vignettes/overlap.Rmd:605-607` (row 131): "two species with two peaks each". The guard
    holds that one pair is outside, low, and above 79%; three pairs are (`dusk_even` x
    `dusk_wide`, `dusk_uneven` x `dusk_wide`, and `night_1` x `dusk_wide`, which has one peak
    against two).
  - `:713-715` (row 154): "did no harm here". Line 665 holds the average and the flags; the
    coverage in the table beside it (92.1%, 3.5 standard errors above 90%) is not held.
  - `:592-593` (row 126), `:658-659` (row 142), `:716-717` (row 155), `:349-350` and
    `R/pk_fit_overlap.R:41-42` (rows 68, 172b): a direction or an "every" with no guard, each
    far from its line. Narrower humps lower the high pair at every size and step; the draws'
    mean is below the estimate in 60 of 60 fits at the top of the range and 59 of 60 of the
    worked survey; 400 surveys of one pattern twice have a largest estimate of 0.972.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

## Commit 413bfde, as code

- **The tests.** `tests/testthat/test-pk_fit_overlap.R` passes (23 tests, 170 expectations).
  "the interval's ends are held at 0 and at 1 in a fit": its two premises hold (the draws' mean
  5.1e-06 over an estimate of 4.1e-06; the lower end before the hold -9.9e-07), and each end
  can fail: with `overlap_inside()` holding only the top, line 301 is red with six others; with
  it holding only the bottom, line 308 is. The oracle on sharp peaks: 0.00024 on its smooth
  survey against a limit of 5e-4, and 0.0022 on its sharp one, between 5e-4 and 5e-3; line 439
  goes red at a smoothing 2% off, and line 446 with estimator 4's ratio the wrong way up at one
  species' detections.
- **The script.** `data-raw/overlap_smoothing.R` parses (as do the other six scripts the branch
  touched). Its last block, run on the bundle's table, prints "of 3 values of c inside the bar
  from the floor up; the next, c = 1.25, has a worst pair 0.0155, 0.59 MCSE past the tie line":
  the unit of `recovery_smoothing_choose()`, and the article's `tie_clear`. The committed log
  predates the line, as the brief says of the bundles.
- **The article's guards.** Every one holds in the build. Two of those added cannot fail and
  are decoration: `all(basic_short > 0)` (line 635) is taken over rows already chosen as below
  the bar, and `iv_margin > 0` is of a choice the rule only makes at or above the bar, so it fails at
  exactly 90% and nowhere else. The three
  that are missing are the second finding.

## Read against what was measured, and held

- **The agreement with overlap.** "The fourth decimal for patterns like those above, and the
  third for sharp peaks" is true as the size at its largest. Over 60 surveys each: the standard
  designs 3e-05 to 5.8e-04; two sharp patterns an hour apart 1.4e-03 to 3.6e-03; the article's
  own Sharp peaks survey (one sharp species against a smooth one) 2.4e-04 to 7.3e-04, so the
  fourth decimal there, with 27 of 60 at 5e-04 or more. At 140 detections in all the two are
  5e-07 apart, and at 141 up to 4.5e-04: overlap's source switches at `n.grid * 1.1` on the two
  samples together.
- **The count of 50.** The help page reads "recommended if both samples are larger then 50,
  otherwise use Dhat1", so at exactly 50 of the scarcer species it gives estimator 1 and peek,
  by decision 17, estimator 4. Every sentence claims the count and none the edge.
- **"0.02 or more" at the paper's smoothing** (the roxygen, the constant's comment, NEWS). At
  400 detections it is 0.0206, 0.61 standard errors past 0.02. Held by the article's guard on
  the same bundle, and true to the two decimals written for two standard errors either way; the
  article's own sentence carries "only just".
- **The paper.** Read here in the session's copy: the first estimator for small samples and the
  fourth for large, with no count; c = 1.25 and 1.0; the largest of three concentrations in
  Taylor's rule; the best c rising with sample size; pooling sites overstating overlap.
- **Who wrote what first.** The range and the limits on the peaks, and the interval's rule, are
  in the plan at its baseline commit (728c732); the smoothing rule in the plan at 773a0ff and
  in code at 061330f, the commit the smoothing log names, a minute before the run started; the
  interval's rule in code at 391d72a, the commit its log names.
