# Plan review of #8 (Plan agent, 2026-11-23), with verdicts

Blockers raised: 2
Owner forks: 3

Counts as raised: Blocker 2, Gap 9, Ordering 4, Scope 1, Acceptance 5, Assumption 1 (22).
Verdicts: folded = the plan changed; declined = probed and wrong; held = already right.

1. Blocker: Phase 2 never scanned GitHub text (titles, bodies, comments, edit history, renamed
   titles), the most public and costliest to fix. Folded: Phase 2's GitHub-text checkbox; the
   remedy is Open decision 2.
2. Blocker: the scan could not be run or reproduced (no source for some kinds; a host name collides with
   CPU labels; the private-repo list is read live). Folded: kinds named, the CPU-string rule, the conventions repo
   SHA, date and list size recorded, never the names.
3. Gap: `git log --all` took the shared stash and unpushed branches and missed `refs/pull/*`.
   Folded: fetch the pull refs, scan `--remotes=origin --tags`. Probed: 17 pull refs on origin.
4. Gap: flip steps for Actions logs, remote branches, gh-pages history. Folded into Phase 2 and
   step 6 of the flip. No tags exist.
5. Gap: `CLAUDE.md:3-5` and `:27-35` go stale too, and `check_public_render.sh --above` reads
   them. Folded.
6. Gap: comment lines in `_pkgdown.yml` and the workflow; `README.md:30` keeps a sentence.
   Folded.
7. Gap: `/claude-md-init --pre-public` not considered. Folded as Open decision 3.
8. Gap: dependency visibility incomplete in `research/dependencies.csv`. Folded: "public" means
   CRAN or a public repo, each package checked on CRAN.
9. Gap: the conventions repo is private (probed: PRIVATE), and the plan cited it. Folded: counted as a private
   repo; the plan's text no longer cites the conventions repo issues.
10. Gap: "in words, not as a link" undefined. Folded: the exact wording is fixed in the plan;
    whether the standing name is accepted is part of Open decision 2.
11. Gap: `ecosystem.yml` is a PR in the conventions repo. Folded: flip step 9.
12. Ordering: Zenodo archives public repos' releases, so the DOI follows the flip. Folded, with
    "check before relying on it".
13. Ordering: counts stale by the flip. Folded: flip step 1 re-runs the scan.
14. Ordering: rewriting #8's body leaves the old revision. Folded: rewritten once; #8 in the
    GitHub-text remedy.
15. Ordering: the plan's own files carry hits and are archived publicly. Folded: scans run after
    the files are written, and a Phase 3 cleaning step before the archive; the plan's text was
    cleaned of the session name and the repo reference.
16. Scope: "fix it here" had no bound (120 lines naming the first-user repo, 106 matching a host
    name). Folded: this PR fixes no standing hit.
17. Acceptance: "every guard shown red" named no artifact. Folded: one full mutation run at a
    named SHA after #14.
18. Acceptance: settle the readers' table check now; said #26 lacked it. Folded in part: settled
    now. Declined in part: `gh issue view 26` shows step 4 compares against the Elk River tables.
19. Acceptance: release row had no method. Folded: `/gh-pr-merge`; version is the owner's.
20. Acceptance: "each model's bundle" undefined. Folded: the four `.rds` paths named.
21. Acceptance: no check that the new file is clean. Folded into Validation.
22. Assumption: every fact in "Found while exploring" holds. Held.

On the open decisions: the reviewer judged decision 1 a real fork, the splits decision mechanism
(now decided in the plan), and the remedy decision too narrow (widened to git history, GitHub
text and standing names). Decision 3 (`--pre-public`) is new from finding 7.

## Files the plan names

planning/active/task_plan.md
planning/active/findings.md
planning/active/progress.md
planning/archive/
research/public.md
research/README.md
research/recovery.md
research/dependencies.csv
data-raw/recovery_mutate.R
data-raw/logs/recovery_run/
inst/vignette-data/
DESCRIPTION
README.md
_pkgdown.yml
.github/workflows/pkgdown.yaml
.claude/visibility
CLAUDE.md
