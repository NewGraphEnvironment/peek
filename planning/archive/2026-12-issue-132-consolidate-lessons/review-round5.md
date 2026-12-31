## Checklist read

- `code-check.md` (the index loaded with the project instructions).
- The diff of commit `8bd550a`; `research/lessons_results.md` before and after it, read with line
  breaks folded and compared sentence by sentence by script; the lessons file at `7da2e43`.
- For the claims about code: `data-raw/recovery_mutate.R` (the check before the run, the choice of
  rows by id), `data-raw/check_time-split.R`, `data-raw/check_time.R`,
  `tests/testthat/test-recovery-bundle.R` (richness's range test), the help block of
  `R/pk_fit_richness.R`.
- The lines the commit added to `planning/active/findings.md` and `progress.md`. The four word
  counts were re-run with the research check and match; the 14 sentences of round 3's fixes were
  recounted from `950a1b6` and match. No earlier review file was read, so the "five findings" of
  round 4 is checked only against the changes the commit made.

## Findings

- **[severity: fragile]** `research/lessons_results.md`:109-112 (the lesson "A number a help page
  or article quotes has one producer"). The last clause, "; as richness's bundle test holds the
  numbers its help page quotes", is an example with no rule in front of it. The fix removed the
  over-wide "a bundle test holds each number a help page quotes" and took the action out with it:
  the rest of the lesson asks only for a producer and no second simulation, so a reader cannot
  tell that the quoted number is also to be held by a test. Put it as: "...beside a log of the
  same survey. Hold a quoted number with a test of its bundle, as richness's bundle test holds
  the numbers its help page quotes."
  - **Rule:** none

No other issue. The other five sentences agree with their sources and the code, and the
`findings.md` and `progress.md` lines agree with the tree.

## Set

Six sentences differ between `8bd550a~1` and `8bd550a`.

| # | sentence (first words) | verdict |
|---|---|---|
| 1 | "Before rows by id, check without running any that every edit's source..." | ok: the script counts each edit's source in its row's file, and narrows to the named rows before that check |
| 2 | "Before the runs, say in the plan which numbers may move..." | ok |
| 3 | "Before writing a word of the results, read `runs_compare.R origin/main`..." | ok |
| 4 | "A test file split in two is proved by its parsed code, results and mutation rows..." | ok: the code half is fixed to the three models, the row half runs only with both tables, `--compare` compares the results (folding a `-hard` suffix only) |
| 5 | "A number a help page or article quotes has one producer..." | finding above; its claim about richness is true (61 to 91, 86 to 97 and about three in four are each held in the range bundle's test) |
| 6 | "A seed chosen to show a case on a fit that stopped short..." | ok |
