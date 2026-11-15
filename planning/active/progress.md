# Progress — Scaffold peek to NGE package conventions (#1)

## Session 2026-11-15

- Plan-mode exploration — phases approved by user
- The repo had no commits: root commit 28a042f (planning/ structure) pushed to `main` first
- Filed NewGraphEnvironment/soul#867 on the "Protect main" convention; peek gets no ruleset for now
- Created branch `1-scaffold-peek-to-nge-package-conventions` off origin/main
- Scaffolded PWF baseline from issue #1 with approved phases
- Next: start Phase 1
- Phase 1: skeleton written; `devtools::check()` 0/0/0, 1 test, 0 lints
  - testthat aborts with "No test files found", so a scaffold with no tests fails R CMD check; one
    real test holds DESCRIPTION's Description to the tagline (shown red with the tagline altered)
  - DESCRIPTION's capability sentence dropped: `readme.md` "Describe nothing that is not fully built"
  - template's logo URL line carries `# nolint: line_length_linter.` (141 chars)
- Phase 2: CI callers from soul templates; pkgdown `deploy: false`; Pages API 404
  - `check_pkgdown()` aborts with no `url:` in `_pkgdown.yml`, then with the site missing from
    DESCRIPTION `URL`; both set (decision 3 amended). `check_pkgdown()` clean; a clean-tree
    `build_site_github_pages()` in the scratchpad (CLAUDE.md removed, as flows does) finished with
    only 404, authors, index, LICENSE, LICENSE-text at the root
- Phase 3: `/citation-cff` — CITATION.cff valid, `inst/CITATION` prints the firm as organization, auto-update caller; README gains a Citation section; check still 0/0/0
- Phase 4: `.claude/visibility` = internal (tracked: the global gitignore re-includes it);
  `/claude-md-init` from soul origin/main@b4f3852 (17 conventions, internal ones included); the
  no-upstream rule now lives above the marker, and the memory file and its index line are deleted
- Phase 5: soul row in worktree `soul-peek-ecosystem` (branch `peek-ecosystem-row`); registry check OK (0 problems); NewGraphEnvironment/soul#868
