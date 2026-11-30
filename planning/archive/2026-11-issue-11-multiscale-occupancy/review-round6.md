# Code-check round 6: round 5's fixes, the research paragraph, and the merge of #35 (#11)

Reviewed at HEAD `e2933d7` on 2026-11-20 UTC: (A) `git diff 5d87193..e2933d7` less logs and bundles,
(B) the two bullets of `research/recovery.md` added in `94e3e71`, its header and the new
`multiscale built` block, (C) the merge `8def7c9`. Nothing in the checkout was edited, staged or
run; this file is the only thing written there. Everything that ran, ran in a detached worktree of
`e2933d7` under `/tmp`, loaded with `pkgload::load_all()`, and is removed.

How the numbers below were got:

- The bundle (`inst/vignette-data/samples_multiscale.rds`) and both logs were read directly; all 15
  rows of the two logs agree, and the bundle is the second log's table.
- The article was rendered against the scratch library: its text is word for word the render
  supplied (4,987 words both), and Table 5 is the bundle's eight rows of 40 sites.
- `tests/testthat/test-recovery-bundle.R` was run in the copy: 110 pass, 0 skipped, 0 failed.
- Three probes with the package's own code (01:28Z to 01:41Z, while the suite ran in the checkout):
  1. The script's own `kind()` protocol (a survey per seed, seeds 1 to n) for two of its kinds at
     n = 10,000. Positive control: the first 2,000 seeds give the bundle's mean, `identical()`,
     for both kinds.
  2. `peek:::recovery_run()` on a design made of the same survey, with
     `peek:::states_multiscale`, 10,000 surveys (seed 7) and 2,000 (seed 20261115). Positive
     control: two samples at 40 sites gives a psi bias of +0.0331, the bundle's +0.0331.
  3. The rule as `tests/testthat/test-recovery-multiscale.R` reads it (`meets_rule()`), on one
     simulated survey of each of the bundle's 15 kinds.
