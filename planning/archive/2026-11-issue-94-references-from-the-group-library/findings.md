# Findings — Backlog move 9: The references from the group library (#94)

## Issue context

**If we do it:** each article's `.bib` is written from the Zotero group library, the articles' keys are the library's, and the references read has no row left `not read`, which is a row of the bar a public release clears (#8). **If we never do:** `data-raw/vignette_bib.R` keeps asking Crossref and keeps its own table of fixes, and seven cited works stay read from copies outside the library or not read.

Move 9 of `planning/backlog.md`. Run `/planning-init <this issue>`. It waited on NewGraphEnvironment/knowledge#274 (the seven cited works the group library did not hold), which closed on 2026-11-26; the plan first confirms each of the seven is in the library with a PDF, and a work that is not stops the move by name.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 9, and places it nowhere in `planning/backlog.md`.

## Batch 11: the references from the group library

**Why here:** both wait on the same seven works reaching the library, and both end in `research/references.csv` and the five `.bib` files.

**Touches:** `data-raw/vignette_bib.R`, `vignettes/`, `research/references.csv`, `research/references_sources.csv`, `research/references.md`, `data-raw/references_check.R`

**At the gate:** whether the occupancy article cites Guillera-Arroita et al. (2010) for an estimate at a boundary, and whether any of the four works the store named belongs in an article (#60, "Still open").

| issue | title |
|---|---|
| #73 | vignette_bib.R: take the literature from the Zotero group library, as its header says it will |
| #60 | Read every method's references and each article against the statistics literature |

Relates to #9, #8, #67

## Phase 1: the seven works against the library (2026-11-28, Web API)

#106 had merged before this resume (its merge commit is in the branch), and it changed the seven: Seber 1982 is gone and Seber and Le Cren (1967) replaced it, with `not read: no copy sought` in `research/references_sources.csv`.

| work | library item | DOI matches | PDF |
|---|---|---|---|
| Morris et al. 2019 | FHDQDU42 | yes | morris_etal2019.pdf |
| Kellner et al. 2023 | 4AM7FX43 | yes | kellner_etal2023.pdf |
| Taylor 2008 | I73CU8MR | yes | taylor2008_accepted.pdf |
| Albert and Anderson 1984 | PQUK2TFD | yes | albert_anderson1984.pdf |
| O'Brien et al. 2003 | 2N6GFPDK | yes | obrien_etal2003.pdf |
| Best and Fisher 1979 | E7D64J6T | yes | best_fisher1979.pdf |
| **Seber and Le Cren 1967** (DOI 10.2307/2818) | **none** | | **none** |

Seber and Le Cren (1967) is not in the group library (searched by DOI, by title and by author, 2026-11-28), and knowledge#274 did not list it, so the move's rule applies: it stops the move by name. Zotero is installed here with Better BibTeX and was running, but its port 23119 answered an empty reply to the probe; the Web API read works.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| `curl` to `localhost:23119` exit 52 (empty reply) with Zotero running | not resolved; the Web API read is used for Phase 1 |

## Seber and Le Cren (1967) read from the JSTOR read-online view (2026-11-29)

The owner read all 13 pages (631 to 643) in JSTOR's read-only view and sent screenshots; no PDF was downloaded or scraped, and none is in the library, so the row stays outside the move's bar until one is. PDF page k is journal page 630 + k (page 2 is headed 632).

- p. 632: the two-catch estimates are `n~ = c1^2/(c1 - c2)` and `p~ = (c1 - c2)/c1`, "also the maximum likelihood estimates", with their means and variances (2.1, 2.2).
- p. 633: Zippin's (1956) method is "a chi-square goodness of fit test statistic in which n is replaced by its maximum likelihood estimate", for s catches "a root of a polynomial of degree s - 1". The page says nothing about whole numbers.
- p. 634: "For n known the above chi-square test would be more powerful than Zippin's test in which one degree of freedom is used for estimating n."
- p. 642, Summary: the estimate and its variance for two successive catches.
- p. 643, Addendum 2: "Nees, Helm & Threinen (1957) noted that n = c1^2/(c1 - c2) ... but did not elaborate the statistics of the repeated catch method."

Against the sentence in `R/pk_fit_removal.R` ("credit the method to Seber and Le Cren (1967). It differs from Zippin's, which treats the number of fish as a whole-number parameter"): the paper supports that it derives the estimator and its variance (p. 632), but p. 643 says the formula was noted by Nees et al. (1957), so "due to" is more than the page says; and nothing read says Zippin treats the number of fish as a whole number. Both are for the owner (a reword of public documentation, as #74's were).
