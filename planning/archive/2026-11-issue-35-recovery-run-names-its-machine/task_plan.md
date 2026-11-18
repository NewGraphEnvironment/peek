# Task: The logged recovery run gives different third decimals on the two machines, on the split design (#35)

The logged recovery run (`data-raw/recovery_run.R occupancy`, 2,000 surveys a design, one seed) gives different numbers on our two machines for one design, `split`, and identical numbers for every other:

| quantity, `split` | run logged at `61b569c` | run logged at `458de81` |
|---|---|---|
| coverage of p | 0.948 | 0.949 |
| fits the optimiser's check flags | 0.949 | 0.947 |
| fits flagged at the boundary, headline row | 0.658 | 0.6585 |

That is 1 to 4 fits of 2,000. The second column was made twice on one machine: from the branch of #2, and from `origin/main`'s own code in a worktree (2026-11-17), with the same three numbers. So the code is not the cause. `split` is the design where occupancy has no finite best slope and fits stop at a limit, which is where the last digits of an optimiser would matter; that reading is a guess, not measured.

`tests/testthat/test-recovery-bundle.R` is not affected: its digest is of the code, and its fingerprint runs the standard designs.

The issue offers three remedies: record the machine in the run, round what is written for hard
designs, or find the cause and remove it. The plan below was approved at the gate on 2026-11-18.

## Context

The logged recovery run (`data-raw/recovery_run.R occupancy`, 2,000 surveys a design, one
seed) gives the same numbers on our two Macs for every design but `split`, where three shares
differ by 1 to 4 fits of 2,000. Nothing in the log, the bundle or `research/recovery.md` says
which machine made a run, so a third-decimal change in `research/recovery.csv` reads as a
change in the code until someone works out again that it is not. The issue offers three
remedies: record the machine, round what is written, or find the cause and remove it.

Outcome: the log, the bundle and `research/recovery.md` name the machine by what can move the
numbers; the cause is on record as measured, with a script that repeats the measurement; and
no number in any CSV changes.

## What exploring found (2026-11-18, read-only, both Macs at `9d854e8`)

- **The log's present fields, and the BLAS, are the same on both Macs.** R 4.5.2
  `aarch64-apple-darwin20`, unmarked 1.5.2, R's BLAS linked to Apple's Accelerate
  (`libRblas.dylib -> libRblas.vecLib.dylib`), R's own LAPACK 3.12.1. They differ in macOS
  (15.6.1 and 26.6.2, so in the Accelerate each ships) and CPU (Apple M1 Max, Apple M4 Max).
  The issue's "BLAS and platform" would print one line for both, so the record also needs the
  OS version and the CPU.
- **Which machine made which numbers.** Run here today, the M1 gives the issue's second column
  (optimiser 1894, headline boundary 1317, p covered 1898 of 2,000: 0.947, 0.6585, 0.949); the
  M4 gives the first (1898, 1316, 1896: 0.949, 0.658, 0.948), which is what `main`'s tables and
  bundle hold. The penalised log of 2026-11-16 (`_04`, `Darwin 25.6.0`) agrees.
- **The cause, measured.** The same 2,000 `split` surveys were fitted on both Macs and compared
  fit by fit. 556 fits differ in something printed; 551 in the log-likelihood at 5 decimals,
  148 by more than 0.001, the largest by 0.5; the start kept differs in 9; the optimiser's code
  in 10 (net 4); the headline boundary flag in 1; whether p is covered in 2; the estimate of p
  at 5 decimals in 248, by at most 0.006. A `split` fit has no finite best slope, so BFGS
  climbs a ridge until its cap (100 gradient steps, code 1, on about 0.95 of fits), and where
  it stands at the cap carries every last-digit difference of the 100 steps before. So the
  three shares are the net of a few flips among hundreds of fits that differ, the cause cannot
  be removed without changing how peek fits, and rounding cannot promise agreement.
- **`data-raw/recovery_run.R` and `R/recovery.R` are in `recovery_sources`**, so a change to
  either moves the bundle's digest: the logged run (16 min on the M4) and the mutation table
  (89 min on the M4) are both owed. `data-raw/recovery_run-penalised.R` is in no model's
  sources, and is not re-run here.
- The issue has no comments. No first-party package the work uses is stale.

## Decided at the gate

- **Remedy: record the machine, and commit the measured cause** (owner, 2026-11-18). Not
  rounding, and no attempt to remove the cause.
- **The machine is named by R platform, OS version, CPU model, BLAS and LAPACK, and never by
  its host name** (owner, 2026-11-18): what can move the numbers, and public-safe in a bundle
  that ships.
- **The logged run and the mutation table are made on the M4, over ssh** (ours: the tables on
  `main` are the M4's, "rebuild where it was built" is `r-packages.md`'s rule for a bundle
  whose values pass through BLAS, and it lets the CSVs come out byte-identical as proof). It
  uses a temporary detached git worktree on the M4, removed after, and about two hours of its
  CPU. Nothing is installed or configured there.
