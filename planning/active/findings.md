# Findings — Backlog move 25: two questions the reads against the books left (#177)

## Issue context

**If we do it:** a user of `pk_fit_multiscale()` reads in its help what its goodness-of-fit check cannot see, and two rows of the alignment read carry a verdict their pages bear out. **If we never do:** the help stays silent where the article is not, and both rows keep a verdict that predates the passages found.

Move 25 of `planning/backlog.md`, which holds the batch as it stands. Start it with `/planning-init` on this issue's number: one phase per batch, one pull request. When the plan finds that a batch, or one of its members, is more than one pull request's work, it carries the first piece and files each other piece as its own issue naming move 25.

**Waits on:** no other move.

## Batch 30: Two questions the reads left

**Why here:** both turn on the same two alignment files, and one run of the alignment check serves both

**Touches:** `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `research/references.csv`, `research/references.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`, `R/pk_diag_gof.R`, `R/pk_fit_multiscale.R`, `man/pk_diag_gof.Rd`, `man/pk_fit_multiscale.Rd`, `NEWS.md`

#81: multi-scale's goodness-of-fit check does not see DNA that is likelier in some sites' samples than in
others': in the logged run it rejected 2% of such surveys and 4.5% of sound ones. The article says so and
the two help pages do not. #83: two rows of the pattern's file, a false detection and a run that refuses
to write a result, keep a verdict given before the passages #83 lists were found; multi-scale's file has
the first of them too. A help line moves no model's digest, so the suggested answer costs no logged run; it
does move the lines that the two alignment files and `research/references.csv` cite, so those rows are updated and the
check is run with its planted defects. `research/references.md` counts six rows as outside the books, which a
changed verdict makes stale. A new page or quote changes the counts the check pins for each file. #83 reads each
passage on its printed page before its verdict is written. The reads of #56 and #80 meet the same question, a rule
fixed before its results, so whichever is second reads the first's verdict.

**Gate:** for #81, a sentence in `?pk_diag_gof` and `?pk_fit_multiscale` (suggested), or a second statistic,
which is measured first and costs multi-scale's logged run, so it is split from this move as an issue of
its own. For #83, the verdict of each row, from the options in its body, which the plan puts to the owner with the
passages beside them.

Members: #81, #83.

| issue | title |
|---|---|
| #81 | Multi-scale occupancy's goodness-of-fit check cannot see theta that differs among sites: a second statistic, or one as now |
| #83 | Two verdicts of the alignment read, with pages found since: a false detection, and a rule that refuses a result |


## What the planning session measured (2026-12-31, at `1f97127`)

### The check as it stands

- `Rscript data-raw/bayesian_alignment_check.R` on the default branch's tip: PASS for all three
  models in 10 seconds, on a machine with both books' PDFs. Quotes 25 (pattern), 4 (multi-scale),
  4 (removal); page citations 124, 57, 71, as the entries pin them.
- Rows with the verdict `outside the books`: six in the pattern file (`optimiser_code`,
  `gof_refit`, `gof_chat`, `bar_refuses`, `no_false_positive`, `visits_independent`), two in
  multi-scale's (`visits_independent`, `no_false_positive`), two in removal's
  (`optimiser_not_run`, `visits_independent`).
- The planted-defects runner reads each model's pins from the check, so a changed `n_pages` or
  `n_quotes` needs no edit there. It runs from the tree as committed. Its last full log
  (2026-11-28) had 118 defects. How long it takes was not measured.
- The logs' README does not list each run's log, so the two new logs need no line there.

### What a help line moves

- The recovery digest: nothing. `R/recovery.R` digests each source file "parsed and deparsed, so
  a comment or a blank line changes nothing".
- The check's word counts (`mentions`): nothing. `code_lines()` drops every line that starts
  with `#`, a roxygen line included.
- Cited lines: the pattern file's rows `gof_alpha` (`R/pk_diag_gof.R:82`), `gof_refit` (`:114`),
  `gof_p_value` (`:123`) and `gof_chat` (`:125`); twenty-four rows of multi-scale's file cite
  `R/pk_fit_multiscale.R`, and one of them (`visits_independent`, line 11) sits above
  `# Diagnostics`. Removal's file cites neither.
