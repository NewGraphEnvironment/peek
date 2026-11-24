# Brief: read citations against the page that says it

You are checking citations in an R package's articles and function documentation against the
PDFs of the works they cite. This is a reading task with a strict output format. Another
session owns the repository: **edit nothing under `/Users/airvine/Projects/repo/peek`**, run
no script under its `data-raw/`, do not spawn subagents, and do not fetch anything from the
network. Write only the one output file your prompt names.

## What a row is

One row for each place a file attributes something to a published work: an `@key` in an
article (`vignettes/*.Rmd`), an author-year mention in roxygen prose (`#'` lines under `R/`),
an entry of a roxygen `@references` block, or an author-year mention in `README.md`. A
sentence citing two works is two rows. Citations of R packages by name only (`@peek`,
`@ggplot2`, `@iNEXT`, `@FSA`, `@overlap`, `@activity`) are not rows.

For each row decide **what the sentence attributes to the work** (the claim), then find the
page of the work that says it, and copy the words that say it.

## Output: JSON lines

One JSON object per line, written to the file your prompt names, with exactly these fields:

- `file`: path relative to the repo root, e.g. `vignettes/removal.Rmd`.
- `line`: the line number of the citation in that file as it is now.
- `anchor`: 5 to 12 consecutive words copied exactly from that line of the file (one line
  only, no line break), enough to find the sentence again. For an article include the `@key`
  if it fits.
- `work`: the library key from the table below, or the DOI if the work is not in the table.
- `claim`: one sentence, in your words: what the file says the work says or is.
- `pdf_page`: the page's index in the PDF file (1 is the first page of the file), or null.
- `page`: the page number **printed on that page** of the copy read, or null. For a preprint
  or accepted manuscript this is the manuscript's own page number; say so in `note`.
- `quote`: words copied exactly from that one page, 6 to 40 consecutive words, that carry the
  claim. Copy from `pdftotext -layout` output; join a word split by a line-end hyphen; keep the
  page's own spelling and symbols. One contiguous run of words from one column: do not stitch
  two places together and do not paraphrase. Where a claim rests on an equation or a table and
  no sentence says it, quote the nearest sentence that introduces it and say so in `note`.
- `verdict`: exactly one of
  - `supports`: the page says what the file attributes to the work;
  - `supports in part`: the page says some of it, or says it with a condition the file drops;
  - `names the work`: the file only names the work as the source of a model, method or
    software (for example "the multi-scale occupancy model [@nichols...]"), and the page quoted
    is where the work presents it;
  - `does not say it`: you searched the whole work and it does not say this;
  - `contradicts`: the work says otherwise;
  - `not read`: the work is not in the table below. Leave `pdf_page`, `page` and `quote` null.
- `note`: anything a reader of the row needs: what the page adds or limits, the searches you
  ran for a `does not say it`, a year, volume, page range, author list or DOI in a
  `@references` entry that differs from the PDF's own title page, a manuscript's page numbering.

A `@references` entry is a row whose claim is "the entry describes this work correctly":
check authors, year, title, journal, volume and pages against the PDF's first page, quote the
title line from the PDF, and give `supports` only if every part matches.

Be exact about what you could not find. A `does not say it` or `contradicts` is the most
useful row you can return, and a `supports` you did not read on the page is the worst. Do not
soften a claim to make it fit the page. Do not judge whether the package's own statistics are
right: only whether the cited work says what is attributed to it.

## Tools

- `python3 -I /private/tmp/claude-501/-Users-airvine-Projects-repo-peek/ba1070c9-a8d6-4104-8c36-214d1ce4a2bb/scratchpad/pg.py <attachment key> '<regex>' [context lines] [max hits]`
  greps one PDF page by page and prints the PDF page index of each hit.
- `pdftotext -layout -f N -l N <pdf> -` prints one page. The PDFs are at
  `~/Zotero/storage/<attachment key>/*.pdf`.
- Keep your own context small: search first, print single pages only when you need them.

## The works (Zotero group library; attachment key; what the copy is)

| work (library key) | attachment | copy; printed page of PDF page 1 |
|---|---|---|
| `mackenzie_etal2002EstimatingSite` | 8TT8AXZD | JSTOR copy: PDF page 1 is a cover sheet, PDF page 2 is p. 2248 |
| `mackenzie_bailey2004Assessingfit` | 5M8X6NS9 | PDF page 1 is p. 300 |
| `mackenzie_royle2005Designingoccupancy` | QW62XJQD | PDF page 1 is p. 1105 |
| `rota_etal2009Occupancyestimation` | P4KS984J | PDF page 1 is p. 1173 |
| `guillera-arroita_etal2010Designoccupancy` | ATCB9HUM | PDF page 1 is p. 131 |
| `nichols_etal2008Multiscaleoccupancy` | E6R574UX | PDF page 1 is p. 1321 |
| `schmidt_etal2013Siteoccupancy` | 6PFCCMIW | PDF page 1 is p. 646 |
| `royle2004Generalizedestimators` | 8H7KM25B | PDF page 1 is p. 375 |
| `dorazio_etal2005ImprovingRemovalBased` | CQ7AT4XQ | PDF page 1 is p. 1093 |
| `hedger_etal2013Improvingabundance` | CBBACKUJ | accepted manuscript, its own pages 1 to 39, not the journal's |
| `peterson_etal2004EvaluationMultipass` | 2SH4UNMW | PDF page 1 is p. 462 |
| `chao1987EstimatingPopulation` | XW6K2RC3 | PDF page 1 is p. 783 |
| `ridout_linkie2009Estimatingoverlap` | GMKGHHUM | authors' preprint, its own pages 1 to 23, not the journal's |
| `colwell_etal2012Modelsestimators` | 384559HH | PDF page 1 is p. 3 |
| `chao_etal2014Rarefactionextrapolation` | CKGRH4HW | PDF page 1 is p. 45 |
| `chao_jost2012Coveragebasedrarefaction` | KUWPKD3A | PDF page 1 is p. 2533 |
| `hsieh_etal2016iNEXTpackage` | 8PNCGED9 | PDF page 1 is p. 1451; pages after the article are its appendix |
| `hutchinson_etal2015Penalizedlikelihood` | VGUAM3GF | PDF page 1 is p. 949 |
| `gelman_etal2013Bayesiandata` | JP3BM8T9 | *Bayesian Data Analysis* 3rd ed.; printed page = PDF page index minus 10 |

Confirm the printed number on each page you quote from (its running head or foot); where the
PDF prints none on that page, work it out from the first page and say so in `note`.

Works cited by the files and **not** in this table (for example Morris et al. 2019, Kellner et
al. 2023, Taylor 2008, and any other you meet) get a `not read` row each, with the DOI as
`work` where the file gives one. Do not go looking for them.

## When you finish

Reply with only: the output file's path, the number of rows by verdict, and one line for each
row that is not `supports` or `names the work` (file, line, work, verdict, six words why).
