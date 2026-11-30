## Checklist read

- `code-check-python.md`: read in full (nothing in this diff is Python).
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: their indexes, against the patterns this diff uses (`system2()` with `wait = FALSE`, `on.exit()` ordering, `commandArgs()`, `sh -c` with `$!`/`wait`, regex parsing of logs). Nothing spatial applies.
- `code-check.md`: the prose of the H3s under `## Mechanisms`, table rows skipped.
- The conventions repo `conventions/writing.md`: "State each claim by the code's definition", "Check that each guard covers the set its sentence names", "A number says what it is of, in the sentence that carries it".

## What was checked

**Numbers, recomputed from the logs** (`20261124_i63_recovery_mutate_workers4.txt`, `..._serial.txt`):
- Side by side: 19:22:57Z to 21:33:24Z = 130.45 min, so "2 hours 10 minutes" holds. Serial: 21:33:30Z to 02:02:02Z = 268.53 min, so "4 hours 29 minutes" holds.
- No-mutation runs: 18.0 and 17.9 min, so "18 minutes each" holds. Rows: 112.45 min side by side against 250.65 serial, so "112 against 251" holds. 268.5 / 130.45 = 2.06, so "2.1 times" holds.
- Sum of the rows' own seconds side by side: 448.5 min. Serial rows, timed by the gaps between stamps: 250.65 min. 448.5 / 250.65 = 1.79, so "1.79" holds, and CLAUDE.md's "about 1.8" holds.
- Rows over 60 s serial: 52, carrying 84.4% of the serial row time. Their ratios have median 1.662, minimum 1.193 and maximum 3.062, so "1.66 (1.19 to 3.06)" holds.
- Row seconds over 4: 112.13 min against 112.45, so "112.1 against 112.4" holds.
- 537 of 537 noticed and 422 of 436 red in both logs. The compare log says SAME.
- The 14 tests under none: 2 print + 2 names + 1 tagline + 8 same-seed + 1 `goccu()` = 14. Diffed against the 16 of `115ab9c`'s log, they are exactly those 16 less the two that later got rows. So "the fourteen tests the paragraph above names, and no other" holds, and public.md's kinds and counts hold.
- References log at `38da9ef`: both rows noticed. `keys-first` turns 1 test red and `refs-entry` turns 2. The `.bib` test is under none. "three of the four tests red" holds.
- `R/` from `06c5ff5` to `38da9ef`: comments only.
- `06c5ff5` descends from #14's merge `b899acc`, so "after #14 merged" holds.
- public.md status: of the ten rows, three are not met (references, readers, release), so "three of its ten" holds.

**The merge.** `git diff origin/main HEAD` on `research/public.md` and `research/recovery.md` holds only the branch's own additions. `main`'s changes since the base `4d14dbb` survive whole: public.md's header clause and references row, and recovery.md's references paragraph. Diffed from the branch's pre-merge `19e4259`, the branch's side is also intact, with round 4's four fixes applied. None of round 4's wordings survive ("2 hours 11", "fourteen kinds", "beside three others", "otherwise idle"). The only "211 minutes" left is multi-scale's dated record at recovery.md:575.

## Findings

- **[severity: claim, minor]** data-raw/logs/recovery_run/README.md (added lines 48–49) and research/recovery.md:1935 — the reference run is described as "`main`'s serial script, copied out of the tree", and the commit it was copied from is not named.
  - Why it matters: that script was `main` at `4d14dbb` (537 rows; unchanged from `b899acc` to `56ac773^1`; `4d14dbb` is also `06c5ff5`'s merge base). Since #67 merged, `main`'s script has 539 rows. A reader who re-runs "`main`'s serial script" at `06c5ff5` to reproduce the reference gets a different script, and it stops on #67's rows. Only `planning/active/findings.md` records which copy was used, and only by a digest of `mutations`.
  - Remedy: name it, for example "`main`'s serial script at `4d14dbb`".
  - **Rule:** CLAUDE.md "Evidence, Not Impressions", "Measure before you characterise" (a measurement carries the artifact it was taken from).

Nothing else found. Round 4's four fixes are correct, and the merge lost no text from either side.
