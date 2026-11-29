# Code-check round 1 (#67)

Reviewed `git diff 4d14dbb...HEAD` at `56e2580`, on the M4 Max. Probes were run in a clone under the
session scratchpad (`r1/peek`), never in the checkout. The PDFs under `~/Zotero/storage` and
pdftotext 26.08.0 were on this machine, so the references check and the page reader were run.

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md` (132 headings): the index in full. Sections read in full: "A `data-raw/`
  script must load the source tree, not the installed package"; "`system2(stdout = TRUE)` warns
  on a non-zero exit…"; "`$` on a list partial-matches…"; "`nzchar(NA)` is TRUE…"; "Under
  `R CMD check`, tests run from a temp dir against the INSTALLED package"; "A `skip_if_not()`
  skips only its own `test_that()` block"; "`tryCatch()` nests its handlers…"; "`match()` treats
  NA as a matchable VALUE…"; "`strsplit()` drops a trailing empty field…". Opening part only
  (about 28 lines each, long lines cut): "`as.integer("NaN")` is `0`…"; "`read.delim()` quotes by
  default…"; "CSV whitespace…"; "`tempfile()` lives in the session tempdir…"; "Tests that
  silently do not run"; "A `pkg::` call in a test…"; "`sort()` and `order()` collate by
  `LC_COLLATE`…"; "A URL handed to a reader…"; "`paste()` with a zero-length argument…";
  "`sub()` takes one replacement…"; "`deparse()` re-encodes non-ASCII…"; "Rscript reads a script
  as it runs…". 111 headings not read beyond their index line.
- `code-check-shell.md` (75 headings): the index in full; no section read (the diff holds no
  shell script; the Python runner's two new lines call nothing new). 75 not read.
- `code-check-spatial.md` (98 headings): the index in full; no section read (no spatial code in
  the diff). 98 not read.
- `code-check.md` (38 headings): the index in full; the prose of all 14 H3 under `## Mechanisms`
  (table rows skipped); "Extracted PDF text carries corrupted glyphs…", "Verify PDF links from
  the annotations…" and "Documentation Staleness" in full; the first 60 lines of "An assertion
  that matches an interpolated value cannot see the claim around it". 20 not read beyond their
  index line.

## Findings

