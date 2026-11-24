# Review round 4 (#67)

Reviewed: `git diff 4d14dbb...HEAD` at `28bd5bd`, round 3's fix (`git diff 3e63835..28bd5bd`) first.
Everything run here was run in a clone under the session's scratch folder (`git clone`, directory
named `peek`), with the PDFs under `~/Zotero/storage` on this machine; the repository itself was
only read, and this file is the one thing written in it. Run between 20:03 and 20:20 UTC,
2026-11-24.

## Checklist read

- `checklist_index.md`: in full (1,091 lines, both pages).
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms`, table rows skipped; and, in
  full, "Documentation Staleness", "An assertion that matches an interpolated value cannot see
  the claim around it", "Percent-encode a URL at construction, not at consumption", "An ordered
  dispatch makes severity ordering load-bearing, and nothing enforces it", "Extracted PDF text
  carries corrupted glyphs, and a tolerant parser turns them into wrong numbers", "Do not edit
  files a long test run is reading". Not read beyond the index line: 18 headings (9 of the
  14 standalone rules, the 6 of Security and 3 of the 4 under Spreadsheets and PDFs).
- `code-check-r.md`: 26 headings in full: "Read-back shape must match write-back shape",
  "Moving prose into a code chunk hides it from tools that scan the document", "A `data-raw/`
  script must load the source tree, not the installed package", "Tests that silently do not
  run", "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()`
  skips only its own `test_that()` block", "`expect_gt()` and friends take no `info` argument",
  "`nzchar(NA)` is TRUE", "`paste()` with a zero-length argument returns length ONE, not zero",
  "`strsplit()` drops a trailing empty field", "Under `R CMD check`, tests run from a temp dir
  against the INSTALLED package", "CSV whitespace", "`sort()` and `order()` collate by
  `LC_COLLATE`", "`match()` treats NA as a matchable VALUE", "`as.integer(\"NaN\")` is `0`",
  "`[[` on a named ATOMIC vector with an absent key is an error", "A `pkg::` call in a test
  passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`system2(stdout =
  TRUE)` warns on a non-zero exit instead of raising", "`tryCatch()` nests its handlers",
  "`ifelse()` with an all-NA test returns a logical vector", "Rscript reads a script as it
  runs", "`download.file(quiet = TRUE)` never tells you the HTTP status", "A URL handed to a
  reader goes through R's 60 s connection timeout", "`$` on a list partial-matches", "`on.exit()`
  at a script's top level never fires", "`tempfile()` lives in the session tempdir". Not read
  beyond the index line: the other 106 headings.
- `code-check-shell.md`: 1 heading in full, "Git plumbing calls whose default answers a
  different question" (the diff's only shell is `git` through `system2()`). Not read beyond the
  index line: the other 74.
- `code-check-spatial.md`: index only; none of its 98 headings names a tool this diff uses.

## The sentences of round 3's fix, each run

Every sentence `round3_fixes.diff` adds or rewords that states a quantity or a scope. Counts
are derived here from `research/references.csv` (147 rows) and `research/references_sources.csv`
(26 works) at `28bd5bd`: 116 + 19 + 12 rows; 95, 32, 14, 6 by verdict; 19 works in the library
with 125 rows, 3 outside with 16, 4 not read with 6; 15 rows with no page (6 not read, 6 Morris,
2 Taylor, 1 BDA); 141 rows of works that were read.

