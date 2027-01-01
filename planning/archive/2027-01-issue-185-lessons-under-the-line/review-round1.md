## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (table rows and evidence blocks skipped), and "Documentation Staleness"; the other headings not read.
- `code-check-shell.md`: "Git plumbing calls whose default answers a different question" and "A failed `git fetch` leaves the comparison you make next reading stale refs"; the other headings not read.
- `code-check-r.md`: no section read (the diff holds no R).
- `code-check-spatial.md`: no section read (the diff holds nothing spatial).

index, diff and changed files read from file

## What was run and checked

- `lessons_check.py` at `cb34b472`: exit 0, `OK`; 135 old bullets, 150 new, 33 rows, 21 numbered lessons; words 2675, 1179, 2137, 1522. The research check reads the four files `OK` at the same counts.
- The 21 numbered lessons in `findings.md` equal those in the body of issue #185.
- The six merged bullets read against the bullets they replaced: no condition lost.
- The claims in numbers 8, 10, 11, 18 and 20 read against the #80 archive and `data-raw/bayesian_alignment_check-model.R`: they hold.
- The ledger as committed has no `new` row pointing at a standing bullet.
- Added lines searched for home paths, host names and private repository names: none found.

## Findings

- **[severity: fragile]** `planning/active/lessons_check.py`:308-330 (and 341-350): a `new` row is never required to point at a new bullet, so the script can print `OK` with a numbered lesson missing from all four files. It only requires the row's `lead` to be found once in the new files and that bullet to carry the row's tag. A standing bullet from the same issue and date already carries it.
  - Reproduced on a scratch copy: I deleted the superlative-and-count bullet (#56, number 5) from `lessons_articles.md` and set that ledger row's `lead` to "Anchor no row at a line that holds a failure call:", a standing bullet tagged `(#56, 2026-12-31)`. The script exits 0 with `OK`, status still `new`. The "lacks" list is unchanged, because it already showed `#56 5: 25 | 45` with the lesson present.
  - Why it matters: this script is the branch's proof that every numbered lesson went in, and the task plan has it run again after each later merge of `main`. The committed ledger is not affected.
  - Fix: for a row with status `new`, fail when the bullet under `lead` is in `old_set`, or when `old_lead` is not empty.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A proxy is not the property"

Nothing else found in the lessons text, the headers, the `CLAUDE.md` paragraph or the README rows.
