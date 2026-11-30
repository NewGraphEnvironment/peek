# Plan review for #103 (Plan agent, read only, returned 2026-11-29 after Phases 0 and 1 had landed)

Each finding as the reviewer gave it, then its verdict after a probe.

## Blocker

1. **`rd_tracking` cannot be built as planned.** `private_ref` has no blank, and a `--terms` kind blanks only its own pattern, so a new kind leaves the R&D line counted as `private_ref`; writing the tracker's name into the script would put a bare-list name in the tree. Fix: a terms-file key (`"exempts": ["private_ref"]`) that `kinds_build()` turns into a blank on the kinds it names, matching only the `Relates to <owner>/<name>#N` form. **Verdict: accepted; Phase 4 builds it that way.**

## Gap

2. **"Word for word" against the scrub:** one lesson held a host alias in an `ssh` example. **Verdict: already handled** in Phase 2 (`<host>`), and the coverage script normalises it.
3. **Regrouping breaks bullets that point at a neighbour** ("the two measurements above", "both went to the owner", "added to that order", "the other of two moves"). **Verdict: probed; no change.** The bullets "a bar set at a gate", "a wrapped package's interval" and "a number a help page quotes" stay adjacent and in order under one topic. The other three are self-contained, and the "to that order" header left with the blocks.
4. **The `github` / `github_revisions` split may double-count:** the newest edit's `diff` may be the current body, and a rename's `currentTitle` the current title. **Verdict: probe in Phase 4** on one edited item. If it is so, drop an edit equal to the current body, put only `previousTitle` in revisions, and say in `research/public.md` that the old column double-counted.
5. **Rules that should stay in every session's context left with the lessons** (log naming, `records_readers`, md5 logs, grep `R/` for a new name, `Rscript -e` backslashes, never edit a script a run reads). **Verdict: accepted.** The pointer says to read the file at the start of a branch's work, not only before a plan, a long run or a review.
6. **Later sessions would write lessons back into `CLAUDE.md`** (`/compact-prep`, `/planning-archive`). **Verdict: accepted.** The pointer names both skills.
7. **`research/lessons.md` is flagged for words** (5,272 against 3,000), and `/backlog-sweep` proposes consolidating flagged files. **Verdict: accepted as a note.** The file says a list by topic is its shape; the flag is reported in the PR.
8. **The owner's "earlier revisions stay" decision is written nowhere a session reads,** and the conventions repo's rule ("a leaked body is recreated") would push sessions the other way. **Verdict: accepted.** One line above the marker records the 2026-11-27 decision.
9. **Recipes in the archive could break** if a host alias inside a command became a CPU name, and `CLAUDE.md` sends readers to #35's and #21's archives for runs on the other machine. **Verdict: probed; no command broke.** No replaced host sits in an `ssh`, `rsync` or `scp` command; the one `ssh` example became `<host>`. The archives still hold the recipe, with the hosts generalised.

## Ordering

10. **Coverage proof before the scrub of `research/*.md`.** **Verdict: re-run after Phase 3.**
11. **File the new issue before `research/public.md`'s flip step names it.** **Verdict: accepted.** The issue is filed at the start of Phase 4.
12. **Run the scan last.** **Verdict: accepted, in part.** The full scan runs at the last commit before `/planning-archive`, and the tree-only form is run again on the archive commit.
13. **Merge `main` before the final checks** (a drift sync could land the `internal` conventions again). **Verdict: accepted.** Merge `main`, re-run `/claude-md-init` step 5 if `CLAUDE.md` moved, then re-run the byte count, the render check and the coverage.

## Acceptance

14. **`claude_above` should be 0 for every kind,** not only the render check. **Verdict: met** (the working-tree probe after Phase 3).
15. **"Two accepted lines" is five lines:** the comment and four placeholder lines. **Verdict: accepted;** `research/public.md` states five.
16. **Show the scan's splits red on a saved JSON fixture, not on live issues.** **Verdict: accepted.** The classifying function is split from the fetch.
17. **Validation misses the planted-defects runner** (`data-raw/bayesian_alignment_mutate.py` edited) **and `test-pk_records_check.R`** (reads `research/records.md`); the alignment check's per-model form writes no log. **Verdict: done.** The runner gave 118 of 118 as expected after the planted case was rewritten (`other#99`, a repo-qualified number that names no real repo). `test-pk_records_check.R`, `test-references.R`, `test-names.R`, `test-peek-package.R` and `test-recovery-bundle.R` all pass.
18. **Nothing checks new text after the merge** for hosts, home paths or the course. **Verdict: accepted.** `public_scan.py` gains a tree-only form, and `CLAUDE.md` says to run it before `/planning-archive`.

## Assumption, scope

19. **The conventions `--pre-public` dropped** (issue workflow, closing issues, backlog, commit quality, log naming) **no longer load in peek sessions.** **Verdict: reported in the PR;** the skills carry the workflow.
20. **The course rule lives in memory,** which cloud sessions do not see. Low risk; accepted.
21. **The new issue is scheduled by nothing.** **Verdict:** the flip's step 1 in `research/public.md` names it as a gate (with 11).
22. **The occupancy comment's deferral has no tracker.** **Verdict:** Phase 5 comments on the next open issue that pays for an occupancy logged run, if one exists.
