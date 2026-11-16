# peek#18: the pattern read against Statistical Rethinking and BDA3

## Outcome

The pattern peek#3 set (single-season occupancy and everything around it that the next four
models copy) was read against McElreath's *Statistical Rethinking* (2nd ed.) and Gelman et
al.'s *Bayesian Data Analysis* (3rd ed.), and written up as
[`research/bayesian_alignment.md`](../../../research/bayesian_alignment.md): 53 choices, each
tied to the line of code that makes it, each with a verdict and, where the verdict is about
the books, a page. The core stands: recovery of known values with bias and coverage, an
optimiser that is checked from two starts, an interval on the logit scale, checks that come
back with the fit. Three differences are decisions on the record (no prior; goodness of fit
simulated from one set of fitted values; a coverage bar that is a floor). Six rows should
change, filed as four issues: what a fit reports at a boundary and what the boundary check
reads with covariates (#19), the probability that a site with no detection holds the species
(#20), a goodness-of-fit check that assumes the visits not made were fixed in advance (#21),
and a recovery log that prints a check not run as never failed and does not read its count of
errored fits (#22). One measurement is filed apart, since peek is maximum likelihood on
purpose: a penalised fit on the hard designs (#23). No file under `R/` or `tests/` changed.

What was learned about doing this kind of review is in `findings.md`, and is two mechanisms.
A check built from guards leaks wherever a guard takes its denominator from its own
recogniser, so nothing counts what it missed; the guards that held were the ones compared with
a count from somewhere else (a pinned number, the loaded package, the file's own list). And a
research file drifts from its sources when one fact is said in five places and only one of
them is held: each copy is written from its neighbour, and a fix lands where the reviewer
pointed, in the reviewer's words.

## Measurement

- **The starting list was a list of predictions, and three of twelve were wrong** as written
  or in part when read against the code first (two starts; covariates; the standard-design
  rule), five were sharpened, four stood.
- **Verdicts, 53 rows:** aligned 27, differs 9, differs by design 3, should change 6, outside
  the books 6, no bearing 2. 27 quotes, each on its printed page; 123 page citations over 15
  pages of Rethinking and 24 of BDA3, each in its chapter.
- **Probes made for the review** (small, to show a behaviour; code in `findings.md`):
  - at a boundary a fit printed occupancy 0.99998 with `se` 0.0009 beside an interval from
    2e-28 to 1; the logit estimate was 10.7 with a standard error of 38;
  - with a detection for each of three passes the headline row was 0.306 where the passes
    were 0.529, 0.253 and 0.184 and the mean of the fitted values 0.322; it is the mean fitted
    logit carried back, the same under any coding of the design;
  - under a protocol that stops visiting a site after its first detection the fit was sound
    (200 surveys: occupancy 0.505 against 0.5, coverage 0.945) and the goodness-of-fit check
    rejected 12 of 12 sound surveys;
  - where a covariate splits occupied sites from empty ones, of 200 fits the boundary check
    passed 81; in 77 of those the optimiser's check failed, at its iteration limit, and 4
    came back with every check passed;
  - `unmarked::occuPEN()`'s only penalty for a model with no covariates pulls occupancy and
    detection toward one half: occupancy 0.999, 0.492, 0.348 at `lambda` 0, 0.5, 2 on one
    low-detection survey. True occupancy is one half in three of the five hard designs, so a
    measurement on those alone would flatter the penalty.
- **`research/recovery_flags.csv` prints `gof, 0` for every design:** the check was not run in
  any recovery fit, so every "share of fits with a failed check" is over eight checks of nine.
- **The check** (`data-raw/bayesian_alignment_check.R`) fails on each of 101 planted defects
  with the message expected of it; of the 56 failures it can report, 54 are seen red and 2
  cannot be planted, each with why. The package's test suite, run once: 595 pass, 0 fail.
- **Review cost: seven reviewer agents** (a plan review; a code reviewer and a meaning auditor
  in each of three rounds). 30 findings on the check (2 bugs, 28 guards narrower than their
  claim) and three full audits of the rows. The loop ended on two enumerations, not on a quiet
  round: every guard against what it is held to, and every sentence of "In brief" and the four
  model paragraphs against its row.

Wrong turns, kept:

- **Two of the review's own arguments were wrong on the statistics** and were caught by the
  round-1 audit: that a stop-after-detection protocol breaks the fit (it is ignorable; what
  breaks is the goodness-of-fit check), and that the covariate headline row depends on how the
  design is coded (it does not).
- **The page that fits the boundary best was not read at first.** BDA3 ch. 16, p. 412, on
  separation, replaced ch. 13's priors for a hierarchical variance, which are an analogy.
- **The store was not where the issue said:** knowledge's main checkout has no `data/rag/`;
  the copy read is in a worktree, by its md5.
- **knowledge's check script on disk was an older one** than its `main`; the copy is from `main`.
- **A Phase 1 commit went out holding only the progress note**, after a quoting error stopped
  one step and the commands joined after it still ran; it was unpushed and was amended.
- **Every round found defects inside the previous round's fixes**: 8 of 10 code findings in
  round 2 and 7 of 9 in round 3. The fixes stopped lengthening lists only when the mechanism
  was named.
- **Two sentences taken whole from a reviewer were themselves too strong**, and the next
  reviewer said so: a reviewer's sentence is a claim to re-derive, not a source.
- **A penalty measurement was scoped so that it would have flattered the penalty**, until the
  round-2 audit ran the penalised fit.
- **An issue-number check that would have failed a correct file** the moment the issues were
  filed (it read one physical line of a wrapped list item) was found one step before it bit.

## Evidence

`data-raw/logs/bayesian_alignment/20261116_*`: the check's passing run on the research file and
the planted-defects run, each from a clean tree; each log names the commit it ran at. The plan review and the six
review files are here (`review-plan.md`, `review-round1-code.md` to
`review-round3-meaning.md`), with their triage in `findings.md`.

## Owed

- Write each model's paragraph into the bodies of peek#11, peek#12, peek#13 and peek#14.
- Update peek#9's row for peek#18, and name peek#11 as next.
- Add the rows marked `outside the books` to peek#8's literature read (its body).

Decided after the PR opened (owner, 2026-11-16), and written into peek#9's table the same day:
#19, #20 and #22 come before #11, and #21 before #12; #23 waits with #8. So the issue after
this one is #19, not #11, and the second item above names #19 as next.

Also decided after the PR opened (owner, 2026-11-16): the check is scoped to occupancy. Its
denominator and its tripwires ask about occupancy's functions and source files only (the
package's `recovery_sources` says which), so a reader's or another model's functions ask for no
row; a model's issue decides at its gate whether to add the model to the check's `models`.
Two planted cases hold the scope: another model's export in a file of its own passes, and a
model named that the package does not list fails. One reviewer read the scope commit
(`review-scope-commit.md`): no bug, five narrow spots, all fixed (an export built from text
slipping out of scope; a model with no rule of its name, and a flags file with no model
column, each skipped in silence; stale comments). 105 planted defects in all, and eight
reviewer agents.

Closed by: PR #24
