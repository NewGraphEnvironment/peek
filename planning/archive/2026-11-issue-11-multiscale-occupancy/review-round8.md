# Code-check round 8: round 7's fixes, the margin, and the rows not held exactly (#11)

Reviewed at HEAD `40cb133` on 2026-11-20 UTC (03:04Z to 03:17Z): `git diff 99f8a60..40cb133`
less logs, bundles and planning, the `_04_` log, the bundle, and the rows of round 7's tables
that were not held exactly. Nothing in the checkout was edited, staged or run; this file is the
only thing written there. Everything that ran, ran in a detached worktree of `40cb133` under
`/tmp` (removed with `git worktree remove --force`; the checkout's `git status` is clean and its
bundle's md5 is unchanged, `a67b004e…`) or from the scratchpad.

How the numbers below were got:

- The bundle and the `_04_` log were read directly. The log's table is the bundle printed as
  the script prints it (52 lines, `identical()`), with the bundle's commit (`82b4d9e`), digest
  and start time (02:48:20Z). Nothing under `R/` and not the script differs between `82b4d9e`
  and HEAD. Every column the `99f8a60` bundle had is `identical()` in this one; the three new
  columns are `site_mcse`, `site_calibration_mcse` and `margin`.
- The article was rendered against the scratch library; the html is byte for byte the render
  supplied. The scratch library's bundle is the checkout's (same md5).
- `tests/testthat/test-recovery-bundle.R` in the copy: 121 pass, 0 failed, 0 errors, 0 skipped
  (2 and 22 in the two samples tests).
- A copy of the script with `reps` cut to 24 and to 48, its bundle written to the scratchpad,
  run with `Rscript` from the copy: both exit 0 through the new `stopifnot`.
- The script's own `run_kind()`, in one process, at 100 and 300 surveys, for the three-sample
  kind and the 100-site kind that meet, with the harness's whole output kept (theta, p, the
  sample state, every coverage).
- Thirteen planted bundles and a control in the copy, each through the two samples tests; six
  planted bundles and a control in a copy of the scratch library, each through a render of
  the article. The copy's bundle was put back (same md5) and the library copy deleted.
- **Not done:** the three kinds that meet at 10,000 surveys in one process. I started it and
  the session's permission check refused it, so I did not try again. What it would have added
  is the coverage of theta, p and both states for two of the three kinds that meet, at full
  size; what stands in for it is said under "The margin".

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the index. Of the three sections named: "A proxy is not the property", its
  first three paragraphs (about 2,000 characters); "A guard's scope, escape hatches, and
  remedies", its first seven paragraphs (5,000 characters, table rows left out); "Restore the
  bug and prove the guard fires", its first six paragraphs (4,500 characters). Not their
  evidence, and not the rest of each. The other headings as index lines only.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: index lines only.
- The repo's `CLAUDE.md` above the conventions repo's marker, and round 7's file in full.

## Round 7's findings

1. **The "yes" 1.4 errors inside its line, with nothing saying so: closed.** The bundle keeps
   the site state's two errors and a margin for every kind; Table 5 prints "yes, narrowly"; the
   prose says three samples meet the bar narrowly and that what comes close is "was it here?";
   the research file gives the calibration (+0.019, error 0.0009, 1.4 errors inside), says
   another seed could read it outside, and prints +0.0203 and +0.0199 where it printed +0.020
   twice. Each is right against the bundle (below). **A defect inside the fix:** the two
   verdicts the prose gives on the 100-site surveys are outside what the new guards read (first
   finding).
2. **The figure's lead-in and "the five kinds tested inside its range": closed for what it
   said.** Neither sentence now claims the kinds of survey tried: the first is "the five kinds
   of survey the model was held to, all inside its range", the second names eight. **A defect
   inside the fix:** the second says where the eight are tabled, and names a section that
   tables more than those (third finding).
