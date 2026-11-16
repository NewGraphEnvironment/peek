# Findings — Read the pattern against Statistical Rethinking and BDA3 before it is copied: research/bayesian_alignment.md (#18)

## Issue context

**If we do it:** every inferential choice in the pattern peek#3 set (intervals, no priors, the goodness-of-fit test, the bar, the diagnostics' limits) is marked aligned, differs by design, or should change against Bayesian practice as *Statistical Rethinking* and *Bayesian Data Analysis* teach it, with chapter and page, before four more models copy the pattern. **If we never do:** #11 to #14 inherit those choices unexamined, and a change to the fit object found later is made five times.

## Problem

#3 built single-season occupancy and the pattern every later model follows. The model is a textbook one, wrapped from `unmarked`. What is ours, and what #11 to #14 repeat, are the choices around it, and none has been read against a statistics text. knowledge did this for its tuning method (NewGraphEnvironment/knowledge#185, `research/bayesian_alignment.md` there): one row per step and setting, each with a verdict and a page, and it found three places where the written description was wrong about the code.

## Proposed Solution

`research/bayesian_alignment.md`: the pattern walked against McElreath's *Statistical Rethinking* (2nd ed., 2020) and Gelman et al.'s *Bayesian Data Analysis* (3rd ed., 2013), searched through knowledge's `statistics` store, which already holds both. One row per choice: **aligned**, **differs by design** (peek is maximum likelihood with frequentist recovery tests on purpose, so many rows will read this way), or **should change**, with the chapter and page, and a short passage quoted where it decides the row. No code changes here: what should change becomes its own issue, and the findings go into `CLAUDE.md`'s pattern and the bodies of #11 to #14 before any of them starts.

The starting list. It is a list of predictions, not findings: each row is first read against the code, since knowledge's review found three of its own starting rows wrong that way. Chapters are given only where knowledge's review already cites them; the rest are found in the store.

| what peek does | the frame to read it against |
|---|---|
| a Wald interval on the logit scale, standard error by the delta method (`wald_logit()`) | the quadratic approximation and where it fails; intervals near a boundary |
| maximum likelihood with no prior, so an estimate can sit at 0 or 1 (low detection with few visits: psi biased +0.122, 28% of fits flagged) | regularising priors (ch. 7) |
| a fit run from two starts, the higher likelihood kept | checking a fit instead of trusting the optimiser |
| goodness of fit as a bootstrap chi-square p-value read against 0.05 | predictive checks; model checking without a significance test |
| the bar: mean within 0.02 of the truth and 95% intervals covering it in at least 90% of 1,000 simulated fits | checking a model's inference by simulation |
| diagnostics as pass or fail against fixed limits (within 0.01 of a boundary; smallest eigenvalue above 1e-6) | reporting uncertainty whole, not through a cut |
| AIC on every fit | information criteria and out-of-sample prediction (ch. 7) |
| covariates on psi and p by formula, with nothing said about which covariate belongs where | DAGs and confounds (ch. 5 and 6) |
| "not detected" as a mixture of absent and missed | mixtures and unobserved discrete states (ch. 12 and 15) |
| closure broken: psi biased +0.273 and no check catches it | what an estimate means when the model is wrong |
| no pooling across sites, species or surveys | multilevel models and partial pooling (ch. 13), which bears on #11 (samples within sites) and #14 (species) |
| the rule for a standard design (at least 60 sites, psi 0.3 to 0.7, detection of 0.8 or more) | design and power by simulation |

## Plan

- [ ] Read each row above against the code as it stands (`R/fit-object.R`, `R/pk_fit_occupancy.R`, the four `pk_diag_*()` files, `R/recovery.R`, `R/recovery-occupancy.R`) and correct the list before any book is opened.
- [ ] Search the `statistics` store for each row; write the verdict, the chapter and page, and a quote where a passage decides it.
- [ ] A check script that holds every page-cited quote to its page, as knowledge's `data-raw/bayesian_alignment_check.R` does, with its log committed.
- [ ] `research/bayesian_alignment.md` with the provenance header, and its row in `research/README.md`.
- [ ] One paragraph for each of #11 to #14 on what the verdicts mean for it, written into that issue's body.
- [ ] An issue for each "should change", and `CLAUDE.md`'s pattern revised where a verdict changes how a model is built.

## To settle at this issue's gate

- **Where the store is read from:** knowledge's checkout on this machine (`data/rag/statistics.duckdb`), through the search knowledge's review used. Recommended: read it in place; peek gains no dependency.
- **How far the review reaches:** the built pattern only, or also the designs #11 to #14 propose. Recommended: the built pattern, plus the paragraph per model issue above.
- **The quote check:** reuse knowledge's script from its checkout, or keep a copy here. Recommended: a copy in `data-raw/`, since the research file must be checkable from this repo alone.

## Out of scope

- The occupancy and detection literature (MacKenzie and others): that read waits on NewGraphEnvironment/knowledge#216 and is carried in #8.
- Any change to code or tests.

Relates to #3, #8, #9, #11, #12, #13, #14


## Errors Encountered

| Error | Resolution |
|-------|------------|
