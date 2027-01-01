# Issue #185: the lessons notes, under their line again

## Outcome

`research/lessons.md` and `research/lessons_results.md` were both over the research check's 3,000
words. Each gave one topic a file of its own, with no lesson cut: the references and the reads
against the two books to `research/lessons_reads.md`, articles and their review to
`research/lessons_articles.md`. The 21 numbered lessons of #185's body (from #56, #80 and #27) are
in those two files, as new bullets or merged into standing ones. No file of the package changed.
What was learned: a merge of a new lesson into a standing one can change what the standing one
said without losing a word a script would count, and a script that proves placement takes its
hand-typed ledger at its word; the fresh reader found the first, and `/code-check` the second.

## Measurement

Words by the research check's count (words outside tables and fences):

| file | before | after |
|---|---:|---:|
| `research/lessons.md` | 3,215 | 2,675 |
| `research/lessons_results.md` | 3,069 | 2,137 |
| `research/lessons_reads.md` | new | 1,179 |
| `research/lessons_articles.md` | new | 1,522 |

- 135 lessons before, 150 after. Every old one is word for word in one of the four files, or is
  one of the six that a numbered lesson was merged into.
- The 21 numbered lessons make 33 rows of `lessons-ledger.tsv`, one for each thing a lesson tells:
  25 new, 8 merged, none left out.
- The fresh reader reported 11 findings, all taken: two merges that changed a standing lesson's
  reach, two `**Verified:**` lines that covered lessons they could not, and wording.
- `/code-check branch` ran three rounds. Round 1 found that `lessons_check.py` read `OK` with a
  numbered lesson missing, where its ledger row pointed at a standing lesson; rounds 2 and 3 were
  clean. The script still takes a row's `lead` and `old_lead` as typed.

`lessons_check.py` reads `planning/active/` under the root it is given, so it runs at the last
commit before this archive: `lessons_check.py cb34b472e0be49a2bcbf594b6f6f4a6c6519affa`.

## Shared with another issue

#65's open pull request edits three lessons that moved to `research/lessons_articles.md`. The task
of carrying them over is in both #65's and #185's bodies, for whichever merges second.

Closed by: the pull request for branch 185-research-lessons-md-is-past-its-3-000-wo
