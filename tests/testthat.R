# This file is part of the standard setup for testthat.
#
# Where should you do additional test configuration?
# Learn more about the roles of various files in:
# * https://r-pkgs.org/testing-design.html#sec-tests-files-overview
# * https://testthat.r-lib.org/articles/special-files.html

library(testthat)
library(peek)

# DESCRIPTION runs the test files side by side (peek#151). A check that runs them all
# (NOT_CRAN=true) takes 4 test processes with BLAS held to one thread each, where the caller has
# set neither: measured on the check's runner, in data-raw/logs/check_time/. A CRAN-like run
# keeps testthat's two processes.
if (identical(Sys.getenv("NOT_CRAN"), "true")) {
  if (is.na(Sys.getenv("TESTTHAT_CPUS", unset = NA))) Sys.setenv(TESTTHAT_CPUS = "4")
  if (is.na(Sys.getenv("OPENBLAS_NUM_THREADS", unset = NA))) Sys.setenv(OPENBLAS_NUM_THREADS = "1")
}

test_check("peek")
