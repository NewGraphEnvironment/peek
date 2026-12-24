# Review round 1 of the backlog pass (#149)

## Checklist read

- code-check-python.md: in full (9 headings).
- code-check-r.md: index only; no heading names a tool or pattern this prose diff uses. 136 not read.
- code-check-shell.md: read "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "A failed `git fetch` leaves the comparison you make next reading stale refs", "`gh` CLI" (its first part), "Git plumbing calls whose default answers a different question" (its first part), "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`". 72 not read.
- code-check-spatial.md: index only; no heading applies. 101 not read.
- code-check.md: the prose of all 14 mechanisms, and "Documentation Staleness", "Secrets in Committed Files", "An assertion that matches an interpolated value cannot see the claim around it". 22 not read.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/active/progress.md:13, :17 and :31 (kinds: a home-relative path, twice; a private repository's name).
  - **Rule:** none

No false claim was found in `planning/backlog.md`.

## Checked and held in `planning/backlog.md`

- 33 open issues at the freeze; each of the 33 is placed, #148 on the "Closed since" line and #149 as this pass. Open now: 33, with #151 in and #148 out. #151 was filed after the park and is named only in the paragraph, so the `unplaced` reader still lists it for the next pass.
- #148 had no comment and was closed by pull request #150's merge; v0.5.0 was tagged and released from it.
- From `9a42227` to `3fe2ba2`, every change under `R/`, `tests/`, `vignettes/` and `data-raw/` is pull request #150's, and in the places the paragraph names.
- `git merge-tree` against `origin/main`: #128 conflicts in exactly the seven files listed, #136 in `research/lessons.md` only. Both are open.
- #126's body names `model_only` since its edit of 2026-12-22, lists no reason for an image whose deployment the bundle lacks, and says nothing of UTC. `rec_orphan` counts blank images too. On #128's branch the move to UTC is after the drops.
- Move 13 waits on #128 and move 14 on move 13: the `next` reader finds no free move, and both open moves tick on a copy.
- The research check prints the five counts quoted and flags no other file; CRAN's unmarked is 1.5.2.
