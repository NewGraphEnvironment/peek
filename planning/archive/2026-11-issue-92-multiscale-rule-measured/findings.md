# Findings — Backlog move 7: Multi-scale's rule, measured where it claims, and a driver for the runs (#92)

## Issue context

**If we do it:** the rule for a standard multi-scale design names only surveys measured to meet the bar, over the range of occupancy it claims, and the long runs behind it are started and collected by a script. **If we never do:** the rule keeps one floor, 0.96, that admits a survey measured to miss and turns away one measured to meet, claims occupancy from 0.3 to 0.7 on measurements at 0.5 only, and each branch that pays for the runs writes its driver again.

Move 7 of `planning/backlog.md`. Run `/planning-init <this issue>`.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 7, and places it nowhere in `planning/backlog.md`.

## Batch 7: the driver for the logged runs

**Why here:** this move pays for multi-scale's logged run, the samples run and the shared-water run; the driver is written once, first, and used for them.

**Touches:** `data-raw/`, `data-raw/logs/recovery_run/README.md`, `CLAUDE.md`

**At the gate:** the names of the three scripts, and the one place the list of runs is read from.

| issue | title |
|---|---|
| #91 | A data-raw driver for the logged runs made side by side, and their collection |

## Batch 8: multi-scale's rule, and what is measured beside it

**Why here:** #88 and #86 both end in `recovery_rule_multiscale`, a recovery source of multi-scale, so one logged run, one samples run and one mutation table serve both; #90 and #89 are measurements through the same harness, written into the same section of `research/recovery.md`.

**Touches:** `R/recovery-multiscale.R`, `data-raw/multiscale_samples.R`, `data-raw/multiscale_shared.R`, `data-raw/recovery_mutate.R`, `tests/testthat/test-recovery-multiscale-designs.R`, `tests/testthat/test-recovery-bundle.R`, `research/recovery.md`, `research/bayesian_alignment_multiscale.md`, `vignettes/multiscale.Rmd`, `inst/vignette-data/`

**At the gate:** #88's rule that chooses the rule's form, written before any new run, and "at least half the sites" or "every site"; #86's rule for what the range of occupancy becomes, written before its run; #90's two designs, named before the run; #89's choice between a seeded script and a reworded paragraph. The alignment read's row `standard_rule` is `should change` under #88, and its `two_starts` row quotes #89's counts: both are read again here, with the check run.

| issue | title |
|---|---|
| #88 | The floor on site detection as one number admits a survey that misses and turns away one that passes: three samples a site and 0.93 |
| #86 | The rule for a standard multi-scale design has not been measured away from an occupancy of 0.5 |
| #90 | Sites that share water are measured on one design: run the shared-water script on two more |
| #89 | The counts for multi-scale occupancy's two starts in research/recovery.md have no seeded producer |

Relates to #9, #68

## Phase 1: the driver (2026-11-26)

- `runs_collect-check.sh`'s first run, under `/bin/bash` 3.2, failed its own pass case: the
  collect's `Rscript -e '... "\\1" ...'` inside `$( )` reached R as an octal `\001`, so each log
  was named `<day>\001_<stem>.txt`, with no `_i<N>`. The pass case's assertions caught it (two
  FAILED lines), which shows them red. The collect now takes the segment with `substr()` and no
  backslash. The same first run showed the merge script assigns `runs` twice
  (`runs <- runs[there]`); the check reads the assignment whose value is a call to `c()`.
- `shellcheck` is not installed on the M1 Max, where Phase 1 was written; not installed, as the plan says.
  The three shell scripts pass `/bin/bash -n` and the check runs them under `/bin/bash` 3.2.
- Kept: `data-raw/logs/recovery_run/20261127_i92_runs_collect-check.txt`, 9 of 9 refusals shown,
  at `4bf9eef`, after review round 1's fix to `--logs-only` (the first kept log, at `9a3ddfa`,
  was replaced in round 2: it showed refusals the script no longer prints, and not the fix).

