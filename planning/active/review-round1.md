# Code check, round 1: branch `127-backlog-sweep-2026-12-15` against `origin/main` `76659e2`

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, table rows skipped (evidence blocks skipped).
- code-check-shell.md: no heading read. The diff holds no shell, git or `gh` code, only Markdown; 0 of its headings name a tool or shape the diff uses.
- code-check-r.md: no heading read. No R code in the diff; 0 headings apply.
- code-check-spatial.md: no heading read. Nothing spatial in the diff; 0 headings apply.
- index, diff and changed files read from file.

## What was checked and held

- Titles and states of #8, #52, #59, #79, #99, #100, #118, #121 to #123, #125 to #132 on GitHub: each issue number in the diff points at the issue its sentence describes. #129, #130 and #131 are the move 12, 13 and 14 umbrellas. #132 is the lessons consolidation issue. #128 is the open PR for #121. #100 is merged, and #52 is closed.
- Every existing path in the three new Touches lines is on `origin/main`. Each path written "a new" is absent there.
- Cell counts: every row of the Moves table and of the `## Order` table has 7 cells, matching its header.
- Code claims hold on `origin/main`:
  - the radix sorts at `R/pk_history_build.R:250,312,327`, `R/pk_events_group.R:59` and `R/pk_effort_tally.R:56,87`;
  - `R/pk_history_units.R:247` sorts only numbers;
  - `text_order()` and `text_sorted()` are in `R/pk_history_times.R:287,295`, and the PR #128 head keeps them;
  - `times-taxa-enc2utf8` is at `data-raw/recovery_mutate.R:6161`;
  - `recovery_sources_none` and `records_steps` (`R/records-columns.R:75`) list what the text says;
  - `R/utils.R` is in all five models' sources;
  - `repeat_visits` and `repeat_few` are at `R/recovery-richness.R:195-196`;
  - the `outside` drop is in `R/pk_records_wi.R`;
  - `_pkgdown.yml:22` is `starts_with("pk_history_")`;
  - #99's sentence is at `vignettes/removal.Rmd:527` and `research/recovery.md:1682`;
  - `tests/testthat/test-pk_history_times.R:249` is an any-locale test.
- Counts: the frozen set has 28 entries. The breakdown is 5 batched, 20 singles, #9, #8 and #127, which totals 28. 20 singles are listed. The Verified line names 7 previously unplaced issues.

## Findings

- **[severity: security]** planning/active/review-plan.md:71: the conventions repo is named by its repository name, where this public repo names it only by role. `CLAUDE.md` says "the organisation's conventions repo and its governance repo by their role, never by name". No file under `planning/` or `research/` on `origin/main` names it that way. This one would be published with the archive, and `data-raw/public_scan.py --only tree` should be run on it before `/planning-archive`. Reword it to "the conventions repo's".
  - **Rule:** none

- **[severity: security]** planning/active/progress.md:13, :17, :19: the committed resume block carries a home-relative local checkout path and a sibling worktree directory name. These are a home path and machine layout, which this public repo's text must not carry ("no host, home path or client"). No file on `origin/main` contains that path, so this would be the first, and it survives into the archive. Replace the paths with a generic form (for example "the repo's checkout") or drop the block's shell lines from the committed copy.
  - **Rule:** none

- **[severity: fragile]** planning/active/task_plan.md:23 and :203 (the draft filed as umbrella #129's body, which still reads so on GitHub) say batch 16's remedy is "not `enc2utf8()`, which the issue proposes" / "not the issue's `enc2utf8()`".
  - #118's body was edited at 2026-12-17T13:42Z to propose `text_order()`/`text_sorted()` and to record that the earlier text proposed `enc2utf8()`. #129 was filed 10 minutes later, at 13:52Z, with the stale sentence. So the umbrella misdescribes the issue it carries.
  - The two bodies also now disagree on the test. #118 says a test "skipped outside a UTF-8 locale". Batch 16 in `planning/backlog.md` and #129 say "Each test runs in any locale", as `test-pk_history_times.R` does.
  - Move 12 is marked `headless: likely`, so a headless plan session reads two specs that contradict each other on the test it must write, and meets a fork the backlog says it has none of ("At the gate: nothing").
  - Fix: edit #129's body to drop "which the issue proposes". Edit #118's test sentence, or #129 and batch 16, so both name one locale policy.
  - **Rule:** code-check.md "Written data outlives the fix"
