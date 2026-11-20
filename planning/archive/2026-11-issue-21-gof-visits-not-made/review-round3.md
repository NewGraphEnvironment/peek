# Code-check round 3 for #21 — the branch at `7f61078` against `9d854e8`

Reviewed 2026-11-18, 16:49Z to 17:02Z, in a detached worktree of `7f61078` under the session
scratchpad (removed when done; nothing else in the checkout was touched). The checkout's HEAD
moved to `6c38154` while this ran; finding 5 says what that commit changes.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and
  "Documentation Staleness", "An assertion that matches an interpolated value cannot see the
  claim around it", "Do not edit files a long test run is reading". Not read: 21 (11 other
  stand-alone rules, 6 under Security, 4 under Spreadsheets and PDFs).
- `code-check-r.md`: 10 read ("Read-back shape must match write-back shape", "Tests that
  silently do not run", "`expect_gt()` and friends take no `info` argument", "`ifelse()` with
  an all-NA test returns a logical vector", "Rscript reads a script as it runs", "Regenerated
  binaries churn git", "A `skip_if_not()` skips only its own `test_that()` block", "Under
  `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `data-raw/`
  script must load the source tree", "Moving prose into a code chunk hides it"). Not read: 112.
- `code-check-shell.md`: none read (72); the diff has no shell.
- `code-check-spatial.md`: none read (94); the diff has nothing spatial.

## The mechanism behind round 1's finding

One fact with one home in the code, retyped by hand in prose that nothing reads back against
that home. The rule is two conditions in `occupancy_stopped()` (`any(after) && !any(after &
!is.na(y))`); each sentence that restates it is a compression, and a compression can drop a
condition and still read as correct. The repo's guards hold what is generated or anchored (the
tables from the CSVs, the article's numbers through `stopifnot()`, the first anchor of each
table row, the bundle's fields). They do not hold a hand-typed sentence, a hand-typed number
beside a generated table, a `file:line` in prose, or the name of the log that produced a file.
Round 1 found the first kind. The other three kinds are where this round's findings are.

Every place it reaches, and what each showed:

| what is retyped | where | verdict |
|---|---|---|
| the rule, both conditions | `R/pk_fit_occupancy.R:27-29` and `:515-517`; `R/pk_diag_gof.R:23-25`; `man/pk_diag_gof.Rd:45-47`; `man/pk_fit_occupancy.Rd:68-70`; `NEWS.md:10`; `vignettes/occupancy.Rmd:656-657`; `research/recovery.md:355-356`; `research/bayesian_alignment.md:53-54`, `:270-271`, `:294-295`, `:474`, `:521-522`; `tests/testthat/test-pk_diag_gof.R:127-129`; issue #21's body, decision 2 | each has both |
| the rule, one condition | the note string, `R/pk_fit_occupancy.R:530` (a reason given only when the rule fired, so true where shown); the test's title, `test-pk_diag_gof.R:130` (its cases hold the second) | hold |
| the rule, one condition | issue #38's body, "Problem", first sentence | finding 4 |
| the protocol, not the rule | `CLAUDE.md:100-103`; `R/recovery-occupancy.R:217-219`; `data-raw/recovery_run.R:127`; the six `what` strings in `data-raw/recovery_mutate.R:794-828`; `research/recovery.md:347-349`; the `heterogeneity_case` row | hold |
| the scenario's facts (100 sites, 5 visits, psi 0.5, detection 0.4; 200 surveys; 99 each; five scenarios, `stops` last) | typed once, in `recovery_gof_occupancy()`; the CSV, the bundle, the table and the log read it; the probes in `planning/active/findings.md` use the same four numbers | hold |
| measured numbers in prose | 40 of 40 (seed 61), 12 of 12 (seed 12, and #18's own probe at seed 12), 374, 107, 7 and 2 of 2,000 (seed 71), 12 run and 12 rejected (seed 72), 0 of 200, the four earlier rates, 0, 15 and 4 of 40, "twelve designs", "other four scenarios" | each matches its producer |
| the four values of `split` that moved | `research/recovery.md:138-150`, `:172-173`, `:279`, `:295` | finding 1 |
| counts a file states of itself | 53 rows, nine `differs`, four by design, six settled (1 by #21, 1 by #20, 2 by #22, 2 by #19), 0 to change | hold, by count and by the check |
| `file:line` in the alignment file | 53 table rows; 41 in prose, three of them short forms (`` `:289` ``, `` `:35` ``, `` `:46` ``) | table holds; finding 2 |
| which run or issue produced a thing | `research/recovery.md:3-11`, `:146-150`, `:321-322`, `:366-367`; the alignment file's header; #35, #38 | finding 3; the rest hold |

## Findings

- **[severity: fragile]** `research/recovery.md:279`, `:295` (and `:148`) — after the re-render
  the same share is printed three ways. `split`'s share of sites with no interval is `0.987`
  in the states table (`:279`), `0.986` in the bullet under it (`:295`, "0.986 of those sites
  have no interval") and `0.9865` in the `split` paragraph (`:148`). Before this run all three
  places agreed. The run's value is 0.986498527 (`bundle$states`), which is 0.986 to three
  decimals; `round_cols()` writes 0.9865 to the CSV and `recovery_tables.R` then prints
  `sprintf("%.3f", 0.9865)`, which is `0.987`. So the table's figure is the one that is off,
  by rounding twice, and the bullet under it was not re-read against the table
  (`recovery_tables.R`'s header: "The prose is not rewritten: read it against the tables after
  a new run"). The least change is for `:295` to say 0.9865 as `:148` does. The second
  rounding is older than this branch; it shows now because this run's value sits on a half at
  the CSV's precision.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** `research/bayesian_alignment.md:238` — the second citation in
  "(`R/pk_fit_occupancy.R:369`, `:289`)" was left when its neighbour was renumbered, and names
  the wrong line. At `7f61078` line 289 is `x_all <- matrix(0, n_site * n_visit, ...)`, the
  detection design. The pair was 321 and 289 when written (`0edc83c`), 32 lines apart; the
  line 32 above 369 is 337, `if (!is.na(i_psi0)) from_data[i_psi0] <- ...`, the start from the
  data, which is what the sentence describes and what the `start_from_data` row cites. It has
  been stale since #19 and #20 moved the file; this branch edited the line, ticked "every
  `file:line` that moved renumbered", and its progress note says the citations the check did
  not list "sit above the edits and stand", which is not so for this one. A short form
  (`` `:289` ``) is not found by a search for `path:line`. Nothing holds it: the check passes
  with it wrong (run here in a clean worktree of `7f61078`: PASS). Two more of the same kind
  that this diff did not touch, for the same sweep: `:249` cites `R/recovery.R:131`, which is
  `}))`, where the platform comment is at `R/recovery.R:193-196`; and `:650`, "The check fails
  when a cited line moves or changes", is true of the first anchor of each table row only. The
  header's "every line the table cites" (`:3`) is worded to the table and holds.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/recovery.md:321-322`, `:3-5` — the file names a run that no
  longer produced what it is named for. "**Produced by** `data-raw/recovery_run.R`
  (`research/recovery_states.csv`, log `...20261117_02_recovery_run_occupancy.txt`)":
  `recovery_states.csv` at `7f61078` was written by the 2026-11-18 run
  (`20261118_recovery_run_occupancy.txt`, "wrote research/recovery_states.csv"), on the other
  machine, and its `split` row is not the 2026-11-17 run's (0.9865, was 0.98648). The header
  still reads "**Verified:** 2026-11-16" and its issues stop before #20 and #21, while every
  table below it is the 2026-11-18 run and the body cites #21, #35 and #38. The alignment
  file's header was brought up to date for the same change; this one was not.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** issue #38's body, "Problem", first sentence (outside the diff; the
  place round 1's fix did not reach) — "#21 made the check say when it does not apply: with no
  site visited after its first detection, the `gof` row is not run." That is round 1's finding
  again: one of the two conditions. A survey with every visit made and every first detection
  on the last occasion fits the sentence, and its check runs. The body was filed before round
  1 came back; #21's own body (decision 2) has both conditions. The numbers in #38's body
  (2 and 1 of 60, 12 of 12, 374, 107 and 7, 12 of 12) match `planning/active/findings.md`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `data-raw/logs/bayesian_alignment/20261118_bayesian_alignment_check.txt:2-3`
  — at `7f61078` the log is of commit `7287d3a` with `data-raw/bayesian_alignment_check.R` and
  `research/bayesian_alignment.md` both modified, the two files it is the evidence for. The
  directory's README: "only a log that says they were [as committed] is evidence for that
  commit". The research file's md5 in the log is the committed file's, so the content checked
  was the content committed. `6c38154`, after this review's commit, replaces it with a run at
  `7f61078`; that one still says "NOT as committed", for two untracked logs the check does not
  read. A run in a clean worktree of `7f61078` says "the working tree is as committed", the
  same md5 (`3e3f03c01b64f92d55893a4004066b46`), the same counts (27 quotes, 124 pages, 34
  numbers, 53 rows, 9 `differs`, 0 to change) and PASS; its log is kept at
  `/private/tmp/claude-501/-Users-airvine-Projects-repo-peek/6088d69f-904e-49e3-985c-82bfd2f9f2c7/scratchpad/r3_alignment_check_clean_7f61078.txt`
  if the day's file should be the one the README calls evidence.
  - **Rule:** code-check.md "A shared working tree, and what generators leave in it"

## Inside the accepted items, for #35 (not re-flagged)

- `research/recovery.md:494-496`, "The unpenalised rows of the twelve package designs below
  are `research/recovery.csv`'s, reproduced", is the one sentence that says the opposite of
  the caveat at `:149-150`: for `split` the penalised table's unpenalised coverage is 0.948 and
  `recovery.csv`'s is now 0.949.
- `research/recovery.md:147-149`, "are what moved, and nothing else did", holds for the CSVs
  at their five decimals and for the two logs (diffed here, timings aside: `split`'s three
  shares, the new scenario, and the header lines; the fourth value prints as 0.9865 in both).
  In the bundle's unrounded values the `covariates` rows also differ, in the tenth decimal,
  and `split`'s mean, bias and Monte Carlo error of detection in the sixth or seventh. Nothing
  printed anywhere shows either.

## Checked and holds

- `data-raw/recovery_tables.R`, run in the copy at `7f61078`: `research/recovery.md` comes out
  byte-identical, so all eight tables are what the script writes from the committed CSVs.
- The CSVs against the log `20261118_recovery_run_occupancy.txt`: every `split` value, the five
  goodness-of-fit rows, `stop` and `ran`. `research/recovery_penalised.csv`'s unpenalised
  `split` row is 0.658 and 0.948, as `:150` says. `recovery_designs.csv` and
  `recovery_starts.csv` did not change.
- `bundle$gof` (read with `readRDS()`) equals `research/recovery_gof.csv` row for row;
  `bundle$gof_scenarios` is `identical()` to `recovery_gof_occupancy()`; the bundle's digest
  (`b2e232d5...`) is the digest of the code at `7f61078`.
- The article's new `stopifnot()` evaluated on the bundle: every condition TRUE. Each claim of
  the new paragraph, the table's last row and the caption's new sentence has a condition
  (`stop`, `ran == 0`, the `NA` rate, one detection value, turnover 0 through the guard above
  it, `datasets` equal on every row), and each sentence is true of what `pk_fit_occupancy()`
  and `pk_diag_gof()` do. The article was not rendered here.
- Every `file:line` in the alignment file resolved against `7f61078` (91 written in full, 3
  short): the 53 table rows each name their first anchor, and every prose citation names the
  line its sentence describes but for the one in finding 2 and its neighbour at `:249`.
- The alignment file's counts of itself, and its new prose against the code, the CSVs and
  #18's and #21's findings (seeds 11, 12, 21, 22, 61, 71, 72).
- #35 and #38 exist, are open, and are about what the prose says they are.
- `data-raw/recovery_mutate.R`: the six rows are moved, not changed (the diff against
  `adb5dbf` is a pure move), the file parses, and each row's source is in its file once. No
  file under `R/` or `tests/` changed since round 2's commit.
- `devtools::test(filter = "recovery-bundle|pk_diag_gof")` in the copy at `7f61078`: 19 tests,
  127 expectations, 0 failed, 0 errors, 0 skipped.
