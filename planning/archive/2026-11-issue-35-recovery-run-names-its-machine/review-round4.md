# Code-check round 4, peek#35

Branch `35-the-logged-recovery-run-gives-different` at `e630e50`, base `origin/main` at `9d854e8`.
Reviewed 2026-11-18, 16:55 to 17:10 UTC, on the Apple M1 Max, macOS 15.6.1. Probes ran in a
detached worktree of `e630e50` and in a `git archive` export of it, both under the scratchpad;
the worktree is removed, and `git status` of this checkout was empty afterwards. Nothing here
was edited but this file. No subagent was spawned.

No bug and no security issue. All ten places commit `e630e50` closed hold, and none of the
attempts to break the new guards got through without a checksum recomputed by hand. Two places
the mechanism reaches do not hold, both inside that commit and both fragile: each new guard
states a whole and names part of it.

## Checklist read

- `code-check-python.md`: in full (8 of 8 rules). No Python in the diff.
- `code-check.md` (38 headings): the prose of all 14 under `## Mechanisms`, table rows skipped,
  lines read to 750 characters. Not read past the index line: 24 (14 standalone, 6 Security,
  4 Spreadsheets and PDFs).
- `code-check-r.md` (122 headings), 23 read, lines read to 520 to 600 characters. The first
  twelve whole: "Read-back shape must match write-back shape"; "`on.exit()` at a script's top
  level never fires"; "A `data-raw/` script must load the source tree, not the installed
  package"; "`strsplit()` drops a trailing empty field"; "`identical()` on two reader results
  tests the reader, not the file"; "`paste()` with a zero-length argument returns length ONE";
  "`read.delim()` quotes by default"; "`system2(stdout = TRUE)` warns on a non-zero exit";
  "`load_all()` runs every `.R` file at the top of a package's `data/` as a data script";
  "`c(name = x)` keeps `x`'s own name"; "`$` on a list partial-matches"; "`expect_false(
  identical(x, y))` cannot fail when the two are different types". Eleven to their first 45
  lines, which is all of each but the last-named: "`vapply(..., USE.NAMES = FALSE)` strips ALL
  dimnames"; "Verify a float-formatting fix in its consumer"; "`data.frame()` recycles a scalar
  against a zero-length column"; "`ifelse()` with an all-NA test returns a logical vector";
  "`tempfile()` lives in the session tempdir"; "Rscript reads a script as it runs"; "`match()`
  treats NA as a matchable VALUE"; "`[[` on a named ATOMIC vector with an absent key";
  "`as.integer("NaN")` is `0`"; "CSV whitespace"; "Regenerated binaries churn git". Not read
  past the index line: 99.
- `code-check-shell.md` (72 headings), 2 read: "Git plumbing calls whose default answers a
  different question" whole; the opening of "`git worktree prune` deregisters every missing
  worktree in the repo". Not read: 70.
- `code-check-spatial.md`: 0 of 94; index only. No spatial code in the diff.

## The 36 rows, walked

"Run" is reproduced in the copy this round; "read" is from the code at `e630e50`. `fits` is
`data-raw/recovery_run-fits.R`, `run` is `data-raw/recovery_run.R`, `pen` is
`data-raw/recovery_run-penalised.R`, `tables` is `data-raw/recovery_tables.R`.

| # | now at | verdict | how |
|---|---|---|---|
| 1 | `fits:76-81` | Holds. The list is now `R`, `DESCRIPTION`, `NAMESPACE`, `data`, the bundle and the two scripts; the CSVs are gone from it because they are no longer read. | Run: an edit to each of `R/recovery.R`, `DESCRIPTION`, `NAMESPACE`, both scripts and the bundle, and an untracked `R/zz.R`, each stop the run with no line printed. An edit to `research/recovery.csv` does not, and should not. |
| 2 | `fits:76-84` | Holds. | Run: an untracked `tests/testthat/helper-zz.R` and a line appended to `helper-fits.R`, each a `message()`, did not run (exit 0, two fit lines, empty stderr). An untracked `data/x.R` is refused. |
| 3 | `fits:76` | Holds. | Run: `NAMESPACE` edited is refused. |
| 4 | `fits:78` | Holds today, as round 3 left it: `--ignored` is not passed. | Run: `git status --ignored` lists nothing under the named paths; of the patterns in the repo's and the user's ignore files, the one that can match an `.R` file under `R/` is `._*`, and an `R/._zz.R` holding a `message()` was not sourced by `load_all()`. |
| 5 | `fits:90` | Holds. | Read. |
| 6 | `fits:37-56` | Holds. `say()` and the counter are outside the digest by design. | Read. |
| 7 | `fits:64-71` | Holds. | Read. |
| 8 | `fits:141-157` | Holds. One artifact now: seed, count, digest and rows are all the bundle's. | Run at 2,000 surveys: `camera_weeks` and `covariates` read "reproduced"; `split` reads "not reproduced", and its shares (0.94700, 0.65850, coverage 0.94900) are this machine's against the bundle's 0.949, 0.658, 0.948. The bundle's values are unrounded and both sides are rounded to 5 places: no row was misread either way. |
| 9 | `fits:66` against `:78` | No longer applies. The CSVs are not read; the bundle is read once, twelve lines before the refusal that names it. | Read. |
| 10 | `fits:160-167` | Holds for what the bundle records: digest, R, unmarked, machine. With the current bundle the line reads `the logged run's: R, unmarked | not the logged run's: code, machine (its bundle names no machine)`, which is right. | Run (seven runs). A `recovery_machine()` saved and read back is `identical()` to itself (run). Read: a `built` with no `r` gives `built$r` as `reps` by partial matching, which reads "not the logged run's: R", toward caution. |
| 11 | `fits:33`, `:37-48`, `:179` | Holds. | Read; a 40-fit output compares with itself as the same. |
| 12 | `fits:124-135` | Holds. | Run: seven runs passed the tally (`split`, `covariates`, `falling_p_by_pass`, `low_p` at 40; `camera_weeks`, `split`, `covariates` at 2,000), so it does not stop a correct run on a design with five quantities, one with three, or one where every fit fails a check. The author showed it red. Read: rows A6 and A7. |
| 13 | `fits:91-95`, `:136-169` against `:193-194`, `:204`, `:216` | Holds: each prefix `one()` asks for is printed once, and no machine field, quantity or check starts a line with one. | Read; run. |
| 14 | `fits:184-185` | Holds, unchanged. | Read (round 3 ran it). |
| 15 | `fits:193-201` | Holds, and the checksum now stands behind it. | Run: a fit line turned into a comment with `# errors` raised by one passes the count and is refused by the checksum. |
| 16 | `fits:204-213` | Holds. | Run, each exit 1 with nothing on standard output: a blank line at the end, a blank line in the body, a trailing space on a fit line, no `# lines md5` line. A file turned to CRLF is accepted as the same lines, which it is. The format refusals behind the checksum can be passed only by a file whose checksum was recomputed: with that done, `-Inf` and an empty log-likelihood are refused, and estimates ending in the separator, or a log-likelihood of ` 0x1A `, are accepted. That needs a forged checksum, so it is not a finding. |
| 17 | `fits:229-236`, before `:237` | Holds. | Run: a second estimate on one fit with the checksum recomputed gives exit 1 and no line on standard output. |
| 18 | `fits:220`, `:239` | Holds. | Run: every `# ` line but `same`, `started` and `finished` is shown, whatever it is. |
| 19 | `fits:220` | No longer applies: there is no list of share prefixes. It is row 18. | Read. |
| 20 | `fits:216`, `:225-228` | Holds. | Run: `split` against `low_p` is refused with nothing printed. |
| 21 | `fits:243-248` | Holds. | Read. |
| 22 | `fits:250-252`, `:258-264` | Holds. | Read; run. |
| 23 | `fits:179`, `:216` | Holds as round 3 left it: the two files are held to each other, not to the script that reads them. | Read. |
| 24 | `run:39-46` | Holds. | Run to its refusal at 2 surveys ("a standard design misses the bar ... nothing was written"): it loads, prints its header and fits every design with `helpers = FALSE`, and an untracked helper did not run. `NAMESPACE` edited and an untracked `data/x.R` are each refused. |
| 25 | `run:71-77` | Holds. | Read; run: no NOTE with a bundle that names no machine. |
| 26 | `run:31-32`, `:216` | Holds. | Read. |
| 27 | `pen:58-66` | Holds. | Run: a short run (`2 hessian 100 camera_weeks`) ends "nothing is written", exit 0, and an untracked helper did not run. `NAMESPACE` edited and an untracked `data/x.R` are each refused. |
| 28 | `pen:280-286` | Holds: no error with no bundle. It then says "a machine its bundle does not name", of a bundle that is not there. | Read; the three lines run alone. |
| 29 | `pen:40-41`, `:265-275` | Holds. | Read. |
| 30 | `tables:61-78` | Holds for the two files it names. | Run in the export, with a machine given to the bundle: the table is written as is; a coverage in `recovery.csv` moved by 0.001, a share in `recovery_flags.csv` by 0.001, a `kind` changed, a row dropped, two rows swapped, and a bias moved by 4e-7 each stop it. Another model's rows in both files, and another model's rows that make `n` a double and leave `meets_bar` and `errors` empty, do not stop it. What it does not reach is row A2. |
| 31 | `tables:79-84` | Holds. | Run (the table above was written). |
| 32 | `R/recovery.R:222-232`, `test-recovery-bundle.R:13-14` | Holds. | Read. |
| 33 | `R/recovery.R:262-272` | Holds: the copies read the names (`fits:95`, `tables:80`, `test-recovery-bundle.R:116`), the typed one is the guard (`test-recovery.R:265`), and row 18's typed copy is gone. | Read. |
| 34 | `test-recovery.R:272` | Holds. | Read. |
| 35 | `test-recovery-bundle.R:116-117` | Holds once the bundle is rebuilt; red now, on purpose. | Read. |
| 36 | `recovery_mutate.R:794-818` | Holds, unchanged. | Read. |

## Rows added

| # | place | what is held there | verdict |
|---|---|---|---|
| A1 | `fits:98-101`, `:168` against `:177-178`, `:204`, `:220`, `:239` | "An output that is not as its run wrote it" (`fits:20`), held by a checksum of the lines that do not start with `#` | **Does not hold** for the `# ` lines. Run. Finding 2. |
| A2 | `tables:61-78` against `:21-25` and `research/recovery.md:56-57` | "Every table in this section but the penalised ones" is of the logged run the `built` table names, held for `recovery.csv` and `recovery_flags.csv` | **Does not hold** for the other four files. Run. Finding 1. |
| A3 | `fits:160-164` against `run:216-218` | The four things `theirs` names, typed apart from the seven fields `built` is written with | Holds today, unguarded. Read: every field of `built` is accounted for (`reps` at `fits:151`, `seed` at `:68`, `commit` and `date` move no number). A field added to `built` is not held until it is typed here. |
| A4 | `fits:45` against `:56` | "The same line format", held by a digest of `fit_line`'s text, while its coefficients are written by `paste(signif())`, which follows the session's `scipen` and `OutDec` | Holds today, unguarded. Run: `scipen = 100` writes `1.234e-07` as `0.0000001234`, and `OutDec = ","` writes `0,0001234`. No line is affected now: none of the 4,000 fit lines in the two committed `split` outputs, and none of the 6,160 written this round, has a coefficient in e-notation, and the profile on this machine sets neither option. `recovery_code_digest()` sets these options for the same reason (`R/recovery.R:246`). Older than the round-3 fix. |
| A5 | `fits:76`, `run:39`, `pen:58` and their comments | "What `load_all()` reads with no test helpers", written as `R`, `DESCRIPTION`, `NAMESPACE`, `data` | Holds today, unguarded. Run: the package has no `src/` and no root `configure` or `cleanup`, and nothing under `R/` reads `inst/` when a fit runs (`system.file()` is in roxygen examples only). The checklist's list for this call also has `src/`, those root scripts and `inst/`; `data` was named for the day there is one, and `src` is the same case for a model that adds compiled code. |
| A6 | `fits:128-131` | The tally reads a line with the reader's separator (`", "`), the word `none`, and coverage by position | Holds. Read: a check named with `", "` or named `none`, or a fit whose quantities are not in the first fit's order, makes the tally disagree and stops the run, so it guards its own tokens. Run: the bundle's 12 check names have neither, and no design repeats a quantity. |
| A7 | `fits:98-101` | `printed` against what `cat()` wrote | Holds. Read: a `fit_line()` of length two would print one line and keep two, and `fits:132` stops on the count; a line written to standard output by anything else is in the file and not in `printed`, and the read refuses it. Seven runs wrote nothing to standard error. |
| A8 | `fits:178`, `:204` against `:168` | The body is "the lines that do not start with `#`" on the reading side and `printed` on the writing side | Holds. Read: a body line starts with a fit's number or with `fit`. |
| A9 | `fits:225-236` against `:237-264` | Every refusal comes before the first line of a comparison | Holds. Read: no `stop()` after `:237`. Run: rows 17 and 20. |
| A10 | `pen:27-29`, `tables:9-11` | The header comments on what each script refuses | The code holds; the comments are behind it. `pen`'s still names `R/`, `DESCRIPTION` and the script, where `run`'s was brought up to date in the same commit; `tables`' does not say the `built` table now stops on a bundle and CSVs of two runs. No effect on a run. Read. |
| A11 | `fits:141-149`, `pen:252-260`, `tables:63-75` | Three comparisons of the logged rows to 5 places | Holds. Read: each takes its columns from the frames' names, and none keeps a list. Run: two of the three. |

## Counts

Of round 3's 36 rows: 34 hold, 0 do not hold, 2 no longer apply (9 and 19). The thirteen rows
the commit's ten closures name (2, 3, 8, 9, 10, 12, 16, 17, 18, 24, 27, 28, 30) all hold, or
in the case of 9 no longer apply.

Rows added: 11. 2 do not hold (A1, A2), 3 hold today with nothing holding them (A3, A4, A5),
6 hold (A6 to A11, one of them a comment behind its code).

## Findings

- **[severity: fragile]** `data-raw/recovery_tables.R:61-78` — INSIDE the round-3 fix (commit
  `e630e50`). The new guard's comment says the `built` table "is of the bundle and the others
  of the CSVs: held to one run here, so the machine named is the one that made the numbers
  beside it", and `research/recovery.md:56-57` introduces the table as "the logged run every
  table in this section but the penalised ones is from". `one_run()` is called on two of the
  six files those tables are read from: `recovery.csv` and `recovery_flags.csv`.
  **Reproduced** in the export, with a machine given to the bundle: with one value moved in
  `recovery_states.csv` (`split`'s coverage, by 0.004), in `recovery_starts.csv`, in
  `recovery_gof.csv`, or one description changed in `recovery_designs.csv`, the script exits
  0, "rewrote 9 tables", and the changed value is in the document under a `built` table that
  names the bundle's run. The two files it does hold stop it, as the author showed. The bundle
  already carries the other three as it carries these two: `bundle$states`, `bundle$gof` and
  `bundle$starts` pass the same `one_run()` against their files today (run), and
  `bundle$descriptions` equals `recovery_designs.csv`'s column. One logged run writes all six
  files and the bundle one after another at its end (`run:199-220`), so the two can part only
  by a partial commit or a merge that takes one side of some of them; `recovery_states.csv` has a row for
  `split` and five other hard designs, whose numbers are the machine's. Holding each element
  of the bundle that a file repeats would leave no file named apart.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md
    "One fact derived twice"

- **[severity: fragile]** `data-raw/recovery_run-fits.R:98-101` and `:168` against
  `:177-178`, `:204`, `:220`, `:239` — INSIDE the round-3 fix (commit `e630e50`). The script's
  header (`:20-21`) and its refusal (`:205`) say an output "that is not as its run wrote it"
  is refused. The checksum is of `printed`, the column line and the fit lines, and the reader
  takes it over the lines that do not start with `#`. Every `# ` line is outside it, and the
  comparison prints those lines as what each run said of itself. **Reproduced:** in a copy of
  a 40-fit `split` output, `# cpu Apple M1 Max` changed to another CPU, `# share optimiser
  0.97500` changed to `0.12345`, and the provenance line changed to `the logged run's: code,
  R, unmarked, machine | not the logged run's: nothing`; the comparison exits 0 and shows all
  three as the run's. The lines `one()` reads (`reps`, `errors`, the two digests) are held to
  the body's count or to the other output, so what is unheld is what the comparison only
  relays: the commit, the machine, the run's shares and coverage, and the two sentences about
  the logged run. It needs an edited file, as round 3's four did; a cut cannot remove a middle
  line and leave `# finished`. Passing every line the run prints before the checksum through
  `say()`, and taking the reader's checksum over every line before `# lines md5`, would make
  the sentence true of the whole output.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Scratch files of this round (outputs, the export, the forged files) are under
`/private/tmp/claude-501/-Users-airvine-Projects-repo-peek-35/e3f7b1cc-2ac3-4b20-9283-0bcf20f5afd1/scratchpad/r4.2kscMU/`.
