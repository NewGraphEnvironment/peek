# The citations, read against the page that says it

**Verified:** 2026-11-24, the rows of #74 2026-11-27, the works of #94 2026-11-29, the rows of #55 2026-12-01 · **Issues:** #60 (this read), #67 (the
move that made it), #62 (the `.bib` files it reads), #74 (four statements reworded to their
page), #94 (the library's PDFs read; Seber and Le Cren read in JSTOR's read-only view); what it leaves
open is three works with no PDF in the library (Seber and Le Cren 1967, and the two of #55); it is a row of #8's bar (`research/public.md`) · **Produced by:** `research/references.csv`,
one row per citation, and `research/references_sources.csv`, one row per work; the page and
quote of each row for a work in the group library held to its PDF by
`data-raw/references_check.R` (log `data-raw/logs/references/*_references_check.txt`); each
line of an article that cites a work by its key, each entry of a function's references and
each literature entry of a `.bib` held to a row by `tests/testthat/test-references.R`; the works searched for in knowledge's `statistics` store
(md5 `4e2d930649fb1c1d7257781370522fca`, 32 documents, 11,182 chunks) · **Status:** read
complete: 25 of 28 works are in the library with a PDF and their rows are held to a page; Seber
and Le Cren (1967, one row) is in it as an item with a note, since JSTOR gives no PDF without a
subscription and it was read in its read-only view; and the two works of #55 (four rows) are in
it as items with a note holding the abstract each was read from, since neither PDF could be had; no row is `not read`. What the literature says of the six rows #18
left outside its two books, and of its three topics, is here; one of the nine has no source.

## In brief

The five model articles, the function documentation and the README attribute something
to a published work in 118 places, and the five `.bib` files hold 20 distinct literature
entries (26 in all, the same text wherever a work is in more than one file): 138 rows. The rows #18 left outside its two books add 12 more, 150 in all. No cited work
contradicts what is attributed to it, and none fails to say it. 140 rows are supported or
only name the work as the source of a method and 10 are supported in part; none is unread. The four rows of #55 (2026-12-01) are read from the abstracts the library's notes hold, since neither work's PDF could be had, and the first release's NEWS, which cites no work, took its three rows with it. Five rows of the 14 the read found supported in part were reworded to their page by #74.

What the read changed, in #67's pull request:

- **Two citations added.** The occupancy article gave the name "use", for what an estimate
  measures when closure is broken, to Rota et al. (2009), who define the quantity and do not
  name it; the name is MacKenzie and Royle's (2005, p. 1108), now cited beside it. The
  richness article gave both of its estimates to Chao (1987); the estimate of how complete a
  survey is comes from Chao et al. (2014), now cited beside it.
- **Three reference entries corrected.** Two authors' "Jr" was missing from the entries for
  Rota et al. (2009) and Nichols et al. (2008) in three files under `R/`.
- **One `.bib` entry corrected.** Crossref gave Chao (1987) its first page alone, and #67
  corrected the entry to 783-791 by a row of `fixes` in the script. The script no longer asks
  Crossref and has no `fixes`: it writes what the group library holds, and at #94 the library's
  item was set to 783-791, as the paper's head prints it.

What it filed:

- **Four statements said more than their page** (#74): pooling places makes two species look
  more alike "than they are at any one place", where the paper's result is about the average;
  capture that falls by pass is "the commonest way" data break the removal model, where the
  paper ranks it against nothing; the removal fit on one site is Seber's estimator "through
  its restatement in Hedger et al.", who restate it for three passes only; and the condition
  under which Chao's lower bound is close to the truth, which Chao (1987) does not state in
  those terms. #74 reworded the first three to what their page says, and the fourth to say
  the condition is peek's own reading, which the richness article measures; their five rows
  now read `supports`. Seber (1982), which was not read, went with its sentence, and Seber
  and Le Cren (1967), to whom Hedger et al. credit the method, is named in its place.
- **Seven works the library did not hold** (NewGraphEnvironment/knowledge#274), read at #94: six are now in it with a PDF and their rows are held to a page; the seventh, Seber and Le Cren (1967), is not, and was read in JSTOR's read-only view.

## How the read was made

Each place a file attributes something to a work is one row: an `@key` in an article, an
author and year in a function's documentation, an entry of a `@references` block or of a
`.bib` file, an author and year in the README or NEWS. The row says what the sentence
attributes to the work, the printed page of the copy read, words copied from that page that
carry it, and a verdict:

| verdict | meaning | rows |
|---|---|---:|
| `supports` | the page says what the file attributes to the work | 108 |
| `names the work` | the file names the work as the source of a model, a method or software, and the page is where the work presents it | 32 |
| `supports in part` | the page says some of it, or the copy read cannot show the rest | 9 |
| `does not say it` | the whole work was searched and does not say it | 0 |
| `contradicts` | the work says otherwise | 0 |
| `not read` | no copy of the work could be had | 0 |

A reference entry is a row whose claim is that the entry describes the work, one row for
each distinct `.bib` entry and one for each entry of a function's references: its authors,
year, title, journal, volume and pages against the PDF's first page. A citation of an R
package by its own `citation()` is not a row.

Three readers, each a separate session given one brief and the PDFs, read the rows of the
multi-scale, removal, overlap and richness articles and of the documentation; the occupancy
article was read first, by the session that wrote the brief, to fix the row's shape. Every
anchor they returned, and every quote from a work in the library, was then held by a check and
a test they did not write; two quotes were first cut to the run of words that is on the page,
where a margin number or a line of symbols sat between their lines. With the
rows of the last section, and the works filed since (#94), 148 of 148 rows for works in the library are on the page they name.

## The works

The record names 26 works: the 24 that the articles and documentation cite, and two more
that the last section reads (Tyre et al. 2003 and Hutchinson et al. 2015). 25 are in the
Zotero group library with a PDF, and their rows are held to a page. Of those copies, 21 are
the version of record; Hedger et al. (2013) and Taylor (2008) are accepted
manuscripts and Ridout and Linkie (2009) the authors' preprint, so their pages are the
manuscript's own. Hedger's and Ridout's reference entries could be checked for authors and title
only; Taylor's manuscript has a cover sheet that gives the published citation, so its entry was
checked in full;
*Bayesian Data Analysis* is the authors' electronic edition.

One work has no PDF in the library: Seber and Le Cren (1967), named since #74 where Seber (1982), a
book, was. The library holds it as an item (DXCZR37X) with a note of how it was read. It has one row, in the function documentation of `pk_fit_removal()`, and no article
cites it. It was read in full (13 pages) in JSTOR's read-only view, from screenshots, on
2026-11-29: JSTOR does not give a PDF without a subscription, and nothing was downloaded by
script. The row carries the page and quote read, and nothing here can read them again.

Until #94 six more were outside the library: Morris et al. (2019), Kellner et al. (2023) and
Taylor (2008) were read from copies fetched for this read (Europe PMC's full text, the authors'
deposit and the author's accepted manuscript), and Best and Fisher (1979), O'Brien et al.
(2003) and Albert and Anderson (1984) were not read. knowledge#274 filed them in the library on
2026-11-26; their rows were then read against its PDFs. Morris et al.'s five rows that named a
section now name a page (2081 and 2096).

## The rows supported in part

Nine rows, of two kinds.

- **Six are limits of the copy read.** The preprint and the accepted manuscript print no
  journal, volume or pages, and the electronic edition of the book prints no publisher or
  year, so an entry's details could not be checked against them.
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
al. (2010) is cited by `pk_diag_boundary()` for estimates at a boundary, and since #94 by the
occupancy article too, where it describes when a boundary estimate is likely (p. 133).

## What the literature says of the rows outside the two books

`research/bayesian_alignment.md` reads the pattern against *Statistical Rethinking* and *Bayesian
Data Analysis*. Six of its rows had the verdict `outside the books` when this was read, and it
left three topics to the detection literature. Each was searched for in the store and read on
its page. Since #83 two of the six, `no_false_positive` and `bar_refuses`, are read in that file
on pages of the books themselves, the first as `differs` and the second as `aligned`; the other
four keep the verdict. The
verdicts stay in that file, since they are about the two books; what the
literature says is here, where the check that holds a paper's page can hold it. The last
column reads the row the way that file reads a book: `aligned` where peek does what the page
says, `differs` where it does not, `differs by design` where the difference was chosen.

| row or topic | what the literature says | source | reading |
|---|---|---|---|
| `gof_refit` | Each simulated survey is fitted again before its statistic is taken: the parametric bootstrap as MacKenzie and Bailey give it, step by step. | MacKenzie and Bailey (2004), p. 306 | aligned |
| `gof_chat` | c-hat is the observed statistic over the mean of the simulated ones, and the paper uses it to widen standard errors and adjust model selection. peek prints it and uses it for nothing. | MacKenzie and Bailey (2004), p. 306 | differs |
| `no_false_positive` | The model assumes it, in the paper's own words. | MacKenzie et al. (2002), p. 2249 | aligned |
| `visits_independent` | Repeat surveys of a site must be independent of one another. MacKenzie et al. (2002) say it of sites, and of a site's visits only through the likelihood's product; Tyre et al. say it of the visits, and Rota et al. that it is hard to assure for surveys in quick succession. | Tyre et al. (2003), p. 1799; Rota et al. (2009), p. 1174 | aligned |
| `optimiser_code` | No work in the store treats an optimiser's own code, or says that a code of 0 is not enough. The nearest is a report of a likelihood that failed to converge where a species was at every site. | Tyre et al. (2003), p. 1796 | no source in the store |
| `bar_refuses` | No work in the store sets such a rule. Morris et al., read outside it, ask for a simulation's protocol to be written before its code, so that favourable results are not chosen afterwards: the reason peek fixes a design's rule and its limits before a run. | Morris et al. (2019), "Future directions" | aligned, on a source outside the store |
| closure | Occupancy estimates are sensitive to a broken closure assumption and run high; where occupancy changes at random between surveys the estimate is to be read as use. peek measures the first on its closure design and names the second. | Rota et al. (2009), p. 1179; MacKenzie and Royle (2005), p. 1108 | aligned |
| species never seen | The estimator peek wraps is a lower bound on the number never seen, from those seen once and twice. The paper derives it for animals in a closed population; Colwell et al. (2012) give the form for sampling units. | Chao (1987), p. 787 | aligned |
| the form of a penalty | A penalty is added to the likelihood to encode which parameter values are undesirable; the paper introduces two for occupancy, with analogues in ridge regression and Bayesian approaches, and compares a third from earlier work. peek stays maximum likelihood (owner, 2026-11-16) and measured all three as checks (`research/recovery_penalised.md`). | Hutchinson et al. (2015), p. 949 | differs by design |

Two of the nine have no source in the store. `optimiser_code` has none anywhere we read: the
rule that a code of 0 is not enough is peek's own, from its measurement that a fit can stop at
an occupancy of 1 with a code of 0 (`research/recovery_search.md`). `bar_refuses` rests on Morris et al.
(2019, p. 2096), who are in the library and not in the statistics store.

One of the three topics is in the two books after all. The read of richness (#80) found that
*Bayesian Data Analysis* sets the number of species never seen as an exercise, with a model of
the species' rates: `research/bayesian_alignment_richness.md` reads it, in its row
`unseen_counted`. The topic's row above stays as it is, since it says what the literature the
estimator comes from says.

## What this does not show

- That the statistics are right. The read asks whether a cited work says what is attributed
  to it, not whether peek's own claims hold; those are measured in the `research/recovery_<model>.md` files.
- Statements with no citation. They were not searched for in the store (owner, 2026-11-24).
- A citation the test does not find, or a change it does not see. It finds a citation by a
  key the package's reader returns from an article, in its prose and, since #76, in a chunk's
  strings as the comment above `cited_keys()` defines them, by an entry of a function's
  references and by an entry of a `.bib`, and holds a row to the one line its anchor is on. A
  work named by author and year has no key, the reader does not return every key in a chunk
  (that comment lists what it reads), and a sentence reworded beside its anchor leaves its row
  as it was. The test's header lists the
  cases the review planted; such a row is read again, or added, by hand.
- That a verdict is right. The check holds a quote to its page; whether the quote carries the
  claim rests on whoever reads the row.
