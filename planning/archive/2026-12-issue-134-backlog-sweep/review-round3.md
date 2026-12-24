# Code-check round 3, branch review (#134)

## Checklist read

- code-check-python.md: in full (the diff holds no Python).
- code-check.md: the prose of every H3 under `## Mechanisms`, with table rows and evidence blocks skipped. I read "One fact derived twice" and "A guard's scope, escape hatches, and remedies" (its paragraph on terminating by enumerating claims) closely. The H3s under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" were not read (about 30).
- code-check-shell.md: no heading read; about 110 not read. The diff holds no shell, sed, git or `gh` code. The resume block's commands are a template, not run by anything in the repo.
- code-check-r.md: no heading read (no R code in the diff); about 130 not read.
- code-check-spatial.md: no heading read (no spatial code); about 100 not read.

## The mechanism behind rounds 1 and 2

Both earlier findings were a summary that was trusted after its source had changed, or after it had moved somewhere else, without being re-derived where it now sits:

- Round 1's home path: the coordinator's resume text was copied verbatim from a private venue into a public file.
- Round 1's "edits three": a count was taken while batch 19's Touches list was one file shorter. It was then written in two places (`planning/backlog.md` and #140's body) and never re-derived from the list it summarises.

A count written in prose has an unstated population. The round-1 fix re-derived move 13's count from batch 19's R files alone, so the word "files" in that sentence now carries a narrower population than the file list beside it. In the same paragraph, the sentence about PR #128 counts every kind of file.

## Every place the mechanism reaches in this branch's added text, checked

Counts and member lists in the added text of `planning/backlog.md` and #140's body, each re-derived from its source:

- Verified paragraph, "32 open issues", frozen at the report: OK. findings.md's frozen set has 32 entries, and round 1 re-counted the categories.
- Verified paragraph, "the two open issue bodies this file placed nowhere (#135, #132)": OK. The previous pass's paragraph leaves #132 for this pass, and #135 was filed 2026-12-17T16:09Z.
- Verified paragraph, batch 19's six R files, four of them in `recovery_sources_none` and two in `records_steps`: OK. These are the six R files of batch 19's Touches, and `R/records-columns.R:75` and `R/recovery.R:300` split them that way.
- Verified paragraph, "#137 and #139, filed since the report": OK. They were filed at 17:48Z and 18:57Z, and the parked baseline `f804f11` was committed at 17:06Z.
- Verified paragraph, `research_check.sh`'s five flagged files and their word counts: OK. I ran the script in a detached worktree at `71545b9`, and it printed exactly 24071, 6681, 4838, 3221 and 3080, with FLAG words on those five only.
- Verified paragraph, "#135's body has since named ... each in a file batch 19 already touches": OK. `text_order()` is at `R/pk_history_times.R:289`, `history_short()` at `R/pk_history_build.R:306`, the place key at `R/pk_history_times.R:133-134`, and `records_unit_key()` at `R/records-columns.R:52`. All four files are in batch 19's Touches.
- Moves row 13's "waits on 12, 15", and row 15's "(1 issue)" and "waits on 12": OK. `backlog_moves.sh next` gives `/planning-init #140`.
- Order row 19, "edits three of the steps": OK. Move 13's steps are `pk_history_build()`, `pk_effort_tally()` and `pk_history_units()`, as accepted.
- Batch 19's functions named as pasting text (`key()`, `history_short()`, the day key, `units_label()`, the place key, `pk_records_check()`'s `pair` and `visit`): OK. They are at `R/pk_history_build.R:220,310`, `R/pk_effort_tally.R:80`, `R/pk_history_units.R:154`, `R/pk_history_times.R:133` and `R/pk_records_check.R:124,128`.
- Batch 19, "Pull request #128, open, edits `R/pk_history_times.R`, its test, `data-raw/recovery_mutate.R` and `NEWS.md`": OK. Those are exactly the four of batch 19's 13 files in PR #128's file list.
- Batch 19 and #140's body, "move 12 ..., which edited three of the same files, and before move 13, which edits four": **wrong**. See the finding below.
- Singles, #132 "after the open pull requests that add to it (#128, #136)": OK. Both PRs' file lists include `research/lessons.md`, and both are open.
- Closed and transferred, #118 and #129 by PR #138: OK. Both closed when PR #138 merged at 2026-12-18T04:05:49Z.
- Public text: I scanned the branch's added lines, `review-round2.md` (untracked, to be committed) and #140's body. I used the eight kinds of the scan's terms, rebuilt outside the repo, plus a `github.com/<owner>/<name>` and `<name>#N` check for each of the owner's private repos, and a path and host pattern. Nothing was found. The same patterns run on round 2's saved copy of the old progress.md flag its two lines (kind: login), so the scan can find them.

## Findings

- **[severity: fragile]** planning/backlog.md:408-409 (batch 19's last sentences), and the same sentence near the top of #140's body: "After move 12 (merged in pull request #138), which edited three of the same files, and before move 13, which edits four." Both counts are of R files only, but the sentence says "files" and sits beside a Touches list of 13 files of every kind. Counted against that list, PR #138 edited eight of batch 19's files: three R files, `tests/testthat/test-pk_history_build.R`, `test-pk_effort_tally.R`, `test-pk_history_times.R`, `data-raw/recovery_mutate.R` and `NEWS.md`. Move 13's Touches shares nine: four R files, three tests, `data-raw/recovery_mutate.R` and `NEWS.md`. `backlog_moves.sh lanes` prints `CLASH 13 15` with those nine. In the next sentence, on line 409, the one about PR #128 counts tests, `data-raw/recovery_mutate.R` and `NEWS.md` as files. So one paragraph uses two populations under one word, and a reader of #140 who compares "four" with PR #128's four would read move 13's overlap as no larger than #128's. Move 15's plan reads this sentence to decide what move 13 must merge after it. It would not expect move 13 to collide on the shared tests, the mutation table or NEWS, and those are where a test-and-mutation chain's rows land. This is the round-1 count re-derived from a narrower population, not a new instance. Say "three of the same R files ... four" in both places, or give the full counts (eight, nine).
  - **Rule:** code-check.md "One fact derived twice"

No other count or member list in the added text disagrees with its source.

index, diff and changed files read from file
