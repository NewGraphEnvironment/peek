# Consolidate research/lessons.md (peek#132)

## Outcome

The lessons each branch had written into one file are now two files by topic,
`research/lessons.md` (code, tests, readers, references, git) and `research/lessons_results.md`
(long runs, choices made on results, articles and their review), each lesson rewritten as what to
do, with its issue and date. The four history sections of `research/records.md` moved unchanged, but
for one pointer and what it needed, to `research/histories.md`. All four files are under the
research check's 3,000 words. Compression was the risk: a check of names and numbers passed lessons
that had lost a condition, a referent or an order. Reviewers reading the old text against the new
found them.

## Measurement

- Lessons: 143 before, 123 after the rewrite, then one added for this branch. 198 ledger rows
  (a bullet with several claims has a row each): 124 kept, 67 merged, 7 superseded.
- Words, by the research check: `lessons.md` 8,745 before; `lessons.md` 2,877 and
  `lessons_results.md` 2,976 after. `records.md` 3,381 before; `records.md` 1,662 and
  `histories.md` 1,775 after.
- #173 (#162) merged first. With its three lessons and `drop_files` note brought in:
  `lessons.md` 2,999, `records.md` 1,718, so the next lesson takes a lessons file over 3,000.
- Review findings by round: 11, 17, 11, 5, 1, 0 (`review-verdict.md`). Round 3 was the
  enumeration: 152 new sentences and 349 old ones.
- `lessons_check.py` and `records_sections_check.py` read OK at the verdict's commit, `95e9a8f`,
  against `origin/main` `7da2e43`. The lesson added after it has no ledger row, so the first
  script reports it.

Closed by: the pull request for branch 132-consolidate-research-lessons-md-before-i
