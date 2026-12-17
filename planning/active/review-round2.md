# Code check, round 2: branch `127-backlog-sweep-2026-12-15` against `origin/main` `76659e2`

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, with table rows and evidence blocks skipped.
- code-check-shell.md: no heading read. The diff holds only Markdown, with no shell, git or `gh` code, so 0 of its headings name a tool or shape the diff uses.
- code-check-r.md: no heading read. The diff holds no R code, so 0 headings apply. (R was run only to probe a claim the diff makes about `R/`.)
- code-check-spatial.md: no heading read. Nothing in the diff is spatial, so 0 headings apply.
- index, diff and changed files read from file.

## Round 1's fixes, checked first

- **#118's body**, as of 2026-12-17T13:42Z, proposes `text_order()`/`text_sorted()`, a test "skipped outside a UTF-8 locale", and a mutation row for each step. These all agree with what replaced the round-1 wording:
  - batch 16 (`planning/backlog.md:304-312`);
  - the umbrella draft in `task_plan.md:201-205`;
  - the "Decided at the gate" bullet (`task_plan.md:20-26`);
  - #129's live body (edited 13:58Z), which matches the draft word for word.
- **No stale wording is left in current text.** A grep of `planning/` and `research/public.md` finds "any locale" and "which the issue proposes" only in `review-plan.md` B1 and `review-round1.md`, which are history.
- **Privacy:** `progress.md`'s resume block and `review-plan.md:71` now carry no home path, no worktree directory and no private repo name.
- **Tree scan:** `data-raw/public_scan.py --only tree` at HEAD, run with the session's terms file and the conventions floor minus the now-public name, finds nothing under `planning/` or `research/`. Every tree hit is in files this branch does not touch and stands on `main` as it did before: one in `R/recovery-occupancy.R`, four in `tests/testthat/test-recovery.R`, and the synced half of `CLAUDE.md`.
- **#129 to #132 and #8's new comment:** nothing private in any of them. The conventions repo is named only by its role.

## Other checks that held

- **Tables:** every row of the Moves table and the `## Order` table has the same number of cells as its header.
- **Touches paths:** every path in the three new Touches lines exists on `origin/main`, and every path written "a new" is absent there. One "a new" path at `planning/backlog.md:193` now exists, but that line is in an older batch this branch does not change.
- **Registry claim:** on the conventions repo's default branch, peek's row reads `readme: true` with no `showcase`. The commit that dropped `showcase` is dated 2026-12-02 in UTC, as `research/public.md` says.
- **Umbrellas against their member issues:** #130 agrees with #122's, #123's and #125's gate questions and measurements, and #131 with #59's decisions and plan.
- **PR #128:** it is open, and the files it touches bear out the overlaps the plan names: only `data-raw/recovery_mutate.R` and `NEWS.md` with move 12, and the reader and the article with move 13.

## Findings

- **[severity: bug]** `planning/backlog.md:57-59`, `planning/backlog.md:304-306` and `planning/active/task_plan.md:21-22`. These lines claim the three steps each stop on a site or taxon name. Only `pk_history_build()` does. `pk_events_group()` and `pk_effort_tally()` stop only when the survey name is beyond ASCII.
  - **The claims.** The `**Verified:**` line says the radix sorts in `R/pk_history_build.R`, `R/pk_events_group.R` and `R/pk_effort_tally.R` were found "each stopping on #118's reproduction". Batch 16 says that "a site or taxon name beyond ASCII whose encoding is `unknown` ... stops `pk_history_build()`, `pk_events_group()` and `pk_effort_tally()`". The plan says the move "fixes a stop any survey with a site name beyond ASCII meets today".
  - **What the code does.** The first sort key in `R/pk_events_group.R:59` and `R/pk_effort_tally.R:56,87` is `survey`. A radix sort checks the encoding of only the first element of its first key (#118's body says so). So these two steps stop only when the survey name is beyond ASCII and its encoding is unknown.
  - **Measured at HEAD** (`load_all`, R in `en_US.UTF-8`), with #118's reproduction as written: one row, survey `"s"`, site `"Rivière"` with encoding `unknown`.
    - `pk_history_build()` stops.
    - `pk_events_group()` and `pk_effort_tally()` (both `by = "visit"` and `by = "day"`) return without error.
  - **The same table with the site names reordered.**
    - With an ASCII site first, `pk_history_build()` also passes. So "any survey with a site name beyond ASCII" does not hold either; #118's body says "depends on which row comes first".
    - With the survey named `"Rivière"`, `pk_events_group()` and `pk_effort_tally()` stop and `pk_history_build()` passes.
  - **Why it matters.** Move 12 is marked `headless: likely`, with "At the gate: nothing". A headless plan session that writes each step's test from batch 16's premise, an accented site or taxon, gets two tests that pass against today's code. They cannot be shown red, and the mutation rows planted beside them would not be noticed. #118's own body is more careful: it says the two steps "may meet it too".
  - **Fix.** Reword the `**Verified:**` line, batch 16 and the plan bullet to the case measured: `pk_history_build()` stops on a site label beyond ASCII when that label comes first, and the other two stop on a survey name beyond ASCII, their first key. The test for each of those two steps then needs an unknown-encoded `survey`. #129's body carries no such premise for the two steps, so it needs no change.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A fixture that cannot reach the failure mode"
