# Review round 2: round 1's fixes, then the branch (#56)

One reviewer, on 2026-12-31, on the branch at `22b0168`, in a clone of its own named `peek` and
five more clones for guards taken out and values changed. Nothing in the checkout was edited but
this file. Round 1's two findings files and the diff of its fixes (`git diff b4050e3 22b0168`)
were read first, and each fix was checked as round 1 checked the original: the code run, the
printed page read whole, the whole text of both books searched, the cells evaluated.

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and in
  full "Do not edit files a long test run is reading", "Documentation Staleness", "An assertion
  that matches an interpolated value cannot see the claim around it" and "Extracted PDF text
  carries corrupted glyphs, and a tolerant parser turns them into wrong numbers". 21 of 39
  headings not read past the index.
- `code-check-r.md`: 9 headings read in full: "`nzchar(NA)` is TRUE — non-empty checks silently
  pass NA", "A `data-raw/` script must load the source tree, not the installed package", "Rscript
  reads a script as it runs, so never edit a script while a run of it is in flight", "`$` on a
  list partial-matches, so a longer sibling key answers for a missing one", "`deparse(body(f))`
  excludes formal defaults, so a body scan cannot see a default", "A test from n random resamples
  cannot report a p below 1/n, so a 0 is not "< 0.001"", "`source()`ing a config into the render
  environment leaks it into the next render", "Numeric routines that err at their edge, and
  `round()`", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely
  than it looks". 133 of 142 not read past the index.
- `code-check-shell.md`: none read, 79 not read past the index: the only shell the diff adds is
  the resume block a skill wrote into `planning/active/progress.md`.
- `code-check-spatial.md`: none read, 103 not read past the index: the diff has no spatial code.
- index, diff and changed files read from file.

## What was run