- `research/references.csv`: two rows anchored in `R/pk_diag_gof.R` and four in
  `R/pk_fit_multiscale.R`. Five of the six name lines in their prose (the references entries at
  lines 72 to 74, 139 to 142 and 144 to 147, and a line beside two anchors). The anchors
  themselves are text, held to one line each by `tests/testthat/test-references.R`.
- Two of the twelve rows of `research/references.csv` anchored on lines of
  `research/references.md`'s table are the ones that begin `no_false_positive` and `bar_refuses`.
  (The count of twelve is round 4's, 2027-01-01; this line first read as if the two were all.)

### Where the tree names #81 and #83 today

- `research/bayesian_alignment.md`: the header (line 10), "Is not detected the same as absent?"
  (line 157), the rows `bar_refuses` (line 396) and `no_false_positive` (line 413), and "Limits
  of this review" (line 470).
- `research/bayesian_alignment_multiscale.md`: the header (line 7), "Can the check see what the
  model adds?" (lines 91 to 93, with "the help pages do not"), and the rows `gof_statistic`
  (line 218) and `no_false_positive` (line 227).
- No file under `R/`, `vignettes/`, `data-raw/` or `tests/` names either.

### The article's sentence the help would follow

`vignettes/multiscale.Rmd`, "What does the goodness-of-fit check see?": "It does not see DNA
that is commoner at some sites than others. The check counts positive replicates within a
sample, and those say nothing about how samples differ among sites."

The measured rates, multi-scale's rows of `research/recovery_gof.csv` (40 sites, 5 samples, 6
replicates, 200 surveys, 99 simulated surveys each): `holds` 0.045, `theta_differs` 0.02,
`p_differs` 1.

### The passages #83 lists, searched for

A search of each printed page's text for the phrase #83 quotes, not a read of the page:

| book | page | found |
|---|---|---|
| Rethinking | 8 | "mistaken confirmations (false positives) and mistaken disconfirmations (false negatives)" |
| Rethinking | 9 | "rendering both true-detection and false-detection plausible" |
| Rethinking | 49 | a blood test's false positives |
| Rethinking | 51 | "That's the false-positive rate, like the 5% of conventional significance testing" |
| Rethinking | 97 | the box on p-hacking, "adjusting the model and the data to achieve a desired result" |
| Rethinking | 249 | "occupancy" detection, named |
| Rethinking | 319 | "In p-hacking, many justifiable analyses are tried, and the one that attains statistical significance is reported" |
| Rethinking | 499 | "An entire category of models, occupancy models" |
| Rethinking | 521 | "15.3.2. Discrete error", "These ki values replace the parameter k in the previous model, becoming the weights for averaging over our uncertainty" |
| Rethinking | 554 | "false positives" beside Popper; the page is mostly on false discoveries |
| Rethinking | 555 | "If you are not designing your analysis before you see the data", "Pre-plan your research together with the statistical analysis", "If you must change the plan, that's fine. But document the changes and justify them." |
| BDA3 | 16 to 19 | the false-match rate of record linkage |
| BDA3 | 245 | "a 2% chance of falsely finding cancer if the tumor is actually benign" |

BDA3 p. 150 was not searched; the pattern file already cites it.

### Other sessions on the same files

