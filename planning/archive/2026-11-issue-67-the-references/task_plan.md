# Task: Backlog move 2: The references (#67)

Carries #62, #60 and #54 in one pull request. Branch `67-backlog-move-2-the-references-waiting` from `origin/main` `4d14dbb`.

## Context

peek's bar for going public (#8, `research/public.md`) has a row no work has started: every method's references and each model article read against the statistics literature. #60 is that read. It reads every `.bib` that `data-raw/vignette_bib.R` writes, and that script leaves the files half rewritten when Crossref refuses a request (#62), so #62 lands first. The move ends by running the alignment check, whose log is named by date alone and overwrites main's on a branch (#54). #14's pull request (#72) merged on 2026-11-24, so all five articles are on main.

What exploration measured (2026-11-24, the M4 Max):

- The five articles cite the literature on 34 lines, 19 distinct works. Function documentation under `R/` carries 13 `@references` blocks, 30 entries, 21 distinct DOIs, and the README about 6 more lines.
- 16 of the 19 works are in the Zotero group library with a PDF (read-only query of `zotero.sqlite` by DOI). Morris et al. 2019, Kellner et al. 2023 and Taylor 2008 are not.
- `recovery_code_digest()` parses and deparses, so a comment does not move it: a fix to a roxygen reference costs no logged run and no mutation table. `data-raw/recovery_mutate.R` names 26 files under `R/`, and no row's text holds a `#'` line; no test reads documentation, an article, a `.bib` or the README (reworded after the plan review).
- `data-raw/bayesian_alignment_check.R` fails on any page citation that is not one of its two books, pins the count of quotes (27) and pages (124), and is held by 104 planted defects in `data-raw/bayesian_alignment_mutate.py` (first written here as 36; the plan review counted). Writing a paper's page into `research/bayesian_alignment.md` therefore means teaching the check that paper.
- The store is read with `cred::crd_search()` (cred 0.7.0, ragnar 0.4.0 installed); knowledge's main checkout has no `data/rag/`, a worktree does. knowledge#223 (Hedger et al. 2013 into the store) closed 2026-11-21.

## Decided at the gate

By the owner, 2026-11-24, by question:

1. **`vignette_bib.R` stays on Crossref, hardened as #62 says.** Citation keys in the articles do not change. The switch to the group library that the script's header promises is filed as its own issue, split from move 2.
2. **The read is of cited claims**, as #60 is written: each citing line against the page that says it, and one store query per model for primary method papers the article does not cite. Uncited statistical statements are not searched.
3. **Works not in the library are read now and filed in knowledge.** A knowledge issue asks for them in `statistics/detection`; each is read here from a free copy of the version of record where one exists. A work with no free copy is recorded as not read, its lines listed, and #60 stays open on it.
4. **A wrong or missing citation is corrected here; a statement of substance the literature contradicts becomes its own issue** and the text is left as it is.

Decided in the plan (scope, say "articles only" at this gate to cut it):

5. **"Every method's references" includes the `@references` blocks under `R/` and the README's method list**, read at the same depth and recorded in the same table. They cite the same works, and #8's row names them. A fix there is a comment or prose edit, with `devtools::document()`.

Decided in the plan, as mechanism:

6. **One pull request.** No file under `R/` changes outside comments, so there is no logged run and no mutation table; the store, the PDFs and the page reader are set up once for all three issues.
7. **The record is `research/references.csv`** (one row per citing line: where it is, the words it is anchored to, the key, the page, a quote where a passage decides it, a verdict from a fixed set) **read by `research/references.md`**, which says how the read was made, what it found, what was changed and what is filed.
8. **`data-raw/references_check.R` holds the record**: every key each article and each `@references` block cites has a row and no row names a citation that is gone; each anchor is still in its file; each page exists in the PDF with its printed number; each quote is on its page; the works read from outside the library are a named list that cannot grow unseen. Its log goes to `data-raw/logs/references/`, named as #54 names logs.
9. **The page reader is written once.** The functions that read a printed page from a PDF move out of the alignment check into `data-raw/pages_read.R`, sourced by both checks. The planted-defects run is made again to show the alignment check still fails all 36.
10. **A row's verdict cell stays `outside the books`**, which is still true. A new section of `research/bayesian_alignment.md`, "Outside the two books: the detection literature", gives each of the six rows and the three topics (closure, species never seen, the form of a penalty) what the literature says, with its source and page and a literature verdict. The check gains the papers as sources and fails unless that section names exactly those rows, each with a page it can read. #64 consolidates the file in move 4.
11. **A row or topic no source in the store reaches is written as that**, with the queries run, and named in the report. It is given no source it does not have.
12. **The alignment log**: `i<N>` after the date on a branch named `<N>-…`, no segment on the default branch, and anywhere else (a detached HEAD, a branch with no number) the script writes no log and says why.
13. **knowledge is public**, so its issue names the works and what they are for, and no private repository.

Changed after the plan review (2026-11-24, `review-plan.md`), as mechanism:

14. **The log's name is written once**, in `data-raw/log_name.R`, for both checks, and reads the issue number before the default branch: a clone of a checkout on a feature branch has `origin/HEAD` on that branch.
15. **The page reader does more than move.** A source says how many lines at each end of a page hold its number (`ends`), or that its copy prints none (`folio = FALSE`); a page is read again in reading order for two columns; a page index outside the file stops the read. The two books give none of these, so the alignment check reads them as before.
16. **The record is two files and its check is two halves.** `research/references_sources.csv` holds each work once (its library key, the articles' key, DOI, attachment, offset, what the copy is). `tests/testthat/test-references.R` holds what needs no PDF, on every run of the tests: every cited key and every DOI in a `@references` block has a row, and every anchor is in its file. `data-raw/references_check.R` holds the pages and quotes.
17. **The verdicts are a fixed set:** `supports`, `supports in part`, `names the work`, `does not say it`, `contradicts`, `not read`. Every row for a work in the library has a page and a quote. Package keys are not rows.
18. **A work outside the library is a source with no attachment**, so the list cannot grow unseen; its page and quote are recorded and held by nothing.
19. **`NEWS.md`'s attributions and each `.bib` entry join the read** (#60's step 1, and decision 5).
20. **#8's row is met when no row of the record is `not read` and no work is outside the library.** Until then the pull request relates to #60 and does not close it, and the backlog's state cell says what is owed.
21. **The planted-defects runner's one stale case is repaired here.** "A model named that the package does not list" planted `multiscale`, which the package has listed since #11; it fails the same way at `origin/main` `4d14dbb`.

By the owner, 2026-11-24, in chat, after the branch review (asked 2026-11-24 when the plan review raised it):

22. **The literature verdicts for the six `outside the books` rows and the three topics live in the references record** (`research/references.md` and `research/references.csv`), held by the references check, with a pointer from `research/bayesian_alignment.md`. The alignment check's logic and its 104 cases stay as they are. This replaces decision 10, and departs from #60's wording, which names the alignment file; #60's body says so. Not taken: teaching the alignment check journal papers (the review counted 11 places that misread one), and splitting the rows into their own issue.

## Phase 1: The two scripts (#62, #54)

- [x] `data-raw/vignette_bib.R`: read every article's keys and stop on an unknown one before any request; fetch each DOI once; retry a 429 after the wait Crossref names, a bounded number of times; build every entry in memory and write the five files only when all have come back.
- [x] The named fixes in one table (key, field, from, to), each applied by an exact match, with a stop naming any fix whose `from` Crossref no longer returns. The general rules (capitals, an author with empty names) stay rules.
- [x] Shown: a run on a clean tree leaves `git diff vignettes/*.bib` empty. Shown red in a clone: a copy whose fetch refuses the Nth request leaves no file changed, where the script at `origin/main` under the same refusal rewrites some; a fix with a `from` that does not match stops the run.
- [x] `data-raw/bayesian_alignment_check.R`: the log's name by decision 12. Shown on the branch (the file carries `i67`), on a detached worktree (no log, with the reason) and by the default branch's rule read from a clone on `main`.
- [x] `data-raw/logs/bayesian_alignment/README.md` says the new rule; the rename sentence leaves `CLAUDE.md` ("What peek#12 added").

## Phase 2: The record and its check, on one article first

- [x] Pre-flight into `findings.md`: the store pulled from the bucket by `cred` (expected: 32 documents, 11,182 chunks, knowledge#223), with its md5; a test query whose every row is `hybrid`; the attachment key and printed-page offset of each of the 16 works; every DOI in `R/` and the README looked up in the library the same way; a free copy of the version of record sought for each work not in it.
- [x] `data-raw/pages_read.R` (decision 9); the alignment check sources it; the check passes and `data-raw/bayesian_alignment_mutate.py` is run again on the committed tree, writing outside the tree, its last line `104 defects, 104 failed as expected`, its log kept as `…_i67_…_planted-defects-pages-read.txt`.
- [x] Read `vignettes/occupancy.Rmd`'s 7 citing lines against their pages; write their rows and `research/references.md`'s first section.
- [x] `data-raw/references_check.R` and `tests/testthat/test-references.R` (decisions 8 and 16) on those rows, with `data-raw/logs/references/README.md`. Each failure the check can report is shown red once by a planted defect on a copy of the record, a wrong offset among them, logged beside its passing run; the test is shown red by a citation with no row and by an anchor that is gone.
- [x] `data-raw/log_name.R` (decision 14), with the clone case shown.

## Phase 3: The read

- [x] The other four articles: multi-scale occupancy (4 lines), removal (9), activity overlap (8), richness (6).
- [x] The `@references` blocks and the author-year prose of the 13 files under `R/`, the README's method list, `NEWS.md`'s attributions, and each literature entry of the five `.bib` files against its PDF's title page.
- [x] One store query per model for its primary method papers; any the article should cite and does not is named in `research/references.md`.
- [x] The works not in the library, each from its free copy or recorded as not read.
- [x] The knowledge issue, filed (decisions 3 and 13); the split issue for the bib from the library, filed naming move 2 and placed nowhere in `planning/backlog.md`; `data-raw/vignette_bib.R`'s header says the literature is filed and names that issue.

## Phase 4: The six rows and three topics

Rewritten 2026-11-24 for decision 22, which replaced decision 10: the alignment check is not taught papers, and its fixture, its planted defects, `n_quotes` and `n_pages` stand as they were.

- [x] Query the store for `optimiser_code`, `gof_refit`, `gof_chat`, `bar_refuses`, `no_false_positive`, `visits_independent`, closure, species never seen and the form of a penalty; read each page found in its PDF.
- [x] A section of `research/references.md` with each row and topic, what the literature says, its source and page, and a reading; 12 rows in `research/references.csv`, anchored to that section; Tyre et al. (2003) and Hutchinson et al. (2015) join the sources.
- [x] `research/bayesian_alignment.md` points at it in the two sentences that sent these rows to #8, with no page citation, so the alignment check's counts stand.
- [x] Two of the nine have no source in the store (decision 11): `optimiser_code`, and `bar_refuses`, which rests on Morris et al. (2019), outside the library.
- [x] Both checks and the references runner on the committed tree (`1779463`); logs committed.

## Phase 5: What the read changes

- [x] Each wrong or missing citation corrected in its article, roxygen block or the README; new keys added to `literature`; `Rscript data-raw/vignette_bib.R`; `devtools::document()`; a documentation fix keeps its line count where it can; the alignment check's cited lines are renumbered where one moved them, and the `file:line` citations in `research/bayesian_alignment.md`'s prose, which no check holds, are read again by hand for each file edited.
- [x] Each changed article rendered before and after from an install of the branch in a scratch library, stripped to text and diffed: only the citations differ.
- [x] Each statement the literature contradicts filed as its own issue, shown in the report. (None is contradicted; the four the page supports only in part are #74.)
- [x] `research/references.csv` updated to the corrected text; the references check and the alignment check run on the committed tree, and their logs committed.

## Phase 6: The record, review and pull request

- [x] `research/public.md`: the row's state and artifact. `research/README.md`: rows for the two new files. `CLAUDE.md`: the references check beside `vignette_bib.R` in "One article per model", and when to run it. `NEWS.md` if a published page changed.
- [x] `/code-check branch`, with its fixes; `git merge origin/main`. (Four rounds, 25 findings, all fixed, ended on an enumeration: `review-verdict.md`. `origin/main` had not moved from `4d14dbb` at 2026-11-24T20:30Z, so there was nothing to merge.)
- [x] After them, on the committed tree: `lintr::lint_package()` against `origin/main`; `devtools::test()`; `pkgdown::check_pkgdown()`; both checks and both planted-defects runners (`data-raw/references_mutate.R`, `data-raw/bayesian_alignment_mutate.py`), their four logs made again after the last fix and committed; the mutation row for the references test run by id. (At `addd6fa`: the whole suite `[ FAIL 0 | WARN 0 | SKIP 1 | PASS 4074 ]` in a clone; both checks `PASS`; 29 of 29 and 104 of 104 planted defects; `keys-first` and `refs-entry` noticed; 50 lints, none added; `check_pkgdown()` clean. Logs in `d260550`.)
- [x] `/planning-archive`, its README carrying `Measurement` (lines read, by verdict), `Evidence` (the two log prefixes) and `Owed`.
- [x] `/gh-pr-push`, and one report.

## Owed at the end (reported, done after merge)

- [ ] Once knowledge has the missing works in its store: read them there, replace their rows, run the references check, and update #8's row.
- [x] Any row or topic of decision 11 goes to the owner with its queries.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`) (ended on an enumeration after four rounds, `review-verdict.md`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved: the bib script by an empty diff on a good run and by its two refusals shown red in a clone; the log name by a run in each of the three states; the page reader's move by the 36 planted defects failing as before; the references check by a planted defect for each of its failures; the alignment section by the extended check and its new planted cases; the article edits by a text diff of the rendered pages; the whole by `devtools::test()` and the two checks passing on the committed tree, each log saying the tree was as committed.

