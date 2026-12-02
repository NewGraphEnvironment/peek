# Progress — Backlog move 11: Removal's statistic that keeps sites apart, and multi-scale above 0.5 (#109)

## Session 2026-12-02

- Plan-mode exploration — phases approved by user
- Created branch `109-backlog-move-11-removal-s-statistic-that` off origin/main
- Scaffolded PWF baseline from issue #109 with approved phases
- Next: start Phase 1

## Phase 1, 2026-12-02
- Completed: members re-check (batch 14 free); `recovery_gof_choose_removal()` and its tests; two-pass scenarios; `data-raw/removal_gof_choose.R`, first run on the M1 Max (chisq_sites by the last step, log `20261202_i109_`); the Plan review folded in (`review-plan.md`); the script then writes a bundle, joins `runs_list.tsv` as `remgof`, and two bundle tests hold the package's statistic to it (checked end to end with an M1 Max bundle, not kept).
- Commits: 30e506c, e31cc18, fda9a01 (the bundle half rides with Phase 2)
- Next: the bundle rebuilt on the M4 Max with the others.

## Phase 2, 2026-12-02
- Completed: `gof_checks()`, one row per statistic from one bootstrap, named and unnamed reasons, each statistic's own filter; removal's `gof_sites`; the gof table's `check` column; `runs_compare.R` keyed on it; live test of both rows at three and two passes (measured 0/0, 5/3, 5/40, NA/2, NA/36 of 40).
- Commits: fda9a01
- Next: Phase 3.

## Phase 3, 2026-12-02
- Completed: members re-check (batch 15 free); the floor above 0.5's facts, cells, rule and reader with tests; the reader in every in-rule read (tests, both scripts); the samples script's `floor_high` line, answer, bundle fields and closing stop; probe at 1,000 surveys a kind read 0.96 at 0.6 and 0.98 at 0.7 (findings.md), the value the package holds.
- Commits: 28a574f, 25b2851
- Next: Phase 4.

## Phase 4 (in progress), 2026-12-02
- Mutation rows: 35 new, six re-pointed; 39 run by id, 37 noticed at first (`data-raw/logs/recovery_run/20261202_i109_recovery_mutate_rows.txt`); the two unnoticed (rem-gof-choose-level-three, rem-gof-choose-back) had tests that could not tell; strengthened, both noticed by id at 51c48eb's parent.
- Alignment check: anchors, a `gof_sites_statistic` row and counts; passes (34869b3, 51c48eb).
- `/code-check branch`: round 1 (runs_compare.R's uncompared keys, fixed 8ff6f89), round 2 (two citations moved by a test commit, stale counts, fixed 51c48eb), round 3 spawned 16:41Z.
- `main` had not moved at 16:20Z, so no merge.
- Round 3 (spawned 16:41Z): Clean; it named the mechanism of rounds 1 and 2 (a second copy of a fact kept by hand) and checked every place it reaches. Loop ended clean at round 3, no round finding a defect inside a fix.
- Timing: the M1 Max probe (36 kinds at 1,000 surveys, 2 min on 8 workers) puts the samples run's 66 kinds at 10,000 at roughly half an hour on the M4's 14 workers before load; the M4 read load 2.5 with no Rscript running at 16:22Z.
- Logged runs: eleven on the M4 Max at e23e9dd, launched 16:49Z, all rc 0 by 18:50Z; collected in the launch clone, 24 files back with checksums equal; `runs_compare.R origin/main` moved only what the plan named (findings.md). Committed 2e7eedd; one bundle test fixed (7ff5213); the whole suite 582 tests green but that one, then that file 535 green.
- Mutation table launched on the M4 Max at 7ff5213, 19:22Z (761 rows, 4 workers).

## Phase 5, 2026-12-02
- Completed: `research/recovery.md` tables rewritten by `recovery_tables.R`; its prose (the removal gof section with how `gof_sites` was chosen, the floor above 0.5, the rule, the limits, the header); both articles (removal: both rows, guards; multi-scale: the conditions with the floor above 50%, a table of it, guards); NEWS; lessons; CLAUDE.md. All three changed articles render; references and naming tests pass; `check_pkgdown()` clean. Tree scan: only the branch's own host names, reworded (94d66e2); four hits on `main`, not this branch's, left.
- Code-check rounds 4 (eight claims, fixed 1de8299), 5 (two claims, fixed 28ac118), 6 (the rule's description in a second copy, a defect inside round 5's fix; every copy enumerated and fixed, 92d43b2).
- Commits: 4de0123, 08c4c43, 94d66e2, 1de8299, 28ac118, 92d43b2, 493ed07
- Next: the mutation table's result into "Each guard shown red"; a last round over that and CLAUDE.md; the verdict; archive; PR.
- Mutation table: 761 of 761 noticed at 7ff5213, 2 h 17 min on the M4 Max; 566 of 582 tests red, the 16 others the known kinds; the samples script's stop shown red by hand (ee775bc).
- Code-check rounds 7 (one claim in the new paragraph, fixed 7ec9516). The loop ended on enumeration after 7 rounds (round 6 had found a defect inside round 5's fix): the nine copies of the choosing rule's description, and every claim of the diff after round 6. Verdict written at 7ec9516. Seven review rounds plus the Plan review: past the five-a-task bound, said in the report.
- Lint against `main`: one new lint (a long guard line), wrapped (7bc7fe1); the rest as on `main`.
