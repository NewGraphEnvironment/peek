## Outcome

`R-CMD-check` on `main` was cancelled at the shared workflow's 45-minute limit after #57 (activity
overlap) merged: a timeout, with the tests still running. PR #58 set `timeout-minutes: 90` on
peek's caller. No issue and no plan: a one-input change, reviewed in three rounds
(`review-round1.md` to `review-round3.md`). The owner first chose 60; round 2 measured that 60
would not cover a slow runner or a slow setup, and the owner chose 90 (2026-11-23). Round 3
found two citations in the rewritten comment that did not match the runs, so the review ended
on a list of the comment's eleven claims, each read against the workflow's 79 runs.

## Measurement

- The check step: 20.6 min on `main` before #13; 34.7 and 42.0 min on #57's two pull-request
  runs of one tree; cancelled at 43.3 min on `main`; 35 min on #58's pull request; 55.8 min
  (a 58.0-minute job) on `main` after #58, which the old limit and a limit of 60 would both
  have lost or nearly lost.
- Setup (`setup-r` and `setup-r-dependencies`): median 1.28 min over 79 runs; 14.0 to 18.05
  min in four (44381315634, 44663987065, 44666207778, 44745017582).
- The same code on two runners started 12 seconds apart: 8.02 and 14.23 min of check step
  (44381315634, 44381355847), a ratio of 1.77.
- From the 34.65-minute run: 61.5 min of check step at that ratio, 79.9 min with the slowest
  setup. From the 42-minute run the same sum is about 93, so 90 is not a bound.

## Evidence

GitHub's own run records for `R-CMD-check.yaml` in this repo (the run ids above), and the
three review files beside this one.

Closed by: PR #58, merged 2026-11-23 at `0aa7748`
