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


## What exploration measured (2026-11-24, m4)

- Citing lines by article (literature keys only): occupancy 7, multi-scale 4, removal 9, overlap 8, richness 6: 34 lines, 19 distinct works. `guilleraarroita2010DesignOccupancy` is in the script's `literature` and cited by no article.
- Under `R/`: 13 `@references` blocks, 30 entries with a DOI, 21 distinct DOIs, about 22 lines of author-year prose. The README's method list cites about 6 more lines.
- The Zotero group library (4733734), read from `zotero.sqlite` read-only by DOI: 16 of the 19 works have a PDF. Not there: Morris et al. 2019 (`10.1002/sim.8086`), Kellner et al. 2023 (`10.1111/2041-210X.14123`), Taylor 2008 (`10.1016/j.csda.2007.11.003`). The library's keys differ from the articles' (`mackenzie_etal2002EstimatingSite` against `mackenzie2002EstimatingSite`).
- The MCP `zotero_*` tools answered "No items found" for all three and are not a route (soul's `/zotero-api`); the owner said to use the Zotero and lit-search skills.
- `recovery_code_digest()` (`R/recovery.R:303`) parses and deparses, so a comment moves nothing; no row of `data-raw/recovery_mutate.R` and no test names a file this move edits.
- The alignment check takes about 5 s a run on this machine.

## Phase 1 (2026-11-24)

### `data-raw/vignette_bib.R` (#62)

What Crossref returns today, one request a DOI (saved for the proofs below): `mackenzie2002EstimatingSite` has the author "Andrew Royle, J." and its title in capitals; `mackenzie2005DesigningOccupancy` has both authors in capitals, so the capitals rule writes "Mackenzie"; `hsieh2016INEXTPackage`'s title has `<scp>H</scp>` on a line of its own; `schmidt2013SiteOccupancy`'s has `<scp>DNA</scp>` the same way and reads right once the tags and line breaks go; `royle2004GeneralizedEstimators` has an author with two empty names. So `fixes` has three rows, and the old `sub("^Mackenzie, ", ...)` on every author of every entry is one of them.

- A real run on the working tree met a 429 from Crossref on its own (`peterson2004EvaluationMultipass: Crossref answered 429; asking again in 10 s (2 of 5)`), went on, and left `git diff --stat -- vignettes/` empty: the five files are byte for byte what `origin/main` has. 19 requests where the old script made 31.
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

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Every stubbed run of the bib script halted with `no package 'peek' was found` | Clone into a directory named `peek`: `citation()` under `load_all()` reads the parent directory as the library |
