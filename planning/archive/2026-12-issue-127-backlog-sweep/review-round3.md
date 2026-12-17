# Code check, round 3: branch `127-backlog-sweep-2026-12-15` against `origin/main` `76659e2`

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, with table rows and evidence blocks skipped. "Written data outlives the fix", "One fact derived twice" and "The probe is broken before the world is" were read twice.
- code-check-shell.md: no heading read. The diff holds only Markdown, with no shell, git or `gh` code, so 0 of its headings name a tool or shape the diff uses.
- code-check-r.md: no heading read. The diff holds no R code, so 0 headings apply. R was run only to probe claims the diff makes about `R/`, with `load_all()` from the repo and no writes to the tree.
- code-check-spatial.md: no heading read. Nothing in the diff is spatial, so 0 headings apply.
- index, diff and changed files read from file.

## The mechanism behind rounds 1 to 3

The branch restates facts that another artifact owns: a member issue's premise, remedy and test plan, and what the code under `R/` does. Each was taken from one read of that artifact, usually #118's body and its one-row reproduction. The restatement was then copied down a chain:

- the plan's draft (`task_plan.md`);
- the batch section, the `## Order` row and the `**Verified:**` line (`planning/backlog.md`);
- the umbrella body filed on GitHub (#129);
- the ranked top three.

All the copies come from the same source, so their agreeing with one another proves nothing. Each round corrected the copies it was shown, and the copies it was not shown kept the old claim. Round 2 fixed the Verified line, batch 16 and the plan bullet. It said #129 "needs no change", but #129's opening still carries the premise.

Two lists happen to agree, and that agreement is how the chain hides the error:

- **What the batch prescribes:** "a test and a mutation row for each step", one per function. This count comes from #118's body ("Add a test ... and a mutation row for each").
- **What the code holds:** the radix sorts of text keys, counted by call site and by the code path that reaches each one.

The two lists match only if each step has one such sort on one path. `pk_history_build()` and `pk_effort_tally()` each have two, on different paths (Finding 1).

Round 1's private names are a separate source: text copied from the session's own environment into committed files. Rounds 1 and 2 checked it, and this round's grep of every added line for home paths, hosts, logins and the conventions and governance repos' names found nothing.

## Every place the mechanism reaches, checked

Measured at HEAD with `load_all()`, R in `en_US.UTF-8`, using #118's reproduction varied one key at a time:

- **`pk_history_build()`** stops on a site, visit or replicate label of unknown encoding beyond ASCII. It stops only when that label is the first element of the key in the table's row order. It never stops on a taxon.
- **`pk_events_group()` and `pk_effort_tally()`** stop only on such a survey name. Neither stops on a site or a taxon.
- **The direct `order()` probe:** an accented first element of a second key passes.

| place | claim | verdict |
|---|---|---|
| `backlog.md` Verified line | the first step stops on a site, the other two on a survey, each the first key | holds |
| `backlog.md` batch 16 | stops when "the first element of the first key"; `pk_history_build()` "on a site so marked" | holds, but incomplete: visit and replicate labels stop it too. The remedy says "its text keys", which covers them |
| `backlog.md` batch 16, Order row 16, `task_plan.md` draft, #129 batch 16 | "a test and a mutation row for each step" | **Finding 1** |
| #129 opening, `task_plan.md` umbrella draft | "each step after the read takes a table whose site or taxon names carry accents" | **Finding 2** |
| `task_plan.md` top three, item 2 | "a survey with an accented site name stops" | true only of `pk_history_build()`, and only when that site is the table's first row; part of Finding 2 |
| `task_plan.md` "Decided at the gate" | a site in `pk_history_build()`, a survey in the other two | holds |
| #130 against #122, #123 and #125 | the gate questions, the measurement on the example bundle and #79's two surveys, the script needing a fixes file (`data-raw/history_units_measure.R:23,41-44`), #125 changing UTC-day text that #128 leaves (`R/pk_records_wi.R:55` and the article at PR head `5216b45`) | holds. "#122's body says its columns must be #123's" (`backlog.md` batch 17, `task_plan.md`) misattributes the claim: #122 says "the same rows, columns and calendar" as `pk_history_build()`, and it is #123's body that says the days-out matrix "must keep the same columns". The substance holds, so this is not a finding |
| #131 against #59 | seven decisions; split 2026-12-01 after #79 (closed); `repeat_visits` and `repeat_few`; every bundle in `inst/vignette-data/` held by `test-recovery-bundle.R` | holds: all 11 `.rds` files are read there |
| #132 | `CLAUDE.md` has "What each branch learned"; 6,529 words is the dated read | holds |
| #8's comment, `research/public.md` status line and step 9 | against #8's body ("Left: the registry row's `readme` ... `showcase` ... not needed to close this issue") | holds |
| Singles | #27's decision 3 indexes by position; #52 merged in PR #100; #121's title is PR #128's; #126 edits the reader #128 edits; #38 | hold |
| Lanes | #128 shares only the mutation table and `NEWS.md` with move 12 | holds (PR #128's file list). With move 13 it also shares `research/records.md`, the mutation table and `NEWS.md`, not only "the reader and article". Move 13 waits on #128 anyway, so nothing follows from this |
| Tables | 7 cells in every Moves row and every `## Order` row | holds |

## Findings

- **[severity: fragile]** `planning/backlog.md:311` (batch 16: "with a test and a mutation row for each step"), `planning/backlog.md:134` (Order row 16), `planning/active/task_plan.md:98,195,204` (the Order row and move 12's draft), and #129's live body. One test per step cannot reach every sort the fix must change.
  - **`pk_history_build()`** sorts the site key in two places:
    - `history_sorted()` (`R/pk_history_build.R:327`), on every path;
    - `order(pair$site, ...)` (`:250`), only with `visit = "replicate"`.
  - **`pk_effort_tally()`** sorts at `:56` only for `by = "visit"`, and at `:87` only for `by = "day"` or `"week"`.
  - **Measured.** With `history_sorted()` routed through `text_sorted()` and `:250` left alone, #118's reproduction passes with the default `visit = "visit"`, and with `visit = 7` and `replicate = TRUE`. The same table with `visit = "replicate"` still stops: "Character encoding must be UTF-8, Latin-1 or bytes".
  - **Why it matters.** Move 12 is `headless: likely`, with "At the gate: nothing". A plan that follows the batch writes one test per step from #118's reproduction. A fix that misses `:250` or `:87` then passes that test. The mutation row planted at the missed call site is not noticed, or no row is planted there at all. That is the same blind axis round 2 found for the survey key, one level down: the call site and its path.
  - **Fix.** Say "a test and a mutation row for each radix sort of a text key". Name the five call sites and the argument that reaches each: `pk_history_build.R:250` (`visit = "replicate"`), `:327`, `pk_events_group.R:59`, `pk_effort_tally.R:56` (`by = "visit"`) and `:87` (`by = "day"`). Put this in batch 16, Order row 16 and #129.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** #129's live body (its "If we do it" sentence) and its draft in `planning/active/task_plan.md` (move 12's umbrella, first line). Both say each step "takes a table whose site or taxon names carry accents", which implies each step refuses such names today. Measured:
  - No step stops on a taxon name of unknown encoding, whether it is asked for (`pk_history_build(x, "<accented taxon>")`), grouped (`pk_events_group()`) or tallied.
  - `pk_events_group()` and `pk_effort_tally()` do not stop on site names. What they refuse is a survey name, their first key.
  - The top-three line in `task_plan.md` ("a survey with an accented site name stops at a radix sort") holds only for `pk_history_build()`, and only when that site is the table's first row.
  - **Where it comes from.** This is #118's opening, copied (#118: "reads a table whose site or taxon names carry accents"). It is the copy round 2 judged to need no change.
  - **Why it matters.** #129 is the spec a headless plan session reads first. It names site and taxon as the keys to test, and round 2 measured that site-keyed tests of the other two steps pass against today's code. Batch 16 now says otherwise ("marks the key that step sorts first"), so the filed body and the backlog file disagree. It is the same kind of disagreement round 1 found between #118 and #129.
  - **Fix.** Edit #129's opening, and the draft in `task_plan.md`, to the measured case: a site, visit or replicate label in `pk_history_build()`, and a survey name in the other two. Drop "taxon".
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"
