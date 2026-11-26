# Review round 2b: meaning, the two research files (#69)

Reviewed at `b2e83dc` in a clone (`scratchpad/r2read/peek`), 2026-11-25, 16:41 to 16:57 UTC.
Round 1 was not seen before the read; `review-round1b.md` was opened afterwards, for its list
of what it found sound. The clone is as committed again: the check rewrote one log and it was
restored with `git checkout`; one planted edit to `data-raw/bayesian_alignment_check.R` was
made from a backup copy and restored (`git status --short` empty after each).

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under "Mechanisms" (table rows skipped); and in
  full "Documentation Staleness", "An assertion that matches an interpolated value cannot see
  the claim around it", "Extracted PDF text carries corrupted glyphs, and a tolerant parser
  turns them into wrong numbers". 21 headings not read (12 stand-alone rules, 6 Security, 3
  Spreadsheets and PDFs).
- `code-check-r.md`: "A `data-raw/` script must load the source tree, not the installed
  package", "Rscript reads a script as it runs, so never edit a script while a run of it is in
  flight", "Moving prose into a code chunk hides it from tools that scan the document". 129
  not read (the focus is the research files' meaning, not the scripts).
- `code-check-shell.md`: "A verification command can be shadowed by a shell function or
  alias". 74 not read.
- `code-check-spatial.md`: none of 98 (nothing spatial in the diff).
- The index was read in full.

What was read of the diff: `round1_fixes.diff` for `research/`, `planning/active/` and the
logs' README, whole; both research files, `planning/active/findings.md`, `review-plan.md`,
`review-round1b.md`, the logs' README and `task_plan.md` to its Validation section, in full in
the clone; the hunks of `CLAUDE.md`, `research/README.md` and `planning/backlog.md`; the
check's header, both entries' `numbers_other` and `mentions`, and the "numbers" section of
`data-raw/bayesian_alignment_check-model.R`. The scripts' code beyond that was not read: it is
the other reviewer's.

## Findings

- **[severity: fragile]** `research/bayesian_alignment_multiscale.md:12` — INSIDE a round-1
  fix. "each number written to three or more decimals held to a cell of the recovery CSVs or
  to the one exception its entry names". The entry names two:
  `numbers_other <- c("0.808", "+0.035")` (`data-raw/bayesian_alignment_check.R:238`). Round 1
  wrote "(0.808 against 0.8)" into the prose, added `"0.808"` to the entry in the same commit,
  and wrote this sentence with the count the entry had before. Ran, in the clone, the entry
  with one exception (`numbers_other <- c("+0.035")`) and
  `MD=research/bayesian_alignment_multiscale.md Rscript data-raw/bayesian_alignment_check.R multiscale`:
  it printed `FAIL the number 0.808 is in no recovery CSV` and `FAILED: 1 problems`. So both
  are exceptions the file needs. True instead: "or to one of the two exceptions its entry
  names", both `data-raw/multiscale_samples.R`'s. (The sentence is also wider than the check
  in one more way its own header gives: a number inside a code span is not read, and the row
  `two_starts` writes `0.001` in one.)
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `research/bayesian_alignment_multiscale.md:216` — INSIDE a round-1
  fix. "It fits nothing new. Every number is the logged run's, or
  `data-raw/multiscale_samples.R`'s where a sentence names that script." Round 1 reworded the
  sentence at lines 105 to 107 from "the checks say so on every such fit" to "a covariate
  drawn around 30 ... the Hessian check failed in each of the 120 fits measured
  (`research/recovery.md`, by hand; ...)". Those two numbers are neither the logged run's nor
  that script's: `research/recovery.md`, "The two starts", has them as "Measured by hand on
  2026-11-18; the code is in #11's findings". Round 1 read this limit for the two sentences
  that did not name the script, named the script in both, and in the same commit put a third
  source's numbers into the file. The file's second paragraph (lines 18 to 20) is right about
  it ("or names another run"); the limit is not. True instead: the logged run's, that
  script's where a sentence names it, or the by-hand measurement `research/recovery.md`
  records, where a sentence says "by hand". The "Claim by evidence" table says it has "each
  sentence elsewhere that ... says every" and has no row for this one.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment.md:372` (row `gof_refit`) — INSIDE a
  round-1 fix. "the parametric bootstrap, which neither book teaches (BDA3 ch. 4, p. 96 names
  the bootstrap and sets it aside)". Read on the page (`pdftotext -f 106 -l 106 -layout`): the
  bootstrap is named in a heading ("Nonparametric methods, permutation tests, jackknife,
  bootstrap") and in one clause ("no clear method for constructing a nonparametric inference
  or an estimator to jackknife/bootstrap in hypothetical replications"), all of it about
  methods "that avoid complete probability models". The page says the authors "find it more
  satisfactory to construct a joint probability distribution and check it against the data (as
  in Chapter 6)", and then: "Our purpose here is not to dismiss or disparage classical
  nonparametric methods but rather to put them in a Bayesian context". So "sets it aside" is
  stronger than the page, which disclaims that; and what the page speaks of is the bootstrap
  of an estimator with no model, where the row is about refitting surveys simulated from a
  fitted model, which is nearer to what the page prefers. The clause the row had before round
  1, "names the bootstrap only", was true of the page. Round 1's reader listed "sets it aside"
  as a fact that had left the prose, and the fix wrote it back without the page being read
  for it; #18's own second round found the same family too strong ("which is the case BDA3
  sets itself against", fixed then to "finds the less satisfactory way",
  `planning/archive/2026-11-issue-18-bayesian-alignment/review-round3-meaning.md:51`). True
  instead: it names the bootstrap among methods with no probability model, prefers a model
  checked against the data, and says nothing of a parametric one.
  `planning/active/findings.md:183` records the restored wording as the fact.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_multiscale.md:32` — outside round 1's
  fixes. "What is new here is what both books ask of a fit made by hand. The likelihood is
  computed on the log scale, its gradient is written out, the search is a method the book
  names, and it is run from two starts." Of the four, one is cited to both books: the log
  scale (`log_scale`: BDA3 p. 261 and Rethinking p. 211). The gradient
  (`gradient_analytic`), BFGS (`optimiser_limits`) and the two starts (`two_starts`,
  `start_from_data`) cite BDA3 pp. 311 to 313 alone, and the next sentence says "the book".
  Nor does that book ask for a gradient written out: "The derivatives can be determined
  analytically or numerically" (p. 312, which the file quotes as indifference), and a second
  start is "sometimes" (p. 311). True instead: what BDA3 asks of a mode found by hand (ch. 10
  and 13), with Rethinking beside it on the log scale and on the curvature
  (`covariance_from_hessian`, p. 44). The "Claim by evidence" table has the second sentence
  (its evidence is four BDA3 pages) and no row for the first, though it is a sentence of "In
  brief".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_multiscale.md:76` — outside round 1's
  fixes, and the sibling of one of them. "It sees replicates of a sample that agree more than
  one detection allows, and rejects every such survey." What was measured is one
  construction: p of 0.9 and 0.2 given to the samples in turn, 40 sites, 5 samples, 6
  replicates, 200 surveys, all rejected (`recovery_gof_multiscale()`'s `p_differs`,
  `research/recovery_gof.csv`). Round 1 cut "the checks say so on every such fit" back to "in
  each of the 120 fits measured" for this reason (one construction), and
  `planning/active/findings.md:456` still marks this one "yes" on "1.000 of 200". "Every such
  survey" reads as every survey whose replicates agree too well, and a smaller difference in p
  would be rejected less often; nothing measures it. True instead: every one of the 200
  measured, with p 0.9 in some samples and 0.2 in others. The row `gof_statistic` says it as a
  rate of the scenario and is right. Beside it, line 43 ("In brief") says the statistic
  "cannot see theta that differs among sites ... algebra and not a lack of power" with no
  condition, where line 74, the row and `research/recovery.md` each carry it: "with equal
  samples and replicates". The one scenario measured is balanced, so the unconditional
  sentence rests on nothing for a survey like `goby_like`, with 1 to 23 samples a site.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/bayesian_alignment.md:425` — outside round 1's fixes; the
  sentence stood on `main` (`d13a138`, line 543) and the consolidation carried it into "What
  was measured". "at sd 2.5 and 1.5 the boundary check stops firing (at sd 10 it flags at most
  0.002 of fits)". `research/recovery.md`, "A penalised fit": "At sd 10 the share is at most
  0.002, apart from `split`, where it is 0.027", and its table has `split` at 0.027 for psi at
  sd 10. The 0.002 is itself two hard designs' (`falling_p`, `low_p_psi_0.8`), so the clause
  is about every design and not the standard ones, where the share is 0.000. The check holds
  0.002 to the pool and cannot see the exception that left. Round 1's reader passed this
  section as "the numbers 'What was measured' gives are its table's", which is true of the
  number and not of "at most".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/findings.md:214` — INSIDE a round-1 fix. "Ten rows
  carry a fact a deleted sentence held: ... the tenth is the table's own lead-in." The
  sentence names nine rows (five from Phase 1, four from round 1) and a lead-in, which is not
  a row. Counted from the tables at `d13a138` and HEAD (`/usr/bin/diff` of the rows): twelve
  rows' text changed, these nine for a fact and three for rule 4 (`gof_keeps_missing`,
  `bar_errors_left_out`, `recovery_gof_off`). True instead: nine rows and the lead-in.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `research/bayesian_alignment_multiscale.md:98` — outside round 1's
  fixes; the smallest here. "the pattern file quotes the sentence, whose first word is
  sometimes (BDA3 ch. 13, p. 311)". The book's sentence opens "To find all the local modes—or
  to make sure that a mode that has been found is the only important mode—sometimes one must
  run ...". What begins with "sometimes" is the clause the pattern file quotes. The point
  stands (the book says sometimes); the sentence as written is untrue of the page.
  - **Rule:** none

