# The guards this branch adds, each held to the property its words claim (#67)

Rounds 1 and 2 of the branch review each found guards that test a stand-in for what their
words say: a substring for "this sentence has a row", a `\doi{` line for "this is a reference
entry", an installed package for "this key is a package's citation", `as.integer()` for "a
whole number", a pattern over a file's text for "a call of `bad`". Round 2 found four of them
inside round 1's fixes, so a quiet round cannot end the review. This is the enumeration that
does: every guard the branch adds, read from each file's parse tree, with the property its
message or its documentation claims and what its code tests.

The candidate set is every call of `expect_*`, `stopifnot`, `skip_if_not`, `bad`, `stop`,
`quit` and the two `structure(NA…)` returns in the six files the branch wrote or rewrote
(`tests/testthat/test-references.R`, `data-raw/references_check.R`,
`data-raw/references_mutate.R`, `data-raw/vignette_bib.R`, `data-raw/pages_read.R`,
`data-raw/log_name.R`): 59 calls at the commit of round 2's fixes, listed by
`utils::getParseData()` and not from memory (20, 21, 4, 9, 3 and 2).

**Verdicts:** `is` (the code tests the property), `was a stand-in` (fixed in the round
named), `stand-in, stated` (the code tests less than the property and the file says so where
the guard is described).

## tests/testthat/test-references.R (20)

| guard | property claimed | what the code tests | verdict |
|---|---|---|---|
| skip where `research/references.csv` is absent | the tests run from a source tree | the file exists under the package root | is |
| `stopifnot(sum(is_lit) == 1L)` | `literature` is written once | one top-level assignment to that name in the parse tree | is |
| rows > 0; works are sources; no source twice; each row's file exists; no blank anchor | the record is well formed | each directly | is (5) |
| anchor on no line | a row's words are still in its file | fixed-string count of lines holding the anchor is 0 | is |
| anchor on more than one line | a row says which sentence it read | that count is above 1 | was a stand-in (round 2: any row's anchor on the line passed a second sentence ending as a cited one does) |
| a key neither in `literature` nor a package | every cited key is literature or a package's own citation | the key is in `literature`, read from the script that writes the `.bib`, or in DESCRIPTION's `Package`, `Imports`, `Suggests` | was a stand-in (round 2: "a package" was "installed here") |
| a cited key's DOI in two files | `literature` and the record's sources agree | equality of the two DOIs, an absent source row failing | is (added round 2) |
| cited with no row; a row for a key not cited | the set of works an article cites is the set its rows name | set equality both ways | is (2) |
| a citing line with no row anchored on it | every citing line has its own row | for each prose line and each literature key the package's reader finds on it, a row for that key whose anchor is on that line; with anchors unique, the row is that line's | was a stand-in (round 1: one row per work per file) |
| `citing > 0`; `found > 0`; `length(articles) > 0` | the loops ran | each directly | is (3) |
| a reference entry with no row anchored on it | every entry of a function's references has a row | each entry of each `@references` block, read from the tag (text on the tag's own line included) to the next tag and cut at blank roxygen lines, holds a row's anchor | was a stand-in (round 2: an entry was a `\doi{` line; this round: a tag with text on its line was skipped) |
| an entry's DOI is no source; no row for the work its DOI names | an entry with a DOI is read as that work | the DOI is in the sources, and a row anchored on the entry is that work's | is (2) |

**Stand-in, stated:** two entries with no blank line between them read as one entry, so a
second with no DOI would be covered by the first's row; and a mention of a work by author and
year in prose has no key. The file's header and `CLAUDE.md` say the second; the first is here.

## data-raw/references_check.R (21)

