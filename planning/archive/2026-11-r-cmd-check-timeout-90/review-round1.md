# Review round 1: `.github/workflows/R-CMD-check.yaml` (branch r-cmd-check-timeout-60, staged)

## Checklist read

- CHECKLIST_INDEX.txt: in full.
- code-check-python.md: in full (9 rules; none applies, the diff has no Python).
- code-check.md: every H3 under `## Mechanisms`, prose in full, table rows skipped (14 of 14).
  Outside Mechanisms, read in full: "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in
  YAML 1.1", "Documentation Staleness", "Test a persistent change through its per-process
  override first". Not read beyond the index line: 21 headings (11 other stand-alone rules, 6
  Security, 4 Spreadsheets and PDFs).
- code-check-shell.md: read in full "An Actions `run:` step with no `shell:` has no `pipefail`"
  and "`gh` CLI". Not read beyond the index line: 71 headings.
- code-check-r.md: read in full "Tests that silently do not run". Not read beyond the index
  line: 129 headings (the diff has no R).
- code-check-spatial.md: none read beyond the index line (96 headings; the diff has nothing
  spatial).

## Clean

No issues found.

## What was checked (measured 2026-11-23 UTC, so the verdict can be re-derived)

The diff adds one `with:` input and a seven-line comment. The staged file is byte-identical to
the working-tree file and parses as YAML with `jobs.R-CMD-check.with.timeout-minutes` an
integer 60.

**The input exists and is wired.** `NewGraphEnvironment/flows/.github/workflows/r-cmd-check.yaml`
at `v1` (a branch, at e2f6fd3) declares `timeout-minutes` as `type: number`, `default: 45`, and
the job reads `timeout-minutes: ${{ inputs.timeout-minutes }}`. The name, the type and the
placement under `with:` (not at job level, which a `uses:` job does not accept) are right. The
file's own header lists the same five inputs the shared workflow declares.

**Each number in the comment, against the runs.**

| claim in the comment | measured |
|---|---|
| "the check step took 35 and 42 minutes on two runners started together" | 45091422536: check step 00:55:49 to 01:30:28, 34 min 39 s. 45091355239: 00:55:30 to 01:37:33, 42 min 03 s. Created 41 s apart; their head commits (1ee6668, 56fba72) differ only in `planning/`, so the same code. |
| "then passed 43 with the tests still running when the job was cancelled on main (2026-11-23, after peek#13)" | 45095073989, push to main at 713ab9b (the merge of PR #57): check step 01:33:36 to 02:16:53, 43 min 17 s; the log's last check line is `* checking tests ...` then `Running 'testthat.R'` with no timing, so the tests had not finished. Created 2026-11-23T01:31:49Z. |
| the job's time limit, not a superseding push | The check run's annotation reads "The job has exceeded the maximum execution time of 45m0s"; no other run of the workflow on main exists after it. |
| "The shared workflow's 45 minutes is this suite's own length" | Job durations 36 min 47 s, 44 min 30 s, and over 45 min. Main before the branch (44994332045): 22 min 9 s. |
| "the live recovery tests run 1,000 simulated surveys a design" | `reps = 1000` in each of `tests/testthat/test-recovery-{occupancy,multiscale,removal,overlap}.R`. |
| "60 leaves about 15 minutes over the slowest run that finished" | 60 less the 44 min 30 s job is 15 min 30 s. |

**The sibling caller.** `pkgdown.yaml` calls `r-pkgdown.yaml@v1`, whose default limit is 90
minutes; its last six runs took 3 to 4 minutes. It runs no tests and needs no change
(code-check.md, "A fix lands in one of two callers that share a harness": checked, no instance).

**Public text.** The comment names only `peek#13`, the repo's own issue; no host, private repo
or client name. `.github` is in `.Rbuildignore`, and nothing else in the repo reads the file.

## Not a finding, for whoever watches the next run

Whether 60 is enough is not something the three runs can settle, and the comment does not claim
it: the run that was cancelled gives only a lower bound (tests still going at 41 min 52 s, where
the two that finished took 33 and 40). What the record does show is the spread between runners
on identical code: for peek#12's last two pull-request runs, also started together and differing
only in `planning/`, the tests took 18 and 25 minutes, a ratio of 1.39. The same ratio on #13's
fastest run (33 minutes of tests, plus about 4.5 minutes of setup, build and vignettes) is a job
of about 50 minutes, inside 60. A job would need tests about 1.7 times the fastest seen to reach
the limit.

The shared workflow's concurrency group for a push is `check-<repo>-true` with
`cancel-in-progress: true` (unchanged by this diff), so a second push to main while the check
is still running cancels it, and that window is now up to 60 minutes. A cancel there is read
from the annotations, as above, before it is called a timeout.
