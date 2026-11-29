## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped), and "Documentation Staleness". The other stand-alone, security and spreadsheet headings as index lines only (none names a tool or shape this diff uses).
- code-check-r.md: none read (0 read, all by index line). The R changes are two comment lines in `tests/testthat/test-peek-package.R` and two in `dev/dev.R`; both files parse, and no line passes 120 characters.
- code-check-shell.md: none read (0 read). The diff changes no shell code; the only shell it touches is recipe text in archived plans (finding 4), judged as prose.
- code-check-spatial.md: none read (0 read). Nothing spatial.

Index, diff and changed files read from file.

## What was checked, and held

- **Code meaning.** The rewrite touches four files that run: a docstring line in `data-raw/public_scan.py` (parses; the `MARKER` constant at :47 is unchanged), comments in `.github/workflows/pkgdown.yaml`, `dev/dev.R` and `tests/testthat/test-peek-package.R` (the tagline string the test asserts is unchanged). No line count moved in any of them.
- **Readers of the changed files.** No script or test under `data-raw/`, `R/` or `tests/` opens anything under `planning/`, `research/public.md`, `research/lessons.md`, `research/boundary.md` or `CLAUDE.md` (grep of string literals; the hits are comments). `research/references.csv` anchors no row in a changed file. `data-raw/dependencies_tables.py` rewrites only the tables of `research/dependencies.md`, and the changed line is its header. No file under `R/` changed, so no recovery digest moved.
- **The English word.** Every whole-word use of the governance repo's name left in the tree, case ignored, is the English word (data-raw/bayesian_alignment_mutate.py:26 and nine archive lines), except finding 1. Every repository use found in the commit's removed lines became "the governance repo" (issue-1 progress.md and task_plan.md, #103 task_plan.md:557, review-enumeration.md), each with the right referent.
- **The conventions repo's name.** Case ignored and inside identifiers: left only in `CLAUDE.md`'s marker line, the `MARKER` constant, the generated text below the marker, and finding 1.
- **The probe** (`public_scan.py --only tree`, terms6, at HEAD): the new kind reads tree 1, above the marker 0, below it 24; the marker constant is blanked. The one tree line is finding 1.
- **The lessons and the archive README** against `progress.md`, the round files and `research/public.md`: the 117 files, 93 lessons (93 at `acf2073`, 96 now), 97 lines in 27 items, 212 of 892 commits, 307 of 308 logs, five runs, 93 terms over 742 files, 118 of 118 and the "split across a line" lesson (round 3, finding 1) all match. Exceptions: findings 5 and 6.

## Findings

- **[severity: bug]** planning/archive/2026-11-issue-103-before-the-flip/progress.md:68 — the line this commit added to record the rewrite quotes the owner's instruction, and that quote names both the conventions repo and the governance repo by name. That breaks the rule the commit wrote into CLAUDE.md:62-64 ("by their role, never by name"). It also falsifies the same line's own account: its "Left:" list names the marker line, the constant and the text below the marker, and not this line. The tree-only scan finds it. With terms6 the new kind reads tree = 1, and that one hit is this line. The CLAUDE.md rule says to run that scan before `/planning-archive`, but the line was written after the archive commit, so the check never saw it. Paraphrase the instruction ("scrub the two repos' names") rather than quoting it.
  - **Rule:** code-check.md "Verification that reads its own output" (the account of what was left was written without re-running the check over the account itself)

- **[severity: fragile]** research/public.md:113-115 ("a kind of the terms file counts their names"). This is not what the kind counts. Its pattern counts the conventions repo's name anywhere, case ignored. It counts the governance repo's name only after `NewGraphEnvironment/`, or when followed by `#`, `'s `, `, the ` or `, knowledge`. Measured with the terms6 pattern: the bare name in "in <name>", "<name> repo", a backticked name, "../<name>/" and "Relates to <name>" is not counted. This repo's own history has such a use, the old review-enumeration row "<name> named in words" (removed at `fefe3a2`), and the kind misses it. Over `git log -p --remotes=origin`, 17 distinct whole-word contexts of that name go uncounted. One is that repository use; the rest are the English word. The same paragraph then sits under a table and a "What the counts say" list that have no row for the kind. Both were measured at `1bc01ab` with terms5. At HEAD with terms6, the tree has 6 lines, not 5 (finding 1), and below the marker 29, not 5. So a reader who re-runs the scan with the terms this sentence describes gets a row the ledger lacks, and numbers that contradict it. Say what the kind counts for each name: the conventions repo's name everywhere, and the governance repo's name only in the forms listed, because the bare word is English. Add the kind's row when the running scan lands, or date the sentence after the table.
  - **Rule:** code-check.md "A proxy is not the property" (a sweep and the rule it reports on share a narrower predicate than the property "never by name"); code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** Phrases the script mangled, where a sentence no longer reads as it did:
  - planning/archive/2026-11-issue-1-scaffold/README.md:37: "The the conventions repo registry check".
  - The same README, :15-16: a capital "The" after a comma, mid-sentence ("…their references repointed, / The conventions repo's `ecosystem.yml` row…").
  - planning/archive/2026-11-issue-7-names-boundaries-dependencies/task_plan.md:11-12: "the first worked example of / The conventions repo's issue 869".
  - planning/archive/2026-11-issue-1-scaffold/review-round2.md:29: a quote of CLAUDE.md that now reads "… The conventions repo's `ecosystem.yml`", which CLAUDE.md does not say (CLAUDE.md:76 has it lower case).
  - .github/workflows/pkgdown.yaml:51-52: "(the conventions repo conventions/pkgdown-publishing.md)" lost its possessive.

  The first four are the script's capitalisation rule firing on a match that a line break or a comma placed at the start of a line. Grep the commit's added lines for `[a-z,] The (conventions|governance) repo` across line breaks (lessons.md, "Search siblings with line breaks folded").
  - **Rule:** none

- **[severity: fragile]** Identifiers inside code spans were rewritten as if they were prose. The record now names things that never existed:
  - planning/archive/2026-11-issue-1-scaffold/progress.md:25: the worktree name became "`the conventions repo-peek-ecosystem`".
  - planning/archive/2026-11-issue-92-multiscale-rule-measured/task_plan.md:111: the shared shell file's name and the function's name inside the recorded `source …; T=$(…)` command became `<conventions repo>_shared.sh` and `<conventions repo>_published_tree`.
  - The same function name, in the same form: 2026-11-issue-93-occupancy-form-removal-checks/task_plan.md:166, 2026-11-issue-69-models-against-the-two-books/task_plan.md:76, 2026-11-issue-103-before-the-flip/task_plan.md:78 and 2026-11-issue-92-multiscale-rule-measured/review-plan.md:40 (whose point is that this function is a function, not a command).

  No script reads these files, so nothing breaks at run time. But each is a recipe or an identifier, and a later session copying it gets a file and a function that do not exist under those names. Unlike the `../<conventions repo>/` checkout paths, a reader cannot recover the original from the placeholder. Since the real names contain the repo's name and cannot stay, say "the conventions repo's published-tree function, from its shared shell file", or point to the skill that defines them, rather than leaving placeholders shaped like identifiers.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a remedy or recipe in text is code the reader will run, and nothing checks it)

- **[severity: fragile]** planning/archive/2026-11-issue-103-before-the-flip/README.md:10: "went from 52,838 to 24,496 bytes". 24,496 is the size above the marker at `e1b1397` and `9a73d14`. When the README was written (`fb28145`, and already at `acf2073`, the reviewed commit) it was 24,778, and at HEAD it is 24,928, after this commit's CLAUDE.md edit. The README is the measurement record, so the figure should be the final one, re-measured after the last edit to CLAUDE.md. Also, :16 says "Three review rounds each found one more form:" over a list of four forms. Round 2 found two (progress.md:53-54), so "each found one more" undercounts the round that found the most.
  - **Rule:** code-check.md "The probe is broken before the world is" ("Write the numbers last, against the final tree"); code-check.md "One fact derived twice"

- **[severity: fragile]** research/lessons.md:376-379, the third new lesson. "A scan that reads every Actions log needs about 2,000 calls" has no producer anywhere in the archive, `research/public.md` or the logs. The archive records only that one run read 64 of 308 logs before the limit, and the scan calls `gh run view --log` once per run, so the per-run call count was never measured. The `enum.py` sentence is likewise recorded nowhere in the archive (findings.md has no errors table). It also restates code-check-python.md's first rule, so it adds nothing a session does not already load. Either measure the call count (`gh api rate_limit` before and after a short run) and say where it is recorded, or drop the number. Drop or cite the second sentence.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a justification that was never measured has no tell)

## Notes (not findings)

- planning/archive/2026-11-issue-103-before-the-flip/review-verdict.md:8 gives the enumeration as `planning/active/review-enumeration.md`. The archive moved that file, so the pointer is stale. This round's verdict will replace the file, so write the archived path then.
- task_plan.md ticks "`/code-check branch` clean" while this round is open. It is the caller's to untick or leave until the round's verdict.
