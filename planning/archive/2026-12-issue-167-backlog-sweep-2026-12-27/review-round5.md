# Review round 5: every sentence round 4's fixes wrote (#167)

Read on 2026-12-29 at `5e2fc55`, with `origin/main` at `9d79bf0`. No call to GitHub.

## Checklist read

- code-check.md: in full text "A fix lands in one of two callers that share a harness", "A guard's scope, escape hatches, and remedies" and "One fact derived twice" (table rows skipped); the other headings by the index only.
- code-check-python.md, code-check-r.md, code-check-shell.md, code-check-spatial.md: by the index only, as `CLAUDE.md` carries it (it leaves out the rules no review has applied).
- The checklist reading was limited to these by this round's brief. Round 4's fix diff was read in full; the whole branch diff was not read again. The changed files and their sources were read from file and from git.

## Findings

- **[severity: fragile]** planning/active/progress.md:118 — "the round read saved copies and the live re-read followed it" records a re-read that had not been made when it was committed. The sweep's record in this tree's git directory (`backlog_base`, whose `since:` line is the time of the last re-read with no failed read) still says `2026-12-29T16:52:04Z`, which is before round 3. The sentence was committed at 17:06Z, and the record was unchanged at 17:08Z. `task_plan.md` asks for that re-read before each review round, so a session that archives or pushes from this entry would take rounds 4 and 5 as resting on a live read of the issues and claims. Remedy: run the re-read, then keep the sentence with its time; until then write that it is still owed.
  - **Rule:** none

## False as written, and nothing acts on it

- planning/active/findings.md:18 — the list of what changed since `4198f48`, which round 4's fix extended, is still short of one group. `git diff --name-only 4198f48 89a39d5` also holds `planning/backlog.md` and the ten files of the last pass's archive directory, which are the last pass's own pull request #165 and not #160's. Everything else in the diff is covered, and "Nothing under `R/` or `vignettes/`", which the plan rests on, holds. Remedy: add "and the last pass's own planning files (pull request #165)". It is one sentence and needs no round of its own.

## Every sentence, with its verdict

| ids | source read | verdict |
|---|---|---|
| 1. planning/backlog.md, batch 26's Order row, clause cut | the row in its table; word counts of `research/*.md`, both files over 3,000 | held |
| 2. planning/active/backlog_edits.py, the same row | the script's output, below | held |
| 3. planning/backlog.md, batch 26's section (neighbour) | read whole; it rests on nothing in the cut clause, which is left in no other place | held |
| 4. findings.md, "What changed since the last pass's `4198f48`" | `git diff --name-only 4198f48 89a39d5`, and the log of each path | false, above |
| 5. findings.md, "Nothing under `R/` or `vignettes/`" (neighbour) | the same diff over the two paths: empty | held |
| 6. progress.md, the pass written from the script, every frozen issue placed (neighbour) | the 26 numbers against the members lines and the singles: only #9 (the track) and #167 (this pass) are in neither, as the plan says | held |
| 7. progress.md, no section per move; moves 18 and 19 held; only move 20 would have had one | the sweep's rule (a held move gets no section; a move that edits its own place in a file gets none); the claims in the record; the Touches lines. Move 21 names neither of the two files that take added lines | held |
| 8. progress.md, `NEWS.md` and the log directory's README take each move's lines in one place, so each merge puts the next in conflict | the Touches lines and both branches' plans; `NEWS.md` opens at `# peek 0.9.0`; the README's latest additions are each at its end; two such additions tried with `git merge-file` conflict in both files, and in `NEWS.md` also after a release | held |
| 9. progress.md, rounds 1 to 3, two findings each, all fixed (neighbour) | review-round1.md to review-round3.md; `git show` of `dba46d0`, `f0645a1`, `4d51dff` | held |
| 10. progress.md, the first: another repo's issue had closed since the park | review-round1.md; the first-user repo's issue closed 2026-12-28 | held |
| 11. progress.md, the second: #97's line and #65's open choice | review-round2.md; the other issue closed 2026-12-24 | held |
| 12. progress.md, the third: batch 26, and the sentence round 2 reworded, cut, with #29's order | review-round3.md; the diffs of task_plan.md in `f0645a1` and `4d51dff` | held |
| 13. progress.md, a defect inside a fix, so round 4 is an enumeration | the same | held |
| 14. progress.md, round 4: 372 sentences, two halves, six false | review-round4.md (140 ids, 2 false) and review-round4b.md (232 ids, 4 false) | held |
| 15. progress.md, four in the planning files, batch 26's reason, #170's opening | the same two files; `git show 5e2fc55`. One of the four corrections is the list of id 4. #170's body is judged by the text to be written | held |
| 16. progress.md, the hourly limit, the saved copies, the live re-read | the sweep's record and its time; the commit's time | false in its last clause, the finding; the limit itself not re-read |
| 17. task_plan.md, "#99 and #137 leave the singles" (neighbour) | the members line of batch 25; no single's line for either | held |
| 18. task_plan.md, #99's clause on a public page, and the issue standing since 2026-11-27 | `vignettes/removal.Rmd:527`; the saved issue, last changed 2026-11-27T00:03Z | held |
| 19. task_plan.md, the owner's go of 2026-11-27 had #99 as a single (neighbour) | `planning/backlog.md` at the commits of that day | held |
| 20. task_plan.md, "Batches 24 and 25 say the order, and the line of #65 says its own" | batch 24 names #38, #56, #80, #81, #83, #107 and #139, batch 25 names #29; the line of #65 says it follows move 20 | held |
| 21. task_plan.md, #27, #28 and #104 add to `research/records.md` (neighbour) | batch 26's text, which says the same of other branches | held |
| 22. task_plan.md and #170, "If we do it" (neighbour) | #145, #166, #99, #137 | held |
| 23. task_plan.md, "If we never do", with #145's condition | #145's body; `R/pk_fit_occupancy.R`; a survey of 60 sites with two left out: 58 values, in step with `states$site$site` and out of step by row number | held |
| 24. #170's text to be written, the same sentence | equal to task_plan.md's copy, line breaks aside; it also holds the text of batches 24 and 25 as the file has it | held |

The script: `backlog_edits.py` on a copy of `origin/main`'s `planning/backlog.md`, with the stand-in replaced by #170, equals `planning/backlog.md` byte for byte; a second run refuses with exit 1.

24 ids: 22 held, 2 false, 0 no claim, 0 not re-read (id 16 in its first half only); the sum is 24.
