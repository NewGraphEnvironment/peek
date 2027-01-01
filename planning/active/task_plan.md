# Task: Backlog move 33: the alignment read's passages, and a row for a model's constants (#198)

**If we do it:** two rows of the read of peek's models against *Statistical Rethinking* and
*Bayesian Data Analysis* (BDA3) rest on every page found, and a constant a model sets in its own
file cannot change without a row that says what it is. **If we never do:** one row stays short of
five pages, and 15 lines of the constants in three models' files are cited by no row.

Batch 39 of `planning/backlog.md`, members #182, #183 and #186. One pull request. Nothing under
`R/`, `tests/` or `vignettes/` changes, so there is no logged run and no version change
(`Bump: none`).

The plan was reviewed before it was parked (`review-plan.md`: 1 blocker and 22 other findings,
each reproduced before it was folded). Each phase says what the review changed in it.

## What exploration found (2027-01-01, at `cb34b47`)

Each number is a run of that day on the tree at `cb34b47`; `findings.md` has the commands, and
`enumeration/constants_count.R` prints the table.

- **The constants.** Every top-level `name <- value` whose value is not a `function`, over each
  model's own three files, its lines read by token (the rule is in Phase 1):

  | model | constants | lines that hold a value | of those, cited by no row | lines that only open | of those, cited by no row |
  |---|---|---|---|---|---|
  | occupancy | 2 | 2 | 1 | 0 | 0 |
  | multi-scale | 6 | 10 | 7 | 5 | 5 |
  | removal | 2 | 2 | 1 | 1 | 1 |
  | overlap | 9 | 25 | 0 | 4 | 0 |
  | richness | 5 | 19 | 0 | 5 | 1 |

  The two kinds of line together are #186's count (2, 15, 3, 29, 24; cited by no row 1, 12, 2, 0,
  1). The 9 lines that hold a value and are cited by no row: `R/recovery-multiscale.R` lines 50,
  51, 91, 92, 145, 146 and 188 (the four constants that the rules which chose the floors, the
  share and the range read), `R/recovery-removal.R` line 165 (`recovery_gof_rule_removal`) and
  `R/recovery-occupancy.R` line 242 (`recovery_gof_sim_occupancy <- recovery_gof_simulate`). The
  7 that only open: multi-scale's lines 23, 49, 90, 144 and 187, removal's 164 and richness's
  `list(` at line 20.
- **A repeated line.** `margin = 2` is a whole line of `R/recovery-multiscale.R` twice (92 and
  146), so neither can be an anchor.
- **The files every model shares.** Of a model's files under `R/`, only `R/recovery.R` and
  `R/utils.R` set a constant at top level: `recovery_bar`, `recovery_bar_count`,
  `recovery_no_gof` and `recovery_scales` (one line each, each already an anchor of a row of the
  pattern's), and, cited by no row, `recovery_sources` (15 lines that hold a value, five of them
  one repeated line, and 6 that open), `recovery_sources_none` (2 and 1) and `interval_cols` in
  `R/utils.R` (1).
- **What the walk would not read today: nothing.** Every top-level expression of every file
  under `R/` is `name <- value`, a bare `NULL` or the string `"_PACKAGE"`. No constant has a
  trailing comment, a comment line inside it or a string over several lines.
- **The word count.** Prose words are the words on lines outside code fences that do not start
  with `|`, against a line of 3,000: overlap 3,000, richness 3,000, multi-scale 2,759, removal
  3,221, the pattern file 4,921. A table row is not counted; a limit or a header sentence is.
- **The pages.** Both PDFs are on the machine this was explored on. Each page #182 lists has the
  word bootstrap (BDA3 pp. 93, 96, 100, 379, 548, 571; Rethinking p. 478). BDA3's whole text has
  it on three more printed numbers, 617, 635 and 655, which are its references and its index.
  BDA3 pp. 502 to 510 are chapter 21 by their running heads, and the chapter goes on: section
  21.5, "Density estimation and regression", is pp. 513 to 515.
