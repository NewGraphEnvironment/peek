# Code-check round 6: the merge's resolution (#130)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and "Do not edit files a long test run is reading", "Documentation Staleness" and "A link to a repo-hosted artifact must be *tracked*, not merely present"; 22 headings not read.
- `code-check-r.md`: none read by heading, since the resolution holds no R; 138 not read.
- `code-check-shell.md`: none read by heading, since the resolution holds no shell; 77 not read.
- `code-check-spatial.md`: none read by heading, since the resolution holds no spatial code; 103 not read.

index, diff and changed files read from file.

## Clean

No issues found. What was checked, for the merge `4075dfa` against its parents `307defb` and `42c6487` and their one merge base `2febeef`:

- Both sides changed two files only, `CLAUDE.md` and `research/lessons.md`. Every other file either side changed is byte for byte that side's version in the merge, and the merge changes no file that neither side changed.
- `CLAUDE.md`: its lines, counted, are the base's plus both sides' changes, none lost, doubled or altered. Each side's change to it reads the same when taken from the other parent to the merge.
- `research/lessons.md`: the same count holds for every line but the Issues line. The branch's five lessons and `main`'s one are whole, once each, under the topics they were written in.
- The Issues line is the base's list, then #15, then #130: 25 numbers, no repeat, and the rest of the line is unchanged.
- No conflict marker is left in any tracked file.
- Statements one side wrote, read against what the other brought in: the schema sentences of `CLAUDE.md`, `research/boundary.md` and `research/dependencies.md` against the branch's record columns, export and `research/records.md`; the branch's list of steps in `CLAUDE.md`; and the new backlog pass's moves 13, 16 and 17 against the branch's files. None is made false by the merge. The backlog's row for move 13 is still unticked, which is true until the pull request merges.
- The resolution adds no private text: read for hosts, home paths, clients, private repositories and credentials.

No test or build was run.
