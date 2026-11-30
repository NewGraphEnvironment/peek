# Code-check round 2: #8 branch (round 1 fixes)

## Checklist read

- code-check-python.md: in full (index and the sections on subprocess, re, str handling).
- code-check.md: the prose of the Mechanisms H3s (guard that fails toward pass, probe is broken, one fact derived twice, guard's scope).
- code-check-shell.md: "Git plumbing calls whose default answers a different question".
- code-check-r.md, code-check-spatial.md: nothing applicable (no R/ code).

## Findings

- **[severity: fragile]** data-raw/public_scan.py:191-202 and research/public.md:81-82, 57, 131-133 -- `actions()` treats any failure of `gh run view --log` as "no log" (`except SystemExit: missing += 1`), and `run()` discards stderr on that path, so a rate limit, a 5xx or an auth lapse is indistinguishable from an expired log. The ledger then states the cause as fact ("GitHub no longer holds one"; "a run whose log GitHub no longer holds") without the run id or the error being recorded, and the conclusion line still says "Nothing is in the Actions logs" over 183 of 184. It is counted and printed, so not a silent pass, but the reason is unverified and the one unread run cannot be re-checked from the ledger. Fix: record the failing run id and stderr, treat only a "log not found"/expired response as missing, and make the ledger say "1 not read" unless the reason was confirmed.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** research/public.md:52 (row "the owner's login or a home path") -- round 1's finding that a home path written as the projects folder under `~` is not matched was answered only by deleting the three progress.md lines, not by the pattern or the row label. The tree still holds other `~/` paths (round 1 measured 9 tree lines, 20 history lines), counted as 0 by this row, so the label claims more than the count covers. Rename the row ("login or absolute home path") or widen the pattern; the flip's step 1 relies on it.
  - **Rule:** code-check.md "A proxy is not the property"

## Verified, no finding

- history(): `--format=%x00%H%n%B` split on `\0`: `chunk.partition("\n")` gives the sha and body; git never emits NUL in text output (binary diffs print "Binary files differ"), so the script's own source no longer splits. Hits4 history commit count (102 distinct SHAs) matches the ledger; the per-kind commit counts (51/31/7/30/32/8/1) match.
- GraphQL: `filteredCount` is a valid field on the filtered timelineItems connection and is what the check compares; reviews, review edits, review comments and their edits are all in `cut` and in `texts`; issues get an empty `revs` default so the loop is safe. Truncation fails loud.
- tree(): the unreadable-file exit is now fatal, as the ledger says.
- Ledger numbers against hits4.tsv: login row 49/30/(38-3=35)/0/3/15/0 matches (the 3 removed lines are the only active-planning tree hits, all login); tree distinct lines 248 less those 3 = 245, 205 in planning/archive; every other row matches per kind and surface.
- Names: no host, login, home path, first-user repo name or course/instructor text was added to research/, data-raw/ or planning/active/ outside the review files. The `chef`, `flick` mention in findings.md is already public-in-tree via CLAUDE.md.
