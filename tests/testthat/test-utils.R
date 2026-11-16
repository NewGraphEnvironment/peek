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
