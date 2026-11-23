# Code check, round 2: `.github/workflows/R-CMD-check.yaml` (branch `r-cmd-check-timeout-60`)

## Checklist read

- `CHECKLIST_INDEX.txt`: in full.
- `code-check-python.md`: in full (9 rules).
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus
  "Test a persistent change through its per-process override first", "Bare `y`, `n`, `on`,
  `off`, `yes`, `no` are booleans in YAML 1.1" and "Documentation Staleness". 21 headings not
  read (the rest of "Rules that stand alone", Security, Spreadsheets and PDFs).
- `code-check-shell.md`: "An Actions `run:` step with no `shell:` has no `pipefail`". 72
  headings not read.
- `code-check-r.md`: "Tests that silently do not run" and "Under `R CMD check`, tests run from
  a temp dir against the INSTALLED package". 128 headings not read.
- `code-check-spatial.md`: none of 96 (the diff uses no spatial tool).

## Findings

- **[severity: fragile]** `.github/workflows/R-CMD-check.yaml:27-30` — 60 minutes is sized
  against the two runs that finished, and this repo's own run history shows more spread than
  the 15 minutes it leaves. The same timeout can fire again on main with no test having grown,
  and the comment's last clause would then send the reader to shorten a test.
  - **What 60 allows.** The two finished jobs spent 2.2 and 2.5 minutes outside the check
    step, so the check step gets about 57.5 minutes. That is 1.37 times the slowest finished
    check step (42.0 min) and 1.66 times the fastest (34.6 min).
  - **Runner spread on identical trees.** Pairs of pull-request runs started within a minute
    of each other, on commits with no file changed outside `planning/`
    (`git diff --stat a b -- . ':(exclude)planning'` is empty for each), check step only:

    | runs | check step (min) | ratio |
    |---|---|---|
    | 44988868902 / 44988908073 (2026-11-22) | 19.4 / 27.4 | 1.41 |
    | 44381315634 / 44381269150 / 44381355847 (2026-11-18) | 8.0 / 13.7 / 14.2 | 1.78 |
    | 44410154425 / 44410106345 (2026-11-18) | 16.4 / 26.4 | 1.61 |
    | 44667023268 / 44666921866 (2026-11-20) | 14.9 / 24.4 | 1.64 |
    | 45091422536 / 45091355239 (the two the comment cites) | 34.6 / 42.0 | 1.21 |

    If 34.6 minutes came from a fast runner, a runner 1.64 to 1.78 times slower takes 56.7 to
    61.6 minutes in the check step, which is a 59 to 64 minute job.
  - **Setup alone.** In 3 of the last 60 runs of this workflow, `setup-r` plus
    `setup-r-dependencies` took 14.1 to 18.1 minutes against the usual 2 (44381315634: 11.3 +
    4.4; 44745017582: 11.5 + 6.6; 44666207778: 9.7 + 4.4). On today's suite that is a 49 to 60
    minute job with no slow runner involved.
  - **The least favourable run is unmeasured.** The run cancelled on main (45095073989) had
    been in the tests for 41.9 minutes, longer than either finished run's whole test stage
    (33 and 40 minutes by R CMD check's own timing), and its true length is unknown.
  - **The last clause reads a timeout as test length.** "A run that times out at 60 is a test
    to shorten, not a limit to raise" holds only if the tests are the sole cause. A slow
    download in `setup-r` or a slow runner produces the same annotation ("The job has exceeded
    the maximum execution time").
  - **Not shown:** no run of the current suite has been seen past 45.1 minutes, and applying
    the ratios above assumes the spread scales with suite length. It was measured on shorter
    suites (8 to 27 minutes).
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "A proxy is not the property"

No other issue found.

## Checked and held

- **The input reaches the job's limit.** `flows/.github/workflows/r-cmd-check.yaml@v1`
  declares `timeout-minutes` (type number, default 45) and sets the job's `timeout-minutes`
  from it. The cancelled job's annotation reads "The job has exceeded the maximum execution
  time of 45m0s", so the limit is the job's, as the comment says, and the cancel was a
  timeout, not the concurrency group.
- **The file parses.** `timeout-minutes` reads as integer 60 under `with:` in both R's `yaml`
  and PyYAML, and `git diff --cached --check` is clean.
- **Every number in the comment holds.**
  - "35 and 42 minutes": check steps of 34.6 min (45091422536) and 42.0 min (45091355239).
    The runs were created 41 seconds apart on commits that differ only under `planning/`.
  - "passed 43 with the tests still running": the check step was cancelled at 43.3 min, and
    the log's last check line is `* checking tests ...`.
  - "2026-11-23": the run's UTC date.
  - "about 15 minutes over the slowest run that finished": 60 minus the 44.5-minute job.
  - "1,000 simulated surveys a design": `reps = 1000` in each `test-recovery-<model>.R`.
- **Nothing else assumes 45 minutes.** The only other mentions are in `planning/archive/`
  review files, which are history. `pkgdown.yaml` passes no timeout and its runs take about
  4 minutes.
- **The concurrency group is untouched.** For a push or dispatch it is
  `check-<repo>-true` with `cancel-in-progress: true`, so a second push to main still cancels
  a running check; the window in which it can is now up to 60 minutes instead of 45.
- **No private repo or host is named.** The comment names only `peek#13`, this repo's issue.
- **Outside the staged diff:** `planning/archive/2026-11-issue-13-activity-overlap/README.md`
  is modified and unstaged. It will ride into this commit only on `git add -A`.
