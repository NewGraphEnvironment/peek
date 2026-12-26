# Check time runs

How long the test suite takes, test by test, before and after peek#151 split the three slowest
recovery test files and ran the files side by side.

- **What produced these.** `data-raw/check_time.R <tree> <out>`, which says at its head what a
  run does. Each `.csv` opens with lines starting `# ` (the commit, R, the processor, the BLAS,
  the test processes asked for and started, the elapsed seconds), then one row a test. Seconds
  by test are written for serial runs only.
- **The filename.** `yyyymmdd_i<N>_check_time_<arm>.csv`: the UTC date, the issue, and what ran
  (`serial-base`: the tree before the split, one file after another). A `runner-` arm ran on the
  check's own Linux runner, from a temporary workflow (`.github/workflows/check-time.yaml` in this
  branch's history); the others ran on the machine they name. `serial-split` is the split tree one
  file after another, `parallel-own` the split tree as `tests/testthat.R` sets it, `-arms` one row
  for every arm of the run, `-probe` single files run four at once.
- **Comparing two.** `data-raw/check_time.R --compare <a> <b>`.
- **The `devtools::test()` record** (`_devtools_`) holds counts only, so its two runs are compared
  by count; test names are compared through the installed runs' tables.

## What did the runner show? (run 51873652888, 2026-12-26 UTC)

GitHub's 4-processor Linux runner, R 4.6.2, OpenBLAS; processor models differ between runners, so
times are compared within one runner. Every run had 667 tests and 5,691 expectations, none failed,
13 skipped, and the names and counts match the tree before the split (`main` at 9c47b48).

Four candidate worker counts ran back to back on three runners, each held to one OpenMP and one
BLAS thread. Each time is divided by the best on the same runner and the ratios averaged; of the
counts within 10% of the smallest mean, the fewest is taken.

| test processes | runner 1 (s) | runner 2 (s) | runner 3 (s) | mean ratio |
|---|---|---|---|---|
| 2 | 1,543 | 1,453 | 1,555 | 1.184 |
| 3 | 1,407 | 1,387 | 1,450 | 1.105 |
| **4** | 1,321 | 1,189 | 1,338 | **1.000** |
| 6 | 1,403 | 1,226 | 1,401 | 1.047 |

4 is chosen; 3 misses the 10% limit by half a point. Through `tests/testthat.R` itself the same
setting took 1,334, 1,179 and 1,343 s.

| one file after another | processor | run 1 (s) | run 2 (s) | processors used |
|---|---|---|---|---|
| before the split, threads as R finds them | EPYC 7763 | 3,774 | 3,781 | 2.8 |
| after the split, one thread | Xeon Platinum 8573C | 2,669 | 2,742 | 1.0 |

On the same processor model as runners 1 and 3, the suite went from 3,774 to 3,781 s to 1,321 to
1,343 s, about 2.8 times shorter.

## Why is OpenMP held to one thread?

R on Linux links libgomp, as do `stats`, `mgcv`, `stringdist`, `TMB` and `unmarked`, and each
process takes a thread a processor. Test processes side by side then wait on each other. A first
measurement (run 51834792023, 2026-12-25) left OpenMP alone: 2 and 4 test processes took 8,915 to
10,560 s, where one file after another, on other runners of the same run, took 1,875 to 2,358 s,
and the jobs with the test processes were cancelled at their 330-minute limit. Holding BLAS to one thread did not help. The probe of the second run
(`-probe.csv`) ran single files four at once: the occupancy recovery file was killed at 1,500 s
with OpenMP threads unset and took 234 s with them at one; the removal file took about 77 s either
way. The Mac builds of `unmarked` and `TMB` link no OpenMP, which is why no local run showed it.
