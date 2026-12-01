# Code-check round 3: 8-flip-prep (HEAD 604f4fc, base origin/main 0086814, fetched 2026-11-30)

## Checklist read

- The index (`ck1/index`): every heading in the Python, R, shell, spatial and code-check sections. Only YAML, JSON and prose changed, so no tool rule applies.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (evidence tables left out), and "Documentation Staleness". Applied here: "A guard's scope, escape hatches, and remedies" (compression drops the condition its source kept; a review ends by enumerating every claim the diff makes), "One fact derived twice" (one fact kept in several places), "A proxy is not the property" (a sentence describing the criterion it stands in for), and "Documentation Staleness". The repo's `writing.md` index rule "State each claim by the code's definition" also applies.

## Mechanism

All six earlier findings and the three below come from one assumption: **each sentence was written from the author's picture of the end state, not read off the artifact that holds the set.** That picture has two blind spots.

1. **Merge and flip are treated as one moment.** The branch makes the marker, the site and the README changes at merge. The repository turns public at step 7, a separate event that round 2's status line now puts after step 1, step 6 and an owner decision. Text dated "since the flip" or "until the flip", or written in the present tense ("are public"), is wrong for the whole window between the two. Round 1's "stays private" / "reads pre-public" findings were the same assumption in the other direction: text describing the state before the merge.
2. **A summary sentence compresses a list kept elsewhere** (the count table in `research/public.md` and its accepted exceptions, the eight flip steps, the mutation log) **and drops members.** Round 2's NEWS and status findings were this. Round 2's fix to NEWS repeats it: it names one exception where the table names three.

The state "private / pre-public / unindexed" is one fact kept in eight places: the CLAUDE.md opening and two bullets, NEWS, README, dev/dev.R, `_pkgdown.yml`, the workflow comments, and `research/public.md` (status, line 7, lines 50-51). Each round fixed the copies it read.

### Every place the mechanism reaches, checked (tree at HEAD, outside planning/archive)

Searched with `git grep` for private, pre-public, noindex, llm-docs, llms.txt, search engine, GITHUB_PAT, goes/go public, the flip, visibility. Private repo names were looked for in the tree in the three forms the conventions repo uses (URL, `name#N`, its bare list), plus the first-user and conventions repos' names. The same search ran over the current text of the ten issues and pull requests edited since the 2026-11-29 23:45 UTC reading.

