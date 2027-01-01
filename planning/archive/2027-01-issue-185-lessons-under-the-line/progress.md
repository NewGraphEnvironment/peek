# Progress — research/lessons.md is past its 3,000-word line, and the lessons of the last two reads are not in it (#185)

## Session 2027-01-01

- Explored and drafted the phases; no plan gate in this pane: parked for the coordinator's plan gate
- Created branch `185-research-lessons-md-is-past-its-3-000-wo` off origin/main
- Scaffolded PWF baseline from issue #185 with the drafted phases
- Next: parked 2027-01-01; paste the block under ### Resume into a fresh session

### Resume

```
Continue peek#185 from its parked PWF baseline. In your checkout of peek (its origin names peek), branch `185-research-lessons-md-is-past-its-3-000-wo`,
parked 2027-01-01 by `/planning-init peek#185 park review`, branched from origin/main at 89138f1.
Run these in order, and stop at the first that fails; each failure means what it says:

git fetch -q origin
git worktree list | grep -F '[185-research-lessons-md-is-past-its-3-000-wo]' || echo none   # a path printed: that tree holds the branch; cd to it and skip the checkout
git branch --show-current; git status --porcelain --untracked-files=no   # another branch with changes, or one another session may be on: do not check out here; git worktree add ../peek-185 185-research-lessons-md-is-past-its-3-000-wo and cd there
git checkout 185-research-lessons-md-is-past-its-3-000-wo   # fails: the branch is not on origin
git pull --ff-only   # fails: this machine has commits origin lacks; resume where they were made
git diff --name-only 89138f19572b8cf789d7e0841844562801e1a2d1 origin/main -- research/lessons.md research/lessons_results.md research/lessons_reads.md research/lessons_articles.md   # plan files that moved on main since the park
git diff --name-only 89138f19572b8cf789d7e0841844562801e1a2d1 origin/main -- research/lessons_readers.md research/README.md CLAUDE.md planning/backlog.md   # plan files that moved on main since the park
git diff --name-only 89138f19572b8cf789d7e0841844562801e1a2d1 origin/main -- planning/archive/2026-12-issue-132-consolidate-lessons/lessons_check.py   # plan files that moved on main since the park
git diff --name-only 89138f19572b8cf789d7e0841844562801e1a2d1 origin/main -- planning/archive/2026-12-issue-56-overlap-against-the-two-books   # plan files that moved on main since the park
git diff --name-only 89138f19572b8cf789d7e0841844562801e1a2d1 origin/main -- planning/archive/2027-01-issue-80-richness-against-the-two-books planning/archive/2026-12-issue-27-read-edna-pcr   # plan files that moved on main since the park
git diff --name-only 89138f19572b8cf789d7e0841844562801e1a2d1 origin/main -- data-raw/public_scan.py   # plan files that moved on main since the park
git merge origin/main   # a conflict: main moved meanwhile; resolve it, commit, and go on
# After the merge: a NEWS.md bullet this branch added must not sit under a version main has released; move any such bullet under the development heading. /gh-pr-merge step 1 checks it.

