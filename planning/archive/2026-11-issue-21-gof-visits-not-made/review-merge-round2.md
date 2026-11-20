# Review of the merge, round 2: round 1's fixes and the logged run's outputs

Reviewed at `8d41265` (`7cf4d3e` the logged run, `8d41265` round 1's fixes), 2026-11-20
00:30Z to 00:40Z, on the Apple M1 Max (macOS 15.6.1), in one detached worktree of `8d41265`,
removed afterwards (`git worktree remove --force`; the checkout and `peek-23` untouched).
Nothing in the checkout was edited but this file. `origin/main` fetched first: `7824e91`.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 under "Mechanisms" (table rows skipped), and the
  leads of "Documentation Staleness" and "A link to a repo-hosted artifact must be *tracked*,
  not merely present". The rest of "Rules that stand alone", "Security" and "Spreadsheets and
  PDFs" not read.
- `code-check-r.md`: 7 headings read (the first 20 to 45 lines of each, which is all of four
  of them): "Read-back shape must match write-back shape"; "Regenerated binaries churn git
  even when nothing changed"; "Tests that silently do not run"; "testthat counts an uncaught
  error under `error`, not `failed`"; "`identical()` on two reader results tests the reader,
  not the file"; "testthat's failure snapshots land in `tests/` and ride in on `git add -A`";
  "Verify a float-formatting fix in its consumer, not through `as.numeric()`". The others not
  read: this round's change is prose, six CSVs, a bundle and a log.
- `code-check-shell.md`: the leads of 5: "`git diff a..b` compares TIPS"; "Git plumbing calls
  whose default answers a different question"; "A verification command can be shadowed by a
  shell function or alias" (`diff` is a function here, so the log comparison below was
  repeated with `command diff`); "A failed `git fetch` leaves the comparison you make next
  reading stale refs"; "`git worktree prune` deregisters every missing worktree in the repo,
  not only yours". The others not read.
- `code-check-spatial.md`: none (nothing spatial).

## Findings

No defect in the code or in the logged run's outputs. Three slips inside round 1's fixes, all
prose, and one part of round 1's fourth finding that no commit took up.