- **The planted defects before this branch:** 134 runs, 127 defects, 68 of the check's 70
  failures seen red (#80's archive README and its log of 2027-01-01).
- **Two open pull requests edit the same files.** Move 25's (#177) changes the pattern's,
  multi-scale's and overlap's files and the pins of two entries, and records the owner's answer
  on a rule written before its results; #65's changes comment lines of `R/recovery-multiscale.R`
  and `R/recovery.R` and four of the alignment files. Either can merge before this branch's
  build starts or during it.
- **Where the members are named in tracked files:** the overlap file's header, lines 5 and 6
  (#182 and #183).

## Decided at the gate

No plan gate ran in this pane: the plan was drafted for the coordinator's plan gate, and the two
questions the backlog's gate names are under "Open decisions". What follows is mechanism, decided
in the plan on 2027-01-01, each with its reason.

1. **One pull request for the three members.** They edit the same five files and the same check,
   and one run of the check and of its planted defects serves them (the backlog's reason). It is
   smaller than the last read (#80): about 100 lines of the check, some fifteen planted defects,
   two new rows, two rows read again.
2. **The walk reads the files every model shares, on the pattern's run.** The check already says
   a setting made in a shared file once, in the pattern's file; the walk follows it. A model
   beside the pattern is walked over its own files (its files under `R/` less the pattern's), the
   pattern over all of its files under `R/`. So a new bar or scale in `R/recovery.R` asks for a
   row of the pattern's, as a new floor in a model's file asks for one of that model's.
3. **Only files under `R/` that a model lists.** `data-raw/recovery_run.R` is a script, every
   line of it at top level; it stays held by anchors. A file under `R/` that no model lists (the
   readers', `R/peek-package.R`) is not walked. The check's header says both.
4. **A top-level expression the walk cannot read fails the check.** #186 lists three ways to make
   a constant that its script does not see (`=`, an element set again, `assign()`). None is in
   the tree, so the walk refuses anything that is not `name <- value`, a bare `NULL` or a bare
   string, in place of looking for each. A name set twice in one file is two constants, each
   walked.
5. **A repeated line is held by its constant's name.** A new element of an entry, `constants`,
   each item `c(<row>, <file>, <constant>, <line>)`: the line is a line of that constant and a
   whole line of its file more than once, and the row is a choice whose file is that file. One
   item holds one line: a constant with that line twice needs two items. A line that is in its
   file once is an anchor of its row, as now, and `constants` refuses it.
6. **An excuse is a whole constant, by name, with its reason.** A new element,
   `constants_excused`, each item `c(<file>, <constant>, <reason>)`, printed in the log. A
   constant a row cites a line of cannot also be excused. Expected today, all three in the
   pattern's entry: `recovery_sources` and `recovery_sources_none` (which files are a model's;
   the reason names what does hold them, which the review read as the digest the bundle's test
   takes, to be checked before it is written) and `recovery_gof_sim_occupancy` (a second name
   for a function, by which the logged run finds a simulator; no row of the pattern's on
   `R/recovery-occupancy.R` is about the simulator).
7. **An anchor goes on a row that says something of its line; otherwise the line gets a row.**
   The plan's proposal, for the build to hold against the rows as they then read:

   | lines | proposal |
   |---|---|
   | multi-scale's 7, in four constants | one new row of multi-scale's own on `R/recovery-multiscale.R`: what each rule that chose a part of the standard rule was read on (its grid, its sites and samples, its margin of two Monte Carlo errors, its fallback). That each rule was written before its grid is the row `standard_rule`'s to say, and the new row points there and does not say it again. The two `margin = 2` lines go in `constants` |
   | removal's 1 | one new row of removal's own on `R/recovery-removal.R`: the rule that chose the statistic `gof_sites` runs (its candidates, its level, its margin, its preference). The row `gof_sites_statistic` says it and is a row of another file |
   | `interval_cols` | an anchor on the pattern's row `interval_missing`, which is on `R/utils.R` and says an estimate then has no interval, if the row as read says something of the three columns; else a sentence added to it. A fit reads this constant, so it is not excused |

8. **A verdict read again that would change goes to the owner before the merge.** The sentence
   is written from the pages, the verdict cell is left as it was, and the pull request's body
   says at its top that a verdict is open, with the pages, and that the merge waits on the
   answer. The phases that do not need the answer go on.
9. **A pin is the count the check reads.** No target for `n_pages` or `n_quotes` is typed in
   this plan: two open pull requests move them.
10. **This branch's lessons go into #185's body, by an edit,** as #80's went:
    `research/lessons.md` is at 3,215 words against its line of 3,000.
11. **BDA3's chapter 21 is read to its end for #183,** pp. 502 to 516, not to p. 510: section
    21.5 sets a Gaussian process for a density beside a kernel estimate, which bears on the row
    more directly than the births example. #183 and the backlog name pp. 502 to 510 as the least.

## Open decisions

1. **Should the check fail when a model's files gain or change a constant that no row of its read explains?** Today a floor, a grid or a margin set at the top of a model's file can change, or a new one appear, and the check passes.
   - (a) Recommended: yes. Such a change fails the check until a row of that model's read says what the constant is, so each later design that adds one owes a row. The reads gain two rows now, and three constants that hold no choice (two lists of file names and a second name for a function) are passed by name with a reason. Nothing a fit computes changes, and reverting the pull request undoes it.
   - (b) no. The check stays as it is, its header keeps saying that it does not see such a constant, and #186 is closed as decided against. This move then reads the passages of #182 and #183 only.
   If not answered: the build adds the check on constants, as (a).
2. **If it does: must a row also cover the line that only names a constant, or only the lines that hold its values?** A constant written over several lines starts with a line that holds its name and no value.
   - (a) Recommended: only the lines that hold a value. Nine lines need a row today. A value changed, added or wrapped in a function still fails; what can pass unseen is a constant given a new name with its values untouched, which is so for three of today's constants. It can be tightened to (b) later by covering seven more lines.
   - (b) the naming lines too. Sixteen lines need a row, and a renamed constant fails until its row is read again. It can be loosened to (a) later with nothing lost.
   If not answered: only the lines that hold a value, as (a).

## Phase 1: Batch 39, the walk of constants, shown red (#186)

The review changed: the rule for a line is written here, by token (its blocker); the walk has a
failure for reading no file, and none for a file that will not parse; the mechanics a builder
would otherwise meet one at a time are listed; the baseline is run from a tree as committed.

- [ ] Before building: the backlog's members re-check for batch 39, as /planning-init step 4 gives it
- [ ] `git fetch` and, if the default branch moved, `git merge origin/main`; then
      `Rscript --vanilla planning/active/enumeration/constants_count.R` and its output set
      against the table above in `findings.md`. A count that differs is read before anything is
      built on it.
- [ ] Read #185's numbered lessons, the topic "The references and the reads against the two
      books" of `research/lessons.md`, and #80's archive README.
- [ ] From a tree as committed (the check and the runner both print whether it is): record in
      `findings.md` the commit and each model's PASS, one model a call
      (`Rscript data-raw/bayesian_alignment_check.R <model>`), and run
      `python3 data-raw/bayesian_alignment_mutate.py` once, its output written outside the tree,
      its counts of runs, defects and failures seen red written down as the baseline.
- [ ] Write the walk in `data-raw/bayesian_alignment_check-model.R`, after the anchors are held
      and the package's list of a model's files is read. It takes its files from `r_files` (the
      pattern: all of them; a model beside it: those less the pattern's, worked out in the walk
      and not taken from `own_files`, which is set only inside another condition and can hold the
      last model's). With no file to read (the package did not load, or lists no file for the
      model) it reports that, once, and checks nothing else.
- [ ] **The rule for a line**, by the tokens of `utils::getParseData()` on
      `parse(file, keep.source = TRUE)` (under `Rscript` the option is off, and the lines of an
      expression are then not kept): a line of a constant whose only tokens are comments, or
      closing brackets and commas, is not counted. A line only opens when its tokens are at most
      one name, an assignment, one call to `c`, `list`, `local` or `data.frame`, and opening
      brackets. Every other line holds a value, so a line that wraps its values in another
      function (`sizes = rev(c(`) holds a value. `enumeration/constants_count.R` is this rule,
      and gives the table above.
- [ ] Each line that holds a value (and, under open decision 2's (b), each line that opens) is
      an anchor of a row of this entry, or held in `constants` one item to one line (decision 5),
      or its constant is in `constants_excused` (decision 6). An item of either is checked by
      parsing the file it names. One `say()` line gives the counts, among them the lines that
      only open and no row cites, with the rule that passes them; one names each excuse with its
      reason.
- [ ] Each failure the walk reports is its own `bad()` call whose words are string literals in
      the call, since the runner finds a failure by them (no `sprintf`, no message built in a
      variable, no helper round `bad()`, and no comment that holds a call to it): the walk read
      no file; a line no row cites; an expression the walk cannot read; a `constants` item whose
      row is no choice, whose file is not its row's, whose constant the file does not set, whose
      line is no line of that constant, whose line is in its file once, or that is one of more
      items than the constant has such lines; a `constants_excused` item whose constant the file
      does not set, that gives no reason, or that a row also cites.
- [ ] The two new elements are optional in an entry, read with `exists(..., inherits = FALSE)`
      as `pattern` and `csvs_own` are, and sit outside the `# nolint start` to `# nolint end`
      block: the fixture and the counting script read `choices` by those two marker lines.
- [ ] Run the check one model at a time and record in `findings.md` the lines it fails on: they
      are the 9 of the table above under open decision 2's (a), or the 16 under (b), and on the
      pattern's run the shared files' three constants. Any other line is read before Phase 2.

## Phase 2: Batch 39, a row for each line (#186)

The review changed: the answer on a rule written before its results is read whether or not move
25 has merged; `interval_cols` is anchored, not excused; the copies of each count of rows are
named; the by-hand red is made in a clone, since the check reads `R/` at the package root.

- [ ] Before building: the backlog's members re-check for batch 39, as /planning-init step 4 gives it
- [ ] Read the owner's answer on a rule written before its results: in the pattern's and
      multi-scale's rows if move 25's pull request has merged, else on that pull request and
      #83. The new rows say nothing against it.
- [ ] Multi-scale: hold decision 7's proposal against the row `standard_rule` and the four
      constants' comments, then write the row in `research/bayesian_alignment_multiscale.md`
      and its anchors in the entry. Each sentence about a rule is run on the code or read from
      the commit that wrote the rule (`git log --reverse -S<name>`), not from a comment. A
      verdict about the books cites a page read on its printed page that day.
- [ ] Removal: the same for `recovery_gof_rule_removal`, in
      `research/bayesian_alignment_removal.md`. Its prose is over the word line already, so the
      row carries it all and no word is added outside the table.
- [ ] The pattern's entry: the anchor of decision 7's last row and the three excuses of
      decision 6, each reason one sentence a reader can check against the constant.
- [ ] Under open decision 2's (b) only: the seven lines that open, each an anchor of the row
      that holds its constant's values, and richness's `list(` in `constants`.
- [ ] Every copy of a count of rows that changed, in words and in figures: multi-scale's and
      removal's own sentence ("Thirty-six choices ... twelve are its own"; "... nineteen are its
      own", each near line 32 of its file), reworded with no word added; if the pattern gains a
      row, its "Sixty choices" and the "Of the pattern's 60 rows" of overlap's and richness's
      files. `research/README.md` is Phase 5's.
- [ ] Each entry's `n_pages`, its file's "The pages read" lists and its header line's date
      follow what was added; the check passes one model at a time for all five.
- [ ] Show it red by hand once before the planted defects are written, in a clone named `peek`
      or a detached worktree: one value line of a model's file changed, that model's run fails
      on the walk alone; the line restored, it passes.

## Phase 3: Batch 39, the passages, each on its page (#182, #183)

The review changed: the copies of the bootstrap sentence are listed by line, one of which
already disagrees with another; every page #183 lists is read, not only BDA3's range, and the
range runs to the chapter's end; the limit on times on a circle says only what was found on
pages read.

- [ ] Before building: the backlog's members re-check for batch 39, as /planning-init step 4 gives it
- [ ] Extract both books by page once, by the lessons file's method, and write the word
      families before searching: for #182 the bootstrap, the jackknife, resampling and a refit
      of simulated data; for #183 the families its body lists, and density estimation. A family
      is tested on a page known to hold one of its own words, and every hit of every family is
      read on its page, not only the pages an issue lists.
- [ ] #182: read BDA3 pp. 93, 96, 100, 379, 548 and 571 and Rethinking p. 478 on the printed
      page. Write the sentence of the pattern's row `gof_refit` from the pages, each cited in
      the form the check reads. BDA3's 617, 635 and 655 are its references and index: they have
      no chapter and are not cited.
- [ ] Every copy of what that row says, each read against the same pages and corrected where it
      differs: the pattern file's lines 68, 234, 390 and 479; the overlap file's lines 117 to
      118, 195 and 244; `research/references.md` line 149 (line numbers at `cb34b47`;
      `git grep -n -i bootstrap` over those files finds them again). The overlap file says at
      line 118 that Rethinking has no bootstrap and at line 244 that it has the word once. If
      the pattern's prose near line 234 gains a page of a chapter its part heading does not
      list ("BDA3 ch. 4, 6, 8"), the heading's list follows.
- [ ] #183: read BDA3 pp. 502 to 516 whole against overlap's row `kernel_rule`, and each other
      page #183 lists on its printed page (Rethinking pp. 71, 114 to 122, 174, 191, 203, 378,
      435 and 441; BDA3 p. 397). Say in the row how a kernel estimate with a plug-in bandwidth
      stands against a Gaussian process with a periodic covariance, and against the book's
      density estimate by a Gaussian process, where the pages bear it.
- [ ] The overlap file's limit on times on a circle states only what was found on pages read;
      if it stays as it is, `findings.md` says why. No sentence on what the two books lack is
      written that is wider than the families searched.
- [ ] The overlap file's prose count does not rise: at or under 3,000, or, if a merge has put it
      over, no higher than it is on the default branch. A sentence added outside the table is
      paid for by a cut, counted before and after.
- [ ] A verdict that would change: decision 8. If that of `gof_refit` changes, the sentence of
      `research/references.md` that counts the rows outside the books, and the rows of
      `research/references.csv` anchored in that file, follow, and
      `tests/testthat/test-references.R` is run from the source tree with `NOT_CRAN=true`.
- [ ] The overlap file's header no longer names #182 and #183 as open; it is reworded with no
      word added.
- [ ] Pins, page lists and header dates follow; the check passes one model at a time.

## Phase 4: The planted defects

The review changed: the three existing cases the walk turns red for a second reason are named;
an element set again is planted on an object its own file sets, since any other does not load;
the log is written outside the tree and copied in; every failure of the walk is one a defect
can produce.

- [ ] Write the expected counts in `findings.md` before the run, from Phase 1's baseline and
      the `bad()` calls added.
- [ ] In `data-raw/bayesian_alignment_mutate.py`, one case for each failure Phase 1 added.
      `code`: a constant added to a model's file; a value line changed; an opening line that
      wraps its values in a function; `x = 1`, `assign("x", 1)` and
      `recovery_rule_occupancy[["sites"]] <- 60` appended to `R/recovery-occupancy.R`.
      `script`: an anchor of a constant's line taken out of an entry, and each bad item of
      `constants` and of `constants_excused`. And one that stays clean: a constant added to a
      shared file, on a run of a model beside the pattern.
- [ ] Three existing cases plant a constant and gain the walk's text in their `expect`: "an
      occupancy export built from text, with a default", "a recovery rule with an element that
      has no name" and "a model whose recovery rule is not named for it". Two more have no
      file for the walk and gain its text for reading none: "a model the package's list of
      sources does not name" and, by `at_least`, as it is now, "code that will not load". No
      other case moves to `at_least`.
- [ ] Reword the runner's docstring where its account of the check changes.
- [ ] Commit, then run the runner from the tree as committed with its output written outside
      the tree, and copy it to
      `data-raw/logs/bayesian_alignment/<yyyymmdd, UTC>_i198_bayesian_alignment_check_planted-defects.txt`
      (a redirect into the tree would make the runner's first lines say the tree is not as
      committed). Every defect fails as expected and every failure the walk added is seen red;
      the counts are the ones written first.

## Phase 5: The places that say what the check asks

The review changed: three more places in the check's own files are named, and what the walk
still cannot see is spelled out.

- [ ] The check's header (`data-raw/bayesian_alignment_check.R`): the paragraph on the
      denominator says what the walk asks and of which files; "a guard and its count" names the
      walk among the guards that are closed; "what it cannot see" says what is left: a constant
      inside a function body, the logged run's script, a constant in a file under `R/` that no
      model lists, an excused constant, a line that only opens (under open decision 2's (a)),
      and whether a row's words are true of the line it holds.
- [ ] The header of `data-raw/bayesian_alignment_check-model.R`, which says what the body reads
      from an entry.
- [ ] The last limit of `research/bayesian_alignment_overlap.md` and of
      `research/bayesian_alignment_richness.md`, which say such a constant asks for no row: each
      becomes one shorter sentence that is true of the check now.
- [ ] `research/README.md`: each alignment file's count of choices, its own and the pattern's.
- [ ] `CLAUDE.md`, above the marker: what the check asks of a constant, in the paragraph that
      says what a row owns.
- [ ] `data-raw/logs/bayesian_alignment/README.md`, if a log of this branch is named for a
      question.
- [ ] The prose word count of the five alignment files, as "What exploration found" defines it,
      in `findings.md` beside the counts above.
- [ ] `lintr` on the check's two files, compared with `origin/main`'s per file, linter and line.
- [ ] The lessons of this branch, by decision 10.

## Phase 6: Review, logs, archive, the pull request

The review changed: what a merge of either open pull request needs is listed; the step that
opens the pull request was missing.

- [ ] `git fetch`; merge `origin/main` if it moved. Expect conflicts in the overlap file's
      header (lines 5 to 9, which all three branches edit), the multi-scale row of
      `research/README.md` and the pins of the entries. After a merge: the counting script
      again, the check one model at a time, rows that only moved renumbered from its "cites X
      but its anchor is at Y" lines, a row whose anchor is gone read again against the code, the
      new rows read against what move 25 wrote of the same rules, every count Phase 2 and Phase
      5 wrote, the word counts, and the planted defects again if the merge changed a file they
      plant in.
- [ ] `/code-check branch`, its readers in a clone named `peek`, told to run one model a call
      and never the check with no argument. Each finding is reproduced before it is fixed or
      declined; a fix is written from the page or the code, not from the finding's sentence.
- [ ] The list that ends the loop: every sentence, row, entry item and message this branch wrote
      or changed, each with the page, line or run that holds it, made from the committed tree
      against a named base commit.
- [ ] `git diff --stat origin/main...HEAD -- R tests vignettes inst man NAMESPACE DESCRIPTION
      NEWS.md` is empty, or each file in it is accounted for.
- [ ] `python3 data-raw/public_scan.py --only tree`, run as its header says; what it finds is
      reworded.
- [ ] After the last commit that changes a file the check reads: the check with no argument,
      which writes this branch's log of the day, and a closing step that holds each model's md5
      in that log to its file.
- [ ] `/planning-archive`, with Measurement and Evidence in the archive README; then the scan
      once more.
- [ ] `/gh-pr-push`: the body names #198, #182, #183 and #186 as closed by it (under open
      decision 1's (b), #186 as decided against), carries `Bump: none`, says which of the two
      open pull requests had merged when it was opened, and, under decision 8, opens with the
      verdict that waits on the owner.

## Owed at the end (reported, done after merge)

- [ ] The next backlog sweep places any issue this read files.

## Validation

- [ ] Tests: the suite is not run where the diff touches no file it reads (Phase 6's diff);
      `tests/testthat/test-references.R` is run if `research/references.md` or its CSV changed
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved, against the backlog's "Done when":

- **The check passes on all five models,** one model a call and then whole.
- **Each new failure it can report is seen red by a planted defect.** The walk has no failure a
  defect cannot produce; the runner's closing count says so, and `UNREACHED` gains no entry.
- **A line excused from the walk is named with its reason.** Each excused constant is in the
  log with its reason, and the log gives the count of lines that only open and no row cites,
  with the rule that passes them.
- **Each page #182 lists has been read, and BDA3 pp. 502 to 510:** each is recorded in
  `findings.md` as read, with the words it was read for; each page cited is in its file's list
  of pages read, both ways, by the check.
- **The rows:** each new or changed row's anchors are whole lines there once, its `file:line` is
  the first, and a verdict about the books cites a page the check finds in its chapter.
- **The places:** the closing list holds each count in `research/README.md`, `CLAUDE.md`, the
  research files and the check's header to what the check prints.
