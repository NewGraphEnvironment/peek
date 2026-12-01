# Code-check round 2: 8-flip-prep (HEAD e80d6a5, base origin/main 0086814, fetched 2026-11-30)

## Checklist read

- The index (`ck1/index`): every heading, Python, R, shell, spatial and code-check. Only YAML, JSON and prose changed, so no tool rule applies.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (the evidence blocks left out), and "Documentation Staleness". The ones applied: "A guard's scope, escape hatches, and remedies" (its rule that a review ends by checking every claim the diff makes), "Written data outlives the fix" (find every artifact that quotes a changed fact), "One fact derived twice", and "Documentation Staleness".

## Round 1's fixes (e80d6a5), checked

- `CLAUDE.md:48-49`: "published from 2026-11-16". True. `gh-pages` begins at 2026-11-16T14:00:45Z with a deploy of `9a327c3`. `65966c5` (2026-11-15) is an ancestor of `9a327c3`, and `9a327c3:_pkgdown.yml` carries both `noindex: true` and `llm-docs: false`, so "kept out of search engines until the flip" holds from the first deploy on.
- `dev/dev.R:14`: now past tense. True.
- `research/public.md:5`: "nine of the bar's ten rows are met" is a correct count: ten rows, and only the release row reads "not met". Lines 7 and 50-51 are now past tense and true. The reader row agrees with #8's decision 4. The release row's "waits on every row above" still holds, since every row above it is met.
- `NEWS.md:29`: the marker clause is gone. The rest of the bullet is Finding 1.

## Also verified (no finding)

- `9d6877c` changes `_pkgdown.yml` and the workflow job in one commit, as step 4 of the flip asks.
- `.claude/settings.json` (`attribution.sessionUrl: false`) matches the conventions repo's `settings/defaults.json`.
- Outside `planning/archive`, nothing in the tree still says the repo is private, the site unindexed, or the marker pre-public, apart from the flip's own instructions in `research/public.md` (steps 3 to 5) and two places that are past tense and true: `research/recovery.md:647` and `planning/backlog.md:88`. Searched with `git grep` for "private", "pre-public", "noindex", "llm-docs", "search engine", "GITHUB_PAT", "goes public" and "until the flip". README, vignettes, `man/`, `R/` and DESCRIPTION hold none.

## Findings

- **[severity: fragile]** `NEWS.md:29`: an untrue sentence in published text. The bullet says "the current tree and the current text of issues and pull requests name no private repository, host or home path".
  - `R/recovery-occupancy.R` still holds one comment line that names the first-user repo, which is private (`CLAUDE.md:5` calls it so).
  - `research/public.md:70-74` records that line as accepted by the owner and left until a logged run pays for the edit (#107).
  - So the tree does name a private repository. Round 1's fix rewrote this bullet and kept the clause. NEWS is published on the site's news page and becomes the first release's notes.
  - Fix: limit the claim, for example "name no private repository but one comment the owner accepted (#107)", or drop "private repository" from the list.
  - **Rule:** none (an untrue sentence in published text). Also `code-check.md`, "A guard's scope, escape hatches, and remedies": check each claim the diff writes before it ships.

- **[severity: fragile]** `research/public.md:5`, new status line: "the owner flips the repository once it merges" skips steps the file itself puts before the flip.
  - "The flip" (lines 149-182) puts step 1 first: re-run the review at the flip's commit. Step 6 also comes before step 7: delete the remote branches whose pull requests merged, and read the Actions logs again or delete them.
  - Step 6 is not done. `origin` still has `35-the-logged-recovery-run-gives-different`, whose PR #41 merged, and 342 Actions runs.
  - The guard row (line 24) also asks for "the whole table again before the flip". The last whole run of `recovery_mutate.R` was at `24a3cd0` (2026-11-28, 693 rows, `data-raw/logs/recovery_run/20261128_i93_recovery_mutate_occupancy.txt`). #70 then added the row `occ-search-penalty-units` (`6d27cdc`).
  - Read as written, the status sends the owner to step 7 straight after the merge. That would make the repository public with its Actions logs and merged branches unread, against the order the file sets.
  - Fix: "...; the owner then makes steps 6 and 1 and flips it (step 7)", or point to the order in "The flip". Separately, ask the owner whether the 2026-11-28 whole run, plus the one later row run by id, satisfies "the whole table again before the flip". The guard row's state still cites `06c5ff5` and 537 rows.
  - **Rule:** `code-check.md`, "Documentation Staleness". Also "A guard's scope, escape hatches, and remedies": a compressed sentence drops the condition its source kept.

- **[severity: fragile]** `CLAUDE.md:172`: "A guard that is not a test of `R/` (an article's `stopifnot()`, a script's refusal, the workflow job) is shown red by hand when it is written." "The workflow job" was the `noindex` job, which this branch deletes. No workflow in `.github/workflows/` now holds a guard job of its own, since all three call the shared workflow. The example now names a job that no longer exists.
  - Fix: drop "the workflow job", or make it generic ("a workflow's guard step").
  - **Rule:** `code-check.md`, "Documentation Staleness".

No bug or security finding.