- **[severity: bug]** `data-raw/vignette_bib.R:63-64, 81-85, 135` — the `fixes` row for Chao
  (1987)'s pages cannot do what the comment at lines 57-58 says a row does ("A row whose `from`
  is not in the field stops the run: Crossref has changed its record"). `fixed()` tests
  containment (`grepl(from, value, fixed = TRUE)`), and this row's `to` (`783--791`) contains its
  `from` (`783`). On the day Crossref corrects its record to `783-791`, line 135 makes it
  `783--791`, the guard finds `783` in it and passes, and `sub()` writes `783--791--791` into
  `removal.bib` and `richness.bib`, which the two articles print. Measured with the script's own
  `fixed()`: input `783` gives `783--791`; input `783-791` gives `783--791--791`; `783-91` gives
  `783--791--91`. The other three rows are safe only because their `to` does not contain their
  `from`. A second way past the same guard: line 135 calls `fixed()` only when Crossref returns a
  `page`, so a record that loses the field skips the row with no stop and the entry is written
  with no pages. The plan's red run ("a fix with a `from` that does not match stops the run")
  could not reach either, since it planted a `from` absent from the field. A fix that holds: for
  `pages` compare the whole field (`identical(value, from)`), or refuse at start-up a row whose
  `to` contains its `from`, and stop when a fix names a field the record does not return.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: bug]** `NEWS.md:17` — "Every citation in the articles and the function
  documentation was read against the page of the work that says it" is not what the record says.
  `research/references.csv` has 6 rows with the verdict `not read`, all in the function
  documentation: `R/pk_diag_boundary.R` 2 (Albert and Anderson 1984), `R/pk_events_group.R` 2
  (O'Brien et al. 2003), `R/pk_fit_removal.R` 1 (Seber 1982), `R/pk_sim_overlap.R` 1 (Best and
  Fisher 1979). `research/references.md` says so itself ("6 could not be read", "Their six rows
  are in the function documentation"). NEWS is public, and it carries the sentence with no
  qualifier.
  - **Rule:** none

- **[severity: fragile]** `tests/testthat/test-references.R:34-49, 52-66` — the test holds one
  row per work per file, and the prose around it says it holds every citation. Measured in the
  clone: one sentence appended to `vignettes/overlap.Rmd`, "A planted sentence nobody read
  against a page [@ridout2009EstimatingOverlap].", leaves all three tests green (81, 14 and 57
  expectations, 0 failed), because line 46 compares the set of keys an article cites with the
  set of keys its rows name, and that key already has rows. Test 3 has the same grain: any row
  for the work in the file satisfies line 62, so a `@references` entry with no row of its own
  passes where the same file has a row for an in-text citation of that work. So a new claim
  attributed to a work the file already cites is read by nobody and nothing reddens. The
  sentences that say otherwise: `CLAUDE.md:160-163` ("Every citation it makes … has a row …
  fails on a citation with no row"), the test's own header lines 4-5 ("a citation added to an
  article … has a row"), `data-raw/references_check.R:22-24` ("That every citation in the
  articles and the documentation has a row … tests/testthat/test-references.R holds those"),
  `research/references.md:8-9` ("every citation held to a row by") and `research/README.md:20`.
  The plan's decision 16 says "every cited key", which is what the test does; the prose widened
  it. Either the sentences say "every work a file cites", or the test counts: occurrences of a
  key in an article's prose against that file's rows for the key (today the two counts agree in
  four articles, and occupancy has 3 rows for 2 occurrences of `mackenzie2005DesigningOccupancy`,
  so the comparison would be rows >= occurrences).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `data-raw/references_mutate.R:117-118` (and line 7, and
  `data-raw/logs/references/README.md:15-16`, "It ends by holding every failure the check can
  report to the cases") — the closing enumeration parses the `bad(` calls from the check, but
  the reasons that reach `bad()` through a variable are a typed list of six, and the check can
  report a seventh: `page_text()`'s "no PDF for <work> under ZOTERO_DIR/storage"
  (`data-raw/pages_read.R:41`), which `page_of()` catches and hands to `bad()` exactly as it does
  "has no page" and "pdftotext failed". No case plants it and nothing requires it red, so the
  log's "15 `bad()` calls … and 6 reasons …; 20 seen red" and the findings' "20 of the check's 21
  failures" are each one short. Measured in the clone: with one attachment renamed in a copy of
  the sources (`REFERENCES_SOURCES=`), the check prints two `FAIL … p. 1796: no PDF for
  tyre_etal2003ImprovingPrecision under ZOTERO_DIR/storage` lines and exits 1, so the failure is
  real and works; it is the runner's claim of completeness that is not held. The list is a second
  copy of a fact the check and the reader own: a reason added to either later is not required
  red either. A case that plants a missing file, and the reasons read from the `stop(` calls of
  `pages_read.R` and the strings `numbered()` and `on_page()` return, would close it. (The same
  runner shows two of the three arms of the "no whole-number offset, no `ends`, or a `folio`"
  message; the `ends` arm is not planted.)
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `data-raw/references_mutate.R:23-27` — the runner's log says "the
  working tree is as committed" when `git status` fails. Its `git()` pastes whatever
  `system2()` returned and never reads the status attribute, so a failed call is the empty
  string, which line 27 reads as a clean tree; `HEAD` prints empty the same way. Measured: the
  three lines run in a directory git does not know print `HEAD []` and "the working tree is as
  committed". The check it drives (`references_check.R:59-71`) and the Python runner beside it
  both have the third state ("of unknown state (git status failed)"). The logs' README makes
  that line the test of whether a log is evidence ("only a log that says it was is evidence for
  that commit").
  - **Rule:** code-check-r.md "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires" ; code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `data-raw/pages_read.R:43-49` — the page reader now merges
  pdftotext's stderr into the page's lines (`stderr = TRUE`), for a reason the comment at line 43
  gives and a measurement does not bear out: "an error line, with status 0, for one past the
  end". On pdftotext 26.08.0, the version both logs name, `-f 99999 -l 99999` on `BDA3.pdf`
  prints the `Command Line Error` line and exits 99, from the shell and through `system2()`
  (`attr(out, "status")` is 99), so the status test alone already stops it. (The other half of
  the comment holds: `-f 0 -l 0` prints the whole file, 505 lines, with status 0.) What the merge
  costs is that any `Syntax Warning` or `Syntax Error` poppler writes for a page, with status 0,
  becomes lines of `txt`: the lines the folio is read from (`ends` is 1 for both books of the
  alignment check, so one line at the top displaces the running head) and the words the quote is
  looked for in. Before the move the alignment check read stdout alone. None of the 20 PDFs the
  two checks read writes anything to stderr today (measured, each whole file), so nothing is
  wrong now; it is a false failure waiting for a PDF or a poppler that warns. Reading stdout
  alone and testing the status keeps both.
  - **Rule:** code-check.md "A wrapper's exit is not the work"

- **[severity: fragile]** `research/references.md:18` — "the five `.bib` files hold 19
  literature entries" counts distinct works, and the files hold 25. Counted from the files:
  `multiscale.bib` 4, `occupancy.bib` 6, `overlap.bib` 4, `removal.bib` 7, `richness.bib` 4; 19
  distinct keys. The record has one row for each distinct entry, in one file (2, 6, 3, 5 and 3
  rows), so six entries have no row for their file: Morris et al. in `multiscale.bib`,
  `overlap.bib` and `removal.bib`, MacKenzie and Bailey in `multiscale.bib`, Kellner et al. in
  `removal.bib`, and Chao (1987) in `richness.bib`, which is one of the two files this branch's
  page fix changed. The copies are the same text, written from one Crossref answer, so nothing
  unread hides there; the sentence, and line 64's "A reference entry is a row", should say one
  row per distinct entry. The other counts in the file were derived from the two CSVs and hold:
  147 rows, 116 + 19 + 12; 95, 32, 14 and 6 by verdict; 26 works, 19 in the library with 125
  rows, 3 outside with 16, 4 not read with 6; 16 versions of record; 14 rows supported in part
  as 6, 5 and 3.
  - **Rule:** none

## Checked and found sound

- The page-number check tells a page from its neighbour: with every source's offset moved by one
  either way and each row's page moved to match, no source has all its pages pass (probe over
  the 55 distinct cited pages of the 19 works).
- The checksums the two planted-defects logs record match the scripts at `56e2580`, and nothing
  the alignment check cites moved after its logged run at `1779463`.
- `recovery_code_digest()` reads parsed code, so the three roxygen edits under `R/` leave the
  bundles' digests as they were.
