## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness"; the other headings not read.
- `code-check-shell.md`: "Git plumbing calls whose default answers a different question" and "A failed `git fetch` leaves the comparison you make next reading stale refs"; the other headings not read.
- `code-check-r.md`: no section read (the diff holds no R).
- `code-check-spatial.md`: no section read (the diff holds nothing spatial).

index, diff and changed files read from file

## What was run and checked

- `lessons_check.py` at `cb34b472`: exit 0, `OK`; 135 old bullets, 150 new, 33 rows (25 `new`, 8 `merged`), 21 numbered lessons; words 2675, 1179, 2137, 1522; the same output on six runs.
- The six old bullets that merged rows replace, read at `cb34b472` against the bullets that now carry them: no condition, example or tag lost.
- Which file holds which topic, in all six copies of that fact (the `CLAUDE.md` paragraph, the four headers, the README rows): they agree with each other and with the headings.
- Pointers outside `planning/`: a search for the word "lessons" finds only the `CLAUDE.md` paragraph, the README rows and one sentence of `research/recovery.md` that names no file.
- Every issue tag in the four files has a `planning/archive/` directory except #55, #59 and #153, which the headers name; the three directories the headers send them to exist.
- "A row of the alignment check has one file" against `data-raw/bayesian_alignment_check-model.R`: each anchor is looked for in its row's one file.
- Added lines and `review-round2.md` searched for home paths, host names and private repository names: none found.

## The mechanism behind round 1's kind of fault

The script takes the ledger at its word: a hand-typed `lead` or `old_lead` stands for "this text carries that lesson". What it can prove is that the named bullets exist, are new or standing as the status says, and carry the tags. It reaches:

- a `new` row pointed at a different new bullet with the same tag: planted on a scratch copy (#56 7's first half deleted, its row re-pointed), the script prints `OK`;
- a `merged` row's `old_lead`, which exempts that old bullet from the word-for-word check: planted (an extra row naming an unrelated old bullet of the same tag, that bullet deleted), the script prints `OK`;
- the list of names and numbers a carrier lacks, which reads one carrying bullet per lesson (`next(iter(leads))` in `lessons_check.py`), although #56 7 has two; that lesson has no such name or number, so the printed list is unaffected.

All three are the division the branch states (the script proves placement and coverage, a reader proves meaning), and the committed ledger is right on both of the first two. So none is filed as a finding.

## Clean

No issues found.