| guard | property claimed | what the code tests | verdict |
|---|---|---|---|
| four `stop()`s (not the root; no pdftotext; either file's columns) | the run can start | each directly | is (4) |
| no row; a source twice; a row twice; a verdict outside the set; a work that is no source; no claim; a source no row names | the record's shape | each directly | is (7) |
| no attachment and a copy that says neither | a work outside the library is declared as that or as not read | the `copy` text starts with one of the two phrases | is, by a convention the message states |
| no whole-number offset, no `ends` from 1 to 9, or a bad `folio` | the source can be read | the text is digits (with a sign for the offset), `ends` one digit above 0, `folio` one of two words | was a stand-in (round 2: `as.integer()` cut "-299.9" and took `ends = -1`) |
| the book's offset in two scripts (2) | one fact agrees in both | the alignment check's line is found once, and its file and offset equal this record's | is (2) |
| `not read`, and the work is in the library | a library work is read | directly | is |
| no quote, or a page that is not a whole number | a library row has a page and a quote | the quote is not blank; the page is digits, or blank for a title page | was a stand-in (round 2: "306.7" read as 306) |
| a page that cannot be read | the page is in the file | the reader's `stop()`s, each planted | is |
| the page's number or the quote fails (one call, four reasons) | the row's page is the page read, and the words are on it | the printed number in the first or last `ends` lines, or a neighbour's own; the quote's word runs, in order, in either reading of the page, punctuation and symbols not compared | stand-in, stated (the header: the number alone does not place a row, the quote does; and "its words, in order, in one run") |
| a verdict on a work not read; `not read` on a work that was | the verdict agrees with the copy | directly | is (2) |

## data-raw/references_mutate.R (4)

| guard | property claimed | what the code tests | verdict |
|---|---|---|---|
| not the root; `reasons` not assigned once; a `stop(` of the reader not read | the runner reads what it says it reads | each directly | is (3) |
| exit 1 unless all as expected | every case failed as planted and every failure the check can report was seen red | each case's exit and FAIL text; every call of `bad` from the check's parse tree; every reason from the check's `reasons` and the reader's `stop(`s | was a stand-in (round 1: a typed list of reasons; round 2: a text pattern that counted a comment) |

## data-raw/vignette_bib.R (9)

| guard | property claimed | what the code tests | verdict |
|---|---|---|---|
| a fix that no longer applies | Crossref still returns what the row mends | the row's `from` is in the field, and is the whole field where its `to` holds its `from`; an absent field is empty | was a stand-in (round 1: containment alone passed a corrected record) |
| Crossref answered other than 200 | every entry came back | the status, after `tries` requests on a 429 | is |
| no citation in an article; a key neither a package nor in `literature` | every key can be written | each directly; a package is one installed, which the entry is then written from | is (2) |
| `fixes` names a text twice, a key no article cites, or another field | the table has no dead or doubled row | each directly | is (3) |
| a write that fails | no file is changed | the temporary files are removed and the run stops before any move | is |
| a move that fails | all five files or none | a failed move names the files not moved | stand-in, stated (the header: a move that fails partway is the one way left to a half-rewritten set) |

## data-raw/pages_read.R (3) and data-raw/log_name.R (2)

| guard | property claimed | what the code tests | verdict |
|---|---|---|---|
| no PDF; a page below 1; pdftotext failed | the page asked for is the page read | the file exists; the index is 1 or more; pdftotext's status | is (3) |
| HEAD is detached | no branch names the run | no symbolic ref | is |
| a branch with no issue number | the log's name is safe from another run's | the branch's name does not start with digits and a dash, and is not the default | stand-in, stated (a branch named `2026-plan` would read as issue 2026: the rule is the repo's `<N>-slug` convention, said in the file's header) |

## Count

59 guards, tallied from the tables: 48 test the property (16, 18, 3, 7, 3 and 1 by file, in
the order above); 8 tested a stand-in and are fixed (4, 2, 1 and 1: the citing line, the
anchor's line, the package key and the reference entry; the two whole numbers; the runner's
enumeration; the fix that no longer applies); 3 test less than the property and say so beside
the guard (the page-and-quote call, the move, the branch's name). None is left testing a
stand-in in silence.

Beside the guards, two sentences were stand-ins of the same kind and are fixed: "every citation
was read" (NEWS in round 1, `research/public.md` in round 2), where six rows are `not read`.