- Planted changes in the copy, each restored after: five to the bundle, the script and a source
  (the two new tests), three to a CSV (`one_run()`), and one altered copy of the samples script cut
  to 12 fits a kind (4 seconds; not the script's long run, and it wrote only into the copy).
- The merge: each file both sides changed was merged again with `git merge-file` and compared
  with the committed file; the mutation table was parsed at the base, both parents, the merge and
  HEAD.

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: the index, and in full "Moving prose into a code chunk hides it from tools that
  scan the document", "A `data-raw/` script must load the source tree, not the installed package",
  "Regenerated binaries churn git even when nothing changed", "Tests that silently do not run",
  "testthat counts an uncaught error under `error`, not `failed`", "A `skip_if_not()` skips only its
  own `test_that()` block", "A duplicate knitr chunk label fails the build", "`$` on a list
  partial-matches", "`identical()` on two reader results tests the reader, not the file", "Under
  `R CMD check`, tests run from a temp dir against the INSTALLED package", "`expect_false(identical(x,
  y))` cannot fail when the two are different types", "`system2(stdout = TRUE)` warns on a non-zero
  exit", "Rscript reads a script as it runs", "`read.delim()` quotes by default", "CSV whitespace",
  "`ifelse()` with an all-NA test", "`nzchar(NA)` is TRUE", "A `pkg::` call in a test passes
  `devtools::test()` and fails `R CMD check`", "`tolerance` in testthat is RELATIVE", "`match()`
  treats NA as a matchable VALUE", "`paste()` with a zero-length argument", "Reproducibility", "A
  scalar helper called from `glue()` or `mutate()` recycles" (23). The other headings (about 100)
  as index lines only.
- `code-check.md`: the index; the prose of all fourteen H3 sections under `## Mechanisms` (table
  rows, fenced blocks and evidence blocks left out); in full "An assertion that matches an
  interpolated value cannot see the claim around it" and "Documentation Staleness". The other
  standalone, security and spreadsheet headings as index lines only.
- `code-check-shell.md`: the index, and in full "`git diff a..b` compares TIPS", "git pathspec
  excludes: use the long form", "Git plumbing calls whose default answers a different question".
  The rest as index lines only.
- `code-check-spatial.md`: index lines only; nothing here is spatial.
- The repo's `CLAUDE.md` above the conventions repo's marker.

## Round 5's findings

1. The Answer's range left out three of the rule's six conditions: **closed** (all six are in the
   sentence, and the shared 80% is held by `rule[["detected"]] == rule[["sample_detected"]]`). Its
   "Related" remark was not taken up: A5 below.
2. The article and the log gave two numbers for one survey: **closed** as a derivation (one
   producer, and the page prints the bundle). **Defect inside the fix**: A1.
3. Verdicts held to three thresholds, none the bar: **closed** (the bar itself, recomputed in the
   chunk and in a test; "comes close" held at 3 points). The same **defect inside the fix**: A1.
4. True values typed in several places: **closed** (`shared <- sb$facts`; the two typed numbers
   left, 40 and 12, select rows and a missing row stops).
5. "writes each of the three as a percent": **closed** (the four "0 or 1" are "0% or 100%", and
   the `pct1()` comment says what the code does). "has a probability of 1" (line 486) stays; it
   is a state's probability beside printed decimals, not one of the three, and is not counted.
6. Table 5's caption: **closed**.
7. `cell()` matching no row: **closed** (`kind()` stops unless exactly one row matches; a
   two-row or zero-row key cannot pass).
8. The log's commit not held to the code that ran: **closed** for the tree. **Defect inside the
   fix**: A2.

## Findings

- **[severity: bug] A1** `vignettes/multiscale.Rmd:880` ("Where few carry it, it takes five"),
  `:830` (the seventh `TRUE`), Table 5's row "30%, 5 samples: 51.4%, yes", and `:632` ("has one at
  an edge") — the verdict on that row is read off 2,000 surveys whose Monte Carlo error is as wide
  as its distance from the bar, and more surveys of the same protocol put it on the bar. The
  bundle's row: mean 0.51434, mcse 0.00273, so a bias of +0.0143, 2.1 standard errors inside 0.02.
  The script's own protocol carried on to 10,000 seeds (the first 2,000 reproduce the bundle's
  mean exactly):

  | seeds | mean | mcse |
  |---|---|---|
  | 1 to 2,000 (the bundle) | 0.51434 | 0.00273 |
  | 2,001 to 4,000 | 0.51589 | 0.00262 |
  | 4,001 to 6,000 | 0.52245 | 0.00275 |
  | 6,001 to 8,000 | 0.52406 | 0.00267 |
  | 8,001 to 10,000 | 0.52161 | 0.00264 |
  | 1 to 10,000 | 0.51967 | 0.00120 |

  At 10,000 the row would print 52.0%, not 51.4%, with a bias of +0.0197 that is 0.3 standard
  errors from the bar; three of the five blocks of 2,000 say "no". The package's own harness on
  the same survey agrees: +0.0185 (0.0012) over 10,000 surveys, +0.0225 (0.0027, misses) over
  2,000. So "yes" and "it takes five" are not something the measurement can say; what it says is
  that five samples there sit at the bar. Two more things follow from the same runs.
  - The row is the table's second survey inside the range at its edge (`in_rule` TRUE, site
    detection 0.8076 against the first row's 0.8078), which the page says of one row only (lines
    632 and 891), and it too runs about two points high.
  - `meets_bar` in the script (`data-raw/multiscale_samples.R:84`) holds occupancy alone to the
    bar. The package holds a standard design to more: every quantity (`recovery_meets_bar()` on
    each row), and each unseen state (`recovery_states_meet()`, which the logged run refuses on).
    On this survey the answer to "was it here?" at sites with no positive is 20.0% where 16.1% is
    right: a bias of +0.039 (0.0014) and a calibration of +0.040 (0.0016) over 10,000 surveys,
    twice the rule's 0.02. Were it a standard design the logged run would refuse it. (Three
    samples where most carry the DNA, the other "yes" that is not a recovery design, does pass
    all of it at 10,000: psi +0.007, theta and p under 0.003, site state +0.018 (0.0007).)

  The same applies in smaller measure to every row with 2,000 surveys: Table 5 prints their
  averages to a tenth of a percent where the Monte Carlo error is 0.27 to 0.67 points. The row
  with three samples at 12 sites prints 52.2% and is 52.7% (0.16) at 10,000; its "no" stands, 4
  standard errors past the bar, and so does "comes close" (2.7 points against the guard's 3).
  10,000 surveys of the five-sample row took 129 seconds here, so the script's reason for 2,000
  ("the search is slower") costs little to drop.
  - **Inside a previous fix?** yes (round 5's findings 2 and 3: one producer and the bar itself,
    read at a number of surveys that cannot place the row either side of it)
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug] B1** `research/recovery.md:973-975` — "Five samples a site with theta 0.3 have
  the same site detection and, at 40 sites, a bias of +0.014 (0.0027, 2,000 surveys): the miss
  comes with two samples a site, not with that site detection alone." The number is the log's.
  The conclusion does not hold: by A1's runs the bias with five samples is +0.020 (0.0012) by the
  script's protocol and +0.019 (0.0012) by the harness, which is the +0.020 (0.0011) the same
  bullet reports for two samples at 60 sites and counts as the miss; and the site state misses
  its rule by double (+0.039). Two samples make it worse at 40 sites (+0.033 against about
  +0.019), but a survey at that site detection is at or past the bar with five samples too. This
  is the evidence the bullet hands the owner for "whether the rule should ask for more", and it
  points at the floor on site detection, not only at two samples.
  `planning/archive/2026-11-issue-11-multiscale-occupancy/progress.md:64` repeats it ("are inside
  the bar").
  - **Inside a previous fix?** no (not reviewed before)
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: bug] C1** `research/recovery.md:493-494` — "Since the table ran, one comment in a
  test file changed (`d3ad896`); nothing under `R/` and no expectation did." True on the branch
  before the merge, false at `e2933d7`. `git diff 801745d..e2933d7 --stat -- R tests`: `R/recovery.R`
  +49 lines (`recovery_machine()`, `machine_cpu()`, `home_tilde()`), `tests/testthat/test-recovery.R`
  +36, `test-recovery-bundle.R` 41 lines, 29 added `expect_` lines in all; and the table went from 323
  rows to 327. No run of the table holds both #35's rows and #11's: the 230 at `39f26ef` and the
  323 at `801745d` are the two paragraphs the merge kept, and the research file says nowhere that
  the 327 have not run (only `progress.md:68` does).
  - **Inside a previous fix?** no (the merge resolution)
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: bug] B2** `research/recovery.md:980-982` — the surveys with three samples at "12 or
  20 of 40 sites, or 30 of 100 ... which the rule puts outside the range where fewer than half
  the sites are sampled twice". With 20 of 40 exactly half the sites are sampled twice, which
  meets the rule ("at least half"; `mean(rowSums(taken) >= 2) >= rule[["resampled"]]`). Probe 3,
  the test's own reading of the rule, on each kind: 12 of 40 and 30 of 100 break `detected` and
  `resampled`; 20 of 40 breaks `detected` only, at both values of theta. What puts all six
  outside the range is site detection (0.668, 0.739, 0.668 with theta 0.6; 0.385, 0.454, 0.385
  with theta 0.3, against 0.8), which the bullet does not name. As written, a reader takes the
  20-of-40 survey (bias +0.014, inside the bar) to be outside the range for a floor it meets.
  - **Inside a previous fix?** no
  - **Rule:** none