## Phase 2: the rules (2026-11-26)

- The plan's `recovery_range_multiscale` and `recovery_range_choose()` are taken:
  `R/recovery-richness.R:69` and `:102` (richness's range of sizes, peek#14). Its file loads after
  multi-scale's, so its function silently replaced the new one, and the range's tests failed
  with richness's error. Renamed `recovery_psi_range_multiscale` and `recovery_psi_range_choose()`
  (mechanism). Grep a new internal name across `R/` before using it.
- The form's nine cells as `recovery_form_cells()` solves them: two samples at the rest, p 0.6,
  theta 0.7188 (35 sites), 0.7211 (40, 60) at 0.93 and 0.7963, 0.7984 at 0.96; one at the rest,
  p 0.9, theta 0.8597 (35) and 0.8635 (40, 60) at 0.93. The plan's arithmetic held.
- The range's and the form's checks for a missing number were the same line; a mutation row
  must find its source once, so the range's reads `anyNA(table[c("meets", "margin")])`.
- A detection no theta reaches had no test (the form's own cells are all reachable): one added,
  with p 0.1, and a row (`ms-form-unreachable`).

## Phase 3: each new guard of the three scripts shown red (2026-11-26)

In a scratch clone named `peek` at `680d507`, with `reps` lowered to 10 (the samples and
shared-water scripts) and `each` to 2 (the starts script), each defect planted and committed
there in turn (the scripts refuse uncommitted changes), then `Rscript <script>`. The driver was
a scratch script; its plants are named in each heading. The error line of each run, and the
three refusals of uncommitted changes:

```
=== samples, as written: the floor read on a short run is not the form's detection, so the last stop fires
Error: the floor read here, 0.96, is not the site detection the form and the range were measured at, 0.93: they are run again at the floor, and no bundle is written
exit 1
=== samples: a form kind not at its cell's detection
Error: all(abs(form_kinds$site_detection - form_cells$detection) < 1e-09) is not TRUE
exit 1
=== samples: a range kind missing
Error: nrow(in_range) == nrow(range_cells) is not TRUE
exit 1
=== samples: the range at a detection the floor grid lacks
Error: range_facts$detection %in% floor_facts$detection is not TRUE
exit 1
=== samples: a form whose samples are not three
Error: form_facts$samples == 3 is not TRUE
exit 1
=== samples: a kind run twice (the guard on duplicates, which reads psi and p)
Error: !anyDuplicated(out[c("sites", "samples", "several", "theta",  .... is not TRUE
exit 1
=== shared, as written: fewer and rarer outside the rule until it is applied
Error: the survey of fewer, rarer is outside the rule for a standard design
exit 1
=== shared: a design without a control
Error: identical(as.vector(table(factor(out$design[control], levels = designs$design))),  .... is not TRUE
exit 1
=== shared: what was drawn held to one theta for every design
Error: a kind's surveys were not drawn with the correlation or the shares of samples holding DNA it names
exit 1
=== shared: a control that misses (the bar planted at zero)
Error: identical(out$meets, out$margin >= 0) is not TRUE
exit 1
=== starts, as written: runs to its end
=== starts: the search kept here not the fit's
Error: setting 1, survey 1: the fit kept default at -284.533065517212 where the searches here give data at -284.53306551721: the copy of the search has drifted
exit 1
=== starts: an uncommitted change to what it reads
Error: commit the changes to R, DESCRIPTION, NAMESPACE, data, data-raw/multiscale_starts.R first: the run records the commit it was made at
=== samples: an uncommitted change to what it reads
Error: commit the changes to R, DESCRIPTION, NAMESPACE, data, data-raw/multiscale_samples.R first: the run records the commit it was made at
=== shared: an uncommitted change to what it reads
Error: commit the changes to R, DESCRIPTION, NAMESPACE, data, data-raw/multiscale_shared.R first: the run records the commit it was made at
=== shared: a control that misses (planted as `out$meets[control & out$design == "rarer"] <- FALSE`;
    the first plant, the bar's bias at 0 inside the script only, tripped the margin guard instead)
Error: the control of fewer, rarer, pairs with independent states and no carried DNA, misses what a standard design is held to: take that design out and run the script again without it
```

The two stops a short run reaches as the code stands fired as the plan said: the samples
script's last stop (on 10 surveys the floor read 0.96 by the fallback) after it had printed the
form's and the range's tables, so the code after the fits ran to its end; and the shared-water
script's on `fewer` and `rarer` (site detection 0.940 and 0.949, under the rule's 0.96). The starts
script, as written, ran to its `finished` line.

## Phase 4: lint

`lintr` per file, linter and line against a worktree of `origin/main`, the branch installed in a
scratch library: the branch added eight long lines, all wrapped; none left.

## Phase 4: the dry run (2026-11-26)

In a scratch clone named `peek` at `4bbd2f8`, `reps` 20 and the samples script's last stop
taken out there, `each` 3 for the starts script: both reached `finished`, and the samples
script wrote a bundle with `form` and `range`. The bundle tests against an install of that
clone found one defect: `in_rule` read by the script and by the test disagreed on the kind at
0.96 and 60 sites, three samples a site. The script's site detection is a mean over the sites,
which landed a last bit under 0.96, the value the kind was built at; the test's closed form did
not. Every kind of the grid, the form (theta solved to 1e-12) and the range is built at a floor,
so after the rule moves to 0.93 its weakest surveys could read as outside it by rounding. Both
now read detection at the floor less 1e-9. On the rerun the only failures were the ones the plan
expects until Phase 6: the digests, `reps >= 10000`, the package's rule against the form's and
range's answers (a short run's floor is 0.96 by the fallback), and the shared-water bundle,
which this run does not rebuild.

