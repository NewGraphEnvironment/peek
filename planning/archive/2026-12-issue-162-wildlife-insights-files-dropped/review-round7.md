# Round 7: the merge of main resolved by hand (#162)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under `## Mechanisms` (table rows skipped), "Do not edit files a long test run is reading" and "Documentation Staleness"; the other 23 of 39 headings not read.
- `code-check-shell.md`: "Git plumbing calls whose default answers a different question" and "A failed `git fetch` leaves the comparison you make next reading stale refs"; 77 of 79 not read.
- `code-check-r.md`: "Inserting a helper between a roxygen block and its function rebinds `@export`" and "`R CMD build` ships every top-level directory not in `.Rbuildignore`"; 140 of 142 not read.
- `code-check-spatial.md`: no section read (103 headings): the diff uses no spatial tool.
- How the three input files were read: the diff in full; every heading of the index, with the first sentences of about the first two thirds read from the conventions already in this reviewer's context; of the changed files, the changed passages and what surrounds them, in the tree at f59d7cb.

index, diff and changed files read from file

## Clean
No issues found.

## What was checked

- Files outside the overlap: every file only one side changed is the same blob in f59d7cb as on that side; the merge's changed-file list equals the union of the two sides' lists.
- Files both sides changed: five (NEWS.md, the log README, data-raw/recovery_mutate.R, research/lessons.md, research/records.md), compared line by line as counts against both parents. NEWS.md, the log README and lessons.md lost no added line. recovery_mutate.R lost only the two versions of the header sentence that were combined. records.md lost 9 lines the branch added and 3 main added; each is the other side's wording of the same sentence, or the combined sentence.
- Facts both sides kept in records.md: none lost. "The reader cannot tell which are right" was kept by the branch alone and dropped by main.
- records.md against the code: the `deployments` attribute holds the coordinates, camera, feature type and event name (read from a run on the example bundle); the section "Units larger than a deployment, and short visits" that "below" points to exists; the Verified and Issues lists carry both #161 and #162.
- NEWS.md: the diff from main's file is the development heading, the branch's two bullets and one blank line, all above 0.10.0; everything from "# peek 0.10.0" down is main's byte for byte. R's NEWS parser reads one 0.10.0 entry, holding only main's three bullets.
- Mutation table, by evaluating the list at all four commits: base 950 rows, branch 995, main 982, merge 1,027 (950 + 45 + 32); no repeated id; the ids are the union of the parents'; every row is identical to its row on a parent; every edit's source is found exactly once in the merged file.
- Header of recovery_mutate.R against the order of the groups: clock, dropped rows and reset clocks, pictures filed under the wrong deployment, then calendar, matrix, pool. True. The goodness-of-fit, floor and Latin-1 groups between them are not named, as on both parents.
- Log README counts, recomputed on the merged table: 161 `wi-*` rows, 45 of them #162's (34 `wi-files-*`, 11 `wi-shared-*`); 159 rows on the five files #161 names, 31 of them `pool-*`. Both logs exist, and both commits they name are ancestors of HEAD.
- The two features together: `records_readers` holds the reader's files and `records_steps` the pool's; `_pkgdown.yml` selects both by `pk_records_`; NAMESPACE exports both. roxygen2 run on a scratch copy of f59d7cb gives the same `man/` and NAMESPACE. No function name is defined twice in `R/`.
- Both run on one table (scratch copy, example bundle): a `drop_files` fix of one picture reported 1 picture left out, `pk_records_pool()` then took the table, dropped the reader's attributes as its help says, and `pk_history_build()` read the pool.
- `research/references.csv`: 150 of 150 anchors are on exactly one line of their file in the merge.
- Conflict markers in the five files: 0. Private text in NEWS.md, the log README, records.md and lessons.md, searched for home paths, local host names and ports: nothing found.
- Noted, not a finding, and on the parents rather than made by the merge: the "Issues" line at the head of research/lessons.md does not name #161, whose three lessons the file holds. main left it out, and the line already omitted other issues at the merge base (#129, #140, #151, #153).
- Not run: the test suite, as instructed.
