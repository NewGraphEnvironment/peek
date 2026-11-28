test_that("an article's citation keys are read in every form pandoc takes", {
  lines <- c(
    "---", "title: not @this", "---",
    "One [@alpha2020], two [@beta2021; @gamma2022], narrative @delta2023 and [see @epsilon2024, p. 3].",
    "```{r}", "x@slot <- \"@zeta\"", "```",
    "An address a@b.org and inline code `@eta` are not citations. Again [@alpha2020]."
  )
  # a quoted key in a chunk is read, as a caption's would be (peek#76): "@zeta" is one
  expect_identical(
    peek:::cited_keys(lines), c("alpha2020", "beta2021", "delta2023", "epsilon2024", "gamma2022", "zeta")
  )
  expect_identical(peek:::cited_keys(c("no citation here", "```", "@inchunk", "```")), character(0))
  expect_identical(peek:::cited_keys(character(0)), character(0))
})

test_that("a key in a caption is read, on a chunk's header and inside a chunk (peek#76)", {
  lines <- c(
    "---", "title: x", "---", "Prose.",
    "```{r fig-one, fig.cap = \"Survey sites, after [@header2020].\"}",
    "plot(1)",
    "```",
    "```{r}",
    "fig_cap <- paste0(\"Occupancy by site (\", n, \" sites), as in @paste2021.\")",
    "knitr::kable(x, caption = 'The table of @kable2022')",
    "long <- paste(\"A caption that runs on, citing @open2023 before",
    "  the line ends\")",
    "x@slot <- 1 # a comment that names @comment2024 outside quotes",
    "y <- \"write to a@b.org\"",
    "```"
  )
  expect_identical(peek:::cited_keys(lines), c("header2020", "kable2022", "open2023", "paste2021"))
  # each is read on its own line, as the references test reads an article line by line
  expect_identical(peek:::cited_keys(lines[c(5, 7)]), "header2020")
  expect_identical(peek:::cited_keys(c("```{r}", lines[11], "```")), "open2023")
  expect_identical(peek:::cited_keys(c("```{r}", lines[13:14], "```")), character(0))
  # a quote a backslash escapes ends no string, on a chunk line and on a header line, an odd
  # number of them included
  expect_identical(peek:::cited_keys(c("```{r}", "cap <- \"A 5\\\" culvert, after @odd2020\"", "```")), "odd2020")
  expect_identical(peek:::cited_keys(c("```{r f, fig.cap = \"A 5\\\" pipe, @odd2021\"}", "```")), "odd2021")
  expect_identical(peek:::cited_keys(c("```{r}", "y <- 'it\\'s @single2022'", "```")), "single2022")
  # a line that starts inside a string opened on an earlier line is read as if it started
  # outside one: a key on it may be missed, and text after its closing quote is read
  expect_identical(peek:::cited_keys(c("```{r}", "cap <- paste(\"A caption", "  after @second2020\")", "```")),
                   character(0))
  expect_identical(peek:::cited_keys(c("```{r}", "  the end\") # then @after2021", "```")), "after2021")
  # text after an apostrophe in a comment is read
  expect_identical(peek:::cited_keys(c("```{r}", "x <- 1 # the site's fit, as in @apostrophe2020", "```")),
                   "apostrophe2020")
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

# The form a design is searched on, shared by the multi-scale fit (peek#40) and the occupancy
# fit (peek#85).
test_that("the form a design is searched on has orthogonal columns of mean square 1, and gives the design back", {
  set.seed(40)
  x <- stats::rnorm(60, 30, 1)
  design <- cbind(`(Intercept)` = 1, x = x, `I(x^2)` = x^2)
  # in a fit's design a row with no data is zero: it stays zero, and is not counted
  rows <- rep(c(TRUE, TRUE, FALSE), 20)
  design[!rows, ] <- 0
  f <- peek:::design_search(design, rows)
  n <- sum(rows)
  expect_identical(dimnames(f$x), dimnames(design))
  expect_equal(unname(crossprod(f$x[rows, ])) / n, diag(3), tolerance = 1e-10)
  expect_identical(unname(f$x[!rows, ]), matrix(0, sum(!rows), 3))
  # the design as written is the form times r, an upper triangle with a positive diagonal
  expect_equal(unname(f$x %*% f$r), unname(design), tolerance = 1e-12)
  expect_identical(f$r[lower.tri(f$r)], rep(0, 3))
  expect_true(all(diag(f$r) > 0))
  # an intercept is the column of ones it was, so a value on the intercept alone, which is all
  # the start taken from the data holds, is the same point on the form
  expect_equal(unname(f$x[rows, 1]), rep(1, n), tolerance = 1e-12)
  expect_equal(f$r[, 1], c(1, 0, 0), tolerance = 1e-12)
  expect_equal(drop(f$r %*% c(0.7, 0, 0)), c(0.7, 0, 0), tolerance = 1e-12)
  # the columns as written move together; the form's do not
  expect_gt(abs(stats::cor(design[rows, 2], design[rows, 3])), 0.999)
  expect_lt(abs(stats::cor(f$x[rows, 2], f$x[rows, 3])), 1e-8)
  # one column is searched as it is, and so are columns that are linearly dependent
  one <- design[, 1, drop = FALSE]
  expect_identical(peek:::design_search(one, rows), list(x = one, r = NULL))
  dependent <- cbind(design[, 1:2], twice = 2 * design[, 2])
  expect_identical(peek:::design_search(dependent, rows), list(x = dependent, r = NULL))
})
