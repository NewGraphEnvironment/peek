# Review round 4: the round 3 fixes (950a1b6)

## Checklist read

- `round3_fixes.diff` (commit 950a1b6), and the changed-sentence set rebuilt by script from both trees of
  `research/lessons.md` and `research/lessons_results.md`, line breaks folded
- `new4.txt` and `old4.txt`, and the old bullets in `research/lessons.md` at 7da2e43
- `code-check.md`: "A guard that fails toward pass", "A guard's scope, escape hatches, and remedies"
- Code: `data-raw/recovery_mutate.R`, `runs_launch.sh`, `runs_collect.sh`, `check_time.R`, `check_time-split.R`,
  `multiscale_samples.R` (its kinds), `R/records-wi.R`, the help pages named below and their tests
- `planning/active/findings.md`, `progress.md`, `lessons-ledger.tsv`; no earlier review file

## Findings

- **[severity: bug]** research/lessons_results.md:18-20 (N68.2) — "check ... that every row's source is found exactly
  once in the tree". The check is per edit, in the row's own file (`count_fixed()` on `m$file`), not in the tree.
  Measured: all 982 rows pass file by file, while 145 have a source that is not found exactly once across the `.R`
  files of `R/`, `tests/` and `data-raw/` (the mutation script left out). A session that does the check as written
  would read those rows as broken. The fix introduced "in the tree" (the source says "against the tree", counting as
  the script's first check does). Words: "check without running any that every edit's source is found exactly once in
  its row's file (parse `mutations` and count, as the script's own first check does)".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons_results.md:34-35 (N70.2) — "read `runs_compare.R origin/main` against that".
  The fix put the one-column example between "that" and what it pointed at, so it now reads as "against the claim that
  a fit with no covariate is unchanged", a much narrower reading of the run. The source also lost "the plan". Words:
  "read `runs_compare.R origin/main` against what the plan said may move", with "Before the runs, say in the plan which
  numbers may move" in the lead.
  - **Rule:** none

- **[severity: fragile]** research/lessons_results.md:87-89 (N85.1) — "code and rows by `data-raw/check_time-split.R`".
  It checks the rows only when given two `check_time.R` tables as well. With the base commit alone it checks the code,
  skips the rows without saying so, and exits 0 if the code is the same. It also reads only the three files #151 split.
  Words: "(code, and rows given the base and split tables of `check_time.R`, by `data-raw/check_time-split.R`, written
  for #151's three files; results by `data-raw/check_time.R --compare`)".
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** research/lessons_results.md:108-109 (N90.1) — "a bundle test holds each number a help page
  quotes". The source says this of the two richness measurements only ("its bundle test holds the numbers the help
  page gives for each"). As a statement about the package it is untrue: `pk_fit_occupancy()`'s help page quotes
  measured figures ("within 0.001 in log-likelihood", "a spread of 1e-4") that no bundle test holds. Words: "as
  richness's bundle test holds the numbers its help page quotes".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/lessons_results.md:137-138 (N101.1) — "a check's row can also move across its limit
  when the fit does". "Does" has nothing to stand for: the nearest verb is "move across its limit". Words: "when the
  fit reaches the top".
  - **Rule:** none

The counts in `findings.md` that can be read from the tree agree with it: 2,877, 2,889, 1,662 and 1,775 words (the
last two with table rows left out), 143 old and 123 new lessons, 198 ledger rows (191 kept or merged, 7 superseded),
349 old sentences, and 154 new ones now against the 152 round 3 walked before its fixes. Round 3's "11" and "two inside
round 2's fixes" (`findings.md`, `progress.md`) were not checked, since that needs the round's own file.

## Set

14 sentences (the `new4.txt` ids of every sentence that differs between the two sides; re-wrapping alone excluded).

| id | verdict |
|---|---|
| N21.1 | ok |
| N30.1 | ok ("balanced quotes prove nothing" is borne out by the comment above `wi_csv_read()`) |
| N50.1 | ok |
| N64.1 | ok |
| N65.1 | ok |
| N68.2 | finding (bug: "in the tree") |
| N69.1 | ok |
| N70.1 | ok |
| N70.2 | finding ("against that") |
| N71.3 | ok (numbers match; "so budget by its kinds" is an inference no source states, and contradicts none) |
| N76.1 | ok (`penalty-units` is matched by one row's filter only, its own) |
| N85.1 | finding (rows need the two tables) |
| N90.1 | finding (bundle test widened to every help page) |
| N101.1 | finding ("when the fit does") |
