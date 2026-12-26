## Outcome

`R CMD check` on a pull request took 40 to 67 minutes. The three slowest recovery test files
(overlap, multiscale, occupancy) are now two files each, the test files run side by side, and the
check takes 4 test processes, each held to one OpenMP and one BLAS thread. No recovery test was
dropped or shortened, and no file under `R/` changed. The first run on the check's runner was several
times slower side by side than one file after another, because each process took an OpenMP
thread a processor; the Mac builds of `unmarked` and `TMB` link no OpenMP, so no local run showed
it. On Linux a local `devtools::test()` needs `OMP_NUM_THREADS=1` for the same reason, which
`CLAUDE.md` and `research/lessons.md` say.

## Measurement

The same test counts (5,354 passed, 21 skipped, none failed) on `main` and on the branch:

| | `main` (run 51847835424) | branch (run 51888284409) |
|---|---|---|
| check step | 55 min 50 s | 24 min 35 s |
| job | 57 min | 26 min |

The check step is 2.3 times shorter, and `timeout-minutes` went from 90 to 70. On the runner, 4
test processes had the smallest mean time of 2, 3, 4 and 6, with 3 outside the 10% limit by half a
point. Locally the suite went from 1,550 s one file after another to 340 s with 4 processes, and
splitting alone moved nothing (1,544 s). The tables are in `data-raw/logs/check_time/README.md`,
and what was learned about threads in `research/lessons.md`.

## Evidence

`data-raw/logs/check_time/2026122[56]_i151_*`, `data-raw/logs/bayesian_alignment/2026122[56]_i151_*`

Closed by: the pull request for branch 151-r-cmd-check-takes-40-to-67-minutes-split
