# Review round 3 of #67's branch, at `3e63835` (`git diff 4d14dbb...HEAD`)

Reviewed 2026-11-24, 19:31Z to 19:55Z, in a clone of the checkout (`git clone`, branch
`67-backlog-move-2-the-references-waiting`, on the machine that holds the PDFs under
`~/Zotero/storage`, pdftotext 26.08.0). Nothing in the repository was edited but this file.
Every probe below was run in the clone and the clone put back (`git checkout -- .`) after it.

Baseline in the clone at `3e63835`, tree as committed: the three tests of
`tests/testthat/test-references.R` pass with 107, 65 and 91 expectations;
`data-raw/references_check.R` ends `PASS` (125 of 125); `data-raw/references_mutate.R` ends
"29 defects, 29 failed as expected; ALL AS EXPECTED" with "15 `bad()` calls with their own text
and 7 reasons ... (2 calls); 21 seen red" (19:36Z to 19:38Z).

## Checklist read

- `checklist_index.md`: in full.
- `code-check-python.md`: in full (9 headings).
- `code-check.md` (38 headings): the prose of all 14 H3s under `## Mechanisms`, tables skipped;
  and in full "Documentation Staleness", "An assertion that matches an interpolated value cannot
  see the claim around it" and "Extracted PDF text carries corrupted glyphs, and a tolerant
  parser turns them into wrong numbers". 21 not read past their index line.
