# Code check, round 3: `.github/workflows/R-CMD-check.yaml` (branch `r-cmd-check-timeout-90`, staged)

Measured 2026-11-23T03:19Z against all 79 runs of this workflow (its whole history), the step
times of each, and the logs of 55 of them (every run whose package tree another run shares,
plus the slow-setup runs and the cancelled one). Working files are in
`/private/tmp/claude-501/-Users-airvine-Projects-repo-peek-23/111fac9a-e85e-4beb-9066-401904cd442f/scratchpad/cc60/r3/`
(`rows.json` step times, `info.json` runner image, apt mirror and test timing per log,
`steps.py` and `pools.py` the two scripts). Nothing in the checkout was edited.

## Checklist read

- `CHECKLIST_INDEX.txt`: in full (1,074 lines).
- `code-check-python.md`: in full (9 rules; none applies, the diff has no Python).
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), plus
  "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1" and "Documentation
  Staleness". 22 headings not read (12 other stand-alone rules, 6 Security, 4 Spreadsheets and
  PDFs).
- `code-check-shell.md`: "An Actions `run:` step with no `shell:` has no `pipefail`". 72
  headings not read.
- `code-check-r.md`: none of 130 (the diff has no R).
- `code-check-spatial.md`: none of 96 (the diff has nothing spatial).

## The mechanism behind round 2's finding

**The limit and the sentence beside it are sized from whichever runs the last look happened to
include, and the edges of that sample are written as the edges of what a job can do.** Each
look took its sample from the step before it, not from the run history.

- Before round 2 the sample was the two runs that finished, which are the runs the 45-minute
  limit let finish. The limit (60) was their maximum plus a margin, and the remedy ("a test to
  shorten") named the one cause those two runs could show.
- The fix under review replaces that sample with round 2's review file. Its quantities ("1.2
  to 1.7", "14 to 18", three run ids) are that file's table and that file's list, carried
  over. Where the review rounded, sampled or missed a run, the comment does too.
- The two lists that agree: the comment's three slow-setup runs are round 2's three, and both
  omit the same fourth run, which sits inside the 60 runs round 2 said it read. They agree
  because one was copied from the other.

Checklist headings it falls under: code-check.md "A fixture that cannot reach the failure
mode" (a threshold checked against the sample at hand, not the least favourable member,
computed) and code-check.md "A guard's scope, escape hatches, and remedies" (a reviewer's
wording adopted without being executed; a remedy not run for every input it names).

### Every place it reaches in this diff

| # | text in the diff | sample it rests on | verdict against the runs |
|---|---|---|---|
| 1 | `timeout-minutes: 90` | the owner's choice from round 2's numbers | Holds what the comment says it holds (row 7). Not a finding. |
| 2 | "took 35 and 42 minutes on two runners started together, then passed 43 with the tests still running" | the three runs of today's suite | Holds: check steps of 34.65 and 42.05 min (45091422536, 45091355239, created 41 s apart, same package tree), and 43.28 min at the cancel (45095073989; annotation "exceeded the maximum execution time of 45m0s"; the log's last line is `Running 'testthat.R'` with no timing). The third run's length is unknown and the comment does not claim it. |
| 3 | "the same code 1.2 to 1.7 times slower on one runner than another" | round 2's five pairs | Upper end understated: finding 2. |
| 4 | "(about an hour of check step from the 35-minute one)" | 34.65 min taken as the fast end | Holds: 34.65 x 1.7 = 58.9 min, and 34.65 x 14.23 / 8.02 (the widest ratio on record) = 61.5 min. The base is the right one, on evidence the comment does not use: that run was on the runner image (`20261116.133.1`, apt mirror `us-east-2.ec2`) that gave the fastest run in 6 of the 7 other same-code groups it appears in (in the seventh it took 1.16 times the standard image's run). |
| 5 | "R's setup taking 14 to 18 minutes where it usually takes 2" | round 2's three runs | The range holds for all four slow runs (14.0, 15.7, 17.9, 18.1 min of `setup-r` plus `setup-r-dependencies`). "Usually 2" is generous: the median is 1.3 min and 64 of 74 finished runs are at or under 2.0. 18 is the largest seen, not a bound: each slow run is an Ubuntu apt mirror crawling or retrying (114 kB/s in 44745017582, `Ign:` retries for 16 minutes in 44663987065), on both mirrors. |
| 6 | "(runs 44381315634, 44745017582 and 44666207778)" | round 2's list | Three of four: finding 2. |
| 7 | "90 covers the two things this repo's runs have shown, together" | rows 3 to 6 | **Holds, by about 10 minutes.** See "Does 90 hold it" below. |
| 8 | "is read by its step times ... a slow setup, a slow runner and a suite grown too long end in one annotation" | the three causes seen so far | The annotation claim holds. The remedy separates one of the three: finding 1. |
| 9 | "The shared workflow's 45 minutes is this suite's own length" | the three runs | Holds: jobs of 36.8 and 44.5 min and one over 45; the shared workflow's default is 45. |
| 10 | "1,000 simulated surveys a design" | the test files | Holds: `reps = 1000` in each of the four `test-recovery-<model>.R`. |

### Does 90 hold what the sentence says

Yes, on today's suite.

- **By the comment's own base:** 34.65 min x 14.23 / 8.02 (the widest same-code ratio on
  record, 1.77) = 61.5 min of check step, plus 18.3 min for everything outside the check step in the slowest
  setup on record, is a 79.8-minute job. 10.2 minutes to spare. With the comment's rounded
  numbers, 60 + 18 = 78.
