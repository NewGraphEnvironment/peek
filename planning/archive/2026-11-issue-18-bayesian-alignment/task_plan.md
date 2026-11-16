# Task: Read the pattern against Statistical Rethinking and BDA3 before it is copied: research/bayesian_alignment.md (#18)

#3 built single-season occupancy and the pattern every later model follows. The model is a textbook one, wrapped from `unmarked`. What is ours, and what #11 to #14 repeat, are the choices around it, and none has been read against a statistics text. knowledge did this for its tuning method (NewGraphEnvironment/knowledge#185, `research/bayesian_alignment.md` there): one row per step and setting, each with a verdict and a page, and it found three places where the written description was wrong about the code.

Branch `18-read-the-pattern-against-statistical-ret`, off `origin/main` at `e329e17`. Plan approved by the owner on 2026-11-16.

## Context

peek#3 built single-season occupancy and the pattern peek#11 to peek#14 will copy. The model
is a textbook one wrapped from `unmarked`; what is ours are the choices around it (intervals,
no prior, two starts, the goodness-of-fit test, the bar, the diagnostics' limits), and none has
been read against a statistics text. This issue reads each against McElreath's *Statistical
Rethinking* (2nd ed.) and Gelman et al.'s *Bayesian Data Analysis* (3rd ed.) and writes
`research/bayesian_alignment.md`: one row per choice, a verdict, the page, and a quote where a
passage decides the row. No file under `R/` or `tests/` changes. The useful output is the short
list of verdicts that would change the fit object, each filed as its own issue before four
more models inherit it.

One pull request: no exported function, one research file, one `data-raw/` script and its log.
No split is needed.

## What exploration found

- **The store is not where the issue says.** knowledge's main checkout has no `data/rag/`
  (ignored, and that checkout is on another branch). The one copy on this machine is in the
  `knowledge-stats` worktree. Its md5 (`75f15d9a...`) equals the bucket manifest's: 4 documents,
  6,579 chunks, built 2026-11-10. A test search opened read-only returned `hybrid` rows from
  both books. cred's verified connect re-downloads over a local file that stops matching the
  manifest, and knowledge#216 will rebuild this store, so the store is opened by full path with
  verification off, after the checksum is compared by hand.
- **knowledge's check cannot be reused from its checkout.** Its coverage half reads knowledge's
  own `inst/method/pipeline.csv`, `settings.csv` and code anchors, so run against peek's file it
  fails. Only the quote half transfers.
- **Both book PDFs are on this machine** at the attachment keys knowledge's script names
  (page offsets 16 and 10), and `pdftotext` is installed.
- **A first read of the code already moves six starting rows** (Phase 1 does this properly,
  with a line for each):
  - two starts: the default's fit is kept unless the data's start is better by more than 0.001
    in log-likelihood, not "the higher likelihood kept" (`R/pk_fit_occupancy.R:315`);
  - the standard-design rule's 0.8 is the chance that the visits made detect the species at
    least once, not a per-visit detection (`R/recovery-occupancy.R:18`);
  - covariates: the code does say one thing about where a covariate belongs, since psi may use
    site covariates only, and offsets and random effects are refused (`R/pk_fit_occupancy.R:169`);
  - the interval is the logit interval's ends carried back; the delta method gives only the
    `se` column (`R/utils.R:12`);
  - closure: 0.117 of fits do fail a check and the goodness-of-fit test rejects 0.130, so
    "no check catches it" is "no check catches it reliably";
  - the diagnostics have more limits than the two named: the test's 0.05, the optimiser's code,
    three sample counts, and the boundary check reads the estimate at the mean of the covariates.
- **Choices the starting list does not have:** recovery fits run with the goodness-of-fit test
  off (`nsim = 0`), so "fits with a failed check" never counts it; estimates are reported at the
  mean of the covariates; who is counted (errored fits are left out; "among the rest" conditions
  on passing the checks); c-hat is reported and used for nothing; the 0.95 default; each
  simulated survey in the test is refitted.

## Decided at the gate

Asked together and answered by the owner on 2026-11-16; each answer was the recommended one.

1. **Where the store is read from: in place, read-only.** The copy in the `knowledge-stats`
   worktree, opened by full path, its md5 compared with the bucket manifest first and recorded
   in the research file's header. Nothing is downloaded and nothing outside peek is written.
   Not taken: a verified copy pulled into an ignored `data/rag/` in peek.
2. **How far the review reaches: the built pattern only**, plus one paragraph for each of
   peek#11 to peek#14 on what the verdicts mean for it. Not taken: verdicts on the designs
   those issues propose, which are not built and are re-read at each model's own gate.
3. **The quote check: a copy in `data-raw/`**, the quote half as knowledge wrote it and the
   coverage half rewritten for peek (one table of choices, each tied to a line of peek's
   code). Not taken: the quote half run from knowledge's checkout.
4. **peek#17 is closed as not planned** (asked in the same dialog): no work is owed on it and
   the decision is recorded in `research/recovery.md`.

Not asked, already decided by the owner: every starting row is a prediction; many rows will be
"differs by design"; nothing goes to unmarked; the occupancy literature waits on knowledge#216.

Chosen without asking (conventional): verdicts are `aligned`, `differs by design`,
`should change` and `no bearing` (the last for a row no statistical choice turns on), and,
after the plan review, `differs` (a difference nobody decided) and `outside the books` (a row
the two books do not reach, carried to peek#8's literature read); the check
is a `data-raw/` script with a committed log, not a test, because it needs the PDFs; quotes are
one sentence, and only where a passage decides a row.

## Phase 1: What the pattern does, from the code

- [x] Read each of the twelve starting rows against the code (`R/utils.R`, `R/fit-object.R`,
      `R/pk_fit_occupancy.R`, the four `R/pk_diag_*.R`, `R/recovery.R`, `R/recovery-occupancy.R`,
      `tests/testthat/test-recovery-occupancy.R`, `data-raw/recovery_run.R`) and write, in
      `findings.md`, what the code does with its `file:line`, and where the starting row was wrong.
- [x] Add the choices the starting list lacks (above, and any more the read finds), and walk
      `CLAUDE.md`'s "The pattern every model follows" bullet by bullet so no bullet with a
      statistical choice in it is left without a row.
- [x] Give each choice an id and one line of code that makes it, occurring once in its file.
- [x] Check every number the rows quote against `research/recovery.csv`, `recovery_flags.csv`
      and `recovery_gof.csv`, not against the issue body.

## Phase 2: The instrument

- [x] `data-raw/bayesian_alignment_check.R`: the quote half of knowledge's script (token
      matching, the folio on the page, every page citation enumerated against every quote mark
      left after checked passages are blanked, the quote count pinned); the coverage half reads
      one table, `## The choices`, whose rows are the ids of Phase 1, each with its `file:line`
      and exactly one verdict. Its header says where it was copied from and at which commit.
- [x] Log to `data-raw/logs/bayesian_alignment/<yyyymmdd>_bayesian_alignment_check.txt`, with
      the directory's `README.md` (what produced it, the filename pattern, kept as evidence).
- [x] Show the check red by hand on copies in the scratchpad, one defect each: a wrong page, a
      made-up word in a quote, a one-word fragment after an ellipsis, a quote outside the checked
      form, a wrong page offset, a moved code anchor, a missing row, a duplicate row, a verdict
      only in a row's prose. Record each exit status in `findings.md`.
- [x] Pre-flight for the reading: cred, the embedding service, the store's md5 against the
      manifest, a test query returning `hybrid` rows; recorded in `findings.md`.

## Phase 3: The reading

Each row is searched through the store, then read on the printed page of the PDF. A row the two
books do not reach says so and stops; nothing is answered from memory.

- [x] Intervals: the Wald interval on the logit scale, the delta-method standard error, the
      estimate at the mean of the covariates, the 0.95 default, against the quadratic
      approximation and where it fails, and intervals near a boundary.
- [x] No prior: maximum likelihood, estimates at 0 or 1, the boundary check's 0.01, against
      regularising and boundary-avoiding priors and the posterior mode as a point estimate.
- [x] The optimiser: two starts and the 0.001 margin, the Hessian's smallest eigenvalue, the
      optimiser's code, against checking a fit instead of trusting it.
- [x] Goodness of fit: the parametric bootstrap of a chi-square, each simulated survey
      refitted, a p-value read against 0.05, c-hat, the test's measured power, against
      predictive checks and model checking without a significance test.
- [x] Diagnostics as pass or fail against fixed limits, a failed check as a row, "among the
      rest" as conditioning on the checks, against reporting uncertainty whole.
- [x] The bar and the designs: bias within 0.02, coverage of at least 0.90, 1,000 live and
      2,000 logged surveys, the Monte Carlo error, the rule for a standard design, hard cases
      held to what they are measured to do, against checking inference by simulation and design
      by simulation.
- [x] AIC on every fit, with nothing in peek that compares fits, against information criteria
      and out-of-sample prediction.
- [x] Covariates by formula, psi on site covariates only, against DAGs and confounds.
- [x] "Not detected" as absent or missed: the state summed out of the likelihood, and no
      per-site probability of presence on the fit, against mixtures and unobserved discrete
      states.
- [x] Closure broken and detection that differs among sites: what the estimate means when the
      model is wrong.
- [x] No pooling across sites, species or surveys, random effects refused, against multilevel
      models and partial pooling.
- [x] Missing data (added by the plan review): visits not made left out of the likelihood,
      a missing covariate refused, sites with no visit dropped, against ignorable missingness
      and complete-case analysis.

Planned as stops from the start (plan review, finding 9): closure by name, the parametric
bootstrap's mechanics, the delta method and Wald by name, occupancy beyond a mention. The
reading still looks first; a row the books do not reach is `outside the books`.

## Phase 4: The file and its links

- [x] `research/bayesian_alignment.md`: the provenance header (verified date, issues, the
      store's md5 and counts, the check and its log); "In brief" (what stands, what differs by
      design, what should change); the questions one at a time, principle first; `## The choices`
      (one row per id: what it does, where, against the books, verdict); a table of the twelve
      starting rows beside what the code does; "What this means for each model" (one paragraph
      each for peek#11 to peek#14); limits of the review; the pages re-read.
- [x] The check passes on the file and its log is committed.
- [x] `research/README.md`: its row.
- [x] `git diff --stat origin/main...HEAD` touches `research/`, `data-raw/`, `planning/` and
      `CLAUDE.md` only.

## Phase 5: What follows from it

- [x] After the last review round, not before it (plan review, finding 1: an audit can retract
      a `should change`), file one issue for each `should change` that no open issue covers, each opening with
      what changes if we do it and what happens if we never do, and name its number in the
      row. Approval of this plan covers filing them; their titles and links are in the final
      report. A verdict that would change what a `pk_fit` carries is filed as a question for
      the owner, with options, not as a decision.
- [x] `CLAUDE.md`, "The pattern every model follows": one line sending a model's plan to its
      paragraph in the research file, and a bullet only where a verdict changes how a model is
      built without changing occupancy's code.
- [x] Count the `should change` rows and the issues named under "What should change"; they
      must match.

## Phase 6: Review, archive, pull request

- [x] Plan review by a Plan agent, spawned after the baseline and not waited on; its findings
      written to `planning/active/review-plan.md` and folded in.
- [x] The planted defects run again at the end, and the last commit before the archive is a
      fresh passing run of the check with its log (plan review, findings 2, 12). As built: the
      runner plants in a fixture made from the check's own `choices` and in the package's code in
      a worktree, not in the real file; the real file's passing run is the dated log. Both logs
      were made from a clean tree at `32fd341`.
- [x] Each review round returns a verdict for every id (plan review, A3).
- [x] `/code-check branch`, three rounds at least, each also a meaning audit: every row
      against the line of code it cites and the page it cites. With the plan review that is four
      reviewer agents or more; the count is in the final report.
- [x] `lintr` on the new script; `devtools::test()` once, to show nothing under `R/` moved.
- [x] `/planning-archive`, with the archive README's Outcome, Measurement and Evidence.
- [x] `/gh-pr-push`: PR #24. The merge is the owner's.

## Owed at the end (reported, done after merge)

- [ ] Write each model's paragraph into the bodies of peek#11, peek#12, peek#13 and peek#14.
- [ ] Update peek#9's row for peek#18, and name peek#11 as next.
- [ ] Add the rows marked `outside the books` to peek#8's literature read (its body).
- [x] Close peek#17 as not planned, with a comment naming the reason (no work owed; the
      decision is in `research/recovery.md`). It has no diff, so it closes with
      `gh issue close`, and it does not wait for the merge.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **Quotes:** `Rscript data-raw/bayesian_alignment_check.R` exits 0 and its log ends `PASS`;
  each quote is found on its printed page, the page carries its number, and the count of
  checked quotes equals the pinned count.
- **The check itself:** each planted defect (55 by the end, in `data-raw/bayesian_alignment_mutate.py`) exits 1 with
  the message expected of it, run on copies.
- **Rows against the code:** every id's anchor occurs once in its file at the line the row
  cites, held by the check; the meaning of each row is re-read by the review rounds.
- **Numbers:** every number in a row is in `research/recovery*.csv`.
- **Pages cited without a quote:** listed in the file and re-read by a reviewer.
- **Nothing else moved:** the diff's paths, and the test suite's count unchanged.

