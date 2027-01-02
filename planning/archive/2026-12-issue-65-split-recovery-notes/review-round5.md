# Review round 5: the merge of `origin/main` (ab84a74) and the check's log (3be6d96)

## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: the prose of all 14 H3 under `## Mechanisms`, and "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "Do not edit files a long test run is reading", "A link to a repo-hosted artifact must be *tracked*, not merely present"; 21 headings not read.
- `code-check-r.md`: "Moving prose into a code chunk hides it from tools that scan the document", "Regenerated binaries churn git even when nothing changed", "Tests that silently do not run"; 142 not read.
- `code-check-shell.md`: "Git plumbing calls whose default answers a different question", "A verification command can be shadowed by a shell function or alias", "A failed `git fetch` leaves the comparison you make next reading stale refs"; 78 not read.
- `code-check-spatial.md`: none; the diff uses no spatial tool, 103 not read.

Long sections were read in part where the output was cut. Index, diff and changed files read from file.

## Clean

No issues found.

## Checked

- **Rows and sentences, by script.** All 12 files both sides changed, the five that conflicted among them: each table row by its first cell, and each sentence, at 96e2553, e0c5231, e41a57f and HEAD. Each is in HEAD as many times as it should be, with the changed side's text. One row changed on both sides (`two_starts` of the multi-scale read): it has main's line 487 and the branch's `recovery_search.md`. Three header passages changed on both sides (the multi-scale and overlap reads, `dependencies.md`): a word comparison shows main's wording plus the re-pointed citation and nothing else.
- **Files one side changed.** Each is that side's file unchanged, except `research/recovery_guards.md`, where only the date "later rows run by id to" moved, 2026-12-30 to 2027-01-01.
- **Citations of `recovery.md`** outside `planning/` and `data-raw/logs`: 12 lines, each about the index, the bar, or `split`, which the index sends on by name. Nothing main added in the live tree still names the old file for a model's content.
- **Quoted section titles** beside a note's name: 14 found by script. 12 are headings in the file cited; "A first measurement, kept" and "Repeat visits" are bold lead-ins there, and each holds what the citing sentence says.
- **Counts.** Rows an alignment file: 60, 36, 36, 33, 36, as `research/README.md` and each file's prose say. All 200 `file:line` cites written as code resolve to a line with text on it, and the committed log shows the alignment check run on ab84a74 with the same md5 for each of the five files as HEAD. The three line ranges main moved in `references.csv` (77 to 79, 146 to 149, 151 to 154) are right.
- **Mutation rows.** 1,088 rows with unique ids; every edit's text is found in its file at HEAD. Two rows edit a file outside `R/`, the two `recovery_guards.md` names. All 328 rows not in the last whole run (761) are in a log of a run by id, so "were run by id" holds. The log of #27 has 139 rows noticed, and 48 `pcr-*` rows are in the table.
- **Settled or added by main** (#27, #80, #81, #83, #177): no sentence of the nine notes, the index, `CLAUDE.md`, `public.md`, `histories.md` or `lessons_results.md` calls one open, unread or unbuilt. The notes' "the review against the two books is its own issue" is a decision of each model's gate, dated there, and stays true.
- **The mechanism of rounds 1 to 3** (a neighbour's date, condition, baseline, referent or source lost): not found in any sentence the resolution touched. The paragraph on #27's run is above the new section on whole runs, so that section's "described above" still holds.
- **Private text.** Lines added against each parent (4,314 and 15,689) searched for home paths, host and network names, and links or issue references to private repositories: none. `data-raw/public_scan.py` was not run.
- **Not run:** the test suite (another run had the tree), `data-raw/recovery_tables.R`, and the alignment check itself (its committed log was read). The notes' tables and the CSVs they are written from are as they were at e0c5231.
