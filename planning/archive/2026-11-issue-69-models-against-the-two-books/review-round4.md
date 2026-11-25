# Review round 4: the enumeration run, the set regenerated, the negatives searched (#69)

Reviewed at `d302151`, 2026-11-25, 17:38 to 17:58 UTC by `date -u`, in a clone of the branch
(`scratchpad/r4/peek`). Rounds 1 to 3 were not seen before the brief. This round covers the
two research files and `planning/active/review-enumeration.md`; the scripts were read only for
what a sentence says of them.

## Checklist read

- The index: read in full (all 1,092 lines).
- `code-check-python.md`: in full (9 headings).
- `code-check.md`: the prose of all 14 H3s under "Mechanisms" (table rows skipped), and in
  full "Documentation Staleness", "An assertion that matches an interpolated value cannot see
  the claim around it" and "Extracted PDF text carries corrupted glyphs, and a tolerant parser
  turns them into wrong numbers". 21 of 38 headings not read.
- `code-check-r.md`: 3 of 132: "Rscript reads a script as it runs, so never edit a script
  while a run of it is in flight" and "Moving prose into a code chunk hides it from tools that
  scan the document" in full, "A `data-raw/` script must load the source tree, not the
  installed package" its first 40 lines. 129 not read.
- `code-check-shell.md`: 1 of 75: "`git diff a..b` compares TIPS; a change on `a` shows up as
  the branch's". 74 not read.
- `code-check-spatial.md`: none of 98 (nothing spatial in the diff).

## What was run

- `Rscript data-raw/bayesian_alignment_check.R`: PASS at `d302151`, tree as committed. Pages:
  occupancy 16 and 24 cited and listed, 120 citations read; multi-scale **14** and 15 cited
  and listed, 58 citations read; 25 and 4 quotes; 53 and 37 rows. The two pins round 3 moved
  (120, 58) are the counts the run prints. The log the run wrote was restored with
  `git checkout`.
- `python3 planning/active/enumeration/quantified_list.py | wc -l`: 241. Each of the 241
  lines was matched to its row of the table by number and by the sentence's first 100
  characters: 0 mismatches. Counts by file as the table says: 152, 76, 4 (`CLAUDE.md`),
  4 + 5 (the two READMEs).
- Both PDFs through `pdftotext -layout`, whole, once (610 and 678 pages), split on the form
  feed; every search below is over every page, a line at a time and then over the page's text
  with line breaks folded.
- The planted-defects runner was not run (scripts are outside this round).
- Two rows tested by running the package from the clone (`pkgload::load_all()`):
  `gof_statistic`'s algebra (six surveys of the scenario where theta differs among sites:
  observed positive samples 33, 73, 42, 64, 66, 60 against fitted 33.0000, 73.0000, 42.0000,
  64.0000, 66.0000, 60.0001; on `goby_like`, where samples differ in number, 118 against
  137.6, so the condition "with equal samples and replicates" is needed and is stated), and
  `estimate_at_mean` (theta's `estimates` row 0.5911036 = `plogis()` of the mean fitted logit
  0.5911036, where the mean fitted value is 0.5829511).

**Part 1, the rows: all 241 entries were run.** Each sentence was read in its file and held
against what the last column names:

- 1 to 152 (multi-scale): the anchor line and its function for every row entry (all 37
  anchors read in `R/pk_fit_multiscale.R`, `R/pk_sim_multiscale.R`,
  `R/recovery-multiscale.R` and `tests/testthat/test-recovery-multiscale.R`, each of which was
  read whole or, for the test file, at the lines named); `research/recovery.md`'s section on
  the model, whole; `research/recovery_gof.csv`, `recovery_starts.csv` and multi-scale's rows
  of the logged run's tables; `?pk_fit_multiscale` (its roxygen, whole), `man/pk_diag_gof.Rd`,
  the article's lines on what the check does not see and on the kinds of survey, `NEWS.md` and
  `README.md` on the model; issues #11, #18, #38, #39, #40, #49, #68, #69, #81 (state, and the
  bodies of #49, #68, #69 and #81); the printed pages Rethinking 44, 49, 56, 169, 185, 211,
  219, 357, 499, 516 and BDA3 84, 89, 91, 146 (whole), 172, 270, 312, 313, 450, 520. For
  Rethinking 61, 161, 376, 408, 517 and BDA3 115, 202, 261, 311, 412 the sentence rests on a
  passage one of the two files quotes on that page, which the check found there in this
  round's run; those pages were not opened again.
