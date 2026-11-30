# Code-check round 2, peek#35

Branch `35-the-logged-recovery-run-gives-different` at `5bf84e0`, base `origin/main` at `9d854e8`.
Reviewed 2026-11-18, 16:22 to 16:40 UTC. Probes ran in a detached worktree of `5bf84e0` under
`/tmp` (removed) and in the scratchpad; nothing in this checkout was edited but this file. The
probes ran on the Apple M1 Max, macOS 15.6.1.

## Checklist read

- `code-check-python.md`: in full (8 of 8 rules). No Python in the diff.
- `code-check.md`: the prose of all 14 mechanisms under `## Mechanisms` (table rows skipped);
  under "Rules that stand alone", "Do not edit files a long test run is reading",
  "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the
  claim around it". Not read past the index line: 21 (11 standalone, 6 Security, 4 Spreadsheets
  and PDFs).
- `code-check-r.md`: 25 of 122 sections read: "Read-back shape must match write-back shape";
  "`on.exit()` at a script's top level never fires"; "A `data-raw/` script must load the source
  tree, not the installed package"; "Regenerated binaries churn git even when nothing changed";
  "`$` on a list partial-matches, so a longer sibling key answers for a missing one";
  "`nzchar(NA)` is TRUE"; "`paste()` with a zero-length argument returns length ONE, not zero";
  "`strsplit()` drops a trailing empty field"; "`identical()` on two reader results tests the
  reader, not the file"; "`sort()` and `order()` collate by `LC_COLLATE`"; "`identical(-0, 0)` is
  TRUE in R, and the two still digest differently"; "Never name a durable artifact by a hash the
  library reserves the right to change"; "`deparse(body(f))` excludes formal defaults";
  "`deparse()` re-encodes non-ASCII"; "`match()` treats NA as a matchable VALUE";
  "`as.integer("NaN")` is `0`"; "`[[` on a named ATOMIC vector with an absent key is an error";
  "`data.frame()` recycles a scalar against a zero-length column"; "`tempfile()` lives in the
  session tempdir"; "Verify a float-formatting fix in its consumer, not through `as.numeric()`";
  "Rscript reads a script as it runs"; "`system2(stdout = TRUE)` warns on a non-zero exit instead
  of raising"; "`c(name = x)` keeps `x`'s own name"; "`read.delim()` quotes by default";
  "`ifelse()` with an all-NA test returns a logical vector". Lines longer than 700 to 900
  characters (some evidence paragraphs) were read to that width. Not read past the index line: 97.
- `code-check-shell.md`: 2 of 72: "Git plumbing calls whose default answers a different
  question"; "`git worktree prune` deregisters every missing worktree in the repo, not only
  yours". Not read: 70.
- `code-check-spatial.md`: 0 of 94; index only. No spatial code in the diff.

## Findings

No bug and no security issue. Two fragile points, both INSIDE the round-1 fix (`5bf84e0`,
`data-raw/recovery_run-fits.R`), both low: neither changes a line the script prints for a fit,
and neither touches the outputs re-made at `5bf84e0` (read in the scratchpad's `fits2/`: both
machines print lines digest `53f4b8ca…`, 2,000 lines and 0 errors a design, and the same fit
lines, by md5, as the outputs made before the fix). Nothing found elsewhere in the diff.

