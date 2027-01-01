# Code-check round 3, branch for #47

Reviewed at `a19a711` against `origin/main`. Line numbers are that commit's.

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: 142 headings. 25 sections read, without their evidence blocks: Read-back shape must match write-back
  shape; Moving prose into a code chunk; A `data-raw/` script must load the source tree; Regenerated binaries churn
  git; Tests that silently do not run; A `skip_if_not()` skips only its own block; A duplicate knitr chunk label; Base
  name shadowing; `$` on a list partial-matches; as.POSIXct on a Date; as.POSIXct on character; `nzchar(NA)` is TRUE; A
  `for` loop that builds `aes()`; ggplot2 legends and labels; `paste()` with a zero-length argument; Under `R CMD
  check`, tests run from a temp dir; `sort()` and `order()` collate; A library call that dispatches on a global option;
  `match()` treats NA as a matchable VALUE; `expect_false(identical(x, y))`; `tolerance` in testthat is RELATIVE (its
  end was cut off in my print); A `pkg::` call in a test; `c()` dispatches on its first argument; Numeric routines that
  err at their edge; knitr and pandoc rewrite a caption. 117 not read.
- code-check-shell.md: 81 headings, no section read (the diff adds no shell).
- code-check-spatial.md: 103 headings, no section read (the diff has no spatial code).
- code-check.md: 39 headings. The prose of all 14 mechanisms, without table rows and evidence blocks; Do not edit files
  a long test run is reading; Test the cold/create path; Documentation Staleness; An ordered dispatch; A link to a
  repo-hosted artifact must be tracked; An assertion that matches an interpolated value. 19 not read.
- index, diff and changed files read from file.

## Findings

Both are words that claim a wider set than the test reads. The article, its guards, its captions and the NEWS bullet
have none.

- **[severity: fragile]** CLAUDE.md:236-237 — "`tests/testthat/test-records_start.R` fails where the survey and the
  design differ" is wider than the test. The design has five facts (`sites`, `visits`, `psi`, `p`, `turnover`) and the
  test reads the first four. Measured in a scratch clone: with `turnover = 0.3` given to `long_weak`, all 4 tests pass,
  while the shipped survey, which has one state a site, is no longer a draw from that design. The sentence before it,
  "run that script again after a change to the design", cannot be followed there either: the script stops at
  `facts$turnover == 0`. The sentence is also untrue of the survey as shipped: `site07`, `site12`, `site21` and `site44`
  have 10 visits where the design has 12, and the test is green because it expects them. What the test holds is the
  number of sites, the survey's length in weeks, occupancy and detection. Either the sentence names those four, or the
  test also holds `turnover` to 0. **This sits INSIDE a round 2 fix** (the CLAUDE.md sentence on re-running the script).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** tests/testthat/test-records_start.R:38 (assertion at 56) — the test is named "holds the three
  states the article names, among the sites it draws", and holds two of them there. "Not surveyed" and "cannot say" are
  checked against `drawn`, the first 20 sites; "surveyed, nothing detected" is `sum(blank & records$detected %in% 0L) > 0`
  over all 60. Measured in a scratch clone: with every no-picture row of the first 20 sites turned into a detection (and
  `z` set to match), none of the 20 is left in that state and all 4 tests pass. The shipped survey does have such sites
  among the 20, and the article's own guard (`length(missed_shown) >= 2`, `length(absent_shown) >= 2`) holds it, so the
  page is right; the test's name is what overstates. Either the assertion also takes `records$site %in% drawn`, or the
  name drops "among the sites it draws". **This is NOT inside an earlier fix**: the name and the assertion are as first
  written.
  - **Rule:** code-check.md "A proxy is not the property"

## The mechanism, and every place it reaches

The mechanism behind the earlier findings is one: a sentence or comment is written about a whole set (all sites, all
weeks, any change), from a measurement or a guard that reads a part of it or something beside it. In the survey, the
part that breaks such sentences is the four sites cut to 10 weeks: `site07` held deer and showed them once, and
`site12`, `site21` and `site44` had none. No site that was missed is among the four, so a sentence about the missed
sites is safe from it and a sentence about the sites with no deer, or about all sites, is not.

Checked against the shipped file, read with this branch's install, unless another source is named.

### The article

