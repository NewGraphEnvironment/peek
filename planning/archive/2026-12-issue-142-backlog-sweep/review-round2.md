# Code-check round 2, branch `142-backlog-sweep-2026-12-18` against `origin/main` (9b3d87d)

## Checklist read

- code-check-python.md: read in full.
- code-check.md: read the prose of all 14 H3s under `## Mechanisms`, with table rows skipped. The other 25 headings were not read, because none names a shape this diff uses.
- code-check-r.md, code-check-shell.md and code-check-spatial.md: no heading read (136, 77 and 101 unread). The diff is Markdown prose plus one R snippet in `findings.md` that round 1 re-ran. No heading in these three files names a tool or pattern the diff uses.
- The index, the diff and the changed files were read from file.

## What was verified (read-only, 2026-12-18)

- **Open issues:** there are 33, and they match the frozen set exactly. #137 and #139 have 0 comments each.
- **Unchanged directories:** `git diff --stat 711c941 9b3d87d -- R tests vignettes data-raw` is empty. `711c941` is the commit the previous `**Verified:**` paragraph names.
- **#137's claims on main:** they sit at `research/boundary.md:75-76` and `:80`, `CLAUDE.md:309`, and `research/dependencies.md:16` and `:310`.
- **#137's claims on PR #136's head (`7519a47`):** every one is still there.
  - #136 edits all three files. Its only `CLAUDE.md` hunk is at line 320.
  - Its `research/dependencies.md` hunks rewrite both paragraphs that hold #137's claims ("What was decided" and the crate paragraph). Each new paragraph still carries its claim.
  - So the reworded #137 bullet (round 1's fix (2)) and "corrects none of them" both hold.
- **`check_terms()`:** at `R/utils.R:60`, it refuses `|` and `||`. `pk_fit_occupancy.R:197-198` calls it on `psi` and on `p`.
- **What each option costs:**
  - `R/utils.R` is in all five models' `recovery_sources`. `R/pk_fit_occupancy.R` is in occupancy's only.
  - `recovery_code_digest()` parses with `keep.source = FALSE`, so help text alone does not move the digest.
  - `records_steps` (`R/records-columns.R`) is outside every digest, and its own comment says so.
- **Round 1's fix (1):** 0.116 / 0.144 = 0.81, so "about a fifth under" holds. The averages 0.60 and 0.74 and the 95% coverage match the findings table.
- **#139's live body:** option 4, the ubms paragraph and the cost paragraph match `findings.md`'s draft word for word, compared by script after unwrapping. Options 1 to 3 are unchanged.
- **The #139 bullet's four options:** they map to the body's options 4, 1, 2 and 3.
- **#107 and #38:** their bodies describe changes to the occupancy fit: `occuPEN()` inside `pk_fit_occupancy()`, and a stopping rule for its goodness-of-fit check.
- **`research/dependencies.md` on ubms and spOccupancy:** it records ubms as "needs Stan … not taken" and spOccupancy as "second, if a spatial or multi-species model is needed".
- **PRs #128 and #136:**
  - Both are open and `dirty`.
  - `git merge-tree` against `origin/main` conflicts in `NEWS.md` and `research/lessons.md` for #128, and in `research/lessons.md` only for #136.
  - #128 closes #121, and #136 fixes #15.
  - #128 and move 15's plan share `R/pk_history_times.R`, its test, `data-raw/recovery_mutate.R` and `NEWS.md`.
- **Move 15:** its branch on origin holds two PWF commits and no code.
- **unmarked on CRAN:** 1.5.2.
- **The Singles list:** 21 `- #N:` bullets. Counting #56 and #80, which share one bullet, gives the 23 singles in the placed count.

## Findings

- **[severity: security]** planning/active/review-round1.md:43. The file's last line is an absolute path under a home directory, and that path names the local user account. Round 1's reviewer put it there as its reply pointer. Commit `6c7aa30` committed it, and the branch has not been pushed with it yet: origin's branch is at `5644726`.
  - The repo is public. `CLAUDE.md` forbids a home path in the tree, and `planning/` is tracked and public.
  - No archived review file on `main` carries such a path (`git grep '/Users/' origin/main -- planning/archive` is empty). Earlier rounds kept it out, so this is a slip, not a convention.
  - Round 1's accepted tradeoff covers repo paths. This line is a machine's absolute path, not one of those.
  - The same file says at line 22 that no home path appears in the diff. That stopped being true once the file was committed.
  - It will also reach `planning/archive/` at `/planning-archive`.
  - Fix: delete line 43 (and the blank line before it) before the push. Check that the public scan run before `/planning-archive` would have caught it. If not, grep for absolute home paths too.
  - **Rule:** none
