# Code-check round 1, branch for #47

Reviewed at `7cb0bed` against `origin/main`. Line numbers are that commit's.

## Checklist read

- index: read from file, and it is **empty** (0 bytes). Headings were taken from the full-text files' own
  `###` lines instead, and the headings named below are spelled as those files print them.
- code-check-python.md: in full.
- code-check-r.md: 142 headings listed. 25 sections read, without their evidence blocks: Read-back shape must match write-back
  shape; Moving prose into a code chunk; A `data-raw/` script must load the source tree; Regenerated binaries
  churn git; Tests that silently do not run; A `skip_if_not()` skips only its own block; A duplicate knitr chunk
  label; Under `R CMD check`, tests run from a temp dir; ggplot2 legends and labels; A `for` loop that builds
  `aes()`; `match()` treats NA as a matchable VALUE; `tolerance` in testthat is RELATIVE; knitr and pandoc
  rewrite a caption; `sort()` and `order()` collate; as.POSIXct on a Date; as.POSIXct on character; Numeric
  routines that err at their edge; `c()` dispatches on its first argument; Cross-function consistency;
  `nzchar(NA)` is TRUE; `$` on a list partial-matches; `paste()` with a zero-length argument; A `pkg::` call in
  a test; A library call that dispatches on a global option; `expect_false(identical(x, y))`. Also Base name
  shadowing and Rscript reads a script as it runs. 115 not read.
- code-check-shell.md: 79 headings listed, no section read (the diff adds no shell).
- code-check-spatial.md: headings not listed and no section read, 103 in the file (the diff has no spatial code).
- code-check.md: the prose of all 14 mechanisms, without table rows and evidence blocks; Documentation
  Staleness; A link to a repo-hosted artifact must be tracked; An assertion that matches an interpolated value;
  Test the cold/create path. 21 not read.
- index, diff and changed files read from file (the index being empty, as above).

## Findings

- **[severity: bug]** vignettes/peek.Rmd:255-256 (guard at 199) — "Their rows are all 0, and so are those of
  sites with no deer" is false of one of the 20 sites drawn just above it. `site12`, the camera that failed, had
  no deer (`truth$z` is 0), and its row is ten 0s and then two `NA`, as the figure and the printed history both
  show. In the whole survey it is false of three sites with no deer: `site12`, `site21` and `site44`. The guard
  beside it, `all(history[absent_shown, ] %in% c(0, NA))`, lets `NA` through, so it passes on the very row that
  makes the sentence false: it holds "no deer, so no 1", not "all 0". The next clause, "nothing in a site's own
  row tells the two apart", leans on the same claim. Either the sentence covers the `NA` weeks ("no week in them
  is a 1") or the set is narrowed to sites watched all 12 weeks, with the guard holding the same set. The named
  example, `site01`, is right.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and not raised

- The article renders against the branch's install with every `stopifnot()` passing: 8 calls, 58 conditions, as
  `progress.md` says. Each number in the prose was read against the printed output.
- `data-raw/records_start.R`, run in a copy, writes the committed file byte for byte.
- The edits of the three new mutation rows were planted by hand in a copy, not run through the script. Each turns
  the new test file red: detection 1 test, weeks 3 tests, the hidden load chunk 1 test. With none planted all 4
  tests pass.
- The claims about `min_share`, `pk_history_days()`, `pk_history_matrix()`, `pk_history_times()`,
  `pk_effort_tally()` and the cameras' clock were read against `R/`, and the first four were also run. They hold.
- "The fit landed close to it here" is guarded only by being nearer than the share seen. With the two guards on
  the interval's ends, which fix the middle of an interval symmetric on the logit scale, the estimate cannot
  leave about 47% to 53% on this survey, so the sentence is held in effect.
- "At the sites that did show deer, most weeks did not" holds pooled (16% of weeks), which is what its guard
  reads. One of the 25 sites detected deer in 7 of 12 weeks.
- Figure 2's caption says the dashed lines mark where weeks begin. There are 13 for 12 weeks; the last is the
  survey's end. Left as not worth a change by itself.
- Private text: the article, NEWS, the script, the test and `planning/active/` were searched for home paths,
  host addresses, e-mail addresses and remote-login commands, and the diff's added lines for issue references
  to other repositories. None found.
- While this review ran, uncommitted edits by another writer appeared in `vignettes/peek.Rmd` and
  `data-raw/recovery_mutate.R`. They were seen in `git diff` and are not reviewed here.
