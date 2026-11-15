#' @keywords internal
"_PACKAGE"

## usethis namespace: start
## usethis namespace: end
NULL

# The function families, in pipeline order. Every exported function is named
# `pk_<family>_<detail>`, and `tests/testthat/test-names.R` holds exports to this vector.
# Each stem is also a `reference:` section in `_pkgdown.yml`.
pk_families <- c("records", "events", "effort", "history", "fit", "sim", "diag")
