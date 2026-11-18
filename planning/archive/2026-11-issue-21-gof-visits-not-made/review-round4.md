# Code-check round 4 for #21 — round 3's fixes and what was committed after `7f61078`, at `ad69e6f`

Reviewed 2026-11-18, 20:16Z to 20:30Z, in a detached worktree of `ad69e6f` under the session
scratchpad (removed when done; nothing in the checkout was touched but this file). The
checkout's HEAD was `ad69e6f` and its tree clean when this was written.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the file's header and the prose of all 14 headings under "Mechanisms" (table
  rows skipped), and three stand-alone rules in full: "Documentation Staleness", "An assertion
  that matches an interpolated value cannot see the claim around it", "Do not edit files a
  long test run is reading". Not read: 21 (11 other stand-alone rules, 6 under Security, 4
  under Spreadsheets and PDFs).
- `code-check-r.md`: 4 read ("Read-back shape must match write-back shape", "Rscript reads a
  script as it runs, so never edit a script while a run of it is in flight", "Regenerated
  binaries churn git even when nothing changed", "`tolerance` in testthat is RELATIVE, so it
  pins a published figure far more loosely than it looks"). Not read: 118. Nothing under `R/`,
  `tests/` or `data-raw/*.R` changed since `7f61078`.
- `code-check-shell.md`: 2 read, for this review's own commands ("`git diff a..b` compares
  TIPS; a change on `a` shows up as the branch's", "`git worktree prune` deregisters every
  missing worktree in the repo, not only yours"). Not read: 70; the diff has no shell.
- `code-check-spatial.md`: none read (94); the diff has nothing spatial.

## Findings

Three, all in prose, none in code, tests, scripts, CSVs or logs. One is inside a round 3 fix.
A fourth is outside the lines this branch changed and is listed apart.

- **[severity: fragile]** `research/recovery.md:3-4` — the header's "every table but the
  penalised ones again on 2026-11-18, from the run logged for #21" is one table wider than the
  run. The file has nine tables. Eight sit between `<!-- table: -->` markers and are written
  by `data-raw/recovery_tables.R`: six from the run's CSVs (designs, list, flags, states, gof,
  starts) and the two penalised ones. The ninth, the rule table under "The boundary, and what
  a fit reports there" (`:206-228`, 21 rows), has no marker and is from no logged run:
  "**Produced by** three probes run for #19" (`:249`). Nothing on 2026-11-18 read it again.
  The sentence is true of the six: the tables script run in a copy at `ad69e6f` leaves the
  file byte-identical, and the CSVs are the 2026-11-18 log's. The file's older wording has the
  same looseness ("The tables here are that run", `:41-42`), which is why this reads as right;
  "every … but" names the set, and the set has a member the run did not make. "every table
  the script writes but the penalised ones" is true.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
  - INSIDE a round 3 fix: **yes** (fix 3, the header, commit `5983d70`).

- **[severity: fragile]** `data-raw/logs/bayesian_alignment/README.md:33` — "with every line
  the table cites renumbered". The table cites 53 lines and 23 of them moved and were
  renumbered (the rows citing `R/pk_fit_occupancy.R` from line 146 down, the four of
  `R/pk_diag_gof.R`, and `R/recovery-occupancy.R:224`); the other 30 (`R/utils.R`,
  `R/pk_diag_boundary.R`, `R/pk_diag_convergence.R`, `R/fit-object.R`, `R/recovery.R`,
  `R/pk_sim_occupancy.R`, the tests, `data-raw/recovery_run.R`, and four rows of
  `R/recovery-occupancy.R` and `R/pk_fit_occupancy.R:10`) are as they were at `9d854e8`. What
  the log shows is that every line the table cites was held to its anchor (53 rows for 53),
  which is how the research file's own header puts it ("every line the table cites, again").
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
  - INSIDE a round 3 fix: no (the entry came with `6c38154`).

