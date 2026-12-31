# Plan review of #132 (a read-only reviewer, 2026-12-29, against `3e5b871`)

Blockers raised: 2
Owner forks: 0

## Findings and verdicts

1. **Blocker: the conditional split was unbalanced and could miss.** All six lessons of #172 and
   #173 go to "Readers", and the five topics that would have stayed needed cutting to about 54%,
   against 50% to 58% measured. Probed: the six lessons are 355 words, all in "Readers". **Folded:**
   the split is unconditional, the topics divided 5 and 3, with a third file as the fallback.
2. **Blocker: one ledger row a bullet loses lessons with the check green.** Many bullets hold two.
   Probed: the bullets on the run times of #68 and #109 each carry a second instruction.
   **Folded:** one row for each thing a lesson tells the reader.
3. **Acceptance: the content review read only merged lessons.** **Folded:** every row is read.
4. **Acceptance: the check passed wrong results** (every row superseded; an extra tag; headings
   and tags unchecked). **Folded:** the added conditions, and the list of names and numbers lost.
5. **Gap: cutting a lesson because `CLAUDE.md` states it was underspecified.** **Folded** by
   dropping that way of cutting: only an overtaken lesson is cut.
6. **Assumption: a later run time does not replace an earlier one.** **Folded.**
7. **Gap: the header and intro would become untrue.** **Folded.**
8. **Gap: the new file's header could not be built from `records.md`'s.** **Folded:** the text is
   in the plan. The remark that "histories" reads as detection histories is **declined**: every
   section is a step of the history family or what one reads.
9. **Gap: how to run the research check.** **Folded:** the count's rule and the output to read.
10. **Gap: three pointers a search for "see below" misses.** Probed: lines 91, 224 and 289.
    **Folded.**
11. **Ordering: the later merge would conflict with no recipe.** **Folded:** a merge first, and
    the recipe.
12. **Ordering: nothing re-counted after the merge.** **Folded.**
13. **Acceptance: the "every line present" test was a set test.** **Folded:** a test by section.
14. **Assumption: two untrue statements** (1,950 words moved, where the check counts 1,703; every
    tag's issue having an archive). Probed: #55, #59 and #153 have none. **Folded.**

## Files the plan names

```
research/lessons.md
research/lessons_results.md
research/records.md
research/histories.md
research/README.md
research/boundary.md
CLAUDE.md
R/records-columns.R
tests/testthat/test-pk_records_check.R
tests/testthat/test-references.R
data-raw/logs/history_units_measure/README.md
data-raw/public_scan.py
```