| what | result |
|---|---|
| `Rscript data-raw/bayesian_alignment_check.R <model>`, each of the four, one at a time, tree as committed | PASS each: 58, 36, 36 and 33 rows; 24, 30, 21 and 18 settings; overlap 6 quotes, 57 citations, 12 numbers; aligned 11, differs 12, differs by design 1, no bearing 8, should change 1 |
| `python3 data-raw/bayesian_alignment_mutate.py`, tree as committed (19:17:02Z to 19:20:00Z) | 131 runs; `125 defects, 125 failed as expected; ALL AS EXPECTED`; 70 failures the check can report, 68 seen red, the 2 excused. The five `csvs_own` cases: 7, 7, 7, 7 and 6 FAIL lines. The author's counts |
| the runner with the arm `basename(f) == f` taken out of the guard | NOT AS EXPECTED, "a file of a model's own run named by a path" (it passes) |
| the runner with the arm `grepl("\\.csv$", f)` taken out | NOT AS EXPECTED, "a file named as a model's own run that is no CSV" (the read stops on R's error) |
| the runner with the arm `!file.exists(path)` taken out | NOT AS EXPECTED, "a file of a model's own run that is not there" (R's error) |
| the runner with the guard on a `model` column never true | NOT AS EXPECTED, "... that has a column of models" (6 lines), and the call listed as an unexplained failure |
| the runner with the arm `!is.na(f)` taken out | **ALL AS EXPECTED, 125 of 125.** No case shows this arm red. Not a finding: run by hand, a logical `NA` then stops the run on R's own error (exit 1, no FAIL line) and a character `NA` is still refused by the other arms, so nothing passes that should not |
| ten other values of `csvs_own` on overlap's own file, with the guard as committed | each fails the right way (`NA`, `NA_character_`, a vector with one `NA`, a name with a trailing space, `""`, `"."`, `".csv"`: one line each for the setting; `character()` and `NULL`: the six numbers alone). The file's name with one letter's case changed passes on a disk that folds case |
| six values changed inside the three constants that round 1's fix anchored by their first line, one a run, then the check on overlap | **PASS each of the six**: finding 1 |
| two controls for the same: a one-line constant changed, and the anchored `smooth =` line changed | FAIL each, one line, the anchor's |
| `recovery_smoothing_choose()` on the run's table of worst pairs, as logged and with its `mcse` column multiplied | 1.5 and 400 as logged; **1.25 at 1.5 and 2 times, no answer at 4 times**: finding 2 |
| the pool's share of the 1,001 three-decimal values, the check's rounding | 0.158 with neither file, 0.176 as the entry stands, 0.500 with the smoothing file alone, 0.516 with both: the header's 0.18 to 0.52 and the file's "about half" hold |
| the spread by smoothing constant (`research/recovery_smoothing.csv`, 25 pairs in range, 400 detections) | 0.02770, 0.02778, 0.02788, 0.02797 at 1, 1.25, 1.5, 2: "2.77 and 2.79 points" and "grew by 0.02 of a point" hold |
| the first term a density's series leaves out, over 200,001 kernel concentrations from 1e-4 to 1e5 and at the steps of the term count | at most 5.1e-10, at a concentration of 0.0722; above 1e-12 from 0.0044 to 11.3: "under 1e-9" holds |
| a fit at the floor of 40 resamples (400 and 400 detections) | no warning, no message, both counts pass, the four other rows not run |
| the same 400 detections given as both species, 200 resamples, five seeds | the estimate 1 less 1e-14; the upper end before it is held 1.027 to 1.030: "to 1.03 in one fit" holds |
| an overlap fit's and a richness fit's `gof` row | each "not run", each ending "so there is no survey to simulate", each with its own reason: the pattern's `recovery_no_gof` holds |
| the nine designs against the rule, and overlap's rows of `recovery.csv` and `recovery_flags.csv` | as the rows say, but for finding 6 |
| both books' whole text by page (`pdftotext -layout`, printed page the PDF's less 16 and 10), searched by word family, each known hit found first (`frequency properties`: BDA3 pp. 92, 96, 98, 176, 535) | findings 3, 4 and 5 |
| BDA3 pp. 267, 301, 505, 506, 548 and Rethinking p. 97 read whole; BDA3 pp. 90, 92, 93, 94, 100, 379 and Rethinking p. 114 read at the passage | below |
| issue #180's body, its two edited sentences | each holds: the designs' surveys are another seed, 2,000 a design, each fitted by `pk_fit_overlap()`; occupancy has `closure` and `falling_p`, removal `falling_p` and `p_differs` |
| the branch's 2,104 added lines searched for private text | none found of these kinds: home paths, absolute paths of a machine, host names, addresses and ports, credential words, mail addresses, another repository's `owner/name#N`. Bare names of private repositories were not checked: this reviewer does not hold the list |

Not done: the package's test suite, the logged runs, the other three issues' bodies (#179, #181,
#182), and the scan `data-raw/public_scan.py`.

## The three verdicts that changed

Each row's text was read against the whole page it cites.

- `peek_own_code`, now `aligned` (BDA3 p. 301): supported. The page recommends programming the
  gradient a second way "as a check on the programming of the analytic gradients", and says two
  that do not return identical results to several decimal places mean a mistake. The row says the
  advice is of a gradient, and the tests it describes are as it says (activity's density and
  concentration, overlap's two estimators, the 5e-4 past 140 detections).
- `resamples_in_designs`, now `aligned` (BDA3 p. 267): supported. The page's example reads a 95%
  interval from 200 draws twice and from 10,000 once and finds them no different in practice, and
  the row says it is of draws from a posterior. The same page's measure of a share's error, which
  the row `nboot_floor` uses against 40 resamples, gives 0.011 for a tail of 0.025 at 200, a
  little under half the tail; the page's own example at 200 is what the verdict rests on, and it
  is on the page.
- `nboot_floor`, now `differs` (BDA3 p. 267): supported. The page asks for "enough draws S so
  that quantities of interest can be estimated with reasonable accuracy" and gives the standard
  deviation of an estimated probability; at the floor that is the tail times the square root of 1
  less the tail, at every level (0.0247 against 0.025 at 0.95). A fit at 40 resamples warned of
  nothing when run.

## Findings

- **[severity: fragile]** `data-raw/bayesian_alignment_check.R:466`, `:473`, `:484` (the three
  second anchors), `:73-75` (the header's sentence), `research/bayesian_alignment_overlap.md:247-250`
  — inside round 1's fix. Round 1's finding 5 named three top-level constants whose values no
  anchor held: the interval run's 999 resamples and its design, the smoothing run's sizes and its
  ten patterns, the table Newton's method starts from. The fix anchored the line each one opens
  on (`recovery_interval_overlap <- list(`, `recovery_smoothing_overlap <- list(`,
  `overlap_kappa_table <- local({`). Each is written over several lines, and its opening line
  holds its name and none of its values. Changed in a clone, one a run, the check on overlap
  printed PASS for each: the interval run's `resamples = 999L` to 500 (the row
  `resamples_in_designs` says "again at 999"); its design to `shifted`; the smoothing run's
  `sizes` to 100, 200, 800 (the row `standard_rule`: "the largest number that run held"); its
  `range` to 0.3 and 0.9; one of its ten patterns commented out, which leaves 36 pairs (the row
  `tuned_on_patterns`: "four of the 45 pairs"); the table's grid from 600 points to 60. A one-line
  constant changed (`overlap_switch <- 40`) failed, as did the anchored `smooth =` line. So the
  header's "each is held only where a row anchors its line" and the file's "each is on a line a
  row cites" read as holding these three, and what is held is that a constant of that name is
  still there. By the repository's notes the package's bundle test digests these files and would notice
  (not run here); the check these two sentences are about does not. The clause is also written over a population it is false of in
  one member: of the nine constants overlap's own files set at their top level (`overlap_switch`,
  `overlap_smooth`, `overlap_interval`, `overlap_kappa_max`, `overlap_nu_max`,
  `overlap_kappa_table`, `recovery_smoothing_overlap`, `recovery_rule_overlap`,
  `recovery_interval_overlap`), `recovery_rule_overlap` is a setting, five of the 18, by the
  header's own sentence three lines above ("every named element ... of the model's
  `recovery_rule_*`"), and the file's limit says the check fails when the rule changes one
  sentence before it says the check asks for no row for a constant set at the top level.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_overlap.md:189` (`smoothing_constant`),
  `:99` and `:38` — inside round 1's fix. "What differs is what the rule read ... the rule read
  bias alone; the spread it did not read" (the row, round 1's words), "It read bias and not
  spread" (the section), "which the smoothing's rule did not read" (In brief). The rule reads the
  Monte Carlo error of the worst pair in both of its steps (`R/recovery-overlap.R:51`,
  `inside <- table$worst + 2 * table$mcse <= bar`, and `:62`, the tie), and the file's own limit
  says how the spread is had from that column (a pair's Monte Carlo error times the square root
  of its 1,000 surveys). Run on the logged table of worst pairs: 1.5 and 400 as logged; with the
  `mcse` column multiplied by 1.5 or by 2 the answer is 1.25; by 4, no value is inside and the
  answer is `NULL`. So the rule's answer turns on the spread of the worst pair, and the margin
  the file reports (0.59 of a Monte Carlo error) is in that unit. The row `smoothing_rule` says
  as much ("inside the bar by two Monte Carlo errors"), two rows below a row that says bias
  alone. What the rule did not do is count spread as a cost beside bias, or read the mean spread
  over the 25 pairs that the file computes; "alone" and "did not read" say more than that. The
  verdict `differs` does not rest on the word.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_overlap.md:193` (`bootstrap`) and
  `:115-117` — inside round 1's fix. "what it has elsewhere under the name is another procedure,
  the Bayesian bootstrap". The pages of BDA3 with the word, by a search of its whole text: 93, 96,
  100, 379, 548 and 571 (and the references and the index). Elsewhere than p. 96, three of the
  five are the classical bootstrap: p. 93 lists it among the methods the section takes up; p. 100
  is an exercise, "Create approximate 95% confidence intervals ... using the jackknife or
  bootstrap"; p. 379 is an exercise, "Get uncertainty in this estimate by bootstrapping the data
  100 times and repeating the above step for each bootstrap sample", to be compared with a full
  Bayesian fit. Only pp. 548 and 571 are the Bayesian bootstrap. The sentence is true of p. 548
  and written of the book; the read's own table of word families lists all five pages, and #182
  has them. The exercise on p. 379 is the nearest thing in either book to what this fit does (an
  estimate's uncertainty from resamples of the data, 100 of them), and neither the row nor the
  rows on the number of resamples names it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_overlap.md:188` (`kernel_rule`) — inside
  round 1's fix. "a weekly and a yearly pattern each modelled with a periodic covariance function
  (BDA3 ch. 21, p. 505)". Read whole, p. 505 opens the example and holds the model's first three
  terms: two trends and the "Weekly quasi-periodic pattern". The yearly pattern ("Yearly smooth
  seasonal pattern using product of periodic and squared exponential covariance function") is
  the fourth term, on p. 506, which the file does not cite or list. The sentence on line 238,
  which cites the same page for the births by date alone, holds.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `research/bayesian_alignment_overlap.md:58`, `:188`, `:235-240` —
  inside round 1's fix. "Neither book has times of events on a circle", with six families
  searched and "no page about such data". The searches reproduce (Rethinking pp. 174, 264, 435,
  441; BDA3 pp. 256, 397; `periodic` finds the births by date on BDA3 pp. 502 and 505 to 509,
  among pages with the word in other senses). A family not searched, a
  date within the year (`day of (the )?year|doy`), finds Rethinking pp. 114 to 122: the day of
  the year of the first cherry blossom in each of about a thousand years ("first day of blossom,
  doy ... ranges from 86 (late March) to 124 (early May)", p. 114), modelled as a normal outcome
  with a spline over the years. That is the time of one event in each turn of a yearly cycle,
  nearer to the sentence's words than the births by date it names as the nearest thing, which are
  counts. The book reads the day as a number on a line and never as a point on a circle, so a
  sentence that neither book treats a time as circular would stand; the flat sentence, reworded
  once already for a word the search had missed, is again wider than its search. (Also found:
  Rethinking p. 378, counts of manuscripts by day of the year.) `research/lessons.md` has the
  rule for a sentence found short of a page twice.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_overlap.md:201` (`hard_designs`) — inside
  round 1's fix. "these judge the number of detections, one sharp peak and one pattern given
  twice". The design `sharp_peaks` sets a one-peak pattern against one of two peaks, at 5 h and
  19 h, each of concentration 30 (`R/recovery-overlap.R:131`); the row's own earlier sentence has
  "peaks of concentration 30". It is one pattern of two sharp peaks.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Read and found sound

- **The `csvs_own` guard as rebuilt.** One message, true of each way a name can fail (not there,
  a path, no CSV's name, missing). Four of its five arms are shown red by a case each, and the
  fifth cannot let a file through (above). The setting is read by `exists(..., inherits = FALSE)`
  after the loop clears every entry's names, so it does not stay behind for the next model. The
  runner's docstring counts five cases, and there are five.
- **The header.** 0.18 to 0.52 is the entry's pool before and after the smoothing file, measured.
  The clause in "WHAT IT CANNOT SEE" is true: any file under `research/` whose name ends `.csv`
  and that has no column named `model` is read whole. The entry's comment on the four checks not
  run is right: `pk_diag_gof()` reads the fit's reason at `R/pk_diag_gof.R:96-99`, and no anchor
  of the pattern's is on those lines.
- **The four second anchors** are each one whole line of its file, there once (the check). What
  three of them hold is finding 1; the fourth, the `order =` default, holds its value.
- **The pattern's row `recovery_no_gof`**, run.
- **The rows and sentences round 1 reworded that hold as written**, each against its page or the
  code run: `estimate_inside` (1.03) and `edge_truth` (the truth is exactly 1, so an interval
  holds it only where its upper end is 1, which is where the moved quantile reached 1; BDA3 p. 90
  is of the normal approximation to a posterior); `estimator_no_model` and the two sentences on
  what BDA3 grants (p. 92, "the large-sample frequency properties of any estimate can be
  evaluated"; p. 94 on unbiasedness outside the limit); `smoothing_constant`'s reading of
  Rethinking p. 97 (the warning is of a model "adjusted in light of the observed data", and the
  page's own procedure is to choose "conditional on pre-data knowledge"); the bootstrap on BDA3
  p. 548 as the Bayesian bootstrap with the classical one in a clause; "Rethinking has the word
  bootstrap once" (p. 478, "helps bootstrap your understanding"), and neither book has the words
  parametric bootstrap; `arithmetic`; the floor of resamples and "the default of 999, and the
  designs' 200"; the limit on the number pool; the two lists of pages read (9 and 15, the check's).
- **The counts.** 33 rows, 11 and 22; of the pattern's 58, 11, 14, 5 and 28; 57 citations by the
  check; the chapters named in each section's heading are the chapters of the pages it cites.
- **Issue #180.**