- **[severity: fragile]** `research/recovery.md:449-450` — "beside three reviews, a package
  check and another run on the same machine". By the stamps in `planning/active/progress.md`
  and the logs, one of this branch's reviews ran inside the mutation run's 16:45:53Z to
  20:14:59Z: round 3 (16:49Z to 17:02Z). Round 1 was back at 16:32Z. Round 2 was back before
  `b7b5038` was committed at 16:45:44Z (its message records the round), nine seconds before
  the run's first stamp. Round 4 is this one, spawned after the run's last stamp. The package
  check (`devtools::check()` at `5983d70`, committed 17:04:30Z) and the other run (the planted
  defects, 16:48:38Z; the alignment check at 17:04:01Z makes it two) are inside. If the other
  two reviews were another session's on the same machine, none of the files this review was
  given records them. The sentence's point, that the time measures nothing about the table,
  stands either way; the count is what has no source.
  - **Rule:** code-check.md "One fact derived twice"
  - INSIDE a round 3 fix: no (the paragraph came with `ad69e6f`).

Outside the lines this branch changed (not counted in the enumeration; in the bullet round 3's
fix 2 edited on both sides of it):

- **[severity: fragile]** `research/bayesian_alignment.md:656` — "a count of the lines of code
  with one of four sets of words". `mentions` in `data-raw/bayesian_alignment_check.R:167-171`
  holds three (`likelihood_no_prior`, `aic`, `gof_chat`). It held four until `f141869` (#20,
  2026-11-16) took `no_site_state` out; the script's comment says so, and this sentence was not
  re-read. Older than this branch, the same mechanism round 3 named, and two lines from where
  the fix wrote "held by nothing".
  - **Rule:** code-check.md "One fact derived twice"
  - INSIDE a round 3 fix: no; beside one.

## Round 3's five fixes, each read

1. **`split`'s share of sites with no interval** (`research/recovery.md:298-299`): holds. The
   bullet gives the CSV's 0.9865 and says the table prints 0.987; `sprintf("%.3f", 0.9865)` is
   `0.987` here, and the bundle holds 0.9864985272. The sentence at `:151-152` now carries "at
   the five decimals the CSVs keep", which is the precision at which exactly four values moved.
   No third spelling of the share is left in any tracked file outside `planning/`.
2. **The two prose citations** (`research/bayesian_alignment.md:238`, `:249`, and the limits
   at `:650-660`): hold. `R/pk_fit_occupancy.R:337` is the start from the data, the line the
   citation named when it was written (`930ba63`, then `:289`). `R/recovery.R:194` is the line
   of the comment that says the sign of an eigenvalue decides, which is what the sentence
   cites it for. All 94 `file:line` citations in the file (53 table, 41 prose, 3 of the prose
   in short form) were resolved against `ad69e6f` by script: each of the 53 names its row's
   first anchor, and each of the 41 names a line that is some row's anchor or, for
   `R/recovery.R:194`, the comment. The new sentences say what the check does.
3. **The header and the "Produced by"** (`research/recovery.md:3-7`, `:324-327`, `:512-516`):
   the log names and the penalised sentence hold; the header's "every table" is finding 1.
4. **#38's body**: holds. Its first paragraph of "Problem" has both conditions, and its
   numbers are the findings' (2 and 1 of 60, 12 of 12, 374, 107 and 7 of 2,000, 12 of 12).
   #21's decision 2 and #11's stopping-rule bullet have both conditions too; #12 does not
   restate the rule.
5. **The alignment check's log**: as the brief says, the committed one names `6c38154` and a
   tree not as committed. Its md5 of the research file (`9e3643e7…`) is the file's at
   `5983d70` and `ad69e6f`, so what it checked is what is committed. Run here in the clean
   worktree of `ad69e6f` (20:24:49Z, 7 s): "the working tree is as committed", the same md5,
   27 quotes, 124 page citations, 34 numbers, 53 rows for 53 (aligned 31, differs 9, differs
   by design 4, no bearing 3, outside the books 6), 24 settings, 0 rows to change, PASS. That
   log is kept at
   `/private/tmp/claude-501/-Users-airvine-Projects-repo-peek/6088d69f-904e-49e3-985c-82bfd2f9f2c7/scratchpad/r4_alignment_check_clean_ad69e6f.txt`
   and differs from the committed one in its first three lines only.

## Checked and holds, beyond the table

- `data-raw/recovery_tables.R`, run in the copy at `ad69e6f`: "rewrote 8 tables", and
  `research/recovery.md` comes out byte-identical (`git status` clean after it).