- 153 to 228 (pattern): each sentence was paired by script with its two nearest sentences of
  the file at `d13a138` and read against them; every number against its CSV
  (`recovery.csv`, `recovery_designs.csv`, `recovery_gof.csv`, `recovery_starts.csv`,
  `recovery_penalised.csv`: six standard designs, coverage 0.942 to 0.966, the four rows of
  `falling_p_by_pass`, the closure row, 0.0015 and 0.027 at sd 10 and 0 at sd 2.5 and 1.5, no
  scale bringing a low-detection design inside the bar on both quantities); the table's
  `where` and verdict cells against the base (53 rows, same order, no cell of either kind
  changed, no sentence moved to another row); the bodies of #11 to #14.
- 229 to 241: `research/README.md`, `CLAUDE.md` and the logs' README against the two tables,
  the driver's loop and its log block, and `git log --follow` of the two logs.

Entries whose evidence could not be opened from this clone, and which were therefore held
only to the rest of what the sentence says: **1** (the md5 of knowledge's store), **40** (round
1's 300-survey measurement of the second start, not repeated), **150** (the count of
lookups made before the rows were written), **214** (#3's plan, decision 3). Nothing in them
was found untrue; they are listed because they were not run to their source.

## Findings

- **[bug]** research/bayesian_alignment_multiscale.md:184 (row `gof_keeps_missing`), against
  lines 18-20 — "in the one such construction measured the check rejected each of 20 sound
  surveys" names no source, and the file's opening says "A measured number is from
  multi-scale's rows of `research/recovery*.csv`, the logged run of `research/recovery.md`,
  unless its sentence says it is occupancy's or says where else it is from." The 20 of 20 is
  not the logged run's: it is `tests/testthat/test-recovery-multiscale.R`'s construction
  (`set.seed(61)`, `vapply(1:20, ...)`, `nsim = 39`, "measured: 20 of 20"), which
  `research/recovery.md`, "Goodness of fit", records; `research/recovery_gof.csv` has four
  multi-scale scenarios, 200 surveys each at 99 simulated surveys, and none stops after a
  batch. So the opening's rule is untrue of this sentence, and a reader who takes the rule at
  its word reads the 20 as the logged run's. Every other measured number of the file was run
  against the rule and holds it (200 and 99 are the logged run's; 0.049 and "about one survey
  in twenty" say occupancy; 0.808, +0.035, the four surveys, 35, 40 and 60 sites, 40 and 100
  sites and 3 replicates each name `data-raw/multiscale_samples.R`; the 120 fits name
  `research/recovery.md`, by hand). **Inside round 3's fixes, both halves**: round 3 made the
  opening the one statement of the limit, and the same commit wrote "20 sound surveys" into
  the row, where the sentence before it had no number. Round 3's reviewer ran the rule "over
  every sentence with a measured number, and it holds" (review-round3.md:201) before that
  number existed. **Inside the enumeration** too: entry 5 rests on "the table of numbers
  under this one", and that table's row for the 20 gives a source ("the tests, seed 61") that
  the sentence does not, with "read" as what holds it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** research/bayesian_alignment_multiscale.md:193 and :225-227,
  research/bayesian_alignment.md:401 and :453-454, planning/active/review-enumeration.md:177
  (entry 122) and :45-52 — the search behind "Neither book treats a false positive in a model
  of this kind: Rethinking's is a diagnostic test's" was again too narrow, and BDA3 has two
  passages it did not find. (a) **BDA3 ch. 9, p. 245** ("Multistage decision making: medical
  screening"): a test "estimated to have a 70% chance of detecting the lung cancer if the
  tumor is indeed malignant, and a 2% chance of falsely finding cancer if the tumor is
  actually benign", then "the probability of cancer given the test result T" by Bayes' rule:
  a diagnostic test's false positive, the same kind as Rethinking p. 49. (b) **BDA3 ch. 1,
  pp. 16-19** ("Example: calibration for record linkage"): a "false-match rate", estimated by
  "mixture modeling, a topic we discuss in detail in Chapter 22", the scores "a 'mixture' of a
  distribution of scores for true matches and a distribution for non-matches", giving "an
  estimate of the probability of a false match (a pair declared matched that is not a true
  match)". Found by searching both texts for `falsely`, `false[- ]match`, `diagnostic test`,
  `screening`, `misclassif`, `specificity`, `mistakenly`, `incorrectly`, `false alarm`, `false
  discover`, `type I error` beside the three phrases the enumeration lists; the enumeration's
  words (false positive, false detection, contaminat-) cannot see "falsely finding" or "false
  match". What this does and does not break: the negative as conditioned ("in a model of this
  kind", "as part of such a model", "in such a model") can still be held, since neither
  passage is an occupancy or detection model; but (1) both rows give Rethinking's diagnostic
  test as what the books have, and BDA3 has one too, uncited; (2) (b) is a false positive
  estimated from a two-part mixture with an unobserved indicator a unit, the structure both
  files cite BDA3 ch. 22, p. 520 for, so whether it is "a model of this kind" is a reading
  the owner or the next edit should make with the page open, not one the files' sentences
  record as made; (3) entry 122's evidence says of BDA3 only that its "contaminated is of a
  robust error model", which is untrue as an account of what BDA3 has. **Inside round 3's
  fix** (both rows and both limits were reworded there) **and inside the enumeration** (entries
  122 and 210, with 123, and the paragraph on the negatives).
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** research/bayesian_alignment.md:384 (row `bar_refuses`), and
  planning/active/review-enumeration.md:45-52 — "Neither book sets such a rule; BDA3 ch. 6,
  p. 150 raises the worry of a test chosen after seeing the data, and does not adjust for
  it", of a logged run that refuses to write and a limit never loosened to pass. **Rethinking
  ch. 17, p. 555** (indexed under "pre-registration") says: "If you are not designing your
  analysis before you see the data, then your analysis may overfit the data in ways that
  regularization cannot reliably address", and "Pre-plan your research together with the
  statistical analysis ... Register it publicly ... Then collect the data. Then analyze the
  data as planned. If you must change the plan, that's fine. But document the changes and
  justify them." That is the book's page for a rule written before its results, which the
  row gives BDA3 p. 150 as the nearest to, and it takes a position the row could be read
  against (a documented change is fine there; peek's limit is never loosened). It is also the
  page for "written before the results" in `standard_rule` of both files and "The rule was
  written before any result, which is the pattern's practice" (multi-scale, the fifth
  question), none of which cites it; p. 555 is in neither list of pages read. The sentence
  stood on `main`, so it is **outside round 3's fixes and outside the enumeration's 241**, but
  **inside the enumeration's claim** that "Every universal negative about the books was run
  over the whole text of both": the nine topics that paragraph lists do not include this
  negative, nor four others the two files state, which this round ran: the Hessian's limit
  "a number neither book sets" and "limits neither book sets" of the eigenvalue and the
  distance from 0 or 1 (`hessian_limit`, `diag_pass_fail`: no page of either book sets a
  number for either), independence of visits, samples and replicates
  "for this model" (no page), "is not on that page" of counting the data among the simulated
  surveys (`gof_p_value`: BDA3 p. 146 read whole, and it is not), and how a log records a
  check not run (no page). Those four hold. The nine listed were run again with wider words
  and hold, apart from the false positive above: occupancy at two scales, eDNA and PCR (no
  page; Rethinking names occupancy on pp. 249, 499, 569, 578 and in its index, BDA3's one
  "multiscale" is p. 502), closure and a species that arrives or leaves (no page; BDA3's
  capture-recapture exercise, p. 233, states no such condition), the parametric bootstrap (no
  page; BDA3 has the bootstrap on pp. 93, 96, 100, an exercise that uses it on p. 379 and the
  Bayesian bootstrap on p. 548), c-hat (no page; overdispersion is in both), a convergence
  code (no page; Rethinking p. 146 has `optim` giving up with an error, p. 44 the Hessian's),
  a tolerance or an iteration limit (BDA3 p. 465 only, as round 3 found).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A guard that fails toward pass"

- **[fragile]** research/bayesian_alignment_multiscale.md:41-43, and research/README.md:19 —
  "**Where it differs.** As the pattern does, in the same rows and for the same reasons: no
  prior, a goodness-of-fit check simulated from one set of fitted values with the data's
  missing replicates, one statistic, no pooling, an offset refused." The table has ten rows
  whose verdict is `differs` or `differs by design`; the list after the colon names six
  (`likelihood_no_prior`, `gof_simulate_plugin`, `gof_keeps_missing`, `gof_statistic`,
  `no_pooling`, `offset_refused`) and has no "among them". Not in it: `interval_level` (one
  interval at 0.95), `estimate_at_mean` (the headline estimate with covariates, a decision on
  the record), `covariate_place` and `missing_covariate`. The pattern file's own In brief
  gives the count and says "among them"; this one reads as the list. "In the same rows" does
  hold: a script over both tables shows each of the ten carries a pattern row's name and the
  pattern's verdict, which is what entry 13's evidence covers, and it covers that half of the
  sentence only. The README's row has the same shape one step smaller: "11 its own (peek's
  own likelihood on the log scale, its gradient and optimiser, the second unseen state, the
  three hard designs)" accounts for ten of the eleven at most and leaves out `stop_case`, the
  standard design held to the bar under a stopping protocol, which the file's In brief names
  as new. **Outside round 3's fixes; inside the enumeration** (entries 13 and 231).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** planning/active/review-enumeration.md:207 (entry 152) and :286 (entry 231),
  and planning/active/enumeration/enumeration_write.py:108 and :246 — two "rests on" cells
  were not derived again after round 3's own fix and no longer hold. Entry 152: "the check: 13
  and 15 cited, 13 and 15 listed"; the check at this commit prints "pages: Rethinking 14
  cited, 14 listed" (p. 49 was added at round 3; 13 is the committed log's count, one commit
  of the file behind by design). Entry 231: "four rows cite no page, which the sentence
  allows"; three do at this commit (`design_from_kept_data`, `visits_independent`,
  `recovery_gof_off`), since `no_false_positive` gained p. 49 at round 3. Both sentences
  themselves are true. **Inside the enumeration, made by round 3's fix**: evidence written
  from the earlier statement of the fact and not from the file as the fix left it, which is
  the mechanism the file opens with.
  - **Rule:** code-check.md "The probe is broken before the world is" ; code-check.md "Written data outlives the fix"

