# What each branch learned: code, tests, readers, references and git

**Verified:** 2026-12-29 against the old text and the tree (nothing re-run) · **Issues:** #8, #11, #13, #14, #25, #26, #52, #55, #56, #59, #67, #68, #69, #70, #79, #92, #93, #103, #109, #127, #129, #130, #134, #140, #153, #161, #162, #27, #177 · **Produced by:** #132: the lessons each branch wrote, consolidated into two files as what to do

Read the topics a piece of work touches before its plan, a long run, or a review of a write-up.
[`lessons_results.md`](lessons_results.md) holds logged runs, the mutation table and CI time, rules
and verdicts chosen on results, and articles and their review. A branch adds its lessons under the
topic that fits, each ending with its issue and date. The story behind a tag is in
`planning/archive/`, under the issue's directory, or, where it has none, the directory of the move
that built it (#55 under #71's, #59 under #131's, #153 under #155's).

## Models and the code they share

- **A new model adds functions, not branches in the logged-run script:** `data-raw/recovery_run.R
  <model>` finds `recovery_gof_<model>`, `recovery_gof_sim_<model>`, `pk_fit_<model>` and
  `recovery_rule_<model>` by name. A model with no likelihood is the exception, with a branch in
  the script as its starts block has, and says so in three places: its name in `recovery_no_gof`
  (`R/recovery.R`), `convergence$none` as why its convergence rows are not run, and no design, so no boundary
  row and no `predict()`. (#11, 2026-11-21; #13, 2026-11-22)
- **A new file under `R/` that no model's recovery reads goes in a list outside the digests,**
  since a line in a file every digest reads costs every logged run: a reader in `records_readers`,
  a step after the read in `records_steps` (both in `R/records-columns.R`, which the bundle test
  reads), not `recovery_sources_none`. A comment in `R/recovery.R` moves no digest. (#26, 2026-11-25)
- **A limit that is one number fixes the scale of what it reads:** the Hessian check's 1e-6 is
  absolute, so a search on orthonormal columns would have loosened it by the number of rows. Read
  every reader of a quantity before changing its scale. (#68, 2026-11-25)
- **A second statistic in a check every model shares costs every logged run,** since
  `pk_diag_gof()` and `data-raw/recovery_run.R` are in every model's digest. Read every statistic on the one set of simulated surveys, so
  each draw stays where it was and `runs_compare.R` can show that nothing else moved. (#109, 2026-12-02)
- **What a model puts into code every model shares is read in the pattern alignment file,** and the
  planted-defects runner reads `models` from the check, so a new model adds an entry and edits no
  case. (#52, 2026-11-27)
- **Grep `R/` for a new internal name before using it:** a file that loads later silently replaces
  the function. (#92, 2026-11-27)
- **Two results that must share their cells are cut by one function,** as a history and its days
  read `history_periods()` and `history_out()`, so a change cannot reach one alone. (#130, 2026-12-24)

## Tests and guards

- **Keep a model's design and rule tests apart from its live runs**
  (`test-recovery-<model>-designs.R`), so a mutation row on a rule costs seconds, not a
  live file's minutes. (#13, 2026-11-22)
- **A test plants its defect, and a mutation row proves it did:** some planted nothing their guard
  catches, and passed. (#25, 2026-11-25)
- **A row naming several test files is noticed when any one goes red,** so where each test must
  notice a defect, plant it once for each. (#68, 2026-11-25)
- **A rule's rows that name its own fast tests leave the bundle's test green:** name the bundle's
  tests in a row too. (#68, 2026-11-25)
- **A test reaches the line it guards:** a rule's step takes a case that gets there (two candidates
  can return before a two-pass step; three, given through the rule's `facts`, reach it); a test of
  an order takes input out of that order; a vectorised step takes two groups that differ in what is
  recycled; and run the example on real data before the review. (#109, 2026-12-02; #55, 2026-12-01; #79, 2026-12-15)
- **A defect no row can show red may be guarding nothing:** once it is shown why the branch cannot
  matter, drop the branch, not the test. (#130, 2026-12-24)
- **After lifting lines into a helper, check each mutation row's replacement names only what is in
  scope,** beside its source being found once, or it goes red on a missing object and reads as
  noticed. (#59, 2026-12-26)
- **A control sees a fault in what the kinds share, not in what they vary:** a script that varies
  something reports what it drew at every class of unit the draw acts on, and stops unless that is
  what each kind names. (#68, 2026-11-25)
- **A script that reads a fit's checks by name refuses a table with a number missing.**
  (#14, 2026-11-23)
- **A test on where an ill-conditioned search stops reads the machine:** run a new numeric
  assertion under `options(matprod = "internal")` too, and hold two searches to each other no
  tighter than a search's own noise (1e-6, not 1e-8). (#68, 2026-11-25)
- **testthat 3e ignores `scale =` in `expect_equal()`,** with only a warning: write an absolute
  bound as `expect_lt(max(abs(got - want)), bound)`. (#55, 2026-12-01)
- **A stand-in for a backend function forwards `...`:** after changing how `R/` calls a wrapped
  function, run a short run of each script that mocks it, as `data-raw/recovery_run-penalised.R`
  does `occu()`. (#70, 2026-11-29)
- **State what a reader reads once, by its rule, and test each consequence,** not by a hand list of
  cases: write `cited_keys()`'s rule as its pattern runs, and hold it to R's parser over every R
  chunk of the articles. (#93, 2026-11-28)
- **An absence has several forms, and a guard written for one lets the rest by:** run every argument
  and read column through missing of each type, `NaN`, blank, white space, zero length, `NULL`,
  infinite, and the text `"NA"` a missing number formats to, which `anyNA()` does not see. (#79,
  2026-12-15)
- **`is.numeric(NA)` is FALSE,** so a "must be a number" refusal also refuses a column of only `NA`
  (typed by hand, or read blank by `read.csv()`): ask whether all of it is missing first, and test
  with `NA`, `NA_character_` and `NaN`. (#130, 2026-12-24)
- **Compare a share in whole seconds with one division** (`seconds / (days * 86400)`, never
  `seconds / 86400 / days`), and hold the edge with a case written to sit on it. (#130, 2026-12-24)
- **Which input stops a radix sort is measured at each call site:** it checks the encoding of only
  the first element of its first key, and a plan that copied one reproduction would have written
  tests that could not go red. (#127, 2026-12-17)
- **A sort and the grouping after it hold the same strings equal:** sort text by rank (`text_rank()`:
  `match()` against the sorted distinct strings), group by those ranks, and assert an exact vector in both
  locales, since a set of events passes in C even with the defect. (#129, 2026-12-17)
- **`warning()` escapes non-ASCII text in a C locale, whatever it is given,** so test a name's bytes
  on a refusal made with `chk::abort_chk()` only. (#59, 2026-12-26)
- **A scrub and the scan that checks it must not share one predicate:** end with an enumeration of
  every private term as a bare string over every tracked file (case ignored, any non-alphanumeric
  boundary, none after a path prefix), each hit classified, and decide each side of a boundary apart
  (`-` before a host name is `grep -m1`, after it a branch name). (#103, 2026-11-29)
- **A table copied from a scan is restated after every rescan,** the narration of the runs included.
  (#103, 2026-11-29)
- **Before testing a check that filters, look at the filtered value in the made-up bundle:** every
  time in one ended `:00`, which the shared-picture check leaves out, so no planted case could be
  found; its file names were empty, and the example's follow simulation order, not time (all found by
  probing while planning). (#162, 2026-12-27)
- **A tie-break can hide the defect a mutation row restores:** comparing 17-digit numbers as doubles
  left the order right, since equal numbers are then ordered by name, so the test needs a second
  number that disagrees with the first (`...123-2`, `...124-1`). (#162, 2026-12-29)
- **Code a reader is told to run is tested without the chunks the page hides:** take the visible chunks
  by their headers, run them in order in an environment under `globalenv()` (under `baseenv()`,
  `system.file()` misses the source tree under `load_all()`), and not by `knitr::purl()`, which keeps
  the hidden ones. (#47, 2027-01-01)

## Readers

- **A reader is tested on empty input and on each value its source can write:** a cut with no catch,
  a file with no rows, a flag restored as `true`, a date with trailing junk. (#26, 2026-11-25)
- **A reader of a CSV tests that every line is a record on the file's bytes, not on what `read.csv`
  says,** since each guard on one form of "malformed" left another (a stray quote swallows rows with
  no warning, and two pair across lines, so balanced quotes prove nothing). `wi_csv_read()`
  (`R/records-wi.R`) cuts records where quotes balance, holds each to the field grammar and the
  header's count, adds a missing final newline, stops on every warning and requires rows read to
  equal records. (#25, 2026-11-25)
- **One pattern for "white space alone"** (`wi_space`), so a fix reaches every test of an empty
  value. (#25, 2026-11-25)
- **Measure the source before the gate's questions:** counts make vague ones numbered. (#25, 2026-11-25)
- **Test a reader's `NA` rows in both histories:** one for a failed PCR turns negatives unknown in the default. (#27, 2026-12-31)
- **Hold a rule that refuses files to a brute-force version on random files before its review:** the one
  on species run in PCRs of their own was wrong in four review rounds, each by a file nobody had thought
  of, and right once 1,000 random surveys agreed with a version written from the help page's words.
  (#27, 2026-12-31)
- **A count of a source's units is taken on the property, not a label that stands in for it:** passes
  are numbered across a visit's methods, so "a pass numbered 3" is not three passes of one method.
  (#26, 2026-11-25)
- **R's `as.numeric()` reads some 17-digit text one unit in the last place off,** so measure a
  difference in units, never by a tolerance named as if it were one. (#26, 2026-11-25)
- **Order text from a copy marked `"bytes"` (`text_order()`), never through `enc2utf8()`,** which writes text of
  unknown encoding (as `read.csv()` returns it, and a radix sort refuses) as escapes in a C locale;
  test the step under `Sys.setlocale("LC_CTYPE", "C")` too. (#55, 2026-12-01)
- **Key by place, not by pasted text:** `paste()` holds a name's Latin-1 and UTF-8 spellings apart in
  a C locale, where `match()` holds them as one, so a key over several columns is each column's
  `match()` codes pasted as numbers (`records_key()`). (#140, 2026-12-19)
- **A name written into a message or returned is the first row's own text, with `enc2utf8()` on
  strings declared Latin-1 only** (`records_text()`); compare its bytes with `charToRaw()`, since a
  message's regexp cannot see an escape. (#140, 2026-12-19)
- **A test of a locale-dependent fix reaches it through the argument and locale where it fails:**
  some fail only in UTF-8, so `in_both_locales()` passes in C vacuously. Reach a Latin-1 session
  with `Sys.setlocale("LC_CTYPE", "en_US.ISO8859-1")`, skipped where absent (the mutation row that
  flips the fix's Latin-1 flag is noticed only there), and run the whole suite in it: `Encoding<-`
  refuses a zero-length value, so a branch taken on that flag failed on every empty sort, which only
  a Latin-1 session reaches. (#140, 2026-12-19)
- **A site code a CSV reader takes as a number becomes "1e+05" under `as.character()`:** format it
  with `scientific = FALSE`. (#55, 2026-12-01)
- **Prove a correction by undoing a planted error:** read a made-up bundle with the error, apply the
  fix, and require the whole read `identical()` to the untouched bundle's, with no expected values
  typed. Plant it where two rules part: a picture on the start date but before the start time told
  a check by date from one by time. (#153, 2026-12-25)
- **Try a fix on a large bundle cut to one deployment first:** one pass over the image files finds
  the pictures the fix could touch, and a bundle of one such deployment's pictures reads in seconds
  where the survey takes over a minute (on three, the dropped rows were identical to the survey's). (#153, 2026-12-25)
- **A step that merges rows is held to what the rows said apart:** one equality (the history of
  `pk_records_pool()`'s pool is its names' own put together) on drawn tables for every kind of visit found what the written
  rule missed. (#161, 2026-12-29)
- **Where a function checks its table first and last, the first check's test gives a table the work
  between would mend,** or the last refuses it and the row goes unnoticed. (#161, 2026-12-29)
- **A column can be an array of one dimension** (`x$total <- tapply(...)[x$site]`), so ask for
  `length(dim(v)) > 1` before calling it a matrix. (#161, 2026-12-29)
- **Refuse a file name given as a number; never write the number back as text.** Writing it in
  digits cures `1e+05` but not the silent case: `read.csv()` reads the 17-digit names `...123` and
  `...125` both as `...124`, so a fix took out the wrong picture with no message, and leading zeros
  are lost. A column with nothing in it reads as logical `NA`: take it as empty, not a number.
  (#162, 2026-12-29)
- **Define the set a reader's help keeps naming, once, and write every later rule in that term.** "The
  hours", "a season" and "the file" were each false just outside the intended case (an hour with nothing
  counted, a date left out) through four review rounds of the weir's reader, until "a counted hour" had a
  definition. (#193, 2027-01-02)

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
- **A part heading's chapter list is a copy of its part's citations:** after adding a citation to an
  alignment file's prose, list the chapters each part cites beside the ones its heading names.
  (#177, 2027-01-01)
- **Keep no list of what is open in a research file or a plan's notes:** a sentence naming the open
  issues was short four times in one review, the last of an issue filed five minutes before it was
  written. GitHub holds the list. (#177, 2027-01-01)
- **A review's fix cuts; it adds no sentence to explain itself:** four rounds in a row found their
  defect inside the previous round's fix, each time in a sentence the fix had added and nobody had
  measured. (#177, 2027-01-01)
- **A sentence added to a paragraph makes that paragraph's older numbers yours to re-measure:** the
  counts beside one were of a bundle since rebuilt. (#177, 2027-01-01)
- **In a review, run the alignment check one model a call:** with no argument on an issue's branch it
  writes over that branch's log of the day. (#177, 2027-01-01)

## Git, shell and the machines

- **On a pull request that waited, fetch `main` before `/gh-pr-merge`,** or a check it owes surfaces
  late, at the merge's read of the issue bodies. (#69, 2026-11-26)
- **Take a skill's long bash block from the skill file by script,** with the run's values put in
  front, not retyped. (#52, 2026-11-27)
- **`Rscript -e` turns each pair of backslashes into one** (`"\\1"` reaches R as `"\1"`, an octal
  `\001`), under any shell, inside `$( )` or not, so put an expression with a backslash in a file, or write it with none. (#92, 2026-11-27)
- **Over ssh to a Mac a login shell prints escape codes on stdout:** send a tar stream through plain
  `ssh <host> 'cmd'`, not `bash -lc`. (#93, 2026-11-28)
- **The GitHub API's hourly limit is shared by every session on the account:** read `gh api
  rate_limit` before a scan that reads every Actions log, and wait for the reset when it is low.
  (#103, 2026-11-29)
- **GitHub runs no pull-request workflow while a pull request has merge conflicts:** where no checks appear
  after many minutes on a pull request whose base moved, read its `mergeable_state` first, and merge
  the base in when it says `dirty`. (#103, 2026-11-29)
- **A scratch script writes nowhere inside the tree:** write copies to the scratch directory.
  (#103, 2026-11-29)
- **Probe one repository per call when its answer decides something,** printing first how many items
  came back, one `gh api` call a repository: a command that listed two repositories' webhooks
  printed one URL, and it was read as the wrong repository's. (#8, 2026-12-01)
- **A registry flag can need work in repositories the plan does not name** (`showcase: true` needs a
  section in the organisation's capabilities file, or the registry check fails, and a How It Works
  step on the public website, or its build fails; `readme: true` stales every member README): read
  the flag's consumers before planning it. (#8, 2026-12-01)
- **A parked plan restates its member issues as they read at the park:** re-read each member's body at
  the build, before filing an umbrella. (#127, 2026-12-17)
- **A count of shared files says what it counts:** cut a prose count of an overlap in favour of what
  `backlog_moves.sh lanes` prints, or name its kind. (#134, 2026-12-18)
