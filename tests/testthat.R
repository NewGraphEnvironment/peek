# This file is part of the standard setup for testthat.
#
# Where should you do additional test configuration?
# Learn more about the roles of various files in:
# * https://r-pkgs.org/testing-design.html#sec-tests-files-overview
# * https://testthat.r-lib.org/articles/special-files.html

library(testthat)
library(peek)

# DESCRIPTION runs the test files side by side (peek#151). A check that runs them all
# (NOT_CRAN=true) takes 4 test processes, each held to one OpenMP and one BLAS thread, where
# the caller has set none of these: left at a thread a core, the processes spend their time
# waiting on each other. Measured on the check's runner, in data-raw/logs/check_time/. A
# CRAN-like run keeps testthat's two processes.
if (isTRUE(as.logical(Sys.getenv("NOT_CRAN")))) {
  if (is.na(Sys.getenv("TESTTHAT_CPUS", unset = NA))) Sys.setenv(TESTTHAT_CPUS = "4")
  if (is.na(Sys.getenv("OMP_NUM_THREADS", unset = NA))) Sys.setenv(OMP_NUM_THREADS = "1")
  if (is.na(Sys.getenv("OPENBLAS_NUM_THREADS", unset = NA))) Sys.setenv(OPENBLAS_NUM_THREADS = "1")
}

test_check("peek")