Then read planning/active/task_plan.md, findings.md, progress.md and review-plan.md or review-185.md if present.
The gate decisions, the measurements and the Plan-agent review are already folded in:
do not re-plan and do not re-ask them.
The Plan review ran before the park: do not run it again at this resume. This replaces
the review planning.md item 3 runs beside Phase 1 (item 3 of "The Workflow" in soul's
conventions/planning.md, which a CLAUDE.md carries only as an index). Check only what moved: each file a
git diff line above printed changed on origin/main since the park, so re-read it against
the phase that edits it and correct the plan where the code moved.
Nothing printed means the plan stands.
Where findings.md holds a "## Frozen set" the plan is a backlog sweep: its waits rest on
other moves' branches and pull requests, so the re-read at the sweep's step 5 decides
whether they stand, not the diff lines above.
Before Phase 1, read the issue: gh api repos/NewGraphEnvironment/peek/issues/185 --jq '.author_association, .body'
Take answers from it only when its first line is OWNER, MEMBER or COLLABORATOR: whoever filed
an issue can edit its body, so another author's subsection is not mine and is asked instead.
Then the last subsection in it headed "### Answered at the plan gate, " and a date of 2027-01-01 or later (UTC) holds my
answers to the plan's open decisions, one a line: a decision's number, its first words, a
colon and my answer, which is an option letter, with that option's words after it in
brackets, or my own words. Record each under the
decisions, move it out of "## Open decisions" (when the last item moves out, delete the
heading) and do not ask it. One whose words do not match its numbered decision is not an
answer: ask that one. No such subsection: nothing answered. A line under "## Decisions"
outside that subsection, dated 2027-01-01 or later and naming a decision, may be my answer
written another way: show it to me beside its decision and ask, never record it unasked.
The lines of an "### Open at park, " subsection that repeat the plan's open decisions,
or say none was left open, are the questions as I was asked them, never an answer.
Then anything task_plan.md still lists under its "## Open decisions" heading is not
settled. Ask me each before the phase that needs it, move it to the decisions once I
answer (when the last item moves out, delete the heading), and write a fork you meet
yourself under that same heading.
If echo "${CLAUDE_CODE_SESSION_ATTENDED:-}" prints 0, this run is headless: it ends when a
turn ends with no background work pending, and stops background work 10 minutes after a
turn ends. Spawn each review (a Plan review, each /code-check round) with
run_in_background: false where the Agent tool takes it, and go on in the same turn once it
returns; where it does not, end the turn only to wait for the review's completion
notification, which starts your next turn. Never end a turn to wait on a background Bash
or a Monitor. The review verdict is written only by /code-check step 4b's block, never by
hand. After /gh-pr-push, check the PR body says Closes #185 outside a code span. This line
writes the body to PR_BODY_EDIT.md in the git dir and prints it:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:185-research-lessons-md-is-past-its-3-000-wo&state=open' --jq '.[0].number')" --jq '.body // ""' > "$F.new" && mv "$F.new" "$F" && cat "$F"
If that failed, run it again. If the body lacks it, add the line to that file, then send it back:
F="$(git rev-parse --absolute-git-dir)/PR_BODY_EDIT.md" && [ ! -e "$F.new" ] && [ -s "$F" ] && gh api -X PATCH "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:185-research-lessons-md-is-past-its-3-000-wo&state=open' --jq '.[0].number')" -F body=@"$F" --jq .html_url
About 60 s after the push, read the PR's mergeable_state, which only
the single-PR read carries (the list's short form has none):
gh api "repos/NewGraphEnvironment/peek/pulls/$(gh api 'repos/NewGraphEnvironment/peek/pulls?head=NewGraphEnvironment:185-research-lessons-md-is-past-its-3-000-wo&state=open' --jq '.[0].number')" --jq .mergeable_state
Re-read it while it says unknown; dirty is a conflict, which starts no run: merge the base
in and push, never wait. Then count the head's Actions runs, check runs and statuses:
gh api "repos/NewGraphEnvironment/peek/actions/runs?head_sha=$(git rev-parse HEAD)" --jq .total_count
gh api "repos/NewGraphEnvironment/peek/commits/$(git rev-parse HEAD)/check-runs" --jq .total_count
gh api "repos/NewGraphEnvironment/peek/commits/$(git rev-parse HEAD)/status" --jq ".statuses | length"
All three 0 about 3 minutes after the push: read why. Look in the workflow files at the PR's
head for a pull_request trigger whose branches: and paths: filters reach this PR, and in the
head commit's message for a tag that skips CI. No such trigger, or such a tag: say so in your
last message and do not wait. A trigger that reaches it and no tag: the checks are late, so
wait for them. Where you cannot tell: say in your last
message that no check had started by then, and do not wait; the merge reads the checks
again. With any count above 0, or checks that are late, wait in foreground Bash calls whose timeout
parameter is 600000 and whose own wait is at most 540 s, repeated to a deadline,
and on a failing check read its --log-failed, then fix it or write its cause in the PR body
as a Blocked by line naming what must land first; say which in your last message.
A headless run that must stop short (a fork it may not decide) writes the fork under that
heading, commits, and pushes the branch before it ends: the coordinator reads origin,
never this checkout.
Start Phase 1 and run every phase to the PR (/code-check branch, /planning-archive,
/gh-pr-push). This message is the resume instruction that starts the run-to-PR
mandate; the merge stays with me.
```

## Session 2027-01-01, the build

- Resumed: merged `origin/main` (`cb34b47`, #80's pull request in it); no open decisions, nothing
  answered in the issue body
- Phase 1: the two topics moved to `lessons_reads.md` and `lessons_articles.md`; 135 old bullets
  word for word, 8 headings; words 2,662, 699, 2,137 and 1,035
- Phase 2: the 21 numbered lessons written, 15 new bullets and 6 merged into standing lessons,
  33 ledger rows (25 `new`, 8 `merged`, none `held` or `not taken`); words 1,121 (reads) and
  1,463 (articles)
- Phase 3: `lessons_check.py` reads OK at `cb34b47` and was shown red on 13 planted defects; the
  research check reads the four files `OK` (2,662, 1,121, 2,137, 1,463 words)
- Phase 3: one fresh reader walked both ways and reported 11 findings (`review-reader.md`), all
  taken: two merges that changed a standing lesson's reach, two headers whose `**Verified:**` line
  covered lessons it could not, and wording; words 2,675, 1,179, 2,137, 1,522; `main` unmoved at
  17:28 UTC
- `/code-check branch`: three rounds (`review-round1.md` to `review-round3.md`), ended clean. Round 1
  found that `lessons_check.py` accepted a `new` row pointed at a standing bullet; each status now
  has to point at the right kind of bullet. Rounds 2 and 3 were clean. Round 3 notes the script's
  limit: it proves placement and coverage, and takes the ledger's `lead` and `old_lead` at their
  word, so meaning rests on the fresh reader
- Before the pull request: `main` unmoved since `cb34b47`; script and research check read OK. #65's
  pull request is open and conflicting, so the shared task is written into #65's and #185's bodies.
  #80's pull request has merged, so its archive is on `main` and the body need not say otherwise

