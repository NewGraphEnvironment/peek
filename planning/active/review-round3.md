# Code-check round 3, peek#35

Branch `35-the-logged-recovery-run-gives-different` at `6b3e32c`, base `origin/main` at `9d854e8`.
Reviewed 2026-11-18, 16:37 to 16:48 UTC. Probes ran in a detached worktree of `6b3e32c` under
the scratchpad (removed, with its probe files) on the Apple M1 Max, macOS 15.6.1. Nothing in
this checkout was edited but this file. `planning/active/progress.md` and `task_plan.md` read
as modified at 16:47 UTC: not by this review.

No bug and no security issue. Five fragile points, three of them inside the round-2 fix. None
changes a number the logged run writes, and none touches the whole outputs in the scratchpad's
`fits2/`: the M1 and M4 `split` pair still compares to 579 differing fits, 148 / 65 / 0.49976,
23 / 0.00639 and 22 flips at this commit.

## Checklist read

- `code-check-python.md`: in full (8 of 8 rules). No Python in the diff.
- `code-check.md` (38 headings): the prose of all 14 under `## Mechanisms`, table rows skipped,
  lines read to 700 characters; under "Rules that stand alone", "Documentation Staleness" and
  the opening of "An assertion that matches an interpolated value cannot see the claim around
  it". Not read past the index line: 22 (12 standalone, 6 Security, 4 Spreadsheets and PDFs).
- `code-check-r.md` (122 headings), 24 read, lines read to 420 to 520 characters. In full (21):
  "Read-back shape must match write-back shape"; "`on.exit()` at a script's top level never
  fires"; "A `data-raw/` script must load the source tree, not the installed package";
  "Regenerated binaries churn git even when nothing changed"; "`$` on a list partial-matches, so
  a longer sibling key answers for a missing one"; "`nzchar(NA)` is TRUE"; "`paste()` with a
  zero-length argument returns length ONE, not zero"; "`strsplit()` drops a trailing empty
  field"; "`identical()` on two reader results tests the reader, not the file";
  "`deparse(body(f))` excludes formal defaults"; "`deparse()` re-encodes non-ASCII"; "`match()`
  treats NA as a matchable VALUE"; "`as.integer("NaN")` is `0`"; "`tempfile()` lives in the
  session tempdir"; "Verify a float-formatting fix in its consumer, not through `as.numeric()`";
  "Rscript reads a script as it runs"; "`system2(stdout = TRUE)` warns on a non-zero exit instead
  of raising"; "`c(name = x)` keeps `x`'s own name"; "`read.delim()` quotes by default";
  "`load_all()` runs every `.R` file at the top of a package's `data/` as a data script";
  "`ifelse()` with an all-NA test returns a logical vector". Opening paragraphs only (3): "A
  library call that dispatches on a global option is not a pure function"; "Never name a durable
  artifact by a hash the library reserves the right to change"; "`data.frame()` recycles a
  scalar against a zero-length column". Not read past the index line: 98.
- `code-check-shell.md` (72 headings), 2 read: "Git plumbing calls whose default answers a
  different question" in full; the opening of "`git worktree prune` deregisters every missing
  worktree in the repo, not only yours". Not read: 70.
- `code-check-spatial.md`: 0 of 94; index only. No spatial code in the diff.

## Mechanism

Each claim these scripts make is about a whole: "the output is of this commit", "the same
code", "every survey", "a whole line", "the machine is why". Each is enforced by a hand-kept
list of the parts someone thought of (a vector of paths, a list of source files, a regex of
header prefixes, a run of per-field checks), written apart from the code that does the reading
or the printing. Nothing derives the list from the reads, or the reads from the list, so the
two agree until one of them moves, and every finding of rounds 1 and 2 is a read or a printed
field the list did not name. Each fix added members to the list; none removed the second
list, which is why the same class came back inside each fix. It has two forms here. **(A)
Inputs:** what a run reads against what its dirty-tree refusal and its digests name. **(B) The
file contract:** what the writer prints against what the reader holds a file to, where the
reader rebuilds "whole and unaltered" from proxies (a count, a first field, a field count,
"parses as a number") and not from one statement the writer makes about its own body.

