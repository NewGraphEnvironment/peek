# Code review, round 1: branch `1-scaffold-peek-to-nge-package-conventions` (28a042f...e292e26)

## Checklist read

- **code-check.md**: read all 14 `## Mechanisms` H3s (prose, without table rows), plus "A preview flag is only safe if it previews", "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1", "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present", "Secrets in Committed Files". 19 read, 19 not read.
- **code-check-r.md**: read "A `data-raw/` script must load the source tree, not the installed package", "Regenerated binaries churn git even when nothing changed", "Tests that silently do not run", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "`R CMD build` ships the `.git` FILE when you build from a worktree", "`.Rbuildignore` has no comment syntax — every line is a live regex", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "A `pkg::` call in a test passes `devtools::test()` and fails `R CMD check` if `pkg` is undeclared", "`cffr::cff_create()` writes a CRAN DOI for any package that shares a name with a CRAN package". 10 read, 111 not read.
- **code-check-shell.md**: none read (the diff has no shell; the only shell is inside flows, which is not under review). 0 read, 71 not read.
- **code-check-spatial.md**: none read (no spatial code). 0 read, 94 not read.

## Clean

No issues found.

### What was checked

- **Caller inputs against the callees at `@v1`** (read from NewGraphEnvironment/flows with `?ref=v1`): `r-pkgdown.yaml` declares `deploy` as `type: boolean`, and the caller passes the YAML boolean `false`. `R-CMD-check.yaml` and `update-citation-cff.yaml` pass no inputs, and all callee inputs have defaults. Permissions are right: `contents: write` reaches `r-citation-cff`'s job, which declares it, and pkgdown's job inherits the caller job's grant.
- **Nothing deploys**: the only write step in `r-pkgdown.yaml` is "Deploy to GitHub pages", gated on `inputs.deploy && github.event_name != 'pull_request'`, so `deploy: false` skips it on push, release and dispatch. Nothing else in the job writes. `update-citation-cff` pushes only `CITATION.cff` to `main`, which is by design and not a publish.
- **R CMD check on a fresh checkout**: `git clone` of HEAD into the scratchpad (the working tree has no untracked or ignored files, and `man/figures/logo.png` is tracked). `R CMD build --no-manual` and then `_R_CHECK_CRAN_INCOMING_=false R CMD check --no-manual --as-cran` (CI's args) gave `Status: OK`, with the test run. The tarball holds only DESCRIPTION, LICENSE, NAMESPACE, NEWS.md, README.md, R/, man/, inst/CITATION and tests/.
- **pkgdown in CI**: same clean clone, with `CLAUDE.md` removed as flows does. `check_pkgdown()` is silent, and `build_site_github_pages(new_process = FALSE, install = FALSE)` (pkgdown 2.2.0) succeeded. The root pages are 404, authors, index, LICENSE and LICENSE-text, each as `.html` and `.md`, and all are in the default `allowed-pages`. The authors page renders the citation from `inst/CITATION`. On CI, `init_site()` skips favicon generation (`!on_ci()`).
- **cffr CRAN-namesake DOI**: `peek` is not on CRAN (checked against the `available.packages()` index). The flows recipe drops `doi` and the CRAN identifiers anyway, and the committed CFF carries neither.
- **`inst/CITATION` `$` reads**: `meta$Date` and `meta$URL` match exactly, and `meta$`Config/DOI`` has no sibling key it could partially match.

### Note (comment only, not a finding)

- `.github/workflows/pkgdown.yaml:93` tells whoever makes the repo public to "add `url:` to _pkgdown.yml and DESCRIPTION", but both already carry it, as `dev/dev.R` step 3 and decision 3 (amended) record. The header comment at line 1 ("and deploy it from main") also describes the template, not this caller. Nothing executes either one.
