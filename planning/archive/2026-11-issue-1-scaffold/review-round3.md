# Code review, round 3: branch `1-scaffold-peek-to-nge-package-conventions` (28a042f...f16e818)

## Checklist read

- **code-check.md**: read the prose of all 14 `## Mechanisms` H3s (without table rows), plus "Adopting Existing Config", "Documentation Staleness", "A link to a repo-hosted artifact must be *tracked*, not merely present", "A preview flag is only safe if it previews", "Secrets in Committed Files" and "Bare `y`, `n`, `on`, `off`, `yes`, `no` are booleans in YAML 1.1". 20 read, 18 not read.
- **code-check-r.md**: read "testthat's failure snapshots land in `tests/` and ride in on `git add -A`", "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "`.Rbuildignore` has no comment syntax — every line is a live regex", "Regenerated binaries churn git even when nothing changed", "`cffr::cff_create()` writes a CRAN DOI for any package that shares a name with a CRAN package", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package", "Tests that silently do not run", "A `data-raw/` script must load the source tree, not the installed package", "`lintr` also resolves against the installed package, not the source tree", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`strsplit()` drops a trailing empty field, so a trailing separator vanishes", "`R CMD build` ships the `.git` FILE when you build from a worktree", "pak Behavior", "Reproducibility" and "`download.file(quiet = TRUE)` never tells you the HTTP status — read it from `curl`". 15 read, 106 not read.
- **code-check-shell.md**: none read. The diff has no shell; the only shell is inside flows, which is not under review. 0 read, 71 not read.
- **code-check-spatial.md**: none read (no spatial code). 0 read, 94 not read.

## The mechanism behind rounds 1 and 2

Every file in this scaffold has more than one consumer, and each consumer applies its own rules: git (`.gitignore`), `R CMD build` (`.Rbuildignore`), pkgdown (root-page rendering, link and image rewriting, favicons), GitHub's renderer and "Cite this repository", roxygen (DESCRIPTION to Rd), cffr in CI (DESCRIPTION to CITATION.cff), `citation()`, and a person reading a comment as a statement about this caller. The scaffold was written and checked on one surface per file. Usually that surface was the source it was copied from: flooded or the conventions repo's templates, which describe a public package that deploys. The shared assumption is that a file correct where it was authored is correct for every reader of it. code-check-r.md states it as "`.Rbuildignore` does not govern pkgdown, and `.gitignore` does not govern `R CMD build` … none consults the others — so a fix correct on its own surface is silent on an adjacent one".

How each earlier finding fits:
- Round 1, favicons: pkgdown's `init_site()` is a consumer of `man/figures/logo.png` that the scaffold never considered.
- Rounds 1 and 2, deploy comments: text written for the template's deploying caller, read as a claim about this one.
- Round 2, testthat failure output: testthat writes into the tree and git picks it up.
- Round 2, README links: GitHub resolves them, pkgdown does not.

## Findings

- **[severity: fragile]** man/peek-package.Rd:15-18 — the committed Rd is stale against DESCRIPTION. 095bd00 added the pkgdown site to DESCRIPTION `URL`, but `man/peek-package.Rd` was last generated in 3b74728 and was not regenerated. I regenerated it in a fresh clone with roxygen2 7.3.3, which matches `RoxygenNote`, and it adds `\item \url{https://newgraphenvironment.github.io/peek/}` under "Useful links". No check catches the drift: R CMD check passes, and flows' `r-cmd-check.yaml` has no document-drift step. The next `devtools::document()` writes the hunk anyway, and that is step 8 in `dev/dev.R` and the first thing any function PR (#2) runs. So an unrelated change lands in that PR's diff, and until then the installed `?peek` lists a different set of links from DESCRIPTION. Fix: run `devtools::document()` and commit `man/peek-package.Rd`.
  - **Rule:** code-check.md "Written data outlives the fix"

## Checked and clean (every surface the mechanism reaches)

- **Fix 5d96394, favicons and pkgdown**: in pkgdown 2.2.0, `has_favicons()` is `file_exists(path(src, "pkgdown", "favicon"))`, and `init_site()` builds favicons only when `has_logo && !has_favicons && !on_ci()`. The directory is tracked, so any fresh clone skips the external upload. The workflow comment matches flows `r-pkgdown.yaml@v1` (`branch: gh-pages`).
- **Fix f16e818, gitignore**: testthat 3.3.2's `CheckReporter` writes `_problems/` (via `save_test(..., "_problems")`) and `testthat-problems.rds` relative to the test directory, so the two `tests/testthat/...` patterns are the right paths. `git check-ignore -v --no-index` matches both planted paths on `.gitignore:13` and `:14` and does not ignore a new `test-*.R`. Under R CMD check both land in `*.Rcheck/`, which is already ignored. Because they are gitignored, they cannot reach a clone or a pak install. Only a local `R CMD build .` of a dirty tree could ship them, and `test_dir()` does not recurse into `_problems/`. The rule prescribes the gitignore alone.
- **Fix f16e818, README links**: no relative link remains apart from `man/figures/logo.png`, which pkgdown's `tweak_img_src()` rewrites to `reference/figures/`. NEWS.md (`#1` autolinked), LICENSE.md and the Rd carry no relative links.
- **Fix f16e818, deploy wording**: a `git grep` for deploy/publish/Pages/github.io outside CLAUDE.md conventions and `planning/` finds every claim consistent with `deploy: false`: `pkgdown.yaml` lines 1, 27-29, `dev/dev.R` lines 13-14 and the CLAUDE.md project section lines 15-18.
- **R CMD build surface**: `R CMD build --no-manual` from a fresh clone of f16e818 ships only DESCRIPTION, LICENSE, NAMESPACE, NEWS.md, README.md, R/, man/ (logo.png, logo_small.png, the Rd), inst/CITATION and tests/. `pkgdown/`, `data-raw/`, `planning/`, `.claude/` and CLAUDE.md are excluded.
- **cffr in CI**: ran the exact recipe extracted from `r-citation-cff.yaml@v1` in a fresh clone, without a GitHub token. The CFF validated and `git status` was clean, so the merge's DESCRIPTION push will not produce a bot commit and no CRAN DOI appears.
- **pkgdown root pages**: no root `.md` was added after round 1, and CLAUDE.md is removed in CI, so the allowed-pages gate still matches.
- **Memory claim in Phase 4**: `MEMORY.md` in both `~/.claude` and a second login's config directory project memory dirs is empty (0 bytes), and `no-course-instructor-contact.md` is gone. The checkbox holds.

## Notes (not findings)

- `.github/workflows/pkgdown.yaml:21-22` grants `contents: write` to a job that, with `deploy: false`, never writes. The job installs dependencies and builds the site with that token on push, release and dispatch, and main has no ruleset. It works without the grant. It is kept so that going public is a one-line edit. That is a reasonable trade, but it is a write token the private phase does not need.
- `CITATION.cff` `url:` and `preferred-citation.url` point at the undeployed site, so GitHub's "Cite this repository" shows a dead link to collaborators until the repo goes public. This is downstream of the accepted DESCRIPTION `URL` tradeoff. If you take the Rd fix above, the same URL also enters `?peek`.
- The committed favicons derive from `man/figures/logo.png`. If the hex sticker is regenerated, they go stale silently, because pkgdown will not rebuild them while the directory exists. That is the price of not uploading.
