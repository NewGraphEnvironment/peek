# Package setup tracking (peek#1)
# Run these interactively — they are NOT idempotent

# 1. Package scaffold. DESCRIPTION, .Rbuildignore, .gitignore, .lintr and peek.Rproj were
#    written by hand from flooded's, since usethis::create_package() prompts in a non-empty
#    directory.
usethis::use_mit_license("New Graph Environment Ltd.")

# 2. Testing
usethis::use_testthat(edition = 3)

# 3. Documentation site: _pkgdown.yml (bootstrap 5; url set because check_pkgdown() requires it), and
#    .github/workflows/pkgdown.yaml copied from the conventions repo's templates/ with `deploy: false`.
#    The repo was private until the flip (#8), and Pages from a private repo is public.

# 4. CI: .github/workflows/R-CMD-check.yaml copied from the conventions repo's templates/

# 5. Dev and data-raw directories
usethis::use_directory("dev")
usethis::use_directory("data-raw")

# 6. Hex sticker (reads package name from DESCRIPTION — zero edits needed)
source("data-raw/make_hexsticker.R")

# 7. Citation: /citation-cff writes CITATION.cff and .github/workflows/update-citation-cff.yaml

# 8. Build
devtools::document()
devtools::test()
devtools::check()