What would end each form, as opposed to one more member (read from the code, not run): for
(A), take inputs away where they need not be read (`load_all(helpers = FALSE)`; the logged
rows from `bundle$summary` and `bundle$flags`, already loaded, in place of the two CSVs) and
keep one list for the rest; for (B), have the run print a checksum of the fit lines it wrote
and the comparison refuse a file whose body does not give it (`read_output()` already computes
`body_md5`), and have the comparison show every header line it has not otherwise classified
rather than the ones a regex names.

## Every place it reaches

"Run" means reproduced in the copy this round; "read" means from the code; "r1", "r2" mean an
earlier round ran it and this round only read it.

| # | place | what is read or guarded there | holds? |
|---|---|---|---|
| | **`data-raw/recovery_run-fits.R`, form A** | | |
| 1 | `:70-72` | the refusal's list against `R/`, `DESCRIPTION`, the script, `data-raw/recovery_run.R`, the bundle, the two CSVs | Holds. Run: an edit to each of the seven, and an untracked `R/zz.R`, stops the run before a line is printed. |
| 2 | `:70-72` against `:78` | `load_all()` also sources `tests/testthat/helper*.R` and any `data/*.R` | **Does not hold.** Run. Finding 4. |
| 3 | `:70-72` against `:78` | `NAMESPACE` | Not named (run: an edit is not refused). No effect today: it holds no import, and the S3 methods are found from the namespace without registration. |
| 4 | `:72` | ignored files (`--ignored` is not passed) | Holds today: no pattern in `.gitignore` matches a file `load_all()` reads. A user's global ignore file was not checked. |
| 5 | `:84` | the code digest reads `recovery_sources` from disk | Holds: every file it reads is under `:70`'s list. |
| 6 | `:47-53` | the lines digest covers `columns` and `fit_line` | Holds (r2). Outside it by design: the counter and the `cat()` at `:98-106`. |
| 7 | `:61-66` | seed and count of surveys from the bundle | Holds (round 1's fix): one source. |
| 8 | `:116-125` | the logged rows from the CSVs, while seed, reps and digest come from the bundle: two artifacts of one run | Holds today, unguarded. Run: `bundle$summary` and `bundle$flags`, rounded to 5 places, equal the CSVs' 27 and 124 occupancy rows. No test or script holds the two to each other. |
| 9 | `:117` against `:72` | the CSVs are read at the end of the run, the refusal is at its start | Holds unless a logged run rewrites them in between: 34 s for `camera_weeks` here, 67 s for `split` by its output's stamps. |
| 10 | `:134` | "(the code is the logged run's)" as the one other reason than the machine | **Does not hold.** Read. Finding 3. |
| | **`data-raw/recovery_run-fits.R`, form B** | | |
| 11 | `:31`, `:40-45`, `:146` | `columns` against the order `fit_line` pastes and the header the reader checks | Holds: both are in the lines digest, and a count that differs stops the read (row 14). |
| 12 | `:37-39` | the failed checks and the coverage, written a second time from `R/recovery.R:111-113, 122` | Holds today, unguarded. Run: on four `fits2/` outputs the lines' own tallies give the footer's coverage and every share, to 5 places. Nothing in the script compares the two. |
| 13 | `:85-89`, `:108-136` against `:149`, `:160-161`, `:179` | the header and footer lines the reader takes with `one()`, and `finished` | Holds: each prefix is printed once by the writer (r1, r2; the whole pair re-run here). |
| 14 | `:151-152` | the field count of a line (`fill = FALSE`) | Holds. Run: a ninth field on fit 900, and on fit 2 (inside the five lines `read.table()` sizes from), both stop the read. Round 2 ran the short line. |
| 15 | `:160-168` | the count of lines against surveys less errors; the fit numbers | Holds (r2). |
| 16 | `:170-173` | "the two columns compared as numbers hold numbers" | **Does not hold.** Run. Finding 1. |
| 17 | `:214-216` | as many estimates a fit as the other output's | Fires (run), after `:190-212` have printed. Finding 2. |
| 18 | `:180` | the lines shown for each machine: a regex of typed prefixes | **Does not hold.** Run. Finding 5. |
| 19 | `:181` | the shares shown: `coverage`, `share`, `errors`, the logged-rows line | Holds: the four prefixes are the four the writer prints at `:108-135`. |
| 20 | `:186` | `same`: model and design, the two digests, reps and seed | Holds (r1, r2). |
| 21 | `:195-205` | fits in one output only | Holds (r2). |
| 22 | `:207-209`, `:219-221` | `columns[-1]`, the four columns of a flip, `shown` | Holds: every name is in `columns`. |
| 23 | `:146` | the running script's format against the two files' | Holds: the files carry their lines digest and are held to each other; the committed logs made before the fix have none and are refused by `one()`. |
| | **`data-raw/recovery_run.R`** | | |
| 24 | `:38` against `:45` | the same list against the same `load_all()` | **Does not hold**, as row 2. These two lines are older than this branch. Finding 4. |
| 25 | `:38` against `:71` | the bundle, read for the NOTE (new in this diff), is not in the list | Holds: no number depends on it, and the NOTE is about the file on disk, which is what the run replaces. |
| 26 | `:31-32`, `:215` | reps and seed, typed here and recorded in the bundle | Holds: this is the origin. |
| | **`data-raw/recovery_run-penalised.R`** | | |
| 27 | `:58-59` against `:66` | the same list against the same `load_all()` | **Does not hold**, as row 2; lines older than this branch. Finding 4. |
| 28 | `:58-59` against `:280` | the bundle, read for the failure message (new in this diff), is not in the list | Holds for what is written: that path writes nothing. The line "the logged run was made on" can describe an uncommitted bundle, and an absent bundle replaces the intended `stop()` with `readRDS()`'s error. |
| 29 | `:40-41` | seed and 2,000, typed a second time | Holds: `:275` holds the run to the CSV's `seed` and `reps` columns before anything is written. |
| | **`data-raw/recovery_tables.R`** | | |
| 30 | `:56` against `:21-25` | the `built` table from the bundle, every other table from the CSVs | Holds today, unguarded: the same pair as row 8. |
| 31 | `:61-63` | six labels against six values, by position | Holds: a field absent from `built` gives unequal lengths and `data.frame()` stops (r1 ran the table). |
| | **`R/recovery.R`** | | |
| 32 | `:222-232` | `recovery_sources` against the files under `R/` | Holds: `test-recovery-bundle.R:13-14`. |
| 33 | `:262-272` | the five field names, against their copies | Holds at `test-recovery.R:265` (typed, and it is the guard), `test-recovery-bundle.R:116`, `recovery_tables.R:61` and `recovery_run-fits.R:89` (each reads the names). The typed copy nothing holds is row 18. |
| | **tests and mutation rows** | | |
| 34 | `test-recovery.R:272` | no field is the host's name, tested as equality with a field | Holds for the row it is for (`machine-host`); no field is built from anything that could contain the name. |
| 35 | `test-recovery-bundle.R:116-117` | `built$machine` against `names(recovery_machine())` | Holds once the bundle is rebuilt (red now, on purpose). |
| 36 | `recovery_mutate.R:797-818` | each row's source found once; each row's `tests` | Holds: `main()` stops on a source not found once (r1 ran all four). For `machine-no-cpu` the digest test reddens on any edit to `R/recovery.R`, so NOTICED says nothing of the bundle half: it is read from the `red:` lines, as the row's comment says and as the rows at `:215` and `:742-752` already are. |

Six places do not hold (rows 2, 10, 16, 18, 24, 27; three of them are one list in three
scripts), one fires late (17), three agree today with nothing holding them (8, 12, 30), and 26
hold.

## Findings

- **[severity: fragile]** `data-raw/recovery_run-fits.R:170-173` — INSIDE the round-2 fix. The
  new refusal says the log-likelihood and the estimates "hold numbers", and four altered lines
  with eight fields pass it. **Reproduced** on the `fits2/` `split` pair, each with one line of
  the M4's output changed (fit 900):
  - the log-likelihood emptied: accepted, exit 0, and the comparison prints
    `log-likelihoods apart by more than 0.001: NA; by more than 0.01: NA; the largest: NA`,
    round 2's symptom. `strsplit("", ", ")` gives nothing, so `anyNA()` has nothing to see;
    `nzchar()` is asked of the estimates only;
  - the log-likelihood `-Inf`: accepted, "148" and "65" become 149 and 66, "the largest: Inf";
  - the estimate cut inside its number (`0.85961` to `0.8`, the one field a cut can shorten and
    leave eight): accepted, and the comparison reports `estimates apart by more than 0.001: 24;
    the largest: 0.05961` where the whole pair gives 23 and 0.00639, as a difference between
    the machines;
  - the estimates ending in the separator (`0.85961, `): accepted as one number.

  The writer cannot print any of these, so each needs a damaged or edited file, as round 2's
  did; they are here because the fix's commit says it refuses "a cut line" and the script's
  decision is that a value that is not a number is refused. Holding each field to the format
  `fit_line` writes (`%.5f`) would close these four; a checksum of the body printed by the run
  and held by the comparison would close the class (not run).
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "Zero-length,
    empty, and unset are three different things" ; code-check-r.md "`strsplit()` drops a
    trailing empty field, so a trailing separator vanishes"

- **[severity: fragile]** `data-raw/recovery_run-fits.R:214-216` — INSIDE the round-2 fix. The
  refusal of two outputs with different numbers of estimates for a fit sits after the
  comparison has printed (`:190-212`). **Reproduced:** with a second estimate added to fit 900
  of one output, standard output ends at the log-likelihood line, the message goes to standard
  error, and the exit status is 1. A comparison is run with its output redirected to a log, so
  that log holds a comparison cut off after `log-likelihoods apart ...` with no word that it
  was refused. Every other refusal is in `read_output()` and fires before a line is printed;
  this one can sit there too, on each output's own count of estimates a fit.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `data-raw/recovery_run-fits.R:134` (and its comment at `:113-115`) —
  INSIDE the round-2 fix. The footer says whether "the code is the logged run's" so that a
  reader can take "not reproduced" as the machine's doing. It reads `bundle$digest` only. The
  bundle also records `built$unmarked` and `built$r`, and the script never reads them (the
  current bundle: unmarked 1.5.2, R 4.5.2). Under another unmarked the line reads "not
  reproduced (the code is the logged run's)" for a reason that is neither the code nor the
  machine. Under another R it can read "(the code is not the logged run's)" with the code
  unchanged, since the digest is of the code as that R deparses it:
  `tests/testthat/test-recovery-bundle.R:15-16` skips its digest comparison under another R for
  that reason. Read from the code, not run (no second unmarked or R here). The header prints
  this run's R and unmarked, so a reader can compare them with the `built` table by eye; the
  footer's sentence is what compare mode carries forward.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `data-raw/recovery_run-fits.R:70-72` against `:78` — the list is the
  one the round-2 fix and the author's follow-up extended; the same two lines at
  `data-raw/recovery_run.R:38, 45` and `data-raw/recovery_run-penalised.R:58, 66` are older
  than this branch. `pkgload::load_all()` with its defaults sources `tests/testthat/helper*.R`
  and any `data/*.R`, and the refusal names neither. **Reproduced** in the copy, each with the
  run exiting 0, printing its five fit lines and recording `# commit 6b3e32c…`: a
  `message()` appended to `tests/testthat/helper-fits.R` ran; an untracked
  `tests/testthat/helper-zz.R` ran; an untracked `data/x.R` holding `message(); set.seed(1)`
  ran. The two helper files today only define fixtures and the package has no `data/`, so no
  number moves now; what fails is the sentence "the output records its commit", for code that
  runs in the session before the fits. `load_all(quiet = TRUE, helpers = FALSE)` takes the
  helpers off the list of what is read, and `data` (with `NAMESPACE`, which is unnamed too and
  has no effect today) can join `depends`. One list in three scripts is the mechanism at one
  remove: this branch changed the list in one of them twice.
  - **Rule:** code-check-r.md "`load_all()` runs every `.R` file at the top of a package's
    `data/` as a data script" ; code-check.md "A guard's scope, escape hatches, and remedies" ;
    code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** `data-raw/recovery_run-fits.R:180` — not in the round-2 fix (the line
  is the original's). The lines the comparison shows for each machine are those matching a
  typed regex, `commit|R version|unmarked|platform|os|cpu|blas|lapack`, a second copy of what
  `:85-89` prints and of `names(recovery_machine())`. **Reproduced:** two outputs whose R line
  reads as a development build's does (`# R Under development (unstable) (2026-11-01 r89000)`
  in one, `r89100` in the other) compare with no R line under either machine and no word that
  the two R builds differ, which is one of the things the block is there to show; and a line
  for a sixth field (`# simd neon`, added to both) is in neither block. Both are silent: the
  comparison refuses nothing on these lines, it only shows them. Showing every `# ` line that
  is not one of `same`, the shares, `started` or `finished` needs no list.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md
    "One fact derived twice"