| place | verdict |
|---|---|
| `.github/workflows/pkgdown.yaml:1`, `:21-23` | true. `flows` r-pkgdown.yaml@v1 runs `rm -f CLAUDE.md` (line 70), has an `allowed-pages` gate, and sets `clean: true` (line 142). |
| `_pkgdown.yml` | no prose left. |
| `README.md:30` | true after the flip. |
| `dev/dev.R:14` | true after the flip (past tense). |
| `CLAUDE.md:4`, `:48-49`, `:54` | Finding 1. |
| `CLAUDE.md:172` (round 2's fix) | true. No guard job is left in `.github/workflows/`. |
| `NEWS.md:29` (round 2's fix) | Finding 2. |
| `research/public.md:3` (Verified) | true. |
| `research/public.md:5` (status, round 2's fix) | row count (9 of 10), 693 rows at `24a3cd0`, 693 of 693 noticed, and one row added since (`occ-search-penalty-units`, `6d27cdc`) are all true. #110 is closed (2026-11-30T23:08Z). Finding 3 is about what the sentence leaves out. |
| `research/public.md:7` | true (past tense). |
| `research/public.md:23` (reader row) | agrees with #8 decision 4. |
| `research/public.md:24` (guard row) | still cites `06c5ff5` and 537 rows while the status cites the later 693-row run. Both are true; round 2 already put the question to the owner. |
| `research/public.md:50-51` | Finding 1. |
| `research/public.md` steps 3-5 | still worded as instructions, with line numbers this branch removed. The status says they are made, so they read as history. No finding. |
| `research/recovery.md:646-647`, `research/README.md:25`, `planning/backlog.md:88`, `data-raw/public_scan.py:1` | true (past tense, or about the flip as a future event). |
| tree outside CLAUDE.md, private names | two lines only: the accepted comment in `R/recovery-occupancy.R` (around line 6), and `data-raw/public_scan.py:47`. That line's `MARKER` constant spells the conventions repo's name inside the marker string, which `CLAUDE.md`'s marker line carries too. |
| issue and pull-request text edited since 23:45 UTC | only the R&D tracking line (in #111, #112, #113), which is kept on purpose. |
| #8 body (outside the tree, reached by the same mechanism) | Decision 2 still says the earlier revisions of #8, #6 **and #27** are deleted by hand. `research/public.md:49-50`, step 2 and `CLAUDE.md:67-68` all say #27's are left (owner, 2026-11-30). For `/gh-pr-merge` 3b to reconcile; not a tree finding. |

## Findings

- **[severity: fragile]** `CLAUDE.md:49`, `CLAUDE.md:54`, `research/public.md:50-51`: three dated claims that put this pull request's changes at the flip.
  - `CLAUDE.md:49`: "kept out of search engines until the flip". This branch removes `noindex: true` and `llm-docs: false`. The pkgdown deploy on the merge to `main` publishes the site indexable and with `llms.txt`, so the site leaves noindex at the merge. Round 1 recorded that as intended ("the site deploys indexed ... while the repo is still private"). The status line now puts step 1, step 6 and an owner decision between the merge and the flip, so the window is not a moment.
  - `CLAUDE.md:54`: "`.claude/visibility` reads `public` since the flip". It reads `public` from `dae526e`, so from this merge.
  - `research/public.md:50-51`: "from the flip `public`". Same.
  - `CLAUDE.md:4` ("public since the flip") and `:48` ("The repository and its pkgdown site are public") are false only during the window, and true after step 7. Sessions read `CLAUDE.md` during that window.
  - Fix: date the two changes to this pull request ("from #8's preparation, 2026-11-30", or the merge), and keep "the flip" for the repository's visibility alone.
  - **Rule:** `code-check.md`, "Documentation Staleness". Also "A guard's scope, escape hatches, and remedies": a tense change or a causal link is unsupported until checked against its source, here `git log` and the deploy.

- **[severity: fragile]** `NEWS.md:29` (round 2's fix): published text that is still untrue. It says "the current tree and the current text of issues and pull requests are scrubbed of private repository names, hosts and home paths, but for one comment in the occupancy recovery code".
  - **The tree:** `CLAUDE.md` is in the tree, and below its marker it names the conventions repo on 23 lines and two other private repos on one line each (counted at HEAD against `gh repo list --visibility private`). `research/public.md:76-79` accepts them as the conventions repo's text. `data-raw/public_scan.py:47`'s marker constant spells the conventions repo's name too.
  - **Pull requests:** the current bodies carry the R&D tracking line, which names a private repo (28 current lines in the count table, `research/public.md` "the R&D tracking line, kept on purpose"; present today in #111, #112, #113).
  - The word "tree" here is the scan's surface (`public_scan.py:28`: "the files at `--ref`, `CLAUDE.md` apart"), carried into a sentence a reader takes as every file.
  - NEWS is the site's news page and the first release's notes.
  - Fix: state the exceptions by the table's own classes ("... but for one comment in the occupancy recovery code, the conventions text below `CLAUDE.md`'s marker, and the R&D tracking line pull requests carry on purpose"), or cut the clause back to what holds without exceptions.
  - **Rule:** `code-check.md`, "A guard's scope, escape hatches, and remedies" (compression drops the condition its source kept); writing.md, "State each claim by the code's definition".

- **[severity: fragile]** `research/public.md:5` (round 2's fix): the basis given for the owner's decision is narrower than what changed. "last run whole on 2026-11-28 (693 rows) with one row added since: whether that run stands for it is the owner's".
  - The row count is right. But since `24a3cd0`, ten non-merge commits changed `R/` or `tests/`. They add `tests/testthat/test-penalty-units.R` (a new test, not in that run's "turned red" list of 544), rework `tests/testthat/test-references.R` (+56/-25), and edit `R/pk_events_group.R`, `R/pk_fit_removal.R` and three other test files (`git diff --stat 24a3cd0 HEAD -- R/ tests/`).
  - The guard row is met only when every test on the "no row turned red" list has a reason. A run that predates a test cannot say that of it.
  - Read as written, the owner is asked about one row when the question is also new and changed tests.
  - Fix: "... with one row and one test file added, and six test or `R/` files changed, since".
  - **Rule:** `code-check.md`, "A guard's scope, escape hatches, and remedies" (a summary over a measurement set is checked against the set).

No bug or security finding. The workflow, the pkgdown config and the markers are sound, and round 2's `CLAUDE.md:172` fix holds.
