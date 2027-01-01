## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (table rows and evidence blocks skipped), and "Documentation Staleness"; the other headings not read.
- `code-check-shell.md`: "Git plumbing calls whose default answers a different question" (the part shown, not its last lines) and "A failed `git fetch` leaves the comparison you make next reading stale refs"; the other headings not read.
- `code-check-r.md`: no section read (the diff holds no R).
- `code-check-spatial.md`: no section read (the diff holds nothing spatial).

index, diff and changed files read from file

## What was run and checked

- `lessons_check.py` at `cb34b472`: exit 0, `OK`; 135 old bullets, 150 new, 33 rows, 21 numbered lessons; words 2675, 1179, 2137, 1522.
- Round 1's fix, planted on a scratch copy: the superlative-and-count lesson deleted and its row pointed at a standing bullet, as `new` and as `merged`. Both fail with exit 1. There is no `held` row; a `held` row, like a `new` row pointed at another new bullet, is judged by a reader, not by the script.
- No non-bullet line sits under a topic heading in the old or new lessons files, so the bullet comparison covers everything under the headings.
- Every issue tag in the four files has its `planning/archive/` directory, except the three the headers name (#55, #59, #153).
- The `csvs_own` lesson against the three files so named today: with each removed in a scratch tree, the alignment check fails on at least one number of that model's research file.
- `CLAUDE.md`, the four README rows and the four headers agree with the headings each file holds; no pointer outside `planning/` still sends a reader to a file that lost its topic.
- Added lines searched for home paths, host names, private repository names and text naming a course or a client: none found.

## Clean

No issues found.