- **[severity: fragile]** `planning/archive/2026-11-issue-21-gof-visits-not-made/README.md:73-74`
  — the Evidence paragraph cites logs that are not in the tree at `8d41265`.
  (1) `data-raw/logs/recovery_run/20261120_recovery_*` "(both again on the merged code, on the
  Apple M4 Max)": the glob matches one file, `20261120_recovery_run_occupancy.txt`; there is no
  mutation log of that date, so "both" is said of one. (2) `20261120*` under
  `data-raw/logs/bayesian_alignment/` matches nothing. (3) `2026111[89]*` there matches the two
  files of 20261118 (both this branch's, at `1a6b6c9` and `7f61078`) and no file of 20261119:
  there is none, and a log written now is dated 20261120, so the `9` names nothing. (4) The
  second alignment glob is bare (`` and `20261120*` ``), with no directory. Both missing logs
  are the ones still to come, so this is a sentence written ahead of its evidence, not a wrong
  one yet: when they land, check each against it by name and by machine. The mutation table is
  not running on this machine (no such process here at 00:32Z), which fits the M4 Max and does
  not show it; a mutation log's header names no machine, so the place that says where it ran
  is the prose.
  - **Rule:** code-check.md "A link to a repo-hosted artifact must be *tracked*, not merely present"
  - inside a round 1 fix: yes

- **[severity: fragile]** `data-raw/logs/recovery_run/README.md:62` — "the log's header
  predates the lines that name a machine" is not true by the clock. The lines were committed
  at `5b6524f`, 2026-11-18T15:42:33Z (author and committer date), on #35's branch; this log
  started at 16:15:49Z, 33 minutes later, at `7a4e84e` (16:14:30Z), which does not have
  `5b6524f` in its history (`git merge-base --is-ancestor`: no; `recovery_machine` occurs 0
  times in `7a4e84e:data-raw/recovery_run.R`). What the header predates is the first log that
  carries the lines (17:14:23Z). The same fact is stated correctly six lines up, `:56-57`
  ("started earlier that day on code without those lines"); the parenthesis wants that
  wording: the code it ran on did not have the lines.
  - **Rule:** code-check.md "One fact derived twice"
  - inside a round 1 fix: yes

- **[severity: fragile]** `research/recovery.md:369-370` — "byte for byte the same from the
  run the table above names". The claim is true (below). The pointer is not: the table above
  that sentence is the states table (`:313-328`), which names no run; the table that names
  the run is the first of "## Occupancy" (`:64-78`), five tables up. The file's other two
  pointers to it say where it is: "the table at the head of this section" (`:194`), "the table
  in the Occupancy section" (`:3-4`).
  - **Rule:** none
  - inside a round 1 fix: yes

- **[severity: fragile]** `planning/archive/2026-11-issue-35-recovery-run-names-its-machine/README.md:73-75`
  — the last sentence of round 1's fourth finding is not fixed at `8d41265` and is not among
  the things listed as still to do (those are in #21's archive). "`20261118_*`: … the logged
  run (`_recovery_run_occupancy.txt`) and the mutation table (`_recovery_mutate_occupancy.txt`)"
  matches, since the rename, `20261118_02_recovery_run_occupancy.txt` and
  `20261118_02_recovery_mutate_occupancy.txt` as well, which are #21's (`7a4e84e`, `b7b5038`).
  - **Rule:** code-check.md "Written data outlives the fix"
  - inside a round 1 fix: no

## Round 1's fixes, each against its source (hold)

- **README `:54-57`, which headers name a machine.** Of the eight `*_recovery_run_occupancy.txt`
  logs, two have `platform`, `os`, `cpu`, `blas` and `lapack` lines: `20261118_…` (started
  17:14:23Z, `dda8c19`) and `20261120_…` (00:08:18Z, `b322960`), both Apple M4 Max on macOS
  26.6.2. `20261118_02_…` (16:15:49Z, `7a4e84e`) has none, and started earlier that day than
  #35's. The five penalised logs are all of 2026-11-16 and carry one `platform … | Darwin …`
  line, no CPU; none exists from #35 on, so for a penalised run the sentence is about the
  script, which does call `recovery_machine()` (`data-raw/recovery_run-penalised.R:148`).
- **README `:61-64`, the M1 Max.** The log's `split` rows read 0.949, 0.9470 and 0.6585, the
  M1 Max's three in `research/recovery.md:173-176` and in #35's per-fit comparison; the other
  three logs of the same code family (`20261117_02`, `20261118`, `20261120`) read 0.948, 0.949
  and 0.658. That is the evidence that separates the machines. "peek#21's archive says so"
  now rests on the Evidence sentence the same commit wrote, beside the older "the second of
  #35's two machines" (`README.md:52`, `progress.md:66`). "before `main` carried the rule":
  PR #41 merged 2026-11-19T18:15:24Z.
- **`research/recovery.md:60-62`, which tables are from the logged run.** Ten tables in
  "## Occupancy": nine between markers, which `data-raw/recovery_tables.R` writes, and one
  without (`:250`, the boundary rule's). Of the nine, seven are of the logged run (`built`
  from the bundle; `designs`, `list`, `flags`, `states`, `gof`, `starts` from its six CSVs)
  and two are the penalised ones (`recovery_penalised.csv`). So "every table … bar the
  penalised ones and the boundary rule's" is exact.
- **`research/recovery.md:368-370`, `recovery_states.csv`.** Three commits wrote it:
  `a89daa1` (#20, with `20261117_02_recovery_run_occupancy.txt`, the first log with state
  rows: the five before it have none), `62baf42` (this branch's M1 Max run) and `7cf4d3e`.
  Blob `0224735` at `a89daa1`, at `origin/main` and at `8d41265`; `7ede7da` at `62baf42`. So
  "first logged in `20261117_02_…` and byte for byte the same from" the run of 2026-11-20
  holds, by the file's own hash. The sentence rightly does not name the run between.
- **Archive README `:71-73`, the first glob.** `20261118_02_recovery_*` matches exactly the two
  `_02` files; `b322960` renamed them; the plain names of that day are `dda8c19`'s run and
  `39f26ef`'s table.

## The logged run's outputs at `7cf4d3e` (hold)

- **Tables.** `Rscript data-raw/recovery_tables.R` in the copy: "rewrote 9 tables", exit 0,
  and `git status` clean after it, so `research/recovery.md` is exactly what the script writes
  from the committed CSVs and bundle, and `one_run()` passes on them.
- **Bundle.** `built`: commit `b32296047662060f2249659575c78980eb76c037`, date
  2026-11-20T00:24:51Z, 2000 surveys, seed 20261115, R 4.5.2, unmarked 1.5.2, and the five
  machine fields of the Apple M4 Max; `digest` `bde8f78b2a19189c4a4f2bb8d8034614`. Against
  the log: its `commit`, `code digest`, machine lines and `finished` line are the same, and it
  prints no `NOTE` of another machine's bundle. `gof` has five rows, `stop` and `ran`, the
  fifth with `ran` 0 and both `NA`. Against `main`'s bundle: `summary`, `flags`, `states`,
  `starts`, `fingerprint`, `descriptions`, `facts`, `rule` and `bar` identical; `gof`,
  `gof_scenarios`, `digest` and `built` differ, as they should.
- **"the machine the bundle it replaced names"** (README `:71`): the bundle at `e581372` is
  `main`'s byte for byte (md5), built at `dda8c19`, and its machine is identical to the new
  bundle's.
- **CSVs.** By blob: `recovery.csv`, `recovery_flags.csv`, `recovery_states.csv`,
  `recovery_starts.csv` and `recovery_designs.csv` at `8d41265` are `origin/main`'s;
  `recovery_gof.csv` is the branch's, and against `main`'s gains the columns `stop` and `ran`
  and the row `stops`. So "the other five CSVs came out byte for byte as `main` had them"
  (README `:73`) and "Five of the six CSVs are byte for byte main's" (`7cf4d3e`'s message)
  hold. The header's "every CSV but the goodness-of-fit one byte for byte as it was"
  (`research/recovery.md:4-5`) holds against `main` and the run the header's "Verified" names;
  against this commit's own parent three CSVs changed (`split`'s rows, back from the M1 Max's
  to the M4 Max's), which the README entry's wording avoids by naming `main`.
- **Log against `main`'s log of 2026-11-18** (`command diff`): 43 lines differ, all of them
  seconds taken, the three header lines, `finished`, and the fifth scenario's two lines. Its
  gof lines: 0.040, 0.545, 1.000, 0.130, and "the check was not run on any of 200 surveys".
- **Penalised tables.** The 27 unpenalised rows of the twelve package designs in
  `recovery_penalised.csv` equal `recovery.csv`'s in truth, mean, bias, MC error and coverage
  (max difference 0), so `research/recovery.md:578-580` is true again; it was not at `e581372`,
  where `split`'s coverage was the M1 Max's.
- **Tests**, `NOT_CRAN=true devtools::test(filter = "recovery-bundle|recovery$|pk_diag_gof")`
  in the copy, twice: `[ FAIL 0 | WARN 0 | SKIP 0 | PASS 262 ]`; 40 `test_that()` blocks
  (`test-pk_diag_gof.R` 15 blocks, 72 expectations; `test-recovery-bundle.R` 4, 57;
  `test-recovery.R` 21, 133), 0 errors, skips counted from the reporter (`n_skip` 0). 32
  seconds. The digest test passes on this machine against the M4 Max's bundle.

## Older than the merge, noted and not findings of it

- `data-raw/logs/recovery_run/README.md:8-10`: "It writes `research/recovery.csv`,
  `research/recovery_flags.csv`, `research/recovery_gof.csv` and the bundle": the run writes
  six CSVs. `main`'s sentence, unchanged.
- `research/recovery.md:13-15`: "the tables below are written from those by
  `data-raw/recovery_tables.R`, and one … from the run's bundle" leaves out the boundary
  rule's table, which no script writes. The same words were on both branches before the merge;
  the Occupancy sentence now says it right.

## What I ran, and what I could not check

Ran: `git fetch`; blob hashes of the six CSVs at `8d41265`, `origin/main`, `e581372` and
`1536685`; the history of `recovery_states.csv`; the headers of every run, penalised and
per-fit log; each glob of the Evidence paragraph with `ls`; `readRDS` of the bundle at
`8d41265`, `e581372`, `origin/main` and `1536685`; `data-raw/recovery_tables.R` and
`git status`; the three test files, twice; `command diff` of the two M4 Max logs; a compare of
the penalised CSV's unpenalised rows with `recovery.csv`; `git log -S recovery_machine` and
`git merge-base --is-ancestor` for the dates in the second finding.

Not checked:

- `tests/testthat/test-recovery-occupancy.R`, the logged run and the mutation table, as asked.
- That the eight files "were copied back with equal checksums at both ends" (`7cf4d3e`): the
  other end is the M4 Max.
- That this branch's mutation table of 2026-11-18 (`_02`) ran on the M1 Max, and that the one
  running now is on the M4 Max: a mutation log's header names no machine.
- The article built against the new bundle, `R CMD check` (running in the checkout), pkgdown,
  lintr, and the alignment check on the merged tree.
- The mutation paragraph of `research/recovery.md` (`:504-517`) and the rest of #21's archive
  (`progress.md`, `task_plan.md`, `review-round*.md`), which are to be rewritten.
