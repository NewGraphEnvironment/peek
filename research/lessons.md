# What each branch learned

**Verified:** 2026-12-30 · **Issues:** #8, #11, #12, #13, #14, #25, #26, #52, #55, #63, #67, #68, #69, #70, #92, #93, #103, #109, #79, #121, #127, #134, #142, #15, #130, #59, #162, #170 · **Produced by:** moved from `CLAUDE.md` at `6268c04` by #103, each lesson word for word with the issue and date it came from

The lessons each model's and reader's branch learned, by topic. They were the "What peek#N added"
lists of `CLAUDE.md` until #103, which moved them here to keep the text above that file's marker
under 30 KB. Read the topics a piece of work touches before its plan, a long run, or a review of
a write-up. A branch adds its own lessons here, under the topic that fits, each ending with its
issue and date; the working rules every model follows stay in `CLAUDE.md`.

## Models and the code they share

- **A new model adds functions, not branches in the logged-run script**:
  `data-raw/recovery_run.R <model>` finds `recovery_gof_<model>()`, `recovery_gof_sim_<model>`,
  `pk_fit_<model>` and `recovery_rule_<model>` by name. (#11, 2026-11-21)
- **A model with no likelihood says so in three places:** its name in `recovery_no_gof`
  (`R/recovery.R`), which the logged-run script, the fingerprint and the bundle test read;
  `convergence$none`, the reason its convergence rows are not run; and no design, so no
  boundary row and no `predict()`. The script's branch for it departs from "functions, not
  branches", as the starts block does. (#13, 2026-11-22)
- **A new file under `R/` that no model's recovery reads goes in a list outside the digests.**
  `recovery_sources_none` sits in `R/recovery.R`, which every model's digest reads, so a line
  there costs every logged run; a reader goes in `records_readers` (`R/records-columns.R`), which
  the bundle test reads beside it. A comment in `R/recovery.R` moves no digest. (#26, 2026-11-25)
- **A limit that is one number fixes the scale of what it reads.** The Hessian check's limit
  is an absolute 1e-6, so a search on orthonormal columns would have loosened it by the number
  of rows for every fit. The form is scaled so that an intercept stays the column of ones it
  was. Read every reader of a quantity before changing its scale. (#68, 2026-11-25)
- **What a model put into code every model shares is read in the pattern file**, as two rows
  were here (`bar_count`, `interval_follows_parameter`). The planted-defects runner reads
  `models` from the check, so a new model adds an entry and edits no case. (#52, 2026-11-27)
- **Grep `R/` for a new internal name before using it.** `recovery_range_choose()` was richness's;
  its file loads later, so it silently replaced the new function, and the tests failed with
  richness's error. (#92, 2026-11-27)

- **A second statistic in a check every model shares costs every logged run, and the run shows
  nothing else moved.** `pk_diag_gof()` and `data-raw/recovery_run.R` are in every model's
  digest, so removal's second goodness-of-fit row rebuilt ten bundles. Reading every statistic on
  the one set of simulated surveys kept each draw where it was: every number of every other
  model, and removal's pooled row, came back identical, which `runs_compare.R` showed once it
  compared what it said it compared. (#109, 2026-12-02)
- **Two results that must share their cells are cut by one function.** The history and its matrix
  of days both read `history_periods()`, and the short visits and the days both `history_out()`,
  so a change to where a period begins cannot reach one of them alone. (#130, 2026-12-24)

## Logged runs, the mutation table and CI time

- **A mutation row's `what` says what the mutant does, a stop included.** Two rows said "let
  through" where the mutant stopped the read at a later guard with a wrong message, caught as an
  error; join each row's `done` line in the log to its `what` and read every row caught by
  errors alone. (#121, 2026-12-15)
- **Run a model's new mutation rows by id before the logged runs**
  (`Rscript data-raw/recovery_mutate.R <id> ...`): a row no test notices is found in minutes
  that way, and a test added for it after the long runs costs them again. Both logged runs with
  the samples measurement took 52 minutes. (#11, 2026-11-21)
- **The logged runs can run side by side**, each model in its own clone on the machine the
  bundles name: 36 minutes for three models and the samples run, against about 52 one after
  another. `data-raw/recovery_run-merge.R` puts each clone's rows into `research/` by the
  logged-run script's own rule, and `recovery_tables.R` then holds each bundle to them.
  Since peek#91 a script starts and collects them: `data-raw/runs_launch.sh <commit> <dir>
  [name ...]` clones the checkout once a run and gives each a port, `data-raw/runs_collect.sh
  [--logs-only] <commit> <dir>` refuses a run not finished at that commit before it copies
  anything back, and `data-raw/runs_compare.R <ref or dir>` says what moved in each bundle. The
  runs are the rows of `data-raw/runs_list.tsv`; `data-raw/runs_collect-check.sh` shows each
  refusal red. A run that stopped on what it measured is collected with `--logs-only`. (#12, 2026-11-22)
- **A log's date is UTC at the run's start**, and a feature branch's logs carry `i<N>`
  (`data-raw/logs/*/README.md`). The alignment check adds it itself from the branch's name
  (peek#54), and writes no log where it cannot tell which branch it is on. (#12, 2026-11-22)
- **Two more bundles follow overlap's sources:** `data-raw/overlap_smoothing.R` and
  `data-raw/overlap_interval.R` are run again, on the machine the bundles name, after any
  change to them, and a changed choice goes to the owner. (#13, 2026-11-22)
- **A model's live recovery file is CI time.** After #13 `R-CMD-check` takes 35 to 58 minutes
  on GitHub's runners (four runs of one suite), where it took 22 before, and the first run on
  `main` was cancelled at the shared workflow's 45-minute limit: a timeout reads `cancelled`,
  not failed. The limit is now 90 (`.github/workflows/R-CMD-check.yaml` says how it was
  sized). Before a model's pull request, time the suite, say at the gate what its live file
  adds, and read that limit again. (#13, 2026-11-22)
- **The logged-run scripts print iNEXT's version for every model,** so iNEXT 3.0.0 or later
  is installed on the machine before any model's logged run, not only richness's. (#14, 2026-11-23)
- **Budget the whole table at about 2 hours 10 minutes at 4 workers on the M4 Max**, not a
  quarter of the serial time: a row ran 1.79 times as long beside three others, so the rows
  took 112 minutes against 251. `--workers` above 4 is untested. (#63, 2026-11-25)
- **Check the driver on short rows, and check the machine's load first** (`uptime`). Chosen
  rows run every file they name with no mutation first, so nine rows naming the live overlap
  and multi-scale files took 35 minutes before their first row on the M1 Max at a load of 37,
  and would have outrun a 3-hour cap. Leave the slow rows to the full run. (#63, 2026-11-25)
- **`main` can move during the long runs**: fetch and merge it before writing their results,
  run any rows it added by id, and name the commit a copied script came from (`main`'s
  serial script at `4d14dbb`, not "`main`'s script"). (#63, 2026-11-25)
- **Design the change so that the long run can show what did not move.** A design of one
  column is searched as written, so a fit with no covariate is the same fit to the last bit:
  seven of multi-scale's eight designs, and the other four models, came back identical in
  every number, and a script compared each bundle with the one before. Say before the runs
  which numbers may move. (#68, 2026-11-25)
- **The ten runs side by side took 41 minutes**, each in its own clone, with a port each
  (`R_PARALLEL_PORT`) for the two scripts that make workers; the samples script, 42 kinds, was
  the last to end. A launch whose workers fail to connect at once is run again unchanged. The
  whole mutation table, 584 rows, took 1 hour 31 minutes at 4 workers, against 2 hours 10 for
  537 at peek#63, when more else ran on the machine. (#68, 2026-11-25)
- **Start and collect the logged runs with the driver** (`data-raw/runs_launch.sh`,
  `runs_collect.sh`, `runs_compare.R`, one list in `data-raw/runs_list.tsv`), from a clone of the
  branch on the machine the bundles name. Four runs side by side (multi-scale, samples, shared
  water, the starts scan) took 1 hour 18 minutes on the M4 Max; the whole table, 666 rows,
  2 hours 10 minutes at 4 workers. Read `runs_compare.R origin/main` against what the plan said
  may move before writing a word of the results. (#92, 2026-11-27)
- **Never edit a script a run is reading, a mutation table's included.** Two runs ended in a
  parse error after "finished" because rows were added mid-run; run the script from a copy. (#93, 2026-11-28)
- **The eleven runs side by side took 2 hours 51 minutes on the M4 Max** with another session's
  job beside them (load up to 950), where four took 78 minutes at peek#92. (#93, 2026-11-28)
- **A script that runs designs side by side splits them into parts, and each check fires when
  the parts it reads are in.** Four review rounds found one mechanism: checks assumed to fire
  when the main process prints, or when a design's last part arrives. What ended it was every
  `stop()` in the script, listed by R's parser, with where and when it fires. A run that stops
  kills its workers by pid: a busy PSOCK worker reads `stopCluster()` only when its task ends. (#70, 2026-11-29)
- **Time a bootstrap run before launching it.** `covariates` took 2.75 s a survey per penalty on
  the M1 Max at 20 surveys, so one worker per design would have held the run 5 to 6 hours on that
  design alone; split by penalty, the whole run took 5 h 19 min on a shared M4 Max. (#70, 2026-11-29)
- **A mutation row's `tests` is an unanchored regex over test-file stems,** so a new test file
  whose stem contains an old row's filter (`pk_fit_occupancy-penalty`) is run by every such row.
  Give a test a row of its own a stem no other filter matches (`test-penalty-units.R`). (#70, 2026-11-29)
- **Collect the logged runs in the launch clone when this checkout is ahead of the run's
  commit:** `runs_collect.sh` refuses any other checkout. Run it on the M4 in the clone, then tar
  the files back and compare checksums. (#70, 2026-11-29)

- **The eleven runs side by side took 2 hours on the M4 Max at a load near 42**, the samples
  run (102 kinds, 24 of them new) the last to end; a probe of the 36 kinds its new rule reads, at
  1,000 surveys, took 2 minutes on the M1 Max. A comparison that skips a key must not report it: `runs_compare.R` printed "every
  number identical" over keys whose row counts differed and so were never compared (#109's
  code-check round 1). It now counts the keys it compared. (#109, 2026-12-02)

- **Before running rows by id, check every row's source against the tree, without running any**
  (parse `mutations` and count each edit's source once, as the script's own first check does): a
  run by id checks only the rows it names, so a row on a file the branch moved stays broken until
  the whole table stops on it. Two rows were found that way in seconds, the two the plan review
  had predicted; run by id every row on each file the branch touched, not only its new ones. (#79, 2026-12-15)

- **A runner's R profile sets `options(Ncpus = 1)`, and testthat reads it before
  `TESTTHAT_CPUS`.** `r-lib/actions/setup-r` writes it, so a measure of parallel arms in a plain
  `Rscript` would have run one test process in each; `R CMD check` runs tests with `--vanilla`
  and is not touched. `data-raw/check_time.R` clears the option and stops where the processes
  started are not the number asked. (#151, 2026-12-25)
- **A test file split in two is proved by its parsed code, its results and its mutation rows,
  each by script.** `data-raw/check_time-split.R` holds the two new files and the helper to the
  old file's top-level expressions (comments aside), and each mutation row's `tests` pattern to
  the tests it picked before: two anchored patterns (`recovery-overlap$`) would have missed the
  `-hard` files. Seconds by test can only be read from a serial run. (#151, 2026-12-25)
- **On Linux, hold `OMP_NUM_THREADS` to 1 before running test files side by side.** R there links
  OpenMP, and so do `unmarked` and `TMB`; each process takes a thread a core, and several wait on
  each other. On the check's runner, four copies of the occupancy recovery file each took 234 s
  with one thread and passed 1,500 s without it, and the suite side by side took about four times
  its serial time, the two timed on different runners. BLAS at one thread did not help. The Mac
  builds of `unmarked` and `TMB` link no OpenMP, so no local run showed it; other Mac builds do
  (`data.table`). OpenMP reads the variable as R starts, so `Sys.setenv()` reaches only processes
  started afterwards. (#151, 2026-12-25)
- **Plant a defect only where the new expectation is the one to see it.** The rows of occupancy's `fitted$p`
  reversed always turned four other tests red, so that row would have passed with the new expectation left out;
  reversed only where a site was left out, no test noticed until it was added. And a run by id first runs
  every test file its rows name: a second row that named occupancy's recovery file took the run from 40 seconds
  to over 10 minutes. (#170, 2026-12-30)

## Prototypes, rules and verdicts chosen on results

- **A verdict carries its margin.** A yes or no read off one run's mean is stored with its
  distance from the line in Monte Carlo standard errors, and the article says "narrowly" under
  2: a verdict at 2,000 surveys reversed at 10,000. A measurement an article quotes has one
  producer, a `data-raw/` script and its bundle (`data-raw/multiscale_samples.R`), never a
  simulation in the article beside a log of the same survey. (#11, 2026-11-21)
- **Prototype the likelihood against its oracle before writing the tests.** The gate's plan
  fitted abundance at each site as a parameter beside p; a 400-survey prototype showed p biased
  high at any number of sites (one parameter per site), and `multinomPois()` disagreed on the
  first survey. The conditional likelihood replaced it, by question, before a test was written. (#12, 2026-11-22)
- **Read the paper before a plan takes a number from it.** The plan took the count at which
  the estimator changes as the paper's; the paper gives a direction and no count, and the
  number was a package's help page. And an estimator that agrees with its oracle can still
  miss the bar: the paper's smoothing did, so recovery was prototyped before the tests. (#13, 2026-11-22)
- **A choice made on results is made by a rule written before the run, with a producer.** The
  smoothing, the detections floor and the interval each have a rule in `R/recovery-overlap.R`
  (`recovery_smoothing_choose()`, `recovery_interval_choose()`), a `data-raw/` script, a log
  and a bundle, and a test holds the package's constant to the bundle's choice. Where the
  rule's answer is not the one the owner was told to expect (a floor of 400, not 200), the
  rule is followed and the owner is told, with the alternative not taken. (#13, 2026-11-22)
- **Assert a hard case well inside what it measured.** One set at the margin of its first run
  (4.0 Monte Carlo errors, asserted as more than 4) failed on the next run of the same seed. (#13, 2026-11-22)
- **A bar set at a gate on an expectation is the prototype's first job.** The gate gave
  richness a bar for a lower bound, on the expectation that Chao's estimate sits below the
  truth. The prototype showed it runs 2 to 4% above the truth from about 150 units, and that
  iNEXT's interval, which starts above the species observed wherever its estimate adds
  species, holds the truth in as few as 61% of surveys. Both went to the owner by question
  before a recovery test was written, and the bar, the interval and the range all changed. (#14, 2026-11-23)
- **A wrapped package's interval is measured before it is reported,** on the truth a reader
  means. iNEXT's interval for sample coverage is built for the coverage surveys have on
  average; against a survey's own coverage it held about three times in four, so a fit
  reports none. Say which truth a number is held against where the two differ. (#14, 2026-11-23)
- **A number a help page or an article quotes has a producer, a prototype's included.** The two
  measurements above first lived in a scratch prototype; `data-raw/richness_range.R` now makes
  both, and its bundle test holds the numbers the help page gives for each. (#14, 2026-11-23)
- **Run a check over the easy end of the range before fixing its rule.** Two rows of the
  sample check failed on the best surveys, where nothing is left to find and so no species is
  seen once or twice. The range run, which reached 2,000 units, showed it; the designs first
  written, at 60 and 150, could not have. (#14, 2026-11-23)
- **The rule is read as written when it disagrees with the exploratory runs.** They pointed to
  a floor of about 150 units; the rule, with its two Monte Carlo errors to spare and "at every
  larger size", gave 600, because 400 is half an error short. The owner is told what was not
  taken (`research/recovery.md`). (#14, 2026-11-23)
- **A design labelled hard at the gate is whatever the rule says once its facts are known.**
  `many_rare` met every part of the rule first written, since its expected coverage is 98%:
  coverage counts detections, and rare species have few. Compute each design's place against
  the rule from its facts before any fit. (#14, 2026-11-23)
- **An article's guard is held well inside what it measured, as a hard case is.** A guard
  written in a review fix held at the logged seed by half a Monte Carlo error; the next
  reviewer ran 24 seeds and it stopped the render at 6. Guard what holds at every seed tried. (#14, 2026-11-23)
- **A margin reads every number its verdict reads.** The samples script's margin left
  coverage out because none was near its line then. On the grid's top row coverage was what
  decided, with the margin at +3.6 and the verdict no. (#68, 2026-11-25)
- **A fallback is an answer, told with what was not taken.** No value of the gate's grid
  qualified, the rule gave its fallback, and a second line measured beside the grid (three
  samples a site) showed what the same rule would have read there. A plan review's probe had
  that reading wrong at a fifth of the size: say a probe's verdicts as expectations. (#68, 2026-11-25)
- **"None is known" needs a scan that reaches the edge.** A prototype's scans, all away from a
  boundary, found no survey on which the two starts end apart; a reviewer found 46 in 600 with
  theta near 1. Before writing that something does not happen, ask where it would. (#68, 2026-11-25)
- **A kind built exactly at a floor can read as outside it by its last bit**: a site detection
  that is a mean over sites, or a solve to 1e-12, lands under the value it was built for. Read a
  floor less 1e-9 wherever kinds are built at it, in the script and in its test alike. (#92, 2026-11-27)
- **A choice made on results is said wherever the rule it feeds is said.** The floor's rule was
  written before its grid, but which number of samples it is read on was chosen after both had
  been seen; three files said "set by a rule written before its run" without that clause. (#92, 2026-11-27)
- **A rule held to an independent search measures that search too.** #85's rule (within 1e-6 of
  unmarked on `poly`'s columns) failed on the form because unmarked's default stopping rule
  leaves either search up to 1e-3 short; a tight search of the likelihood written apart gave
  each survey's top, and showed which was short. Find the top before calling a fit short of it. (#93, 2026-11-28)
- **Two searches agree on coefficients only to about 1e-6, even at `reltol = 1e-12`**, where the
  top is flat and unmarked's gradient numerical: a test holding a fit to unmarked called directly
  gives both the same tolerance and a tolerance set from measurement (`progress.md` of #93 lists
  twenty). (#93, 2026-11-28)
- **A seed chosen to show a case on a fit that stopped short can stop showing it** once the fit
  reaches the top: a state test and the steep quadratic's were reseeded, and a separation's
  headline `boundary` row moved across its limit. (#93, 2026-11-28)

- **A probe at a tenth of the surveys can set a constant the run must match**: the floor above
  occupancy 0.5 was set to what 1,000 surveys a kind read, and 10,000 read the same. Read its
  margins as about a third of the full run's, and name the cells near their line before the run;
  the samples script stops where its answer is not the package's. (#109, 2026-12-02)
- **A coverage of a truth the fit does not estimate is not a measure of its intervals.** #139's
  simulation put the place-level slope at 0.8; the fit that left the place out covered it in 55% of
  surveys, but its slope averaged 0.60, and its standard error, at 0.81 of the spread, alone would
  have covered about 89%. Report the average against the truth and the standard error against the
  spread before a coverage, wherever the fit and the truth may be on different scales. (#142,
  2026-12-18)

- **An average closer to the truth is not a more accurate estimate.** Pooling a site's visits moved the
  average at 15 sites from 24.1 species to 29.1 (truth 30), and one estimate's root mean square error
  from 8.9 to 11.4. The plan's first draft read only the average; report the root mean square error and
  the width of the interval beside any bias. Nor is that error a typical miss: the pooled estimate was
  the closer of the two in 61% of those surveys, and its large misses made the error. (#59, 2026-12-26)

## Tests and guards

- **Keep the tests of a model's designs and rules apart from its live runs**
  (`test-recovery-<model>-designs.R`): a mutation row on a rule then costs seconds, where
  overlap's live file takes twelve minutes, a bootstrap inside each of 9,000 fits. (#13, 2026-11-22)
- **A script that reads a fit's checks by name refuses a table with a number missing.** The
  range script named a row the check had dropped and wrote its share as `NA` with no word. (#14, 2026-11-23)
- **A control sees a fault in what the kinds share, not in what they vary.** The shared-water
  script's control met the bar with the correlation it draws reversed. A script that varies
  something reports what it drew, at every class of unit the draw acts on, and stops unless
  that is what each kind names: a guard on one class of site of six let two more faults by. (#68, 2026-11-25)
- **A test on where an ill-conditioned search stops reads the machine.** `options(matprod =
  "internal")` is a second arithmetic on one machine: run a new numeric assertion under it,
  and hold two searches to each other no tighter than a search's own noise (1e-6, not 1e-8). (#68, 2026-11-25)
- **A row naming several test files is noticed when any one goes red.** Where each of several
  tests must notice a defect, it is planted once for each. (#68, 2026-11-25)
- **A rule's rows that name its own fast tests leave the bundle's test green.** The whole
  table found it: the test holding the package's floor to the bundle's answer was reached by
  no row until two named the bundle's tests. (#68, 2026-11-25)
- **A test plants its defect, and a mutation row proves it did.** Three tests, one each for
  the genus initial, a stray quote and an encoding, planted nothing their guard catches, and
  passed. Only an unnoticed row showed it. (#25, 2026-11-25)
- **State what a reader reads once, by its rule, and test each consequence.** Three review rounds
  each found a case missing from hand lists of what `cited_keys()` reads in a chunk; what ended it
  was its rule written as the pattern runs it and the reader held to R's parser over every R
  chunk of the articles (2,842 lines, 1,701 strings, none missed). (#93, 2026-11-28)
- **A stand-in for a backend function forwards `...`.** `data-raw/recovery_run-penalised.R`
  stands `occuPEN()` in for `occu()`; when #93 made the fit pass `control`, the stand-in took it
  into `...` and dropped it, and its lambda-0 guard would have stopped three designs. After any
  change to how `R/` calls a wrapped function, run a short run of each script that mocks it. (#70, 2026-11-29)
- **A scrub and the scan that checks it must not share one predicate.** #103 scrubbed the tree
  with the scan's own patterns, so a form no pattern named (a name capitalised, inside an
  identifier, in a reversed path, a second login's directory) was invisible to both, and three
  review rounds each found one more. What ended it was an enumeration of every private term as a
  bare string, case ignored, any non-alphanumeric boundary and none after a path prefix, over
  every tracked file, each hit classified. Decide a pattern's boundary on each side apart: `-`
  before a host name is `grep -m1`, after it a branch name. (#103, 2026-11-29)
- **A table copied from a scan is restated after every rescan, including the narration of the
  runs.** Five runs in one day each moved a few cells, and one count split across a line was
  missed once. (#103, 2026-11-29)

- **A test of an order needs its input out of that order.** A grouping rewritten to keep first
  appearance left the hand-worked test's rows already in time order, so dropping the sort went
  unnoticed until a reviewer planted it. (#55, 2026-12-01)
- **testthat 3e ignores `scale =` in `expect_equal()`**, with only a warning, so a tolerance meant
  as half a minute was relative to values of several hundred; write an absolute bound as
  `expect_lt(max(abs(got - want)), bound)`. (#55, 2026-12-01)

- **A rule's step is shown red only by a case that reaches it.** Two of the 39 rows run by id
  went unnoticed: the level read at two passes reached the same answer through the preferred
  candidate, and with two candidates the rule returns before its two-pass step can meet one that
  lost at three passes. A test with three candidates, through the rule's `facts`, reaches it. (#109, 2026-12-02)

- **A hand-worked test of a vectorised step needs two groups that differ in what is recycled.**
  Rows spread over a deployment's pieces took their first piece from a vector recycled, not
  repeated, and every hand test had one deployment's rows spread, so recycling read right; the
  example on the shipped Wildlife Insights bundle found it. Run the example on real data before
  the review. (#79, 2026-12-15)
- **An absence has several forms, and a guard written for one lets the rest by.** A missing
  number formatted as text is "NA", which `anyNA()` does not see; the fix for it took `NA` as the
  only absence, and a blank value passed it the next round. What ended it was an enumeration of
  every argument and read column through every form (missing of each type, `NaN`, blank, white
  space, zero length, `NULL`, infinite): 49 cases, each refused or handled. (#79, 2026-12-15)
- **Which input stops a radix sort is measured at each call site, not read from one
  reproduction.** A radix sort checks the encoding of only the first element of its first key,
  so a site of unknown encoding stops `pk_history_build()` and leaves the event and effort steps,
  whose first key is the survey, alone; and two of their five sorts are reached by one argument
  only. A plan that copied "each step stops on an accented site" would have built tests that
  could not go red. (#127, 2026-12-17)
- **A sort and the grouping after it must hold the same strings equal.** Sorting text keys by
  their rank (`match()` against the sorted distinct strings) holds one name spelled in Latin-1
  and in UTF-8 as one; pasting the text for the group after it keeps the two apart in a C locale,
  so one site seen 10 minutes apart came out as three events (the other pasted keys, in the
  history and the day and week tally, still split in a C locale: #135). `pk_events_group()` groups by the
  same ranks it sorts by, and the tests assert an exact vector in both locales, since a set of
  events passes on `main` in C. (#129, 2026-12-17)
- **`is.numeric(NA)` is FALSE.** A "must be a number" refusal also refuses a column of nothing but
  `NA` typed by hand, or read blank by `read.csv()`, which is logical: ask whether all of it is
  missing first, and test the refusal with `NA`, `NA_character_` and `NaN`. (#130, 2026-12-24)
- **Compare a share in whole seconds and with one division.** `seconds / 86400 / days < share`
  puts a visit out for exactly a tenth of a week under a tenth; `seconds / (days * 86400)` does
  not. Hold the edge with a case written to sit on it. (#130, 2026-12-24)
- **A defect no row can show red may be guarding nothing.** Cuts kept untouched times out of a
  move to the cameras' clock and back, to save their last bit; the row that removed it went
  unnoticed, since adding and taking off one number is exact while a time keeps its power of two
  (2004 to 2038). The branch went, not the test. (#130, 2026-12-24)

- **A mutation row whose lines move into a helper can be noticed for the wrong reason.** One row's
  replacement named a variable the lift put out of scope: brought to its new source and no further, it would
  have failed 17 tests on a missing object, and read as noticed. After a lift, check that each replacement names only
  what is in scope, beside checking that its source is found once. (#59, 2026-12-26)
- **`warning()` escapes text beyond ASCII in a C locale, whatever it is given.** `records_text()` keeps
  a Latin-1 name's characters in a refusal made with `chk::abort_chk()`, and in a warning
  only changes which escape is written, so test a name's bytes on the refusal only. (#59, 2026-12-26)

## Readers

- **A reader is tested on empty input and on each value its source can write.** Two review rounds
  found a scalar beside a zero-length column and an `ifelse()` returning logical at zero length;
  knowledge's files restored through arrow write flags as `true`; `strptime()` read
  `2010-08-01junk` as a date. Run the reader on a cut with no catch and a file with no rows. (#26, 2026-11-25)
- **R's `as.numeric()` reads some 17-digit text one unit in the last place off**
  (`as.numeric(sprintf("%.17g", 192 * 2.1)) == 192 * 2.1` is FALSE on R 4.5.2): measure a
  difference in units, never with a tolerance named as if it were one. (#26, 2026-11-25)
- **A count of a source's units is taken on the property, not a label that stands in for it.**
  Passes are numbered across a visit's methods, and some visits give each pass its own method,
  so "a pass numbered 3" is not "three passes of one method". (#26, 2026-11-25)
- **A reader of a CSV tests that every line is a record, on the file's bytes, not what
  read.csv says.** Five review rounds found one mechanism: each guard tested one form of
  "missing" or "malformed" (an empty field, an error, one warning's English text, an
  `as.integer()`). A stray quote swallows rows with no warning, and two of them pair across
  lines. `wi_csv_read()` (`R/records-wi.R`) cuts records where quotes balance and holds each
  to the field grammar and the header's field count. It supplies the missing final newline,
  stops on every warning, and requires rows read to equal records. The Wildlife Insights
  bundles quote only where needed and end without a newline. (#25, 2026-11-25)
- **One pattern for "white space alone".** A no-break-space fix reached the trim and missed
  four other tests of an empty name, id, reason or fix. They now share `wi_space`. (#25, 2026-11-25)
- **Measure the source before the gate's questions.** Counting the real bundles before
  asking turned two vague questions into numbered ones: how many pictures fall outside a
  deployment, and how many repeat a taxon in a second. It also found the second question,
  which the issue had not asked. (#25, 2026-11-25)

- **Order text from a copy marked `"bytes"`, never through `enc2utf8()`.** A table from
  `read.csv()` holds text of unknown encoding: a radix sort refuses it, and `enc2utf8()` writes
  it as escapes in a C locale, so a taxon there lost its times with no warning. Test the step
  under `Sys.setlocale("LC_CTYPE", "C")` too. The older steps after the read are #118. (#55, 2026-12-01)
- **A site code a CSV reader takes as a number becomes "1e+05" under `as.character()`:** format
  it with `scientific = FALSE`, or it names no site in the table. (#55, 2026-12-01)
- **Key by place, not by pasted text.** `paste()` holds a name's Latin-1 and UTF-8 spellings apart
  in a C locale, where `match()` holds them as one name in every locale, so a key built by pasting
  split a site into two with no error: an `NA` where the taxon was detected, a site twice on each
  day. A key over several columns is the `match()` of each column's codes, pasted as numbers
  (`records_key()`), never of the text. (#140, 2026-12-19)
- **A name written into a message or a returned name is the first row's own text, with
  `enc2utf8()` on the strings declared Latin-1 only.** `paste()` of Latin-1 text in a C locale
  writes the escape `<e8>`, and `enc2utf8()` of text of unknown encoding does the same, so
  neither alone gives the characters (`records_text()`). Compare the bytes of a name
  (`charToRaw()`), not a message's regexp, which cannot see an escape. (#140, 2026-12-19)
- **A test of a locale-dependent fix reaches the fix through the argument that reaches it, in the
  locale where it fails.** `as.numeric()` on a Latin-1 label stops only in a UTF-8 locale, so
  `in_both_locales()` would make its C pass vacuous; the Latin-1 session is reached in-process with
  `Sys.setlocale("LC_CTYPE", "en_US.ISO8859-1")` and skipped where it is absent, and the mutation
  row that flips its flag is noticed only there. Run the whole suite in that locale too: `Encoding<-`
  refuses a zero-length value, so a branch taken on its flag failed on every empty sort, which only a
  Latin-1 session reaches. (#140, 2026-12-19)
- **Prove a correction by undoing a planted error.** Write the made-up bundle with the error in it,
  read it with the fix, and require the whole read (records, deployments, dropped rows and every
  other check) `identical()` to the untouched bundle's. It needs no expected values typed, and a
  picture on the start date but before the start time told a check by date from one by time. (#153, 2026-12-25)
- **Try a fix on a large bundle by cutting it to one deployment first.** One pass over the image
  files for the candidates' lines, then a bundle of each deployment's pictures: three deployments,
  read before and after the fix, took 7 seconds in all, where one read of the whole survey takes
  about 85, and their dropped rows were `identical()` to the survey's. (#153, 2026-12-25)
- **Refuse a file name given as a number; never write the number back as text.** Writing it in
  digits cured the `1e+05` a review had found and left the silent case: `read.csv()` makes
  `...123` and `...125`, 17 digits, both `...124`, so a fix took out the wrong picture with no
  message. Leading zeros are gone too. A column with nothing in it comes as logical `NA`, and is an
  empty value, not a number. (#162, 2026-12-29)
- **Before testing a check that filters, look at the filtered value in the made-up bundle.** Every
  time in it ended `:00`, which the check of shared pictures leaves out, so a planted case could not
  have been found; its file names were empty, and the example's follow the order it was simulated in,
  not time. All three were found while planning, by probing the bundles. (#162, 2026-12-27)
- **A tie-break can hide the defect a row restores.** Comparing 17-digit numbers as doubles left the
  order right, since names equal in number are then ordered by the name. The test needed a second
  number that disagrees with the first (`...123-2`, `...124-1`). (#162, 2026-12-29)

- **A step that merges rows is held to what the rows said apart.** `pk_records_pool()` is tested as one
  equality: the pool's history is its names' own put together, on drawn tables, for every kind of
  visit. It found what the issue's written rule missed, an unknown row beside a timed detection that
  the other weeks still need (78 histories by days, over 150 drawn tables). (#161, 2026-12-29)
- **Where a function checks its table first and last, the test of the first gives it a table the work
  between would mend.** A missing column is refused by either check with one message, so the mutation
  row that took the first away went unnoticed; a taxon said twice in a unit is merged away before the
  last check sees it. (#161, 2026-12-29)
- **A column can be an array of one dimension.** `x$total <- tapply(...)[x$site]` makes one, so "it has
  a `dim`" is not "it is a matrix": ask for `length(dim(v)) > 1`. (#161, 2026-12-29)

## Articles, write-ups and their review

- **Render an article for review from an install of the branch in a scratch library**
  (`R CMD INSTALL --library=<scratch> .`, then `R_LIBS=<scratch>`), not `pkgload::load_all()`:
  `citation("peek")` fails under it in a worktree. (#11, 2026-11-21)
- **Lint and render against an install of the branch in a scratch library**
  (`R_LIBS=<scratch>`): the copy of peek in the user library can be older than `main`, and
  `lintr` then reports names the branch did not add. (#14, 2026-11-23)
- **A wrapped function with branches is described by one condition the code defines, written
  once and reused** ("where its estimate adds species"). Three review rounds in a row found
  the same overstatement one clause over, in the help page, the article, NEWS, this file and
  a comment: grep for the phrase in every file before a round ends. (#14, 2026-11-23)
- **A bound printed in prose is rounded up at the precision printed, and its guard holds the
  printed value.** The article printed "within 0.02 percentage points" from a bound rounded
  down, beside a guard five times looser. (#14, 2026-11-23)
- **Search siblings with line breaks folded.** A sentence removed from the article lived on
  in `research/recovery.md`, split across a line, where a grep for the phrase could not see
  it. The research section's prose gets the same review round as the article's. (#14, 2026-11-23)
- **The copy of an article sent for a phone read needs `img{max-width:100%}` added:** the
  standalone page's figures overflow a narrow screen, where the site styles them itself.
  Headless Chrome's window is no narrower than about 500 px, so a 390 px screenshot is a crop. (#14, 2026-11-23)
- **Run a sentence over what it names before it is written.** "Every citation", "each page and
  quote", "no row can reach them": four review rounds each found such sentences untrue, most
  of them inside the round before's fix, and one was a reviewer's own wording taken in unrun.
  Derive the count, plant the case, and search for the sentence's copies by its words, not
  by the file it was first found in. Where rounds keep rewording a claim, cut it back to
  what was run, or point at the one place that holds the list. (#67, 2026-11-24)
- **Read an edit back.** A scripted replacement recorded as made had not landed, and the next
  round found the old sentence. Assert the new text is in the file after writing it. (#67, 2026-11-24)
- **Two reviews: the code before the long runs, the write-up after them.** The second found
  twelve problems in new prose, four of them wrong statements, and the round on its fixes
  eight more, so budget both. What ended it was a list: every number and quantified claim of
  the new prose as a row, with its source and the value there (207 rows). (#68, 2026-11-25)
- **A caption says which truth each column is held against.** "Its DNA is in 60% of the
  samples at a site that holds it" was a site's own share, and untrue once DNA is carried in. (#68, 2026-11-25)
- **An enumeration that ends a review loop takes its set by construction:** every sentence the
  branch wrote or changed, from the diff (250). The first, filtered on quantifier words, kept 12
  of 14 sentences earlier rounds had found wrong and read no row of one file. (#69, 2026-11-26)
- **The account of a review is written from `git log` and the round files,** never from the
  round before's report: the last round's six findings were all in that account. (#69, 2026-11-26)
- **Run a sentence about the code on the code, across the settings it does not state**, before
  a reviewer does: `nsim`, the number of passes, a catch that rose, tied or was none. Four
  review rounds each found the same thing one step on: a fix that repeated the reviewer's
  account and its one example; a list of evidence that took a comment as what a sentence rests
  on; a fix that carried the reviewer's `nsim`. (#52, 2026-11-27)
- **A comment, a help page and `research/recovery.md` are sentences about the code, not the
  code.** Two taken as evidence were false at an edge: one was a defect in the package
  (peek#98) and one a false sentence in the public article (peek#99). (#52, 2026-11-27)
- **The list that ends a review credits each row from git**, to the reader who read it as it
  stands, and names what cannot be run. Its first form credited one reading to every row. (#52, 2026-11-27)
- **A kept check log made before a fix to what it checks is stale**: rerun it at the commit that
  holds the fix, and say in the log's README which commit it ran at. (#92, 2026-11-27)
- **A sentence about "every survey measured", "what was tried" or "what a rule set" is checked
  against every artifact of that population**, not the one its author had in mind. Three rounds
  of the write-up's review each found one: "every survey measured inside the rule meets the bar"
  was true of the samples bundle and false of the shared-water designs inside the rule; "not
  tried" was false of a grid the article printed. What ended it: the 203 sentences of the diff,
  each with its source and value, and the claims cut back to what was measured. (#92, 2026-11-27)
- **An enumeration's stated scope is its script's filters, at a named commit.** The moved-cells
  script left out values printing as 0/1 and new values of `NA` while its prose said "every
  cell", and a sentence enumeration taken before the last paragraph of the write-up missed it.
  A pool check that finds a number in a log proves the number has a producer, not that it is
  the right one: the mutation log alone holds hundreds of numbers. (#93, 2026-11-28)
- **A results label must not answer the check's own question.** "Found nothing" in a checks
  table read as the answer to "did any visit find nothing?"; the tables say "no problem",
  "failed" and "not run", and an article keeps "pass" for the sweep of a removal survey. (#93, 2026-11-28)
- **A value in prose is what the table prints** (`sprintf("%.3f")`: 0.9165 is 0.916, 0.1745 is
  0.174). The write-up's claim list, one row per sentence the branch added, found seven wrong
  before any reviewer; round 7 found three more, one a quote kept from the old log when its
  sentence was moved to name the new one. (#70, 2026-11-29)
- **A re-measure stales more than the numbers it rewrites.** Reading the survey's prose against
  the new CSV left wrong every claim whose source was not the CSV: a plan whose event had passed
  ("registered then"), a decision written as a state ("crate holds the schema"), one day's figure
  (rlang's check error) and a qualifier lost in a cut. Three review rounds each found one more
  copy of a fact the last fix had corrected; listing every added line with its source, and
  grepping for each changed fact's other copies, ended it. (#15, 2026-12-17)
- **A claim found short twice is measured, not reworded again.** The sign check's reach in hours
  was reworded three times (plan review, an enumeration, round 5) and each wording was false of
  some place; running the check over `zone1970.tab` showed no reach in hours alone holds, and
  the claim was cut to what holds by construction (an offset within 4 hours of the longitude's
  is not seen). A paragraph on which steps read `utc_offset` went the same way. A time is
  written as a clock reads it (01:05:52 is 01:05, not 01:06), and a count's label is taken
  from the run, not the plan's table (cells with a detection, not weeks). (#121, 2026-12-15)
- **A hand edit to prose is a change to review, and a count in a review record is taken by
  script.** One `str.replace()` joined two roxygen lines into one of 158 characters; an
  enumeration's own record typed 13 and 8 where `awk` on the log gave 14 and 7. (#121, 2026-12-15)
- **A sentence true of one camera a site, or of an unbroken survey, is not true of every site.**
  "One short visit, its last" stood in the help, `NEWS.md`, the article and the research file, and
  three review rounds each found a condition it lacked: out without a break, "at most", the
  site's cameras on one clock. It was cut for what holds by construction (a site's first period
  begins as one of its cameras goes out). Try such a claim on two cameras swapped part way
  through a period, with a gap, and on two clocks, before publishing it. (#130, 2026-12-24)
- **A sentence about results names the case and the statistic it is true of.** Most of what #59's review
  found was one mistake: 15 sites visited 10 times written as "few sites", the average of the estimates
  written as the estimate, a root mean square error written as a typical miss. Listing every claim about
  the subject and checking each against its number ended it. (#59, 2026-12-26)
- **A scripted replacement in re-wrapped prose matches with its line breaks folded, and is asserted.** A
  phrase split over two lines was not found, the replacement did nothing without an error, and the
  article said "Five things" above a list of four until the render was read. (#59, 2026-12-26)

## The references and the reads against the two books

- **A clone used to show a script red is named `peek`:** `citation("peek")` under
  `pkgload::load_all()` reads the checkout's parent directory as the library. (#67, 2026-11-24)
- **The alignment check's planted defects are run after a change to what they plant.** One
  case planted a model the package had since gained, and was failing on `main` (103 of 104 at
  `4d14dbb`) when this branch ran the runner. (#67, 2026-11-24)
- **The check of citations holds the table, not the prose beside it.** After renumbering the
  alignment file from the check's output, read every `file:line` and bare `:line` in its
  prose against the code: the check passed with three stale. (#68, 2026-11-25)
- **A model's read is its own file, edited in the file.** `research/bayesian_alignment_<model>.md`
  holds the model's rows; a choice made in a file every model shares is read once, in the pattern
  file, so a choice whose code moves to shared code leaves the model's file (two rows did, with
  #44). The script that first generated the multi-scale file was scratch and is gone. (#69, 2026-11-26)
- **Run the check one model at a time while working** (`Rscript data-raw/bayesian_alignment_check.R
  <model>` writes no log), and let its "cites X but its anchor is at Y" lines renumber the rows
  that only moved. A row whose anchor is gone, or whose setting changed, is read again against
  the code. (#69, 2026-11-26)
- **When the other of two moves merges first, the read is made again, not only renumbered.** #68
  merged a day before #69: after merging `main` the check gave 36 problems on the multi-scale
  file, 32 of them a moved line. The rest needed the rule's row restated at its new floor, two
  rows restated, two new rows with a page each read on its page, and two rows removed. Carry
  `main`'s renumbered citation cells into the pattern file by row id; then one reader of the
  re-read, in a clone, and the logs last. (#69, 2026-11-26)
- **"Neither book says X" is searched with a word family over the whole text of both books,**
  each hit read on its page. A sentence found short of a page a second time is cut and its
  passages listed once in an issue (#83), not reworded a third time. (#69, 2026-11-26)
- **A log that names a file's md5 is written after the last commit that changes the file,** and a
  closing step holds each log's md5 to its file. (#69, 2026-11-26)
- **Find a book's page with cred before writing a script:** `cred::crd_pdf_ext_txt()` reads a PDF
  by page and `crd_pdf_srch_clm()` scores a paraphrase against pages. A search of knowledge's
  `statistics` store returns chunks with no page (NewGraphEnvironment/cred#56). (#69, 2026-11-26)
- **File the issue a `should change` row names before the row is written:** the check wants
  its number, so the plan's later phase for filing came too late. (#52, 2026-11-27)

- **A work whose PDF cannot be had is read from a note in the library holding its abstract,**
  and its sources row's copy starts "a note in the library", as `test-references.R` requires: the
  publisher's open copy and its repository copy both refused a script. (#55, 2026-12-01)
- **A rewrite of a file strands the references rows anchored in it, and CI cannot see it:**
  `test-references.R` skips without `research/`, so the first release's NEWS left three rows on
  lines it no longer had, red on `main` when run from the source tree. Run it after any edit to
  a file a row is anchored in. (#55, 2026-12-01)

## Git, shell and the machines

- **Fetch `main` before `/gh-pr-merge` on a pull request that waited.** It was 58 commits ahead,
  and the owed check surfaced only at the merge skill's read of the issue bodies. (#69, 2026-11-26)
- **A skill's long bash block is taken from the skill file by script**, with the run's values
  put in front, not retyped: `/gh-pr-merge` step 10's watch is 560 lines. (#52, 2026-11-27)
- **`Rscript -e` turns each pair of backslashes into one** (the conventions repo's `code-check-shell.md` has the
  rule): `"\\1"` there reaches R as `"\1"`, an octal `\001`, under any shell, inside `$( )` or not
  (measured 2026-11-27; the branch first blamed bash 3.2). Put an expression with a backslash in a
  file, or write it with none. (#92, 2026-11-27)
- **Over ssh to a Mac a login shell prints escape codes on stdout**: send a tar stream through a
  plain `ssh <host> 'cmd'`, not `bash -lc`, or the archive reads as an unknown format. (#93, 2026-11-28)
- **The GitHub API's hourly limit is shared with every session on the account.** A scan that
  reads every Actions log asks for each log; one run read 64 of 308 before the limit refused the
  rest. Read `gh api rate_limit` first and wait for the reset when it is low. (#103, 2026-11-29)
- **GitHub runs no pull-request workflow while a pull request has merge conflicts.** No checks
  after many minutes on a pull request whose base moved: read its `mergeable_state` first, and
  merge the base in when it says `dirty`. (#103, 2026-11-29)
- **A scratch script writes nowhere inside the tree.** One wrote a sibling copy of a file it was
  editing (`<file>.old`) beside it, and the copy was committed; only a later scan's term list
  showed it. Write copies to the scratch directory. (#103, 2026-11-29)
- **Probe one repository per call when its answer decides something.** A command that read peek's
  webhooks and then flooded's printed one URL, flooded's, and it was read as peek's: the plan said
  Zenodo was on peek, and only the Plan review's probe found peek had none. One `gh api` call a
  repository, its count printed first. (#8, 2026-12-01)
- **A registry flag can need work in repositories the plan does not name.** Marking peek
  `showcase: true` needs a section in the organisation's capabilities file (the registry check
  fails without it) and a How It Works step on the public website (its build fails without it);
  `readme: true` makes every member README stale until each re-renders. Read the flag's
  consumers before planning it, the website's build check among them. (#8, 2026-12-01)
- **A parked plan restates its member issues as they read at the park.** #118's body was edited
  by the owner between the backlog pass's park and its build, and the batch, its umbrella and
  the plan still said what the old body proposed until review found it. Re-read each member's
  body at the build, before an umbrella is filed. (#127, 2026-12-17)
- **A count of shared files says what it counts.** The backlog pass's batch text said move 13
  "edits three of the same files" from a Touches list one file shorter; fixed to four, it still
  counted R files beside a list of tests, the mutation table and NEWS too. A prose count of an
  overlap is cut in favour of what `backlog_moves.sh lanes` prints, or names its kind.
  (#134, 2026-12-18)