3. **The test that held less than its name: closed in two of its three parts, and narrower in
   the third.** Renamed; site detection and the share resampled are recomputed from sites,
   samples, `several`, theta and the facts, and round 7's plant (two samples given a site
   detection of 0.79 and put outside the rule) now fails, 2 expectations. The comment above the
   tests now says the second does not hold the means, flag shares or quantiles, and a bundle
   with those overwritten still passes, as said. Round 7's other plant, every kind that meets
   marked as not meeting, still passes under a name that says the verdicts follow from the
   bundle's numbers; and what the test holds of the margin is less than its comment (second
   finding).
4. **The two statements of time: closed.** `8def7c9` was committed at 2026-11-20T00:13:42Z, and
   the file says "2026-11-20 (`8def7c9`, 00:13Z)". The sentence stood from 00:54:57Z
   (`94e3e71`) to 02:23:27Z (`99f8a60`), 1 hour 28 minutes, and the file says "an hour and a
   half".

## The margin

**The formula is what the header says.** `data-raw/multiscale_samples.R:147-151`: the least,
over the three rows of the harness's summary (psi, theta, p) and the two rows of its states, of
the bar's 0.02 less the absolute bias, over that bias's `mcse`; and over the two states, of 0.02
less the absolute calibration, over `calibration_mcse`. `recovery_states_meet()` holds the
calibration to the bar's `bias` (`R/recovery.R:48-52`), so 0.02 is the right line for it.
Coverage is left out, as the header says.

**Recomputed for all 12 kinds from the bundle.** The bundle keeps three of the seven numbers
the margin is taken over with their errors (psi's bias, the site state's bias and calibration).
In every one of the 12 rows the bundle's `margin` equals the least of those three to 1e-9, so
theta, p and the sample state are the nearest in no kind. Which of the three it is: the site
state's calibration for the two narrower kinds that meet (three samples, 1.386; 100 sites,
4.316), psi's bias for five samples with theta 0.6 (23.35), and the site state's bias for all
nine that miss (-14.1 to -40.6).

| kind | meets | margin | psi's bias | site bias | site calibration |
|---|---|---|---|---|---|
| 40 sites, 2 samples, theta 0.6 | no | -21.16 | -8.42 | -21.16 | -19.98 |
| 40, 3, 0.6 | yes | 1.39 | 12.72 | 2.28 | 1.39 |
| 40, 5, 0.6 | yes | 23.35 | 23.35 | 118.2 | 50.9 |
| 40, 3 at 12 and 1 at 28, 0.6 | no | -14.70 | -4.80 | -14.70 | -13.61 |
| 35, 2, 0.6 | no | -23.52 | -10.10 | -23.52 | -22.30 |
| 60, 2, 0.6 | no | -14.11 | -0.28 | -14.11 | -12.71 |
| 100, 3 at 30 and 1 at 70, 0.6 | yes | 4.32 | 13.55 | 5.05 | 4.32 |
| 40, 2, 0.3 | no | -40.59 | -35.32 | -40.59 | -39.29 |
| 40, 3, 0.3 | no | -32.48 | -23.54 | -32.48 | -30.65 |
| 40, 5, 0.3 | no | -15.25 | +0.09 | -15.25 | -13.82 |
| 40, 3 at 12 and 1 at 28, 0.3 | no | -37.04 | -32.66 | -37.04 | -35.92 |
| 100, 3 at 30 and 1 at 70, 0.3 | no | -26.08 | -22.03 | -26.08 | -25.40 |

**Can `meets` be FALSE with a margin above 0?** By the code, yes: `meets` also needs every
coverage at 0.9 or more (five rows) and no fit in error, and the margin reads neither. In this
bundle, no: every kind that misses has a margin of -14.1 or lower, and the cut-down runs at 24
and 48 surveys gave none either. What each place does with one:

- The script's `stopifnot` (lines 176-177) lets it through, rightly, since its two conditions
  are one: "a kind that meets has a margin above 0" and "a kind with a margin below 0 does not
  meet" differ only at a margin of exactly 0. The second cannot fail where the first passes.
  The same pair is in the test (lines 204-205).
- The test lets it through (planted: three samples marked as not meeting with its margin left
  at +1.39 passes).
