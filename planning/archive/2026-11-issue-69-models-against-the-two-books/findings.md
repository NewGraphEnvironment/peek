# Findings — Backlog move 4: The models against the two books (#69)

## Issue context

**If we do it:** multi-scale occupancy, removal, activity overlap and richness are each read against *Statistical Rethinking* and BDA3 with rows the alignment check holds, and `research/bayesian_alignment.md` is consolidated before it grows by four models. **If we never do:** the review covers occupancy only.

Move 4 of `planning/backlog.md`. Run `/planning-init <this issue>` after move 2 (both write `research/bayesian_alignment.md`).

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 4, and places it nowhere in `planning/backlog.md`.

## Batch 4: the models against the two books

**Why here:** one read of the books, one consolidation of the file, and the check's `models` vector extended and run once. Richness's review is owed by #14 and joins when filed.

**Touches:** `research/bayesian_alignment.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`

**At the gate:** one pull request for all four models, or the first two here and the rest split.

| issue | title |
|---|---|
| #39 | Read multi-scale occupancy against Statistical Rethinking and BDA3 |
| #52 | Read removal against Statistical Rethinking and BDA3 |
| #56 | Read activity overlap against Statistical Rethinking and BDA3 |
| #64 | Consolidate research/bayesian_alignment.md before four more models add their rows |

No comment on #69, #39, #52, #56 or #64 (read 2026-11-25).

## Measured for the plan (2026-11-25, `origin/main` at `d13a138`)

**What each model would ask of the check** (the package loaded with `pkgload::load_all()`, its
exports read by the file that defines them, as the check's denominator reads them; logged
checks from `research/recovery_flags.csv`):

| model | lines in its own files under `R/` | defaults | rule elements | check names logged | settings |
|---|---:|---:|---:|---:|---:|
| occupancy | 895 | 6 | 4 | 10 | 20 |
| multiscale | 1,088 | 6 | 8 | 11 | 25 |
| removal | 486 | 2 | 6 | 8 | 16 |
| overlap | 796 | 2 | 5 | 7 | 14 |
| richness | 581 | 3 | 3 | 7 | 13 |

The check's own count for occupancy is 24 settings: it adds the two elements of `recovery_bar`
and the defaults of exports in the files every model shares (`pk_diag_gof(nsim)`,
`pk_diag_gof(alpha)`, `pk_diag_boundary(distance)`), and drops `any`, which is no check.
The counts above read a model's own three files only, so they are a floor for each model.

- multiscale's defaults: `pk_fit_multiscale(psi)`, `(theta)`, `(p)` each `~1`, `(level)` 0.95,
  `(nsim)` 199, `pk_sim_multiscale(missing)` 0.
- multiscale's rule: sites 35, psi_low 0.3, psi_high 0.7, theta_low 0.1, theta_high 0.9,
  detected 0.8, sample_detected 0.8, resampled 0.5.
- multiscale's logged checks: any, optimiser, hessian, standard_errors, boundary,
  sites_with_detection, sites_resampled, samples_replicated, replicates_without_detection, gof,
  boundary_fitted. Three are its own: sites_resampled, samples_replicated,
  replicates_without_detection.
- The `mentions` tripwire, counted over each model's own files with comment lines left out:
  `/aic/` matches 2 lines of `R/pk_fit_multiscale.R`, 2 of `R/pk_fit_removal.R`, 1 of
  `R/pk_fit_overlap.R`, 1 of `R/pk_fit_richness.R`; `/penal|prior|occuPEN/` and `/c.?hat/`
  match none in any of the four.
  Corrected by the plan review: the tripwire reads every file of a model under `R/`, the
  shared ones too. So multi-scale's counts are `/aic/` 4 (2 more in `R/fit-object.R`),
  `/c.?hat/` 1 (`R/pk_diag_gof.R`) and the prior's words 0, counted again 2026-11-25. And the
  settings the check would ask of multi-scale are 29, not 25: 9 defaults, 2 elements of
  `recovery_bar`, 8 of the rule, 10 check names.

**The alignment file by section** (words, table rows included; `research_check.sh` counts
6,955 prose words, rows opening with `|` left out, against its line of 3,000):

| section | words |
|---|---:|
| In brief | 626 |
| The questions, one at a time | 4,213 |
| The choices | 3,398 |
| What should change | 172 |
| What to measure | 272 |
| The starting list | 477 |
| What this means for each model | 916 |
| Limits of this review | 377 |
| The pages read | 52 |

**The check as it stands.** Its last logged run, `20261125_i26_bayesian_alignment_check.txt`
at `26314f8`: PASS, 27 quotes, 124 page citations, 53 rows, 24 settings, 12 starting rows.
The last planted-defects run, `20261124_i67_*_planted-defects-pages-read.txt` at `addd6fa`:
104 of 104, 59 failures the check can report, 57 seen red, 2 excused. Neither log gives a
duration.

**What else reads these files.** `data-raw/references_check.R` reads the alignment check's
`books` lines for BDA3's file and offset, one line a book. No row of
`research/references.csv` is anchored in the alignment file. `CLAUDE.md`'s "Read against two
books" paragraph sends a model's plan to the section "What this means for each model".
`research/README.md`, `research/references.md` and `research/recovery.md` name the file, and
`recovery.md` one row of it (`likelihood_no_prior`).

**Where the run is made.** Both PDFs are under `~/Zotero/storage` on the M1 Max, and
knowledge's `statistics` store is in that repo's main checkout there
(`data/rag/statistics.duckdb`); its md5 is read in Phase 3 against the one the file's header
names.

## Phase 1: the rule the consolidation follows, written before the edit (2026-11-25)

**The rule.** A fact is said once.

1. What the code does, and the line that does it, live in the row of "The choices", which the
   check holds to that line. A `file:line` in the prose is held by nothing: two had gone stale
   by 2026-11-18, and at `d13a138` fourteen of the 41 no longer name the line their sentence
   is about, each read against its file today. The prose cites `R/pk_diag_boundary.R:88` and
   `:82`, `R/pk_diag_convergence.R:44` and `:46`, `R/pk_diag_gof.R:82`, `:89`, `:65` and `:91`,
   `R/recovery.R:29` and `:143`, `R/fit-object.R:76` and `:45`, and
   `data-raw/recovery_run.R:118`, where the rows for the same choices, which the check holds,
   cite `:93`, `:85`, `:57`, `:59`, `:86`, `:93`, `:69`, `:95`, `:30`, `:166`, `:77`, `:46` and
   `:119`; and `R/recovery.R:216`, cited for a check that differs between platforms, is a line
   of the state table's summary. So no `file:line` stays in the prose.