- **By a less favourable base the runs also allow:** the widest ratio between two runners on
  the standard image alone is 1.63 (24.37 against 14.95 min, runs 44666921866 and
  44667023268, created 54 s apart on one package tree). Applied to the 42.05-minute run,
  which was on that image, it gives 68.5 + 18.3 = 86.8 minutes. 3.2 minutes to spare. Whether
  the 42-minute runner was a fast or a slow one of its kind the runs cannot say: its 1.21 over
  the fast image's run sits between the two clusters seen before (0.86 to 1.15, and 1.37 to
  1.77).
- **The two things have happened in one job once**, in the run the comment's list omits:
  44663987065 spent 17.9 min in setup and then 14.27 min in the check step, where the same
  package tree took 8.98 min on another runner 20 minutes earlier (44661646231), a ratio of
  1.59. The comment's three cited runs do not show it: 44381315634 was the fastest of its group,
  44745017582 ran its 1,403 tests in 551 s, where the nine runs with that count span 441 s
  to 13 minutes, and 44666207778 has no same-code sibling.
- **What it stops holding at.** "Together" reaches 90 when the fast-runner check step is 40.4
  min, 5.7 more than today; a slow runner alone reaches it at 49.4 min, 14.8 more than today.
  The last three models added about 10, 0.5 and 15 minutes to the fast-runner check step
  (8.0 to 9.0 min at 1,341 to 1,403 tests; 18.4 to 19.0 at 2,315; 19.4 at 2,596; 34.65 at
  3,138), and `CLAUDE.md` names one more to come. The comment gives its base ("the 35-minute
  one") and its last sentence says what to do on a timeout, so this is the sentence's stated
  premise moving, not an error in it.
- **Not shown by any run:** the slow end of today's suite. The ratios were measured on suites
  of 6 to 27 minutes, and today's own pair gives 1.21.

## Findings

- **[severity: fragile]** `.github/workflows/R-CMD-check.yaml:31-32` — "A job that times out at
  90 is read by its step times" names three causes and step times separate one of them. A slow
  setup shows in the `setup-r` and `setup-r-dependencies` steps. A slow runner and a suite
  grown too long both show as a long check step and nothing else, and so does a test that
  hangs, which the list does not name. This is round 2's finding one step over: there one
  annotation was read as one cause, here one observation is offered to tell three apart.
  - **Run on the one timeout on record** (45095073989): the step times read 1.6 min of setup
    and 43.3 min of check step, cancelled. That rules out setup and says nothing more. What
    told runner from suite, in the comment's own first sentence, was the two pull-request runs
    of the same code (34.6 and 42.0 min).
  - **The job's own log cannot stand in.** R CMD check prints the tests' `[cpu/elapsed]` time
    only when they finish, so a timed-out job's log ends at `Running 'testthat.R'`. What a
    timed-out job does carry is its runner image version and its apt mirror, at the head of
    the log.
  - **Why it matters:** a reader who follows the sentence after a slow-runner timeout sees a
    long check step and shortens a test or raises the limit, which is the outcome round 2's
    finding was raised to prevent.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** `.github/workflows/R-CMD-check.yaml:28-31` — two of the comment's
  citations do not match the runs they cite. Neither changes whether 90 holds; both are the
  review file's numbers carried over without being re-derived.
  - **"(runs 44381315634, 44745017582 and 44666207778)" omits a fourth slow setup.**
    44663987065 (2026-11-20T02:53Z, pull request) took 16.6 min in `setup-r` and 1.25 in
    `setup-r-dependencies`, 17.9 min together, inside the stated range and with the longest
    `setup-r` step of the four. It is 4 of 79 runs, not 3 of 60. It is also the one run where
    a slow setup and a slow runner fell in the same job, which is the case the sentence sizes
    90 for.
  - **"1.2 to 1.7" understates the measured top.** The widest same-code ratio is 14.23 / 8.02
    = 1.77 (44381355847 against 44381315634, created 12 s apart, 1,341 tests passed in both),
    which is 1.8 to one decimal. 44381315634 is a run the same comment cites for its setup.
    The low end is also not a floor: 9 of the 18 same-code groups have a ratio under 1.25,
    down to 1.05.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "One fact derived twice"

No other issue found.

## Checked and held

- **The input reaches the job's limit.** `flows/.github/workflows/r-cmd-check.yaml` at `v1`
  (e2f6fd3) declares `timeout-minutes` as `type: number`, `default: 45`, and the job reads
  `timeout-minutes: ${{ inputs.timeout-minutes }}`. The cancelled job's annotation, "45m0s",
  shows that value is the job's limit.
- **GitHub's limits.** A job on a GitHub-hosted runner may run 6 hours (docs.github.com,
  Actions limits, fetched this round), so 90 is the binding limit. The limit counts from the
  job's start on a runner, so setup time is inside it. A job that calls a reusable workflow
  takes no `timeout-minutes` of its own (GitHub's workflow syntax, from memory, not fetched
  this round), so `with:` is the place for it, as the file's header says.