- The article stops, for the eight rows of Table 5 and the four surveys at the floor: line 183
  (`all(by_samples$margin[!by_samples$meets] < -2)`) and line 203. Seen: five samples with
  theta 0.3 given a margin of +0.5 and a site state inside its rule stops the build at line
  183. The message would name narrowness, not coverage, but nothing wrong is printed.
- For the two 100-site kinds nothing reads the margin (first finding).

**"Coverage, far from its line in every kind here"** (the header, lines 42-43). Occupancy's
coverage is in the bundle and is far from 0.9 in every kind: the nearest is 0.870 (three
samples, theta 0.3), nine of its own errors below. For the kinds that meet, where a coverage
near 0.9 would be a narrow verdict the margin cannot see: occupancy's is 0.970, 0.956 and
0.961 (27 errors or more above 0.9). The coverage of theta, p and the two states is not in the
bundle. For five samples it is the recovery bundle's `balanced` (0.951 to 0.962 at 2,000
surveys). For three samples and for the 100-site kind I have only 300 surveys each, from the
script's `run_kind()`: 0.950 to 0.977 on all eight numbers, each about four of its own errors
or more above 0.9 at that size. That supports the clause and does not measure it at 10,000.

**Is "under 2" applied to the right rows?** `narrow` (line 163) is `meets & margin < 2` over
Table 5's eight rows, held to "the second row and no other" (line 176); a row that misses is
held to a margin below -2 (line 183), and so are the four surveys at the floor (line 203). Seen
by planting: three samples given a margin of 2.5, and five samples given 1.9, each stops the
build at line 176. So in the table the word is on the right row and can be on no other. The two
100-site kinds are outside it.

**Does the guard hold "what comes close to missing is the answer to 'was it here?'"?** Yes.
Lines 178-181 hold the three-sample margin equal to the lesser of the site state's two
distances, each recomputed from the bundle's bias, calibration and their errors. Seen: every
`site_mcse` multiplied by ten stops the build there. The next nearest number is occupancy's
bias, 12.7 errors inside.

**Is the sentence that defines "Narrowly" true of a margin under 2?** Yes. "So close to the bar
that another 10,000 simulated surveys could put it on the other side": at 1.39 errors the
chance that a second run of the same size reads over the line is about one in six if both runs
carry the error (one in twelve if the measured value were the truth), and at just under 2 it is
still about one in twelve. A 300-survey run of the same kind did read "no" (site calibration
+0.027), which is what the sentence says can happen, at a size where it happens often.

## The numbers this diff put into `research/recovery.md`

Against the bundle at full precision; the `_04_` log prints the same values to three figures.

