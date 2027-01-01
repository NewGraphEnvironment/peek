# What each branch learned: the references and the reads

**Verified:** 2026-12-29 (the lessons then standing, against the old text and the tree, nothing re-run); those added since are as their branches wrote them; the numbered lessons of #56 and #80 added 2027-01-01 from #185's body · **Issues:** #52, #55, #56, #67, #68, #69, #80 · **Produced by:** #132 (the lessons consolidated), #185 (split by topic)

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
- **A model that adds to code every model shares can make the pattern file untrue:** read the
  pattern's rows on the shared code it changed, add a row for each choice none holds, and find every
  copy of the pattern's count of rows. (#80, 2027-01-01)
- **Write a read's research file to the research check's line (3,000 words outside tables) from the
  first draft,** since each sentence cut later is one a reviewer has to find gone. The table, which
  the check does not count, carries what the code does; the prose carries only the argument for a
  verdict. (#80, 2027-01-01)
- **Run the check one model at a time while working** (`data-raw/bayesian_alignment_check.R <model>`
  writes no log): renumber rows that only moved from its "cites X but its anchor is at Y" lines, and
  read again against the code a row whose anchor is gone or whose setting changed. (#69, 2026-11-26)
- **When the other of two moves merges first, the read is made again, not only renumbered:** carry
  `main`'s renumbered citation cells into the pattern file by row id, restate the rows whose setting
  changed, add and remove rows as the code did, each new row's page read in the book, have one
  reader read the re-read in a clone, and write the logs last. (#69, 2026-11-26)
- **"Neither book says X" is searched with a word family over both books' whole text,** each hit
  read on its page, and the words searched are said. An earlier read's "outside both books" is only
  the reach of that read's search, so the next read that meets the topic searches again. A sentence
  found short of a page twice is cut and its passages listed once in an issue. (#69, 2026-11-26;
  #80, 2027-01-01)
- **A passage already known to bear on a question tests a search for it only if one of the search's
  own words is on its page:** read the page for them, and where none is there, add a word family
  that finds it. (#80, 2027-01-01)
- **A log that names a file's md5 is written after the last commit that changes the file,** and a
  closing step holds each log's md5 to its file. (#69, 2026-11-26)
- **Find a book's page with cred before writing a script:** `cred::crd_pdf_ext_txt()` reads a PDF by
  page and `crd_pdf_srch_clm()` scores a paraphrase against pages; `crd_search()` gives no page from
  a store built before cred#56, as knowledge's `statistics` store was. (#69, 2026-11-26)
- **File the issue a `should change` row names before writing the row:** the check wants its number.
  (#52, 2026-11-27)
- **Run each sentence of an issue the read files before filing it** (two of four drafts held a
  sentence nothing measured), and one about a page against that page. (#56, 2026-12-31)
- **A sentence that one thing came before another rests on the order of the commits and the plan of
  the time,** not on a comment or a research file that says so, "written before its run" included:
  read `git log --reverse -S<name>` for the order of the commits, and the archived plan of the issue
  that built it for what no commit shows (a prototype's fits, exploratory runs). (#56, 2026-12-31;
  #80, 2027-01-01)
- **Anchor no row at a line that holds a failure call:** the planted-defects runner reads
  `bad("...")` in an anchor's text as a failure the check can report. (#56, 2026-12-31)
- **An anchor added to hold a constant's line goes on a row that says something of that line;** a
  constant written over several lines needs every line holding a value anchored, counted by parsing
  the file. (#56, 2026-12-31)
- **A row of the alignment check has one file:** a plan that names a row's anchors checks each
  anchor's file against the row's, and a line of another file goes on a row of that file. (#80,
  2027-01-01)
- **A row that says what a help page says is written from the help's own lines,** read before the
  commit. (#80, 2027-01-01)
- **What the tests "write out from the papers" is read from the tests' code and the rows of
  `research/references.csv`,** not from the test file's header comment, which can credit a formula
  to the papers where the code takes it in the wrapped package's arrangement. (#80, 2027-01-01)
- **A run's file with no `model` column joins a model's numbers by `csvs_own` only where it is small
  and holds a number of the finished research file that is in no other pool:** measure the share of
  three-decimal values the pool then covers, and show the check red with the file taken out. A
  number the check passes is not thereby held to its source, since it can be in the pool by another
  cell's chance: hold such a number in the branch's closing list (the list that ends its review
  loop, `lessons_articles.md`). (#56, 2026-12-31; #80, 2027-01-01)
- **A work whose PDF cannot be had is read from a note in the library holding its abstract,** and its
  sources row's copy starts "a note in the library", as `test-references.R` requires. (#55, 2026-12-01)
- **A rewrite of a file strands the references rows anchored in it, and CI cannot see it,** since
  `test-references.R` skips without `research/`: run it from the source tree after editing an
  anchored file. (#55, 2026-12-01)
