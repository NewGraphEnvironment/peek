## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence blocks skipped), and "Documentation Staleness"; the other 26 headings not read (none names a tool, shape or pattern this diff uses).
- code-check-shell.md: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's" and "A failed `git fetch` leaves the comparison you make next reading stale refs"; the rest not read (about 110 headings).
- code-check-r.md, code-check-spatial.md: no heading names a tool, shape or pattern this diff uses (a merge of Markdown prose); none read.

Index, diff and changed files read from file.

## Clean

No issues found.

### Question 1: the hand resolution

- Fetched origin. Base `git merge-base 1d8a860 355a38d` = 3835abb. Re-ran the merge with `git merge-file -p` on base / ours (1d8a860) / theirs (355a38d): it conflicts in the same two hunks (header line 3; the end of the section after the #70 lesson).
- `git merge-file --union` of the same three files differs from HEAD's `research/lessons.md` only at line 3, where union keeps both header lines and HEAD has one line: main's list (with #121) plus #15 at the end. Every other byte of HEAD's file equals the union, so the second hunk keeps all three lessons, branch's first, with nothing lost or duplicated.
- Each lesson title in the conflicted region ("A re-measure stales...", "A claim found short twice...", "A hand edit to prose...") appears exactly once in HEAD. Main's other #121 lesson ("A mutation row's `what`...") merged cleanly and appears once. No conflict marker anywhere in the file (`<<<<<<<`, `=======`, `>>>>>>>`: 0).
- `git merge-tree --write-tree 1d8a860 355a38d` differs from HEAD's tree only in `research/lessons.md` (the conflicted file). So no auto-merged file was changed by hand.

### Question 2: does #128 make a sentence untrue

Main's own changes (`git diff 1d8a860...355a38d`, three-dot) touch NEWS.md, four files under R/ (pk_history_times.R, pk_records_wi.R, records-wi-checks.R, records-wi.R), man/, tests, data-raw/recovery_mutate.R, the vignette, research/records.md, references.csv and lessons.md. They do not touch DESCRIPTION, NAMESPACE or R/records-columns.R. So there is no new import and no new export. The new calls are `chk::abort_chk` and `utils::head`, and both packages are already in Imports. `utc_offset` is a column beyond the table's own, and records.md calls it one ("Columns beyond these are kept..."). So these stay true:
- CLAUDE.md's "its columns are written once, in `R/records-columns.R`";
- CLAUDE.md's descriptions of `pk_records_wi()` and `pk_history_times()`;
- dependencies.md's "Readers, events, effort, detection histories and simulations are our own", since no time-zone package is taken;
- boundary.md, which says nothing on clocks or time.

Main's added lines (outside planning and logs) contain none of the facts the branch rewrote: crate, flick, registered, rlang, camtrapdp, dependencies, Imports, Suggests.

Private-text check of the resolved lines: searched for private repo names or links, hosts, home paths, client names and the course. Nothing found.

### Note, not a finding

origin/main moved during this review. `795f38d Release v0.6.0` now sits on top of 355a38d and changes only DESCRIPTION (Version 0.6.0, Date) and NEWS.md's heading. HEAD (710de9c) does not contain it. The three files name no version of peek, so it makes no sentence untrue. But the branch needs this commit merged in before the push (the brief's step 5).