| line | written | bundle | rounded | true |
|---|---|---|---|---|
| 495-496 | merged "on 2026-11-20 (`8def7c9`, 00:13Z)" | committed 2026-11-20T00:13:42Z | n/a | yes |
| 973 | `20261120_04_*` | the log is there; its commit, digest and start are the bundle's | n/a | yes |
| 977 | psi +0.0354, +0.0318, +0.0203, +0.0199 (35, 40, 60 sites with two samples; five samples) | 0.035383, 0.031841, 0.020306, 0.019894 | yes | yes |
| 977-978 | errors 0.0015, 0.0014, 0.0011, 0.0012 | 0.001523, 0.001407, 0.001109, 0.001205 | yes | yes |
| 978-979 | "outside the bar's 0.02 in the first three and just inside it in the last" | as above | n/a | yes |
| 979 | site state +0.069, +0.060, +0.040, +0.041 | 0.068636, 0.059773, 0.040211, 0.041233 | yes | yes |
| 980 | "each misses there by twice the rule or more" | the least is 0.040211 against 0.04 | n/a | yes, by 0.0002 for the 60-site survey (0.15 of its error); that survey's calibration is +0.0398. No verdict rests on it |
| 981 | site detection 0.916 | 0.915742 | yes | yes |
| 981-982 | psi +0.008, site bias +0.018, calibration +0.019 | 0.008349, 0.018417, 0.018751 | yes | yes |
| 982 | Monte Carlo error 0.0009 | 0.000901 (the calibration's) | yes | yes |
| 982-983 | "1.4 errors inside the rule" | 1.386 | yes | yes |
| 983 | "Another seed could read that one outside" | as under "The margin" | n/a | yes |
| 984-985 | "the bar is only just met some way above it" | 0.916 against the floor's 0.8; margin 1.39 | n/a | yes |
| 999 | "for an hour and a half" | 1 h 28 min | yes | yes |

**14 statements, all true and rightly rounded.** `data-raw/logs/multiscale_samples/README.md`
says `_03_` "is the same surveys without the margin": so it is (every shared column of the two
bundles is identical).

## Rows re-verified

Lines are the Rmd's at `40cb133`. "Was" is round 7's verdict.

### Table (a): the 22 rows that were L, N or F

| # | was | line now | at this HEAD |
|---|---|---|---|
| 1 | L | 214-215 | **fixed.** "the five kinds of survey the model was held to, all inside its range": the count is of the standard designs, which is what the sentence now names |
| 5 | L | 228-231, 203 | **fixed.** "ran a little high" is now held for all four (`all(at_floor$bias > 0.015)`: +0.0199 to +0.0354), and each miss is held to be more than 2 errors out (-14.1 to -23.5) |
| 6 | N | 233 | unchanged: a typed "three ways" over three typed bullets; right |
| 9 | L | 240-242 | unchanged |
| 11 | F | 247-248 | **fixed as to what it said**, with a looser pointer left: third finding |
| 14 | N | 310 | unchanged; true of the render (the decimals left in prose are "0.49 or 49%" and a volume, "0.5 to 2 litres") |
| 18 | L | 442-444, 472, 509 | unchanged |
| 21 | L | 602-603 | **fixed.** "in the next two tables": Tables 2 and 3, each 2,000 surveys, each with the truth, the average and the coverage |
| 27 | N | 711-712 | **fixed.** The half no guard held is gone; what is left ("has surveys at the range's floor on site detection, and those miss it") is held at line 203 |
| 34 | L | 835 | unchanged |
| 35 | L in part | 836 | unchanged |
| 38 | L | 842 | unchanged |
| 42 | L | 856-869 | unchanged |
| 46 | L | 889-908 | unchanged in kind: the guards read Table 5's three columns of numbers as inequalities, and no test reads `q05`, `q95`, `flagged` or `no_interval` (planted again: all four overwritten, both tests pass). The test's comment now says so |
| 54 | L | 914-915, 188 | **fixed.** "there" scopes it to the 60% rows, and the two ratios (0.641 and 0.912) have a cut each (0.7 and 0.85) |
| 56 | L | 917-919 | **fixed.** The sentence now gives what the guard reads, two shares of all fits (0.2682 and 0.2676): "27% of fits fail a check, and the fit reports no interval for occupancy on nearly as many" |
| 65 | L | 936 | unchanged (52.8 against 53.2, a guard of one point either way) |
| 68 | L | 948 | unchanged |
| 69 | L | 949-955 | unchanged |
| 70 | N | 957 | unchanged; right |
| 71 | L | 971-977 | unchanged |
| 72 | N | 984 | unchanged; right |

**Counts: 22 rows. Fixed 7 (1, 5, 11, 21, 27, 54, 56; row 11 with a pointer left loose).
Unchanged and as round 7 described 15. Worse 0. False now 0.**

### Table (a): rows that were E and whose sentence or guard this diff touched

| # | line now | what changed | verdict |
|---|---|---|---|
| 45 and the new sentence | 882-886 | the paragraph gains the definition of "Narrowly" | E: true of a margin under 2 (above) |
| 49 | 900 | the cell reads "yes, narrowly" | E, and the page now says how near: guards 176-181 |
| 50 | 900 | "yes", now with `most$five$margin > 2` (23.35) | E |
| 51, 52 | 900, 183 | each "no" is now held to be more than 2 errors out (-14.7 to -40.6) | E |
| 53 | 913-914 | "and they meet it narrowly: what comes close to missing is the answer to 'was it here?'" | E: lines 176-181 |
| new | 915-916 | "the row with five is the balanced survey of the earlier table, measured again" | E: lines 185-186 hold all six facts of `balanced` to the row (40, 5, 3, 0.5, 0.6, 0.6). Table 2 prints 50.3% for it and Table 5 50.1% |
| 55 | 916-917 | reworded ("Where few samples carry the DNA, none of these surveys meets the bar") | E |
| 62, 63 | 928-931, 203 | the guard on the four surveys at the floor gains the two conditions of row 5 | E; "there" is still the 0.02 written in the guard at line 167 |
| 66 | 938-939, 209 | untouched, and beside the new guards: "it meets the bar, at 50.8%" | E as a verdict (margin 4.32); **the margin is read by no guard**: first finding |
| 67 | 939-940, 210 | untouched: "neither does" | E as a verdict (-37.0 and -26.1); the 100-site one's margin is read by no guard: first finding |
| 73 | 557-558 of the render | the samples bundle was rebuilt | E: both dates 2026-11-20 (02:48Z) |

**11 rows and two new sentences: all E; two carry the first finding.**

### Table (b): the rows that were not "true and rightly rounded", and the three with a note

| # | was | at this HEAD |
|---|---|---|
| 20 | false ("a few hours") | **fixed**: "an hour and a half" |
| 22 | a date in another zone | **fixed**: "2026-11-20 (`8def7c9`, 00:13Z)" |
| 6 | true, with a note (two +0.020 that straddle the bar) | **fixed**: +0.0203 and +0.0199, and the sentence says which side each is on |
| 8 | true, with a note (the nearer number not given) | **fixed**: the calibration, its error and "1.4 errors inside" |
| 18 | true, with a note | unchanged: "2,000 surveys for the kinds with theta 0.3"; the three mixed kinds with theta 0.6 had 2,000 too (logs 1 and 2) |

Rows 3, 7 and 9 were true and this diff touched their sentences; each is in the table of
numbers above, and true.

## Findings

- **[severity: fragile]** `vignettes/multiscale.Rmd:938-940`, `:209-210` — the prose gives a
  verdict on two surveys that the new guards do not reach. "A larger survey of the same shape
  does better: ... it meets the bar, at 50.8%. Where few samples carry the DNA, neither does."
  The first is `larger$most` and half of the second is `larger$few`, the two 100-site kinds.
  `narrow` (line 163) and the guard that no miss is narrow (line 183) are taken over
  `by_samples`, the eight rows of the table, and line 203 over the four surveys at the floor:
  10 of the bundle's 12 kinds. Lines 209-210 hold `larger$most$meets` and `!larger$few$meets`
  and nothing of their margins. Seen, in a copy of the scratch library: with the 100-site
  kind's margin written as 1.5 the article renders with "it meets the bar, at 50.8%" unchanged,
  and the tests pass; with the other's written as -1 it renders with "neither does". Both are
  true and clear of the line today (4.32 and -26.08), and the seed is fixed, so this bites when
  the model's code next changes and the script is run again. Of the three kinds that meet, this
  is the one nearer its line after the three-sample row, on the same number (the site state's
  calibration, +0.0150 with an error of 0.0012).
  - **Inside a previous fix?** yes (round 7's first finding: "a verdict near its line says so"
    is held for the table and the floor, and not for the two verdicts given in prose alone)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `tests/testthat/test-recovery-bundle.R:167, 197-207` — what the
  second test holds of the verdict and of the margin is less than its name and its comment
  say. Three things, each seen by planting in the copy (control: the committed bundle, 22
  pass):
  - The name says the verdicts "follow from its own numbers", and the comment that "the margin
    has the verdict's sign". Each holds one way. A kind marked as not meeting passes whatever
    its numbers: every kind that meets marked "no" in all three columns passes (round 7's
    plant, again), and so does three samples marked "no" with its margin left at +1.39. Line
    205 adds nothing to line 204: it is the same statement, and cannot fail where 204 passes.
    The bundle cannot hold the other direction whole (theta's, p's and the states' coverage
    are not in it), so this is the name and the comment, not a missing expectation.
  - The margin is bounded above by two of the three distances the bundle keeps: occupancy's
    bias (line 206) and the site state's calibration (line 207), and not the site state's
    bias, which is the nearest number in 9 of the 12 kinds. `site_mcse` is read by no
    expectation. Passes: two samples at 40 sites with its margin written as -20.0 for -21.16;
    every `site_mcse` multiplied by ten; three samples with a site bias written as +0.0199
    (0.14 errors inside) and its margin left at 1.39.
  - There is no bound below, so a margin written too low passes: three samples at 0.2 for
    1.39, and the 100-site kind at 1.5 for 4.32, which is across the article's line of 2. In
    this bundle the margin is the least of the three kept distances in all 12 rows, so an
    equality would pass today; it would not be right for a kind whose nearest number is
    theta, p or the sample state, which the bundle does not keep.

  What catches each today: the article's guard at lines 178-181 catches a wrong margin or site
  error for the three-sample row (seen: it stops the build), lines 173 and 203 a flipped
  verdict in the table or at the floor. Nothing catches a wrong margin on another row. The
  planted cases that should fail do: a margin of 5 on the three-sample row (1 fails), a
  negative one on a kind that meets (2), a positive one on five samples with theta 0.3 (1), a
  site detection of 0.79 (2), 2,000 surveys (1).
  - **Inside a previous fix?** yes (round 7's third finding: the rename, and the margin's
    expectations, which are new)
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `vignettes/multiscale.Rmd:247-248` — "The figure below shows the
  three estimates for the eight kinds of survey in the tables of 'How close does it come?' and
  'Where does it break?'." The count is right for what the figure draws (`length(labels)`, the
  recovery bundle's eight designs, held at line 42). The place is wider than the count:
  "Where does it break?" is the section that holds "How many samples does a site need?" and
  "What does the goodness-of-fit check see?", so its tables are Table 3 (three of the eight),
  Table 5 (eight kinds, seven of them not in the figure) and Table 6 (four more). The eight
  are the rows of the first table of each section. Line 602 in the same diff got this right
  for the same kind of sentence ("in the next two tables"). The caption's last sentence
  ("'How close does it come?' and 'Where does it break?' describe each kind") is older and
  true as it stands.
  - **Inside a previous fix?** yes (round 7's second finding)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found to hold

- **The render.** Builds in about 10 seconds against the scratch library, byte for byte the
  render supplied; no duplicate chunk label; the changed sentences read as the diff intends
  ("five kinds", "eight kinds", "next two tables", "yes, narrowly" in one cell, both build
  dates 2026-11-20).
- **The bundle tests.** 121 pass. The digest test passes at HEAD, three commits of prose,
  tests, logs and the bundle after the bundle's own commit, with no change to `R/` or the
  script between them.
- **The script.** A cut-down copy runs through the new `stopifnot` at 24 and at 48 surveys.
  `shared$bar` reaches the workers. `all(is.finite(out$margin))` covers an error of zero.
- **No guard this diff added cannot pass.** Each new guard in the article was seen to fire on
  a planted bundle but two: `most$three$margin > 0` and `most$five$margin > 2` (line 177),
  which lines 173 and 176 already imply in part, and the six facts of `balanced` (lines
  185-186), which I read and did not plant.
- **Stale names.** The old name of the renamed test is in no file but the planning archive;
  `data-raw/recovery_mutate.R` has no row that names either samples test; `_03_` is cited
  nowhere but the logs' README, which says what it is.
- **Public text.** The render names no client, project, private repo, course or instructor,
  and the bundle's machine has no host name (platform, os, cpu, blas, lapack).

## For the caller, not findings

- Round 7's notes on the logs' README ("one kind of survey inside the bar that 10,000 surveys
  and the site state put outside it") and on `CLAUDE.md` (a change to a multi-scale source now
  also wants the samples script again) are as they were; this diff touched neither sentence.
- Line 197 of the article (`most$two$mean - shared$psi > abs(widest$bias)`) still holds a
  sentence that is gone, as round 7 said.
- The probes used one core for a few seconds at a time and 12 workers for about 10 seconds
  (03:10Z), while the suite ran in the checkout.
