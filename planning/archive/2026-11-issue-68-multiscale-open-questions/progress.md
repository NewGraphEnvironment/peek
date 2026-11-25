# Progress — Backlog move 3: Multi-scale occupancy and the shared fit code (#68)

## Session 2026-11-25

- Plan-mode exploration — phases approved by user
- Created branch `68-backlog-move-3-multi-scale-occupancy-and` off origin/main
- Scaffolded PWF baseline from issue #68 with approved phases
- Next: parked 2026-11-25; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#68 from its parked PWF baseline. Repo ~/Projects/repo/peek, branch `68-backlog-move-3-multi-scale-occupancy-and`,
parked 2026-11-25 by `/planning-init peek#68 park`, branched from origin/main at d13a138.
Run these in order, and stop at the first that fails; each failure means what it says:

cd ~/Projects/repo/peek && git fetch -q origin
git worktree list | grep -F '[68-backlog-move-3-multi-scale-occupancy-and]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-68 68-backlog-move-3-multi-scale-occupancy-and and cd there
git checkout 68-backlog-move-3-multi-scale-occupancy-and   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md if present.
The gate decisions are settled: do not re-plan and do not re-ask them. The Plan-agent
review has not run: spawn it in the background as you start Phase 1 (planning.md
item 3), and fold its findings in when it lands.
One exception: anything task_plan.md lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
Where ~/Projects/repo/soul/skills/_shared/coordinator_lease.sh ledger holds a
`decisions:peek#68` note, its newest one dated 2026-11-25 UTC or later holds my answers
(a row's first column is epoch seconds: read it in UTC), joined by " | ": each is a
decision's number, its first words and my option. Record each under the decisions and do
not ask it. One whose words do not match its numbered decision is not an answer: ask that one.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Plan review, 2026-11-25

- Resumed from the parked baseline in the worktree that holds the branch; `origin/main` had not moved (`d13a138`); the ledger held no `decisions:peek#68` note.
- Read the plan against #68, #44, #40, #49, #50 and the code each phase names; ran three probes (`findings.md`, "Probes for the plan review").
- Completed: `review-plan.md` (the verdict on each finding) and the rewritten phases of `task_plan.md`, with the mechanism settled under "Decided in the plan review". No gate decision changed and no open decision raised.
- Next: Phase 1 (#44).

## Phase 1, 2026-11-25
- Completed: `check_terms()` in `R/utils.R`, called by both fits that take a formula; its test; the four mutation rows, 4 of 4 noticed by id.
- Commits: `803a1e9`
- Next: Phase 2.

## Phase 2, 2026-11-25
- Completed: the prototype (`findings.md`); the gate's rule met on 101 of 101 surveys, so the search ships: `design_search()`, `multiscale_keep()`, the coefficients and covariance carried back; tests first, red on `803a1e9` and green on the build; help for the fit, the check and occupancy; 17 of 17 mutation rows noticed by id.
- Found: occupancy stops short on an uncentred quadratic with every check passing (119 of 120 surveys). Held out of this pull request; an issue is owed.
- Commits: `8ddc681`
- Next: Phase 3.

## Phase 3, 2026-11-25
- Completed: the floor's rule and grid as code with their tests and rows; the samples script's grid, context line and full margin; the evidence run (the first launch failed at once on its workers' connection and was run again unchanged); the floor applied at 0.96, by the fallback, and `long_weak` made a hard case.
- Commits: `8429ed8` (the rule and the script), the commit after `61d8391` (the floor applied)
- Next: the rest of the code review, then the logged runs.

## Phase 4, 2026-11-25
- Completed: `data-raw/multiscale_shared.R`, its bundle tests and log README; its two refusals shown red by hand. The bundle is made with the logged runs.
- Commits: `a535dde`

## Phase 5, 2026-11-25 (in progress)
- Round 1, two reviewers: six fragile findings, fixed in `61d8391`.
- Round 2, one reviewer at `80ee742`: three fragile findings (a test asserting how far an ill-conditioned search stops short, which read the machine's matrix product; a test file's header; two sentences of a log README, one of them inside round 1's fix). Fixed in the next commit, with the class of the last enumerated: every sentence saying which run a bundle is from, 4 READMEs, of which three come due when the logged runs are made again.
- Round 3, one reviewer at `9339d6a`, asked for the mechanism: a sentence or an assertion made from the one case in hand and worded for every case, along an axis that case could not vary. It moved that axis at 31 places in the diff and beside it: 25 held, 6 did not (`review-round3.md`), and the six are fixed in the next commit. None was inside round 2's fixes. The review of the code ends on that enumeration; what is written after the long runs gets the second review.

## Phase 6, 2026-11-25
- Completed: ten logged runs side by side at `867fa09`, 41 minutes; every bundle rebuilt; the four other models and seven of multi-scale's eight designs identical in every number; the floor's answer unchanged; the shared-water bundle made; log READMEs and `research/public.md` brought up to date; the tables of `research/recovery.md` rewritten from the rows.
- Next: the mutation table (Phase 7) beside the article and research prose (Phase 8).

## Phase 8, 2026-11-25
- Completed: the article rewritten for the floor, the grid, `long_weak` and sites that share water, its new guards shown red on eight wrong bundles; `research/recovery.md`'s multi-scale prose and header; NEWS; the alignment check's 23 citations renumbered, and it passes; #85 and #86 filed.
- Left of this phase: the alignment check's planted cases, and what the mutation table's list asks of `research/recovery.md`.

## Phase 9, 2026-11-25 (in progress)
- `R CMD check` on a clone at `55aad49`: 0 errors, 0 warnings, 0 notes, 20 minutes 17 seconds beside the mutation table. `pkgdown::check_pkgdown()` clean. Lints by file, linter and line against `origin/main`: 8 on both, none new. The alignment check's planted cases: 104 of 104 as expected.
- Round 4, one reviewer at `55aad49`, on what was written after the long runs: 12 findings, 4 of them wrong statements (three bare line references in the alignment file's prose, missed by the renumbering because the check does not hold prose; `long_weak`'s site detection typed as 0.836 where it is 0.837; a caption saying DNA is in 60% of samples at a site that holds the species, untrue where DNA is carried in; "within 8.8e-9" where the fit is also up to 3.6e-7 above). The rest: sentences whose guard held less than they said, bounds rounded the wrong way, a header that said one cell changed, a lost antecedent. Fixed in the next commit, the article's five new guards shown red.
- Round 5, one reviewer at `87242be`, on the fixes of rounds 3 and 4, with a claim-by-evidence list of 207 rows for the new prose (203 held). No bug; eight fragile points, five of them inside those fixes: the shared-water script's guard read one of the places its carried draw acts (two more faults planted by the reviewer ran to the end); the correlation's allowance used a formula for normal data; a sentence on what the margin left out was wrong the other way round; a guard said "every number" and read some; two guards held by about one Monte Carlo error. Fixed in the next commit: the guard now reads all six classes of site and is shown red on five planted faults, one for each place the draw acts. The script changed, so its bundle is made again.
- Six reviewer agents in all on this branch, one over the usual bound of about five: the fifth round was added because the fourth found twelve problems in new prose.

## Phase 7, 2026-11-25
- Completed: the whole mutation table at `34ba4bb`, 584 of 584 noticed in 1 hour 31 minutes; 452 of 468 tests red; the one test of this branch's left green given two rows, both noticed by id at `737ed6e`.
- Round 5's fixes: the shared-water script's guard on its whole draw, the bundle made again at `f619971` with every earlier number as it was.

## Phase 9, closed 2026-11-25
- The whole suite on a clone at `fea3b89`: 468 tests, 4,286 expectations, 0 failed, 0 errors, 1 skipped (the comparison with `goccu()` at 23 samples, skipped on `main` too), in 18 minutes.
- The review's verdict: five rounds, ended on an enumeration (`review-verdict.md`).
- Archived; the pull request follows. The merge is the owner's.
- The pull request is #87. Review copy: https://claude.ai/artifact/Frx7QPmpLgVDLYcqhTvg5G (vignettes/multiscale.Rmd, login third@m4); it replaces https://claude.ai/artifact/PshhME71p16TgDR1BXu8to, recorded in #11's archive with no login named, which this login cannot read.
