# Findings — Going public: the bar a release clears first, and the steps of the flip (#8)

## Issue context

**If we do it:** peek goes public only after a release that shows its outputs are valid, and the flip publishes nothing we meant to keep private. **If we never do:** "private until well tested" has no test, and the flip is improvised the day someone needs it.

## Problem

peek is private until "it releases something well tested that sets a high bar for showing its outputs are valid" (owner, 2026-11-14, NewGraphEnvironment/peeking#48 step 7). Nothing says what clears that bar, or what the flip involves.

## Proposed Solution

### The bar
- **#3, #11, #12, #13, #14:** every model recovers known values in simulation, with bias and interval coverage asserted, including the hard cases. #3 is single-season occupancy and the pattern; #11 multi-scale occupancy, #12 removal, #13 activity overlap, #14 richness and coverage. The bar itself was set at #3's gate (owner, 2026-11-15): mean estimate within 0.02 of truth on the probability scale (5% relative for counts) and 95% intervals covering truth in at least 90% of fits, on the designs we run.
- Every method's references, and each model's article, checked against knowledge's `statistics` store once NewGraphEnvironment/knowledge#216 has added the detection literature to it.
  - #18's read of the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* left six rows the two books do not reach (`research/bayesian_alignment.md`, verdict `outside the books`), for this read: `optimiser_code`, `gof_refit`, `gof_chat`, `bar_refuses`, `no_false_positive`, `visits_independent`. It also left closure by name, counting species never seen (#14), and the form of a penalty on an occupancy fit (#23) to this literature.
- **#2:** checked against the current tables for Volcán Barva, SIMDeer BC, Elk River FDIS and the fish camera sets, with every difference explained.
- Each test guard has been shown red with its defect restored.
- A release tagged, with NEWS describing it.

### What it waits on
- **chef**, if peek depends on it at release: chef goes public once it is tested and proven reliable (owner, 2026-11-15). After #4 was narrowed, peek may not import chef at all. Check DESCRIPTION when the time comes.
- Every other dependency must be public. That follows from NewGraphEnvironment/soul#605 rule 2 and #7's survey, which found every candidate with a repo public (`research/dependencies.csv`, `visibility`). crate is public but not on CRAN, so while peek imports it peek cannot go to CRAN.

### The flip
1. **Review what becomes public.** That means the repo, but also its git history, and `planning/` and `research/` above all. The CLAUDE.md section above the marker names the camera-trap course; check it against the no-upstream rule.
2. **`/claude-md-init --public-clean`** sets `.claude/visibility` to `public`, rebuilds CLAUDE.md without the internal conventions, and adds the public settings file.
3. **pkgdown:** remove `noindex: true` and `llm-docs: false` from `_pkgdown.yml`, and the `noindex` job from `.github/workflows/pkgdown.yaml`, together. The site already deploys: the owner decided at #3's gate (2026-11-15) to publish it while the repo is private, kept out of search engines, with one article per model, so that the articles can be read and checked. It goes live with #3's merge.
4. **README:** drop the private-repo and `GITHUB_PAT` lines.
5. **Citation:** archive on Zenodo, add `Config/DOI` to DESCRIPTION, and re-run `/citation-cff`.
6. **ecosystem.yml:** add `showcase` and `readme` to peek's row in soul, if wanted.
7. **The owner flips it:** `gh repo edit NewGraphEnvironment/peek --visibility public`.

Relates to #2, #3, #4, #7, NewGraphEnvironment/peeking#48, NewGraphEnvironment/soul#605

