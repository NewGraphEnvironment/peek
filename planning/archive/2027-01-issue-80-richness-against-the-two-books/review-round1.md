# Review round 1 of #80: code, cells and commits

Read at `16f6129`, in a clone of the branch; base `d7df1aa`. `Rscript data-raw/bayesian_alignment_check.R`
ends PASS on the five models there (60, 36, 36, 33 and 36 rows; richness 17 settings, 5 quotes, 77
citations, 21 numbers), and `devtools::test(filter = "^references$")` gives 295 passes, no failure,
error or skip.

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check-r.md`: 8 headings read, 134 not: "A `data-raw/` script must load the source tree, not
  the installed package"; "`paste()` with a zero-length argument returns length ONE, not zero";
  "Rscript reads a script as it runs, so never edit a script while a run of it is in flight"; "`$` on
  a list partial-matches, so a longer sibling key answers for a missing one"; "Numeric routines that
  err at their edge, and `round()`"; "`deparse(body(f))` excludes formal defaults, so a body scan
  cannot see a default"; "Tests that silently do not run"; "A `skip_if_not()` skips only its own
  `test_that()` block".
- `code-check-shell.md`: 3 headings read, 78 not: "`git diff a..b` compares TIPS; a change on `a`
  shows up as the branch's"; "A verification command can be shadowed by a shell function or alias";
  "`grep -c` prints the count AND exits 1 when it is zero".
- `code-check-spatial.md`: none read, 103 not (the diff uses nothing spatial).
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped), and 3
  more: "Documentation Staleness"; "An assertion that matches an interpolated value cannot see the
  claim around it"; "A link to a repo-hosted artifact must be *tracked*, not merely present". 22 not
  read.
- index, diff and changed files read from file.

## Findings

- **[severity: bug]** `research/bayesian_alignment_richness.md:108` — "a survey that has found every
  species gets an interval wholly above the truth" is said of every such survey, and holds only of
  one that still has a species detected in exactly one unit (so that the estimate adds any). Where
  none is added iNEXT's lower end is the species observed, which is the truth. Two cells of
  `research/recovery_range.csv` contradict the sentence as written: spread `even`, size 600 has
  `observed` 30.0000 and `cover_inext` 1.0000 (every survey found all 30, and iNEXT's interval held
  the truth in every one); spread `camera`, size 2000 has `observed` 29.8850, so at most 0.115 of
  its surveys missed a species, and `cover_inext` 0.7465. Run from the package root:
  `set.seed(99)`, 400 draws of `richness_survey(recovery_spread_richness$camera, 2000)`, each given
  to `iNEXT::ChaoRichness(c(ncol(y), seen), datatype = "incidence_freq")`: 354 surveys found all 30
  species, iNEXT's lower end was above 30 in 88 of them and its interval held 30 in 266. The first
  half of the sentence does hold: the lower end was above the species observed in 102 of the 102
  surveys where the estimate added any (and in 1,295 of 1,295 small random ones). The row
  `interval_from_observed` (line 199) has the conditional form only, and is right.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `research/bayesian_alignment_richness.md:191` (row `unseen_counted`) — "and
  nothing where none, or one alone, was detected in exactly one" drops the condition the code has.
  With one species in exactly one unit and some in exactly two, the first form adds to the species
  observed.
  `Rscript -e 'pkgload::load_all(quiet = TRUE); y <- t(sapply(c(1, 2, 2, 5, 9), function(k) as.integer(seq_len(20) <= k))); f <- pk_fit_richness(y); cat(f$estimates$estimate[1], f$fitted$once, f$fitted$twice)'`
  prints `5.237 1 2`: five species observed, an estimate of 5.237 (`5 + 19/20 * 1/4` is 5.2375). The
  row `interval_none_added` (line 200) states it with the condition, "or one was and none in exactly
  two", as does the help at `R/pk_fit_richness.R:47`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `research/bayesian_alignment_richness.md:128` — "The record has three changes,
  each after a result" is a count of fewer than the record holds.
  `planning/archive/2026-11-issue-14-richness-and-coverage/task_plan.md` has, beside the three the
  sentence lists, each made after a result and said as that: decision 19's interval (lines 109 to
  119, "after Phase 1's prototype": from iNEXT's interval to one from the species observed);
  decision 20 (lines 121 to 124: sample coverage loses its interval, and its bar loses the coverage
  half decision 7 gave it, "mean within 0.02, covered in at least 90%", after the prototype's 74 to
  78%); and `repeat_few` (line 302, "Added after the first recovery run, and said as that"), with
  `repeat_visits` moved from 15 sites to 60 in the same place (line 309). The first two are the
  changes nearest the section's question, since each followed a bar missed in the prototype. The
  file's own rows `interval_from_observed`, `coverage_no_interval` and the pattern's `bar_point` are
  about them, so the count of three contradicts the file too.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:124` — "The first designs missed a
  count's bar, so the range of sizes was chosen by a run." The record says another bar. The archived
  findings' heading is "the standard designs miss the bound's bar", by its coverage half with
  iNEXT's interval (0.848, 0.896 and 0.489 against 0.90;
  `planning/archive/2026-11-issue-14-richness-and-coverage/findings.md`, lines 191 to 210), and a
  count's bar is what decision 19 put in its place. Under the bar and the interval this file
  describes, one of the three first standard designs is inside: `research/recovery.csv`, richness,
  `one_fifty`, parameter `richness` has `meets_bar` TRUE (bias 0.14346 of 30, coverage 0.9150), and
  `research/recovery_range.csv`, `camera`, 150 has `inside` TRUE. The sentence is true only read as
  "the coverage half a count's bar shares, with iNEXT's own interval", which it does not say.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:200` (row `interval_none_added`) —
  "iNEXT's own interval is cut at the species observed, and at a level of 0.5 starts above them" is
  true of the two small surveys `planning/active/findings.md` records (line 503 and 504) and not in
  general.
  `Rscript -e 'print(unlist(iNEXT::ChaoRichness(c(20, 2, 3, 3, 8, 12), datatype = "incidence_freq", conf = 0.5)))'`
  prints `Observed 5`, `50% Lower 5.000`: no species in exactly one unit, a level of 0.5, and a lower
  end at the species observed. The code's own comment has the general form
  (`R/pk_fit_richness.R:186` to 187, "its lower end is at the species observed or above them").
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:215` (row `unit_is_visit`), and
  line 101 — "the estimates lie further apart: a root mean square error of 6.1 and 11.4 species
  against 4.7 and 8.9". The four numbers are the bundle's `rmse` (6.14, 11.38, 4.74, 8.94, in
  `inst/vignette-data/units_richness.rds`, `cells`), which is distance from the truth and carries the
  bias: for `repeat_few` with a visit as the unit the bias is -5.87 and the `sd` 6.75. The spread the
  words claim is the column `sd`: 5.99 and 11.34 with a site as the unit against 4.73 and 6.75 with a
  visit. The claim holds, and by more than the numbers given show (11.3 against 6.7, not 11.4
  against 8.9); the number offered for it is of another quantity. The article keeps the two apart
  (`vignettes/richness.Rmd:857`, "the estimates vary more, and their root mean square error is
  larger").
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:201` (row `interval_missing`) —
  "in 16 of 4,000 small random surveys run for this read" matches the record
  (`planning/active/findings.md:518`), and the record gives the sizes (3 to 8 units, 2 to 6 species)
  and neither the detection probabilities nor the seed, so the count cannot be made again and says
  nothing of how often without them. Run here from the package root, 4,000 surveys of those sizes
  from `set.seed(1)`, each cell `rbinom(1, 1, p)`: 5 with no interval at `p` 0.5, 37 at 0.7, 54 at
  0.8, 58 at 0.9, 14 with one `runif(1)` a survey, 2 with a `runif` for each species. What the row
  says of where it happens does hold: in every one of those 170 fits no species was detected in
  exactly one unit and the estimate added none. The limit at line 235 says the runs' output is in the
  findings; the output is, and what would make it again is not.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/bayesian_alignment_richness.md:203` (row `sample_checks`, "on the
  design with many rare species the mean is 15.1 of 30 species") and line 151 ("With many rare
  species the mean is half the community") — two designs are on that spread, and the number is of
  one. `research/recovery.csv`, richness: `many_rare` (60 units) has `mean` 15.12003; `many_rare_400`
  has `mean` 34.75443, above the 30. Neither sentence gives the 60 units, where the rows beside them
  give a size with each number ("with 15 units", "with 15 [sites]"). The phrase "no fit is under the
  coverage floor" holds of both (`recovery_flags.csv`, check `coverage`, share 0 for each).
  - **Rule:** none

- **[severity: fragile]** `research/bayesian_alignment_richness.md:223` (row `incidence_only`) — "two
  detections in a unit count as one" is not what the fit does with them: the first line the row
  anchors refuses the matrix. A 3 by 5 matrix of 0 and 1 with one cell set to 2, given to
  `pk_fit_richness()`, stops with "`y` must hold only 0 and 1." Counting two as one is what the step
  before the fit does, in a file the limits (line 252) put outside this read.
  - **Rule:** none

- **[severity: fragile]** `planning/active/findings.md:666` to 668 — the entry carried from the
  session's summary says that every miss of the reported interval is an upper end below the truth,
  and that "the row `interval_level` does" say it. The measurement holds (`cover + upper_below` is 1
  and `no_interval` 0 in all 32 rows of `research/recovery_range.csv`). The row does not say it: line
  198 of the research file says the lower end is the species observed at every level and that
  `level` moves the upper end alone, and a search of the file for "miss", "upper end below" and
  "below the truth" finds the fact nowhere. A later reader would take it as in the research file.
  - **Rule:** none

## Checked and holding

Listed so the round after this one need not redo them; each was walked to its cell or run.

- **Numbers.** Every one of the 21 numbers to three or more decimals, against the cell of the design,
  size, spread and column its sentence names, and each range as the true minimum and maximum of its
  population: 0.6105 to 0.913 and 0.865 to 0.9735 (`cover_inext` and `cover`, the eight `camera`
  rows); 0.700 to 0.780 and 0.884 to 0.962 (`holds_own`, `holds_expected`, three rows); 0.1042
  (`many_rare`, 600, `off` 0.10417); 0.013 (the largest of the 13 `coverage` rows' `bias`, 0.01299);
  0.7715, 0.076, 0.5895, 0.8845, 0.290, 0.028 to 0.057; 0.956, 0.905, 0.9215, 0.775 (the bundle's
  `cells$cover`). Of fewer decimals: 15.1, 15.7, 24.2, 17.9 against 14.3 (`few_units`, `bias_rest`
  and `bias`), 0.2 to 3.5% (0.21, 1.91, 3.46), 5.9, 1.7, 1.3 from
  `(bias * n - bias_rest * n_rest) / (n - n_rest)` (5.896, 1.725, 1.270), 0.9, 0.5, 0.02, "half an
  error" (`(0.05 - 0.04202) / 0.00519` is 1.54, so 0.46 short of two), "3.5 errors" (3.53), "four
  times" (600 over 150), 6.1, 11.4, 4.7, 8.9 as root mean square errors. Counts: 2,000 surveys, eight
  sizes, four spreads, 500 surveys at three sizes with 50 resamples, thirteen designs, ten hard,
  eight and two, four hard designs on the three other spreads, 30 and 62 species, six at 0.002 and
  twenty at 0.001.
- **The pattern's 60 rows**, sorted by hand for each estimator: richness 12, 17, 4 and 27; overlap
  11, 14, 7 and 28, each with the members its paragraph names. The pattern's verdicts: aligned 34,
  differs 9, differs by design 5, no bearing 6, outside the books 6, so "Sixty", "Five differences"
  and "Nine more rows" hold. No copy of 58, "Fifty-eight" or "Four differences" is left under
  `research/`, in `CLAUDE.md`, `README.md`, `vignettes/` or the check's files.
- **Order in time**, by `git log` of issue 14's commits and its archived plan: the rule, its sizes,
  seed and choosing spread in code (`28c52ed`) before the first file of its run (`155998a`); the
  second row of the sample check changed in the commit after that file (`e5f3483`); both floors in
  the plan's decision 14 at the gate; the bound's bar, the first rule for a standard design and the
  prototype in the order the rows give; a floor of 150 named and left to the owner; no exploratory
  run on the run's seed; each "owner, 2026-11-23" a decision the plan dates so; the run of a visit
  against a site built 2026-12-26, after #14's merge of 2026-11-24.
- **The code as run**: the three forms and the counts that trigger each; `level` moving the upper end
  alone; iNEXT's 3 decimals and `DataInfo()`'s 4 beside `estimateD()`'s unrounded coverage; the first,
  second, third and fifth of what `ChaoRichness()` returns; a fit leaving `.Random.seed` as it was (by
  the test); the six checks and which can fail; `nsim = 0` giving "not run (nsim = 0)"; each refusal
  and its message; the simulator's defaults and truths; `check_backend()` with both versions in its
  message; the tests' by-hand formulas and which of them their comments give to a paper and which to
  iNEXT's source.
- **The entry**: each of the 17 owners against the words of its row; the 12 names of `pattern`
  against the pattern's rows, none missing and none extra; every anchor the first line its row
  gives; the pool shares 0.13, 0.20, 0.16, 0.18 and 0.28, and 0.19 to 0.28; `aic` on one line of the
  fit and two of `R/fit-object.R`, and no line of the three files for the other two tripwires; the
  two numbers of `numbers_other` in the bundle and in no pool, and the other two in the pool by
  other cells (0.956 by the pattern's `covariates` row and the range file's `camera`, 400; 0.905 by
  `few_units`, `coverage`, `truth`). What the limits say the check fails on (a cited line moved or
  changed, a default, the rule, a new check) each rests on an anchor or a setting it does read.
- **The two scripts**: `constants_anchored.R` prints 5 constants, 24 lines, 1 not cited and exits 0;
  on a copy of the settings with the anchor of the seed taken out it prints 2 not cited and exits 1.
  `numbers_pools.R` prints the 21 numbers the check counts, four only in the range file, one only in
  the smaller file, two in no pool; it gives no verdict and exits 0 whatever it finds, as its header
  has it.
- **The three issues**: every number of #188's table and text against `research/recovery.csv` and
  `research/recovery_flags.csv`; #187's survey run (15 observed, 5 and 4; 18.047 to 20.387, 33.886 to
  40.306) and its quotation of the help; #189's designs and its sentence of `research/recovery.md`;
  each sentence of the research file about an issue against the issue.
- **Two sentences that are not yet true of the tree and are planned to be**: the limits' "archived
  under `planning/archive/` with issue 80" (line 236) and "the review's list holds those" (line 249,
  and the entry's comment at `data-raw/bayesian_alignment_check.R:548`). No directory of issue 80 is
  under `planning/archive/` at `16f6129` and no such list is in `planning/active/`; both are Phase 6's.
- **Private text**: searched the diff's added lines, the eight commit messages and the three issues
  for home and scratch paths, host names, ssh, tunnel and port text, addresses, logins, links and
  `name#N` to other repositories, and the bare name of every private repository of the account as a
  word. Nothing found but the conventions repository's bare name once, in `planning/`, where it may
  stand.
