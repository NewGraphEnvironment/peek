# Task: Read richness and sample coverage against Statistical Rethinking and BDA3 (#80)

#18 read the pattern against *Statistical Rethinking* and *Bayesian Data Analysis* on single-season occupancy, and wrote a paragraph for richness that #14 was built to. #14 put the review of the estimator itself in its own issue (its plan gate, decision 17), as #39 does for multi-scale occupancy, #52 for removal and #56 for activity overlap. The check's `models` holds those four, so it asks nothing of `pk_fit_richness()` and `pk_sim_richness()`.

What #14 measured that the review should read (`research/recovery.md`, "Richness and coverage"):

- **There is no model.** iNEXT's estimators are wrapped, with no likelihood, no design and no goodness-of-fit check: the convergence and goodness-of-fit rows are not run and say why. #18's paragraph says the nearest thing in the books is pooling the species' detection probabilities, and that counting species never seen is outside both.
- **The estimate is no lower bound.** The gate set a bar for a lower bound; a prototype showed the estimate above the truth from about 150 units, and the bar was withdrawn for the one a count is held to.
- **The interval is not the wrapped package's.** Richness's interval starts at the species observed, where iNEXT's starts above them wherever its estimate adds species, a choice made on measured coverage.
- **Sample coverage has no interval.** iNEXT's is built for the coverage surveys have on average, and was measured against a survey's own coverage before it was set aside.
- **The range of sizes was set by a rule written before its run**, read as written where it disagreed with the exploratory runs (a floor of 600 units).

Branch `80-read-richness-and-sample-coverage-agains`, from `origin/main` at `d7df1aa`. One pull
request. The check reads the two books' PDFs, so the work runs on a machine that has them, with
`pdftotext`, cred and iNEXT 3.0.0 or later. The issue has one comment, the claim, which asks for
nothing.

This plan writes `research/bayesian_alignment_richness.md` in the shape
`research/bayesian_alignment_overlap.md` has, adds `richness` to the check's `models` with its
entry, and runs the check and its planted defects. It is the last of the five reads, and starts
from what the read before it found (`planning/archive/2026-12-issue-56-overlap-against-the-two-books/README.md`,
and the seven lessons #185 keeps): a sentence is written from the thing it is about, never from
another account of it, and a fact with several copies is corrected at every copy.

## What exploration found (2026-12-31, at `d7df1aa`)

- The check passes on the four current models, one at a time: 58, 36, 36 and 33 rows, and 24,
  30, 21 and 18 settings.
- With `richness` in `models` the check will ask for **17 settings**, counted by the check's own
  rule on the loaded package: `pk_fit_richness(level)` 0.95; `pk_sim_richness(n_visit)` 1 and
  `pk_sim_richness(psi)` 1; the three elements of `recovery_rule_richness` (600, 2000, 1); the
  checks `optimiser`, `hessian`, `standard_errors`, `coverage`, `seen_twice` and `gof`; and five
  made in files every model shares (`pk_diag_gof(nsim)`, `pk_diag_gof(alpha)`,
  `pk_diag_boundary(distance)`, the two of `recovery_bar`). No `boundary` row exists, in a fit
  or in `research/recovery_flags.csv`. An expectation: the check's own `settings:` line is the
  count.
- The body also needs, of any model: at least one page of each book cited, and at least one
  number written to three decimals.
- Tripwires over richness's files: 3 lines match `aic` (two in `R/fit-object.R`, one in
  `R/pk_fit_richness.R`, which sets it to `NA`), none `penal|prior|occuPEN`, and `c.?hat` only
  on the shared line the pattern's row was written against. The line in richness's own file
  means the entry must carry `aic` under the pattern's name, or the pattern's tripwire fails
  on it.