## Phase 4: /code-check branch (2026-11-27)

Three rounds. Round 1: `--logs-only` refused a run that stopped on what it measured (fixed,
`b866b53`). Round 2: the kept check log predated that fix (replaced, `5580fa1`): a defect inside
round 1's fix, so the loop ends on an enumeration. Round 3 named the mechanism (the collect and
its check were written from one picture of what a run leaves, never derived from the scripts
that make the runs, and a kept log is tied to its producers by its commit line alone) and walked
the ten places it reaches: all hold. Its one finding, `runs_compare.R` folding every numeric
column into one largest change, so `resampled` moving by design would hide any other change,
is fixed: each column that moved is named with its own largest change, each formatted alone.

The enumeration that ends the loop, 16 places:
- the ten places of round 3's mechanism (`review-round3.md`), each read against the code:
  hold;
- the kept evidence against the last change to its producers, measured with `git log`: the
  check log at `4bf9eef`, after `b866b53`, the last change to the collect and its check; the
  by-id mutation log at `ec9300d`, whose producers changed since only by two wrapped
  `abort_chk()` lines no row anchors on; the red-by-hand runs at `680d507`, the scripts changed
  since only by line wraps and the floor tolerance, which removed no guard (these three are
  among round 3's ten);
- every place `runs_compare.R` reduces a difference to a summary, six: the numeric columns of
  the keys in common (now each named), the other columns (named), keys with a different number
  of rows (named), a table with no key ("differs", with its rows; the samples bundle's floor,
  form and range cells are such, and are read by hand in Phase 6), a short named vector (each
  element that moved), anything else (its value or class and length). Each names what moved or
  says that it differs.

## Phase 4: the whole suite (2026-11-27)

`devtools::test()` at `3545120` on the M1 Max: 531 tests, 8 failed, all in
`test-recovery-bundle.R` and all on the plan's list of tests red until Phase 6: the multi-scale
bundle's digest and rule, the samples bundle's digest, rule and columns, floor, and the new form
and range test, and the shared-water bundle's digest and kinds. Every other test passed.

## Each design's place against the new rule, from its facts (2026-11-27)

The rule at detected 0.93 and samples 3, read on a survey drawn from each design as the live
test's `meets_rule()` reads it (seed 1). With `resampled` 0.5 ("half"): the four standard designs
meet every part (site detection 0.974 to 0.988); `long_weak` breaks `detected` (0.837),
`one_sample` `detected` and `resampled`, `theta_high` theta, `low_p` `detected` and
`sample_detected`, as the test names. With `resampled` 1 ("every site"): the same, and
`goby_like` breaks `resampled` alone, with three or more samples at 84.6% of its sites. Every
design has psi 0.5, so the range cannot move any design's place.

## Phase 4: the evidence run, and the three answers (2026-11-27)

`data-raw/runs_launch.sh 656be18 <dir> samples starts` on the Apple M4 Max, 00:29 to 01:30 UTC
(the starts scan ended at 00:33), then `runs_collect.sh --logs-only`; the two logs copied back
with equal checksums, and the samples bundle kept in this session's scratch for Phase 6.
`runs_compare.R` against the committed bundle: its 42 kinds identical in every number, only
`line` differing, and the new floor reading `identical()` to the old context reading.

- **The floor: 0.93, qualified, as expected.** Three samples a site: 0.93 is inside at 35, 40
  and 60 sites (margins 3.33, 5.87, 16.74), and 0.96 too; 0.90 misses at 35 and 40.
- **The wording: "half"** (`share` 0.5, qualified). All nine cells inside; the nearest is three
  samples at half of 35 sites and two at the rest at 0.93, margin 5.16. `goby_like` stays
  standard.
- **The range: 0.3 to 0.5, a fallback at the high end** (`qualified` FALSE). 0.3, 0.4 and 0.5
  are inside in all six cells each (nearest: 0.5 at 35 sites, three samples, 3.33). At 0.6, three
  cells miss, each on the site state's bias: 35 sites with three samples (margin -4.45), 40 with
  three (-0.68), 35 with five (-3.06). 0.7 misses in five of six. Followed as written: the rule's
  `psi_high` becomes 0.5. Told to the owner, with the alternative not taken (the plan's "0.3 to
  0.7"), and an issue owed for what it leaves unmeasured.
- **The two starts** (no bundle; `20261127_i92_multiscale_starts_scan.txt`): of 600 surveys,
  the data's start ended more than 0.001 ahead and was kept in 53, 16 of them fits with no
  failed check; the start of zeros was ahead in 72; where the data's start was ahead, the
  optimiser's code from zero was 0 in 49 of 53. #68's unseeded scan read 46, 11 and 86.

## Phase 5: the answers applied (2026-11-27)

- The rule: `psi_high` 0.5, `detected` 0.93, `samples` 3; `resampled` stays 0.5 ("half").
  Every design keeps its place (the table above, under "half"). The live rule test and the
  designs tests pass.
- Rows re-anchored on the rule's new line: `ms-rule-detected` (0.93 to 0.8), `ms-rule-samples`
  (3 to 1), `ms-floor-bundle-value` (now plants 0.96, the old floor, run in Phase 6); a new row,
  `ms-rule-range`, plants `psi_high` 0.7 under the bundle's test (Phase 6).
- The dry run at `8ff5eed`, in a scratch clone with the samples script at 30 surveys (its last
  stop taken out there) and the shared-water script at 200: both reached `finished`, every
  design's survey inside the rule and every control meeting. The bundle tests on those short
  bundles failed only on `reps >= 10000`, the digests, the samples bundle's answers (a 30-survey
  run reads the rules otherwise), and three of the shared-water bundle's 0.01 bounds on what was
  drawn, which 200 surveys miss by noise (at 10,000 they sit about 6 standard errors out, on
  `rarer`'s carried share too).
- The article's reads of the two bundles, listed from `vignettes/multiscale.Rmd`: the shared-water
  section reads `sh$facts$theta`, `$samples`, `$pairs`, `$psi`, `$p` and `$replicates`, which now
  hold per design in `sh$facts$designs` and the kinds' own `design`, `samples` and `theta`
  columns; the samples section reads `sb$kinds` (`line`, `n`, `meets`, `margin`, `errors`) and
  `sb$floor`, beside which `sb$form` and `sb$range` now sit with their cells. No column it needs
  is missing; its guards are rewritten in Phase 8 against the final bundles, not drafted on a
  short run's numbers.

## Phase 6: the final runs (2026-11-27)

`runs_launch.sh 962c446 <dir> ms samples shared starts` on the Apple M4 Max, 01:51 to 03:09 UTC;
each rc 0, each log naming `962c446` and ending in `finished`; `runs_collect.sh` there, and the
three bundles and four logs copied back with equal checksums. The merged CSVs came back byte for
byte as they were. `recovery_tables.R` moved only the run's commit and date. Against the evidence
run's bundle only `resampled`, `in_rule`, `rule`, `built` and `digest` differ. Against `main`
(`data-raw/logs/recovery_run/20261127_i92_runs_compare_main.txt`) every difference is on the
plan's list of what may move, and no other bundle moved. Every shared-water control met, so no
design was taken out. The starts scan's two runs printed the same counts. The bundle tests: 28,
0 failed.

## Phase 8: sentences the branch did not edit and made untrue (2026-11-27)

`R`, `tests`, `data-raw` (not `logs/`), `research`, `vignettes`, `NEWS.md` and `CLAUDE.md`, each
file with line breaks folded, searched for `0.96`, `96%`, `sampled twice`, `two or more samples`,
`0.3 to 0.7`, `30% to 70%`, `should change` and `psi_high = 0.7`. Fixed: the known hits the plan
listed, and one more, a comment in the article's samples guards ("sites sampled twice"). Left,
each true as it stands: `R/pk_fit_multiscale.R`'s "sites with two or more samples" and the
alignment read's "one site sampled twice", which are the sample check `sites_resampled`, not
the rule; every 0.3 to 0.7 of single-season occupancy's rule; the grid's and the form's 0.96;
the checker's and fixture's own "should change". History, left: #49's NEWS entry (96%), in the
same development version as the new one that supersedes it, and the dated sentences of the
research file and the log READMEs.

## Phase 8: the write-up's review (2026-11-27)

Three rounds, each reviewer working in its own clone with the branch installed in a scratch
library and the article rendered. Round 1: five sentences wrong (the floor's line said to be
set before its run; "not tried" where the range grid had tried more sites and samples; two
samples counted towards nothing; the nine surveys outside the rule that meet, miscounted by why;
"names only surveys measured to work"). Round 2 checked all 202 sentences of the diff one by one
(`planning/active/writeup-claims-checked.md`): six wrong, two of them inside round 1's fixes. Round
3 checked round 2's fixes and the 15 items new since, and named the mechanism: a sentence
quantifying over "what was measured", "tried" or "set by a rule" was written over the one artifact
its author had in mind, and checked against that same artifact (24 places, 6 failing). Its three
findings were cut back to what was measured: every survey of independent sites inside the rule
meets the bar, and sites that share water break an assumption the rule does not read. The loop
ended on the enumeration: 203 sentences, 0 wrong, and the mechanism's 24 places, all holding.
`devtools::check()` at `3607de8`: 0 errors, warnings and notes; `pkgdown::check_pkgdown()`: no
problems. The alignment check on both models passes and its log names the alignment file's last
md5; its 116 planted defects all failed as expected.

## Phase 7: the mutation table (2026-11-27)

The whole table at `4815fa1` (the bundles committed) on the Apple M4 Max, load 6.2 at the start,
03:13 to 05:23 UTC at 4 workers: 666 of 666 noticed; 516 of 531 tests turned red. The 15 left
green are #68's list less one, the floor's bundle test, which this branch's rows reach; no test
this branch added is on it. Copied back with equal checksums
(`data-raw/logs/recovery_run/20261127_i92_recovery_mutate_multiscale.txt`).
