# Code-check round 2, branch for #47

Reviewed at `01e0756` against `origin/main`. Line numbers are that commit's.

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: 142 headings. 38 sections read, without their evidence blocks: Read-back shape must match
  write-back shape; Moving prose into a code chunk; `on.exit()` at a script's top level; A `data-raw/` script must
  load the source tree; Regenerated binaries churn git; Tests that silently do not run; testthat counts an uncaught
  error; A `skip_if_not()` skips only its own block; A duplicate knitr chunk label; `R CMD build` ships every
  top-level directory; Base name shadowing; Cross-function consistency; `$` on a list partial-matches; as.POSIXct
  on a Date; as.POSIXct on character; A `for` loop that builds `aes()`; ggplot2 legends and labels; `nzchar(NA)` is
  TRUE; `paste()` with a zero-length argument; `identical()` on two reader results; Under `R CMD check`, tests run
  from a temp dir; `sort()` and `order()` collate; A library call that dispatches on a global option; `source()`ing
  a config; Two renders of one Rmd; `match()` treats NA as a matchable VALUE; `expect_false(identical(x, y))`;
  `tolerance` in testthat is RELATIVE; `[[` on a named ATOMIC vector; `data.frame()` recycles a scalar; Rscript
  reads a script as it runs; A `pkg::` call in a test; `c()` dispatches on its first argument; `c(name = x)` keeps
  `x`'s own name; `load_all()` runs every `.R` file in `data/`; `ifelse()` with an all-NA test; Numeric routines
  that err at their edge; knitr and pandoc rewrite a caption. 104 not read.
- code-check-shell.md: 79 headings listed, no section read (the diff adds no shell).
- code-check-spatial.md: 103 headings, no section read (the diff has no spatial code).
- code-check.md: the prose of all 14 mechanisms, without table rows; Do not edit files a long test run is reading;
  Test the cold/create path; Documentation Staleness; An ordered dispatch; A link to a repo-hosted artifact must be
  tracked; An assertion that matches an interpolated value. The rest not read.
- index, diff and changed files read from file.

## Findings

- **[severity: bug]** vignettes/peek.Rmd:97 (guards at 38-39 and 119) — "It is 60 sites with a camera at each for
  12 weeks" is false of this survey. Three of the 60 cameras (`site07`, `site21`, `site44`) were out for 10 weeks,
  as the article itself says at line 129 and as figure 2 and the printed history show for `site07`. Measured on the
  shipped file: 57 sites have a camera out to week 12 and 3 to week 10. Nothing holds the sentence: `n_week` is the
  span from the survey's first `start` to its last `end`, so it is 12 however early any one camera came in, and the
  guard at 119 asserts the three short cameras that make the sentence false. The 12 weeks are the survey's length,
  not each camera's time out.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** tests/testthat/test-records_start.R:21-22 — the comment says the assertion
  `expect_setequal(truth$z, c(0L, 1L))` is what lets "missed at some" be said. It does not hold that. It says deer
  were at some sites and not at others, and nothing about a site that held deer and never showed them. With the six
  missed sites' `z` set to 0, so that the survey misses nobody, this line still passes, and so does the next test's
  check that deer are detected only where they were. No test in the file fails on a survey with no missed site,
  which is the survey's whole purpose; only the article's `length(missed) > 1` stops it.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** CLAUDE.md:235-236 (with tests/testthat/test-records_start.R:60) — "run that script again
  after a change to the design, and `tests/testthat/test-records_start.R` fails until it is run" is false for a
  design with an odd number of weeks, which is the change the new mutation row `start-design-weeks` plants.
  Measured in a scratch clone: with `long_weak` at 13 weeks the script runs and writes the file, and the third test
  still fails at `all(made %% 2 == 0)`, since that line reads all 60 sites, the full-length ones included, where its
  comment speaks of the four cut short. At 14 weeks the re-run does turn the file green. So the instruction can be
  followed and leave the test red, with nothing saying why.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and not raised

- The sentence after figure 2 that round 1 changed, and its guard: no site of the 20 drawn that missed deer or had
  none holds a 1, `site01`'s row equals those of the four missed sites, and the same holds over all 60 sites by
  `all(truth$z[saw] == 1)`. Right as it stands.
- Figure 2's dashed lines are now 12, one at each week's start, and its caption names every mark drawn. Figure 1's
  caption does too.
- The printed rows of `check` without `visit` still show what the bullets point to (`site05`, no picture).
- Each number in the rendered page was read against the code's output and the shipped file.
- The script, run in a scratch clone, writes the committed file byte for byte, and the 4 tests pass there.
- "Three things a table can say, and the rest of the pipeline keeps apart" is on `main` already and unchanged. The
  history does write two of the three as `NA`, which the article says at line 206.
- Private text: the diff's added lines were searched for home paths, e-mail and host addresses, remote-login
  commands and issue references to other repositories. None found.
