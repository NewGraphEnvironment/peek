# What each branch learned: articles, write-ups and their review

**Verified:** 2026-12-29 (the lessons then standing, against the old text and the tree, nothing re-run); those added since are as their branches wrote them; the numbered lessons of #27, #56 and #80 added 2027-01-01 from #185's body · **Issues:** #11, #14, #15, #27, #52, #56, #59, #67, #68, #69, #70, #80, #92, #93, #121, #130, #132 · **Produced by:** #132 (the lessons consolidated), #185 (split by topic)

Read the topics a piece of work touches before its plan, a long run, or a review of a write-up.
[`lessons.md`](lessons.md) holds models, tests, readers, git and the machines,
[`lessons_reads.md`](lessons_reads.md) the references and the reads against the two books, and
[`lessons_results.md`](lessons_results.md) logged runs and choices on results.
A branch adds its lessons under the topic that fits, each ending with its issue and date; the
working rules every model follows stay in `CLAUDE.md`.
The story behind a tag is in `planning/archive/`, under the issue's directory, or, where it has
none, the directory of the move that built it (#55 under #71's, #59 under #131's, #153 under
#155's).

## Articles, write-ups and their review

- **Lint, and render an article for review, against an install of the branch in a scratch library**
  (`R CMD INSTALL --library=<scratch> .`, `R_LIBS=<scratch>`), not `pkgload::load_all()`:
  `citation("peek")` fails under it in a worktree, and the user library's peek can be older than
  `main`, so `lintr` reports names the branch did not add. (#11, 2026-11-21; #14, 2026-11-23)
- **An article copy sent for a phone read needs `img{max-width:100%}`;** headless Chrome's window is
  no narrower than about 500 px, so a 390 px screenshot is a crop. (#14, 2026-11-23)
- **Two reviews, the code before the long runs and the write-up after them:** budget both, and list
  the write-up's claims, each with its value, before the first reviewer reads it. (#68, 2026-11-25; #70, 2026-11-29)
- **The list that ends a review loop takes its set by construction:** every sentence and number the
  branch wrote or changed, from the diff, one row each with its source and value, not filtered on
  quantifier words. Its scope is its script's filters at a named commit, it credits each row from git to who read it
  as it stands, and it names what cannot be run. A number found in a log proves it
  has a producer, not that it is the right one. (#68, 2026-11-25; #69, 2026-11-26; #52, 2026-11-27; #93, 2026-11-28)
- **A closing list's hold on a number covers every copy of it, and what the number is of:** in the
  list that ends a review loop, count the token in the file, require each copy inside a named
  phrase, and put the size or case it is of inside that phrase. (#56, 2026-12-31)
- **A list's "read by round N" column is not written before round N has read it.** (#56, 2026-12-31)
- **Show a closing list's scripts red before a reviewer reads them,** by planting a change in what
  they say they hold: a count in words, a quantifier, a row's verdict, an added sentence that opens
  in lower case (a splitter can join it to the one before). A count in words needs a phrase the
  script holds; a row is read by its whole line; a page is credited to a read only where the words
  that cite it are word for word those that read's reader read; a sorting that a sentence counts is
  typed where the script can count it. (#80, 2027-01-01)
- **A list made from the branch's diff reads the committed tree against a named base:** pass the
  base's commit, not a branch name (in a reviewer's clone the default branch's ref is the source
  checkout's own), and regenerate after the commit. (#80, 2027-01-01)
- **Run a sentence over what it names before it is written:** derive the count, plant the case, and
  search for its copies by its words, line breaks folded, in every file (`research/recovery.md`
  included, its prose getting the article's review round) rather than the one it was found in. A
  correction goes to every copy of the fact, in the same file too: a table row and the same file's
  section on its limits, an issue's list and the count in its title. Where rounds keep rewording a
  claim, cut it to what was run or point at the place that holds the list. A reviewer's proposed
  wording, its example and its settings included, is run before it is taken in. (#67, 2026-11-24;
  #14, 2026-11-23; #56, 2026-12-31)
- **A sentence about "every survey measured", "what was tried" or "what a rule set" is checked
  against every artifact of that population,** not the one its author had in mind. (#92, 2026-11-27)
- **A sentence about results names the case and the statistic it is true of** (15 sites visited 10
  times is not "few sites", a root mean square error not a typical miss): list every claim about the
  subject and check each against its number. (#59, 2026-12-26)
- **A superlative and a count in one sentence come from one population,** not the count from every
  case run and the superlative from only those a rule chose on. (#56, 2026-12-31)
- **A wrapped function with branches is described by one condition the code defines, written once and
  reused,** and grep for the phrase in every file before a round ends. (#14, 2026-11-23)
- **Run a sentence about the code on the code, across the settings it does not state** (`nsim`, the
  number of passes, a catch that rose, tied or was none), before a reviewer does: a comment, a
  help page and `research/recovery.md` are sentences about the code, not the code.
  (#52, 2026-11-27)
- **A sentence about what an estimate, a wrapped package or a run does is written from what defines
  it** (the package's source, the test's own assertion, the bundle's other columns), not from a
  probe, a few surveys, one column of a bundle, a comment or another file's prose: a sentence
  written from one of those claims to hold for every survey when it was seen to hold for a few.
  (#80, 2027-01-01)
- **A help sentence or a message is checked on every route that reaches it** (however many species,
  either file shape, a CSV or a workbook, a file with gaps or without): list the routes first, then
  run each message on each. (#27, 2026-12-31)
- **A claim found false, or short of its source, twice is not reworded again:** cut the clause, or
  measure the claim and cut it to what holds by construction (the clock sign check's reach in hours
  was reworded three times, each false of some place). (#121, 2026-12-15; #80, 2027-01-01)
- **A sentence true of one camera a site, or an unbroken survey, is not true of every site:** try it
  on two cameras swapped part way through a period, with a gap, and on two clocks.
  (#130, 2026-12-24)
- **A re-measure stales more than the numbers it rewrites:** re-read every claim whose source is not
  the new data (a plan whose event has passed, a decision written as a state, one day's figure, a
  qualifier lost in a cut), list every added line with its source, and grep each changed fact's
  other copies. (#15, 2026-12-17)
- **A value in prose is what the table prints** (`sprintf("%.3f")`: 0.9165 is 0.916), a time as a
  clock reads it (01:05:52 is 01:05), and a count's label comes from the run, not the plan's table.
  (#70, 2026-11-29; #121, 2026-12-15)
- **A bound printed in prose is rounded up at the precision printed, and its guard holds the printed
  value.** (#14, 2026-11-23)
- **A caption says which truth each column is held against.** (#68, 2026-11-25)
- **A results label must not answer the check's own question:** checks tables say "no problem",
  "failed" and "not run", and an article keeps "pass" for a removal sweep. (#93, 2026-11-28)
- **Read a scripted edit back, and match re-wrapped prose with its line breaks folded:** assert the
  new text is in the file, or a replacement can do nothing without an error. A hand edit to prose is a
  change to review. (#67, 2026-11-24; #59, 2026-12-26; #121, 2026-12-15)
- **Write the account of a review from `git log` and the round files,** never from the round before's
  report, and take a count in it by script. (#69, 2026-11-26; #121, 2026-12-15)
- **A fix for a review finding is written from the thing itself, the code, the page or the data,**
  never from the finding's account of it, a search's snippet or a script's own filter. (#56,
  2026-12-31)
- **A kept check log made before a fix to what it checks is stale:** rerun it at the commit holding
  the fix, and say in the log's README which commit it ran at. (#92, 2026-11-27)
- **Compressing notes loses conditions, referents and order that a check of names and numbers
  passes:** have a fresh reader walk every old and new sentence against each other; the author's own
  read of the same pairs found one thing to fix where that reader then found eleven. (#132, 2026-12-29)
