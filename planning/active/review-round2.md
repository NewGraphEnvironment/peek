# Review round 2 of the backlog pass (#149)

## Checklist read

- code-check-python.md: in full (9 headings).
- code-check-r.md: index only; no heading names a tool or pattern this prose diff uses. 136 not read.
- code-check-shell.md: read "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`". 74 not read.
- code-check-spatial.md: index only; no heading applies. 101 not read.
- code-check.md: the prose of all 14 mechanisms, and "Documentation Staleness", "Secrets in Committed Files", "An assertion that matches an interpolated value cannot see the claim around it". 22 not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/active/review-round1.md:15 (kind: the wording of a finding on private text).
  - **Rule:** none

No false claim was found in `planning/backlog.md`, and no sentence there was made false by this pass.

## Checked and held

`planning/backlog.md`:

- 33 frozen issues, each named below `## Moves` except #149, which the paragraph names as this pass. 33 open now, with #148 out and #151 in; the `unplaced` reader names #149 and #151 only.
- #148 had no comment, and closed with pull request #150's merge on 2026-12-22; v0.5.0 was released from it and its NEWS entry is that change.
- From `9a42227` to `3fe2ba2`, the files changed under `R/`, `tests/`, `vignettes/` and `data-raw/` are seven, all pull request #150's, and all in the places the paragraph names. `origin/main` is still `3fe2ba2`.
- `git merge-tree` against `origin/main`: #128 conflicts in exactly the seven files listed, #136 in `research/lessons.md` only. Both are open.
- #126's body lists `model_only` since its edit of 2026-12-22, and no reason for an image whose deployment the bundle lacks. `rec_orphan` counts those images, blank ones included. On #128's branch the move to UTC is the last step, after the drops.
- Move 13 waits on #128 and move 14 on move 13: `next` finds no free move, both tick on a copy, and the one clash (13 with 14) is ordered.
- The research check prints the five counts quoted and flags no other file. CRAN's unmarked is 1.5.2.
- Batch 17 says `research/records.md` is near the check's 3,000 words after #128. That sentence is older than this pass and was already loose: the file is 3,169 words on #128's branch, 2,796 on `main` now, and about 3,300 with both. Not a finding on this diff.

Planning files:

- `progress.md`, "Phase 1": the re-list, the seven and one conflicts, the counts, the placed issues and the lanes agree with what was measured here. The public scan's result was not re-run.
- `task_plan.md`: the ticked boxes agree with the tree (the merge commit, the "#150 merged" case applied in full, no umbrella, no closure). `/code-check`, the archive and the pull request are unticked, as they should be.
- `progress.md` lines 13, 17 and 31 to 32 are clean and read correctly; the commands still run in order from the checkout.
- Searched every added line of the diff for home paths, host names and private repository names: none found. The private-reference check on the branch reports 0 added.