- **[fragile]** planning/active/review-enumeration.md:204-206 (entries 149 to 151), with
  planning/active/enumeration/quantified_list.py:24-26 — the lister joins a list into one
  string and splits only at `. ` before a capital, a backtick or an asterisk, so a list item
  that follows a full stop is glued to the sentence before it (`. - It fits ...`), and the
  "rests on" cell answers for one of the glued items. Entry 149 holds three claims ("A
  choice made in a file every model shares is read once ...", "It fits nothing new.", "A page
  cited without a quote is checked to exist, to be in the chapter named where the page's
  running head gives one, and to be listed below; its meaning rests on the read.") and its
  evidence is the first one's; entry 151 holds "Move 3 of the backlog (#68) edits what
  several rows are anchored to, and whichever of the two pull requests merges second runs the
  check and reads those rows again" and the limit on what is in neither book, and its
  evidence is the second one's; entries 150, 226 and 241 are glued the same way. The
  unanswered claims were run here and hold: no file under `R/` or `tests/` is in the diff;
  the check's header and its run state the three things a page is held to; #68's body (line
  24) and #69's (line 31) both carry the owed check. So no untrue sentence, but four
  sentences of the set have no evidence of their own. **Inside the enumeration.**
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

## The set (part 2)

- Regenerated: 241 lines, each in the table, none missing, none extra.
- Read beside the table, top to bottom, `research/bayesian_alignment_multiscale.md` has these
  kinds of text with no entry of their own. (1) **The verdict cell of each of the 37 rows.**
  The check counts them and holds a page or an issue to each kind, and 18 rows are named with
  a verdict in a "Where it stands" paragraph that has an entry; the other 19 verdicts
  (`interval_level`, `estimate_at_mean`, `likelihood_no_prior`, `likelihood_product`, `aic`,
  `covariate_place`, `design_from_kept_data`, `offset_refused`, `no_pooling`, `missing_visit`,
  `missing_covariate`, `visits_independent`, `no_false_positive`, `sim_truth`,
  `recovery_gof_off`, `recovery_live`, `estimand_parameter`, `heterogeneity_case`,
  `stop_case`) are stated nowhere an entry reads. All 37 were read here against their row's
  text and, for the 26 that carry a pattern row's name, the pattern's verdict: 25 match, and
  the one that does not is `standard_rule` (should change against aligned), which the file
  says. None found wrong. (2) **The `where` cells**, held by the check. (3) **The five
  headings' lists of chapters**: each was held to the pages its part cites, and each is the
  set of those pages' chapters. (4) The four quotations and the two lists of pages, held by
  the check. (5) The list items glued to a neighbour, above.
- The other four files, by `git diff d13a138...HEAD` against the table: every added or
  changed prose sentence and table row of `research/README.md`, `CLAUDE.md` above the
  conventions and the logs' README has an entry. In `research/bayesian_alignment.md` the
  lister leaves out a sentence that is anywhere in the base text as a substring; one sentence
  is left out that way without being a sentence of the base ("Nothing now.", under "What
  should change"), and it is true (the check: 0 rows, 0 named). In the logs' README one
  sentence is skipped the same way and stood at the base. The pattern table's verdict and
  `where` cells have no entry and none changed from the base.
- One kind the lister cannot see by construction: a sentence that stood at the base word for
  word and is about something this branch changed. Checked for the one such passage in the
  pattern file's limits (the check's "three sets of words" and what its header says of its
  tripwires): the occupancy entry still has three `mentions` and the header still names the
  tripwires, as at the base.

## Inside round 3's fixes (part 4)

- "The limits on the search are the fit's own" and "limits that are the fit's own": true of
  `R/pk_fit_multiscale.R:475` (`maxit = 1000, reltol = 1e-12`, set by the fit and not
  `optim()`'s defaults), and neither sentence claims anything of the books now. Nothing more
  is needed there. The pattern file's two sentences of the same shape (`hessian_limit`,
  `diag_pass_fail`) were not reworded and hold (above).
- `no_false_positive` in both files: p. 49 is in chapter 3 (its first page, headed "3
  Sampling the Imaginary"), the passage is a blood test "in the form of false positives" and
  "The correct approach is just to use Bayes' theorem"; "Nothing is detected where the species
  or its DNA is absent, at either scale" is true of `R/pk_sim_multiscale.R:124-125` (`* z`,
  `* rep(a, n_replicate)`), and "A positive from contamination is outside the model" of
  `R/pk_fit_multiscale.R:13`. What is short is the search, in the second finding.
- The two pins (120, 58): the run's counts.
- "20 sound surveys": matches `research/recovery.md` ("the check rejected 20 of 20") and the
  test (20 surveys, seed 61, 39 simulated surveys each, `expect_gte(..., 16)`, "measured: 20
  of 20"). `research/recovery.md` also records "round 9's reviewer had 40 of 40", the same
  construction, so "the one such construction measured" holds. Its missing source is the
  first finding.
- "outside a code span" in the opening: the check's header says the same of its numbers.
- The limit said once: it is now only in the opening (lines 18-20); the limits list no longer
  has it.
- Round 3's fixes made two findings above (the first and the fifth) and left the second
  standing.

## The count

Of 241 entries run, 234 hold as written with evidence that holds. Seven do not: entries 5 and
106 (a number with no source, under the rule that says each has one), entries 122 and 210 (a
search too narrow, two passages of BDA3 not found), entries 13 and 231 (a list short of its
rows; 231's evidence is also stale) and entry 152 (stale evidence, true sentence). Entries
149 and 151 hold, with evidence for one of the claims each carries. One sentence
outside the 241, standing since #18, has a page of Rethinking against its negative
(`bar_refuses`, p. 555). The set is complete as its lister defines it, and that definition
leaves 37 verdict cells and four glued list items without evidence of their own; none of
those was found untrue. The enumeration does not stand yet: the first and fifth findings were
made by the commit that built it, and the second and third are negatives about the books its
search did not reach.
