# Task: Backlog move 9: The references from the group library (#94)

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


## Decided at the gate

Owner approved the plan on 2026-11-28 with its recommendations: the Web API read (not local Better BibTeX), cite Guillera-Arroita et al. (2010) in the occupancy article, and park until move 8's pull request (#106) merges.

### Findings from the exploration (2026-11-28)
- Six of the seven works are in the group library, each with a child item. Library keys: Morris 2019 `FHDQDU42`, Kellner 2023 `4AM7FX43`, Taylor 2008 `I73CU8MR`, Albert and Anderson 1984 `PQUK2TFD`, O'Brien 2003 `2N6GFPDK`, Best and Fisher 1979 `E7D64J6T`. These are the library's top-level items matching each name, not yet checked against a title page or a PDF.
- Seber 1982 is not in the library and is "a book, in no library we hold". Move 8's pull request (#106, open) rewords the removal statements to Hedger et al. and Seber and Le Cren 1967, and drops Seber 1982. If that merges first, the seven is six. If it does not, the move stops on Seber 1982 by name, as the issue says.
- **Move 8 has not merged.** PR #106 edits `data-raw/vignette_bib.R`, `research/references*.csv`, `tests/testthat/test-references.R` and four articles, which are this move's files. The backlog says this move comes after move 8.
- Zotero is not running on this Mac (nothing on `localhost:23119`). knowledge's script needs a local Zotero with Better BibTeX. The Web API's BibTeX export already returns the library's keys (`morris_etal2019Usingsimulation`, the same as the `work` column of `research/references_sources.csv`), and the conventions repo's `zotero_web.sh` reads the group library with the key already on this machine.

### Decisions
1. **Library read: Web API or local Better BibTeX (recommended: Web API).** I recommend the Web API through `zotero_web.sh`, so the script runs on any Mac and in a clone with no Zotero open. Better BibTeX is knowledge's pattern, but it needs the desktop app running, which is not the case on the M1 Max or the M4 Max. If the owner prefers it, the plan changes to the local route.
2. **Guillera-Arroita et al. (2010) in the occupancy article (batch gate).** I recommend citing it where the article describes an estimate at a boundary. The work is already cited by `pk_diag_boundary()`'s documentation, and it is the one case in `guilleraarroita2010DesignOccupancy` of a key in `literature` that no article cites. The four works the store named but no article cites (Tyre 2003, Royle and Nichols 2003, Dorazio and Erickson 2018, Rowcliffe 2014) are not added unless an article makes a statement they support, and each decision is written to `research/references.md`.
3. **Order against move 8.** Recommendation: **park**. The baseline is written and pushed, and the build waits for #106 to merge. Merge `main` in, then re-read `vignette_bib.R` and the references files before Phase 1.


## Phases

## Phase 1: confirm the seven, before any code
- [x] For each work, check the library item against its DOI and that it has a PDF (Web API). A work with no PDF in the library stops the move and is named. Seber 1982 is settled by whether #106 merged.

## Phase 2: tests first
- [x] Extend `tests/testthat/test-references.R` (or a sibling file for the script's pure functions) so that:
- [x] a key in an article and not in the library stops the run by name;
- [x] the keys of all five articles are the library's;
- [x] the two author names (`O’Connell Jr.`, `Fletcher Jr`) are written in a form BibTeX reads as a suffix;
- [x] `guilleraarroita2010DesignOccupancy` is cited or removed.
Show each red, as the repo does for guards.

## Phase 3: rewrite `data-raw/vignette_bib.R`
- [x] Read each entry from the group library (decision 1), keeping only what a reader needs: no `file`, abstract, keywords, access date or local path, and timestamps cut to the day.
- [x] Keep the package-key rule (`citation()` entries) and the all-or-none write with its move.
- [x] Delete `fixes`, `literature` and the Crossref request.
- [x] Change every `@key` in the five articles, and the `key` column of `research/references_sources.csv`, to the library's keys.
- [x] Write the script's header as the reason the Crossref route went.

## Phase 4: the references read
- [x] For each of the six newly in-library works, read the page that says what is cited and add the page and quote to `research/references.csv`.
- [x] Run `data-raw/references_check.R` for them (it needs the library's PDFs on this machine), and record the log under `data-raw/logs/references/`, named with `i94`.
- [x] Update `research/references.md`, including its header status and counts, the three contested statements the read changed, and the occupancy-article decision (decision 2).
- [x] Update `research/references_sources.csv`, with no `copy` entry for a work outside the library.

## Phase 5: records
- [x] Edit `research/public.md` for #8's row if it is met, and NEWS.
- [x] Edit the body of #60 and #73 (a body edit, never a correcting comment) and tick this move in `planning/backlog.md`.
- [x] Run `devtools::test()` for `test-references` and `test-names`, `pkgdown::check_pkgdown()`, and render the five articles from an install of the branch in a scratch library (`R CMD INSTALL --library`, then `R_LIBS`).
- [x] Run the alignment check, since `research/bayesian_alignment*.md` cites lines under `R/` that this move does not move; this is skipped unless the move touches `R/` or `data-raw/recovery_run.R`.

## Phase 6: review and PR
- [ ] `/code-check branch` (three rounds), `/planning-archive`, `/gh-pr-push` with a `Closes #73` and `Closes #60` body, `Closes #94`. No logged recovery run and no mutation table is needed, since nothing under `R/` changes. The move is a documentation and script change only.

## Before Phase 1
- [x] `git fetch`, merge `origin/main`, and read `data-raw/vignette_bib.R`, `research/references*.csv` and `tests/testthat/test-references.R` again if #106 has merged; if it has not, stop and say so

## Verification
- `Rscript data-raw/vignette_bib.R` twice from a clean tree gives byte-identical `.bib` files.
- `tests/testthat/test-references.R` is green. Each new guard is shown red by hand.
- `grep -c 'not read' research/references.csv` is 0, and every work has a `copy` of "in the library".
- The five articles build against the installed branch, with no "(key?)" in the HTML.


## Owed at the end (reported, done after merge)

- [x] #8's references row in `research/public.md` is marked met in this branch (it moved from not met when the library item for Seber and Le Cren was filed)
- [x] Mend Chao (1987)'s pages in the group library (item `XCGGXSCQ`, `783` to `783-791`) and run `data-raw/vignette_bib.R` again, which then writes the range into `vignettes/removal.bib` and `vignettes/richness.bib`; the library is the owner's, so the owner says yes first

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