| sentence | checked against | verdict |
|---|---|---|
| Cameras at 60 sites photographed deer at 42% | 25 of 60 | holds |
| Deer were at 52%: at 6 more sites they were there | `z`: 31 of 60; 31 less 25 | holds |
| no camera caught them in 12 weeks | the six (`site04`, `05`, `18`, `20`, `28`, `55`) have 12 visits each; guarded | holds, none is cut short |
| peek puts deer at 52%, 35% to 68% | refitted: 51.6%, 34.9% to 67.9% | holds |
| The fit landed close to it here; on another survey it can land farther off | 51.6% beside 51.7%; the 1,000 draws in `findings.md` | holds |
| one survey of this size puts deer between about a third and two thirds | this survey's interval; the draws average 35.4% to 66.5% | holds, read as this survey's |
| Figure 1's caption | the PNG: square, dot with a line, open circle, dashed line | every mark named |
| a detection history is a row of visits, each detected, not detected or not made | `pk_history_build()` | holds, the cut weeks are "not made" |
| three steps, each a choice | on `main` in the same words | not raised, see below |
| The survey comes with the package, so every line on this page can be run | the visible code run by the test, green | holds |
| 60 sites with a camera at each for up to 12 weeks (round 2's fix) | 57 to week 12, 3 to week 10; `site12`'s camera stayed out | holds |
| a 50% chance of having deer, a week a 15% chance of detecting them | `truth$psi`, `truth$p` | holds |
| Not surveyed: no row; three cameras came in after 10 weeks | `site07`, `site21`, `site44` end 2025-08-11 | holds |
| Surveyed, nothing detected, as at `site05` | row 5: no taxon, `detected` 0 | holds |
| Cannot say: one camera failed for its last 2 weeks | `site12-b`, 2025-08-11 to 2025-08-25 | holds |
| 164 pictures; 48 events at 30 minutes, 131 at 5 | recomputed; the longest gap in a burst is 15 minutes, the next gap 95 hours | holds |
| 4,998 camera days, the failed camera's last weeks among them | 7 x (720 - 6) | holds, the three short cameras subtracted and the failed one not |
| Days and weeks are counted in UTC; on the cameras' clock where the table has the offset | `R/pk_effort_tally.R`, the times' zone | holds |
| these are three sites' last five | columns 8 to 12 of 12 | holds, the survey's last five weeks |
| `site07` came in after 10 weeks, `site12` failed after 10, both end in `NA` | the printed rows | holds |
| Figure 2's caption | the PNG: bars, points, cells, 12 dashed lines | every mark named; `site07` and `site12` drawn as it says |
| a point is a picture, or several taken minutes apart | bursts of 1 to 5 pictures, the longest 47.5 minutes | holds |
| Deer were at `site04`, `site05`, `site18` and `site20`, and no picture shows it | `z` and the history | holds |
| There is no 1 in their rows, nor in those of sites with no deer, such as `site01` (round 1's fix) | all 20 drawn, `site12`'s ten 0s and two `NA` included; all 60 by `all(truth$z[saw] == 1)` | holds, and its guard fails on a 1 and not on an `NA`, as it should |
| nothing in a site's own row tells the two apart | the four missed rows are the same as `site01`'s | holds |
| A fit cannot say which, but can say how many | the 35 sites with no detection have probabilities of 17% to 21%, which add to 5.9; six were missed | holds |
| most weeks did not | pooled, as accepted | holds |
| The printed shares, and the paragraph on `psi` and `p` | 41.7%, 51.6%, 51.7%, 13%, 15% | holds |
| how close it comes over thousands of surveys | `occupancy.Rmd`: 2,000 surveys a kind | holds |
| fortnights give 6 visits where there were 12 | columns; the four cut sites have 5 made of 6 and 10 of 12 | holds, by the article's own "or not made" |
| a detection of 23% where it was 13%; occupancy 54% where it was 52% | refitted: 22.5%, 13.0%, 53.5%, 51.6% | holds |
| Other surveys come with their visits made | on `main`, unchanged | holds |
| The four bullets of "What does it not do?" | the help and code of the functions they name | holds |

### NEWS, the script, the test, CLAUDE.md, the lessons and the mutation rows

| sentence | checked against | verdict |
|---|---|---|
| NEWS: the three shares, every line can be run, the records beside the history | the page | holds |
| script: sites, weeks, occupancy and detection are `long_weak`'s, never typed | the code; the next paragraph gives the four cut sites | holds |
| script: a site keeps at least 10 weeks, and its last visit is a whole fortnight | 10 or 12 visits, 5 or 6 fortnights | holds |
| script: one to five pictures in a burst | 1 to 5 | holds |
| script: stops unless the history is the one drawn; a second run writes the same bytes | the code; run in a clone, no change to the file | holds |
| test: some sites held deer and some did not | 31 and 29 | holds |
| test: some site that held them never showed one (round 2's fix) | the assertion | holds |
| test: the three states, among the sites it draws | line 56 reads all 60 | **wider than it reads, finding 2** |
| test: one unit that cannot say, at a site whose other unit can | the assertions | holds |
| test: those four sites keep whole fortnights (round 2's fix), and enough weeks for the rule | the four by name; at 13 and at 14 weeks the re-run turns the file green | holds |
| test: `purl()` keeps the hidden chunks | run | holds |
| CLAUDE.md: run the script again after a change to the design | 13 and 14 weeks: works; turnover: the script stops | part of finding 1 |
| CLAUDE.md: the test fails where the survey and the design differ (round 2's fix) | turnover 0.3: 4 tests pass | **wider than it reads, finding 1** |
| lessons: take the visible chunks by their headers | the test does | holds |
| mutation rows: detection changed, a week longer, the load chunk hidden | the edits, each found once | holds |

## Checked and not raised

- "peek gets from the first to the second in three steps" counts events and effort as steps to the history, and
  `pk_history_build()` takes the records and reads neither. The sentence is on `main` in the same words.
- The header of `data-raw/recovery_mutate.R` says a row restores a defect in the package's code; `start-load-hidden`
  edits the article. A row that edits a script was there before it, and a test does notice this one.
- The round 1 and round 2 fixes other than the CLAUDE.md sentence were each re-run or re-read and stand.
- Nothing under `R/`, `man/`, `NAMESPACE` or `_pkgdown.yml` differs from `origin/main`.
- Private text: the diff's added lines were searched for home paths, e-mail and network addresses, ports, remote-login
  commands, credential words and issue references to other repositories. None found.
- While this review ran, `planning/active/progress.md` held an uncommitted edit by another writer. It is not reviewed.