2. The prose keeps each principle with its quotes and pages, and the reading across rows: which
   rows a principle bears on, what they add up to, and what was measured that no one row holds.
3. A sentence is deleted only when a named row restates it or a named place outside the file
   keeps it. A fact in a deleted sentence that no row holds is first written into the row it
   belongs to.
4. A row states one current verdict. "Until #N" and "changed by #N" stay only where the row
   would otherwise misread; the story of how a row came to its verdict is #18's archive and the
   issues it filed.
5. The word count that results is reported, not aimed at.

**Before** (`origin/main` at `d13a138`): 6,955 prose words by `research_check.sh`; 53 rows, 27
quotes, 124 page citations, 15 pages of Rethinking and 24 of BDA3 listed. In "The questions,
one at a time": 1,433 words of principle with its quotes, 841 of *What peek does*, 1,762 of
*Where it stands*, 184 of headings and lead-in. The prose above the table makes 41 `file:line`
citations.

**The estimate at the gate was low.** 3,200 to 3,500 words assumed *Where it stands* would
shrink with *What peek does*. Deleting *What peek does* alone takes 841 words; the principles
and their quotes are 1,433 and are kept whole, so the floor is set by them and by whatever of
*Where it stands* no row restates.

**The four paragraphs of "What this means for each model"** are in the bodies of #11, #12, #13
and #14, each under a sentence that names this file's section (read 2026-11-25): #11's line 17,
#12's line 15 (which also says what decision 17 superseded), #13's line 15, #14's line 15. So
the section can go; those four bodies are the place that keeps it.

## Phase 1: what left the file, and what keeps it (2026-11-25)

**After:** 4,588 prose words by `research_check.sh` (6,955 before), still above its line of
3,000; 53 rows with the same verdicts (aligned 31, differs 9, differs by design 4, no bearing
3, outside the books 6), 25 quotes, 119 page citations, the same 15 pages of Rethinking and 24
of BDA3, 24 settings. No `file:line` is left in the prose above the table (41 before).
The gate's estimate of 3,200 to 3,500 was low by about 1,100 words. What set the floor: the
eleven principles with their quotes are kept byte for byte (1,433 words), and *Where it
stands* came to 1,399 words from 1,762 by the same count, since most of what it says is a reading across
rows that no one row holds (the probes, which rows a principle bears on, what they add up to).
The header and "In brief" are 708 words, the four closing sections 735, and the headings and
lead-in of the questions 207.

Each group that left, and the row or place that keeps it:

| what left | kept by |
|---|---|
| "In brief": the account of the six rows that changed, a paragraph | the rows `gof_keeps_missing`, `no_site_state`, `recovery_gof_off`, `bar_errors_left_out`, `se_delta`, `boundary_reads_headline`; one sentence naming #19 to #22 stays |
| *What peek does*, interval | `interval_wald_logit`, `se_delta`, `interval_coefficient`, `interval_level` |
| *What peek does*, headline estimate | `estimate_at_mean` (the three passes' values 0.529, 0.253 and 0.184 were only in the prose: written into the row), `boundary_reads_headline`, `estimand_parameter` |
| *What peek does*, not detected | `state_summed_out`, `no_site_state` |
| *What peek does*, 0 or 1 | `likelihood_no_prior`, `boundary_limit` (0.2815), `bar_among_the_rest` (+0.122, -0.027) |
| *What peek does*, optimiser | `two_starts`, `start_from_data`, `optimiser_code`, `hessian_limit`, `se_finite`, `sample_checks` |
| *What peek does*, goodness of fit | `gof_statistic`, `gof_simulate_plugin`, `gof_keeps_missing`, `gof_refit`, `gof_p_value`, `gof_alpha`, `gof_chat`, `heterogeneity_case` ("200 surveys a scenario" was only in the prose: written into the row) |
| *What peek does*, the bar | `bar`, `recovery_live`, `recovery_logged`, `standard_rule`, `hard_case_measured`, `bar_refuses` |
| *What peek does*, fits that fail a check | `diag_with_every_fit`, `diag_pass_fail`, `bar_among_the_rest` |
| *What peek does*, covariates | `covariate_place`, `offset_refused`, `missing_visit`, `missing_covariate` |
| *What peek does*, the model wrong | `closure_case` (coverage 0.029 over all fits and 0.033 among the rest, and "none of the eight checks that ran finds it", were only in the prose: written into the row), `falling_p_case` |
| *What peek does*, borrowing strength | `no_pooling`, `aic`; "sites with the same covariates share one occupancy" moved into *Where it stands* |
| *Where it stands*, interval: coverage 0.942 to 0.966 | `interval_wald_logit` |
| *Where it stands*, headline: the pages both books' recovery checks compare with | `estimand_parameter` |
| *Where it stands*, not detected: where a site has no interval | `no_site_state` ("or where the fit has no covariance" was only in the prose: written into the row) |
| *Where it stands*, optimiser: the eigenvalue's limit, and the check that differs by platform | `hessian_limit`, `se_finite` |
| *Where it stands*, goodness of fit: the bootstrap's page, the cut as a calibrated test, 12 of 12 | `gof_refit`, `gof_alpha`, `gof_keeps_missing` |
| *Where it stands*, the bar: the five details in full | `bar_coverage`, `bar_mc_error`, `recovery_live`, `bar_errors_left_out`, `recovery_gof_off`; a clause each stays |
| *Where it stands*, covariates: why an offset was refused, what is tested of missing visits | `offset_refused`, `missing_visit` |
| *Where it stands*, borrowing strength: why the term was refused | `no_pooling` |
| "What should change": three paragraphs on #19, #20, #21 | the rows above; one paragraph stays |
| "What to measure": how a fair measurement should be made, with the occuPEN probe (0.999, 0.492, 0.348) | `research/recovery.md`, "A penalised fit" (the penalty, the three scales fixed before any result); #18's archive README, "Measurement", has the probe |
| "The starting list", whole | `planning/archive/2026-11-issue-18-bayesian-alignment/starting-list.md`, moved there as it stood |
| "What this means for each model", whole | the bodies of #11, #12, #13 and #14, each under a sentence naming the section |
| "Limits": the prose's line citations held by nothing | replaced: the prose cites no line |
| the header's "its rows outside the two books go to #8", and "(#8)" twice more | superseded, not kept: "Limits" sends those topics to `research/references.md` (#60), which holds them since move 2 |
| "the gate's decision on covariates says nothing of pooling" | `no_pooling`, written in at round 1 |
| "on the six standard designs" | `interval_wald_logit`, written in at round 1 |
| the bootstrap's page "sets it aside" | not kept, and rightly: `gof_refit` says "names the bootstrap only". Round 1's fix wrote the old prose's words into the row without opening the page; round 2 did, and BDA3 p. 96 names the bootstrap among methods that avoid a full probability model and says its purpose is not to dismiss them. The row is as Phase 1 left it |
| "in peek's own code the mixture is in the expected counts of the goodness-of-fit statistic" | `state_summed_out`, written in at round 1: its anchor is that line of the statistic, and without the clause read as the likelihood |

One sentence was changed because it was no longer true, not because a row restates it: "What a
weak penalty does to the hard designs is a measurement nobody has made" (under "Can an
estimate sit at 0 or 1?"). #23 made it, and the file's own "What to measure" said so further
down. And `## What to measure` is now `## What was measured`.

Row text that changed for rule 4, with no fact moved: "Changed by #22." (twice) and "Changed
by #20." became "(#22)" and "(#20)", and "Since #21 the check is not run where" became "The
check is not run where ... (#21)".

**The two quotes that left** (27 to 25) were both in "What this means for each model", in the
paragraph for activity overlap: BDA3 p. 96 ("we find it more satisfactory to construct a joint
probability distribution ...") and BDA3 p. 90 ("the normal distribution will not necessarily
be appropriate, even in the limit"). Both are in #13's body, and are #56's to quote in
overlap's own file.

**The five page citations that left** (124 to 119), counted apart from the check by a script
of its own, which also read 124 before: those two quotes' citations; "BDA3 ch. 4, p. 96"
under goodness of fit (`gof_refit` cites it); and "Rethinking ch. 3, p. 61" and "BDA3 ch. 10,
p. 270" under the headline estimate (`estimand_parameter` cites both). Every page is still
cited somewhere, so the two lists under "The pages read" did not change.

**The check after the edit**, run with `MD=` set so it wrote no log, on a tree not yet
committed: PASS, 25 quotes, 119 citations, 53 rows, 24 settings, 30 numbers to three decimals
(34 before: 0.999, 0.492 and 0.348 left with the probe, and 0.2835 with the starting list), in
8 seconds by `date -u`.

**The table's words**, which `research_check.sh` does not count: 3,398 before and 3,465 after
Phase 1, and 3,508 after the review's round 1, which found four more facts that had left with
no row holding them. Eight rows carry a fact a deleted sentence held: `estimate_at_mean`,
`no_site_state`, `closure_case`, `heterogeneity_case` and `falling_p_case` ("brings every
quantity inside the bar", written in when the plan review found it, and left out of this list
until round 1 counted) from Phase 1, and `state_summed_out`, `interval_wald_logit` and
`no_pooling` from round 1. The table's lead-in gained a sentence too, and is no row. (Round 1's
fix said ten rows and named nine and the lead-in; round 2 counted. And `gof_refit`, one of
the nine, was put back as it was: next line but one.) So the 2,367 prose words that left are not words moved out
of the count's sight.

**The planted defects**, numbers stated before the run: 103 cases (104 less the starting
list's), 58 failures the check can report (59 less that guard), 56 seen red, 2 excused. The
run from the committed tree gave those, in 2 minutes 45 seconds by `date -u`.

## Phase 2: the check as two files (2026-11-25)

**The shape.** `data-raw/bayesian_alignment_check.R` keeps the settings and gains the loop:
each model's settings are one entry of `reviews`, between two marker lines, written as the
plain assignments they were (`n_quotes <- 25L`, `choices <- list(...)`), so the text of a
setting did not change beyond two spaces of indent. The check of one model's file moved, as
text, to `data-raw/bayesian_alignment_check-model.R`, which the first sources once a model.
Four edits to the moved text: the two tests of the file's name on the pinned counts went; the
numbers pool takes the model's rows and the pattern's; and the file is read at the top of the
body. A function wrapped round the body was the other way: it re-indents about 480 lines and
puts the lines written to 118 columns past the linter's 120.

**First run after the split: every guard red at once.** The line that reads the file fell in
the gap between two cuts, and the entry's `md` (a path) took the name the body uses for the
file's lines: 87 failures, the first "0 quotes checked where 25 are expected". Fixed by
naming the entry's path `file` and reading the file at the top of the body. The check's own
count caught it; nothing else would have been needed.

**Occupancy's output is unchanged.** `MD=research/bayesian_alignment.md Rscript
data-raw/bayesian_alignment_check.R occupancy`, against Phase 1's log (`0cf3898`): equal line
for line from the first quote to PASS, by `diff`. The head differs as meant: "commit <sha>;
models occupancy", and a line "== occupancy: <file> md5 <md5>" in place of the file's md5 on
the commit line.

**The planted defects, numbers stated before the run:** 105 cases, 60 failures the check can
report (56 `bad()` calls and the 4 reasons a quote fails), 58 seen red, 2 excused. From
Phase 1's 103 and 58: "a model named that the package does not list" is now "a model named
that has no entry", one message where it gave three, since a model with no entry is not run;
two cases are new ("a model whose file is not there"; "a model the package's list of sources
does not name", planted in the package's code, which keeps the message the first case no
longer gives); and two `bad()` calls are new, one for each of the first two. Every other
case is expected to give the FAIL lines it gave in Phase 1's log.

**The runner's first run on the split check: 0 of 105 as expected, the clean fixture among
them.** Each case gave the FAIL lines it should; what failed was the runner's reading of the
verdict. It takes the last line printed as PASS or FAILED, and the split check printed "no log
written: MD= is set" after it, a line the check did not print before. The check is silent
again with `MD=` set, and says "no log written" only for a run of fewer models. A run in which
every case fails the same way is the runner's own guard working: it trusts no exit code alone.

**The run gave the numbers stated:** 105 of 105, 60 failures, 58 seen red, 2 excused, in 2
minutes 45 seconds, from a tree as committed. Against Phase 1's planted-defects log
(`ffc6a03`), by `/usr/bin/diff` on everything under each log's head, 14 lines differ and each
is one of the differences stated before the run: the case that became "a model named that has
no entry" (3 lines out, 2 in), the two new cases (5 lines in, a case's line and the first two
of its FAIL lines), and the two closing counts. Every other case has the same line and the
same first two FAIL lines; a log prints two a case, and the count of each case's FAIL lines is
on its line.

**The two refusals that end a run before it starts, shown red by hand** (they are `stop()`s,
which the runner's count of failures leaves out and says so): `MD=<file>` with no model named,
and with two arguments, each exit 1 with "MD= stands in for one model's file, so name that one
model"; an argument that is no model, exit 1 with "`nomodel` is not a model in `models`". The
plan asked for planted cases of the first two; a planted case needs a FAIL line and a verdict,
which a run that never starts does not print.

**What Phase 2 left for Phase 3:** a setting owned by a pattern row, and the ids a model's
file reuses from the pattern, are guards only a second model can reach. The runner fails on a
`bad()` call no case shows red, so each is written with its case, when multi-scale's entry
exists. And "a run of fewer models than `models` holds writes no log" cannot be shown while
`models` holds one.

## Phase 3: multi-scale's starting list (2026-11-25)

Written from the code and `research/recovery.md`, "Multi-scale occupancy", read line by line
(`R/pk_fit_multiscale.R` whole, `R/pk_sim_multiscale.R`, `R/recovery-multiscale.R`, the
assertions of `tests/testthat/test-recovery-multiscale.R`, the head of
`data-raw/multiscale_samples.R`). **Not before a book was opened, as the plan asked:** the
books were searched first, on six topics (a statistic the model fits exactly; computing on the
log scale; derivatives; a model that is not identified; marginalising a discrete state; a
stopping rule), to see that the search answers: the store once, for the first topic, and then
the two PDFs' own text by page. The PDFs' text gave pages (BDA3 pp. 146, 261, 312, 313 and 89;
Rethinking pp. 169, 211 and 518) and no row below was added or dropped for them: each is a
choice the code makes, found in the code. (This paragraph first said the store gave those
pages; it gives none, as the next paragraph says. Round 1 of the review found the two accounts
side by side.)

**How a passage was found, which is not all as the plan asked.** The plan said each passage
is found in the store and then read on its page. The store was searched once (a statistic the
model fits exactly) and returned BDA3's chapter 6 with no page. From there each passage was
located by searching the two PDFs' own text by page, which gives the printed page at once, and
then read on that page. The store's part in this read is that one search, and the new file's
header says so (it first said the store was searched for each passage; corrected before the
branch review).

**The store.** knowledge's `statistics.duckdb` in that repo's main checkout, md5
`a607e293b0457eb04cbb274c92a50caa` (not the `75f15d9a…` of 2026-11-16), opened read-only with
verification off, cred 0.8.0, every row `hybrid`. Its rows carry no page, so it locates a
passage and the page is found and read in the PDF's text (`pdftotext -layout`, the printed
page being the PDF's less 16 for Rethinking and 10 for BDA3, the check's offsets).

**The 29 settings and who owns each.** Made in the model's own files, so a row of its own
file: the three formulas' `~1` (`covariate_place`), `level` 0.95 (`interval_level`), `nsim`
199 (`gof_simulate_plugin`), `pk_sim_multiscale(missing)` 0 (`sim_truth`), the rule's eight
elements (`standard_rule`), and the four checks of its sample check (`sample_checks`). Made in
a file every model shares, so the pattern's row: `pk_diag_gof(nsim)` and `(alpha)`,
`pk_diag_boundary(distance)`, the two elements of `recovery_bar`, and the checks `optimiser`,
`hessian`, `standard_errors`, `boundary`, `boundary_fitted` and `gof`. That is 18 and 11.

**The choices: 37, of which 26 are a pattern choice made again in this model's code**
and carry the pattern's id, and 11 are its own. Each anchor is one whole line of its file, there once
(held by a script before the file was written, as the check holds it after).

| choice | whose | where |
|---|---|---|
| `interval_level` | pattern | `R/pk_fit_multiscale.R:157` |
| `estimate_at_mean` | pattern | `R/pk_fit_multiscale.R:513` |
| `likelihood_no_prior` | pattern | `R/pk_fit_multiscale.R:474` |
| `likelihood_product` | its own | `R/pk_fit_multiscale.R:407` |
| `log_scale` | its own | `R/pk_fit_multiscale.R:381` |
| `gradient_analytic` | its own | `R/pk_fit_multiscale.R:435` |
| `optimiser_limits` | its own | `R/pk_fit_multiscale.R:475` |
| `two_starts` | pattern | `R/pk_fit_multiscale.R:496` |
| `start_from_data` | pattern | `R/pk_fit_multiscale.R:456` |
| `covariance_from_hessian` | its own | `R/pk_fit_multiscale.R:500` |
| `sample_checks` | pattern | `R/pk_fit_multiscale.R:657` |
| `state_summed_out` | pattern | `R/pk_fit_multiscale.R:409` |
| `no_site_state` | pattern | `R/pk_fit_multiscale.R:586` |
| `sample_state` | its own | `R/pk_fit_multiscale.R:605` |
| `state_reads_by_row` | its own | `R/pk_fit_multiscale.R:639` |
| `gof_statistic` | pattern | `R/pk_fit_multiscale.R:695` |
| `gof_simulate_plugin` | pattern | `R/pk_fit_multiscale.R:744` |
| `gof_keeps_missing` | pattern | `R/pk_fit_multiscale.R:746` |
| `aic` | pattern | `R/pk_fit_multiscale.R:526` |
| `covariate_place` | pattern | `R/pk_fit_multiscale.R:274` |
| `design_from_kept_data` | pattern | `R/pk_fit_multiscale.R:203` |
| `offset_refused` | pattern | `R/pk_fit_multiscale.R:183` |
| `no_pooling` | pattern | `R/pk_fit_multiscale.R:186` |
| `missing_visit` | pattern | `R/pk_fit_multiscale.R:401` |
| `missing_covariate` | pattern | `R/pk_fit_multiscale.R:296` |
| `visits_independent` | pattern | `R/pk_fit_multiscale.R:11` |
| `no_false_positive` | pattern | `R/pk_sim_multiscale.R:125` |
| `sim_truth` | pattern | `R/pk_sim_multiscale.R:134` |
| `standard_rule` | pattern | `R/recovery-multiscale.R:18` |
| `recovery_gof_off` | pattern | `R/recovery-multiscale.R:40` |
| `recovery_live` | pattern | `tests/testthat/test-recovery-multiscale.R:11` |
| `estimand_parameter` | pattern | `R/recovery-multiscale.R:42` |
| `heterogeneity_case` | pattern | `R/recovery-multiscale.R:185` |
| `stop_case` | its own | `R/recovery-multiscale.R:49` |
| `one_sample_case` | its own | `R/recovery-multiscale.R:107` |
| `theta_high_case` | its own | `R/recovery-multiscale.R:108` |
| `low_p_case` | its own | `R/recovery-multiscale.R:109` |

Pattern choices with no row here, because the code that makes them is in a file every model
shares and this model changes nothing in it: the interval's arithmetic (`R/utils.R`), the
boundary check, the convergence checks, the goodness-of-fit bootstrap's refit, p-value, cut and
c-hat (`R/pk_diag_gof.R`), the checks as rows of a fit (`R/fit-object.R`), and the bar
(`R/recovery.R`, `data-raw/recovery_run.R`). The pattern file's rows hold those.

**What #39 names, and the row each lands in:** a statistic blind to theta that differs among
sites, `gof_statistic`; a second start that almost never ends elsewhere, `two_starts`; a state
table that names its parameters row by row, `state_reads_by_row`.

**Predictions, before the pages are read for the rows:** `standard_rule` should change, and
its issue exists (#49: four measured surveys at the rule's floor miss the bar). `gof_statistic`
differs, as occupancy's does, and more sharply. The rest follow the pattern's verdicts, and
the model's own optimiser rows are aligned.

## Phase 3: the file, its entry, and the second model's planted cases (2026-11-25)

**The file.** `research/bayesian_alignment_multiscale.md`: 37 rows (aligned 22, differs 7,
differs by design 3, no bearing 2, outside the books 2, should change 1), four quotes (BDA3
pp. 146, 261 and 312; Rethinking p. 169), 57 page citations over 13 pages of Rethinking and 15
of BDA3, 1,999 prose words by `research_check.sh`, which does not flag it (the gate's estimate
was 1,000 to 1,500). The file is written by a script from one table of rows, so a row's line
is read from the code and not typed.

**The check's first run on both models: PASS**, with the counts a script of its own had made
of the new file before the run (57 citations, 4 quotes, 13 and 15 pages), 29 settings asked of
the package for multi-scale (the plan review's count, made from the check's code and not a
run), and 18 numbers to three decimals, each a cell of the recovery CSVs but +0.035, which is
`data-raw/multiscale_samples.R`'s and is in the entry's `numbers_other` with that said.

**Every page was read for its row.** The 28 pages were each opened in the PDF's text and the
passage found by its words before the rows were written (a table of page, words and hit, run
once: 30 lookups hit, and the 31st, Rethinking p. 185, was looked up by any word at all, so it
was read by eye: the page of the four patterns of confounding). 25 of the 28 are pages the
pattern file also cites, read again for this model's rows. The three new ones are BDA3 p. 261
and Rethinking pp. 169 and 211. On three of the shared pages a row rests on a sentence the
pattern does not use: BDA3 p. 146 (a sufficient statistic as a test statistic), p. 312 (how the
derivatives are had) and p. 313 (BFGS).

**Filed:** #81, the question the read raises (a second goodness-of-fit statistic that can see
theta differing among sites, or one statistic as now), attached to the detection track after
#80. `standard_rule`'s issue, #49, was open before the read.

**The planted defects, numbers stated before the run:** 113 cases, 65 failures the check can
report (61 `bad()` calls and the 4 reasons a quote fails), 63 seen red, 2 excused. From Phase
2's 105 and 60: five `bad()` calls are new (a name `pattern` lists that the pattern lacks; one
it lists that this model does not make; a row with a pattern's name the list leaves out; a
setting owned by a pattern row the pattern's file lacks; one whose pattern row holds another
value), and eight cases are new, those five (the first of them showing two failures) and
three that reach guards Phase 2 could not show on a second file: a wrong pin of each count,
and a setting of the second model no row owns. The second model's own file is also run clean.
Every case of Phase 2's log is expected to give the lines it gave there.

**The run gave the numbers stated:** 113 of 113, 65 failures, 63 seen red, 2 excused, 3
minutes 14 seconds. One wrong turn first: the runner stopped on its own assert, because its
case of a model with no entry still edited `models <- "occupancy"`, a line that now names two
models.

**A run of one model writes no log,** by hand: `Rscript data-raw/bayesian_alignment_check.R
multiscale` printed PASS and "no log written: not every model in `models` was run", and left
`data-raw/logs/` as committed.

**Against Phase 2's planted-defects log,** by `/usr/bin/diff` under each head: 2 lines out,
the two closing counts, and 20 in, the nine new cases with the FAIL lines printed for them and
the two counts. Every case of Phase 2's log has its line and its FAIL lines unchanged. The
logs committed then were run after the three sentences below were tightened, each from a tree
as committed. They were not the last word: the commit after them (`499c2dc`) edited the new
file's header, so the check's log named a file one commit old, and this paragraph, which said
"the logs committed are of the final files", was untrue from that commit on. Both reviewers of
round 1 found it. The logs are written last, after the review's fixes, and a line of Phase 4
holds each file's md5 to the log's.

### Claim by evidence, for `research/bayesian_alignment_multiscale.md`

What the check cannot see is whether a sentence is true of its row, its page or its number.
Each sentence of "In brief", and each sentence elsewhere that counts or says every, only or
never, against what it rests on:

| sentence | rests on | holds |
|---|---|---|
| 37 choices, 26 the pattern's made again, 11 its own | the table's rows, and the entry's `pattern`, which the check holds both ways | yes: written by the script that writes the table |
| the likelihood and the optimiser are peek's own, where occupancy's are a wrapped package's | `likelihood_product`, `optimiser_limits`; the pattern's `likelihood_no_prior` is anchored on `unmarked::occu(` | yes |
| log scale, gradient written out, a method the book names, two starts | `log_scale` (BDA3 p. 261), `gradient_analytic` (p. 312), `optimiser_limits` (p. 313), `two_starts` (p. 311) | yes |
| where one parameter is stuck at a boundary only the states computed from it lose their interval | `state_reads_by_row`; `?pk_fit_multiscale`, "Was it here?"; `research/recovery.md`: 99 empty samples beside a positive kept theirs and 236 at sites with none lost it | yes. As first written it said an interval is blanked only where a parameter is stuck, which is untrue: a state also has none where its own value is stuck or the fit has no covariance. Reworded |
| the three hard designs each say what the estimate means | `one_sample_case`, `theta_high_case`, `low_p_case` | yes |
| the fit under a stopping rule is held to the bar, where occupancy's was shown by a probe | `stop_case`, a standard design of the logged run; the pattern file's 200 surveys "measured for this review" | yes |
| it differs as the pattern does, in the same rows | a script over both tables: every row here that differs or differs by design has a pattern's name, and 25 of the 26 shared names have the pattern's verdict | yes; the 26th is `standard_rule` |
| the statistic cannot see theta that differs among sites: algebra, not power | `research/recovery.md`, "Goodness of fit"; 0.020 rejected against 0.045 where the model holds | yes |
| in the one such scenario measured it rejected each of 200 surveys where detection differs among samples | 1.000 of 200 in `research/recovery_gof.csv`: detection of 0.9 and 0.2 by sample, 40 sites, 5 samples, 6 replicates | yes. As first written it was "rejects every such survey", the same overreach as "on every such fit", which round 1 cut back while this row said yes. Cut back at round 2 |
| what is new follows the books where they speak to a fit made by hand: the log scale as both compute, a gradient where BDA3 takes either kind, a method BDA3 names, two starts which BDA3 asks for sometimes | Rethinking p. 211 and BDA3 p. 261; BDA3 pp. 312, 313 and 311 | yes. As first written it was "what both books ask of a fit made by hand": one of the four is cited to both books, and BDA3 does not ask for a written gradient. Reworded at round 2; this table had no row for the sentence |
| a number is the logged run's unless its sentence says where else it is from | every number of the file listed with its source, in `review-enumeration.md` | see there. As round 1 left it, it named two sources where the fix beside it had brought in a third (120 fits and a covariate around 30, by hand) |
| the second start almost never ends elsewhere, on any standard design | 0.000 on each of the five in `research/recovery_starts.csv`; `research/recovery.md` has the one of 150 by hand | yes |
| occupancy's default start stops at a worse answer on about one survey in twenty of one design | 0.049 in occupancy's rows of `research/recovery_starts.csv` | yes |
| with an uncentred quadratic of a covariate around 30 both starts stopped short, and the Hessian check failed in each of the 120 fits measured | `research/recovery.md`, "The two starts" | yes. As first written it was "on every such fit", which reads as every fit of the kind; one construction was measured. Cut back at round 1 |
| one sample a site: the sample check fails on every such fit | `sites_resampled` 1.000 in `research/recovery_flags.csv` | yes |
| sites with one sample beside sites with three: missed at 40 sites and met at 100 with DNA in most samples, missed at both with DNA in few | `research/recovery.md`: +0.028 and +0.008 with theta 0.6, +0.118 and +0.070 with theta 0.3 | yes. As first written it said occupancy ran high, then that it missed at 40 and met at 100, which is theta 0.6 only. Reworded twice |
| every standard design meets the bar: largest bias +0.008, lowest coverage 0.943 | `research/recovery.csv`, multi-scale's standard rows | yes |
| at the rule's floor on site detection (0.808 against 0.8) occupancy ran high at 35, 40 and 60 sites with two samples a site | `research/recovery.md`: +0.0354, +0.0318, +0.0203, each outside 0.02, from `data-raw/multiscale_samples.R`, which the sentence now names | yes. As first written it was "at the least site detection the rule allows", exact where its source is not. Reworded at round 1 |
| four surveys at the floor are outside what a standard design is held to, with psi up to +0.035 high | the same paragraph: none meets it (the fourth, +0.0199, misses on the site state) | yes |
| theta that differs among sites is a misfit only a model with a second level can have, and the one measured that the check does not see | theta is the second level's parameter; of the four scenarios of `recovery_gof_multiscale()` one holds, one is seen (1.000), one is not run, and this one is rejected at 0.020 | yes. As first written it was "the one kind of misfit this model's second level adds", which nothing measures and the file's own first question contradicts (detection that differs among samples is another). Reworded at round 1 |
| the article says the statistic cannot see it; the help pages do not | `vignettes/multiscale.Rmd` ("It does not see DNA that is commoner at some sites than others"); `?pk_diag_gof` names only a state that changes between visits, and `?pk_fit_multiscale` nothing | yes. As first written it was "The documentation says so", untrue of the help pages. Reworded at round 1, and #81 with it |
| neither book teaches occupancy at two scales | both books' text searched for multi-scale, eDNA and occupancy model: Rethinking names occupancy models on p. 499 and in its index; BDA3's one "multiscale" is of Gaussian processes (p. 502) | yes |
| the article claims the kinds of survey tested and not the range | `research/recovery.md`, "What this does not show for multi-scale occupancy" | as that file says; the article was not opened for this |

## Phase 4: the branch review, round 1 (2026-11-25)

Two reviewers, each in a clone, spawned 16:17 UTC and back by 16:35: one on the scripts
(`review-round1.md`, 5 findings, all fragile) and one on the two research files' meaning
(`review-round1b.md`, 12 findings, one a bug). Each claim was read against the file it names
before it was fixed; all 17 stood.

- **The scripts.** A tripwire of the pattern's reached only the pattern's files, so a use of
  c-hat in multi-scale's own fit passed (the reviewer planted it): the pattern's tripwires a
  model does not carry are now counted over that model's own files, where there must be none.
  An entry of `reviews` that `models` does not name was read by no run and passed: it fails
  now. Three comments said what the code no longer does, and the logs' README counted the
  check's log as written three times where `git log` has four: the comments say what is so,
  and the README no longer counts.
- **The log named a file one commit old** (both reviewers): `499c2dc` edited the new file's
  header after the logs were committed. The logs are written last.
- **Seven sentences of the new file, its index row and #81 said more than was run or read:**
  "the documentation says so" (the article does, the help pages do not); "every ... number held
  by" the check (three decimals and more, against a pool); "the one kind of misfit" (a
  misfit, and the one measured that the check does not see); "on every such fit" (120 fits of
  one construction); "at the least site detection the rule allows" (0.808 against 0.8); "each
  with ... a page" (four rows cite none); and a limit that said a sentence names the script
  where two did not. Each is cut back to what was read, and the claim-by-evidence table has
  the three it lacked.
- **Five facts had left the pattern file with no row holding them**, against rule 3: where
  the mixture is in peek's own code (`state_summed_out`, whose anchor otherwise reads as the
  likelihood), "six" standard designs, the bootstrap "set aside", the gate's decision saying
  nothing of pooling, and the #8 pointer, which is superseded. Four are written into their
  rows and the table of what left has all five.
- **The accounts of how passages were found disagreed** in four places; they now say one
  thing, which is what happened.
- Two lints against `origin/main`, found by a per-line comparison before the round returned
  (a comment over 120 columns, and `bad()` seen as undefined in the body): both gone.

The mechanism, as far as round 1 shows it: a sentence written from memory of a neighbouring
sentence (the plan's box, an earlier findings paragraph, the pattern file's header) and not
run over what it names. Round 2 is asked for defects inside these fixes.

**The planted defects, numbers stated before the run:** 115 cases, 67 failures the check can
report (63 `bad()` calls and the 4 reasons a quote fails), 65 seen red, 2 excused: two `bad()`
calls and two cases more than Phase 3's, one each for the entry `models` does not name and
for the pattern's tripwire over a model's own files.

## Phase 4: round 2, and the enumeration (2026-11-25)

Two fresh reviewers at `b2e83dc`, spawned 16:41 UTC and back by 17:00: the scripts
(`review-round2.md`, 5 findings, all fragile, 4 inside round 1's fixes or left over from one)
and the meaning (`review-round2b.md`, 8 findings, all fragile, 4 inside round 1's fixes). Both
of round 1's code fixes held under planting and under deletion of the guard. All 13 stood when
read against what they name, and are fixed:

- **Inside round 1's fixes, the scripts:** the new count of the pattern's tripwires left out
  any name a model carries itself, whatever words its own copy holds (a word added to the
  pattern's copy alone passed): two entries that share a tripwire's name must now hold the same
  words, with a planted case. The failure's words still said "the models' code". The body's
  rewritten header list was four names short, so it lists none. Two sentences of the runner
  about the second model's runs said what the fixture and the pin do not do there.
- **Inside round 1's fixes, the files:** "the one exception its entry names", where the same
  commit made two; a limit naming two sources of numbers where the fix beside it brought a
  third; "sets it aside", put into a row from deleted prose without opening the page, which
  does not set the bootstrap aside (the row is as Phase 1 left it); and a count of rows in
  these notes that named nine and said ten.
- **Outside them:** "what both books ask of a fit made by hand" (one of four is both books');
  "rejects every such survey" (one scenario of 200 surveys), the sibling of a sentence round 1
  cut back while the claim table marked this one yes; a sentence carried from `main` that left
  out an exception its source gives (the boundary check under a penalty: at most 0.002, apart
  from one design at 0.027); and which word a quoted clause opens with.

**Since defects were found inside fixes, a quiet round cannot end the loop.**
`review-enumeration.md` is the enumeration: the mechanism, the 159 sentences that count or
quantify in what the branch wrote or changed, each with what it rests on, every measured number
of the new file with its source, and for the scripts every fact written in two places with
what holds the copies equal. Making it changed three more sentences, named there. Round 3 is
asked to break it: a sentence of the kind that the set lacks, or a row whose evidence does not
hold.

**The planted defects, numbers stated before the run:** 116 cases, 68 failures the check can
report (64 `bad()` calls and the 4 reasons a quote fails), 66 seen red, 2 excused: one `bad()`
call and one case more than round 1's, for a tripwire whose words differ between two entries.
Five cases' expected words change with the failure they expect ("this model's code").

## Phase 4: round 3, and the enumeration's second form (2026-11-25)

One fresh reviewer at `86d6525`, spawned 17:07 UTC and back at 17:30, asked to name the
mechanism and to break the enumeration (`review-round3.md`): no bug, six fragile findings, one
inside a round-2 fix, three inside the enumeration. It ran 78 of the 159 rows over what each
names, and three did not hold. All six stood and are fixed:

- **"numbers neither book sets"**, of the search's limits, and the enumeration's own claim that
  no page of either book names a tolerance: BDA3 p. 465 sets one, for an EM example. The search
  made for the enumeration looked for three phrases; the word alone finds the page. The two
  sentences now say the limits are the fit's own.
- **"the check fails its sound surveys"**, of a rule that stops after a batch: one
  construction, 20 of 20. Cut back. The set lacked it, having no word of the list.
- **The header's "each number written to three or more decimals"**, inside round 2's fix: a
  number in a code span is read by nothing (planted, and it passed). It says "outside a code
  span".
- **The set read no row of `research/README.md`**, which its own paragraph said it covered.
- **One limit written twice and fixed once** ("the numbers are ..."): said once now.
- **#81's body** still had "every such survey rejected".

**The enumeration was rebuilt with no filter:** every sentence of the new file and every
changed sentence of the others, 241 entries, each with what it rests on. Then every universal
negative about the books was run over the whole text of both. That found one more, which no
reviewer had: "outside both books", of a false positive, in the new file's row and in the
pattern file's since #18, where Rethinking p. 49 has a diagnostic test's false positives. Both
rows are narrowed to a model of this kind and cite the page, so the pattern file has 120 page
citations and 16 pages of Rethinking, and the new one 58 and 14.

No script changed in this round but the two pins, so the planted defects are expected as
round 2 left them: 116 cases, 68 failures, 66 seen red, 2 excused.

## Phase 4: round 4 (2026-11-25)

One fresh reviewer at `d302151`, spawned 17:38 UTC and back at 17:58, asked to run the
enumeration's entries (`review-round4.md`). It ran all 241 against what each names: 234 held.
It regenerated the set and found it complete as the lister defines it, and searched both books
whole for every negative. Six findings, one a bug, two made by round 3's own commit. All stood
and are fixed:

- **A number with no source** (the bug): "rejected each of 20 sound surveys", in a row, where
  the file's opening says a measured number is the logged run's unless its sentence says where
  else it is from. Round 3's commit wrote both. The row names the test file now.
- **The false positive, again:** "neither book treats one in a model of this kind", naming
  Rethinking's alone, missed BDA3's two (a test in a decision analysis, p. 245; a false-match
  rate in record linkage, pp. 16 to 19). Both rows were made to say what the books have, with
  the three pages; the two limits beside them still said "only", which round 5 found untrue.
- **A sentence from `main`:** `bar_refuses` said neither book sets such a rule and cited BDA3
  p. 150; Rethinking p. 555 is nearer (an analysis not designed before the data are seen). The
  row has both pages and says "for a simulation". Its verdict is unchanged.
- **A list that was not the whole:** "Where it differs" names six of ten rows, and the index
  ten of eleven; each says "among them".
- **In the enumeration:** two cells of evidence that stated counts round 3's fix had moved
  (now read from the files), and list items glued to the sentence before them (now entries of
  their own: 251).

The pattern file now makes 123 page citations over 17 pages of Rethinking and 26 of BDA3, and
the new file 60 over 14 and 17. Two verdicts are put to the owner in the pull request, since
each is a reading with a page newly open and neither is this branch's to change: whether a
false detection is still `outside the books`, and whether `bar_refuses` is.

## Phase 4: round 5, and how the loop ended (2026-11-25)

One fresh reviewer at `776cf30`, spawned 18:01 UTC and back at 18:13, held to what round 4's
fixes changed (`review-round5.md`). The check passed in its clone, the set regenerated to 251
with no mismatch, and of 23 changed entries 19 held. Three findings, all inside round 4's
fixes:

- **"only as a test's or a record match's"** (a false positive, in both files' limits) is
  untrue of Rethinking, which has an observer's false detection of a species (ch. 1, pp. 8 to
  9), "most findings will be false positives" (p. 554), and a discrete error in a recorded
  presence (p. 521).
- **"The nearest are a worry and a warning"** (`bar_refuses`): Rethinking p. 555 itself goes on
  to set the rule for a study (plan, register, analyse as planned, document a change), and p.
  97 is on p-hacking.
- A line of the enumeration said a list is one entry, after round 4's fix.

**Each row's sentence was reworded and then found short of a page again** (`no_false_positive`
twice, `bar_refuses` once; `review-enumeration.md` has each step from `git log`; this line
first said rounds 3, 4 and 5 for both, which round 6 read against the commits). `planning.md` and this repo's notes from #67 both say what that calls for: cut the
claim back to what was run, and point at the one place that holds the list. Both rows now say
what the code does and that their verdict is #18's; the limits say nothing of a false
detection; and #83 lists the passages found, each quotation found on its page by a script before
filing (17 of 17 phrases; BDA3 p. 150's sentence read by eye), and asks the owner whether
either verdict changes. The pattern file is back to 118 page citations over 15 and 24 pages,
and the new file to 57 over 13 and 15.

**The loop ends on the enumeration** (`review-enumeration.md`, "How the loop ended"): every
sentence the branch wrote or changed, 250 entries, all 241 of its second form run by round 4
and the 23 that changed after it by round 5. What round 5's fixes changed has had no fresh
reader, and is deletions, two sentences that point at #83, and the enumeration's own text.
Eight agents to that point: the plan review, two reviewers in each of rounds 1 and 2, one in
each of rounds 3, 4 and 5, which is past the working bound of about five a task. Round 6 read
this last fix, since the rule is to go on while a round finds a defect inside the fix before
it, and round 5 did.

## Phase 4: round 6, and the stop (2026-11-25)

One fresh reviewer at `6f04e8b`, spawned 18:17 UTC and back at 18:29, held to what round 5's
fixes changed and to #83's body (`review-round6.md`). The check passed in its clone; #83's
eleven quotations are on their pages word for word; the set regenerates byte for byte; and
"carry that verdict from #18" is true at #18's own commits. Six findings, all fragile, all
inside round 5's fix, and **none in a sentence that says what a book has or lacks, or what the
code or a measurement does**:

- four statements about the review itself, written from the round before's report and not
  from `git`: how often each row's sentence was reworded (said as three rounds for both; it
  was twice for one and once for the other), that the findings fell in number (they did not:
  17, 13, 6, 6, 3, 6), that #83 lists every passage (it lacked Rethinking p. 319, which round
  5's own file names), and that BDA3 p. 150 "is the row's page since #18" (the row cites no
  page now);
- one sentence of the pattern file's prose that gave `no_false_positive`'s verdict flat, where
  the row beside it says #83 asks it again;
- the pattern file's header, which did not name #83.

All six are fixed, the narration by taking it from `git log` and from each round's file, and
by cutting the trend. The commit message of `6f04e8b` carries the first of them and cannot be
changed: it says three readers in a row found a page against "a sentence", which is true of
one row's and not of the other's.

**The loop is stopped here by decision, with no clean round**, and
`review-enumeration.md`, "How the loop ended", says what that rests on and what has had no
fresh reader. Nine agents: the plan review, two reviewers in each of rounds 1 and 2, and one
in each of rounds 3 to 6. Whether a seventh round is wanted is put to the owner in the pull
request, with #83's two verdicts.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| GitHub answered HTTP 503 twice for #64's comments while the plan was being read | Read again a few minutes later: no comments |
| `diff` is a shell function in this session (it prints a coloured `git diff`), so `diff a b | grep '^[<>]'` counted 0 lines on two files that differ | `/usr/bin/diff`; the two comparisons made before it was noticed were made again |
| The planted-defects runner failed all 105 cases after the split: the check printed a line after its verdict | The check is silent after PASS or FAILED with `MD=` set |
| GitHub answered `gh issue create` with a GraphQL error when #81 was filed | Listed the newest issues to see it had not landed, then filed through the REST API |
| The runner stopped on an assert after `models` gained a second model: one case edited the one-model line | The case edits the two-model line |
| A script named `enum.py` in the scratch folder would not start: Python's `re` imports the standard library's `enum`, and found the script | Renamed; `code-check-python.md` has the rule |