- **[severity: fragile]** `data-raw/recovery_run-fits.R:67-71` (against `:59-63` and
  `:110-127`), INSIDE the fix — the fix gave an output three more inputs, all tracked files:
  the bundle (`built$seed`, `built$reps`) and `research/recovery.csv` and
  `research/recovery_flags.csv` (the footer's verdict). The refusal to run on a dirty tree still
  names only `R`, `DESCRIPTION` and the script, with the message "the output records its
  commit". So an output can carry a commit that does not reproduce its own footer.
  **Reproduced** in the copy: `Rscript data-raw/recovery_run-fits.R occupancy camera_weeks`
  prints "reproduced" on the clean tree; with one share in `research/recovery_flags.csv` moved
  by 0.0005 and left uncommitted, the same command runs with no refusal, records
  `# commit 5bf84e0…` and prints "not reproduced". The window where this is live is the one the
  plan has in Phase 5: a checkout where the logged run has just rewritten the CSVs and the
  bundle and nothing is committed yet. Adding the bundle's path and the two CSVs to `depends`
  closes it. (Not run: that remedy.)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `data-raw/recovery_run-fits.R:142-143, 153-158`, INSIDE the fix —
  the new refusal reads each line's first field only, and `read.delim()` defaults to
  `fill = TRUE`, so a line with fewer than eight fields is padded with empty fields and
  compared as a fit. **Reproduced** on the re-made M1 and M4 `split` outputs: with fit 900's
  line cut to three fields in the M4's, the comparison runs (exit 0), counts 580 differing fits
  and 23 flips where the whole outputs give 579 and 22, prints
  `log-likelihoods apart by more than 0.001: NA; by more than 0.01: NA; the largest: NA`, and
  leaves the fit out of the estimates line without a word in it (`max()` of nothing is `-Inf`,
  with a warning on stderr; the line still reads `23; the largest: 0.00639`). A fit id of `6.7`
  also passes (`as.integer()` truncates it) and is then listed as a fit one output lacks. The
  script's own writer cannot produce a short line (`paste()` keeps a `NULL` or zero-length field
  as an empty one, checked), so this needs a damaged file; it is here because the header says
  an output "with a fit's line lost is not compared as if it were whole". `fill = FALSE` in
  that `read.delim()` refuses it: **run**, it stops with "line 900 did not have 8 elements" on
  the cut file and reads 2,000 and 1,999 rows from a whole output and from one with a fit
  missing and `errors 1`.
  - **Rule:** code-check.md "A guard that fails toward pass" (no heading in `code-check-r.md`
    covers `read.table()`'s `fill = TRUE` under `read.delim()`: `none` there)

## Checked and held (no finding)

The brief's questions about the fix, each with what was run.

- **`deparse(fit_line, control = c("keepInteger", "keepNA"))`.** **Run:** the same function
  parsed with `keep.source` TRUE and FALSE deparses identically; comments and line breaks inside
  it change nothing; a changed format string changes it; a byte-compiled copy deparses the same.
  The script itself, run twice in the copy at 5 surveys, once plain and once under an
  `R_PROFILE_USER` setting `keep.source = TRUE, scipen = 100, digits = 3`, printed the same
  lines digest (`53f4b8ca…`, the one both machines' re-made outputs carry) and byte-identical
  output but for the two timestamps. Of the session options, only `scipen` moves a deparsed
  number (`1e+05` against `100000`); `fit_line` holds one number, `4`, which no option moves.
  A literal such as `1e5` added to it later would make the digest the session's, where
  `recovery_code_digest()` pins its options: a bound, not a defect today. `source()` is not a
  way to run it (it reads `commandArgs()`).
- **What the lines digest covers.** `columns` and `fit_line`, which calls only base functions.
  Outside it: the fit's number (`i`, counted in the `simulate` wrapper) and the `cat()` at the
  call site; the quantities come from the design's `targets()`, which the code digest covers.
  Compare does not hold the two outputs' digest to the running script's, and need not: it
  parses by `columns`, which `read_output()` checks against the output's own header line.
- **`logged()`.** **Run** on the function parsed out of the script, for `split`,
  `camera_weeks` and `low_p`, against the committed CSVs: TRUE for the CSV's own rows with
  3e-6 added to every double; FALSE with one coverage or one share moved by 0.0005, with `n`
  off by one, with a share of NA where the CSV has a number, with a share of 0 where the CSV
  has none (the `gof` row, `ran == 0`), with the rows in another order, and for a design the CSV
  does not hold. A column the run has and the CSV lacks is ignored (TRUE): that needs the
  harness changed since the logged run, which the bundle's digest test already reddens. The
  CSV's `errors` is not compared, and a run with errors differs in `n`. `n`, `n_rest` and `ran`
  are integer on both sides. In the script: "reproduced" on this Mac for `camera_weeks` at
  2,000 (lines md5 `e32a8430…`, the committed comparison's), and "not reproduced" with one
  logged share moved, as above. The re-made outputs read "reproduced" on the M4 for all three
  designs and on the M1 for `camera_weeks` and `low_p`, and "not reproduced" on the M1 for
  `split`: both known answers on real runs. The verdict is on the rows, not on the cause: the
  script does not compare its code digest with the bundle's (`b345a61f…` in the bundle,
  `27e559c8…` printed), so the comment's "where they are not the machine is why" is one of two
  reasons a reader has to tell apart from the header.
- **`built$seed`, `built$reps`.** The bundle's `built` holds `commit, date, reps, seed,
  unmarked, r`; `$` and `[[` agree on both, and with either absent no other name starts the
  same way, so `$` gives `NULL` and the script stops. `set.seed(20261115L)` and
  `set.seed(20261115)` draw the same numbers.
- **The line-count refusal.** **Run** against the re-made `split` outputs: a whole pair
  compares to the committed log's counts (579; 9, 10, 11, 2, 551, 421, 248; 148, 65, 0.49976;
  23, 0.00639; 22). Fit 3 removed with `errors 0` is refused; a stray non-`#` line is refused;
  a duplicated fit number is refused; another lines digest is refused, naming both. A blank
  line is skipped by the reader, so the output is accepted with 0 differing fits and no "same,
  line for line". Valid outputs with errors are accepted: reps on the command line and
  `errors > 0` leave `reps - errors` lines, since a line is printed exactly when `d$fit()`
  returned.
- **Fits in one output only.** **Run:** fit 3 absent from the M4's output with `errors 1`
  gives "fits in both: 1999", "fits in <host>_split.txt only (1): 3", 578 differing and 21 flips
  (fit 3 is one of the 579 and of the 22). With fit 7 absent from the M1's as well: 1998 in
  both, each listed under its own file, 577 and 21.
- **The rest of the diff** (`R/recovery.R`, `data-raw/recovery_run.R`,
  `data-raw/recovery_run-penalised.R`, `data-raw/recovery_tables.R`, the four mutation rows,
  the two test files, `research/recovery.md`, the logs README, `CLAUDE.md`, `NEWS.md`): read
  again, nothing found beyond what round 1 recorded as held. The article reads only
  `built$reps`, `built$date` and `built$unmarked`, so the new `built$machine` reaches no
  published page. The prose's counts (579, 551, 148, 0.5, 248, 0.006, 22, 0.947 and 0.949, the
  two triples) are the comparison's, reproduced here from the re-made outputs.