- Move 28 (#56, activity overlap against the two books) was claimed for another session on
  2026-12-31, one minute after this move. It is in the same lane, waits on nothing, and edits
  `research/bayesian_alignment.md`, `data-raw/bayesian_alignment_check.R` and the logs folder.
- Move 26 (#65) is in flight on `research/recovery.md`, which this move does not edit.
- No pull request was open on the repository when this plan was written.

### Packages

The check of installed first-party packages found the package that reads the electrofishing
files behind its release on the planning machine (0.19.0 installed). Three fish-reader tests
skip below 0.22.0. This move edits nothing they read.

### After the plan review (2026-12-31)

- Words outside tables: the pattern file 4,838, multi-scale's 2,759, removal's 3,221.
- The check counts 56 rows in the pattern file and 36 in multi-scale's; `research/README.md`
  says 55 and 37. Noticed, not changed here.
- Move 26's parked plan (its branch is on origin) edits a line of `R/pk_fit_multiscale.R`, the
  three alignment files and two sentences of `research/references.md`, and commits an alignment
  log.
- Of the references rows that name lines of the two files under `R/`, three name lines below
  the new sentences (72 to 74, 139 to 142, 144 to 147).
- The planted-defects runner prints its log and writes no file. A run of the check for every
  model on a branch named for an issue writes that branch's log of the day; a run of one model
  writes none.
- `recovery_refused()` in `R/recovery.R` is what `data-raw/recovery_run.R` reads before it
  stops with "nothing was written".

## At the resume (2027-01-01)

### The owner's answers

#177's body, "Answered at the plan gate, 2027-01-01", by the repository's owner: 1 (a), one
statistic, as now; 2 (a), `no_false_positive` differs; 3 (a), `bar_refuses` aligned. Each is
recorded in `task_plan.md` and none is left open.

### What moved on the default branch since the park

Move 28 (#56) and #47 merged, and 0.11.2 was released. Of the files this plan names:
`NEWS.md`, `data-raw/bayesian_alignment_check.R`, `-check-model.R`, `bayesian_alignment_mutate.py`,
two logs, `planning/backlog.md`, `research/README.md`, `research/bayesian_alignment.md` and
`research/lessons.md`. Read against the phase: the check has a fourth model; the pattern's file
has 58 rows; `research/README.md` now gives the check's counts; overlap's read reaches `aligned`
on p. 555 for its two rules written before their runs (`smoothing_rule`, `interval_rule`), which
is the verdict the owner gave `bar_refuses`. Move 26 (#65) is open as a pull request and has not
merged.

### The baseline, one model at a time (no log written)

| model | quotes | page citations | rows | verdicts |
|---|---|---|---|---|
| occupancy | 25 | 124 | 58 | aligned 34, differs 9, differs by design 4, no bearing 5, outside the books 6 |
| multiscale | 4 | 57 | 36 | aligned 24, differs 5, differs by design 3, no bearing 2, outside the books 2 |
| removal | 4 | 71 | 36 | aligned 23, differs 3, differs by design 4, no bearing 4, outside the books 2 |
| overlap | 6 | 58 | 33 | aligned 11, differs 12, differs by design 1, no bearing 8, should change 1 |

All four PASS. Lints before any edit: `R/pk_diag_gof.R` 0, `R/pk_fit_multiscale.R` 0.
Words outside tables before the edits: the pattern's 4,865 (move 28 added 27 to the 4,838 of the
park), multi-scale's 2,759, overlap's 2,995.

### The help sentence, held to the code

- `multiscale_chisq()` tabulates the samples by their number of positive replicates, within each
  number of replicates run, and sums the expected counts over the same samples: no site is in the
  table. Run: on a survey of 40 sites, 5 samples and 6 replicates fitted with one value each, the
  statistic was 1.982111, and 1.982111 with the 200 samples dealt to other sites at random (the
  survey drawn after `set.seed(3)`; the probe's script is not kept, and rounds 1 to 3 of the review
  each showed the same on a survey of their own); with
  replicates 4 to 6 not run at half the sites, 3.510723 both ways when samples were dealt within
  each number run.
- The sentence is scoped to a fit that gives every site one value, and to the surveys measured:
  multi-scale's rows of `research/recovery_gof.csv`, 40 sites, 5 samples, 6 replicates, 200
  surveys, 99 simulated each: `holds` 0.045, `theta_differs` 0.02, `p_differs` 1. So "failed the
  check no more often than surveys the model fits" is 0.02 against 0.045.
- `devtools::document()` wrote `man/pk_diag_gof.Rd` and `man/pk_fit_multiscale.Rd` and nothing else.

### Cited lines that moved

The help sentences added 5 lines to `R/pk_diag_gof.R` (at line 36) and 7 to
`R/pk_fit_multiscale.R` (at line 42). Renumbered from the check's own output: the pattern's four
rows on `R/pk_diag_gof.R` (`gof_alpha` 82 to 87, `gof_refit` 114 to 119, `gof_p_value` 123 to 128,
`gof_chat` 125 to 130) and 23 of multi-scale's on `R/pk_fit_multiscale.R`, each by 7;
`visits_independent`, at line 11, did not move. Removal's and overlap's files cite neither. A
search of the tree outside `planning/archive` and the logs found no prose that cites a line of
either file outside the two tables.

### The references rows' lines, printed

| row | lines it named | lines printed from the file | now |
|---|---|---|---|
| `R/pk_diag_gof.R`, the entry for MacKenzie and Bailey (2004) | 72 to 74 | the entry is at 77 to 79 | 77 to 79 |
| `R/pk_diag_gof.R`, "The c-hat of line 12" | 12 | line 12 holds "The `note` also gives c-hat" | unchanged |
| `R/pk_fit_multiscale.R`, the entry for Nichols et al. (2008) | 139 to 142 | 146 to 149 | 146 to 149 |
| `R/pk_fit_multiscale.R`, "on line 10" | 10 | line 10 holds "fitted by maximum likelihood" | unchanged |
| `R/pk_fit_multiscale.R`, the entry for Schmidt et al. (2013) | 144 to 147 | 151 to 154 | 151 to 154 |
| `R/pk_sim_multiscale.R`, the entry for Schmidt et al. (2013) | 41 to 44 | 41 to 44 | unchanged (file not edited) |

`tests/testthat/test-references.R` with `NOT_CRAN=true`, from the source tree: 295 passed, none
failed, errored or skipped.

### The passages, each read on its printed page

Both PDFs' text taken once by page (`pdftotext -layout`, ligatures spelled out, the printed page
the PDF's page less 16 and less 10).

| book | page | the sentence | what the passage is about |
|---|---|---|---|
| Rethinking | 8 | "There are mistaken confirmations (false positives) and mistaken disconfirmations (false negatives)." | ch. 1, "Observation error": a claimed sighting of a woodpecker thought extinct, as a counterpoint to falsification by one observation. No model |
| Rethinking | 9 | "Measurement is complicated in both cases, but in quite different ways, rendering both true-detection and false-detection plausible." | the same section: the woodpecker and a measurement of neutrinos. No model |
| Rethinking | 49 | a blood test that "also make[s] mistakes, though, in the form of false positives" | ch. 3: Bayes' theorem on a test's result |
| Rethinking | 51 | "That's the false-positive rate, like the 5% of conventional significance testing." | ch. 3, a box on significance testing |
| Rethinking | 97 | p-hacking, "the practice of adjusting the model and the data to achieve a desired result" | ch. 4, a box on choosing priors before the data |
| Rethinking | 249 | "'occupancy' detection models, where specific values of the outcome (usually zero) cannot be trusted" | ch. 8, a box on notation: a variable both observed and unobserved |
| Rethinking | 319 | "In p-hacking, many justifiable analyses are tried, and the one that attains statistical significance is reported." | ch. 10, a box on sensitivity analysis |
| Rethinking | 499 | "An entire category of models, occupancy models, exists to take this duality into account." | ch. 15, missing data |
| Rethinking | 521 | "These ki values replace the parameter k in the previous model, becoming the weights for averaging over our uncertainty." | ch. 15, "Discrete error": a cat's presence at a house recorded with a probability, as a predictor of birdsong. The words false positive are not in the section |
| Rethinking | 554 | "If most theories are wrong, most findings will be false positives." | ch. 17, a list of what shapes scientific discovery |
| Rethinking | 555 | "If you are not designing your analysis before you see the data, then your analysis may overfit the data in ways that regularization cannot reliably address."; "Then analyze the data as planned. If you must change the plan, that's fine. But document the changes and justify them." | ch. 17: the quality of data analysis, and openness. About a study and its data |
| BDA3 | 16 to 19 | "The false-match rate is then defined as the number of falsely matched pairs divided by the number of declared matched pairs." | ch. 1, record linkage: a mixture of scores for true matches and non-matches |
| BDA3 | 150 | "we use the checks not to accept or reject a model but rather to understand the limits of its applicability in realistic replications" | ch. 6, "Multiple comparisons": no adjustment for tests chosen by inspection of the data, since a check is not a test to accept or reject. Already cited by the pattern's file; not a page for `bar_refuses`, whose bar does refuse |
| BDA3 | 245 | "a 2% chance of falsely finding cancer if the tumor is actually benign" | ch. 9, a decision analysis |

### The searches of both books' whole text

- **A false detection.** The family `false (positive|detection|negative|alarm|match|discover|
  presence|absence)`, `falsely`, `misidentif`, `misclassif`, `specificity`, `contaminat`, `imperfect
  detection`, `detection error`, `true-detection`: 52 hits, each read. Beyond the pages above:
  Rethinking p. 336 (a warning that is a false alarm), pp. 571 and 581 (notes and references);
  BDA3 pp. 144, 445, 447, 494 and 495 (a contaminated normal: outliers), pp. 370 and 386 (falsely
  precise), p. 420 (a survey category misclassified, a reason for leaving it out), pp. 611 and 617
  (references). And `detect*|occupancy|capture-recapture|sighting`, each hit read; occupancy models are
  named on Rethinking pp. 249 and 499 only, and BDA3's hits are a detection limit of an assay
  (pp. 473, 476), an exercise on capture-recapture (p. 233) and the verb. No hit puts a false
  detection in a model whose outcome is a detection. The rows do not say so: each says what its
  two pages are about and stops.
- **A plan fixed before its results.** The family `pre-?regist`, `pre-?plan`, `before (seeing) the
  data`, `designing your analysis`, `after seeing the data`, `forking paths`, `post hoc`,
  `fishing`, `p-hack`, `chosen by inspection`, `in light of the data`, `as planned`, `change the
  plan`, `(fixed|decided|specified) in advance`, `data dredging`, `multiple comparisons`, each hit
  read (the family is abbreviated here, and a count of hits turns on its exact form, so none is
  given). Beyond the pages above: Rethinking p. 234 (data dredging, of model selection), the
  "garden of forking data" (a counting device, not a warning); BDA3 pp. 96, 150 and 186 (multiple
  comparisons, handled with a hierarchical model), p. 198 (what was decided in advance to be
  reported), pp. 163 and 225 (a sample size fixed in advance). No sentence about what neither
  book has was written from this: `bar_refuses` says its page is about a study and its data.

### `bar_refuses`, held to the code

`data-raw/recovery_run.R` lines 116 to 121: `missed <- summary[recovery_refused(summary), ]`, and
where it has a row the script prints it and stops with "nothing was written", above every write.
`recovery_refused()`, called with the package loaded from the source tree on made-up summaries:
a standard design that meets the bar with no error, FALSE; one whose bias is 0.03, TRUE; one with
a fit that raised an error, TRUE; a hard design that misses with errors, FALSE. The script was
not run. The bar itself was set at #3's plan gate (`R/recovery.R`, the comment above
`recovery_bar`).

### The counts the check pins

| file | added by hand | the check's count | pinned |
|---|---|---|---|
| the pattern's, quotes | 2 (pp. 9 and 555) | 27 | `n_quotes` 25 to 27 |
| the pattern's, page citations | 16: the two quotes'; pp. 8, 521, 249, 49, 51, 245 and 16 to 19 in "Is not detected the same as absent?"; pp. 97 and 319 in "Is the bar a fair test of a fit?"; two in `bar_refuses`, one in `standard_rule`, two in `no_false_positive` | 140 | `n_pages` 124 to 140 |
| multi-scale's, quotes | 0 | 4 | unchanged |
| multi-scale's, page citations | 4: p. 555 in the principle, pp. 9 and 521 in `no_false_positive`, p. 555 in `standard_rule` | 61 | `n_pages` 57 to 61 |

Verdicts after: the pattern's aligned 35, differs 10, differs by design 4, no bearing 5, outside
the books 4; multi-scale's aligned 24, differs 6, differs by design 3, no bearing 2, outside the
books 1.

### Every claim this branch wrote or changed

A search of `research/`, `R/`, `man/`, `vignettes/` and `NEWS.md`, ignoring case, with a pattern
engine that honours word boundaries (`git grep -P`; `-E` with `\b` found almost none of these),
for `#81`, `#83`, "outside the books", "help pages", "question it file" and six, nine, ten.

| where | the claim | checked against | |
|---|---|---|---|
| `R/pk_diag_gof.R`, `R/pk_fit_multiscale.R`, their `man/` pages, `NEWS.md` | the check does not see DNA likelier in some sites' samples where the fit gives every site one value; the statistic counts over all the sites together; measured on equal samples and replicates; failed no more often | `multiscale_chisq()` run both ways; `research/recovery_gof.csv` | written |
| the pattern's header | three rows read again on 2027-01-01; #83 answered by the owner that day | the rows; #177's body | changed |
| the pattern's header, "... are what is open" | cut. It listed the issues open about the file, and was found short twice: round 1 of the review found #33 in it, closed since 2026-11-29; its rewording named #38 and #107, and round 2 found #182 open and not in it. A list of what is open is GitHub's to give | GitHub, asked at each round that found it short (`review-round1.md` to `review-round4.md` hold what each saw). No list is kept here: round 4 found the one this cell held short too, of an issue filed twenty minutes before | cut in round 2, and its list here cut in round 4 |
| the pattern's two part headings, "Is not detected the same as absent?" and "Is the bar a fair test of a fit?" | the chapters each part cites | a script that lists the chapters each part's body cites beside the ones its heading names, over the three files this branch touched; quotes' pages by hand (p. 9 is ch. 1, p. 555 ch. 17) | changed in round 1 of the review |
| the pattern's "In brief" | "Ten more rows differ ... none of those ten" | the check: differs 10, differs by design 4 | changed from nine |
| the pattern's "In brief", "Six rows did" and "What should change", "Six rows were" | the rows that should change after #18 | not a count of verdicts today | kept |
| the pattern's "nine checks returned with every fit", "Five of the nine" | checks, not rows | | kept |
| the pattern's "Is not detected the same as absent?" | the passages of pp. 8, 9, 521, 249, 49, 51, BDA3 245 and 16 to 19; `no_false_positive` differs, `visits_independent` outside the books | each page above | changed |
| the pattern's "Is the bar a fair test of a fit?" | p. 555's sentence and what the page allows; pp. 97 and 319; `bar_refuses` aligned | each page above; the refusal run | changed |
| the pattern's rows `bar_refuses`, `standard_rule`, `no_false_positive` | as above | as above | changed |
| the pattern's "Limits of this review" | the two rows had the verdict until 2027-01-01 | the rows | changed |
| the pattern's other "outside the books" (`optimiser_code`, `gof_refit`, `gof_chat`, `visits_independent`, closure in prose) | four rows | the check: outside the books 4 | kept |
| multi-scale's header, "In brief", "Can the check see what the model adds?", row `gof_statistic` | the help pages say it; one statistic, owner, 2027-01-01 | the two help pages; #177's body | changed |
| multi-scale's "Does the rule name where the model works?", row `standard_rule` | p. 555 asks for a plan first and allows a documented change; the line the floor is read on was chosen after both were seen | p. 555; the row's own sentence, unchanged | changed |
| multi-scale's row `no_false_positive` | pp. 9 and 521; differs | the pages | changed |
| multi-scale's "Thirty-six choices" | a count of rows | the check: 36 rows | kept |
| multi-scale's "31 of the 78 the script measures" and "Nine outside it meet too" | counts of the samples run, in the part this branch added a sentence to | first kept as counts of surveys and not of verdicts, without being held to the bundle. Round 4 held them to it: `inst/vignette-data/samples_multiscale.rds`, rebuilt for #109, has 102 kinds, 49 inside the rule and 12 outside that meet by 2 errors or more. The sentence predates this branch | left, and filed as #201 |
| `research/README.md`, multi-scale's row, "the form its search is made on" among its own choices | the search on a form has been the pattern's row since #93, as multi-scale's "In brief" says | the check's entry for multi-scale, which lists `search_form` for neither | cut from the row in round 4; it predates this branch |
| overlap's header and "Limits" | #83 asked; the owner's answer was the same | the pattern's rows | changed (two phrases; 2,995 words to 2,998) |
| `research/references.md` | six rows had the verdict when this was read; since #83 two are read on the books' pages; four keep it | the check: outside the books 4 | changed |
| `research/references.md`, "the six rows #18 left outside its two books", "Two of the nine", "one of the nine" | what #18 did; rows with no source in the store | | kept |
| `research/README.md`, multi-scale's row | the question it filed, answered | #177's body | changed |
| `research/public.md`, "each row #18 left `outside the books`" | what #18 did | | kept |
| `standard_rule` in removal's file and in overlap's | neither cites p. 555; each says its rule was written before the results | #83 names the pattern's file and multi-scale's. A search of the four files for rows that speak of a rule set before its results or its run (a word search, so it can miss one) found without the page: those two, and removal's `gof_statistic` and `gof_sites_statistic` | left, and named in the pull request |

Words outside tables, each counted at a commit: the pattern's 4,865 at the merge-base and 5,344
at `4f6ae4c`, before the review; multi-scale's 2,848 (under 3,000) and overlap's 2,998, which the
review's fixes have not moved. The pattern's count after the review is under "After the review",
below, taken once its last fix was committed.

### What the review found that was not changed

- **`gof_statistic`, multi-scale's row, keeps `differs`.** Round 2 of the review read the row's
  new sentence (the owner's decision of 2027-01-01 to keep one statistic) beside the table's
  legend, "`differs by design` names where the decision is recorded", and noted that every other
  row whose difference the owner decided to keep carries `differs by design`. The verdict is kept
  because #81 names it: its second option, the one the owner answered, says "the read's row stays
  `differs`, as occupancy's does". The legend says what a `differs by design` row holds, and does
  not say a row that records a decision must be one. Changing it is the owner's, and
  `review-round2.md` lists what a change would touch; the pull request's body names it.
- **The pattern's heading "Is the optimiser believed?"** names Rethinking ch. 2 and BDA3 ch. 4
  and 13, and its part also cites Rethinking ch. 4 and BDA3 ch. 14, since #93. Not this branch's,
  and left; the pull request's body names it.

## After the review (2027-01-01)

Written before the review's last round, so that round reads it; each line names the commit it
was measured at.

- **The second merge.** Origin's default branch moved to 0.12.0 while the review ran, and was
  merged at `48dd47b`. `NEWS.md` conflicted: the development section sits above `# peek 0.12.0`,
  and below it the file is the default branch's, byte for byte. Under `research/` the merge
  touched `boundary.md`, `dependencies.md`, `lessons.md`, `public.md` and `records.md`; it
  touched neither file under `R/` that this branch edits, no alignment file, not the check, its
  body, its page reader or its planted-defects runner, and not `test-references.R`. So no row
  was renumbered again, and the references rows' lines, printed again at `48dd47b`, are as
  recorded above (77 to 79; 146 to 149; 151 to 154).
- **Move 28's verdict on a rule written before its results,** read beside this move's rows:
  overlap's `smoothing_rule` and `interval_rule` are `aligned` on p. 555, the page and the
  verdict the pattern's and multi-scale's `standard_rule` and the pattern's `bar_refuses` now
  carry.
- **The suite** at `48dd47b`, from the source tree with `TESTTHAT_CPUS=4` and `NOT_CRAN=true`:
  0 failed, 0 warnings, 6,713 passed, 4 skipped. Three skips are the tests that need a newer
  copy of the package that reads the electrofishing files than this machine has; the fourth is
  a multi-scale test that skips on the installed `unmarked` by its own rule. The recovery bundle
  tests are among those that passed, with no logged run made. (At `4f6ae4c`, before the review
  and the second merge: 0 failed, 6,519 passed, the same 4 skipped.)
- **Lints** of `R/pk_diag_gof.R` and `R/pk_fit_multiscale.R` at `48dd47b`: 0 and 0, as before
  any edit. `pkgdown::check_pkgdown()`: no problems found. `devtools::document()`: no change.
- **The check for every model** at `48dd47b`, the tree as committed: PASS, and its log is
  `data-raw/logs/bayesian_alignment/20270101_i177_bayesian_alignment_check.txt` (committed as
  `29cf4aa`). The md5 it gives each of the four alignment files is that file's at `29cf4aa`.
- **The planted defects** at `29cf4aa`, the tree as committed (its log's head says so): 125
  defects, 125 failed as expected; 68 of the 70 failures the check can report were seen red, and
  the two that were not are the two the runner lists as unplantable. It took 4 minutes 18
  seconds by the clock (05:11:52 to 05:16:10 UTC). Its output was written outside the tree and
  copied in as `20270101_i177_bayesian_alignment_check_planted-defects.txt` (committed as
  `e346474`); the md5 it gives the check, its body and the page reader is each file's at `e346474`.
- **`data-raw/references_check.R`** was not run: no row of `research/references.csv` changed its
  page or its quote (three rows changed a line number in their claim).
- **The public-text scan** (`data-raw/public_scan.py --only tree`, the terms rebuilt outside the
  repository) at `e346474` and at origin's default branch, side by side: the counts by kind are
  the same, and no kind has a file on the branch that the default branch lacks.
- **Words outside tables** at `e346474`: the pattern's 5,345 (4,865 at the merge-base, so up
  480); multi-scale's 2,848; overlap's 2,998.
