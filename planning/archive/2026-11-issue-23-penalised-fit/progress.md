# Progress — Measure a penalised fit on the hard designs: a measurement, not a change (#23)

## Session 2026-11-16

- Plan-mode exploration — phases approved by user
- Created branch `23-measure-a-penalised-fit-on-the-hard-desi` off origin/main
- Scaffolded PWF baseline from issue #23 with approved phases
- Next: start Phase 1
- Plan review (Plan agent) folded in: `review-plan.md`, b48c190
- Phases 1-2: script a95f7f1, guard (a) made per-survey 420b7d5 after it missed a 1.01 Hessian, bootstrap refit fix 43d3283, lint 8193ca5
- Full run 01 stopped at guard (a) on closure survey 45 (a missing singular-Hessian note); fixed b7a1372
- Full run 02 (21:14-21:50Z): guard (c) green on 11 designs; logs and CSV d33d6c2
- Bootstrap issue filed as #31, attached to #9 (track:detection)
- Write-up 37a1127; alignment check PASS 969bc77
- Next: merge origin/main, tests, /code-check branch, archive, PR
- /code-check branch: four rounds (9956a1d, c765c3c, 87b70d8, 4a19e4a), ended by round 4's enumeration of every graded claim; findings.md
- #22 merged to main during review (R/recovery.R: flags gain `ran`, a check not run is NA). Merged origin/main at c581d66 (conflict in recovery_tables.R's header, both kept); tables re-render unchanged; tests 630 pass; full penalised run re-run on the merged tree as `20261116_03`
- Re-run `20261116_03` at c581d66 (22:31-23:08Z): guard (c) green against #22's flags; `recovery_penalised.csv` byte-identical
