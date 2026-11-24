# Plan review for #67 (backlog move 2: the references)

Spawned 2026-11-24T17:57Z as an unnamed `Plan` agent, read-only, beside Phase 1; returned
2026-11-24T18:09Z. It read the plan against #67, #62, #60, #54 and the code. Its findings are
below in its own order, each with what a probe showed and what was done. The agent could not
write, so this file is written by the session from its reply.

## Blocker

**B1. The store on this machine holds none of the detection literature.** The only
`statistics.duckdb` on disk is in a knowledge worktree, md5 `75f15d9a…`, the four-document
store of #18.
*Probe:* true of the disk, and already past: before the review returned, the store was
pulled from the bucket with `cred::crd_store_connect("statistics", source = "s3://fresh-bc/rag/")`
into the session's scratch folder: 32 documents, 11,182 chunks, md5
`4e2d930649fb1c1d7257781370522fca`, a test query all `hybrid`. *Done:* the pre-flight box now
names where the store comes from and the counts expected.

**B2. The page reader has to change for journal PDFs; decision 9 only moves it.** The folio
rule finds no number on the first page of three papers, and on no page of a Wiley download,
whose first line is a "Downloaded from" notice. With a negative offset a page below the
article's first gives a page index under 1, and `pdftotext` then returns the whole document
with status 0.
*Probe:* both reproduced. `pdftotext -f -5 -l -5` on `chao1987.pdf` prints 469 lines against
53 for page 1; a page past the end prints an error and exits 0.
*Done:* `data-raw/pages_read.R` lets a source say how many lines at each end hold its number
(`ends`) or that its copy prints none (`folio = FALSE`), and reads a page again in reading
order for two columns; it now stops on a page index outside the file. The references check
holds a page that prints no number by its neighbour's, and a wrong offset is one of its
planted defects.

## Gap

**G1. Phase 4's "the check gains the papers as sources" under-counts.** Eleven places in the
alignment check misread a paper citation: the citekey class has no hyphen; the prose form is
hard-coded to the two books and their chapters; every source must be cited and have one line
under "The pages read"; the fixture and the runner's page counts shift; `list_rx` admits two
lines; a DOI reads as a number to the number tripwire; a title in quote marks near a page
fails the quote-mark rule; `p 0.3` reads as a page; a page past a short PDF's end is a
`stop()`; the "electronic edition" filter is BDA3's alone; each new `bad()` needs a case.
*Probe:* read against the check; each is as described. *Done:* this is the fork below.

**G2. Decision 9 against the runner's run modes.** A `source()` relative to the working
directory works in both modes, and the worktree cases need `pages_read.R` committed first.
The runner's md5 line and its docstring ("the check's four `stop()` calls") assume one file.
*Probe:* the run made after the commit (`d8cf6c9`) started every case. *Done:* the runner's
md5 line names both files and its docstring says where the two moved `stop()` calls are.

**G3. Decisions 10 and 11 contradict, and free copies have no home.** A rule that every row
has "a page it can read" fails a row honestly written as having no source, and a work read
from a free copy is under no `ZOTERO_DIR/storage`.
*Done:* a row with no source says so in fixed words the check accepts; works read outside
the library are a named list in the references check, with no page held.

**G4. The landed #54 rule misreads a local clone.** A clone of a checkout that sits on
`67-…` has `origin/HEAD` on that branch, so the run writes main's name.
*Probe:* reproduced in a clone: `origin/HEAD -> origin/67-…`, and the script printed
`log: …/20261124_bayesian_alignment_check.txt`. *Done:* the issue number is tested first.

**G5. Parts of #60 with no box.** Step 1's check of each `.bib` entry; `NEWS.md`'s two
author-year attributions; a page that does not support a sentence without contradicting it;
package keys; a whole-work attribution.
*Done:* a box for the `.bib` entries against each PDF's title page; `NEWS.md` joins decision
5; the verdicts are a fixed set that has `does not say it` and `names the work`; package keys
are not rows, by rule.

**G6. Keys.** The articles' keys are not the library's, and BDA3's offset would be written in
two scripts. *Done:* the record carries both keys; the references check reads BDA3's offset
out of the alignment check's text and fails if its own differs.

**G7. Line citations nothing holds.** 38 `file:line` citations in the alignment file's prose,
23 below a `@references` block, and `visits_independent` anchored to a roxygen line.
*Done:* a box in Phase 5: documentation fixes keep their line count where they can, and the
prose citations of each edited file are read again by hand.

**G8. The references check is not in CI.** Moves 3 and 6 edit files its rows anchor.
*Done:* the half that needs no PDF (every cited key has a row, every anchor is in its file)
is a test, `tests/testthat/test-references.R`, skipped where `research/` is not reachable;
the script holds the pages and quotes.

**G9.** `data-raw/vignette_bib.R`'s header still gives "not filed there yet". *Done:* a box.

## Ordering

- **O1.** No box reruns the alignment check after Phase 5's edits. *Done:* added.
- **O2.** Lint and tests before `/code-check branch` and the merge. *Done:* reordered.
- **O3.** A planted-defects log redirected into the tree makes its own run "NOT as
  committed". *Done:* the run writes to the scratch folder and the log is copied in after.
- **O4.** The store pre-flight first. *Done* (B1).

## Assumption

- **"36 planted defects" is wrong:** 104 defects, 59 reportable failures. *Probe:* the last
  log's last line. *Done:* corrected in the plan.
- **The digest claim is right** (`R/recovery.R:317`, and a test asserts it).
- **"Nothing in `recovery_mutate.R` or `tests/` names a file this move edits"** is wrong as
  worded: the table names 26 files under `R/`. No row's text holds a `#'` line, and no test
  reads documentation, an article, a `.bib` or the README. *Done:* reworded.
- **Decision 5 was gated unsized:** four works cited under `R/` are in no article.
- **Decision 10's rule reaches move 4:** by verdict, every `outside the books` row move 4
  adds needs a literature entry. *Done:* part of the fork below.

## Acceptance

- Phase 1: not shown, an unknown key in a later article stopping before any write. *Done:*
  shown and added to the findings.
- Phase 2: the proof of the move should be the runner's own last line. *Done.*
- Phase 3: a row without a quote is held only by its page. *Done:* every row with a page has
  a quote, and the check fails one without.
- Phase 6: no rule for when #8's row is met, or whether the pull request closes #60.
  *Done:* the row is met when no row of the record is `not read`; until then the pull request
  relates to #60 and the backlog's state cell says what is owed.

## Scope

The reviewer's view: not one reviewable pull request. Phase 1 could merge now; Phase 4 should
be its own issue naming move 2, since it alone changes the guarded check's logic and its
harness, and move 4 opens by consolidating the same file (#64).
*This is the owner's:* asked 2026-11-24, in chat, with three choices, and written under
`## Open decisions` in `task_plan.md`. Phases 2, 3 and 5 do not wait on it.

## Found by the run the review asked for, not by the review

The planted-defects run at `d8cf6c9` ended `104 defects, 103 failed as expected`. The one
case, "a model named that the package does not list", plants `models <- c("occupancy",
"multiscale")` and expects the check to say the package lists no such model. Since #11 merged
the package does list it. A run at `origin/main` in a clone decides whether this predates the
branch (`findings.md`).