- The number check reads five CSVs by their `model` column. Richness has rows in two
  (`recovery.csv` 26, `recovery_flags.csv` 91). The run that set its range is in
  `research/recovery_range.csv` (640 numeric cells) and `research/recovery_range_theirs.csv`
  (27), which have no `model` column and are not read. Of the 1,001 values from 0.000 to 1.000
  at three decimals, the pool for richness (its rows and the pattern's) covers 0.189; with the
  range file 0.277, with the smaller file 0.196, with both 0.280. The range file's own values
  cover 0.146 and the smaller file's 0.017. The other models' pools cover 0.132 (occupancy),
  0.196 (multi-scale), 0.164 (removal) and 0.176 (overlap, with its one file), so with both
  files richness's would be the widest. Three values of the smaller file are in no other pool
  (0.730, 0.780, 0.902).
- The first review's paragraph for richness is in #14's body ("What the review of the pattern
  means here"): no likelihood, so the same parts of the fit are empty; the nearest thing the
  books offer is the species' detection probabilities as draws from one distribution, the
  pages of `no_pooling`; counting species never seen is outside both; a lower bound may not
  meet a two-sided coverage bar (`bar_coverage`); and the truth can be the species at these
  sites or in a wider pool (`estimand_parameter`).
- What #14 put into code every model shares (its merge, `b899acc`): in `R/recovery.R`, a scale
  `"point"` for an estimate reported with no interval, held to its bias alone, and a refusal
  of a scale the bar does not know, neither anchored by a pattern row; `recovery_no_gof`
  gaining richness, which the pattern's row of that name already reads; in `R/utils.R`, the
  version of a wrapped package that `check_backend()` asks for, anchored by no pattern row;
  and in `data-raw/recovery_run.R`, which every model lists as a source, the bar's words for an
  estimate with no interval and iNEXT's version printed and recorded with no guard, so that
  any model's logged run now needs iNEXT, a suggested package. Five pattern rows already name
  a richness fit: `boundary_reads_headline`, `interval_follows_parameter`,
  `checks_no_optimiser`, `bar_count` and `recovery_no_gof`. Others say things #14 made untrue
  of one without naming it: `bar` has every estimate held to a coverage, and `bar_coverage`
  has a missing interval as a miss, where richness's coverage row has no interval and passes.
- Richness's three own files set 5 constants at their top level, on 24 lines that hold a
  value by the last read's script (every line of a constant but one of brackets, braces and
  commas alone, or a comment; a line that opens a call counts): `richness_inext` (1),
  `richness_floor` (1), `recovery_spread_richness` (14), `recovery_range_richness` (7) and
  `recovery_rule_richness` (1, a setting the check asks for). The check asks no row for the
  other four (#186). One of the 24 cannot be an anchor: `list(`, line 20 of
  `R/recovery-richness.R`, is a whole line of that file five times, and the check takes an
  anchor only where it is there once. The other 23 are each there once.
- `pk_fit_richness()`'s help says two of the three things the article says the estimate takes
  as given (units drawn at random and on their own; one probability of detecting each
  species), where overlap's help said none. The third is in the article alone
  (`vignettes/richness.Rmd`, "The estimate takes three things as given"): that the species are
  told apart correctly and the community does not change while the survey runs. A species
  misnamed once adds to the species detected in exactly one unit, and no design has one. So
  the row overlap's read says should change has a partial twin here.
- #18's sentence that counting species never seen is outside both books has three copies
  beside #14's body: `research/references.md` says the pattern left three topics to the
  detection literature and has a row "species never seen", which a row of
  `research/references.csv` is anchored on (12 of that file's rows are anchored in
  `research/references.md`, and `tests/testthat/test-references.R` holds each anchor to one
  line), and the pattern file's limits point there. The Plan review found, and this plan read
  on its page, BDA3 ch. 13, exercise 5, pp. 349 to 350, "Estimating the number of unseen
  species": so the sentence does not stand as worded.
- A third run was made on this estimate after #14 (`research/recovery.md`, the table of a
  visit against a site as the unit; `data-raw/richness_units.R`, bundled as
  `inst/vignette-data/units_richness.rds`). Its numbers are in no CSV.
- In `tests/testthat/test-recovery-richness.R` the line that holds the `coverage` flag to
  exactly 0 is a whole line four times, so it cannot be an anchor; the line that holds
  `seen_twice` under 0.1 is there once.
- The live test has its own seed (20261129, in `tests/testthat/test-recovery-richness.R`),
  asserts that richness's mean is above the truth in each standard design, and holds the fits
  flagged by `seen_twice` under 0.1 and by `coverage` at exactly 0, where the pattern's test
  holds any flag to 0.05. The logged run has 2.8 to 5.7% of fits inside the range flagged.
- Two other moves are parked on branches of their own and edit files this one edits. Move 25
  (#177) re-reads two pattern rows against the pages #83 lists for a rule fixed before its
  results (BDA3 p. 150, Rethinking pp. 97, 319 and 555) and puts the verdict of `bar_refuses`
  to the owner; its three decisions are open in its body, unanswered. Its batch says the reads
  of #56 and #80 meet the same question, so whichever is second reads the first's verdict:
  #56's is in `research/bayesian_alignment_overlap.md`. Move 26 (#65) moves sections of
  `research/recovery.md` into files of their own and edits the alignment files, the research
  README and `CLAUDE.md`.
- The planted-defects runner reads `models` from the check, so a fifth model, named last, adds
  a run of its own file and its two pin cases with no edit. Its cases of `csvs_own` are planted
  in overlap's entry by name, and the body reads `csvs_own` as a vector. Its last logged run
  (2026-12-31, on #56's branch, with no commit to its four files since) had 131 runs and 125
  defects, and 70 failures the check can report with 68 seen red and 2 excused. The fixture
  writes a row for each of the pattern's `choices`, so a new pattern row is in it with no edit.
- No file under `tests/` or `.github/`, and neither `_pkgdown.yml` nor `.Rbuildignore`, names
  the alignment files.
- `research/lessons.md` is over its line of 3,000 prose words (#185).
- The installed peek is 0.9.0 where 0.11.1 is released; the check loads the source tree
  (`pkgload::load_all()`), so no install is part of this plan. cred is current, and iNEXT is
  3.0.2, the version the logged run records.

## Decided at the gate

No plan gate in this pane: the phases below are drafted for the coordinator's plan gate.

Settled in the issue (owner): the review of this estimator is its own issue, not part of #14's
pull request (#14's gate, decision 17); its own pull request (2026-11-25); one research file per
model, `research/bayesian_alignment_richness.md` (2026-11-25); after #56's read, one read after
the other (2026-11-26). The backlog's batch 34: nothing under `R/` changes here, a row whose
verdict is that something should change is filed as an issue, and no gate.

Mechanism, decided in this plan (Claude, 2026-12-31), each with the alternative not taken. The
Plan review (`review-plan.md`) changed 2, 3, 6, 10 and 11 and added 12:

1. **Rows take the pattern's names where richness makes the pattern's choice in its own
   code**, listed in the entry's `pattern`, as the other three models' are. `aic` is one of
   them by need (the tripwire, above). A row that takes a name says where richness makes the
   choice differently. Its own choices get names of their own; a name overlap's entry has for
   the same choice made in richness's file (the convergence rows not run, the goodness-of-fit
   row not run) may be taken, since the check holds only the names a model shares with the
   pattern.
2. **A choice richness put into code every model shares is read in the pattern file, once.**
   Where an existing row's text already says the thing, the row gains an anchor, which moves
   no count. A new row only where none says it: by exploration, the bar for an estimate with no
   interval with the refusal of an unknown scale (one row, anchored also at the line of
   `data-raw/recovery_run.R` that prints that bar), and the version a wrapped package is asked
   for (one row, unless Phase 2 finds a row that says it). The two lines of
   `data-raw/recovery_run.R` that read iNEXT's version are read with that row: an anchor on it
   if its sentence covers them, and an issue if a logged run of another model should not need
   iNEXT. A new row's name is no name any model's entry has. Every pattern row whose choice is
   made in shared code, the five that name a richness fit and the rest (`bar` and
   `bar_coverage` among them), is run on a richness fit or its logged run, and a sentence that
   does not hold of it is corrected there. Not taken: anchoring a shared file's line from
   richness's file.
3. **Both files of the range run join the number pool for richness alone**, named in the
   entry's `csvs_own`: a number from that run is then held to its file, and the pool goes from
   0.189 to 0.280 of the three-decimal values, where overlap's kept file took its pool to 0.18
   and the file it left out would have taken it to 0.52. That is the widest pool of the five
   models, and the check has no limit written as a number for what "small" is: its header
   keeps the words and gains each model's share, so a reader sees what a mistyped number can
   pass as, and no limit is written to fit these files. A file is kept only if the finished
   read has a number that is in no other pool (Phase 6 lists them); one with none is taken out
   of the entry. Not taken: the smaller file alone (0.196), with each number of the range run
   named in `numbers_other`, which holds a number typed twice to nothing; neither file; the
   rows of the choosing spread alone (0.216), which needs a way to read part of a file; a
   `model` column in the two CSVs, which changes a stored file and its producer.
4. **No file under `R/` or `tests/` changes.** A defect the read finds becomes an issue, and a
   `should change` row names it. So no logged run and no mutation table are owed; Phase 6
   confirms the branch's diff touches none of the files a bundle or the suite reads.
5. **Passages are found in the PDFs' own text by page** with `cred::crd_pdf_ext_txt()`, saved
   once as one table of pages outside the repository, passed through `clean()` of
   `data-raw/pages_read.R`, then a regular expression over each page with its lines joined,
   line-end hyphens both joined and kept, each hit read on its printed page for the sentence
   that cites it. A search is shown to find a known hit before a zero from it is believed. A
   sentence that says a book does not treat something rests on a word family searched over the
   whole text of both books, every hit read; one found short of a page twice is cut, and its
   passages go in an issue.
6. **The verdict on a rule written before its results is this read's to reach**, for its own
   rows (the range rule, the floors of the sample check, the designs), with the pages #83
   lists open and after reading the verdict #56's read gave its two rules. If the owner's
   answer on the pattern's `bar_refuses` is in #177's body, or its pull request has merged,
   when Phase 3 starts, this file's rows follow it or say why they differ. If it is not, the
   file's limits say that the pattern's row keeps the verdict it has until that answer, and may
   then differ from this file's on the same page. Not taken: holding Phase 3 for that answer,
   which the backlog's "no gate" rules out.
7. **Issues the read files** (one per `should change` row, one per open question, one per
   passage found that a "neither book" sentence of the pattern lacks) are filed in this repo
   during the run, after each claim an issue makes is run on the code and each sentence about
   a book is read on its page, its draft read against the public rules, and before the row
   that needs the number; their drafts are kept in `findings.md` and reported with the pull
   request.
8. **Review:** the Plan review runs before the baseline (`review-plan.md`). `/code-check
   branch` runs once over the branch after Phase 5, three rounds at least, its readers in a
   clone named `peek`, and ends on a list, made by a script, of every sentence, quotation,
   heading and row the branch adds, each with what it rests on. The scripts of the last read's
   list (`enumeration/` in its archive) are copied into `planning/active/enumeration/` and
   changed for this read's files.
9. **The four checks not run are owned by this file's rows**, as overlap's are by its own:
   `optimiser`, `hessian` and `standard_errors` by the row anchored where the fit says it has
   no optimiser, and `gof` by the row anchored at its reason. The setting that stops each is
   made in richness's file; the shared branch that reads the first is the pattern's
   `checks_no_optimiser`. The entry's comment says so, since the body cannot check which owner
   is right.
10. **Every line that holds a value of the five top-level constants and can be an anchor is a
    line a row cites, before the review**, on a row that says something of that line, counted
    by the last read's script changed for richness's three files
    (`enumeration/constants_anchored.R`): 23 of the 24. The one excused, by name and written
    here before the run, is `list(` at line 20 of `R/recovery-richness.R`, a whole line of its
    file five times; it holds no value of its own, and the lines it opens are each cited. The
    script's rule for a line that holds a value is not changed. The last read reached its
    count only in its second round.
11. **This read's lessons add no length to `research/lessons.md`**, which is over its line of
    3,000 prose words: the backlog has a file over that line gain no net length, and #185 is
    where the last read's lessons were kept for the same reason. So what this read learned is
    written into #185's body, under its own heading beside the seven, by an edit and not a
    comment, and the file is not edited. The batch's list of files names the lessons file; the
    pull request says why it did not change. Not taken: lessons into the file as the repo's
    rule for a branch's lessons has it, which grows a file whose cut is the owner's in #185.
12. **The run of a visit against a site as the unit is read where the estimate's own files
    make the choice**: a unit of the simulator is a visit, and the estimate takes units as
    independent. Its numbers are in a bundle and no CSV, so one written to three or more
    decimals is named in `numbers_other` with its producer, and held in Phase 6's list to the
    bundle; where two decimals say it, two are written. `pk_history_matrix()`, which makes a
    site the unit, is in a file that is not this estimate's and is outside this read: the
    file's limits say so.

## Phase 1: The denominator, shown red

The review changed this part: the state the branch starts from is recorded before the check is
edited, and the runner's baseline run is from the baseline commit.

- [x] Read #185's seven lessons, the last read's archive README and its
  `review-enumeration.md`, and write in `findings.md` what each changes in how this read is
  written and closed
- [x] Record in `findings.md` the md5 and commit of the four current models' PASS, one model
  at a time, as the state the branch starts from, and the pool's shares measured again by a
  script kept in `findings.md` (0.189, 0.277, 0.196, 0.280)
- [x] Run `python3 data-raw/bayesian_alignment_mutate.py` once at the baseline commit, which
  holds the planning files, with nothing uncommitted or untracked (the runner prints whether
  the tree is as committed), and record its last lines in `findings.md`: the counts Phase 4
  starts from (by reading, 131 runs, 125 defects, and 68 of 70 failures seen red)
- [x] Add `"richness"`, last, to `models` and an entry `reviews$richness` to
  `data-raw/bayesian_alignment_check.R`, between `# entry: richness` and
  `# end entry: richness`: `file` on one line, `n_quotes` and `n_pages` at `0L`, empty
  `choices`, `owners`, `pattern`, `mentions` and `every`, `numbers_other`, no `csvs_own` yet,
  and a `tiny_fit` (seed 1; `pk_sim_richness(20, 40, p = c(rep(0.4, 5), rep(0.03, 15)))`,
  fitted with `pk_fit_richness()`, which exploration saw come back with the six checks)
- [x] Write a stub `research/bayesian_alignment_richness.md` with the headings the check reads
  (`## The choices` with its header row, `## What should change`, `## The pages read`) and run
  `Rscript data-raw/bayesian_alignment_check.R richness`: record every FAIL line in
  `findings.md`. This is the failing test. By reading, 23 lines: 17 settings no row owns, no
  page of either book cited (2), no line of pages read for either (2), no number to three
  decimals (1), and the pattern's `aic` tripwire on the line in `R/pk_fit_richness.R` (1). A
  difference is read and recorded

## Phase 2: The passages, each on its page

For each question, the candidate passages in both books, the printed page of each, and what the
page says in one line, into `findings.md` before any row is written. The chapters named are
where the search starts, not verdicts. The pattern file's pages for a row of the same name, and
the overlap file's for a question both estimates meet, are read again here, not assumed. The
review changed this part: the copies of the sentence on species never seen and the page that
contradicts it, the hits a search is shown on, the third run, the third thing the article says
the estimate takes as given, and four choices no question reached.

- [x] **Which of the pattern's rows hold here.** Each of the pattern's 58 rows gets one of
  three states: made again in richness's own code; made in shared code and read in the
  pattern; nothing to hold here, and whether it should. The five rows that already name a
  richness fit, and every other row whose choice is made in shared code, are run on one. The
  list goes in `findings.md` and its summary in the file: this is the issue's first ask. It
  settles decision 2's rows
- [x] **An estimate with no model, computed by a wrapped package.** No likelihood, so no
  log-likelihood, AIC, starts, Hessian or goodness-of-fit simulation; iNEXT's numbers, held by
  tests to the papers' formulas written out by hand and to iNEXT 3.0.2 number for number, with
  two forms no paper read gives; iNEXT rounds to 3 decimals; a floor on iNEXT's version;
  iNEXT's answer read by position, the first, second, third and fifth of what it returns; what
  stands in is behaviour over simulated surveys. What #56's read found for an estimate with no
  model (BDA3 ch. 4, p. 96 and the pages round it; ch. 6 on what a check needs), read again
  for a wrapped one. Word family: nonparametric, estimator, "frequency properties", unbiased,
  "lower bound", bound
- [x] **Counting what was never seen.** The estimate adds species no unit detected, from the
  species detected in exactly one unit and in exactly two; no detection probability is fitted
  to any species; #18's paragraph says the nearest thing is pooling the species' detection
  probabilities and that counting species never seen is outside both books. BDA3 ch. 13,
  exercise 5, pp. 349 to 350, estimates the number of unseen species from the species seen
  exactly k times, so the sentence is not repeated: the row is written from that page and the
  ones the search finds, and the sentence's copies (the row "species never seen" and the
  sentence on three topics in `research/references.md`, the pattern file's limits) are each
  restated or named in an issue (decision 7). The search is shown first to find four known
  hits: that page; BDA3 ch. 8, exercise 11, p. 233 (capture and recapture); BDA3 ch. 3,
  exercise 6, p. 80 (a binomial with unknown size); BDA3 ch. 2, exercise 10, p. 59. The
  family: species, unseen, unobserved, "never observed", "not
  observed", "population size", capture, recapture, "number of", truncat, "zero-truncated",
  Good, Turing, rare, undetected, missing, "unknown N", `binomial.{0,40}unknown`. BDA3 ch. 3
  and ch. 5 and its exercises, ch. 8 and ch. 18 on what was not observed; Rethinking ch. 12,
  13 and 15; the pattern's pages for `no_pooling`, `state_summed_out` and `no_site_state`
- [x] **What the estimate is of.** The community every unit like these could detect, not the
  species at the sites drawn; the simulator records both and the coverage of the survey
  itself; richness held to the first. The pattern's pages for `estimand_parameter` and
  `sim_truth`; BDA3 ch. 8 on the population a sample stands for
- [x] **A lower bound that is not one, and a bar withdrawn.** Chao (1987) derives a lower
  bound; the gate first set a bar for a bound; a prototype showed the mean above the truth
  from about 150 units; the bar was withdrawn for a count's, by the owner, on that
  measurement; the live test asserts the mean is above the truth inside the range. Every
  sentence on what a paper says rests on its rows of `research/references.csv`. The pattern's
  pages for `bar`, `bar_count`, `bar_coverage` and `bar_refuses`; Rethinking p. 555 on a
  change to a plan that is documented and justified; BDA3 pp. 94 to 96
- [x] **An interval that is not the wrapped package's.** The lower end is the species
  observed at every level; iNEXT's upper end, from a log-normal for the species not observed;
  iNEXT's own interval held the truth in 0.611 to 0.913 of surveys of the camera spread and
  the one reported in 0.865 to 0.974, each read again from `research/recovery_range.csv`; the
  choice made by the owner on a prototype's coverage, and measured again by a kept script; a
  normal interval no paper gives where the estimate adds no species; no interval where
  iNEXT's variance is below zero; what `level` then means for an interval with one end fixed;
  a lower end that is a whole number where the estimate and the upper end are not, beside
  removal's row for an interval rounded outward (`abundance_interval`).
  The pattern's pages for `interval_level`, `interval_wald_logit`, `interval_missing` and
  `bar_coverage`; the overlap file's pages for an interval chosen by coverage; either book on
  an interval for a quantity with a known lower limit
- [x] **A point with no interval.** Sample coverage is reported with no standard error and no
  interval; its truth is the survey's own coverage, which changes from survey to survey;
  iNEXT's interval is built for the coverage expected and held a survey's own in 0.70 to 0.78;
  in shared code it is a `"point"`, held to its bias alone. Either book on an interval for a
  quantity that is not a fixed parameter (BDA3 ch. 1 and ch. 7 on prediction; Rethinking ch. 3
  and 4), and on an estimate reported with no statement of its uncertainty
- [x] **A range set by a rule written before its run.** Four spreads, eight sizes, 2,000
  surveys, a seed no exploratory run used; inside means each of three quantities clears its
  bar with two Monte Carlo errors to spare; the floor is the smallest size inside with every
  larger one; one spread chooses; read as written, 600, where the exploratory runs pointed to
  150 and the owner was told; a first rule replaced before any fit; the designs fixed after
  the range run and before their recovery run, but for one added after the first. "Before"
  rests on the order of #14's commits (`git log --reverse -S<name>`) and its archived plan,
  not on a comment. The pages #83 lists; `research/lessons_results.md`, "Prototypes, rules and
  verdicts chosen on results"; the overlap file's verdict on its two rules (decision 6)
- [x] **The spread, the split and the designs.** One published survey's shares to 3 decimals,
  fixed at the gate; each share split evenly between presence and detection (a square root),
  a choice nothing measures against another split; three standard and ten hard designs; which
  hard designs break what the estimate takes as given (the same sites visited again) and which
  only make it hard (few units, many rare species, a longer tail, equal detection); no design
  with units of two kinds, or with a species misnamed; what a design is expected to hold,
  from a closed form that every design's description and one live assertion read. The run of a
  visit against a site as the unit, read as decision 12 has it
  (`research/recovery.md`, `data-raw/richness_units.R`). The pattern's pages for
  `standard_rule`, `hard_case_measured`, `closure_case` and `heterogeneity_case`
- [x] **The sample check, and what it cannot see.** Floors of 0.9 on estimated coverage and of
  one species detected in exactly two units, peek's own and in no paper read; the second row
  changed after the range run showed it failing on the best surveys; it passes where the
  estimate adds no species, which a survey that missed every rare species also looks like;
  2.8 to 5.7% of fits inside the range flagged, the live test's limit 0.1 where the pattern's
  is 0.05; the fits no check flags further off at 15 units; no check sees the misses at 60
  units, with many rare species or a longer tail. The pattern's pages for `sample_checks`,
  `recovery_false_alarm` and `bar_among_the_rest`; what #56's read filed on a check that
  cannot see a miss (#180)
- [x] **What the estimate assumes, and what the data may hold.** Units drawn at random and on
  their own, one probability of detecting each species in a unit; 0 and 1 only, so how often a
  unit detected a species is not used; a missing value refused, a row of zeros ignored, two
  units and one detection needed; and the third thing the article says and the help does not,
  that the species are told apart correctly and the community does not change while the
  survey runs. BDA3 ch. 8 on how data were collected; the pattern's pages for
  `visits_independent`, `missing_visit`, `no_false_positive` and `closure_case`
- [x] **The simulator.** Presence drawn for each site and detection for each visit, each species
  apart from every other; defaults of one visit and every species at every site; three truths;
  sizes refused past what a matrix holds. The pattern's pages for `sim_truth`. And the arithmetic that is bookkeeping (the
  coverage estimate from the call that does not round, a warning of iNEXT's silenced where the
  row then says what is left), with the verdict `no bearing` where the books do not bear, each
  "the books do not" by its word family

## Phase 3: The file, the entry and the pattern's rows

The review changed this part: what happens to an issue a later round overturns, the copies a
new pattern row makes stale, the test that holds `research/references.md`, how the constants'
count is shown red, and what the false-alarm row can anchor.

- [x] If move 25's or move 26's pull request has merged: `git merge origin/main`, run the
  check one model at a time, read move 25's verdict on the pattern's rows for a rule fixed
  before its results (decision 6), and grep for the heading of `research/recovery.md` this
  read cites. Read #177's body for the owner's answers either way
- [x] Run each claim about the code on the code before it is written, in a row or in an issue,
  across the settings its sentence does not state: a survey with no species detected in
  exactly one unit; one in exactly one and none in exactly two; two or more in exactly one and
  none in exactly two; some in exactly two; a survey where iNEXT's variance is below zero;
  levels of 0.5, 0.95 and 0.99, for which end of the interval moves; where iNEXT's own lower
  end sits against the species observed in each of its branches; a logical matrix, a row of
  zeros, a missing value, one unit, no detection, every species in every unit;
  `pk_diag_gof(fit, nsim = 0)` and `predict(fit)`; `pk_sim_richness()` at its defaults, with
  several visits, with a species at `psi * p` of 0. Record each run in `findings.md`
- [x] File the issue each `should change` row and each open question needs (decision 7), its
  draft in `findings.md` first, each sentence run or read on its page, and read against the
  public rules before it is filed. Candidates, none decided: the help says two of the three
  things the article says the estimate takes as given; whether a check should see the surveys
  the estimate is furthest off on; what a fit should say where its interval is the normal one
  no paper gives; whether the flags inside the range should be held to the pattern's 0.05;
  whether another model's logged run should need iNEXT. An issue whose claim a review round
  later overturns is edited or closed in the same fix, and is a unit of Phase 6's list
- [x] The pattern's rows of decision 2, first: an anchor on an existing row, or a new row for
  the bar of an estimate with no interval and for the version a wrapped package is asked for,
  each read against its pages, in the pattern file's table and the pattern's `choices`; and
  each row made in shared code corrected where it does not hold of a richness fit (`bar` and
  `bar_coverage` by reading). Then what counts the pattern's rows, every copy, found by a grep
  for the count in digits and in words: "Fifty-eight choices" in "In brief", the header line
  that records each added row, the verdict tallies, the pattern's `n_pages` (by each citation
  a new row makes), its lists of pages read, `research/README.md`'s count, the overlap file's
  "Of the pattern's 58 rows" with its four classes, each new row put in the class it joins for
  overlap, and `research/references.md`'s count of rows that are `outside the books` if a new
  row is one
- [x] The copies of the sentence on species never seen (Phase 2): the pattern file's limits,
  and in `research/references.md` the sentence on three topics and the row. A row of
  `research/references.csv` is anchored on that row's line, so an edit to it carries the
  anchor, and `NOT_CRAN=true Rscript -e 'testthat::test_file("tests/testthat/test-references.R")'`
  is run from the source tree after any edit to either file, with no failure and no skip of
  the anchors' test
- [x] Name `recovery_range.csv` and `recovery_range_theirs.csv` in the entry's `csvs_own`,
  shown red first: a number of each file that is in no other pool, written in the stub, fails
  as in no recovery CSV, and passes once the entry names its file. Restate the check's header
  where it says which files belong and by what measure (under NUMBERS), and where it names the
  constants a model's file sets at its top level
- [x] Write the table under `## The choices` in `research/bayesian_alignment_richness.md`: one
  row per choice with its `file:line`, what it does against the books, and one verdict. Rows
  under the pattern's names where richness makes the choice again (`interval_level`, `aic`,
  `sample_checks`, `sim_truth`, whose text holds the two defaults of 1, `standard_rule`, whose
  text holds 600, 2,000 and 1 as digits, `estimand_parameter`, `missing_visit`,
  `visits_independent`, and any other the read finds). Three names are made differently here
  and each row says so: `recovery_live` (the live seed is its own), `recovery_false_alarm`
  (two limits, 0 and 0.1, where the pattern has one of 0.05; the row anchors the line of 0.1,
  and says the line of 0 is there four times and cannot be held), `hard_case_measured`. Its own
  rows for: no likelihood, a wrapped package and how its numbers are held, the version asked
  of it, the convergence rows not run, the goodness-of-fit row not run and the `nsim = 1` that
  makes it give its reason, the three forms of the estimate, the lower bound that is not one,
  the interval's lower end and its whole number, iNEXT's answer read by position, the interval
  where iNEXT's has no finite end, coverage with no
  interval and where its estimate comes from, the floors of the sample check and the row
  changed after the range run, the 0 and 1 the fit takes, the spreads, the split of a share,
  the range run and its rule, the designs that break an assumption and those that do not, the
  second truth and the closed form it is read from, a unit as a visit, and the simulator's
  limits. A row that owns a setting says it in a phrase of its own: three settings are 1 (the
  visits of the rule and the simulator's two defaults), and the check takes any 1 in the row.
  About 30 rows is expected, and is not a target
- [x] Fill the entry: `choices` with each anchor a whole line of its file (none holds the
  check's own failure call, `bad(`, by a grep of the four files anchored), `owners` for the 17 settings (the five shared ones
  `pattern:<row>`; the four checks not run by decision 9, with the comment that says why),
  `pattern`, `mentions` (`aic` at 3, in the pattern's words), `every` where a row is about
  every one of several lines, `csvs_own`, `numbers_other`. Add iNEXT to the packages the
  check's header says a run needs
- [x] Decision 10's count: copy the last read's `enumeration/constants_anchored.R` into
  `planning/active/enumeration/`, change it for richness's three files and entry and for the
  one line decision 10 excuses, show it red on a copy of the filled entry with one anchor of a
  constant taken out (its `SETTINGS=`), and bring the lines not cited to the one excused: 23
  of 24 cited, each anchor on a row that says something of its line
- [x] Write the prose from the rows and the pages: the header line (**Verified**, **Issues**,
  **Produced by**, **Status**), "In brief" (what was read, what stands, where it differs, what
  should change, what this is not), "The questions, one at a time" with each principle and
  where the estimator stands, "Which of the pattern's rows hold here?", "What should change",
  "Limits of this read", and "The pages read". No `file:line` outside the table. Every quote
  in the checked form; a principle the pattern file or the overlap file quotes is cited by its
  page and not quoted again; set `n_quotes` and `n_pages` from the file. A superlative and a
  count in one sentence come from one population. Under 3,000 prose words where it can
- [x] Change "Richness and sample coverage: not yet read (#80)" under "The models" in the
  pattern file to name the file, and grep the research files for any other sentence that says
  which models are read or that one is not
- [x] `Rscript data-raw/bayesian_alignment_check.R <model>` for each of the five models, one
  at a time, each PASS, with `settings: 17` on richness's run; a difference from 17 is read
  and recorded, not pinned over

## Phase 4: The planted defects

- [x] In `data-raw/bayesian_alignment_mutate.py`, reword the docstring where it says which
  model has the cases of `csvs_own`, now that two entries name files, and leave the cases
  where they are planted. No case is edited for `models` gaining a name. If Phase 3 added a
  failure to the check's body, add its case here; none is planned
- [x] Write the expected counts in `findings.md` before the run, from Phase 1's baseline run
  and what this branch adds: by reading, richness's own-file run and its two pins (134 runs,
  127 defects), no new failure the check can report (68 of 70), and a row in the pattern's
  fixture for each new pattern row
- [x] Commit, then run `python3 data-raw/bayesian_alignment_mutate.py` from the tree as
  committed and hold its last lines to those counts; a difference is read, and no count is
  changed to match

## Phase 5: The places that name it

The review changed this part: the lessons go to #185 and not into the file.

- [x] `research/README.md`: a row for the new file, and each alignment file's count of choices
  taken from its table
- [x] `CLAUDE.md`, above the marker: the check "covers occupancy, multi-scale occupancy,
  removal and activity overlap" gains richness (#80), and the sentence on which models are
  read is brought to five
- [x] `research/references.md` and any other research file that counts the reads' verdicts or
  names which models are read: grep for each count this branch changes, in digits and in
  words, and restate every copy
- [x] #185's body, by an edit: what this read learned that is in neither `research/lessons.md`
  nor the seven, under a heading of its own (decision 11). `research/lessons.md` is not edited
- [x] `data-raw/logs/bayesian_alignment/README.md`, if a log of this branch is named for one
  question
- [x] The research files' word count check on the new file and the pattern file; the counts
  into `findings.md`
- [x] `lintr` on the check files this branch changes, compared with `origin/main`'s per file,
  linter and line

## Phase 6: Review, logs, archive

The review changed this part: what the closing list carries for a setting and for each file of
`csvs_own`, the wider diff, the references test, and a second scan after the archive.

- [x] `git fetch` and merge `origin/main` if it moved; if a cited line moved, run the check
  one model at a time and renumber from its "cites X but its anchor is at Y" lines, then read
  every `file:line` in prose against the code. If move 25 merged since Phase 3: a conflict in
  the pattern's `n_pages`, its lists of pages read, its header or `research/references.md`'s
  count takes both sides' changes (the sum of the two changes to a count, the union of the
  pages), its verdict is read (decision 6), the read is made again where it bears, and one
  reader reads the re-read in a clone. If move 26 merged: grep for the heading of
  `research/recovery.md` this read cites, and re-point it
- [x] `/code-check branch`, readers in a clone named `peek`; each finding is reproduced before
  its fix, each fix is written from the code, the page or the cell and never from the
  finding's wording, and every copy of the fact it corrects is found by a grep and corrected
- [x] The list that ends the loop, made by the scripts of decision 8: every sentence,
  quotation, heading and row the branch adds to the research files and `CLAUDE.md`, taken from
  the diff with no filter on words, each with what it rests on (a line of code run, a page, a
  CSV cell, a bundle, a run, the order of commits for a "before"), and none resting on a
  comment or on `research/recovery.md`'s prose alone. Every number of any form has its cells
  and the expression, evaluated; a hold on a number covers every copy of it in the file and
  the words that say what it is of. For each of the 17 settings, the phrase of its row that
  states it. For each file in `csvs_own`, the numbers of the finished file that are in no
  other pool: a file with none is taken out of the entry, and the check run again. Its "read
  by" column is filled only by a round that read the unit as it stands
- [x] `git diff --stat origin/main...HEAD -- R tests vignettes inst man NAMESPACE DESCRIPTION
  README.md research/records.md research/references_sources.csv data-raw/recovery_run.R
  data-raw/richness_range.R data-raw/richness_units.R` prints nothing; and where the branch
  changed `research/references.md` or `research/references.csv`, the references test run from
  the source tree as Phase 3 has it, on the last commit that changes either
- [x] `data-raw/public_scan.py --only tree`, run as its header says with its terms from
  outside the repository, on the committed tree, after the commit that holds the planning
  files; reword what it finds
- [x] After the last commit that changes a file the check reads: the full check
  (`Rscript data-raw/bayesian_alignment_check.R`, five models, PASS) and the planted defects,
  each from a tree as committed, their logs under `data-raw/logs/bayesian_alignment/` named
  `<date>_i80_*`; hold each log's md5 lines to the files as committed
- [ ] `/planning-archive`, with Measurement and Evidence in the archive README; then the scan
  again on the tree that holds the archive, and the pull request's body read against the
  public rules before it is opened; then `/gh-pr-push` (`Fixes #80`, `Bump: none`); the pull
  request says what the read filed, which edits follow from the check and not from the
  batch's list of files, and why the lessons file did not change

## Owed at the end (reported, done after merge)

- [ ] The next backlog sweep places the issues this read files
- [ ] If move 25 has not merged: its plan reads this read's verdict on a rule written before
  its results beside #56's, as the backlog has it

## Validation

- [x] Tests: the suite is not run where the diff touches no file it reads (Phase 6's diff);
  the check on five models and its planted defects are this branch's tests, and both are
  logged
- [x] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- **The entry and the file:** the check on richness fails first on the stub (Phase 1, recorded
  against the 23 lines predicted) and passes at the end with 17 settings owned; it passes on
  all five models, one at a time in Phase 3 and in one run in Phase 6.
- **The two files in `csvs_own`:** red first on a number of each that is in no other pool, and
  at the end the numbers of the finished file that only each file holds, listed.
- **Each setting:** owned by a row, by the check, and in Phase 6's list the phrase that states
  it, since a row with any 1 in it holds a setting of 1.
- **Each quote:** found on its printed page by the check. **Each page cited without a quote:**
  read on its page for the sentence that cites it, listed page by sentence in `findings.md`.
- **Each "the books do not":** the word family searched, a known hit found by the same search,
  the hits and what each page says, in `findings.md`.
- **Each number:** of three or more decimals, a cell of richness's or occupancy's rows of the
  recovery CSVs or of the range run's two files, by the check, or an exception the entry names
  with its producer; of any other form, its cells and expression in Phase 6's list.
- **Each sentence about the code:** a run of the code across the settings it does not state.
- **Each constant's value lines:** 23 of 24 cited and one excused by name, by decision 10's
  script, shown red first on a copy with an anchor taken out.
- **The check's guards:** the planted-defects runner, its counts written before the run from a
  baseline run of this branch's own.
- **Nothing a bundle or the suite reads moved:** Phase 6's diff against `origin/main`, so no
  bundle, logged run or mutation table is owed; the one test that reads a research file this
  branch may edit is run from the source tree.