- **[severity: fragile] A2** `data-raw/multiscale_samples.R:34, 36, 46` — the script digests and
  status-checks the file at `data-raw/multiscale_samples.R`, not the script that is running.
  `data-raw/recovery_run.R:49-54`, which the refusal was copied from, reads its own path from
  `commandArgs()` and digests that ("of this script as it is running, which may be a copy"); that
  half was not copied, while the header keeps the sentence "so the commit it records is the code
  that ran". Shown in the copy: an altered copy of the script (`p <- 0.9`, 12 fits a kind
  recorded as `n` 2,000) run from the package root with a clean tree was not refused, wrote a
  bundle whose `script` is the tree file's md5 (`6d5bb216…`; the script that ran was `2487929a…`)
  and whose `facts$p` is 0.9, and both new tests passed on it. Running a copy is what
  `code-check-r.md` prescribes for a long run and what `recovery_run.R`'s header tells the reader
  to do, so the route is a likely one.
  - **Inside a previous fix?** yes (round 5's finding 8)
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile] A3** `tests/testthat/test-recovery-bundle.R:147-148, 161, 177` — the new
  tests hold less than their comment and name say, in two places.
  - "holds each kind of survey to the rule and the bar": `meets_bar` is recomputed; `in_rule` is
    not, and the article reads it as given (`most$two$in_rule`, `!most$some$in_rule`). Planted in
    the copy: a bundle with `in_rule` TRUE for one sample a site and FALSE for the 60-site survey
    passes both tests. The script's formula is right today (probe 3 agrees on all 15 kinds), and
    the script's md5 ties the bundle to it; nothing ties the formula to the rule.
  - "held to the code the same two ways": the recovery bundles' second way is a short run that
    also runs under `R CMD check`. The samples bundle has none. Run against the installed copy
    from a directory with no source tree, the first new test skips and the second checks the
    bundle against itself and two constants, so on CI nothing notices a samples bundle left
    behind by a change to the fit or to the script. `devtools::test()` and the mutation script do.
  - **Inside a previous fix?** yes (round 5's finding 2)
  - **Rule:** code-check.md "Verification that reads its own output"

- **[severity: fragile] A4** `tests/testthat/test-recovery-bundle.R:158` — the answer to the
  question asked: yes, a raw md5 of the script differs on a checkout with other line endings. The
  repo has no `.gitattributes` (`git ls-files --eol`: `i/lf w/lf attr/` and nothing set), so a
  Windows clone with git's default `core.autocrlf=true` checks the script out with CRLF and this
  expectation fails under `devtools::test()` on the same R version, with nothing changed.
  `recovery_code_digest()` does not have the problem (it digests parsed code). CI is not
  affected: under `R CMD check` the test skips at "not run from a source tree". Nothing else
  breaks under `R CMD check`: the second test and the article read the installed bundle, and
  `tools:::.check_packages_used_in_tests()` is empty.
  - **Inside a previous fix?** yes (round 5's finding 2)
  - **Rule:** none

- **[severity: fragile] A5** `vignettes/multiscale.Rmd:154` — "Outside that range it breaks in
  three ways" (one sample a site; DNA in nearly every sample; few replicates that seldom show
  it). Table 5 now marks, with its own "no" column, surveys outside the range that break in none
  of the three: two or three samples at every site where 30% of samples carry the DNA average
  60.3% and 55.6% against 50%, with 25% and 8% of fits failing a check. Round 5 raised this under
  its first finding; the fix rewrote the paragraph above the sentence and left the count.
  - **Inside a previous fix?** no (left open by one)
  - **Rule:** none

- **[severity: fragile] B3** `research/recovery.md:983` — "3.2%, 0.3% and 0.1% of fits fail a
  check" for shares the log holds as 0.0315, 0.0025 and 0.0005, which are 63, 5 and 1 fits of
  2,000: 3.15%, 0.25% and 0.05%. Each is an exact half rounded up, the last to twice its value.
  `sprintf("%.1f", 100 * x)` gives 3.1, 0.2 and 0.1. Every other number in the two bullets is
  the bundle's, rounded as usual.
  - **Inside a previous fix?** no
  - **Rule:** code-check.md "One fact derived twice"

## Checked and found to hold

**A. The fixes.**

- Each sentence of the rewritten section against the bundle's eight rows: 40 sites, 3 replicates,
  50%, 60% and "at least 2,000 times" are `shared` and `min(n)`; Table 5 is the bundle (53.3, 50.8,
  50.1, 52.2, 60.3, 55.6, 51.4, 61.2; flagged 2, 0, 0, 3, 25, 8, 0, 31); "narrows markedly" is a
  spread ratio of 0.65 against the guard's 0.8 and "a fifth adds little" 0.90 against 0.8; "25%
  ... nearly every time, no interval" is 0.2505 and 0.2495; "64 samples against the 80" is
  `total`; "81% ... against the rule's 80%" is 0.8078; "53.3% ... outside the bar and a wider gap
  than any survey in the table" is +0.033 against `widest`'s 0.008, and Table 2 is the standard
  rows `widest` is taken over. One sentence has no guard of its own: "Where few carry it, it does
  not [come close]" is held only by `flagged > 0.2` and the `FALSE` in the vector; it is true by
  11.2 points against 3.
- `kind()` cannot pick a wrong row: the key (sites, theta, samples, several) is the one the
  script asserts unique, and no match or two stops the build.
- The hard-coded `meets_bar` vector is the bundle's and can fail; the recomputation beside it
  reads the bundle's bar, held `identical()` to the recovery bundle's.
- `in_rule` is the rule as the tests read it, on all 15 kinds (probe 3).
- Both new tests can fail, seen in the copy: a comment added to the script and a line added to
  `R/pk_sim_multiscale.R` each redden the first; one `meets_bar` flipped, and every `in_rule`
  FALSE, each redden the second.
- The refusal: `git status` with `--untracked-files=all`, its status read, `rev-parse` held to one
  line, digests taken before the run. The log it tees into is not under `depends`, so it does not
  trip itself. No file the script or either logged run reads was committed over while that run
  was in flight (commit times against the logs' start and finish lines).
- `one_run()`: `data-raw/recovery_tables.R` run in the copy rewrote 16 tables with no diff. It
  refuses a multi-scale number changed in `recovery_gof.csv`, a value in an occupancy-only column
  of a multi-scale row, and a multi-scale row dropped from `recovery_states.csv`; a model absent
  from a CSV is refused on the row count. It no longer holds column order, which no CSV depends
  on.
- Public text: the article and the shipped bundle name no client, project, private repo, course
  or instructor; the bundle's machine has no host name. No duplicate chunk label, and no name the
  new chunk defines is used elsewhere in the article with another meaning.

**B. The research paragraph.** Apart from B1 to B3: 0.808, +0.039 (0.0015), +0.033 (0.0014),
+0.020 (0.0011), +0.014 (0.0027), +0.022, +0.014, +0.007, +0.112, +0.090, +0.065, 31%, 20%, 12%
and "2,000 surveys each" are the bundle's rows. "No recovery design is such a survey" holds: the
designs with 39 and 40 sites have a site detection of 0.974, 0.984 and 0.986, and the one near the
floor (0.837) has 60 sites and 12 samples. "Every table unchanged" holds for every table of
numbers: `git diff 8def7c9..e2933d7 -- research/` touches no CSV, and the only table lines that
moved are the occupancy `built` table's commit and date and the new multi-scale `built` block,
both of which the bundles give.

**C. The merge.** Apart from C1, nothing lost or doubled.

- `data-raw/recovery_mutate.R`: 226 rows at the base, 323 ours, 230 theirs, 327 merged and at
  HEAD; ids unique; the merged set is the union; every row is identical to the side that holds
  it, the four rows ours re-pointed included; both sides' orders kept, #35's four after
  `history-array-empty`; the code outside the table is ours, and theirs had not changed it. At
  `e2933d7` every `edits[[i]][1]` occurs exactly once in its file (0 problems over 327 rows), and
  every alternative of every `tests` filter matches a test file.
- `tests/testthat/test-recovery-bundle.R`: the merged file is ours plus exactly main's two
  changes (the comment on `split`, the two machine expectations), inside the loop.
- `research/recovery.md`: one header with both issues and both sets of scripts and logs; #35's
  paragraph then #11's two, once each; "Six of #2's rows" kept from ours.
- `data-raw/logs/recovery_run/README.md`: both paragraphs, and ours re-pointed at
  `20261118_02_recovery_run_occupancy.txt`, which is this branch's log (blob `eb89a53`, started
  17:49:22Z); main's keeps the name (`6a30c76`, 17:14:23Z). The one other reference, in #11's
  archive README, names the `_02_` file.
- Merged without conflict and identical to a fresh three-way merge: `data-raw/recovery_run.R`,
  `data-raw/recovery_tables.R`, `R/recovery.R`, `NEWS.md`, `CLAUDE.md`. No function defined at the
  base is gone at HEAD (`recovery_gof_simulate` stays beside its alias), main's two scripts call
  only internals that are still there with the same arguments, and
  `data-raw/recovery_run-penalised.R` reads the shared CSVs by model. `tests/testthat/test-recovery.R`
  was changed by main only. No conflict marker is left in any tracked file outside `planning/`
  and the logs.

## For the caller, not findings

- The guards of this round that are not tests of `R/` were seen red in the copy as listed above
  (the script's md5, the `meets_bar` recomputation, the survey inside the rule that misses the
  bar, `one_run()` three ways). No row of the mutation table can reach those expectations, since
  rows edit `R/`; a digest row will redden the first new test and `machine-no-cpu` the second, by
  their other expectations.
- `research/recovery.md:734`, "The logged run every table in this section is from", sits in the
  multi-scale section, whose fit-time table is from `data-raw/multiscale_time.R` at `445f2ec` and
  says so beside itself. Occupancy's sentence carves out its exception ("but the penalised
  ones"); this one does not.
- `data-raw/logs/recovery_run/README.md`, last paragraph: "the bundles gained the machine they
  were made on" is true of multi-scale's; occupancy's was main's and already named it.
- `progress.md:64` says "10,000 surveys a kind"; six kinds have 10,000 and nine 2,000.
- The recovery bundles record the time a run finished as `built$date`; the samples bundle records
  the time it started.
- The probes used this machine's CPU from 01:28Z to 01:41Z, beside the suite running in the
  checkout: a time measured in that window is not a clean one.
- For context on A1 and B1: two samples at every site of 40, the survey the section ends on, has
  a site-state bias of +0.062 (0.0043, 2,000 surveys of the harness).
