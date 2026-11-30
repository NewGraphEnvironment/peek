# Findings — Backlog move 2: The references (#67)

## Issue context

**If we do it:** every citation in every model's article is checked against the page that says it, the six rows #18 left outside its two books get a verdict with a source, the `.bib` files are rewritten all or none, and a branch's alignment-check log never overwrites main's. **If we never do:** a row of the bar peek clears before it goes public (#8) cannot be met, and the two scripts keep their failure modes.

Move 2 of `planning/backlog.md`. Run `/planning-init <this issue>` once #14's pull request has merged (its article is one of the five read).

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 2, and places it nowhere in `planning/backlog.md`.

## Batch 2: the references

**Why here:** #60 is on #8's bar, and its first step reads every `.bib` that `data-raw/vignette_bib.R` writes, so #62 lands first in the same branch. #54 rides here because this move runs the alignment check after writing verdicts into its file.

**Touches:** `data-raw/vignette_bib.R`, `vignettes/*.bib`, `vignettes/*.Rmd` (citations only), `research/bayesian_alignment.md`, `data-raw/bayesian_alignment_check.R`, `data-raw/logs/bayesian_alignment/`

**At the gate:** how much of the statistics store each article's read takes; whether a claim the literature contradicts is fixed here or filed (#60 says filed).

| issue | title |
|---|---|
| #62 | vignette_bib.R leaves the .bib files half rewritten when Crossref refuses a request |
| #60 | Read every method's references and each article against the statistics literature |
| #54 | Alignment check log is named by date alone, so a branch run overwrites main's log |


### #62: vignette_bib.R leaves the .bib files half rewritten when Crossref refuses a request

**If we do it:** a run of `data-raw/vignette_bib.R` rewrites every article's `.bib` or none of them, and a title Crossref returns broken is mended by a rule written once. **If we never do:** a refused request partway leaves the earlier files rewritten and the later ones stale, which only `git status` shows, and each newly broken title is another line naming it in the script.

#### Problem

Two things met on #14's branch (2026-11-23):

- **The script writes each article's `.bib` as it goes.** On the second of two runs a minute apart Crossref answered 429 partway through, so some files were rewritten and the rest were not. Waiting and running again fixed it; nothing in the script says which files a failed run touched.
- **Crossref sets each `<scp>` tag on lines of its own,** whether it wraps a whole word ("environmental DNA presence") or a word's first letter ("( H ill numbers)"). The two cannot be told apart by shape: a rule that joined the second broke the first, and a narrower one would have joined one-letter symbols. The one title that comes back broken is now named in the script, as two authors already are.

#### Proposed Solution

- Fetch every entry first and write the files only once all have come back; retry a 429 after a wait, and stop with the files untouched if it persists.
- Keep the named fixes in one table in the script (key, field, from, to), with a test that each still matches what Crossref returns, so a fix that no longer applies is noticed.

Relates to #14, #9


### #60: Read every method's references and each article against the statistics literature

**If we do it:** every model's article and every method's citations are read against the literature they rest on before peek goes public, and the questions #18 left outside its two books get an answer with a page. **If we never do:** a row of the bar a release clears (#8, `research/public.md`) can never be met, and a claim no source supports can reach the public site.

#### Problem

The bar peek clears before it goes public includes a read of every method's references, and of each model's article, against the methods literature for detection and occupancy. That literature is now in knowledge's `statistics` store (NewGraphEnvironment/knowledge#216, closed 2026-11-17). No such read has been made.

#18's review of the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* left these to it:

