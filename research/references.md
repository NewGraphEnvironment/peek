# Every citation, read against the page that says it

**Verified:** 2026-11-24 · **Issues:** #60 (this read), #67 (the move that made it), #62 (the
`.bib` files it reads); what it leaves open is #74, #73 and NewGraphEnvironment/knowledge#274;
it is a row of #8's bar (`research/public.md`) · **Produced by:** `research/references.csv`,
one row per citation, and `research/references_sources.csv`, one row per work; every page and
quote held to its PDF by `data-raw/references_check.R` (log
`data-raw/logs/references/*_references_check.txt`), every citation held to a row by
`tests/testthat/test-references.R`; the works searched for in knowledge's `statistics` store
(md5 `4e2d930649fb1c1d7257781370522fca`, 32 documents, 11,182 chunks) · **Status:** read
complete for the works the library holds; three works were read from copies outside it and
four are not read, so #8's row is not met yet.

## In brief

The five model articles, the function documentation, the README and NEWS attribute something
to a published work in 116 places, and the five `.bib` files hold 19 literature entries: 135
rows. No cited work contradicts what is attributed to it, and none fails to say it. 115 rows
are supported or only name the work as the source of a method, 14 are supported in part, and
6 could not be read.

What the read changed, in #67's pull request:

- **Two citations added.** The occupancy article gave the name "use", for what an estimate
  measures when closure is broken, to Rota et al. (2009), who define the quantity and do not
  name it; the name is MacKenzie and Royle's (2005, p. 1108), now cited beside it. The
  richness article gave both of its estimates to Chao (1987); the estimate of how complete a
  survey is comes from Chao et al. (2014), now cited beside it.
- **Three reference entries corrected.** Two authors' "Jr" was missing from the entries for
  Rota et al. (2009) and Nichols et al. (2008) in three files under `R/`.
- **One `.bib` entry corrected.** Crossref gives Chao (1987) its first page alone; the entry
  now has 783-791, by a row of `fixes` in `data-raw/vignette_bib.R`.

What it filed:

- **Four statements say more than their page** (#74): pooling places makes two species look
  more alike "than they are at any one place", where the paper's result is about the average;
  capture that falls by pass is "the commonest way" data break the removal model, where the
  paper ranks it against nothing; the removal fit on one site is Seber's estimator "through
  its restatement in Hedger et al.", who restate it for three passes only; and the condition
  under which Chao's lower bound is close to the truth, which Chao (1987) does not state in
  those terms. Each is left as it was written, with its row `supports in part`.
- **Seven works the library does not hold** (NewGraphEnvironment/knowledge#274).

## How the read was made

Each place a file attributes something to a work is one row: an `@key` in an article, an
author and year in a function's documentation, an entry of a `@references` block or of a
`.bib` file, an author and year in the README or NEWS. The row says what the sentence
attributes to the work, the printed page of the copy read, words copied from that page that
carry it, and a verdict:

| verdict | meaning | rows |
|---|---|---:|
| `supports` | the page says what the file attributes to the work | 83 |
| `names the work` | the file names the work as the source of a model, a method or software, and the page is where the work presents it | 32 |
| `supports in part` | the page says some of it, or the copy read cannot show the rest | 14 |
| `does not say it` | the whole work was searched and does not say it | 0 |
| `contradicts` | the work says otherwise | 0 |
| `not read` | no copy of the work could be had | 6 |

A reference entry is a row whose claim is that the entry describes the work: its authors,
year, title, journal, volume and pages against the PDF's first page. A citation of an R
package by its own `citation()` is not a row.

Three readers, each a separate session given one brief and the PDFs, read the rows of the
multi-scale, removal, overlap and richness articles and of the documentation; the occupancy
article was read first, by the session that wrote the brief, to fix the row's shape. Every
quote and every anchor they returned was then held by a check they did not write: 114 of 114
rows for works in the library are on the page they name.

## The works

24 works are cited. 17 are in the Zotero group library with a PDF, and their rows are held to
a page. Of those copies, 14 are the version of record; Hedger et al. (2013) is the accepted
manuscript and Ridout and Linkie (2009) the authors' preprint, so their pages are the
manuscript's own and their reference entries could be checked for authors and title only;
*Bayesian Data Analysis* is the authors' electronic edition.

Three works are not in the library and were read from copies fetched for this read, which no
check here can read again (15 rows):

- Morris, White and Crowther (2019), from Europe PMC's full text of the published article. It
  has no pages, so its five rows name a section. The publisher and PubMed Central both
  refused a scripted download of the PDF.
- Kellner et al. (2023), from the authors' deposit of the published article.
- Taylor (2008), from the author's accepted manuscript.

Four works are not read: no free copy was found for Best and Fisher (1979), O'Brien et al.
(2003) or Albert and Anderson (1984), and Seber (1982) is a book. Their six rows are in the
function documentation; no article cites them.

## The rows supported in part

Fourteen rows, of three kinds.

- **Six are limits of the copy read.** The preprint and the accepted manuscript print no
  journal, volume or pages, and the electronic edition of the book prints no publisher or
  year, so an entry's details could not be checked against them.
- **Five are the four statements of #74.**
- **Three are sound and stay as they are.** Rota et al. (2009) define the quantity the
  occupancy article calls use, and the name now has its own citation. Chao et al. (2014)
  define sample coverage in words for individuals and give the form for sampling units as a
  formula in their Table 2 (p. 56), which the richness article and `pk_sim_richness()` put in
  words.

## Papers an article does not cite

One query of the store for each model's primary method papers, each returning rows by the
`hybrid` search. Four works in the store bear on a model and are cited by no article:

- Tyre et al. (2003), the same model as MacKenzie et al. (2002), published independently.
- Royle and Nichols (2003), detection that differs among sites because abundance does.
- Dorazio and Erickson (2018), the multi-scale model for environmental DNA as a package.
- Rowcliffe et al. (2014), activity level from the same detection times as activity overlap.

None is the source of a statement an article makes, so none was added. Guillera-Arroita et
al. (2010) is cited by `pk_diag_boundary()` for estimates at a boundary and not by the
occupancy article, which describes a boundary estimate without a citation.

## What this does not show

- That the statistics are right. The read asks whether a cited work says what is attributed
  to it, not whether peek's own claims hold; those are measured in `research/recovery.md`.
- Statements with no citation. They were not searched for in the store (owner, 2026-11-24).
- That a verdict is right. The check holds a quote to its page; whether the quote carries the
  claim rests on whoever reads the row.
- The six rows #18 left outside its two books, closure, species never seen and the form of a
  penalty: where their verdicts are written is an open decision of #67.