- `git diff 9d854e8...ad69e6f` over the seven recovery CSVs: `recovery.csv` one value (`split`
  coverage of p, 0.948 to 0.949), `recovery_flags.csv` two (`split` optimiser 0.949 to 0.947,
  boundary 0.658 to 0.6585), `recovery_states.csv` one (`split` blank, 0.98648 to 0.9865),
  `recovery_gof.csv` two columns and one row added with the four earlier rows' values as they
  were; `recovery_designs.csv`, `recovery_starts.csv` and `recovery_penalised.csv` untouched.
- `diff` of the two logged runs (`20261117_02_…` against `20261118_…`): the three header
  stamps, the seconds each design took, `split`'s three shares (and the width of that
  column), the new scenario's two lines, the finish stamp. The fourth value prints as 0.9865
  in both, at the log's four decimals.
- `recovery_penalised.csv`'s unpenalised rows against `recovery.csv`, joined by design and
  quantity, all 27: they differ in `split`'s coverage only (0.949 against 0.948), and the
  boundary share of `recovery_flags.csv` against `boundary_psi` in `split` only (0.6585
  against 0.658).
- `inst/vignette-data/recovery_occupancy.rds` (`readRDS`): built at `7a4e84e`,
  2026-11-18T16:43:16Z; `gof` equals the CSV row for row (`ran` 200, 200, 200, 200, 0; the last
  row's rates `NA`); `split`: coverage 0.949, optimiser 0.9470, boundary 0.6585, blank
  0.9864985272.
- The mutation log against its paragraph: 232 mutations at `b7b5038`; baseline 200 tests, 0
  failed, 0 errors, 0 skipped; 232 of 232 noticed; 193 of 200 red; the 7 under none are the
  print test, the two naming tests, the tagline and the three seed tests; the six `gof-` rows
  of #21 are each NOTICED; each of the four tests #21 added has a `red:` line (3, 3, 1 and 2).
- Nothing under `R/`, `tests/` or in `data-raw/recovery_mutate.R` differs between `b7b5038`
  and `ad69e6f`; between `7a4e84e` and `ad69e6f` the only change under `R/` is to roxygen
  comments. `data-raw/bayesian_alignment_check.R` has the md5 the planted-defects log names
  (`ebd32efb…`) at `7f61078`, `6c38154`, `5983d70` and `ad69e6f`.
- `data-raw/logs/recovery_run/README.md:47`, "nothing else moved against `20261117_02_…`":
  true of the log it describes. The run's CSV moved in a fourth value, which the log's four
  decimals do not show and `research/recovery.md:151` gives. Not a finding; "in this log"
  would make the two sentences read as one count.

## The enumeration

Every number, date, commit, issue number, file name, log name, line citation and count in the
lines `git diff 9d854e8...ad69e6f` added or changed in the four files, taken from the
word-level diff. Where a line changed only in its citation, the rest of the line is not an
item: it is byte-identical to `9d854e8` (rows B28 and B29 say what holds it).

**Size: 140 items. 133 hold, 4 hold on a condition that is not yet met at `ad69e6f` (marked
`holds*`: the PWF is not archived and #21 is open until the merge), 3 fail (R2, R44, A5: the
three findings), 0 unchecked.** One row (B28) holds by the check's PASS and was not re-read
page by page here.

### `research/recovery.md` (48)

| # | item, at its line | source | verdict |
|---|---|---|---|
| R1 | `2026-11-16`, first verified (`:3`) | the logs dated `20261116_*` in `data-raw/logs/recovery_run/` | holds |
| R2 | "every table but the penalised ones again on 2026-11-18, from the run logged for #21" (`:3-4`) | 8 marked tables, 6 from the run's CSVs (script reproduces the file); the unmarked #19 table at `:206-228` is from probes | FAILS for one table of seven (finding 1) |
| R3 | `#20` "(the state of a site with no detection)" (`:5-6`) | `gh issue view 20`: "Carry the probability that a site holds the species on the fit", closed | holds |
| R4 | `#21` "(a goodness-of-fit check that says when it does not apply; #38 for what it left open)" (`:6`) | `gh issue view 21`, `38`: both open, titles on the subject | holds |
| R5 | `#35` "(one design's numbers are the machine's)" (`:7`) | `gh issue view 35`: the two machines, `split` | holds |
| R6 | `0.949`, `split` coverage of p, in the designs table (`:81`) | `recovery.csv` 0.949; log 0.949; bundle 0.949 | holds |
| R7 | `0.6585`, the headline row (`:142`) | `recovery_flags.csv` `split` `boundary: psi` 0.6585; log 0.6585 | holds |
| R8 | `0.947`, the optimiser's code (`:142`) | `recovery_flags.csv` 0.947; log 0.9470 | holds |
| R9 | `0.949`, coverage (`:143`) | as R6 | holds |
| R10 | "from the second machine" (`:149`) | #35's table, second column (0.949, 0.947, 0.6585), is this run's | holds |
| R11 | "the run logged for #21 on 2026-11-18, at `7a4e84e`" (`:149-150`) | log header: started 2026-11-18T16:15:49Z, commit `7a4e84ee…` | holds |
| R12 | "the run logged for #20 on the first" (`:150`) | `20261117_02_recovery_run_occupancy.txt`: 0.948, 0.949, 0.658, the first machine's three | holds |
| R13 | "these three shares and the share of `split`'s sites with no interval … are what moved, and nothing else did at the five decimals the CSVs keep" (`:150-152`) | the CSV diff above: four values, and `recovery_gof.csv`'s additions | holds |
| R14 | `0.9865`, "where it was `0.98648`" (`:151`) | `recovery_states.csv` at `ad69e6f` and at `9d854e8` | holds |
| R15 | "still from the first machine … reads 0.658 and 0.948" (`:152-153`) | `recovery_penalised.csv` `split`, `ml`: `boundary_psi` 0.658, coverage 0.948; tables at `:543`, `:569` | holds |
| R16 | `#35` "is about this" (`:153`) | #35's body | holds |
| R17 | `0.947` in the flags table (`:175`) | generated; `recovery_flags.csv` | holds |
| R18 | `0.987` in the states table (`:282`) | generated from the CSV's 0.9865 (accepted: the second rounding) | holds |
| R19 | `0.9865`, and "the table, which rounds the CSV's five decimals again, prints 0.987" (`:298-299`) | `recovery_states.csv`; `share()` in `recovery_tables.R` is `sprintf("%.3f", x)` on the CSV's value | holds |
| R20 | `data-raw/logs/recovery_run/20261118_recovery_run_occupancy.txt` (`:325`) | exists; "wrote research/recovery_states.csv" | holds |
| R21 | "first logged for #20, in `20261117_02_recovery_run_occupancy.txt`" (`:325-326`) | the first log with state blocks (12); the four logged runs before it have none | holds |
| R22 | the gof table: the column "the check ran on", `200` four times, and the fifth row (100 sites, 5 visits, psi 0.5, p 0.4, 200, 0, 99, not run) (`:336-342`) | generated; `recovery_gof.csv`; bundle; log | holds |
| R23 | "fourth" scenario, with 0, 15 and 4 of 40 (`:349`) | `closure` is fourth in `recovery_gof_occupancy()`; the test reads `holds`, `differs`, `closure` and its comment has 0, 15, 4 | holds |
| R24 | `#21` (`:351`) | the issue | holds |
| R25 | "the fifth scenario" (`:352`) | `stops` is fifth and last | holds |
| R26 | "rejected 40 of 40 (seed 61, 39 simulated surveys each, on the code before #21's change" (`:354`) | `planning/active/findings.md:110-116`, tree at `457a297` | holds |
| R27 | "12 of 12 at seed 12 for #18's review" (`:354-355`) | #18's archived findings, `set.seed(12)`, "0.025 twelve times" | holds |
| R28 | the rule, both conditions (`:359-360`) | `occupancy_stopped()`: `any(after) && !any(after & !is.na(y))` | holds |
| R29 | "2,000 surveys each … half the sites visited once and half twice (seed 71)" (`:361-362`) | findings `:119-126` | holds |
| R30 | "psi 0.3 and a detection of 0.3 … 374 surveys of 30 sites, 107 of 60 and 7 of 120" (`:362-363`) | findings `:125-126` | holds |
| R31 | "psi 0.5 and a detection of 0.4 in 2 of 60 sites" (`:363-364`) | findings `:127-128`: 2 of 2,000 surveys of 60 sites | holds |
| R32 | "12 stopped surveys … (seed 72), all 12 were run and all 12 rejected" (`:364-366`) | findings `:133-143` | holds |
| R33 | "None of the twelve recovery designs and none of the other four scenarios … in 200 surveys each, which the tests hold" (`:366-367`) | `test-recovery-occupancy.R:329-343`; 12 designs, 4 scenarios | holds |
| R34 | `#38` (`:368`) | the issue | holds |
| R35 | "the probes in #21's findings, archived under `planning/archive/` with issue 21", and `data-raw/recovery_run.R` (`:370-371`) | the findings are in `planning/active/` at `ad69e6f` | holds* (once archived) |
| R36 | "#21 added six rows", and the six said in words (`:442-445`) | `recovery_mutate.R`: `gof-skip-never`, `-any-missing`, `-only-pure`, `-none-left`, `-default`, `gof-scenario-no-stop` | holds |
| R37 | "At `b7b5038` on 2026-11-18" (`:446`) | mutation log header | holds |
| R38 | "all 232 defects were noticed" (`:446`) | log: "232 of 232 mutations noticed"; 224 + 2 + 6 | holds |
| R39 | `data-raw/logs/recovery_run/20261118_recovery_mutate_occupancy.txt` (`:447`) | exists | holds |
| R40 | "193 of the suite's 200 tests turned red" (`:447-448`) | log | holds |
| R41 | "The 7 that did not are the seven above" (`:448`) | the log's seven names against `:409-411` (1, 3, 2, 1) | holds |
| R42 | "each test #21 added goes red under a row" (`:448-449`) | four tests added; `red:` lines 3, 3, 1, 2 | holds |
| R43 | "3 hours 29 minutes by its own stamps" (`:449`) | 16:45:53Z to 20:14:59Z is 3 h 29 min 6 s | holds |
| R44 | "beside three reviews, a package check and another run" (`:449-450`) | progress.md: one review inside the stamps; the check and the run are | FAILS on "three" (finding 3) |
| R45 | "Three guards of #21 … shown red by hand, in its archive" (`:451`) | progress.md `:71-73`, `:84-87` | holds* (once archived) |
| R46 | "on seven wrong bundles" (`:452`) | progress.md `:84-87` lists seven | holds |
| R47 | "the bundle test's three new assertions, on three" (`:452-453`) | the test's diff: three `expect_identical`; progress.md `:71-73` | holds |
| R48 | "`research/recovery.csv`'s as it stood when they were logged … since the run for #21 … `split`'s row there differs … (#35)" (`:514-516`) | the join above: `split` only | holds |

### `research/bayesian_alignment.md` (75)

| # | item | at | source | verdict |
|---|---|---|---|---|
| B1 | `2026-11-16`, first verified | `:3` | the logs dated `20261116_*` | holds |
| B2 | "again on 2026-11-18 after #21" | `:3-4` | the 20261118 logs; the clean run here | holds |
| B3 | "the goodness-of-fit rows, and every line the table cites" | `:3` | 53 rows for 53, PASS | holds |
| B4 | `#21` | `:4` | the issue | holds |
| B5 | "#21 … are done" | `:13-14` | #21 is open until the merge closes it | holds* (at the merge) |
| B6 | "what #21 left open is #38" | `:14` | #38, open | holds |
| B7 | "Nine more rows differ", "those nine" | `:45`, `:47` | 9 rows end in `differs`; the check's tally | holds |
| B8 | "open as #38" | `:48` | #38, open | holds |
| B9 | "Nothing now." | `:50` | 0 rows `should change`; the check | holds |
| B10 | "Six rows were here and are settled" | `:50-51` | 1 (#21), 1 (#20), 2 (#22), 2 (#19) in the paragraph; #18's archive README, "should change 6" | holds |
| B11 | "One was changed by #21", "The other five" | `:51`, `:56` | as B10 | holds |
| B12 | `#38` | `:56` | the issue | holds |
| B13 | the rule, both conditions, in five places | `:53-54`, `:270-271`, `:294-295`, `:474`, `:521-522` | `occupancy_stopped()` | holds |
| B14 | "changed by #21, and still **differs**" | `:289-290` | the row's verdict | holds |
| B15 | `research/recovery.md` "has what was measured at its edges" | `:297-298` | `research/recovery.md:359-368` | holds |
| B16 | `#38` | `:299` | the issue | holds |
| B17 | the row `gof_keeps_missing`: "Since #21", `#38`, verdict `differs` | `:474` | the code; the check | holds |
| B18 | "A fifth, where visits stop at a detection … (#21)" | `:507` | `recovery_gof_occupancy()` | holds |
| B19 | "The third is settled as well (#21, 2026-11-18)" | `:521` | third after #19 and #20; the branch's commits are of that date | holds* (at the merge) |
| B20 | `#38` | `:524` | the issue | holds |
| B21 | `gof_skip`, "since #21" (#11's paragraph) | `:592-593` | `NAMESPACE`: `S3method(gof_skip,default)`, `(gof_skip,pk_occupancy)` | holds |
| B22 | `gof_skip`, "since #21" (#12's paragraph) | `:609-610` | as B21 | holds |
| B23 | "the line a table row cites moves, or a line a row is anchored to changes" | `:650-651` | the check, `:571-590`; planted cases "an anchor cited on the wrong line", "an anchor that is no line of the code" | holds |
| B24 | "two had gone stale" | `:659` | `7f61078..5983d70`: `:289` to `:337`, `R/recovery.R:131` to `:194` | holds |
| B25 | "corrected on 2026-11-18" | `:659` | `5983d70`, 2026-11-18T17:04:30Z | holds |
| B26 | "when each was read against the code" | `:659-660` | all 41 prose citations resolve at `ad69e6f` | holds |
| B27 | numbers in replaced prose: `0.2815`; `0.040`, `0.545`; "200 such surveys", `0.505`, `0.5`, `0.945`, "12 of 12" | `:45`, `:276`, `:292-293` | `recovery_flags.csv` (`low_p`); `recovery_gof.csv`; #18's findings (seed 11: 0.5054, 0.945; seed 12) | holds |
| B28 | the unchanged text of the 23 renumbered rows (pages, quotes, probe numbers) | `:460-509` | byte-identical to `9d854e8` apart from the citation; the check's PASS (124 pages, 34 numbers) | holds, by the check |
| B29 | `0.040`, `0.545`, `1.000`, `0.130`, "99 simulated surveys", in the row that gained a sentence | `:507` | `recovery_gof.csv` | holds |
| B30 | `#23`, `#22`, `#19`, `#20`, each with its subject | `:12-13` | `gh issue view`: each closed, each on the subject | holds |
| B31 | `R/pk_fit_occupancy.R:146` | `:103` prose | ``pk_fit_occupancy <- function(y, psi = ~1, p = ~1, site = NULL, visi...`` | holds |
| B32 | `R/pk_fit_occupancy.R:275` | `:127` prose | ``d_psi$x_mean <- colMeans(d_psi$x)`` | holds |
| B33 | `R/pk_fit_occupancy.R:494` | `:170` prose | ``sum(psi[i] * lik + (1 - psi[i]) * all(h == 0))`` | holds |
| B34 | `R/pk_fit_occupancy.R:436` | `:172` prose | ``eta <- drop(d$psi$x %*% b_psi) + rowSums(log_miss * made)`` | holds |
| B35 | `R/pk_fit_occupancy.R:346` | `:208` prose | ``unmarked::occu(d$frame$formula, data = umf, se = TRUE)`` | holds |
| B36 | `R/pk_fit_occupancy.R:369` | `:238` prose | ``if (length(fits) == 2 && nll[["data"]] < nll[["default"]] - margin)...`` | holds |
| B37 | `R/pk_fit_occupancy.R:337` | `:238` prose | ``if (!is.na(i_psi0)) from_data[i_psi0] <- stats::qlogis(clamp(mean(d...`` | holds |
| B38 | `R/pk_fit_occupancy.R:466` | `:241` prose | ``diagnostics_row("sites_with_detection", detected, 1, detected >= 1),`` | holds |
| B39 | `R/recovery.R:194` | `:249` prose | ``# designs are left out: their fits sit at psi = 1, where the sign o...`` | holds |
| B40 | `R/pk_fit_occupancy.R:496` | `:268` prose | ``total <- total + sum((observed - expected)^2 / expected) + (length(...`` | holds |
| B41 | `R/pk_fit_occupancy.R:539` | `:269` prose | ``sim <- pk_sim_occupancy(nrow(y), ncol(y), psi = fit$fitted$psi, p = p)`` | holds |
| B42 | `R/pk_fit_occupancy.R:541` | `:270` prose | ``sim[is.na(y)] <- NA_integer_`` | holds |
| B43 | `R/pk_diag_gof.R:74` | `:272` prose | ``fitted_sim <- tryCatch(gof_refit(fit, y_sim), error = function(e) N...`` | holds |
| B44 | `R/pk_diag_gof.R:81` | `:274` prose | ``p_value <- (1 + sum(simulated[ok] >= observed)) / (sum(ok) + 1)`` | holds |
| B45 | `R/pk_diag_gof.R:57` | `:275` prose | ``pk_diag_gof <- function(fit, nsim = 199, alpha = 0.05) {`` | holds |
| B46 | `R/pk_diag_gof.R:83` | `:276` prose | ``"chi-square %.1f, c-hat %.2f, %d simulated surveys", observed, obse...`` | holds |
| B47 | `R/pk_fit_occupancy.R:218` | `:386` prose | ``if (length(bad <- intersect(vars_psi, names(visit)))) {`` | holds |
| B48 | `R/pk_fit_occupancy.R:179` | `:386` prose | ``if (!is.null(attr(stats::terms(part[[2]]), "offset"))) {`` | holds |
| B49 | `R/pk_fit_occupancy.R:263` | `:387` prose | ``made <- as.vector(t(!is.na(y)))`` | holds |
| B50 | `R/pk_fit_occupancy.R:247` | `:389` prose | ``if (length(site_used) && anyNA(site[site_used])) {`` | holds |
| B51 | `R/pk_fit_occupancy.R:182` | `:432` prose | ``if (any(c("\|", "\|\|") %in% all.names(part[[2]]))) {`` | holds |
| B52 | `R/pk_fit_occupancy.R:403` | `:435` prose | ``aic = 2 * m@negLogLike + 2 * length(key),`` | holds |
| B53 | `R/pk_fit_occupancy.R:146` | `:460` table row | ``pk_fit_occupancy <- function(y, psi = ~1, p = ~1, site = NULL, visi...`` | holds |
| B54 | `R/pk_fit_occupancy.R:275` | `:462` table row | ``d_psi$x_mean <- colMeans(d_psi$x)`` | holds |
| B55 | `R/pk_fit_occupancy.R:346` | `:463` table row | ``unmarked::occu(d$frame$formula, data = umf, se = TRUE)`` | holds |
| B56 | `R/pk_fit_occupancy.R:369` | `:466` table row | ``if (length(fits) == 2 && nll[["data"]] < nll[["default"]] - margin)...`` | holds |
| B57 | `R/pk_fit_occupancy.R:337` | `:467` table row | ``if (!is.na(i_psi0)) from_data[i_psi0] <- stats::qlogis(clamp(mean(d...`` | holds |
| B58 | `R/pk_fit_occupancy.R:466` | `:471` table row | ``diagnostics_row("sites_with_detection", detected, 1, detected >= 1),`` | holds |
| B59 | `R/pk_fit_occupancy.R:496` | `:472` table row | ``total <- total + sum((observed - expected)^2 / expected) + (length(...`` | holds |
| B60 | `R/pk_fit_occupancy.R:539` | `:473` table row | ``sim <- pk_sim_occupancy(nrow(y), ncol(y), psi = fit$fitted$psi, p = p)`` | holds |
| B61 | `R/pk_fit_occupancy.R:541` | `:474` table row | ``sim[is.na(y)] <- NA_integer_`` | holds |
| B62 | `R/pk_diag_gof.R:74` | `:475` table row | ``fitted_sim <- tryCatch(gof_refit(fit, y_sim), error = function(e) N...`` | holds |
| B63 | `R/pk_diag_gof.R:81` | `:476` table row | ``p_value <- (1 + sum(simulated[ok] >= observed)) / (sum(ok) + 1)`` | holds |
| B64 | `R/pk_diag_gof.R:57` | `:477` table row | ``pk_diag_gof <- function(fit, nsim = 199, alpha = 0.05) {`` | holds |
| B65 | `R/pk_diag_gof.R:83` | `:478` table row | ``"chi-square %.1f, c-hat %.2f, %d simulated surveys", observed, obse...`` | holds |
| B66 | `R/pk_fit_occupancy.R:403` | `:496` table row | ``aic = 2 * m@negLogLike + 2 * length(key),`` | holds |
| B67 | `R/pk_fit_occupancy.R:218` | `:497` table row | ``if (length(bad <- intersect(vars_psi, names(visit)))) {`` | holds |
| B68 | `R/pk_fit_occupancy.R:286` | `:498` table row | ``d_p <- design_build(p, drop_unused(long[rows_p, , drop = FALSE]))`` | holds |
| B69 | `R/pk_fit_occupancy.R:179` | `:499` table row | ``if (!is.null(attr(stats::terms(part[[2]]), "offset"))) {`` | holds |
| B70 | `R/pk_fit_occupancy.R:263` | `:500` table row | ``made <- as.vector(t(!is.na(y)))`` | holds |
| B71 | `R/pk_fit_occupancy.R:247` | `:501` table row | ``if (length(site_used) && anyNA(site[site_used])) {`` | holds |
| B72 | `R/pk_fit_occupancy.R:494` | `:502` table row | ``sum(psi[i] * lik + (1 - psi[i]) * all(h == 0))`` | holds |
| B73 | `R/pk_fit_occupancy.R:436` | `:503` table row | ``eta <- drop(d$psi$x %*% b_psi) + rowSums(log_miss * made)`` | holds |
| B74 | `R/recovery-occupancy.R:224` | `:507` table row | ``differs = list(what = "detection differs among sites", sites = 100,...`` | holds |
| B75 | `R/pk_fit_occupancy.R:182` | `:509` table row | ``if (any(c("\|", "\|\|") %in% all.names(part[[2]]))) {`` | holds |

For B31 to B75 the source column is the line of code the citation names at `ad69e6f`, cut at
67 characters. B31 to B52 are the 22 prose citations that changed; B53 to B75 the 23 table
rows'. Each prose line is the anchor of the row its sentence is about, or for B39 the comment
its sentence cites.

### `data-raw/logs/recovery_run/README.md` (10)

| # | item, at its line | source | verdict |
|---|---|---|---|
| L1 | `20261118_recovery_run_occupancy.txt` (`:43`) | exists | holds |
| L2 | "the run for peek#21" (`:43`) | log header, commit `7a4e84e` on the branch of #21 | holds |
| L3 | "a fifth goodness-of-fit scenario whose visits stop at a site's first detection" (`:43-44`) | the log's fifth `gof:` block | holds |
| L4 | "the check ran on none of its 200 surveys" (`:44-45`) | log: "the check was not run on any of 200 surveys" | holds |
| L5 | "the four before it are as they were" (`:45`) | the two logs: 0.040, 0.545, 1.000, 0.130 and the four medians | holds |
| L6 | "the second of the two machines of peek#35" (`:45-46`) | #35's second column | holds |
| L7 | "the three shares of `split` … read as that issue gives them for it" (`:46-47`) | #35: 0.949, 0.947, 0.6585; the log: 0.949, 0.9470, 0.6585 | holds |
| L8 | "nothing else moved against `20261117_02_…`" (`:47`) | `diff` of the two logs | holds, of the log (see the note above) |
| L9 | `20261118_recovery_mutate_occupancy.txt` "is the full table on that code" (`:48`) | 232 mutations at `b7b5038`; `R/` differs from `7a4e84e` in roxygen comments only | holds |
| L10 | "with six rows for peek#21" (`:48-49`) | `recovery_mutate.R`; six `gof-` rows NOTICED | holds |

### `data-raw/logs/bayesian_alignment/README.md` (7)

| # | item, at its line | source | verdict |
|---|---|---|---|
| A1 | `20261118_bayesian_alignment_check.txt` (`:31`) | exists | holds |
| A2 | "after #21 made the goodness-of-fit check say when it does not apply" (`:31-32`) | the log's commit is on the branch, after `9f56541` | holds |
| A3 | "the row `gof_keeps_missing`, now `differs`" (`:32`) | the row; the log's "differs 9" | holds |
| A4 | "no row left that should change" (`:32-33`) | the log: "What should change: 0 rows, 0 named" | holds |
| A5 | "with every line the table cites renumbered" (`:33`) | 23 of the 53 moved and were renumbered | FAILS as worded (finding 2) |
| A6 | `20261118_bayesian_alignment_check_planted-defects-gof-skip.txt` (`:34`) | exists; 104 defects, 104 as expected | holds |
| A7 | "the planted defects run again on that code" (`:34-35`) | HEAD `7f61078`, the check's md5 as committed; nothing under `R/` since | holds |

## What this round did not do

- It did not re-read a page of either book, or the article, or re-run the recovery or the
  mutation run; it read their logs.
- It did not run the package's tests. Nothing they read has changed since round 3 ran them.
