# What each branch learned: long runs, choices on results and write-ups

**Verified:** 2026-12-29 against the previous text and the tree (nothing re-run), #170's lesson added 2026-12-30 · **Issues:** #11, #12, #13, #14, #15, #52, #59, #63, #67, #68, #69, #70, #79, #92, #93, #109, #121, #130, #132, #142, #151, #170 · **Produced by:** #132: the lessons each branch wrote, consolidated into two files, each rewritten as what to do, with the issue and date of every lesson in it

Read the topics a piece of work touches before its plan, a long run, or a review of a write-up.
This file holds "Logged runs, the mutation table and CI time", "Prototypes, rules and verdicts chosen on
results" and "Articles, write-ups and their review"; [`lessons.md`](lessons.md) holds "Models and
the code they share", "Tests and guards", "Readers", "The references and the reads against the two
books" and "Git, shell and the machines". A branch adds its own lessons under the topic that fits,
each ending with its issue and date; the working rules every model follows stay in `CLAUDE.md`.
The story behind a tag is in `planning/archive/`, under the issue's directory, or, where it has
none, the directory of the move that built it (#55 under #71's, #59 under #131's, #153 under
#155's).

## Logged runs, the mutation table and CI time

- **Run a model's new mutation rows by id before the logged runs** (`data-raw/recovery_mutate.R <id>
  ...`): a row no test notices shows in minutes, where a test added after the long runs costs them
  again. Before rows by id, check without running any that every edit's source is found exactly once
  in its row's file (parse `mutations` and count, as the script's own first check does), since a run
  by id checks only the rows it names, and run by id every row on each file the branch touched.
  (#11, 2026-11-21; #79, 2026-12-15)
- **Start and collect the logged runs with the driver,** from a clone of the branch on the machine
  the bundles name: `data-raw/runs_launch.sh <commit> <dir> [name ...]` (one clone and one port,
  `R_PARALLEL_PORT`, for each run), `runs_collect.sh [--logs-only] <commit> <dir>` (refuses a run
  not finished at that commit, and a checkout not at it: when this checkout is ahead, collect in the
  launch clone), `runs_compare.R <ref or dir>`; the runs are `runs_list.tsv`'s rows and
  `runs_collect-check.sh` shows each refusal red. Collect a run that stopped on what it measured
  with `--logs-only`, hold each bundle to the merged rows with `recovery_tables.R`, and tar files
  back from the other machine's clone with checksums compared. A launch whose workers fail to
  connect at once is run again unchanged. (#12, 2026-11-22; #92, 2026-11-27; #68, 2026-11-25; #70,
  2026-11-29)
- **Before the runs, say in the plan which numbers may move, and design the change so the run can
  show what did not:** a design of one column is searched as written, so a fit with no covariate is,
  to the last bit, the fit it was before. Before writing a word of the results, read `runs_compare.R
  origin/main` against what the plan said may move. A comparison must not report a key it skipped as
  compared: count the keys it compared. (#92, 2026-11-27; #68, 2026-11-25; #109, 2026-12-02)
- **Budget long runs from measured times, allowing for load.** Logged runs on the M4 Max: four in 36
  minutes, three side by side and then the samples run (peek#12; about 52 one after another by that
  note); four side by side, the multi-scale, samples, shared-water and starts scripts, in 78 (#92);
  ten in 41 (#68); eleven in 2 hours at a load near 42 (#109) and 2 hours 51 beside another job at a
  load up to 950 (#93). The samples run was last to end in the 41 minutes, at 42 kinds, and in the 2
  hours, at 102, so budget by its kinds. One after another, two logged runs and the samples one took
  52 minutes (#11). The whole mutation table at 4 workers there: 2 hours 10 for 537 rows (#63) and
  for 666 (#92), 1 hour 31 for 584 with less else running (#68); a row ran 1.79 times as long beside
  three others, so never take a quarter of the serial time. Rows by id have since run at 8 workers.
  (#11, 2026-11-21; #12, 2026-11-22; #63, 2026-11-25; #68, 2026-11-25; #92, 2026-11-27; #93,
  2026-11-28; #109, 2026-12-02)
- **Time a bootstrap run before launching it,** and split it so no one worker holds a design for
  hours. (#70, 2026-11-29)
- **A script that runs designs side by side splits them into parts, and each check fires when the
  parts it reads are in,** not when the main process prints or a design's last part arrives: list
  every `stop()` with where and when it fires. A run that stops kills its workers by pid, since a
  busy PSOCK worker reads `stopCluster()` only when its task ends. (#70, 2026-11-29)
- **Before rows by id, check the machine's load (`uptime`), check the mutation script's side-by-side
  driver on short rows and leave slow rows to the full run:** chosen rows first run every file they name with no mutation. (#63, 2026-11-25)
- **A mutation row's `what` says what the mutant does, a stop included:** read every row caught by
  errors alone (its `done` line in the log) against its `what`. (#121, 2026-12-15)
- **A mutation row's `tests` is an unanchored regex over test-file stems,** so a new test file whose
  stem contains an old row's filter is run by every such row: give a test with a row of its own a
  stem no other filter matches (`test-penalty-units.R`). (#70, 2026-11-29)
- **Never edit a script a run is reading, a mutation table's included:** run it from a copy.
  (#93, 2026-11-28)
- **`main` can move during the long runs:** fetch and merge before writing their results, run any
  rows it added by id, and name the commit a copied script came from. (#63, 2026-11-25)
- **A log's date is UTC at the run's start, and a feature branch's logs carry `i<N>`**
  (`data-raw/logs/*/README.md`); the alignment check adds it itself and writes no log where it cannot
  tell its branch. (#12, 2026-11-22)
- **`data-raw/overlap_smoothing.R` and `overlap_interval.R` are run again after any change to
  overlap's sources,** on the machine the bundles name; a changed choice goes to the owner.
  (#13, 2026-11-22)
- **The logged-run scripts print iNEXT's version for every model,** so iNEXT 3.0.0 or later is
  installed before any model's logged run. (#14, 2026-11-23)
- **A model's live recovery file is CI time:** before its pull request, time the suite, say at the
  gate what the file adds, and read the check's `timeout-minutes`
  (`.github/workflows/R-CMD-check.yaml`); a run over it reads `cancelled`, not failed.
  (#13, 2026-11-22)
- **On Linux, hold `OMP_NUM_THREADS` to 1 before running test files side by side** (R, `unmarked`
  and `TMB` there link OpenMP, and without it the suite side by side took about four times its
  serial time, the two timed on different runners; BLAS at one thread did not help). OpenMP reads it as R starts, so `Sys.setenv()` reaches only processes
  started afterwards. The Mac builds of `unmarked` and `TMB` link none, so a local run shows nothing, though other
  Mac builds do (`data.table`).
  (#151, 2026-12-25)
- **`r-lib/actions/setup-r` sets `options(Ncpus = 1)`, which testthat reads before
  `TESTTHAT_CPUS`,** so measure parallel arms through `data-raw/check_time.R`, which clears it and
  stops if the processes started are not those asked. `R CMD check` runs tests `--vanilla` and is not
  touched. (#151, 2026-12-25)
- **A test file split in two is proved by its parsed code, results and mutation rows, each by
  script** (code, and rows when given the base and split tables of `check_time.R`, by
  `data-raw/check_time-split.R`, written for #151's three files; results by `data-raw/check_time.R
  --compare`): check every row's `tests` pattern picks the tests it picked before; seconds by test
  come only from a serial run. (#151, 2026-12-25)
- **Plant a defect only where the new expectation is the one to see it.** The rows of occupancy's `fitted$p`
  reversed always turned four other tests red, so that row would have passed with the new expectation left out;
  reversed only where a site was left out, no test noticed until it was added. And a run by id first runs
  every test file its rows name: a second row that named occupancy's recovery file took the run from 40 seconds
  to over 10 minutes. (#170, 2026-12-30)

## Prototypes, rules and verdicts chosen on results

- **A choice made on results is made by a rule written before the run, with a producer:** a rule
  function (as in `R/recovery-overlap.R`), a `data-raw/` script, a log and a bundle, and a test holding the package's constant to
  the bundle's choice. Follow the rule when it disagrees with what the owner expected or with
  exploratory runs, and tell the owner what was not taken (in `research/recovery.md`). (#13, 2026-11-22; #14, 2026-11-23)
- **Say a choice made on results wherever the rule it feeds is said:** a rule written before its
  grid, but read on a number of samples chosen after the lines for both numbers had been seen, is
  not simply "a rule written before its run".
  (#92, 2026-11-27)
- **A fallback is an answer, told with what was not taken,** and a probe's verdicts are told as
  expectations. (#68, 2026-11-25)
- **A verdict carries its margin,** in Monte Carlo standard errors, and the article says "narrowly"
  under 2: a verdict at 2,000 surveys reversed at 10,000. A margin reads every number its verdict
  reads. (#11, 2026-11-21; #68, 2026-11-25)
- **A number a help page or article quotes has one producer,** a `data-raw/` script and its bundle,
  a prototype's numbers included, never a simulation in the article beside a log of the same survey.
  Hold a help page's numbers with a test of their bundle, as `test-recovery-bundle.R` holds
  richness's. (#11, 2026-11-21; #14, 2026-11-23)
- **Prototype before writing the tests:** the likelihood against its oracle (a fitted abundance
  per site biased p at any number of sites), and recovery, since an estimator agreeing with its
  oracle can still miss the bar. A bar set at a gate on an expectation is the prototype's first job.
  What it overturns goes to the owner by question before a test is written.
  (#12, 2026-11-22; #13, 2026-11-22; #14, 2026-11-23)
- **Read the paper before a plan takes a number from it:** a number can come from a package's help page,
  not the paper. (#13, 2026-11-22)
- **A wrapped package's interval is measured before it is reported,** against the truth a reader
  means, and say which truth where two differ. (#14, 2026-11-23)
- **Run a check over the easy end of the range before fixing its rule:** the best surveys, with
  nothing left to find, can fail it where the designs first written could not show it.
  (#14, 2026-11-23)
- **A design labelled hard at the gate is whatever the rule says once its facts are known:** compute
  each design's place against the rule from its facts before any fit. (#14, 2026-11-23)
- **Assert a hard case, and an article's guard, well inside what it measured,** at every seed tried:
  one at the margin of its first run failed on the next run of the same seed. (#13, 2026-11-22; #14, 2026-11-23)
- **"None is known" needs a scan that reaches the edge:** before writing that something does not
  happen, ask where it would. (#68, 2026-11-25)
- **A kind built exactly at a floor can read outside it by its last bit,** so read the floor less
  1e-9 wherever kinds are built at it, in the script and its test. (#92, 2026-11-27)
- **A rule held to an independent search measures that search too:** `unmarked`'s default stopping
  rule leaves a search up to 1e-3 short, so find the top of the likelihood before calling a fit
  short of it. (#93, 2026-11-28)
- **Where the top is flat and `unmarked`'s gradient numerical, two searches agree on coefficients
  only to about 1e-6, even at `reltol = 1e-12`,** so a test holding a fit to `unmarked` called
  directly gives both searches the same stopping tolerance, and sets the comparison's tolerance from
  measurement. (#93, 2026-11-28)
- **A seed chosen to show a case on a fit that stopped short can stop showing it** once the fit
  reaches the top, so reseed it; a check's row can also move across its limit when the fit reaches
  the top. (#93, 2026-11-28)
- **A probe at a tenth of the surveys can set a constant the run must match:** read its margins as
  about a third of the full run's, name the cells near their line first, and have the script stop
  where its answer is not the package's. (#109, 2026-12-02)
- **A coverage of a truth the fit does not estimate is not a measure of its intervals:** report the
  average against the truth and the standard error against the spread first, where fit and truth may
  be on different scales. (#142, 2026-12-18)
- **An average closer to the truth is not a more accurate estimate:** report the root mean square
  error and interval width beside any bias, and do not call that error a typical miss.
  (#59, 2026-12-26)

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
- **Run a sentence over what it names before it is written:** derive the count, plant the case, and
  search for its copies by its words, line breaks folded, in every file (`research/recovery.md`
  included, its prose getting the article's review round) rather than the one it was found in. Where rounds keep rewording a claim, cut it to what
  was run or point at the place that holds the list. A reviewer's proposed wording, its example and
  its settings included, is run before it is taken in. (#67, 2026-11-24; #14, 2026-11-23)
- **A sentence about "every survey measured", "what was tried" or "what a rule set" is checked
  against every artifact of that population,** not the one its author had in mind. (#92, 2026-11-27)
- **A sentence about results names the case and the statistic it is true of** (15 sites visited 10
  times is not "few sites", a root mean square error not a typical miss): list every claim about the
  subject and check each against its number. (#59, 2026-12-26)
- **A wrapped function with branches is described by one condition the code defines, written once and
  reused,** and grep for the phrase in every file before a round ends. (#14, 2026-11-23)
- **Run a sentence about the code on the code, across the settings it does not state** (`nsim`, the
  number of passes, a catch that rose, tied or was none), before a reviewer does: a comment, a
  help page and `research/recovery.md` are sentences about the code, not the code.
  (#52, 2026-11-27)
- **A claim found short twice is measured, not reworded again,** and cut to what holds by
  construction: the clock sign check's reach in hours was reworded three times, each false of some place.
  (#121, 2026-12-15)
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
- **A sentence that gives where an effect starts names the bar it was read by, and its guard reads every case the
  sentence covers:** "ran low from 65% up" was where the miss passed 2 percentage points, and its first guard read 25
  of 45 pairs. A help page cites an article only for a number the article prints. (#196, 2027-01-02)
- **A results label must not answer the check's own question:** checks tables say "no problem",
  "failed" and "not run", and an article keeps "pass" for a removal sweep. (#93, 2026-11-28)
- **Read a scripted edit back, and match re-wrapped prose with its line breaks folded:** assert the
  new text is in the file, or a replacement can do nothing without an error. A hand edit to prose is a
  change to review. (#67, 2026-11-24; #59, 2026-12-26; #121, 2026-12-15)
- **Write the account of a review from `git log` and the round files,** never from the round before's
  report, and take a count in it by script. (#69, 2026-11-26; #121, 2026-12-15)
- **A kept check log made before a fix to what it checks is stale:** rerun it at the commit holding
  the fix, and say in the log's README which commit it ran at. (#92, 2026-11-27)
- **Compressing notes loses conditions, referents and order that a check of names and numbers
  passes:** have a fresh reader walk every old and new sentence against each other; the author's own
  read of the same pairs found one thing to fix where that reader then found eleven. (#132, 2026-12-29)
