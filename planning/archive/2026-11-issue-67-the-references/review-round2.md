# Code-check round 2 (#67)

Reviewed `git diff 4d14dbb...HEAD` at `5458472`, on the M4 Max, 2026-11-24 from 19:02Z. Every probe ran
in a clone under the session scratchpad (`r2/peek` for the scripts' own runs, `r2b/peek` for
planted edits), never in the checkout. The PDFs under `~/Zotero/storage` and pdftotext 26.08.0
were on this machine. `planning/active/review-round1.md` was read only after the findings below
were formed; the round-1 summary in `planning/active/findings.md` was seen earlier, while
looking for the mutation row's logged result.

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md` (132 headings): the index in full. 36 sections read (rule text; evidence
  blocks left out): "Read-back shape must match write-back shape"; "`download.file(quiet =
  TRUE)` never tells you the HTTP status"; "A URL handed to a reader goes through R's 60 s
  connection timeout"; "`on.exit()` at a script's top level never fires"; "A `data-raw/` script
  must load the source tree"; "Tests that silently do not run"; "testthat counts an uncaught
  error under `error`"; "A `skip_if_not()` skips only its own `test_that()` block";
  "`expect_gt()` and friends take no `info` argument"; "Reproducibility"; "`R CMD build` ships
  every top-level directory"; "`.Rbuildignore` has no comment syntax"; "Base name shadowing in
  formal args"; "`$` on a list partial-matches"; "`nzchar(NA)` is TRUE"; "`paste()` with a
  zero-length argument"; "`strsplit()` drops a trailing empty field"; "`identical()` on two
  reader results"; "Under `R CMD check`, tests run from a temp dir"; "CSV whitespace"; "`sort()`
  and `order()` collate by `LC_COLLATE`"; "`file(open = "wb", encoding = )` does not re-encode";
  "`tryCatch(warning = )` DISCARDS the value"; "`match()` treats NA as a matchable VALUE";
  "`as.integer("NaN")` is `0`"; "`[[` on a named ATOMIC vector"; "`tempfile()` lives in the
  session tempdir"; "Rscript reads a script as it runs"; "A `pkg::` call in a test";
  "`system2(stdout = TRUE)` warns on a non-zero exit"; "`c(name = x)` keeps `x`'s own name";
  "`read.delim()` quotes by default"; "R's default curl user-agent"; "`tryCatch()` nests its
  handlers"; "`ifelse()` with an all-NA test"; "`sub()` takes one replacement". 96 not read
  beyond their index line.
- `code-check-shell.md` (75 headings): the index in full. 4 sections read: "Paths"; "Git
  plumbing calls whose default answers a different question"; "A verification command can be
  shadowed by a shell function or alias"; "A Python CLI redirected to a log writes nothing
  until it exits". 71 not read beyond their index line.
- `code-check-spatial.md`: the index in full; no section read (no spatial code in the diff).
- `code-check.md` (38 headings): the index in full; the prose of all 14 H3 under
  `## Mechanisms` (table rows skipped); and "Do not edit files a long test run is reading",
  "Test the cold/create path of idempotent code", "Percent-encode a URL at construction",
  "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*", "An assertion
  that matches an interpolated value cannot see the claim around it" (evidence block left
  out), "Extracted PDF text carries corrupted glyphs" (table rows skipped). 17 not read beyond
  their index line.

## Findings

- **[severity: fragile]** `tests/testthat/test-references.R:43, 64` (with
  `research/references.csv:2, 9, 26`) — the line-by-line hold that round 1 wrote passes a new
  citing line with no row wherever an existing row's anchor is nothing but the citation. A line
  is "anchored" when any anchor of a row for that key is a substring of it, and three of the 40
  article rows have an anchor that is citation syntax only: `[@mackenzie2004AssessingFit].`
  (`multiscale.Rmd`), `[@kellner2023UnmarkedPackage].` (`occupancy.Rmd`) and
  `[@ridout2009EstimatingOverlap];` (`overlap.Rmd`). Measured in a clone: "A planted sentence
  that attributes something new to the paper [@mackenzie2004AssessingFit]." added to
  `multiscale.Rmd` leaves all three tests green (81, 54 and 61 expectations, 0 failed; the 54th
  is the planted line, passing); so does "… [@kellner2023UnmarkedPackage]." in `occupancy.Rmd`
  and "… [@ridout2009EstimatingOverlap]; more words." in `overlap.Rmd`. The controls go red as
  they should: the same sentence with `[@nichols2008MultiscaleOccupancy]`, and round 1's own
  form `[@ridout2009EstimatingOverlap].` (a full stop where the anchor has a semicolon), each
  give 1 failed. So the red run that showed the fix ("a second sentence citing a work already
  cited") used a key whose anchors carry words, and could not reach this. The sentences it
  leaves untrue for those three keys: `CLAUDE.md:160-163` ("fails on one with no row anchored
  on it … so a changed citation moves its row"), the test's header and line 60,
  `research/references.md:8-10`, `research/README.md:20`, `data-raw/references_check.R:22-24`.
  The row notes say why the anchor is bare ("The citation's line holds only the key, so the
  anchor is the whole line"), which points at what would hold: an anchor that must equal the
  whole line (trimmed) where it holds no word besides the key, or a count of rows against
  citing lines for a key.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"
  - **Inside a round-1 fix:** yes

- **[severity: fragile]** `data-raw/logs/references/20261124_i67_references_check_planted-defects.txt`,
  `data-raw/logs/references/20261124_i67_references_check.txt`,
  `data-raw/logs/bayesian_alignment/20261124_i67_bayesian_alignment_check.txt`,
  `data-raw/logs/bayesian_alignment/20261124_i67_bayesian_alignment_check_planted-defects-pages-read.txt`
  — the four logs are of code that `5458472` then changed, and no log shows the round-1 fixes
  red. The references runner's log is at `1779463`, names `references_check.R md5 05b48314…`
  and ends "23 defects, 23 failed as expected", "15 `bad()` calls … and 6 reasons … (2 calls);
  20 seen red". At HEAD the check's md5 is `21e061aa…`, the runner has 25 cases and reads 7
  reasons, and the two cases round 1 added (a source with no `ends`, a PDF that is not under
  the storage directory) are in no committed log; `planning/active/findings.md` holds their
  result and `data-raw/logs/` does not. The two check logs are at `1779463` too, before the
  page reader went back to reading stdout alone. The alignment runner's log is at `2bc2960`
  and names `pages_read.R md5 3f66eb47…`; the file is `ae124521…` now. By the logs' own README
  ("only a log that says it was is evidence for that commit") none of the four is evidence for
  the tree under review. Nothing is broken: run in a clone at `5458472` from a tree as
  committed, the references check ends `PASS` (125 of 125), the alignment check ends `PASS`
  with the same lines as its committed log but the commit, the references runner ends "25
  defects, 25 failed as expected; ALL AS EXPECTED" (19:06Z to 19:07Z), and the alignment runner
  ends "104 defects, 104 failed as expected; ALL AS EXPECTED". What is owed is the four logs
  made again after the last fix. `planning/active/task_plan.md:104` plans "both checks on the
  committed tree" and the mutation row after the review, and names neither runner.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"
  - **Inside a round-1 fix:** yes

- **[severity: fragile]** `data-raw/references_mutate.R:121, 147, 151` (with
  `data-raw/references_check.R:41`) — the runner finds the check's `bad(` calls by a pattern
  over the file's text, and the comment round 1 added to the check ("They reach `bad()`
  through a variable") is now one of them. Measured: the check's parse tree holds 17 calls to
  `bad`; the runner's pattern matches 18, the 18th on line 41, a comment. It has no text of its
  own, so it is filed under "through a variable" and excused, and the run at HEAD prints "15
  `bad()` calls with their own text and 7 reasons that reach `bad()` through a variable (3
  calls)" where the check has 2 such calls. The verdict is unmoved today; the number the next
  log will carry is wrong by one, and the scan has the two failure directions of its kind: a
  comment that quotes a call with text (`bad("…")`) would be demanded red with "NO REASON
  GIVEN", and a real call the pattern cannot bracket (a literal holding an unpaired parenthesis,
  or nesting past two levels) would be missed with nothing said. `getParseData()` on the check,
  counting `SYMBOL_FUNCTION_CALL` named `bad`, gives the calls; the runner already parses the
  file for `reasons`.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"
  - **Inside a round-1 fix:** yes

- **[severity: fragile]** `data-raw/references_check.R:108-109, 117, 186` — the test the
  message calls "no whole-number offset" (and the row's "a page that is not a whole number")
  is `!is.na(as.integer(x))`, and `as.integer()` on text truncates with no warning and no `NA`.
  Measured through `REFERENCES=` and `REFERENCES_SOURCES=` on copies of the record: a source's
  offset set to `-299.9` ends `PASS`; a row's page set to `306.7` ends `PASS` (read as 306);
  `ends` set to `-1` ends `PASS`, and there `head(lines, -1)` and `tail(lines, -1)` hand the
  whole page to the page-number test. `ends` set to `400` does the same and passes; with the
  offset also moved by one that source's 8 rows still fail, on the quote. The runner's cases
  for this guard plant `""`, `"a few"`, `"yes"` and `"iv"`, none of which is a number that is
  not whole. A test on the text (`grepl("^-?[0-9]+$", x)`), and a small upper bound on `ends`,
  would make the message true.
  - **Rule:** code-check.md "A guard that fails toward pass"
  - **Inside a round-1 fix:** no

- **[severity: fragile]** `research/public.md:22` and `research/references.md:13-14` — two
  sentences say more than the record. `public.md`: "every citation is read (135 rows, none
  contradicted, #67)": 6 of those 135 rows have the verdict `not read` (the 135 are 83
  `supports`, 32 `names the work`, 14 `supports in part` and 6 `not read`), as the same cell
  goes on to say ("four are not read"). Round 1 found this claim in `NEWS.md` and it was
  reworded there; this copy stayed. And "the rows `outside the books`, closure, unseen species
  and the penalty each have a source and a page (12 rows)", repeated in `references.md`'s status
  line ("have a source and a page here"): 11 of the 12 rows have a page; the `bar_refuses` row
  is Morris et al. (2019), read from a text with no pages (`page` empty, the table gives a
  section), and `references.md:149` says `optimiser_code` "has none anywhere we read". The
  numbers in `references.md` otherwise hold against the two CSVs, derived again: 147 rows as
  116 + 19 + 12; 95, 32, 14, 0, 0 and 6 by verdict; 19 distinct `.bib` entries and 25 in all;
  26 works, 24 cited outside `research/`, 19 in the library with 125 rows, 3 outside with 16
  (Morris 6), 4 not read with 6, all in `R/`; 16 versions of record; 14 rows in part as 6, 5
  and 3; every page the prose and the table name is a page of a row.
  - **Rule:** code-check.md "Written data outlives the fix"
  - **Inside a round-1 fix:** no (it is the sibling of one: the same claim, reworded in `NEWS.md` only)

- **[severity: fragile]** `tests/testthat/test-references.R:20, 72` with
  `data-raw/recovery_mutate.R:411-419` and `research/recovery.md` — the branch adds three tests
  and one row, and two of the tests are turned red by no row and can be by none. Run by id in a
  clone at `5458472` (19:17Z): `keys-first NOTICED … 6 failed, 0 errors of 3`, then "1 of 3
  tests turned red under at least one mutation; 2 under none": "every entry of a function's
  references has a row anchored on it" and "every row of the references record names a source
  and is anchored in its file". Neither calls a function under `R/`, which is all a row can
  edit, so the next full run lists both. The repo's rule for that list (`CLAUDE.md:136-137`, "a
  test stays on it only for a reason `research/recovery.md` gives", and the "Every guard shown
  red" row of `research/public.md`) wants a reason there, as the naming-scheme and tagline
  tests have; `research/recovery.md` is not in the diff and does not name them. Round 1's fix
  showed both red by hand on a copy, and that is recorded only in `planning/`.
  - **Rule:** none
  - **Inside a round-1 fix:** no

- **[severity: fragile]** `tests/testthat/test-references.R:72, 79` — "every entry of a
  function's references" is every roxygen line holding `\doi{`. An entry with no DOI is not an
  entry to this test and needs no row. It holds today by count: the `@references` blocks under
  `R/` hold 30 entries and all 30 carry a DOI (enumerated by block and blank line, against the
  test's 30 DOI lines). The first one without is invisible, and the record already holds the
  likely case: Seber (1982), a book with an empty `doi` in `research/references_sources.csv`,
  cited in the prose of `R/pk_fit_removal.R:15` with no entry yet. Enumerating the entries of
  each `@references` block and asking each for a row would hold what the name says;
  `CLAUDE.md:160-161` and `research/references.md:9` repeat "every entry".
  - **Rule:** code-check.md "A proxy is not the property"
  - **Inside a round-1 fix:** yes

- **[severity: fragile]** `tests/testthat/test-references.R:54` — which keys of an article are
  a package's own citation is decided by whether a package of that name is installed
  (`nzchar(system.file(package = k))`). The keys this drops today are `ggplot2`, `peek`, `FSA`,
  `activity`, `overlap` and `iNEXT`; five of the six are in `Suggests`. On a source tree
  without one of them the key is taken for literature and line 57 fails with "cited, with no
  row", where the suite's other tests of suggested packages skip (`skip_if_not_installed()` in
  15 test files). Read from the code, not run: no library here lacks one. `R CMD check` does
  not meet it, since the file skips where there is no `research/`.
  - **Rule:** code-check.md "A proxy is not the property"
  - **Inside a round-1 fix:** no

## Checked and found sound

- `Rscript data-raw/vignette_bib.R` in the clone, against Crossref (19:04Z): five files written,
  `git status` clean, so the committed `.bib` files are what the script writes, and limiting
  the MacKenzie fix to one key changed no other entry. No `.tmp` left.
- The reader block moved to `data-raw/pages_read.R` (`clean()` to `seq_at()`, 24 lines) is
  byte-identical to the block at `4d14dbb`. The comment's two claims about pdftotext hold on
  26.08.0: a page below 1 prints the whole file with status 0 (19 form feeds of 19 pages), a
  page past the end exits 99.
- `devtools::document()` in the clone changes nothing; `recovery_code_digest()` reads parsed
  code, so the three roxygen edits leave the bundles' digests alone.
- `literature` in `data-raw/vignette_bib.R` and `key`/`doi` in
  `research/references_sources.csv` are one fact in two files with no guard between them; they
  agree today (20 keys, 20 DOIs, none differing).
- The page-number half of the references check alone cannot tell an offset one off for 4 of the
  55 cited pages (Ridout and Linkie pp. 1 and 2 at +1; Colwell et al. p. 10 and Hedger et al.
  p. 3 at −1), all small numbers read from three lines at each end of a manuscript or a
  low-numbered article. The quote half was not run on those four; the runner's own case (one
  source one page off) fails on both halves.
- `data-raw/log_name.R` reads `refs/remotes/origin/HEAD` by its full name, tests the issue
  number first, and gives no log where it cannot tell: in a clone of this checkout the checks
  wrote `…_i67_…`.
