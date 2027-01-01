# Plan review for #185

Blockers raised: 1
Owner forks: 0

One review by a read-only Plan agent, 2027-01-01 (UTC), of the drafted plan against the issue,
`origin/main` `89138f1` and the two open branches. Probed here before folding: the `**Issues:**`
lines of both lessons files (neither lists #47 or #65), the words of `lessons.md`'s header below
its first lines (92), the rows of `research/references.csv` (12 on `research/references.md`, none
on a lessons file), the state of the two pull requests (#65's conflicting, #80's mergeable), the
four hunks #65's branch changes in `lessons_results.md`, and that #80's archive is not on `main`.

## Findings and verdicts

- **Splitting without asking the owner:** sound, as no lesson goes. It would become the owner's
  question if the build dropped content. **Folded:** a `not taken` row or a merge that loses a
  condition is not the build's to decide.
- **B1, Blocker: a forgotten numbered lesson passes every check.** Nothing required a ledger row
  for each numbered lesson, and the fresh reader walked only from the files to the issue.
  **Held and folded:** the script parses the numbered list and requires a row by (source,
  number); the reader also walks the issue into the files.
- **G1, a merge can lose a standing lesson's content with the script green.** **Folded:**
  `old_lead` and `tag` columns, names and numbers listed for merged old bullets, two of #132's
  checks restored (no stray tag, every new bullet a row's target), and heading placement checked.
- **G2, merges not named** (7's second half, 13, 12, 16). **Folded** into Phase 2 as likely
  merges.
- **G3, the #27 lesson's placement follows the word count.** The review offered keeping it in the
  articles file, or moving "Readers" to a fifth file and putting it there. **Taken: the first**,
  since it belongs with the lessons on sentences about the code on its own merits, and a fifth
  file is outside batch 35; the pull request says "Readers" had no room, and the fallback moves
  it with "Readers" if that topic has to move.
- **G4, the header list dropped standing text.** **Folded** into Phase 1.
- **G5, tag dates and where #80's review files are.** **Folded** into Phase 2.
- **O1, `main` was merged only once.** **Folded** into Phase 3.
- **O2, the handoff for #65 was incomplete.** **Folded** into Phase 3.
- **O3, #80's archive arrives only with its pull request.** **Folded:** the pull request says so;
  this one does not wait on it.
- **A1, the targets hold but `lessons.md` has about 25 words of room.** **Held:** stated in the
  plan; the fallback covers it.
- **A2, the `**Issues:**` list is already wrong on `main` (#47).** **Held and folded.**
- **Scope:** nothing beyond G3.
- **C1, the references test cannot fail on this change.** **Held and folded:** removed as
  evidence.
- **C2, too few red demonstrations.** **Folded.**
- **C3, the research check exits 0 when it flags.** **Folded.**

## Files the plan names

```
research/lessons.md
research/lessons_results.md
research/lessons_reads.md
research/lessons_articles.md
research/lessons_readers.md
research/README.md
CLAUDE.md
planning/backlog.md
planning/archive/2026-12-issue-132-consolidate-lessons/lessons_check.py
planning/archive/2026-12-issue-56-overlap-against-the-two-books
planning/archive/2027-01-issue-80-richness-against-the-two-books
planning/archive/2026-12-issue-27-read-edna-pcr
data-raw/public_scan.py
```