- `code-check-r.md` (132 headings): 37 read in full, 95 not. Read: "Read-back shape must match
  write-back shape"; "Moving prose into a code chunk hides it from tools that scan the document";
  "A URL handed to a reader goes through R's 60 s connection timeout"; "`on.exit()` at a script's
  top level never fires"; "A `data-raw/` script must load the source tree, not the installed
  package"; "Tests that silently do not run"; "testthat counts an uncaught error under `error`,
  not `failed`"; "A `skip_if_not()` skips only its own `test_that()` block"; "`expect_gt()` and
  friends take no `info` argument"; "`$` on a list partial-matches"; "`nzchar(NA)` is TRUE";
  "`paste()` with a zero-length argument"; "`strsplit()` drops a trailing empty field";
  "`identical()` on two reader results"; "Under `R CMD check`, tests run from a temp dir against
  the INSTALLED package"; "CSV whitespace"; "`sort()` and `order()` collate by `LC_COLLATE`";
  "`file(open = "wb", encoding = )` does not re-encode on write"; "`vapply(..., USE.NAMES =
  FALSE)`"; "`deparse()` re-encodes non-ASCII"; "`tryCatch(warning = )` DISCARDS the value";
  "`match()` treats NA as a matchable VALUE"; "`as.integer("NaN")` is `0`";
  "`expect_false(identical(x, y))`"; "`[[` on a named ATOMIC vector"; "`data.frame()` recycles a
  scalar"; "`\<` and `\>` are word boundaries"; "`tempfile()` lives in the session tempdir";
  "Rscript reads a script as it runs"; "A `pkg::` call in a test"; "`system2(stdout = TRUE)`
  warns on a non-zero exit"; "`c(name = x)` keeps `x`'s own name"; "`read.delim()` quotes by
  default"; "`tryCatch()` nests its handlers"; "`normalizePath()`"; "`ifelse()` with an all-NA
  test"; "`sub()` takes one replacement".
- `code-check-shell.md` (75 headings): 1 read in full, "Git plumbing calls whose default answers
  a different question" (for `data-raw/log_name.R`); 74 not: the diff holds no shell.
- `code-check-spatial.md` (98 headings): none read past the index; the diff holds nothing spatial.

## Mechanism

**A sentence that was never run over the things it names.** Each earlier finding is a pair: words
that name a population or a unit (every citation, a sentence, an entry of a function's
references, a package's citation, a whole number, every failure the check can report, "as
committed", "this commit", "no row can reach"), and code or a count that walks whatever index was
to hand when the words were written (a key, a line, a `\doi{` line, the installed library,
`as.integer()`, a pattern over a file's text, an empty string, a log of an earlier commit).
Nothing runs the sentence over its own population, so the two agree only where the reviewer
happened to look. Each fix then makes a new pair: it swaps in a nearer index and writes a new
sentence about it, and the new sentence is no more executed than the old one. That is why four
of round 2's findings sat inside round 1's fixes, and why finding 1 below is round 2's own
wording, adopted into `research/recovery.md` without being run.

In the checklist's terms it is `code-check.md` "A guard's scope, escape hatches, and remedies"
("Terminating means enumerating every claim a diff makes about behaviour elsewhere and executing
each. Enumerating by the *place* a claim lives ... is not enough"; "A reviewer's prescribed
wording is an unexecuted claim too") with "A proxy is not the property" as the half that lands
on a guard.

"A guard that tests a stand-in for what its words say" (the enumeration's answer) is that
mechanism where it lands on a guard, and it explains 8 of the 15 earlier findings. The other 7
are not a call of anything: round 1's NEWS sentence, the "as committed" line printed when
`git status` failed, the reason given for merging stderr, the count named for the wrong
population; round 2's logs of an earlier commit, the two sentences in `public.md` and
`references.md`, and the missing reason in `research/recovery.md`. A candidate set of guard calls
cannot hold them, and the next ones are again of that kind (findings 1, 2, 3 and 5 are sentences;
only 4 is a guard).

**Every place it reaches in this diff**, each run here against the tree at `3e63835`. Verdicts:
`holds`, `holds, held by nothing` (true today and no guard keeps it so), `does not hold`.

Sentences that quantify or scope:

| where | the sentence | what running it gives | verdict |
|---|---|---|---|
| `research/recovery.md:1930-1933` | "The other two call nothing under `R/` ... No row can reach them, since a row edits the package's code" | a row under `R/` turns both red: the harness's own "3 of 3 tests turned red under at least one mutation; 0 under none" | does not hold (finding 1) |
| `research/recovery.md:1929` | `keys-first` "noticed by id at `5458472`" | noticed at `3e63835` too, after the test changed: 6 failed of 3 tests | holds |
| `research/README.md:19`, `research/references.md:1`, `tests/testthat/test-references.R:1`, `data-raw/references_check.R:3` | "Every citation ... read against the page of the work that says it" | 6 of 147 rows are `not read`, with no page and no quote | does not hold (finding 2) |
| `research/bayesian_alignment.md:646-648` | the rows `outside the books` ... "each with its source" | `optimiser_code` has none (`references.md:149-150` says so) | does not hold (finding 2) |
| `CLAUDE.md:160-162` | every citing line and entry "has a row ... with the page that says it" | 15 of 147 rows have no page | does not hold (finding 3) |
| `tests/testthat/test-references.R:2`, `research/README.md:20`, `research/references.md:6-7` | the check holds "each row's" / "each" / "every page and quote" to its PDF | 125 of 147 rows; 16 are held by nothing and 6 have neither | does not hold (finding 3) |
| `research/README.md:20` | "one row per citation, with its page, the words on it and a verdict" | 15 rows with no page, 6 with no words | does not hold (finding 3) |
| `research/references.md:72-73` | "Every quote and every anchor they returned was then held by a check" | the check reads 125 quotes; lines 86-87 of the same file say of 16 rows that no check here can read their copies again | does not hold (finding 3) |
| `research/references.md:89-90` | Morris et al.: "its six rows name a section" | 5 of 6; the `.bib` entry's row names none | does not hold (finding 3) |
| `tests/testthat/test-references.R:6, 45, 80`, `CLAUDE.md:163-164` | a row "says which sentence it is about"; "a second sentence citing a work the article already cites needs its own row"; "a changed citation moves its row" | the unit tested is the line: two probes green | does not hold (finding 4) |
| `tests/testthat/test-references.R:6-8`, `CLAUDE.md:164-166`, `data-raw/references_check.R:24-25`, `research/references.md:158-160` | what no test sees: "a new mention ... in a function's prose, the README or NEWS" | also an article's prose, and the 19 rows of the `.bib` entries | the list is short (finding 5) |
| `research/references.md:66` | "one row for each distinct `.bib` entry" | 19 of 19 today; all 19 taken out leaves every test green and the check `PASS` | holds, held by nothing (finding 5) |
| `data-raw/logs/references/README.md:15-16` | the runner "ends by holding every failure the check can report to the cases" | 21 of 22 seen red; one is excused in `unreached`, as the runner's own header says | holds less one, which the README leaves out |
| `data-raw/vignette_bib.R:96-97` | a 429 with no Retry-After waits "10 s a try" | the code waits `10 * i` s: 10, 20, 30, 40 | does not hold (a comment; no finding) |
| `data-raw/log_name.R:25`, both logs' READMEs | no log "on a detached HEAD" | the same words are printed when git cannot answer at all (run outside a repository, and with `GIT_DIR` pointing nowhere: "no log written: HEAD is detached") | the reason printed is wrong there; no log is written either way (no finding) |
| `data-raw/references_check.R:10-11` | "A row with a quote and no page is read on the file's first page: a title page" | true of the one such row (BDA3); for `mackenzie_etal2002` the file's first page is a JSTOR cover, by its own `copy` | holds for the row there is |
| `data-raw/references_check.R:27-30` | "4 of the 55 cited pages pass that half one page off" | 55 distinct pages; 2 at +1 (Ridout and Linkie pp. 1, 2), 2 at -1 (Colwell et al. p. 10, Hedger et al. p. 3), by the check's own neighbour rule | holds |
| `data-raw/pages_read.R:44-46` | pdftotext prints the whole file with status 0 below page 1, and exits 99 past the end | 833 lines for `-f 0` and `-f -3` against 58 for one page, status 0; `-f 9999` exits 99 | holds |
| `data-raw/bayesian_alignment_mutate.py:21-22` | "two in the check, three in data-raw/pages_read.R" | counted: 2 and 3 | holds |
| `research/references.md:18-24, 56-63, 78-98` | 116 + 19 (25 in all) + 12 = 147; 95, 32, 14, 0, 0, 6; 26 works, 19 with 125 rows, 3 with 16, 4 with 6; 16 versions of record; 14 as 6, 5 and 3; six rows `outside the books` | derived again from the two CSVs, the five `.bib` files and `bayesian_alignment.md` | holds |
| `research/public.md:22` | 135 rows, 129 read, 6 not; 12 rows, 11 with a page | derived again | holds |
| `NEWS.md:17` | four works not read, cited only in function documentation; two citations added; three entries gained a suffix | 4 works, 6 rows, all under `R/`; the diff | holds |
| issue numbers the branch writes | #54, #60, #62, #67, #73, #74, #8, #18, knowledge#216, knowledge#274 | each resolves to an issue about this work (`gh issue view`) | holds |

Sets a guard walks (the index, not the call):

| where | the set | against what it stands for | verdict |
|---|---|---|---|
| `test-references.R:63` | every `.Rmd` under `vignettes/` (6) | wider than `vignette_bib.R`'s typed five | holds |
| `test-references.R:81-82` | each line holding `@`, each key the package's reader finds on it | the reader's own answer for the file | holds, for lines |
| `test-references.R:94-105` | paragraphs of each `@references` block, cut at blank roxygen lines: 30 | 30 entries, counted | holds; two entries with no blank line between them are one |
| `references_check.R:183` | rows of a work in the library whose source is well formed and whose verdict is in the set: 125 | every row left out is failed by another line | holds |
| `references_mutate.R:39-42` | the first row of each of three kinds | every `bad()` text is seen red through one row; the title-page path, the two-column reading, `folio = FALSE` (no source has it) and a neighbour's number are planted by no case. The header claims calls, not paths | holds as worded |
| `references_mutate.R:152-157` | every `stop(` in the reader's text | a `stop("...")` named in a comment of `pages_read.R` is counted as an eighth reason and the run ends `NOT AS EXPECTED` (planted and run) | fails toward refusal (see the audit) |
| `vignette_bib.R:167` against `test-references.R:25-26` | a package key: installed, in the script; in `DESCRIPTION`, in the test | they agree on the six package keys today | holds, held by nothing |

## The enumeration, audited

**Its candidate set, by its own rule, is 61 calls and not 59.** Counted from each file's parse
data (`SYMBOL_FUNCTION_CALL` named `expect_*`, `stopifnot`, `skip_if_not`, `bad`, `stop`, `quit`,
and the two `structure(NA...)` returns): 20, 22, 5, 9, 3 and 2. The file says 20, 21, 4, 9, 3 and
2, "listed by `utils::getParseData()` and not from memory". The two it leaves out are
`quit(status = 1L)` at `data-raw/references_check.R:247` and
`stopifnot(!is.na(long), !is.na(out), !is.na(unread))` at `data-raw/references_mutate.R:42`.
Both test what they say (the second holds that the three fixture rows exist, not that they have
what the cases then use of them; a case that loses its footing ends `NOT AS EXPECTED`), so the
tally of verdicts moves by two `is` and nothing else.

**What its rule cannot list**, and where the rest of this file found things:

- Sentences. It names two as "beside the guards". The table above runs 23; findings 1, 2, 3 and
  5 are among them.
- The other changed files: `data-raw/bayesian_alignment_check.R` (the log's name),
  `data-raw/bayesian_alignment_mutate.py` (the `nomodel` case and its docstring's counts),
  `data-raw/recovery_mutate.R` (the `keys-first` row and what `research/recovery.md` says of the
  two tests it does not name), the two logs' READMEs.
- Guards that are not one of its call names: the three copies of `git()` and what each makes of
  a failed call (round 1's finding 5 was one of these, and would not have been in the set); the
  runner's `good <-` rule; the `cat()` lines a log's reader takes as evidence.
- The set each guard walks (the second table above).

**Verdicts probed and found right** (each by planting the defect in the clone):

- The citing-line test, as a test of lines: `keys-first` at `3e63835` gives 6 failed; a planted
  second citation on another line was round 2's control and is not repeated here.
- The reference-entry test: an entry with no DOI added to `R/pk_sim_occupancy.R` fails "has no
  row anchored on it"; an entry reworded fails that and "no row for the work its DOI names".
- The book's offset in two scripts: the alignment check's line broken over two lines gives
  `FAIL ... no longer gives gelman_etal2013Bayesiandata a file and an offset on one line`, the
  arm the runner excuses as unplantable.
- The whole-number guards and the reader's three `stop()`s: red in the runner's own cases at
  `3e63835`, and each case plants one field, so no arm passes on another's text.
- The fix that no longer applies, read and not run: `fixed()` is unchanged since round 2 ran the
  script against Crossref; "783" gives "783--791", and "783-791" or an absent field stops.
- The three it calls `stand-in, stated` are stated where it says: `references_check.R:12-14,
  27-30` (the number alone does not place a row; words, in order, in one run),
  `vignette_bib.R:18-19` (a move that fails partway) and `log_name.R:10-12` (digits and a dash
  read as an issue).

**Verdicts that hold only as the enumeration rewords the property:**

- "anchor on more than one line: a row says which sentence it read: was a stand-in (fixed)" and
  "a citing line with no row anchored on it: every citing line has its own row: was a stand-in
  (fixed)". As a property of lines both are `is`. The test's own words, and `CLAUDE.md`'s, are
  about sentences, and a line is still a stand-in for one in both directions (finding 4).
- "HEAD is detached: no branch names the run: is". The message says HEAD is detached, and the
  code prints it for any call of git that fails or answers nothing. Round 1 gave the other two
  copies of `git()` a third state ("of unknown state (git status failed)"); this copy's `why`
  did not get one. No log is written in either case, so it is the reason that is wrong and
  nothing else: not a finding.
- "exit 1 unless all as expected: ... was a stand-in (round 2: a text pattern that counted a
  comment)". Round 2's fix reads the calls of `bad` from the parse tree. The reader's `stop(`s,
  seven lines below in the same runner, are still read by a pattern over the file's text.
  Planted: a comment in `pages_read.R` holding `stop("planted in a comment", here)` makes the
  run print "8 reasons" and end `NOT AS EXPECTED`. It fails toward refusal, and a `stop(` with no
  string after it stops the runner by its own count, so nothing passes that should not: not a
  finding, and not "fixed" either.

**"Stand-in, stated" beyond the three:** "two entries with no blank line between them read as
one entry ... the first is here". "Here" is `planning/active/review-enumeration.md`, which is
archived with the issue; by the file's own definition (stated "where the guard is described")
it is not stated. The test's comment gives the rule ("cut into entries at each blank roxygen
line") and not what follows from it.

**Its closing sentence, "None is left testing a stand-in in silence", does not hold**: findings
1 and 4.

## Findings

- **[severity: bug]** `research/recovery.md:1930-1933` — the reason given for leaving two of the
  three new tests on the list of tests no row turns red is false: "The other two call nothing
  under `R/` ... No row can reach them, since a row edits the package's code". Both tests read
  files under `R/`: test 1 holds each row's anchor to its file, 60 rows of which are anchored in
  13 files under `R/`, and test 3 reads every `@references` block there. A row that edits one of
  those lines reaches both. Measured with the harness itself, in the clone, with one row added
  to `data-raw/recovery_mutate.R` and committed there (`file = "R/pk_sim_occupancy.R"`,
  `edits = list(c("Rota, C. T., Fletcher, R. J., Jr., Dorazio", "Rota, C. T., Fletcher, R. J.,
  Dorazio"))`, `tests = "references"`), run by id with `keys-first` (19:42Z): the source is found
  once, the file parses, and the run prints `NOTICED ... 3 failed, 0 errors of 3`, `red:` "every
  row of the references record names a source and is anchored on one line of its file" and
  "every entry of a function's references has a row anchored on it", then "3 of 3 tests turned
  red under at least one mutation; 0 under none". So by the repo's rule (`CLAUDE.md`, "a test
  stays on it only for a reason `research/recovery.md` gives"; the harness's header, "or it needs
  a row") these two need a row, not a reason: the one above, or the planted entry with no DOI,
  which turns test 3 red alone. "Calls nothing under `R/`" is the stand-in for "no edit under
  `R/` changes its result". The sentence is round 2's finding 6 nearly word for word ("Neither
  calls a function under `R/`, which is all a row can edit ... can be by none"), taken into the
  file without being run. Its last clause, "(#67's archive)", names a directory that does not
  exist yet.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Restore the bug and prove the guard fires"
  - **Inside an earlier fix:** yes (round 2: the paragraph is its fix for finding 6)

- **[severity: fragile]** `research/README.md:19`, `research/references.md:1`,
  `tests/testthat/test-references.R:1`, `data-raw/references_check.R:3`,
  `research/bayesian_alignment.md:646-648` — copies of two sentences that rounds 1 and 2 found
  false and reworded where they were named, and nowhere else. "Every citation ... read against
  the page of the work that says it" was reworded in `NEWS.md` (round 1) and `research/public.md`
  (round 2); it stands in the index row of `research/README.md:19` ("Every citation in the
  articles, the function documentation, the README and NEWS, read against the page of the work
  that says it"), as the title of `research/references.md`, and as "the record of every citation
  read against the page that says it" in the heads of the test and the check. 6 of the record's
  147 rows are `not read`, with no page and no quote (4 works, all under `R/`). And "have a
  source and a page" was reworded in `public.md` and in `references.md`'s status line (round 2);
  `research/bayesian_alignment.md:646-648`, which this branch rewrote, still says of the rows
  `outside the books` that what the literature says "of each ... is in `research/references.md`,
  each with its source", where `references.md:149-150` says `optimiser_code` "has none anywhere
  we read". A grep for the sentence, not the file, finds all of them:
  `git grep -n -i -E "every citation|each with its source"`.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"
  - **Inside an earlier fix:** yes (the siblings of round 1's fix in `NEWS.md` and round 2's in `research/public.md` and `research/references.md`)

- **[severity: fragile]** `CLAUDE.md:160-162`, `tests/testthat/test-references.R:2`,
  `research/README.md:20`, `research/references.md:6-7, 72-73, 89-90` — six more quantified
  sentences about the record that the record does not bear out, each in a sentence rounds 1 and
  2 reworded in its other clause. Derived from `research/references.csv` and
  `research/references_sources.csv` at `3e63835`:
  - `CLAUDE.md:160-162`: every citing line and every entry "has a row in
    `research/references.csv` with the page that says it". 15 of 147 rows have no page: the 6
    `not read`, Morris et al.'s 6 (a text with no pages), 2 of Taylor's, and the row of BDA3's
    `.bib` entry.
  - `tests/testthat/test-references.R:2` ("`data-raw/references_check.R` holds each row's page
    and quote to the PDF"), `research/README.md:20` ("holds each page and quote to its PDF") and
    `research/references.md:6-7` ("every page and quote held to its PDF"): the check holds 125
    rows. 16 rows of three works outside the library carry 8 pages and 16 quotes that, in the
    check's own log line, are "held by nothing here", and 6 rows have neither.
  - `research/README.md:20`: "one row per citation, with its page, the words on it and a
    verdict": 15 rows with no page, 6 with no words.
  - `research/references.md:72-73`: "Every quote and every anchor they returned was then held by
    a check they did not write". Lines 86-87 of the same file say three works were read from copies "which no
    check here can read again (16 rows)".
  - `research/references.md:89-90`: Morris et al. "has no pages, so its six rows name a
    section". Five do; the row of its `.bib` entry (`vignettes/occupancy.bib`) names none.
  The other numbers of `references.md`, `public.md` and `NEWS.md` hold (the table above).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
  - **Inside an earlier fix:** yes, beside it (rounds 1 and 2 rewrote the second clause of the sentences at `CLAUDE.md:160-164`, the test's header, `research/README.md:20` and `research/references.md:6-9`; the clause that is wrong is the one neither touched)

- **[severity: fragile]** `tests/testthat/test-references.R:44-48, 80-86` (with lines 5-6, and
  `CLAUDE.md:162-164`) — the unit the two tests hold is the line an anchor is on, and their
  words, and `CLAUDE.md`'s, are about the sentence a row read ("so a row says which sentence it
  is about"; "an anchor on two lines cannot say which sentence its row read"; "a second sentence
  citing a work the article already cites needs its own row"; "so a changed citation moves its
  row"). A line stands in for a sentence in both directions, and for a `.bib` entry in a third.
  Each planted in the clone, all three tests green (107, 65, 91) and, where run, the check
  `PASS`:
  - A second claim on a cited line. `vignettes/occupancy.Rmd:404`, with "jackknife
    [@mackenzie2004AssessingFit]; some call it a " put before the anchor
    `**parametric bootstrap** [@mackenzie2004AssessingFit]. A check that fails does not stop`:
    the line cites the key twice, for two claims, and the one row answers for both. Round 2's
    case is closed only where the second sentence sits on a line of its own.
  - The sentence replaced, the citation left. `vignettes/multiscale.Rmd:515` rewritten to "This
    is the jackknife of Quenouille, which needs no simulation at all", above line 516, which is
    the anchor `[@mackenzie2004AssessingFit].` and nothing else: the row still says the article
    attributes a parametric bootstrap to the paper, verdict `supports`. 3 of the 40 article
    anchors hold no word beside the key and 6 more hold one to three; only 37 of the 147 anchors
    are the whole of their line.
  - A `.bib` entry changed under its row. In `vignettes/removal.bib`, Chao (1987)'s author set
    to "Nobody, A." and its pages to "1--2": the row whose claim is "The entry describes Chao
    (1987) correctly" is anchored on the title line and nothing moves. These files are rewritten
    from Crossref by `data-raw/vignette_bib.R`, and this branch's own change to them (pages 783
    to 783--791) is of exactly that kind: a later change in Crossref's record of an author, a
    year or the pages reaches the article with its row still saying `supports`.
  None of this is said where the guard is described. What would make the words true is either
  to say it (an edit to a cited sentence outside its anchor's words, or to a `.bib` entry's
  fields other than its title, moves no row and is re-read by hand), or to hold more: the count
  of a key's occurrences on a line against the rows anchored there, and a `.bib` entry's row
  anchored on the entry's whole text.
  - **Rule:** code-check.md "A proxy is not the property"
  - **Inside an earlier fix:** yes (round 1's line-by-line hold, and round 2's "exactly one line" inside it)

- **[severity: fragile]** `tests/testthat/test-references.R:6-8`, `CLAUDE.md:164-166`,
  `data-raw/references_check.R:22-25`, `research/references.md:158-160` — the list of what no
  test sees ("a new mention of a work by author and year in a function's prose, the README or
  NEWS") is shorter than what no test sees, and each place gives it as the whole. Two more,
  planted in the clone with all three tests green:
  - An article's prose. "Seber (1982) proves the estimator is unbiased whatever the number of
    sites." added to `vignettes/multiscale.Rmd`: no key, no row, nothing red. The tests find a
    citation in an article by its `@key` only.
  - The rows of the `.bib` entries. `research/references.md:66` says the record has "one row for
    each distinct `.bib` entry" (19 of the 147). With all 19 taken out of a copy of the record,
    the three tests pass (87, 65, 91) and `data-raw/references_check.R` ends `PASS` (109 of
    109): nothing enumerates a `.bib` file's entries, so an entry for a new work needs a row
    only for the line that cites it.
  By count, the tests can enumerate from the files 70 of the 147 rows (40 for citing lines, 30
  for reference entries); the other 77 (30 in function prose, 19 `.bib` entries, 13 README, 3
  NEWS, 12 in `research/references.md`) are held only by their anchors still being there, and
  the list accounts for 46 of those 77. A sweep wider than the tests found nothing unread today:
  of 106 lines holding a year in the README, NEWS, the roxygen under `R/` and the articles'
  prose, 91 have a row anchored on them and the other 15 are second lines of an entry or a
  sentence whose row is anchored on another of its lines.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
  - **Inside an earlier fix:** yes (round 1: the "What it cannot see" sentence was written as part of its fix for finding 3, and copied to the four places)

## Checked and found sound

- `data-raw/vignette_bib.R`: every key is read before any request, each DOI is asked once
  (`lit` is `unique()`), a 429 is asked `tries` times in all, a write that fails removes the
  temporary files and stops before any move, and the one `tryCatch()` has one handler, so its
  `stop()` is caught by no other. Its code is unchanged since round 2 ran it against Crossref
  and got the committed `.bib` files back; the comment added in `3e63835` is true of it.
- `data-raw/pages_read.R` read by the alignment check: its `books` carry no `ends` or `folio`,
  `b$ends` and `b$folio` are `NULL` there (no name of the list starts with either), so the
  check reads one line at each end and the page's number as before the move.
- `data-raw/log_name.R`: in a clone whose `origin/HEAD` names the feature branch the checks
  wrote `..._i67_...`; where git answers nothing no log is written.
- `data-raw/references_mutate.R` leaves the tree as committed (`git status` empty after the
  run) and the check writes no log under `REFERENCES=`.
- `tests/testthat/test-references.R` under `R CMD check`: `test_path("..", "..")` is the check
  directory, which has no `research/`, so the three tests skip there, as the header says; the
  harness's worktree has `research/`, so they run under `data-raw/recovery_mutate.R`.
- The public surfaces the diff touches (`NEWS.md`, three roxygen blocks and their `.Rd`, two
  articles, two `.bib` files) name no private repository, client or host.
