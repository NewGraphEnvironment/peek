test_that("an article's citation keys are read in every form pandoc takes", {
  lines <- c(
    "---", "title: not @this", "---",
    "One [@alpha2020], two [@beta2021; @gamma2022], narrative @delta2023 and [see @epsilon2024, p. 3].",
    "```{r}", "x@slot <- \"@zeta\"", "```",
    "An address a@b.org and inline code `@eta` are not citations. Again [@alpha2020]."
  )
  expect_identical(
    peek:::cited_keys(lines), c("alpha2020", "beta2021", "delta2023", "epsilon2024", "gamma2022")
  )
  expect_identical(peek:::cited_keys(c("no citation here", "```", "@inchunk", "```")), character(0))
  expect_identical(peek:::cited_keys(character(0)), character(0))
})

test_that("a formula's terms are checked for what a design matrix cannot hold, naming the argument", {
  # an offset is left out of a design matrix, so the fit would be the model without it
  expect_error(peek:::check_terms(~ x + offset(log(e)), "p"), "formula for `p` has an offset", fixed = TRUE)
  expect_error(peek:::check_terms(~ offset(x), "psi"), "formula for `psi` has an offset", fixed = TRUE)
  # R reads `|` in a formula as a logical "or", so a random-effect term would fit as a covariate
  expect_error(peek:::check_terms(~ (1 | g), "theta"), "formula for `theta` has a `|`", fixed = TRUE)
  expect_error(peek:::check_terms(~ x + (x || g), "p"), "formula for `p` has a `|`", fixed = TRUE)
  expect_error(peek:::check_terms(~ a | b, "psi"), "Random effects are not fitted", fixed = TRUE)
  # the offset is named first where a formula has both
  expect_error(peek:::check_terms(~ offset(x) + (1 | g), "psi"), "has an offset", fixed = TRUE)
  # anything else passes, and comes back as it was, invisibly
  plain <- ~ x + I(x^2) + poly(z, 2) + a:b
  expect_identical(peek:::check_terms(plain, "psi"), plain)
  expect_invisible(peek:::check_terms(~1, "p"))
  expect_identical(peek:::check_terms(~ 0 + x, "theta"), ~ 0 + x)
})

test_that("a fit that wraps a package says when it is missing, and when it is too old", {
  expect_error(peek:::check_backend("apackagethatisnotinstalled"), "which is not installed", fixed = TRUE)
  expect_error(peek:::check_backend("apackagethatisnotinstalled", "1.0"), "which is not installed", fixed = TRUE)
  expect_identical(peek:::check_backend("stats"), "stats")
  # a version is asked only where one is given
  here <- as.character(utils::packageVersion("stats"))
  expect_identical(peek:::check_backend("stats", here), "stats")
  expect_identical(peek:::check_backend("stats", "0.1"), "stats")
  expect_error(peek:::check_backend("stats", "999.0"), "needs stats 999.0 or later", fixed = TRUE)
  expect_error(peek:::check_backend("stats", "999.0"), paste("and", here, "is installed"), fixed = TRUE)
})

test_that("the oldest iNEXT the richness fit asks for is the one DESCRIPTION asks for", {
  # here and not with the fit's tests: those skip under an iNEXT older than this floor, which is
  # the case this holds
  suggests <- utils::packageDescription("peek")$Suggests
  floor <- regmatches(suggests, regexpr("iNEXT \\(>= [0-9.]+\\)", suggests))
  expect_identical(floor, paste0("iNEXT (>= ", peek:::richness_inext, ")"))
  # and the help page's example asks for the same
  expect_identical(peek:::richness_inext, "3.0.0")
})
