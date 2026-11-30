# The tagline is written in four places (DESCRIPTION, README, GitHub About, the conventions repo's
# ecosystem.yml) and they change together (the conventions repo's conventions/readme.md). This holds the
# installed Description to it, so an edit to one is noticed.
test_that("Description opens with the tagline", {
  tagline <- "Turns detection records from any survey into what was there and how often it was missed."
  desc <- gsub("\\s+", " ", utils::packageDescription("peek")$Description)
  expect_true(startsWith(desc, tagline))
})
