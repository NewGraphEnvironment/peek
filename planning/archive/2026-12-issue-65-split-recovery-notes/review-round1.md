## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present", "An assertion that matches an interpolated value cannot see the claim around it". 22 other headings not read.
- `code-check-r.md`: "Read-back shape must match write-back shape", "A `data-raw/` script must load the source tree, not the installed package", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "Rscript reads a script as it runs, so never edit a script while a run of it is in flight". 138 not read.
- `code-check-shell.md`: none; 81 not read.
- `code-check-spatial.md`: none; 103 not read.
- index, diff and changed files read from file. The diff was read in parts: the changes outside `research/` from the diff, the ten `research/recovery*.md` notes directly.

## Findings

Read against HEAD `1e4230b`. Uncommitted edits to `research/*.md` and the ledger appeared in the working tree during this review; those edits were not reviewed.

- **[fragile]** data-raw/logs/recovery_run/README.md:246-247 : The new table puts "29 rows of peek#20" under "what the run added" for `20261117_02`. That run added 27 (197 to 224, by the row ids in the two logs). The other two, `state-unnamed` and `states-always-returned` (commit `a0ee3272`), first appear in the `20261118` run, whose row lists only "four rows of peek#35" although it added 6 (224 to 230). The section says every count is the log's own, and lines 53-55 of the same file already say those two rows were added after the run. Should read 27 rows of peek#20, then two of peek#20 and four of peek#35. Related, same table: it has no row for the whole runs described higher in that file (#63, #68, #92), so the `20261128_i93` row's "27 rows" follows a row of 536 while itself showing 693.
  - **Rule:** code-check.md "One fact derived twice"

- **[fragile]** data-raw/logs/recovery_run/README.md:254 : "Two tests had no reason to be left green and each got a row, with one more, run by id at `51552a4`". `51552a4` adds one row only, `rich-range-theirs-resamples`. The other test was reached by widening an existing row's `tests` to `recovery-richness-designs|recovery-bundle`. "Each got a row, with one more" reads as two or three new rows, which contradicts the same cell's "71 rows of peek#14, 70 in this run".
  - **Rule:** none

- **[fragile]** research/recovery.md:55-56 : At HEAD, the goodness-of-fit check's "power is measured apart, in each model's file". Activity overlap and richness have no goodness-of-fit check (their files say so at lines 11-12) and measure no power for it. The old sentence pointed "below", to one section. The working tree already carries an uncommitted rewording ("in the file of each model that has it") that fixes this; it needs to be in the commit.
  - **Rule:** none

## Checked with nothing found

- Changed citations in `R/`, `tests/`, `data-raw/`, the log READMEs, `CLAUDE.md` and `research/`: each named file and heading holds what the sentence says.
- Standard and hard design counts in `research/recovery.md` and `research/public.md` match `recovery_designs()` for all five models.
- The mutation-run table's commits, rows noticed and tests turned red match the logs.
- `data-raw/recovery_tables.R`, run on a scratch copy, rewrote 35 tables in 7 files with no change to any file.
- `planning/active/recovery_check.py` exits 0 on the tree, and each of the 12 cases of `recovery_red.py` makes it fail for the reason that case plants. No way to pass wrongly was found beyond what its header already says is only printed (`LACKS`, `NEW`).
- The `R/` changes are one-for-one comment lines, so cited line numbers do not move and the code digest is unaffected. The four md5s in the new alignment log match the four alignment files.
- Private text in added lines (home paths, host labels, remote-access and network names, email addresses, references to private repositories, temporary paths, session links): nothing beyond what the project's rules allow in `planning/`.
