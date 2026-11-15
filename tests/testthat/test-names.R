# Every exported function is named `pk_<family>_<detail>`, where the family is one of the
# stems in `pk_families` (R/peek-package.R). The rule is in CLAUDE.md, "Names and families".
names_off_scheme <- function(exports, stems) {
  pattern <- paste0("^pk_(", paste(stems, collapse = "|"), ")_[a-z0-9]+(_[a-z0-9]+)*$")
  exports[!grepl(pattern, exports)]
}

test_that("the name check tells a name on the scheme from one off it", {
  stems <- peek:::pk_families
  expect_gt(length(stems), 0)
  on_scheme <- c("pk_records_read", "pk_fit_occupancy", "pk_diag_gof", "pk_history_build_weekly")
  off_scheme <- c(
    "pk_bogus_x", "records_read", "pk_occupancy_fit", "pk_fit", "pk_fit_", "peek_fit_occupancy",
    "pk_fit_Occupancy", "pk_fitness_x"
  )
  expect_identical(names_off_scheme(on_scheme, stems), character(0))
  expect_identical(names_off_scheme(off_scheme, stems), off_scheme)
})

test_that("every exported function is named pk_<family>_<detail>", {
  expect_identical(names_off_scheme(getNamespaceExports("peek"), peek:::pk_families), character(0))
})
