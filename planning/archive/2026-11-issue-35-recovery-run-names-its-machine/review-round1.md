# Code-check round 1, peek#35

Branch `35-the-logged-recovery-run-gives-different` at `d56fcf6`, base `origin/main` at `9d854e8`.
Reviewed 2026-11-18. Probes ran in a detached worktree of `d56fcf6` (removed) and in the
scratchpad; nothing in this checkout was edited but this file. Machine the probes ran on:
`recovery_machine()` here reads `Apple M1 Max`, `macOS Sequoia 15.6.1`.

## Checklist read

- `code-check-python.md`: in full (8 of 8 rules). No Python in the diff.
- `code-check.md`: the prose of all 14 mechanisms under `## Mechanisms` (table rows skipped);
  under "Rules that stand alone", "Do not edit files a long test run is reading",
  "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the
  claim around it". Not read past the index line: 21 (11 standalone rules, 6 Security, 4
  Spreadsheets and PDFs).
- `code-check-r.md`: 19 of 122 read in full: "`on.exit()` at a script's top level never fires";
  "A `data-raw/` script must load the source tree, not the installed package"; "Regenerated
  binaries churn git even when nothing changed"; "Tests that silently do not run"; "testthat
  counts an uncaught error under `error`, not `failed`"; "`$` on a list partial-matches, so a
  longer sibling key answers for a missing one"; "`nzchar(NA)` is TRUE"; "`paste()` with a
  zero-length argument returns length ONE, not zero"; "`strsplit()` drops a trailing empty
  field"; "`identical()` on two reader results tests the reader, not the file"; "Under
  `R CMD check`, tests run from a temp dir against the INSTALLED package"; "`as.integer("NaN")`
  is `0`"; "`[[` on a named ATOMIC vector with an absent key is an error, not `NULL`";
  "`tempfile()` lives in the session tempdir"; "Rscript reads a script as it runs";
  "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising"; "`c(name = x)` keeps
  `x`'s own name"; "`read.delim()` quotes by default"; "`ifelse()` with an all-NA test returns a
  logical vector". Not read past the index line: 103.
- `code-check-shell.md`: 2 of 72: "Paths"; "Git plumbing calls whose default answers a different
  question" (the scripts' `git status --porcelain --untracked-files=all`). Not read: 70.
- `code-check-spatial.md`: 0 of 94; index only. No spatial code in the diff.

## Findings

No bug and no security issue found. Three fragile points, all in the compare mode and header
of `data-raw/recovery_run-fits.R`; none touches what ships or what the logged run writes.

