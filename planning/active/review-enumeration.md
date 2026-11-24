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

## Count, as round 3 corrected it

At the commit of round 2's fixes (`3e63835`) the candidate set by the rule above was 61 calls,
not the 59 this file first said: it left out `quit(status = 1L)` at the end of
`data-raw/references_check.R` and a `stopifnot()` in `data-raw/references_mutate.R`, both of
which test what they say. Round 3 found the first tally's closing sentence untrue ("none is
left testing a stand-in in silence"): the two tests about lines spoke of sentences, and one
verdict here (`HEAD is detached`) held only as this file reworded it.

## After round 3: the sentences, not only the guards

Round 3 named the wider mechanism: **a sentence that was never run over the things it names.**
A guard that tests a stand-in is that mechanism where it lands on a guard, and it explains 8
of the 15 findings of rounds 1 and 2; the other 7 were sentences. Each fix had swapped in a
nearer index and written a new sentence about it, no more executed than the old one. Round 3
ran 23 sentences that state a quantity or a scope, and 7 of the sets the guards walk
(`review-round3.md`, "Mechanism"), and found 10 sentences that do not hold. So this round's
fixes cut sentences back to what was run, and say what is not held where the guard is
described, in place of a seventh rewording.

What was done with each row of round 3's two tables, and how each is re-run:

| round 3's row | verdict there | now |
|---|---|---|
| `research/recovery.md`: no row can reach two of the tests | does not hold | a row does: `refs-entry` rewords a reference entry under `R/`; the paragraph says which test each row reaches, and that only the `.bib` test reads nothing under `R/` |
| "Every citation … read against the page" in four places | does not hold | reworded in each: "the citations … wherever a copy of the work could be had"; `git grep -i "every citation"` outside `planning/` finds only `R/utils.R`'s comment on citation keys |
| "each with its source" in the alignment file | does not hold | "with its source where the store has one" |
| a row "with the page that says it" (`CLAUDE.md`) | does not hold (15 rows have no page) | the sentence is gone; the paragraph says what the test fails on |
| the check holds "each" or "every" page and quote, in three places | does not hold (125 of 147) | "the page and quote of each row for a work in the group library" |
| "one row per citation, with its page, the words on it" | does not hold | "with a verdict and, where the work was read, its page and words from it" |
| "Every quote and every anchor they returned was then held" | does not hold | "every anchor they returned, and every quote from a work in the library" |
| Morris et al.: "its six rows name a section" | does not hold (5 of 6) | "five of its six rows name a section; the sixth is its `.bib` entry's" |
| a row "says which sentence it is about" | does not hold (the unit is the line) | the test's header, its comments and `CLAUDE.md` say line, and list the three changes a line cannot see |
| what no test sees: "a function's prose, the README or NEWS" | the list is short | the test's header and the write-up list an article's prose too, a change beside an anchor, and two entries with no blank line between them |
| "one row for each distinct `.bib` entry" | holds, held by nothing | held: a fourth test, shown red with the 19 rows removed and with one removed |
| a package key: installed in the script, in DESCRIPTION in the test | holds, held by nothing | one rule: both read DESCRIPTION |
| the runner "ends by holding every failure the check can report" | holds less one | the README says each is seen red or excused in `unreached` with its reason |
| `vignette_bib.R`: a 429 waits "10 s a try" | does not hold | "10 s more each try" |
| `log_name.R`: "HEAD is detached" where git cannot answer | the reason printed is wrong there | a third state, "git did not answer here", shown from a directory outside any repository |
| the runner reads the reader's `stop(`s by a text pattern | fails toward refusal | read from the parse tree, as the calls of `bad` are |
| the 13 rows that hold | holds | unchanged; the record's numbers derived again at this commit: 147 rows as 116 + 19 + 12; 95, 32, 14, 6; 26 works, 19 in the library with 125 rows, 3 outside with 16, 4 not read with 6; 15 rows with no page and 6 with no quote; 129 of 135 citations read; 11 of the 12 rows of the last section with a page; 16 versions of record; 25 `.bib` entries as 4, 6, 4, 7, 4 |

The guards at this commit, by the same rule with `quit` and `stopifnot` counted in every file:
66 calls (24, 22, 5, 10, 3 and 2). The five added since the first tally are the four of the
`.bib` test and the script's stop on a package that is not installed; each tests what its
message says. Of the first tally's verdicts, two change: the citing-line and one-line tests
are `stand-in, stated` (a line for a sentence, said in the test's header), and `HEAD is
detached` is `is` now that git's silence has its own reason.

What stays unheld, and is said where the guard is described: a work named by author and year
in prose; a change beside an anchor; two reference entries with no blank line between them; a
page's number alone; a quote's punctuation; a move of a `.bib` that fails partway; a branch
whose name starts with digits that are not an issue; a page or quote of a work outside the
library.

## After round 4: the last fix, sentence by sentence

Round 4 was pointed at round 3's fix first. It listed the 27 sentences that fix added or
reworded that state a quantity or a scope and ran each (`review-round4.md`, "The sentences of
round 3's fix, each run"): 20 hold, and its five findings are the rest, all `fragile`, none a
bug. One of them was a row of this file: the references logs' README was recorded above as
reworded and had not been (the edit did not land and was not read back). Every edit of this
round was read back from the file after it was made.

| round 4's finding | now |
|---|---|
| copies of sentences round 3 named and did not change: the references logs' README ("every failure the check can report"; "confirms the page carries its printed number"), and two places that list two no-log states where `log_name.R` has three | the README says each failure is seen red or excused in `unreached`, and sends the reader to the script's header for what places a page; the other two send the reader to `log_name.R`'s header and list no cases of their own |
| the list of what the test cannot see was short by two: a key in a caption written in a chunk, and the later lines of a reference entry | the header gives the list as the cases met so far and names both; `CLAUDE.md` and the write-up point at the header and give no list of their own |
| the runner held a reader's `stop()` to its first string | every string of the call, as a call of `bad` is; round 4's plant (a fourth `stop()` opening as another does, reached by no case) ends `NOT AS EXPECTED` |
| the fourth test's premise, that a key is one text in every `.bib`, was held by nothing | the test fails on a key whose entry differs between two files; round 4's plant (one copy's title changed) fails it |
| `research/README.md`: "where the work was read, its page and words from it" (132 of 141 read rows carry a page) | "words from it and the page they are on where the copy has pages" |

This round's fixes add no sentence of the kind the rounds kept finding untrue: two lists are
replaced by a pointer to the one place that holds them, one clause is cut to the record, and
two are code, each run against the reviewer's own plant.

## How the review ended

Four rounds: 7, 8, 5 and 5 findings, 25 in all, 3 of them bugs (rounds 1 and 3), every one
fixed. Rounds 2, 3 and 4 each found most of theirs inside the round before's fix, so the
review ends on an enumeration and not on a quiet round. The enumeration is round 3's two
tables (23 sentences and 7 guard sets) and round 4's (27 sentences of round 3's fix), 57 rows,
with each row that did not hold fixed and run again above, and the 66 guard calls the branch
adds. A fifth reviewer was not spawned: round 4's findings were of falling weight (no bug, no
guard that passes what it should fail outside the two it planted), and its own tables are the
measurement that the sentences now stand on what was run.
