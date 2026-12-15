# Code check, round 3 (peek#121, `git diff 7c1ee06...HEAD`)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md, by heading, 4 read: "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "as.POSIXct on a Date pins UTC midnight; on a character it uses the machine zone"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "testthat counts an uncaught error under `error`, not `failed`". The other R headings, about 155, were not read: none names a tool or shape this diff uses beyond those.
- code-check-shell.md: no heading read (the diff has no shell); all headings not read.
- code-check-spatial.md: no heading read (longitude / 15 is arithmetic, no spatial library); all headings not read.
- code-check.md: the prose of every H3 under `## Mechanisms`, table rows and evidence blocks skipped.

Probes, in a detached scratch worktree at HEAD (c9f2658), since removed:
- The example bundle, read without and with `utc_offset = -6`, weekly deer history (`visit = 7`): dimensions 7 x 13 and 7 x 14; cells `NA` 1 and 7; cells with a detection 49 and 48; **weeks (columns) with a detection 13 and 13**.
- Every check but the two new ones is `identical()` with and without the offset on the example bundle, as the article's "changes no count in the tables above" says; `time_utc_offset` is `found` / `info` (8 of 8: -6), `time_offset_longitude` is `info` / `pass`.
- `pk_history_times()`'s new example runs (longitudes -84.03 to -84.00).
- `pk_records_check()` and `pk_events_group()` keep `utc_offset`; `pk_effort_tally(by = "day"/"week")` and `pk_history_build()` cut days by `floor(seconds / 86400)`, so UTC midnight, as the help says.
- A mutant moving the dates and timestamps to UTC before the drops and checks (the "move is the last step" claim) turns two tests red (the midnight/last-second test and "every check but the offset's is the same").

## Mechanism

Rounds 1 and 2 both came from prose about `utc_offset` written from the plan's description of the change rather than executed against the code: a sentence true of one branch or one subset (the offset left out; the steps that carry the column) stated of the whole population. The same mechanism also copies a number with its label from the plan's own table, which was never re-derived. Places it reaches, with a verdict each:

- NEWS bullet: each claim holds (rbind needs the column; a hand move no longer lifts the stop; checks named). OK.
- `pk_history_times()` help, "What it needs from a reader": qualified to the left-out case. OK. Its example runs. OK.
- `pk_records_wi()` help, "The cameras' clock" section, the checks paragraph, the `deployments` paragraph, `@param`, `@return`: each executed or read against the code. OK.
- `pk_records_wi()` help, first paragraph: "`start` and `end` are the deployment's dates as written, on the cameras' clock". **Finding 2.**
- `wi_checks()` comment, `wi_time()` comment, `wi_offset_read()` comment, the move's comment: OK (the 3.03 hours, min(2|o|, 24 - 2|o|), "2 to 10" all hold).
- Test comments: 5.6 hours behind at 84 W; 11.6 for the sign turned round; -1.61 / -1.59 against 84.00 to 84.02 W (fixture: -84.01, -84.02, -84, -84.01); 14 at 165 W is 1 hour from the sun, not 25; d2 at 5.75 gives 09:15; d2's end 2020-01-21 05:59:59; 24 minutes east of 90 W. All hold.
- Vignette "Which clock are the times on?": every number held by `stopifnot()`; "changes no count" probed true. OK.
- research/records.md, the column paragraph (lines 61-65): "A reader whose source does not say it ... marks every row `NA`". **Finding 2.**
- research/records.md, mapping rows and "Local time": qualified "where given". OK.
- research/records.md, "The cameras' clock" section: "weeks with a detection 48 where 49". **Finding 1.** The rest holds.

## Findings

- **[severity: fragile]** research/records.md:311 — "(cells not surveyed 7 where 1, weeks with a detection 48 where 49)" is false of the measurement it reports. Run on the example bundle, 48 and 49 are the **cells** (site-weeks) with a detection in the 7-site weekly deer history. Weeks with a detection are 13 on the cameras' clock and 13 with the offset. The label was copied from the plan's table (planning/active/task_plan.md:40, the same mislabel), and round 1's probe used the right word, "cells with a detection 49 / 48". A reader checking the public research file against the history would find no week count of 48 or 49. Say "cells with a detection 48 where 49".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/records.md:61-63 and R/pk_records_wi.R:14-15 (man/pk_records_wi.Rd:39-40) — two sentences describe the left-out branch as if it were the reader's whole behaviour. records.md: "A reader whose source does not say it, as a Wildlife Insights bundle does not, writes `start`, `end` and `time` as the clock read them and marks every row `NA`". But `pk_records_wi(utc_offset = -6)` is that reader on that source, and it writes UTC with no `NA` (probed: `anyNA(x$utc_offset)` is FALSE). The help's column paragraph says "`start` and `end` are the deployment's dates as written, on the cameras' clock". With an offset the returned `start` and `end` are UTC, and its pointer "(see the next section)" is attached only to `utc_offset`. `pk_history_times()`'s help already gets this right with "as [pk_records_wi()] does when its `utc_offset` is not given". Rounds 1 and 2 were the same shape: a claim true of one branch or subset, stated over the whole. Qualify both: "marks every row `NA` unless the caller gives the offset", and "on the cameras' clock, moved to UTC where an offset is given".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

index, diff and changed files read from file
