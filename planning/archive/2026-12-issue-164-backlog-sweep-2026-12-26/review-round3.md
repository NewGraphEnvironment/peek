## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under `## Mechanisms`, table rows skipped, and
  "Documentation Staleness"; 24 headings not read.
- `code-check-shell.md`: "`gh` CLI" (its longest lines, and its end, cut short), "`gh api` prints an HTTP
  error's body on stdout and exits 1, ignoring `--jq`", "A list read page by page repeats an item when the list
  grows between pages", "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "A
  verification command can be shadowed by a shell function or alias"; 72 headings not read.
- `code-check-r.md`: "Cross-function consistency for label/string normalization"; 137 headings not read.
- `code-check-spatial.md`: none, the diff uses nothing it covers; 103 headings not read.

index, diff and changed files read from file.

## Clean

No issues found.

## The mechanism behind round 1's finding, and where it reaches

Two sets were taken for one: the text the pass writes and scans (`planning/backlog.md`), and the text the branch
publishes (every file it commits, its commit messages, the two comments, the pull request). The finding sat in
the second set and outside the first, in a block the plan step generates and nobody on the branch wrote.

| place it reaches | read this round |
|---|---|
| `planning/backlog.md` | nothing private |
| `planning/active/`: `task_plan.md`, `findings.md`, `progress.md`, `review-plan.md`, `backlog_draft.patch`, round 1's and round 2's files | nothing private |
| the branch's commit messages | nothing private |
| the two comments drafted in `task_plan.md` | nothing private |
| the archive's README and the pull request's body | not written yet, so not read |

Kinds searched: home paths, host names, and the names of the private repositories the account can list, with a
known name as a control that the search matches. The repo's own public scan was not run here.

## Statements the merges of #136, #157, #158 and #163 could have made stale

The same mechanism, one fact held in several places, was looked for in `planning/backlog.md` outside the new
paragraph. Older dated paragraphs and ticked batches are records and were left out.

- Every bullet under Singles was read, and its issue's body searched for the merged issues, moves and waits. The four that waited on a merged pull request or move
  (#27, #132, #137, #139) are reworded, and #15's is gone. No other bullet names one as still open.
- #27, #137 and #139 say the same in their bullets, the new paragraph and the plan's gate section, and #132 in
  its bullet and the paragraph.
- Batch 21, still open, says nothing that turns on the four merges.
- The gates of moves 18 and 19 agree in the Order table, the batches and the plan, and so do the waits in the
  Moves table, the Order table and the paragraph.
- 3,382 words for `research/records.md` is the same in the paragraph and batch 22.

## Checked and held

- 26 issues are open, #164 among them; each but #164 has a place. The closed lines match what those pull
  requests closed, #159 included.
- Pull request #160 is open, both its checks passed, a trial merge conflicts in
  `data-raw/logs/recovery_run/README.md` alone, it adds to `research/lessons.md`, and it names neither #161 nor
  #162.
- The five word counts, taken without table rows, are the paragraph's. #99's sentence and #137's three claims
  are still in their files.
- Batch 22, read against the reader: `wi_fixes_read()`, run, takes two `timestamp` fixes on one deployment and
  refuses two `start_date` fixes; drops are made before the shifts; `attr(x, "dropped")` is built after a
  dropped deployment's pictures are gone, so it does not list them. Batch 20's pull request was the last to
  change the reader and its made-up bundles.
- Batch 23, run: `history_state()` over two names gives 1 for both caught and for one caught and one hidden, `NA`
  for one hidden, and 0 where the no-taxon row is `NA` and one name, or both, has a 0. A pass with only the joint
  code, as the reader writes it, gives `NA`. One name twice at one time is refused. One untimed row passes the
  check and then stops a history by days.
- No file missing from the two Touches lines was found, reading them against the files #157, #158 and #163
  changed for like work. A new `pk_records_` function needs no edit to
  `_pkgdown.yml`, which selects by stem, and the mutation rows that hold `records_steps` are in a file batch 23
  lists.
- The two comments agree with the batches, the issue bodies and the merge of #163.

Not checked here: the tick check, the lanes, and CRAN's current unmarked, which rounds 1 and 2 read.
