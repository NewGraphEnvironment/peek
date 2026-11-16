# peek#3: occupancy that shows it recovers the truth, and the pattern every model follows

## Outcome

peek has its first model and the pattern the next four repeat. `pk_sim_occupancy()` draws
surveys from known values, `pk_fit_occupancy()` wraps `unmarked::occu()` and returns a `pk_fit`
with tidy estimates, coefficients and nine diagnostic rows, and four `pk_diag_*()` checks come
back with every fit. A recovery harness holds the fit to the gate's bar live in the tests
(1,000 seeded surveys a design), a logged run and a mutation table are the evidence, and one
article teaches the model from that evidence on a site that deploys no-index while the repo is
private. The issue was filed for five models and narrowed at its gate; the other four are
peek#11 to peek#14.

What was learned is in `CLAUDE.md` ("The pattern every model follows") and
`research/recovery.md`. Two things cost the most. A guard is not finished until it has been
seen red: six review rounds each found guards that stayed green with the defect put back, and
restoring each defect by hand before its commit caught four more that reviewers had not. And a
wrapper keeps one design, not two: the fit first handed unmarked the caller's formulas and
built a design matrix of its own beside unmarked's, and five rounds each found a case where the
two disagreed, each patch making the next.

## Measurement

From the logged run, 2,000 surveys a design, seed 20261115 (`research/recovery.csv`):

- **Standard designs** (six, inside the rule written before the results): largest bias +0.007
  on the probability scale, lowest 95% interval coverage 0.942. The bar is 0.02 and 0.90.
- **Hard cases**, held to what they are measured to do: low detection with few visits, psi
  +0.122 (28% of fits flagged at the boundary, the rest -0.027); 20 sites +0.039; a rare
  species +0.030; closure broken +0.273 against occupancy at a visit and -0.066 against sites
  ever used, with no check that catches it; detection falling by pass fitted with one p +0.057,
  and +0.002 with a p for each pass.
- **Goodness of fit** (200 surveys a scenario, 99 simulations each): rejects 4.0% where the
  model holds, 54.5% and 100% where detection differs among sites, 13.0% where closure is
  broken.
- **unmarked's default start** stops at psi = 1 with convergence code 0 on 4.9% of surveys of
  one camera design (60 sites, 12 visits, p 0.15), so the fit runs from two starts.
- **The run reproduces.** It was repeated after every change to the model's code, six times in
  all, about 24 minutes each, and no number moved, the redesign of how the fit builds its
  design included.
- **Mutation table**: 80 planted defects, 80 noticed, 48 minutes; 94 of 102 tests turned red
  under at least one. Seven of the other eight test printing, seeds, names and DESCRIPTION; the
  eighth was shown red in its own run.
- `R CMD check` at `7175d6a`: 0 errors, 0 warnings, 0 notes; tests 229 s.

Wrong turns, kept:

- The plan had `unmarked::goccu()` for multi-scale occupancy; exploration found it cannot fit
  23 samples a site, which is now peek#11's starting point.
- The gate said about 300 live replicates. At 300 the seed decided a design near the margin, so
  the tests run 1,000; the bar did not move.
- `falling_p_by_pass` was first marked a hard case. It meets the rule and is fitted with the
  model its surveys were drawn from, so it is standard.
- A test's oracle (`occu()` from its default start) was itself a false boundary fit.
- The design-matrix lineage: a covariate named `row` shadowed by a helper column; a text
  column; a factor level only where data are left out; NA at visits not made, which broke
  `poly()`; a fill with a made value, which changed what `scale()` and a spline mean. The sixth
  step removed the second design. Round 6 then found the redesign dropped an `offset()` and
  read `(1 | g)` as a logical or; both are refused.
- Review cost: eight reviewer agents (a plan review, a blind reader of the article, six
  code-check rounds). The review ended on the mutation table, not on a quiet round.

## Evidence

`data-raw/logs/recovery_run/20261116_*`: the logged run at `35252e8` (code digest
`fe527961d79a537fbd3222924c44bdfb`) and the mutation runs. The reviews are
`review-plan.md` and `review-round1.md` to `review-round6.md` here, with their triage in
`findings.md`.

## Owed

- After the merge's deploy: read the `gh-pages` tree and confirm it is the build's and
      carries the no-index tag, then turn Pages on for that branch and fetch the article.
      **Done 2026-11-16:** 20 pages on `gh-pages`, each with the tag and none of them internal;
      Pages on; the served article is byte-identical to the build.
- unmarked's default start stopping at psi = 1: reported to the owner with its reprex; a
      note upstream is drafted only if the owner asks, and nothing is posted without approval.
- Check every `@references` entry and the article against the statistics store once
      knowledge#216 lands, if it has not by Phase 5 (carried in peek#8 and knowledge#216).
- The four model issues, in order: multi-scale, removal, overlap, richness.

Review copy: https://claude.ai/artifact/EQ93yRG37wTC4YUczzuqcf (vignettes/occupancy.Rmd)

Closed by: PR #16, merged as `9a327c3`