- **The file parses.** The staged file is byte-identical to the working tree's, reads as
  `jobs$"R-CMD-check"$with$"timeout-minutes"` integer 90 in R's `yaml`, has no line over 100
  characters, and `git diff --cached --check` is clean.
- **The concurrency group is untouched** (`check-<repo>-true`, `cancel-in-progress: true` for
  a push), as accepted. The window in which a second push to main cancels a running check is
  now up to 90 minutes.
- **No private repo or host is named.** The comment names `peek#13` and three of this repo's
  run ids.
- **Nothing else assumes 45 or 60 minutes.** The only other mention is a review file under
  `planning/archive/`, which is history. `pkgdown.yaml` passes no timeout.
- **Outside the staged diff:** `planning/archive/2026-11-issue-13-activity-overlap/README.md`
  is modified and unstaged. It rides into this commit only on `git add -A`.

## The same-code record (check step, minutes)

Runs grouped by an identical package tree (`R`, `tests`, `vignettes`, `inst`, `man`,
`DESCRIPTION`, `NAMESPACE` and the root files `R CMD build` ships), which is a wider question
than round 2's pairs started within a minute. Groups with a ratio of 1.3 or more:

| runs | check step | ratio | runner images |
|---|---|---|---|
| 44381315634 / 44585867681 / 44381269150 / 44381355847 | 8.02 / 13.53 / 13.73 / 14.23 | 1.77 | fast image against standard |
| 44667023268 / 44666921866 | 14.95 / 24.37 | 1.63 | both standard |
| 44410154425 / 44414357297 / 44410106345 | 16.35 / 22.32 / 26.45 | 1.62 | all standard |
| 44661646231 / 44646010192 / 44667818951 / 44663987065 | 8.98 / 9.78 / 13.55 / 14.27 | 1.59 | all standard |
| 43880966814 ... 43939441447 (6 runs) | 6.60 to 10.42 | 1.58 | all standard |
| 44014452869 ... 44003326688 (4 runs) | 7.73 to 12.13 | 1.57 | all standard |
| 44988868902 / 44994332045 / 44988908073 | 19.43 / 20.63 / 27.38 | 1.41 | fast, standard, standard |
| 43981329536 ... 43971258697 (4 runs) | 6.38 to 8.82 | 1.38 | three fast, one standard |
| 44392258628 / 44392447258 | 7.40 / 10.17 | 1.37 | both standard |
| 45091422536 / 45091355239 (today's suite) | 34.65 / 42.05 | 1.21 | fast, standard |

"Fast image" is runner image `…127.1` or `…133.1` with apt mirror `us-east-2.ec2`; "standard"
is `…370.1` or `…376.1` with `azure.archive.ubuntu.com`. A pull-request run tests the merge
with its base, so a group that spans hours assumes the base's package tree did not move; the
main-push run in each such group has the same tree.

The four slow setups, for row 5:

| run | created (UTC) | `setup-r` | `setup-r-dependencies` | check step | job |
|---|---|---|---|---|---|
| 44381315634 | 2026-11-18T19:30 | 11.3 | 4.4 | 8.0 | 24.0 |
| 44663987065 | 2026-11-20T02:53 | 16.6 | 1.25 | 14.3 | 32.3 |
| 44666207778 | 2026-11-20T03:13 | 9.65 | 4.4 | 17.65 | 31.9 |
| 44745017582 | 2026-11-20T13:31 | 11.5 | 6.6 | 10.2 | 28.5 |