| # | where | the sentence | what running it gives | verdict |
|---|---|---|---|---|
| 1 | `CLAUDE.md:161-164`; `tests/testthat/test-references.R:7-9`; `research/README.md:20`; `research/references.md:8-10` | the test fails when "a line of an article that cites a work by its key, an entry of a function's references or a literature entry of a `.bib` has no row, and when a row's anchor is not on exactly one line" | planted, each red in the test it names: a second citing line (P8), a new entry (P9), a `.bib` row removed (P1), a new key in `literature` with its entry (P13), an anchor's line written twice (P11). Green: a citation by key in a chunk's `fig.cap` (P12) | holds for a line of prose; does not hold for a caption (finding 2) |
| 2 | `CLAUDE.md:164-166` | "It holds lines, not sentences: after editing a cited sentence, a `.bib` entry's fields, or a mention ... by author and year in prose ... read the row again or add one by hand" | each of the three is green when planted (P3, P16b, round 3's probes) | holds; the lines of a reference entry after its first are a fourth (finding 2) |
| 3 | `CLAUDE.md:166-168`; `test-references.R:2-3`; `research/README.md:20`; `research/references.md:6-8` | the check "holds the page and quote of each row for a work in the group library to its PDF" | run at `28bd5bd` with `REFERENCES=` set: `held to a page and a quote: 125 of 125 in 19 works`; 100 by the page's own number, 24 by a neighbour's, 1 on a title page | holds |
| 4 | `data-raw/log_name.R:9-10` | NA "on a detached HEAD, where git does not answer, or on a branch whose name starts with no issue number" | run in each state: detached, `HEAD is detached`; outside a repository, with no `git` on `PATH`, and with `.git/HEAD` overwritten, `git did not answer here`; a branch `nonum`, the third reason | holds |
| 5 | `data-raw/log_name.R:27` | "HEAD is detached, or git could not answer at all, which the same call cannot tell apart" | `symbolic-ref -q HEAD` gives nothing with a non-zero status in both | holds |
| 6 | `data-raw/references_check.R:3`; `test-references.R:1`; `research/references.md:1`; `research/README.md:19` | "the citations read against the page that says it", "wherever a copy of the work could be had" | 141 of 147 rows are of a work that was read; the 6 others are the 4 works with `not read: no free copy found` or `a book, in no library we hold` | holds |
| 7 | `data-raw/references_check.R:10-11` | "A row with a quote and no page is read on the file's first page, with no number asked of it: a title page" | one such row (BDA3's `.bib` entry); the log line reads `title page (the file's first page, which a row with no page is read on)`, and `numbered()` is not called for it | holds |
| 8 | `data-raw/references_check.R:22-24` | the test holds "that a citation has a row", "and its header says which citations it can find and which it cannot" | the header has the two lists; the second is short by a caption and by an entry's later lines | holds less two (finding 2) |
| 9 | `data-raw/references_mutate.R:151-167` (the comment at 144-145 is unchanged: "every `stop(` of the page reader") | every `stop()` of the reader is read from the parse tree and must be seen red | 3 calls found, each seen red; a fourth planted with its own words ends `NOT AS EXPECTED`, exit 1 (M1); one whose message is a variable stops the runner, "has no message to look for" (M2); one that opens with the words of a `stop()` already seen is counted seen, `ALL AS EXPECTED`, exit 0 (M4) | holds for a `stop()` whose opening words are its own; does not hold otherwise (finding 3) |
| 10 | `data-raw/vignette_bib.R:7-8, 164-165` | "A key that names a package DESCRIPTION names is that package's own first citation() entry. Every other key must be in `literature`"; "(itself, an import or a suggestion), the rule tests/testthat/test-references.R reads too" | the script's head run on the clone: as committed, passes; `@tools` in an article stops it and turns the test red (P7); a name added to `Suggests` that is not installed stops it with "which is not installed". The test does not read the script's rule: each file has its own copy of the same two lines, and nothing compares them | holds; the two copies are held by nothing, and a difference between them is loud in one or the other |
| 11 | `data-raw/vignette_bib.R:96-97` | a 429 waits "10 s more each try where it names none" | `wait <- 10 * i`: 10, 20, 30, 40 s. The whole script run in the clone met one 429, waited 10 s, and rewrote the five files byte for byte (`git status` empty after) | holds |
| 12 | `research/README.md:19` | "read against the page of the work that says it wherever a copy of the work could be had" | as row 6 | holds |
| 13 | `research/README.md:20` | "one row per citation, with a verdict and, where the work was read, its page and words from it" | of the 141 rows of a work that was read, 141 carry words and 132 a page; the 9 without are Morris et al.'s 6 (the copy has no pages), Taylor's 2 entries (checked against a cover sheet) and BDA3's (a title page) | does not hold for the page (finding 5) |
| 14 | `research/bayesian_alignment.md:646-648` | "What the detection literature says of each, and of closure, species never seen and a penalty's form, is in `research/references.md`, with its source where the store has one" | six rows have the verdict `outside the books` (`optimiser_code`, `gof_refit`, `gof_chat`, `bar_refuses`, `no_false_positive`, `visits_independent`); the table has those six and the three topics; `optimiser_code` and `bar_refuses` are the two with no source in the store. The alignment check, run in the clone with `MD=` set, ends `PASS` | holds |
| 15 | `research/recovery.md:1927-1928` | "added four tests ..., and two rows" | 4 `test_that()` blocks; 2 of the 539 rows name `references` (`keys-first`, `refs-entry`) | holds |
| 16 | `research/recovery.md:1928-1929` | `keys-first` "turns red the test that every citing line of an article has a row" | run by id at `28bd5bd`: 6 failed, red in that test alone | holds |
| 17 | `research/recovery.md:1929-1932` | `refs-entry` "turns red the test that each row's anchor is on one line of its file and the test that each entry of a function's references has a row" | run by id at `28bd5bd`: 3 failed, red in those two tests | holds, for the line it rewords (see the guards below) |
| 18 | `research/recovery.md:1932-1934` | the fourth test "reads the `.bib` files, the record, `DESCRIPTION` and the script that writes the `.bib`, and no file under `R/`, and it calls no function of the package" | read: `references()` and the block read those four and nothing else; the harness's own last line, "3 of 4 tests turned red under at least one mutation; 1 under none", names it | holds |
| 19 | `research/recovery.md:1934-1936` | "A row restores a defect in the package's code (the mutation script's own rule: each of its rows edits a file under `R/`)" | `mutations` evaluated: 539 of 539 rows have a `file` under `R/`. The rule is the header's words (`recovery_mutate.R:14-17`); the harness itself takes any path in the worktree, `research/references.csv` included | holds, held by nothing |
| 20 | `research/recovery.md:1936-1938` | the fourth test "was shown red by hand, with the entries' rows taken out of a copy of the record" | reproduced: one row out, red (P1); `planning/active/findings.md:291` has the entry | holds |
| 21 | `research/references.md:72-75` | "Every anchor they returned, and every quote from a work in the library, was then held by a check and a test they did not write; two quotes were first cut to the run of words that is on the page, where a margin number or a line of symbols sat between their lines" | 147 anchors each on one line (the test, green); 125 quotes held (the check). The two cut quotes are in `findings.md:163-166` and one row's note ("leaves out the margin number '2'"); the record's history cannot show them, since no quote changes between its two commits | holds; the count of two rests on the findings file alone |
| 22 | `research/references.md:91-92` | Morris et al.: "five of its six rows name a section; the sixth is its `.bib` entry's" | 6 rows, all with no page; the notes of 5 name a section ("3.5", "Future directions"), the sixth is `vignettes/occupancy.bib` | holds |
| 23 | `research/references.md:161-165`; `test-references.R:11-13` | "A citation the test cannot find. It finds one in an article by its key, in a function's documentation by its `@references` entry, and in a `.bib` by its entry." | a key in a caption built in a chunk is not found (P12); a `.bib` entry whose key is outside `literature` is not asked for a row (P2); the prose case is as said (P16b green) | the list is short (finding 2) |
| 24 | `research/references.md:166-169`; `test-references.R:14-16` | "A change beside an anchor ... A second claim put on a line that already cites the work, a sentence reworded above a line that holds only its citation, and a `.bib` entry whose fields change under its title each leave their row as it was" | the 19 `.bib` rows are all anchored on a `title = {` line, and a change of pages under one is green (P3). A reference entry's journal, volume and pages changed on its second line is green too (P6), and is not among the three | holds for the three named; the list is short (finding 2) |
| 25 | `test-references.R:17` | "two entries of a `@references` block with no blank line between them, which read as one" | planted: green (P10) | holds |
| 26 | `test-references.R:146-147` | "the same key is the same text wherever it is, written from one answer of Crossref's" | 4 literature keys are in more than one file (25 entries, 19 distinct), and each has one text today; one copy changed is green (P4) | holds, held by nothing (finding 4) |
| 27 | `test-references.R:4-5` | "on every run of the tests from a source tree. A built package has no research/, so there the tests are skipped" | `^research$` is in `.Rbuildignore`; `skip_if_not()` is the first thing each test reaches, before any other file is read | holds |

Three sentences round 3's table named whose copies the fix did not reach (finding 1): the logs'
README on what the runner ends by holding, the same README on what the check confirms of a
page, and the two places that list when no log is written.

Numbers elsewhere in the diff, derived again: `research/references.md:18-23, 56-63, 80-99,
103-113` (116, 19, 25, 135, 12, 147; 127, 14, 6; 26, 24, 19, 16; 16 rows; six rows; 14 as 6, 5
and 3), `research/public.md:22` (135, 129, 6; 12, 11) and `NEWS.md:17` hold.
`planning/active/review-enumeration.md:126-127`'s 66 calls as 24, 22, 5, 10, 3 and 2 hold by
parse data.

### The code of round 3's fix, each guard planted

| guard | the defect it claims | a near miss | result |
|---|---|---|---|
| the fourth test, `test-references.R:137-154` | a literature entry with no row: one row out (P1), a new key and entry (P13): red. A `.bib` row for a work with no key (P15): red | the same key's entry differing between two files (P4); a hand-added entry whose key is not in `literature` (P2); the row anchored on another entry's line (P5): all green. An entry line the reader's pattern does not fit, in one file only (P14b): red, as "a row for a .bib entry that is in no file" | catches what its name says; finding 4 for P4 |
| one rule for a package key, `vignette_bib.R:166-178` and `test-references.R:33-34, 78` | a key that is an installed package DESCRIPTION does not name (`@tools`): the script stops, the test is red | a `Suggests` entry with its version on a second line parses to its name; a name in `Depends` is in neither file's fields, so both refuse it | holds |
| the third state, `log_name.R:26-31` | git not answering: three ways planted, each "git did not answer here" | an unborn branch and the inside of `.git` both answer with a branch and write a name; a clone of a feature-branch checkout calls that branch the default (the header says so) | holds |
| the parse-tree reading of `stop()`, `references_mutate.R:151-167` | a `stop()` no case reaches (M1): exit 1. A message in a variable (M2): the runner stops | a `stop()` opening with another's first string (M4): exit 0, counted as seen | finding 3 |
| `refs-entry`, `recovery_mutate.R:420-425` | a reference entry's first line reworded: NOTICED, two tests red | the same entry reworded on its second line (P6): every test green | the row is noticed; what it shows is the anchor line (finding 2) |

## Findings

- **[severity: fragile]** `data-raw/logs/references/README.md:15-16` and `:5-7`,
  `data-raw/logs/bayesian_alignment/README.md:13-14`, `data-raw/bayesian_alignment_check.R:73-74`
  — three sentences round 3's table named are as they were, and the author's record says one
  of them was changed.
  - `README.md:15-16`: "It ends by holding every failure the check can report to the cases."
    The runner at `28bd5bd` prints "15 `bad()` calls with their own text and 7 reasons ...; 21
    seen red in a case" and one line excused in `unreached`: 21 of 22, as round 3 measured.
    `planning/active/review-enumeration.md:120` records this row as "the README says each is
    seen red or excused in `unreached` with its reason". It does not:
    `git log --oneline -- data-raw/logs/references/README.md` lists one commit, `43463a2`, the
    branch's first.
  - The same README, lines 5-7: for a work in the library the check "finds the row's page in
    the PDF, confirms the page carries its printed number, and looks for the row's quote on
    it". Of the 125 rows held at `28bd5bd`, 100 are held by the page's own number, 24 by a
    neighbour's ("having none of its own") and 1 on a title page with no number asked. The
    check's header was reworded for this in round 3 (`references_check.R:8-11`); its
    compression in the README was not.
  - `log_name.R` now has three states with no log. The two places that list them for a reader
    of the logs still give two ("no log at all on a detached HEAD or a branch whose name starts
    with no issue number"; "no log with MD= set, on a detached HEAD or on a branch ..."). Round
    3's row named "both logs' READMEs" beside `log_name.R:25`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
  - **Inside an earlier fix:** yes (round 3: its table's rows for `data-raw/logs/references/README.md:15-16` and for `log_name.R:25` with both logs' READMEs; the fix changed the sentence where the finding was written up and not its copies)

- **[severity: fragile]** `tests/testthat/test-references.R:11-17, 60-66`, `CLAUDE.md:161-166`,
  `research/references.md:161-169` — the list of what the test cannot see, rewritten in round
  3's fix, is short by two members, and one of them is a citation by key.
  - **A citation in a caption.** `keys_on_line()` and `cited_keys()` leave out every line
    inside a chunk, and the comment at line 61 says "a key in a chunk or the header is not
    one". A key in a caption is one. Rendered here with the articles' own format
    (`bookdown::html_vignette2`, `removal.bib`): a chunk with
    `fig.cap = "A caption that cites [@chao1987EstimatingPopulation]."` and a
    `knitr::kable(caption = "... @royle2004GeneralizedEstimators.")` gave two references in the
    page and `<span class="citation">Royle (2004)</span>` in the table's caption, while
    `peek:::cited_keys()` of the same file is `character(0)`. Planted in
    `vignettes/richness.Rmd` (P12: a chunk whose `fig.cap` cites `@hsieh2016INEXTPackage` and a
    key that is in neither `literature` nor DESCRIPTION), all four tests stay green. The five
    articles build 55 captions in chunks (`fig.cap`, `caption =`); none cites a work today. So
    "fails when a line of an article that cites a work by its key ... has no row"
    (`CLAUDE.md:161-163`) and "It finds one in an article by its key" (`references.md:161`)
    hold for prose lines only, and neither file says so. The article's own check at build time
    reads through the same function, so a caption's key that is missing from the `.bib` is not
    stopped there either.
  - **The lines of a reference entry after its first.** All 30 `@references` entries run over
    two lines or more, and all 30 rows for them are anchored on the entry's first line, the
    authors. Planted (P6): `R/pk_sim_occupancy.R:38` changed from "*Journal of Applied Ecology*
    46, 1173-1181." to "64, 1-9." leaves every test green, with the row's claim ("its authors,
    year, title, journal, volume and pages against the PDF's first page",
    `references.md:65-67`) no longer true of the entry. The three changes the header names are
    a second claim on a citing line, a sentence above a line that holds only its citation, and
    a `.bib` entry's fields under its title; the entry of a function's references, which is the
    same case as the `.bib` one, is not there. `refs-entry` (`recovery_mutate.R:421`, "a
    reference entry reworded with its row left as it was") is noticed because the words it
    takes out are on the anchor line.
  - **Rule:** code-check-r.md "Moving prose into a code chunk hides it from tools that scan the document" ; code-check.md "A guard's scope, escape hatches, and remedies"
  - **Inside an earlier fix:** yes (round 3: its finding 5 was that this list was short; `245edee` rewrote the list in the test's header, `CLAUDE.md` and `research/references.md`)

- **[severity: fragile]** `data-raw/references_mutate.R:160-163` — a `stop()` of the page
  reader is held to its first string alone, so one that opens as another does is counted as
  seen red when no case produced it.
  - The calls of `bad` are held to every string of six characters or more that the call
    writes (`pieces`, and `has()` asks for all of them). The `stop()`s, read from the parse
    tree since round 3's fix, keep `x[[1]]`. Planted in a clone (M4): a fourth
    `stop("pdftotext failed on ", key, ": more lines than a page holds", call. = FALSE)` in
    `pages_read.R`, on a condition no case meets. The run prints "8 reasons that reach `bad()`
    through a variable (2 calls); 22 seen red in a case", lists only the excused call, and ends
    "29 defects, 29 failed as expected; ALL AS EXPECTED" with exit 0. The control (M1), the same
    line with words of its own, ends "not seen red: the reason \"a page too long to be one page
    of\" (NO REASON GIVEN)", `NOT AS EXPECTED`, exit 1. Today's three open differently ("no PDF
    for", "has no page", "pdftotext failed on"), so nothing passes that should not; the header's
    "fails unless each was seen red" is true of them and not of the rule.
  - **Rule:** code-check.md "A proxy is not the property"
  - **Inside an earlier fix:** yes (round 3: the parse-tree reading of `stop()` calls, `245edee`)

- **[severity: fragile]** `tests/testthat/test-references.R:146-148` — the fourth test asks for
  one row a key, on the comment's word that "the same key is the same text wherever it is", and
  nothing holds that.
  - Four literature keys are in more than one `.bib` (Morris et al. in four; MacKenzie and
    Bailey, Kellner et al. and Chao 1987 in two each), and each row is anchored in one of
    those files. Planted (P4): the title of Chao (1987) changed in `vignettes/richness.bib`,
    whose row is anchored in `vignettes/removal.bib`: all four tests green. The script's own
    header names the way this happens ("A move that fails partway is the one way left to a
    half-rewritten set", `vignette_bib.R:18-19`), and a file edited by hand is another. The
    entries are equal today: 25 entries, 19 distinct texts.
  - Two near misses of the same block, for the record and not as defects: an entry whose key
    is outside `literature` is dropped by the `intersect()` before the comparison, so one added
    by hand is asked for no row (P2); and the row is held to the file, by the first test, and
    not to its entry, so a row anchored on another entry's line passes (P5), where the test of
    reference entries asks that the anchor be in the entry.
  - **Rule:** code-check.md "A proxy is not the property"
  - **Inside an earlier fix:** yes (round 3: the fourth test, added for its finding 5)

- **[severity: fragile]** `research/README.md:20` — "one row per citation, with a verdict and,
  where the work was read, its page and words from it" is true of the words and not of the
  page.
  - Of the 141 rows of a work that was read, 132 carry a page. The 9 that do not: the 6 rows
    of Morris et al. (a copy with no pages, as `references.md:91-92` says), Taylor's `.bib`
    entry and reference entry (checked against a cover sheet), and BDA3's `.bib` entry (a
    title page). Round 3 found the earlier wording untrue of 15 rows; the rewording took out
    the 6 that were not read.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
  - **Inside an earlier fix:** yes (round 3: this sentence is its rewording of "with its page, the words on it and a verdict")

### Looked at and not reported

- The four logs dated 20261124 are of earlier commits (known, and made again after the last
  fix). Run at `28bd5bd` in the clone, for what the new logs should say: the references check
  `PASS`, 125 of 125; its runner 29 of 29, `ALL AS EXPECTED`; the alignment check `PASS`; the
  two `references` mutation rows noticed.
- `data-raw/vignette_bib.R`, run whole against Crossref in the clone, rewrote the five `.bib`
  files as committed.
- The rest of the diff (the alignment check's sourcing of the reader, the runner's `nomodel`
  case and reader md5, the two articles, the three reference entries and their `man/` pages,
  `NEWS.md`, `research/public.md`): nothing found. No private repository, client or host is
  named in `NEWS.md`, the roxygen or the articles.
