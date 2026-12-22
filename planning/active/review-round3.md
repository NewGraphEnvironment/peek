# Review round 3 of the backlog pass (#149)

## Checklist read

- code-check-python.md: in full (9 headings).
- code-check-r.md: index only; no heading names a tool or pattern this prose diff uses. 136 not read.
- code-check-shell.md: read "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "A verification command can be shadowed by a shell function or alias" (its first part). 73 not read.
- code-check-spatial.md: index only; no heading applies. 101 not read.
- code-check.md: the prose of all 14 mechanisms, and "Documentation Staleness", "Secrets in Committed Files". 23 not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/active/review-round2.md:15 (kind: the wording of a finding on private text).
  - **Rule:** none

No false claim was found in `planning/backlog.md`, and no sentence there was made false by this pass.

## The mechanism, and where it reaches

The shared assumption is that a planning file is working text for the next session, when each one is published as it stands. It reaches every file the diff adds under `planning/active/`: `findings.md`, `progress.md` (the resume block is the longest pasted text), `review-plan.md`, `task_plan.md` and each round's own file. Each was read in full for home paths, host names, private repository names, clients and credentials, and for how it words a finding on such text. Only the line above was found. The earlier changed lines, `progress.md` 13, 17 and 31 to 32 and `review-round1.md` 15, hold.

## Checked and held in `planning/backlog.md`

- The paragraph: 33 issues in the frozen set, 33 open now with #148 out and #151 in. #148 had no comment, closed on 2026-12-22 with pull request #150's merge, and is in v0.5.0. `origin/main` is `3fe2ba2`.
- From `9a42227` to `3fe2ba2`, seven files changed under `R/`, `tests/`, `vignettes/` and `data-raw/`, all in pull request #150 and all in the places the paragraph names.
- #126's body lists `model_only` since its edit of 2026-12-22 at 03:26 UTC. Its other reasons are no timestamp, no name and outside; it names no reason for an image whose deployment the bundle lacks, and says nothing of UTC.
- #126's bullet: `rec_orphan` counts those images before the blank ones are left out, in `R/pk_records_wi.R`; on pull request #128's branch the move to UTC follows the drops, the merge and the checks.
- `git merge-tree` against `origin/main`: #128 conflicts in the seven files listed and no other, #136 in `research/lessons.md` only. Both are open.
- No move is free: 13 waits on pull request #128 and 14 on 13. On a copy, `unwait` opens 13, `tick` ticks it, and `next` then names #131. The one clash, 13 with 14, is ordered.
- The `unplaced` reader names #149 and #151 only, as the paragraph says.
- The research check prints the five counts quoted and flags no other file. CRAN's unmarked is 1.5.2.
- The "Closed since" line and the paragraph agree, and no bullet for #148 is left under Singles. The bullets that wait on #128 or #136 (#15, #121, #126, #132, #137) still hold.

The dated entry in `progress.md`, "Phase 1", agrees with all of this.

Not verified: the private-reference check could not run, since GitHub answered 503 to its read; the read by kind above stands in for it, and the check is owed before the pull request.
