# What each branch learned: the references and the reads

**Verified:** 2026-12-29 against the old text and the tree (nothing re-run) · **Issues:** #52, #55, #56, #67, #68, #69 · **Produced by:** #132 (the lessons consolidated), #185 (split by topic)

Read the topics a piece of work touches before its plan, a long run, or a review of a write-up.
[`lessons.md`](lessons.md) holds models, tests, readers, git and the machines,
[`lessons_results.md`](lessons_results.md) logged runs and choices on results, and
[`lessons_articles.md`](lessons_articles.md) articles and their review.
A branch adds its lessons under the topic that fits, each ending with its issue and date; the
working rules every model follows stay in `CLAUDE.md`.
The story behind a tag is in `planning/archive/`, under the issue's directory, or, where it has
none, the directory of the move that built it (#55 under #71's, #59 under #131's, #153 under
#155's).

## The references and the reads against the two books

- **A clone used to show a script red is named `peek`:** `citation("peek")` under
  `pkgload::load_all()` reads the checkout's parent directory as the library. (#67, 2026-11-24)
- **Run the alignment check's planted defects after a change to what they plant.** (#67, 2026-11-24)
- **The citation check holds the table, not the prose beside it:** after renumbering from its output,
  read every `file:line` and bare `:line` in the alignment file's prose against the code.
  (#68, 2026-11-25)
- **A model's read is its own file, edited in the file** (`research/bayesian_alignment_<model>.md`);
  a choice made in a file every model shares is read once, in the pattern file, so a choice whose
  code moves to shared code leaves the model's file. (#69, 2026-11-26)
- **Run the check one model at a time while working** (`data-raw/bayesian_alignment_check.R <model>`
  writes no log): renumber rows that only moved from its "cites X but its anchor is at Y" lines, and
  read again against the code a row whose anchor is gone or whose setting changed. (#69, 2026-11-26)
- **When the other of two moves merges first, the read is made again, not only renumbered:** carry
  `main`'s renumbered citation cells into the pattern file by row id, restate the rows whose setting
  changed, add and remove rows as the code did, each new row's page read in the book, have one
  reader read the re-read in a clone, and write the logs last. (#69, 2026-11-26)
- **"Neither book says X" is searched with a word family over both books' whole text,** each hit read
  on its page; a sentence found short of a page twice is cut and its passages listed once in an
  issue. (#69, 2026-11-26)
- **A log that names a file's md5 is written after the last commit that changes the file,** and a
  closing step holds each log's md5 to its file. (#69, 2026-11-26)
- **Find a book's page with cred before writing a script:** `cred::crd_pdf_ext_txt()` reads a PDF by
  page and `crd_pdf_srch_clm()` scores a paraphrase against pages; `crd_search()` gives no page from
  a store built before cred#56, as knowledge's `statistics` store was. (#69, 2026-11-26)
- **File the issue a `should change` row names before writing the row:** the check wants its number.
  (#52, 2026-11-27)
- **Run each sentence of an issue the read files before filing it:** two of four drafts held one
  nothing measured. (#56, 2026-12-31)
- **"Written before its run" rests on the order of the commits** (`git log --reverse -S<name>`),
  not on the comment that says so. (#56, 2026-12-31)
- **Anchor no row at a line that holds a failure call:** the planted-defects runner reads
  `bad("...")` in an anchor's text as a failure the check can report. (#56, 2026-12-31)
- **A run's file with no `model` column joins a model's numbers by `csvs_own` only where small:**
  measure the share of three-decimal values the pool then covers. (#56, 2026-12-31)
- **A work whose PDF cannot be had is read from a note in the library holding its abstract,** and its
  sources row's copy starts "a note in the library", as `test-references.R` requires. (#55, 2026-12-01)
- **A rewrite of a file strands the references rows anchored in it, and CI cannot see it,** since
  `test-references.R` skips without `research/`: run it from the source tree after editing an
  anchored file. (#55, 2026-12-01)
