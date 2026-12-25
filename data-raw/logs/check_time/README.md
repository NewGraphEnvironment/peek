# Check time runs

How long the test suite takes, test by test, before and after peek#151 split the three slowest
recovery test files and ran the files side by side.

- **What produced these.** `data-raw/check_time.R <tree> <out>`, which says at its head what a
  run does. Each `.csv` opens with lines starting `# ` (the commit, R, the processor, the BLAS,
  the test processes asked for and started, the elapsed seconds), then one row a test. Seconds
  by test are written for serial runs only.
- **The filename.** `yyyymmdd_i<N>_check_time_<arm>.csv`: the UTC date, the issue, and what ran
  (`serial-base`: the tree before the split, one file after another).
- **Comparing two.** `data-raw/check_time.R --compare <a> <b>`.
- **The `devtools::test()` record** (`_devtools_`) holds counts only, so its two runs are compared
  by count; test names are compared through the installed runs' tables.
