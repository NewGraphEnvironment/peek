# Findings — Read removal against Statistical Rethinking and BDA3 (#52)

## Issue context

**If we do it:** every choice in `pk_fit_removal()` and `pk_sim_removal()` has a row and a verdict in `research/bayesian_alignment_removal.md`, and `data-raw/bayesian_alignment_check.R` holds them. **If we never do:** the review covers the pattern through occupancy only, and removal's own choices (a conditional likelihood, an interval on another scale, a check with one degree of freedom) are unread against the two books.

## Problem

#18 read the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* on single-season occupancy, and wrote a paragraph for removal that #12 was built to. #12 put the review of the model itself in its own issue, as #39 does for multi-scale occupancy. The check's `models` vector is still `"occupancy"`, so it asks nothing of the new functions.

Four things #12 measured that the review should read (`research/recovery.md`, "Removal"):

- **The likelihood conditions on each site's total catch.** Abundance at each site as a parameter beside p, the plan the gate first approved, measured p 0.447 where the truth is 0.4 at any number of sites: one parameter per site. The conditional likelihood is the part of the multinomial removal model that carries p, and abundance is the catch over the chance of being caught. The review should say how that sits against the books' treatment of a parameter per unit.
- **Abundance's interval is on log(N − T), with Chao's (1987) spread, widened to whole fish.** Its coverage runs above 95% (0.966, 1.000, 0.973 on the standard designs), and at four passes and p 0.7 it holds the truth at nearly every site, since it cannot be narrower than a fish. `interval_wald_logit`'s row is for a probability; this one has none yet.
- **The goodness-of-fit check has one degree of freedom at three passes and none at two.** It is not run at two passes, and at three it rejects 0.115 of surveys where p falls by pass and 0.180 where p differs among sites. The review's row for occupancy's statistic says one statistic is chosen where the book picks a measure for each aspect of the data that matters.
- **Every fit counts.** At two passes and p 0.2, 0.130 of fits have a catch that did not fall, put abundance without bound and are flagged; their mean dominates the design's bias (`bar_among_the_rest`).

## Proposed Solution

Add `removal` to `models` in `data-raw/bayesian_alignment_check.R`, write the rows it then demands (every default of both exported functions, each line of the model's files a row's word matches), and re-run the check with its planted defects.

## Decisions

- The review of this model is its own issue, not part of #12's pull request (#12's plan gate, 2026-11-21, decision 16).

- **Its own pull request, after #69's** (owner, 2026-11-25, #69's gate): split from backlog move 4, which carries #64 and #39. It follows the shape #39 sets.
- **One research file per model** (owner, 2026-11-25, #69's gate): this read is `research/bayesian_alignment_removal.md`, beside the pattern file, and the check runs once per model's file.

Relates to #12, #18, #39, #69

## Phase 1: the denominator, shown red (2026-11-26)

`removal` was added to `models` with an entry that owns nothing, and
`research/bayesian_alignment_removal.md` written as a stub of the headings the check reads.
`Rscript data-raw/bayesian_alignment_check.R removal` at `8720cc9` with those two changes in the
working tree: exit 1, 27 problems.

- **The settings: 20, as expected**, each "and no row owns it": the 10 of removal's own files
  (`pk_fit_removal(level)`, `pk_fit_removal(nsim)`, six of `recovery_rule_removal`,
  `sites_with_catch`, `catch_declines`) and the 10 of shared files (`pk_diag_boundary(distance)`,
  `pk_diag_gof(nsim)`, `pk_diag_gof(alpha)`, two of `recovery_bar`, `optimiser`, `hessian`,
  `standard_errors`, `boundary`, `gof`).
- **One tripwire:** the pattern's `aic` counts 2 lines of removal's own file, so removal's entry
  must carry `aic` under the pattern's name, in the pattern's words (4 lines over all its files).
- **Six from the stub itself:** no page of either book cited (2), no line of pages read for
  either (2), "- BDA3:" read as a stray line under the pages (its 3 is a number), and no number
  to three or more decimals.

The run, whole:

```
bayesian_alignment_check 2026-11-26T22:35:52Z
commit 8720cc91488d10215bf4ea91fb9fd490dcd65cfb; models removal of occupancy, multiscale, removal
the working tree is NOT as committed:  M data-raw/bayesian_alignment_check.R ?? research/bayesian_alignment_removal.md 
R version 4.5.2 (2025-10-31); pdftotext version 26.04.0
== removal: research/bayesian_alignment_removal.md md5 076551c4d684e4f91a828f1d47c442ad
quotes: 0 checked in research/bayesian_alignment_removal.md
FAIL under "## The pages read" a line is neither a list of pages nor free of numbers and headings, so no check would read it: - BDA3:
FAIL no page of Rethinking is cited: the page check read nothing
FAIL The pages read: 0 lines for Rethinking, not one
pages: Rethinking 0 cited, 0 listed
FAIL no page of BDA3 is cited: the page check read nothing
FAIL The pages read: 0 lines for BDA3, not one
pages: BDA3 0 cited, 0 listed
pages: 0 citations read; the chapter of 0 pages held to the running head
FAIL no number to three or more decimals was found: the number check read nothing
numbers: 0 written to three or more decimals
The choices: 0 rows for 0; 
FAIL the pattern's choice aic: 2 lines of this model's own files match /aic/, and its row was written against none of them: R/pk_fit_removal.R: loglik = core$loglik, aic = core$aic, ;; R/pk_fit_removal.R: vcov = v, loglik = loglik, aic = -2 * loglik + 2,
FAIL the code has the setting pk_diag_boundary(distance) (0.01) and no row owns it
FAIL the code has the setting pk_diag_gof(nsim) (199) and no row owns it
FAIL the code has the setting pk_diag_gof(alpha) (0.05) and no row owns it
FAIL the code has the setting pk_fit_removal(level) (0.95) and no row owns it
FAIL the code has the setting pk_fit_removal(nsim) (199) and no row owns it
FAIL the code has the setting recovery_bar[bias] (0.02) and no row owns it
FAIL the code has the setting recovery_bar[coverage] (0.9) and no row owns it
FAIL the code has the setting recovery_rule_removal[sites] (30) and no row owns it
FAIL the code has the setting recovery_rule_removal[catch] (30) and no row owns it
FAIL the code has the setting recovery_rule_removal[passes_low] (3) and no row owns it
FAIL the code has the setting recovery_rule_removal[passes_high] (4) and no row owns it
FAIL the code has the setting recovery_rule_removal[p_low] (0.4) and no row owns it
FAIL the code has the setting recovery_rule_removal[p_high] (0.7) and no row owns it
FAIL the code has the setting check: optimiser (`optimiser`) and no row owns it
FAIL the code has the setting check: hessian (`hessian`) and no row owns it
FAIL the code has the setting check: standard_errors (`standard_errors`) and no row owns it
FAIL the code has the setting check: boundary (`boundary`) and no row owns it
FAIL the code has the setting check: sites_with_catch (`sites_with_catch`) and no row owns it
FAIL the code has the setting check: catch_declines (`catch_declines`) and no row owns it
FAIL the code has the setting check: gof (`gof`) and no row owns it
settings: 20 asked of the package, each owned by a row
What should change: 0 rows, 0 named
FAILED: 27 problems
no log written: not every model in `models` was run
```

## Errors Encountered

| Error | Resolution |
|-------|------------|
