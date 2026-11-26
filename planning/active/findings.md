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

## Errors Encountered

| Error | Resolution |
|-------|------------|