- **The penalised run is not re-run.** Its script prints the machine from the shared function
  at its next run; its 2026-11-16 log already carries a platform line.
- **The article is unchanged**: the machine is not something its reader needs.

## Phase 1: Tests, shown red

- [x] `tests/testthat/test-recovery.R`: `peek:::recovery_machine()` is a named character
      vector, `platform`, `os`, `cpu`, `blas`, `lapack`, one string each; `platform` is
      `R.version$platform` and `lapack` carries `La_version()`; no field is the host's name; a
      library path under a home directory is written from `~` (through the path helper, given
      a made-up home)
- [x] `tests/testthat/test-recovery-bundle.R`, "the bundle says where it came from":
      `bundle$built$machine` has the names `recovery_machine()` returns, and its `platform`
      and `os` are not `NA`
- [x] Run both files and record the failures in `progress.md` (no `recovery_machine()`; no
      `machine` in the bundle)

## Phase 2: `recovery_machine()` and the scripts that print it

- [x] `R/recovery.R`: `recovery_machine()`, internal, beside `recovery_code_digest()`.
      `platform` from `R.version`, `os` from `utils::osVersion`, `cpu` from
      `/usr/sbin/sysctl -n machdep.cpu.brand_string` on macOS and `/proc/cpuinfo` on Linux
      (`NA` where neither answers; `system2()`'s status read, never its error), `blas` from
      `extSoftVersion()`, `lapack` from `La_library()` and `La_version()`; a path under the
      home directory starts at `~`
- [x] `data-raw/recovery_run.R`: print the five lines in the log's header, and store the
      vector as `built$machine`
- [x] `data-raw/recovery_run-penalised.R`: its own `platform` line becomes the same five, from
      the function (one writer for one fact)
- [x] `data-raw/recovery_tables.R`: a `built` table, read from the model's bundle
      (`inst/vignette-data/recovery_<model>.rds`): commit, date, surveys, seed, R, unmarked and
      the five machine fields. A bundle with no `machine` stops the script; shown red by hand
      against `main`'s bundle
- [x] Phase 1's `test-recovery.R` test passes; the bundle test stays red until Phase 5
- [x] After the plan review (`review-35.md`, 9a): `recovery_machine()` takes `home`, and a test
      holds its paths to it
- [x] After the review (7): a short run of the penalised script prints the five fields and
      writes nothing; its header in `progress.md`
- [x] After the review (16): `data-raw/recovery_run.R` prints one line when the bundle it is
      about to replace names another machine, and the penalised run's "does not reproduce"
      stop prints this machine and the bundle's

## Phase 3: The cause, as a measurement that can be repeated

- [x] `data-raw/recovery_run-fits.R <model> <design> [other machine's output]`: fits the logged
      run's surveys of one design (same seed, same calls in the same order as
      `recovery_run()`), and prints a header (commit, machine) and one line a fit: start kept,
      optimiser code, each failed check, whether each quantity is covered, log-likelihood,
      coefficients. Given another machine's output, it prints instead how many fits differ in
      each field and every fit where a flag differs, side by side. It refuses two outputs made
      from different code (the digest), designs, seeds or counts of surveys, and a dirty tree;
      shown red by hand (review 12: by digest, not commit, so a later machine can be compared
      with today's output)
- [x] Guard, by hand: its counts for `split` on this Mac equal `recovery_run()`'s flags for the
      same seed (1894, 1317, 1898), so the script is fitting the surveys the logged run fits
- [x] Push the branch and make a detached worktree of it on the M4 (review 2: the script needs
      this branch's `recovery_machine()`), under a login shell, with the locale and thread
      variables recorded (review 11)
- [x] Run it for `split` on both Macs at one commit; commit the comparison as
      `data-raw/logs/recovery_run/<yyyymmdd>_recovery_run-fits_occupancy_split.txt`, and the
      two per-fit outputs beside it (review 13: they are the comparison's only input, and an
      OS update makes today's unrepeatable)
- [x] Run it for one standard design (`camera_weeks`) and one whose fits sit at psi = 1
      (`low_p`, review 17b) the same way, to put a number on "identical on every other
      design"; a design whose two outputs are byte-identical is recorded by its checksum in
      the comparison log, and its outputs are not committed
- [x] The comments on why a hard design differs by platform (`R/recovery.R`, the penalised
      script, `tests/testthat/test-recovery-bundle.R`): read against these runs and corrected
      only where they contradict them (moved here from Phase 7, review 1, so the review of
      Phase 4 sees them and nothing under `R/` is edited after a long run)

## Phase 4: Mutation rows, then the review, before either long run

- [x] `data-raw/recovery_mutate.R`: a row for the machine recorded without a field (the
      `test-recovery.R` test and the bundle test notice), one for a home path written whole,
      and one for a field holding the host's name (review 9b)
      (four rows: the helper's test has one of its own, `home-neighbour`)
- [x] `lintr` compared per file against `origin/main`; `devtools::document()` writes nothing;
      `devtools::test()` passes but for the bundle tests the logged run is owed to
- [x] `/code-check branch`, three rounds at least; fixes land as commits (four rounds, ended
      on an enumeration of 47 places: `progress.md`)
- [x] `git merge origin/main` (nothing had landed: `origin/main` is still `9d854e8`, 17:13 UTC)

## Phase 5: The logged run, on the M4

- [x] The review of Phase 4 changed the fits script, so Phase 3's logs are made again, and
      last in this phase, after the run is committed: the script refuses while the bundle or
      the CSVs are uncommitted, and its footer says whether the code is the logged run's
- [x] Push the branch. On the M4: a fresh detached worktree of the pushed tip in a temporary
      directory (review 10), `Rscript data-raw/recovery_run.R occupancy` under `nohup caffeinate -i`, its
      log written there; a local waiter that ends on the log's `finished` line or on an R error
- [x] Copy back the six CSVs, the bundle and the log
      (`data-raw/logs/recovery_run/<yyyymmdd>_recovery_run_occupancy.txt`)
- [x] Proof the copy is the run's (review 5): checksums of the seven files at both ends, the
      log's `wrote` lines, `built$commit` equal to the pushed tip, `digest` equal to the log's
      `code digest` line
- [x] Proof that no number moved (review 6): no `research/*.csv` differs from `main`'s; the
      bundle's constants (`descriptions`, `facts`, `rule`, `bar`, `gof_scenarios`) and its
      computed elements (`summary`, `flags`, `states`, `gof`, `starts`, `fingerprint`) are each
      `identical()` to `main`'s, compared apart. If a computed element or a CSV moves, the M4
      is not what it was on 2026-11-17: its new numbers are committed with the record, the
      prose is read against them, and the penalised run is owed
- [x] `Rscript data-raw/recovery_tables.R`; the full suite passes here, bundle tests included
- [x] Commit the run

## Phase 6: The mutation table, on the M4

- [x] Push; a fresh worktree of the new tip on the M4; the three new rows first, by id (review
      3), their `red:` lines naming the tests they were written for (review 8)
- [x] `Rscript data-raw/recovery_mutate.R` the same way; copy the log back
      (`data-raw/logs/recovery_run/<yyyymmdd>_recovery_mutate_occupancy.txt`)
- [x] Every row NOTICED; read the list of tests no row turned red against the reasons
      `research/recovery.md` gives, and add a row for any test of this branch on it
- [x] Remove the M4's worktree; commit

## Phase 7: What is known, written down

- [x] `research/recovery.md`, "Outside it", `split`: the cause as measured (Phase 3's counts,
      from its log), that every number of `split` is the machine's to about the third decimal,
      and how to read a change there: against the generated `built` table, moved under
      "## Occupancy" and worded as the logged run's (review 15). The "first machine" and
      "second machine" sentences go; one sentence keeps which machine the penalised tables are
      from, from that run's log. Header: `Verified`, #35, the new script, and that one table
      is read from the bundle
- [x] `research/recovery.md`, "Each guard shown red": this table run, and the log of any row
      added after it (review 14)
- [x] `data-raw/logs/recovery_run/README.md`: the `recovery_run-fits` logs, and that a run's
      header names its machine from this date
- [x] `CLAUDE.md`, "The evidence is logged": rebuild on the machine the bundle's `built` names,
      and read a third-decimal change on `split` against it (peek#35)
- [x] `NEWS.md`: one line

## Phase 8: Archive and pull request

- [x] `/planning-archive`, its README carrying `Measurement` (Phase 3's counts, the two
      machines, what changed because of them) and `Evidence` (the log prefix)
- [x] `git fetch`; re-read `origin/main` and the issue body; `/gh-pr-push` (PR #41; `origin/main`
      had not moved and the issue body was as planned from, with no comment)

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- **The record exists and is held:** the two tests are red before `recovery_machine()` and the
  new bundle, green after; two mutation rows turn them red again.
- **No number moved:** the six CSVs are byte-identical after the M4's run, and the bundle is
  `identical()` to `main`'s outside `built` and `digest`.
- **The record tells the machines apart:** the M1's and the M4's `recovery_machine()` differ
  in `os` and `cpu`, printed side by side in Phase 3's log header.
- **The cause is the one written:** Phase 3's script reproduces the logged run's three counts
  on each Mac before its comparison is read, and its `camera_weeks` run shows what "the same"
  means on a design that converges.
- **Guards that are not tests of `R/`** (the tables script's stop, the fits script's refusal)
  are each shown red by hand when written, with the output in `progress.md`.

