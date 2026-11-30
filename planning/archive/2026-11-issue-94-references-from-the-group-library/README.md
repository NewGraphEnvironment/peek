## Outcome

The articles' references are written from the Zotero group library, and every citation the package makes is read against the work's own copy. `data-raw/vignette_bib.R` reads each work through the Web API by the library item `research/references_sources.csv` names (`item`), and stops by name on an unknown key, a work with no item, another work's item or a DOI that differs; Crossref, `literature` and `fixes` are gone, and the articles' keys are the library's. Six of the seven works knowledge had not filed (Morris, Kellner, Taylor, Best and Fisher, O'Brien, Albert and Anderson) were read against their PDFs; the seventh, Seber and Le Cren (1967), has no PDF, and was read in full in JSTOR's read-only view (the owner's screenshots, no download) and filed in the library as an item with a note, which the bar of #8 now accepts in place of a PDF (owner, 2026-11-29). That read found the sentence in `?pk_fit_removal` said more than the paper (the credit for the formula is Nees et al.'s, p. 643; nothing says Zippin treats the number of fish as a whole number), so it was reworded to the variance of the two-catch estimate (p. 632). The occupancy article cites Guillera-Arroita et al. (2010) for when a boundary estimate is likely (p. 133). What was learned: the library's own item fields settle names (`O'Connell, Jr.`) but not everything Crossref's fixes mended: Chao (1987)'s pages are the first page alone in the library, so the entries print `783` until the item is mended.

## Measurement

149 rows of the record, none `not read`; 148 held to a page and a quote of a PDF in the library by `data-raw/references_check.R` (it was 129 of 135 read at #67); verdicts 107 supports, 32 names the work, 10 supports in part, none contradicts. 29 of 29 planted defects of the check fail as expected (one case, the not-read verdict, had to be planted by the source's copy since no row is `not read`). O'Brien et al. (2003) gives a 30-minute window and does not say it is common, so the row is `supports in part` and the sentence in `pk_events_group()` stays for the owner. The recovery digests did not move: the one change under `R/` is a roxygen sentence.

## Evidence

`data-raw/logs/references/20261130_i94_*`

## Owed

- Mend Chao (1987)'s pages in the group library (item `XCGGXSCQ`, `783` to `783-791`) and run `data-raw/vignette_bib.R` again, which then writes the range into `vignettes/removal.bib` and `vignettes/richness.bib`; the library is the owner's, so the owner says yes first

Closed by: the pull request for branch 94-backlog-move-9-the-references-from-the-g