## Checked, and came back sound

- **Round 1's fixes, each run over what it names.**
  - "a misfit only a model with a second level can have and the one measured that the check
    does not see": theta exists only at the second level; of `recovery_gof_multiscale()`'s
    four scenarios one holds (0.045), one is seen (1.000), one is not run, and this one is
    0.020; no other misfit of this model is measured anywhere in `research/recovery.md`'s
    section. #81's body carries the same words and matches.
  - "The article says so; the help pages do not": `vignettes/multiscale.Rmd:1038`;
    `R/pk_diag_gof.R` names only a state that changes between visits; `R/pk_fit_multiscale.R`'s
    documentation says nothing of it; nor does any other `man/` page (searched).
  - `state_summed_out`'s new clause: `R/pk_fit_occupancy.R:494` is
    `sum(psi[i] * lik + (1 - psi[i]) * all(h == 0))` inside `occupancy_chisq()`, the expected
    count of a history; the fit itself is `unmarked::occu()`'s.
  - "six" standard designs: six in occupancy's rows of `research/recovery.csv`, coverage
    0.942 to 0.966.
  - "the gate's decision on covariates says nothing of pooling": the decision is #3's
    `task_plan.md`, "Decided at the gate", 3 ("Covariates on occupancy and multi-scale
    only ..."), and `research/recovery.md`, "What was decided"; neither names pooling. The
    refusal is round 6 of #3, its last.
  - "(0.808 against 0.8)", "35, 40 and 60 sites", "four surveys", "+0.035", and both sentences
    that now name `data-raw/multiscale_samples.R`: `research/recovery.md`, "What this does not
    show for multi-scale occupancy" (+0.0354, +0.0318, +0.0203, +0.0199).
  - "quadratic ... around 30 ... each of the 120 fits measured": `research/recovery.md`, "The
    two starts" (the limit it now breaks is the second finding).
  - `research/README.md`'s "a page where the verdict is about the books": four of the 37 rows
    cite no page, two `no bearing` and two `outside the books`.
  - The four rows of "Claim by evidence" round 1 added or changed (the quadratic, the floor,
    the misfit, the article and the help pages): each holds against the file it names.
  - One account of how passages were found, in `findings.md`, `progress.md`, `task_plan.md` and
    the file's header: they agree.
- **The multi-scale file against the code.** All 37 rows read against their line and the
  function round it in `R/pk_fit_multiscale.R`, `R/pk_sim_multiscale.R`,
  `R/recovery-multiscale.R` and `tests/testthat/test-recovery-multiscale.R`: true. 26 rows
  under a pattern's name and 11 of its own; every bold verdict in a "Where it stands"
  paragraph is the verdict of the rows it names; the ten rows that differ are the pattern's
  names with the pattern's verdicts.
- **Its numbers**, each against `research/recovery.csv`, `recovery_flags.csv`,
  `recovery_gof.csv`, `recovery_starts.csv` and `research/recovery.md`: said of the right
  design and quantity. The check run in the clone: PASS, 19 numbers on this file, 30 on the
  pattern's.
- **The books, for this use.** Opened: BDA3 pp. 89, 91, 96, 146, 261, 311, 312, 313 and 450;
  Rethinking pp. 169, 211 and 517. The four quotes mean what the rows use them for; BFGS is
  on p. 313 as a method "using only gradient information"; p. 89 is underidentified models;
  p. 450 lets what is missing depend on what was observed. Both books' text searched: BDA3's
  one "multiscale" is not occupancy and it has no "occupancy"; Rethinking has no multi-scale
  or eDNA and names occupancy models on p. 499 and in its index.
- **The article**, opened for "claims the kinds of survey tested and not the range" (the
  claim table says it was not): `vignettes/multiscale.Rmd` says the estimates are right "on
  the ... kinds of survey the model was held to" and "at the floor of those conditions it runs
  a little high". The sentence holds.
- **The pattern file against the file before.** "In brief", the eleven "Where it stands"
  paragraphs and the four closing sections, sentence by sentence against
  `git show d13a138:research/bayesian_alignment.md`: every fact of a deleted "What peek does"
  or "Where it stands" sentence is in the row `findings.md` names for it (walked for all
  eleven); the 53 ids, lines and verdicts are unchanged (`/usr/bin/diff` of those three
  cells); the four `differs by design` and nine `differs` of "In brief" count out; no
  `file:line` is outside the two tables (searched); #33 and #38 are open, #23 closed.
- **Spot checks of round 1's "sound" list:** the starting list in the archive against the old
  section (`/usr/bin/diff`: the heading and a note differ); the bold verdicts against their
  rows (all eleven paragraphs); the multi-scale numbers (above); the penalised-fit numbers
  (one exception dropped, the sixth finding).
- **`CLAUDE.md`'s paragraph**: true of the check as it stands and of "The models".

## Not findings, for the last commits

- `data-raw/logs/bayesian_alignment/README.md:56` says the two logs of 2026-11-25 were written
  "through that branch's review". At `b2e83dc` the check's log was last written at `6980a66`
  and the planted defects' at `7334b8d`, both before the review. It becomes true when the logs
  are written last, as planned; it is not true of this commit.
- `planning/active/findings.md:212` gives the table's words as 3,398, 3,465 and 3,508. Counted
  here from "## The choices" to the next heading: 3,401 at `d13a138`, 3,465 at `77ffdd3`, 3,466
  from `908292c`, 3,508 at HEAD. The first is three under by this count and the others agree,
  so the three were not counted one way. Too small to matter; the method is not written down.

/Users/airvine/Projects/repo/peek-23/planning/active/review-round2b.md
