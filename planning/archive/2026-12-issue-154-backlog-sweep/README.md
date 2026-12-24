## Outcome

The backlog pass of 2026-12-24 (#154): every issue open at the report is placed in `planning/backlog.md` again,
34 of 34. It added two moves and proposed no closure. Move 16 (#155, filed here) carries #126 and
#153, what the Wildlife Insights reader drops and corrects; move 17 is #151, the slow recovery tests
side by side, its own umbrella. Pull request #128 merged between the report and the build, so both
moves can start, and the pass says so in place of the waits the plan drafted. Learned: a report
drafted while pull requests are open goes stale in many places at once, and each correction reaches
some copies of a fact and misses others, which is what each review round found again.

## Measurement

- The R CMD check step took 38 to 67 minutes on the last thirteen runs that passed (2026-12-19 to 2026-12-24).
  The plan's first figure, 41 to 49, was the last four runs only, and its second, 39 to 65, the last eleven.
- The suite keeps 2.7 to 2.8 cores busy on the check's runner with no parallel running (100 minutes of
  processor time in 36 minutes on one run, 175 in 64 on another). Batch 21 now asks for the gain of more workers to be
  measured with each one's threads held to one before a worker count is chosen.
- The research check flags `research/records.md` on `main` for the first time (3,270 words); no issue
  was filed, and it is left for the next pass.

## Evidence

The processor times are in the logs of R-CMD-check runs 51506097315 and 51508909592, on the line for
`testthat.R`. The review is `review-round1.md` to `review-round3.md`, the last an enumeration of 86 claims.

Closed by: the pull request for branch 154-backlog-sweep-2026-12-24