- **[severity: fragile]** `data-raw/recovery_run-fits.R:126-132, 140` — the comparison is over
  `intersect(a$rows$fit, b$rows$fit)`, so a fit present in one output and absent from the other
  (a fit that raised an error on one machine only, which `recovery_run()` counts in `errors` and
  prints no line for) is in neither "fits that differ in any column" nor the listing of fits
  whose start, code, failed checks or coverage differ. The only trace is "fits 1999" against
  "fits 2000" and "fits in both: 1999". Nor is the number of fit lines held to the header's
  `reps` less `errors`: an output cut to 1,000 fit lines with its footer kept is compared as
  1,000 fits with no refusal, though the header says the script "refuses two outputs of
  different ... counts of surveys". **Reproduced** on the committed M1 and M4 outputs: with
  fit 3 removed from the M4's, the comparison reports 578 differing fits and 21 flips where the
  real comparison has 579 and 22, and fit 3 (a start and a coverage flip) is not listed. It
  never prints "the same, line for line" in that case (the checksums differ). On 2026-11-18
  both machines had 0 errors and 2,000 lines, so the committed logs are unaffected.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `data-raw/recovery_run-fits.R:110, 117-120` — "the same code" is the
  model's `recovery_code_digest()`, whose sources (`recovery_sources$occupancy`,
  `R/recovery.R:222-228`) do not include `data-raw/recovery_run-fits.R`, and the commit is
  printed but not compared. So two outputs printed by different versions of this script (another
  `sprintf()` or `signif()` width, a field's content) pass the refusal, and every fit is then
  counted as a difference between the machines; the header check catches only a renamed column.
  This is the stated future use: the README keeps each machine's output as "the comparison's
  input" for a later machine. **Reproduced:** the M1 output against a copy of itself with the
  log-likelihood written to four decimals and another commit line is accepted and reports
  "fits that differ in any column: 2000", "loglik 2000".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `data-raw/recovery_run-fits.R:33` — `seed <- 20261115L` is typed a
  third time (`data-raw/recovery_run.R:32`, `data-raw/recovery_run-penalised.R:40`), and the
  header's claim that the lines are "every survey the logged run fits" rests on it. The penalised
  script's copy is held by its refusal to write unless it reproduces `research/recovery.csv`;
  this one is held by nothing but a reader comparing the printed shares with
  `research/recovery_flags.csv` by eye. Read from the code, not run: today the three agree, and
  the first 40 lines this script prints here are byte-identical to the committed M1 output.
  - **Rule:** code-check.md "One fact derived twice"

## Checked and held (no finding)

Each of these was on the brief's list; said here so a missing finding is not read as a missing
check.

- **The four mutation rows.** Each source string occurs exactly once in `R/recovery.R`
  (`grep -cF`, 1 each). **Run:** in the copy, `devtools::test(filter = "recovery$")` is 21 tests,
  0 failed, 0 errors, 0 skipped with no mutation, and 1 failed under each row:
  `machine-no-cpu`, `machine-host` and `machine-blas-whole` redden "the machine a run was made
  on is named by what can move its numbers, and not by its host"; `home-neighbour` reddens "a
  library under a home directory is recorded from ~, and any other path whole". The
  `recovery-bundle` half of `machine-no-cpu` was not run: its two tests are red here on purpose
  until the rebuild. Read, it reddens after it (`expect_named()` of five names against four).
- **`recovery_machine()`, `machine_cpu()`, `home_tilde()` off macOS.** Read, not run (no Linux
  or Windows here). The runner is `ubuntu-24.04` only (flows `r-cmd-check.yaml@v1`). Every
  branch returns length 1, so the vector always has its five names; `/proc/cpuinfo` with no
  `model name` line (ARM Linux) gives `NA`; Windows gives `NA` for `cpu`, `blas` and `lapack`,
  and the tests' `if (nzchar(...))` guards skip those expectations. `utils` is in `Imports`.
  The new tests read nothing from the source tree, so they run the same under `R CMD check`.
  No `c(name = x)` name leak: every element is unnamed before it is labelled.
- **`data-raw/recovery_run-fits.R` prints the fits `recovery_run()` counts, in order.**
  `d$targets()` is called once per returned fit and `d$simulate()` once per survey, and neither
  wrapper draws a random number. **Run:** 40 surveys of `split` here give lines byte-identical to
  the first 40 of the committed M1 output; the committed M4 output's shares (0.949, 0.658,
  0.948) are `research/recovery_flags.csv`'s and `recovery.csv`'s. `paste()` keeps a `NULL`
  field as an empty one, so a missing `start` could not shift columns; all 4,000 committed lines
  have 8 fields.
- **Compare mode, other inputs.** The committed `split` comparison is reproduced byte for byte
  from the two outputs. An output with no `finished` line is refused. An `NA` in a numeric field
  prints `NA` counts with warnings, never a number. A stray non-`#` line is ignored by the
  intersect. A different `reps`, design or digest is refused.
- **The note in `data-raw/recovery_run.R`.** An old bundle with no `machine` gives `NULL` and no
  note, and cannot stop the run; a field `NA` on one side prints the note with `NA`. The current
  bundle is such an old one (`str(b$built)`: commit, date, reps, seed, unmarked, r), so the
  rebuild owed after this review prints no note whichever machine makes it. The plan already
  puts that run on the M4 and compares the CSVs byte for byte, so this is a statement of what
  the code does on that one run, not a defect.
- **`data-raw/recovery_tables.R`, `built`.** **Run** in a scratch copy: the current bundle stops
  the script with the intended message and leaves `research/recovery.md` byte-identical; a
  bundle given a machine with `cpu = NA` writes eleven rows with "not known", changes no other
  line of the document, and a second run changes nothing. `b$r` is an exact match, so `$` does
  not fall through to `reps`.
- **Numbers and scopes in the prose.** Against
  `data-raw/logs/recovery_run/20261118_recovery_run-fits_occupancy_{split,camera_weeks,low_p}.txt`
  and the two outputs: 579, 551, 148, 0.5 (0.49976), 248, 0.006 (0.00639) and 22 are the log's;
  0.947 and 0.949 are 1,894 and 1,898 fits with optimiser code 1; the M4 and M1 triples are each
  output's footer; `camera_weeks` and `low_p` share a checksum each. "Every other design's
  numbers are the same on both" holds between the two earlier logged runs
  (`20261116_03_…` at `61b569c`, `20261117_…` at `458de81`): their only differing lines are
  `split`'s three. The penalised log `20261116_04_…` reads `Darwin 25.6.0` and is the run that
  last wrote `research/recovery_penalised.csv` (`cab94be`). No host name and no path under a home
  directory is in a committed log.
