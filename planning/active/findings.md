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