- six rows of `research/bayesian_alignment.md` whose verdict is `outside the books`: `optimiser_code`, `gof_refit`, `gof_chat`, `bar_refuses`, `no_false_positive`, `visits_independent`;
- closure, by name, and counting species never seen (#14);
- the form of a penalty on an occupancy fit (#23, and #31 and #33 after it).

#### Proposed Solution

For each model with an article (occupancy, multi-scale occupancy, removal, activity overlap, and #14's once it merges):

1. Check each entry of `vignettes/<model>.bib` against the store, and each claim the article cites against the page that says it.
2. Query the store for the model's primary method papers, and name any the article should cite and does not.
3. Read the six rows and the three topics above against the store, and write each verdict, with its source and page, into `research/bayesian_alignment.md`.
4. A claim the literature contradicts becomes its own issue.

Done when every citation in the four articles (five with #14) has a checked page, and each row and topic above has a verdict citing a source in the store.

Relates to #8, #9, #14, #18, #23, NewGraphEnvironment/knowledge#216


### #54: Alignment check log is named by date alone, so a branch run overwrites main's log

**If we do it:** a branch can run `data-raw/bayesian_alignment_check.R` on any day without touching main's logs. **If we never do:** each branch run on a day main already logged overwrites main's tracked log, and only a `CLAUDE.md` rule (rename to `i<N>` before commit) stands between that and a lost record.

#### Problem

`data-raw/bayesian_alignment_check.R` names its log `data-raw/logs/bayesian_alignment/<date>_bayesian_alignment_check.txt`, by date alone. During #12 a branch run on 2026-11-22 wrote over the log main already had for that date; it was caught and renamed by hand to `20261122_i12_…`. The recovery scripts take the `i<N>` segment the log-naming convention asks for on a feature branch; this script does not.

#### Proposed Solution

Have the script add `i<N>` when run off the default branch (from the branch name's leading issue number), or refuse to write over a tracked file. Either one lets the `CLAUDE.md` rename rule go.

Relates to #12


## What exploration measured (2026-11-24, the M4 Max)

- Citing lines by article (literature keys only): occupancy 7, multi-scale 4, removal 9, overlap 8, richness 6: 34 lines, 19 distinct works. `guilleraarroita2010DesignOccupancy` is in the script's `literature` and cited by no article.
- Under `R/`: 13 `@references` blocks, 30 entries with a DOI, 21 distinct DOIs, about 22 lines of author-year prose. The README's method list cites about 6 more lines.
- The Zotero group library (4733734), read from `zotero.sqlite` read-only by DOI: 16 of the 19 works have a PDF. Not there: Morris et al. 2019 (`10.1002/sim.8086`), Kellner et al. 2023 (`10.1111/2041-210X.14123`), Taylor 2008 (`10.1016/j.csda.2007.11.003`). The library's keys differ from the articles' (`mackenzie_etal2002EstimatingSite` against `mackenzie2002EstimatingSite`).
- The MCP `zotero_*` tools answered "No items found" for all three and are not a route (the conventions repo's `/zotero-api`); the owner said to use the Zotero and lit-search skills.
- `recovery_code_digest()` (`R/recovery.R:303`) parses and deparses, so a comment moves nothing; no row of `data-raw/recovery_mutate.R` and no test names a file this move edits.
- The alignment check takes about 5 s a run on this machine.

## Phase 1 (2026-11-24)

### `data-raw/vignette_bib.R` (#62)

What Crossref returns today, one request a DOI (saved for the proofs below): `mackenzie2002EstimatingSite` has the author "Andrew Royle, J." and its title in capitals; `mackenzie2005DesigningOccupancy` has both authors in capitals, so the capitals rule writes "Mackenzie"; `hsieh2016INEXTPackage`'s title has `<scp>H</scp>` on a line of its own; `schmidt2013SiteOccupancy`'s has `<scp>DNA</scp>` the same way and reads right once the tags and line breaks go; `royle2004GeneralizedEstimators` has an author with two empty names. So `fixes` has three rows, and the old `sub("^Mackenzie, ", ...)` on every author of every entry is one of them.

- A real run on the working tree met a 429 from Crossref on its own (`peterson2004EvaluationMultipass: Crossref answered 429; asking again in 10 s (2 of 5)`), went on, and left `git diff --stat -- vignettes/` empty: the five files are byte for byte what `origin/main` has. 19 requests where the old script made 25, one for each entry of each file (first written here as 31, a number nobody counted).
- Refusals, in a clone, against the saved records, each run starting from five `.bib` files emptied to 10 bytes (2026-11-24T17:59:56Z):

| run | result | bytes after (multiscale, occupancy, overlap, removal, richness) |
|---|---|---|
| new script, request 8 answers 503 | stops | 10 10 10 10 10 |
| new script, request 8 answers 429 on every try | stops after 5 tries | 10 10 10 10 10 |
| new script, request 8 answers 429 twice, then answers | writes all five, equal to the committed files | 2281 2897 2421 3472 2412 |
| `origin/main`'s script, request 8 answers 429 | stops with `occupancy.bib` rewritten | 10 2897 10 10 10 |
| new script, a fix whose `from` Crossref does not return | stops in `fixed()` | 10 10 10 10 10 |
| new script, a fix naming a key no article cites | stops before any request | 10 10 10 10 10 |

`citation("peek")` fails under `pkgload::load_all()` unless the checkout's directory is named `peek` (it reads `dirname()` as the library), so the clone is `<scratch>/c/peek`. The first try, in a directory named `clone`, stopped every run at `bib_package("peek")` and proved nothing.

### The alignment check's log name (#54)

The working script run in the clone (2026-11-24T18:00:34Z), `origin/HEAD` set to `main`:

| state | what the script printed |
|---|---|
| detached HEAD | `no log written: HEAD is detached` |
| branch `nonumber` | `no log written: the branch nonumber is not main and its name starts with no issue number` |
| `main` | `log: data-raw/logs/bayesian_alignment/20261124_bayesian_alignment_check.txt` |
| branch `67-x` | `log: data-raw/logs/bayesian_alignment/20261124_i67_bayesian_alignment_check.txt` |

## The plan review (2026-11-24)

`review-plan.md` has every finding, the probe made of it and what was done. Two of its findings were
reproduced before anything was changed: a clone of a checkout on `67-…` has `origin/HEAD` on that branch,
and the check there printed `log: …/20261124_bayesian_alignment_check.txt`, main's name; and
`pdftotext -f -5 -l -5` on a 9-page paper prints all 469 lines of it with status 0.

## Phase 2 and 3: the read (2026-11-24)

### Pre-flight

- **The store.** `cred::crd_store_connect("statistics", source = "s3://fresh-bc/rag/")` into the session's
  scratch folder (cred 0.7.0, ragnar 0.4.0, duckdb 1.5.6): 32 documents, 11,182 chunks, md5
  `4e2d930649fb1c1d7257781370522fca`; a test query returned 10 rows, all `hybrid`. The only copy on this
  machine's disk before that was the four-document store of #18 in a knowledge worktree.
- **The PDFs.** 17 cited works are in the group library (4733734) with a PDF, found by DOI in a read-only
  query of `zotero.sqlite`; each one's offset is in `research/references_sources.csv` (file page = printed
  page + offset), read from the head and foot of its first pages. Hedger et al. (2013) is an accepted
  manuscript and Ridout and Linkie (2009) a preprint, each with its own page numbers.
- **Free copies of works not in the library** (Unpaywall and OpenAlex, 2026-11-24): Kellner et al. (2023),
  the published article from the authors' Zenodo deposit; Taylor (2008), the accepted manuscript from White
  Rose; Morris et al. (2019), the published text from Europe PMC's XML, since the publisher (403), Europe
  PMC's PDF render (403) and PMC (a bot page) each refused the PDF. Best and Fisher (1979), O'Brien et al.
  (2003) and Albert and Anderson (1984) are closed, and Seber (1982) is a book: not read.

### The readers

Occupancy's seven citing lines were read first, by this session, and fixed the row's shape. Three unnamed
`general-purpose` agents then read the rest in parallel, each from one brief (kept in the session's scratch
folder: what a row is, the verdicts, one contiguous quote from one page, edit nothing): removal with the
README (36 rows), overlap and richness (43), and multi-scale with the occupancy-side documentation, NEWS
and the `.bib` entries (46). They returned JSON lines, merged into the two CSVs by a scratch script that
refused a row whose anchor was not on its line or whose PDF page disagreed with its source's offset: 0
refusals.

`data-raw/references_check.R`, written without sight of the readers' own checks, held 74 of 75 library rows
on its first run over the first two readers' rows and 111 of 112 over all. The two it did not find were
quotes split by something set between their lines (a manuscript's margin line number; a line of estimator
hats), each now written as the run that is on the page.

### What the read found

135 rows: 83 `supports`, 32 `names the work`, 14 `supports in part`, 6 `not read`, none `does not say it`
or `contradicts` (`research/references.md`). Corrected here: two citations added (the name "use" to
MacKenzie and Royle 2005, p. 1108; sample coverage to Chao et al. 2014), three reference entries given an
author's suffix, and Chao (1987)'s pages in the `.bib`. Filed: #74 (four statements that say more than their
page), #73 (the bib from the library, split from move 2), NewGraphEnvironment/knowledge#274 (seven works).

One query of the store per model for primary method papers: Tyre et al. (2003), Royle and Nichols (2003),
Dorazio and Erickson (2018) and Rowcliffe et al. (2014) are in the store and cited by no article; none is
the source of a statement an article makes.

### Guards shown red

- `tests/testthat/test-references.R`, on a copy of the working tree (2026-11-24T18:30:46Z): a citation
  added to an article with no row (1 failure), a cited sentence reworded (1), a citation removed with its
  row left (2), a reference added to a function with no row (1); 149 expectations pass as it stands. Before
  the third reader's rows were merged it failed 8 ways, each a function whose references had no row yet.
- `data-raw/references_mutate.R`: 23 planted defects, 23 failed as expected; 20 of the check's 21 failures
  seen red, and the one that is not needs an edit to the alignment check and is read by hand.
- The alignment check's planted defects after the page reader moved (`d8cf6c9`): 103 of 104. The one case,
  "a model named that the package does not list", fails the same way at `origin/main` `4d14dbb` in a clone:
  it plants `multiscale`, which the package has listed since #11. With the case planting a name no model
  has, the run at `2bc2960` in a fresh clone ends `104 defects, 104 failed as expected; ALL AS EXPECTED`.

### The six rows and three topics, as far as the search went

Queries of the store (all rows `hybrid`), before the open decision on where their verdicts are written:
MacKenzie and Bailey (2004, p. 306) has the parametric bootstrap and c-hat, the statistic over its bootstrap
mean, as a variance inflation factor (`gof_refit`, `gof_chat`); MacKenzie et al. (2002, p. 2249) states no
false detection and independence among sites (`no_false_positive`; for `visits_independent` the paper says
it of sites, and of a site's visits only through the likelihood's product); Rota et al. (2009) and MacKenzie
and Royle (2005, p. 1108) bear on closure; Chao (1987) and Chao et al. (2014) on species never seen;
Hutchinson et al. (2015) on the penalty. For `optimiser_code` the search returned no detection paper, and
for `bar_refuses` the nearest source, Morris et al. (2019), is not in the store.

### After the corrections (2026-11-24)

- **The two changed articles, rendered from an install of `origin/main` and of the branch (`08081b1`) in
  scratch libraries, stripped to text and compared word by word.** Occupancy: 4,371 words against 4,375,
  one change, "(Rota" to "(MacKenzie and Royle 2005; Rota". Richness: 5,022 against 5,027, three changes:
  "method" to "methods", "(1987)," to "(1987) and Chao et al. (2014),", and the reference list's "783."
  to "783–91.". Nothing else differs.
- **The mutation row `keys-first`** (the citation reader returns only an article's first key), run by id in
  a clone at `08081b1`: `NOTICED`, `tests: references; 6 failed, 0 errors of 3`.
- **Both checks and the references runner at `1779463`**, each from a tree as committed: `PASS`, `PASS`,
  `23 defects, 23 failed as expected`.

## The branch review (2026-11-24)

### Round 1 (`review-round1.md`, at `56e2580`): 7 findings, all real, all fixed

1. **bug:** the `fixes` row for Chao (1987)'s pages could not stop the run. Its `to` ("783--791") holds its
   `from` ("783"), so a record Crossref had corrected would pass the containment test and be written
   "783--791--791". A row whose `to` holds its `from` now applies only to the whole field, and a field the
   record lacks is the empty string, which no row fits. Shown in a clone against altered records
   (2026-11-24T18:56:32Z): "783-791", "783-91" and no `page` each stop the run with five files untouched;
   today's record gives no diff.
2. **bug:** NEWS said every citation was read; six rows are `not read`. Reworded.
3. **fragile:** the test held one row per work per file while the prose said every citation. It now holds
   every citing line of an article and every reference entry to a row anchored on it (195 expectations),
   shown red on a copy (2026-11-24T19:01:51Z): a second sentence citing a work already cited, a citation of
   a new work, a second reference entry for a work the file already cites. The five sentences that said
   more now say what is held, and that a new author-and-year mention in prose is not noticed.
4. **fragile:** the runner's typed list of reasons missed "no PDF for". The reasons are now read from where
   they are written (the check's `reasons`, and every `stop(` of the page reader), with a case for a
   missing file and for a source with no `ends`: 25 defects, 21 of 22 failures seen red.
5. **fragile:** the runner called a tree clean when `git status` failed. It has the third state now.
6. **fragile:** the page reader merged stderr into the page's lines for a reason that did not hold
   (a page past the end exits 99, not 0). It reads stdout alone again.
7. **fragile:** "19 literature entries" counted distinct works; the files hold 25. Reworded.

Also cleared: seven `object_usage_linter` notes the shared reader brought (functions defined in a sourced
file), each marked where it is with its reason. `lint_package()` at `origin/main` has 50 lints and the
branch adds none.

The whole suite at `08081b1`, in a clone: `[ FAIL 0 | WARN 0 | SKIP 1 | PASS 3958 ]` (the skip is the
`goccu()` oracle's, as on main), 18 minutes.

### Round 2 (`review-round2.md`, at `5458472`): 8 findings, all fragile, 4 inside round 1's fixes

Each was real. The four inside a fix are the reason the review ends on an enumeration
(`review-enumeration.md`) and not on a quiet round.

1. **Inside a fix:** a second sentence ending as a cited one does (`[@key].`) passed as that sentence's row,
   because any row's anchor on the line was enough. An anchor must now be on exactly one line of its file.
2. **Inside a fix:** the four logs were of code the fix commit then changed. They are made again after the
   last fix, and the plan's box names both runners.
3. **Inside a fix:** the runner counted a comment as a call of `bad`. It reads the calls from the parse tree.
4. `as.integer()` cut "-299.9" and "306.7" to whole numbers and took `ends = -1`. The check reads them as
   text, with `ends` from 1 to 9; four cases plant them.
5. `research/public.md` and the write-up's status line still said every citation was read, and that all
   twelve rows have a page. Reworded to the record: 129 of 135 read, 11 of 12 with a page.
6. Two of the three tests call nothing under `R/`, so no mutation row can reach them; `research/recovery.md`
   now gives that reason.
7. **Inside a fix:** a reference entry was a `\doi{` line. Entries are now read from each `@references`
   block, with or without a DOI.
8. A key was a package's when the package was installed. It is one now when DESCRIPTION names it, and the
   literature keys are read from `literature` in the script that writes the `.bib`, whose DOIs the test
   holds to the record's.

Shown red on a copy (2026-11-24T19:25:06Z): the reviewer's three sentences, a reference entry with no DOI,
a key neither literature nor a package, a DOI changed in the sources; 263 expectations pass as it stands,
before and after. The references runner: 29 defects, 29 as expected, 21 of 22 failures seen red.

While the enumeration was written, one more stand-in was found and fixed: a `@references` tag with text on
its own line was skipped.

### Round 3 (`review-round3.md`, at `3e63835`): 5 findings, all inside or beside earlier fixes

Round 3 was asked for the mechanism and to audit the enumeration. Its answer is wider than the
enumeration's: a sentence never run over the things it names. It ran 23 such sentences and 7 guard sets;
10 sentences did not hold. Every one is fixed by cutting the sentence back, not by a new claim
(`review-enumeration.md`, "After round 3", has each row and what was done).

1. **bug:** `research/recovery.md` said no mutation row can reach two of the tests. One does: a reference
   entry reworded under `R/`. The row is added (`refs-entry`) and the paragraph corrected.
2. Copies of "every citation … read" and "each with its source" that rounds 1 and 2 fixed only where they
   were named. Found by the sentence, not the file, and reworded in each.
3. Six more quantified sentences the record does not bear out (a row "with the page that says it", the
   check holding "each page and quote", "its six rows name a section"). Each cut back to the record.
4. The tests hold a line and spoke of a sentence. They say line now, and list what a line cannot see.
5. The list of what no test sees was short. It names an article's prose and a change beside an anchor
   too, and the `.bib` entries have a test of their own, shown red (2026-11-24T19:58:51Z) with the 19
   rows removed and with one removed.

Also from its audit: the enumeration's count was 61, not 59; `log_name.R` has a third state where git does
not answer; the runner reads the reader's `stop()`s from the parse tree; the bib script and the test use
one rule for a package key (DESCRIPTION), and a stubbed run of the script still leaves the committed `.bib`
files as they are.

The whole suite at `3e63835`, in a clone: `[ FAIL 0 | WARN 0 | SKIP 1 | PASS 4069 ]`.

### Round 4 (`review-round4.md`, at `28bd5bd`): 5 findings, all fragile, all inside or beside round 3's fix

It ran the 27 quantified sentences round 3's fix added: 20 hold. Fixed: the references logs' README, which
was recorded as reworded and had not been; two places that listed two no-log states; the list of what the
test cannot see, now given as the cases met so far, with a key in a chunk's caption and the later lines of
a reference entry; the runner, which held a reader's `stop()` to its first string; the `.bib` test's
premise that a key is one text in every file, now tested; one clause of the research index. Both of its
plants go red (`review-enumeration.md`, "After round 4").

The review ended there, on the enumeration: four rounds, 25 findings, 3 bugs, all fixed.

### The final tree (2026-11-24)

At `addd6fa`, the last commit that changed code, each from a tree as committed: the whole suite in a clone,
`[ FAIL 0 | WARN 0 | SKIP 1 | PASS 4074 ]` (20:26Z to 20:45Z; the skip is the `goccu()` oracle's, as on
main); `data-raw/references_check.R` `PASS`, 125 of 125 rows of works in the library; `data-raw/references_mutate.R`
29 defects, 29 as expected; `data-raw/bayesian_alignment_check.R` `PASS`; `data-raw/bayesian_alignment_mutate.py`
104 defects, 104 as expected; the mutation rows `keys-first` and `refs-entry` noticed by id; `lint_package()`
50 lints, none not on `origin/main`; `pkgdown::check_pkgdown()` no problems. `origin/main` was still `4d14dbb`.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Every stubbed run of the bib script halted with `no package 'peek' was found` | Clone into a directory named `peek`: `citation()` under `load_all()` reads the parent directory as the library |
| The alignment check's planted-defects run ended 103 of 104 after the page reader moved | Run at `origin/main` in a clone first: the same case fails there, so it predates the branch. The case planted a model the package has since gained |
| Wiley's PDF, Europe PMC's PDF render and PMC each refused a scripted download of Morris et al. (2019) | Europe PMC's REST full text (`/webservices/rest/PMC6492164/fullTextXML`) gave the published text, without pages |
| A `sed` that put quote marks into a JSON-lines file broke its JSON | Rewrote the line through `json`, and edited the record with the `csv` module from then on |
| An edit to the references logs' README was recorded as made and had not landed | Every later edit asserts its new text is in the file after writing it |
