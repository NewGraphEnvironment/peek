## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen H3 sections under `## Mechanisms` (table rows skipped), plus "Documentation Staleness" and "Do not edit files a long test run is reading". 23 of its 39 headings not read past the index.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "git pathspec excludes: use the long form", "Git plumbing calls whose default answers a different question". 76 of 79 headings not read past the index: the diff holds no shell.
- `code-check-r.md`: no section read past the index (142 headings): the resolution touches three Markdown files and no R code.
- `code-check-spatial.md`: no section read past the index (103 headings): nothing spatial in the diff.

index, diff and changed files read from file

## What was checked

1. **The pull request's changes to the old file.** A line diff of `lessons_base.md` against `lessons_pr.md` gives two changes: the header line, and one five-line lesson. The lesson is in `research/lessons_results.md` at HEAD exactly once, byte for byte, under "Logged runs, the mutation table and CI time", the topic it had on the pull request's side. It is not in `research/lessons.md`. The header's two facts (the date 2026-12-30, #170) are both in the header of the file that took the lesson.
2. **Main's text.** `research/lessons.md` at HEAD is byte-identical to main's. `research/lessons_results.md`, with the five added lines taken out, is main's 211 lines with only line 3, the header, different. So no old text came back. No conflict marker is at a line start in any tracked file at HEAD.
3. **Headers.** The issues tagged in each file's lessons were compared by script with its `Issues:` list: equal both ways in both files, #170 included, which is the rule main's own check script states. The header's "#170's lesson added 2026-12-30" agrees with the lesson's tag.
4. **Files merged without a conflict.** Both sides changed only `CLAUDE.md` and `research/lessons.md`. In `CLAUDE.md` the lines changed from base to the pull request equal those from main to HEAD, and the lines changed from base to main equal those from the pull request to HEAD. `research/README.md` was changed by main alone and equals main's. Every file one side alone changed equals that side at HEAD, but for the two hand-edited ones (the archive's `README.md`, `research/lessons_results.md`). The set of files changed at HEAD is the union of the two sides'.
5. **Pointers.** `CLAUDE.md` and `research/README.md` name both files with the right topics. The other mentions outside the archives are in `planning/backlog.md`: dated notes of past passes and the plan of moves 20 and 21, which came whole from main. The one edited pointer, in the #170 archive's `README.md`, names the file that holds the lesson. Older archives' pointers were left by main and are history.
6. **Readers of these files.** Nothing under `tests/`, `data-raw/`, `R/`, `vignettes/` or the workflows names either lessons file. The only script that reads them is main's one-off check in the #132 archive, which reads a ledger from `planning/active/` that has since been archived, so it is not run now. No `file:line` reference in `research/` or the tests points into a file main moved.

**Private text.** The resolution's added lines were read, and searched for home paths, network addresses and remote-login commands: none found.

Not run: the test suite (as asked), and whether the lesson's timings are true, which an earlier round of this branch checked.

## Clean
No issues found.
