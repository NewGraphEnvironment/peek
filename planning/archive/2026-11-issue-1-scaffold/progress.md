# Progress — Scaffold peek to NGE package conventions (#1)

## Session 2026-11-15

- Plan-mode exploration — phases approved by user
- The repo had no commits: root commit 28a042f (planning/ structure) pushed to `main` first
- Filed the conventions repo's issue 867 on the "Protect main" convention; peek gets no ruleset for now
- Created branch `1-scaffold-peek-to-nge-package-conventions` off origin/main
- Scaffolded PWF baseline from issue #1 with approved phases
- Next: start Phase 1
- Phase 1: skeleton written; `devtools::check()` 0/0/0, 1 test, 0 lints
  - testthat aborts with "No test files found", so a scaffold with no tests fails R CMD check; one
    real test holds DESCRIPTION's Description to the tagline (shown red with the tagline altered)
  - DESCRIPTION's capability sentence dropped: `readme.md` "Describe nothing that is not fully built"
  - template's logo URL line carries `# nolint: line_length_linter.` (141 chars)
- Phase 2: CI callers from the conventions repo's templates; pkgdown `deploy: false`; Pages API 404
  - `check_pkgdown()` aborts with no `url:` in `_pkgdown.yml`, then with the site missing from
    DESCRIPTION `URL`; both set (decision 3 amended). `check_pkgdown()` clean; a clean-tree
    `build_site_github_pages()` in the scratchpad (CLAUDE.md removed, as flows does) finished with
    only 404, authors, index, LICENSE, LICENSE-text at the root
- Phase 3: `/citation-cff` — CITATION.cff valid, `inst/CITATION` prints the firm as organization, auto-update caller; README gains a Citation section; check still 0/0/0
- Phase 4: `.claude/visibility` = internal (tracked: the global gitignore re-includes it);
  `/claude-md-init` from the conventions repo origin/main@b4f3852 (17 conventions, internal ones included); the
  no-upstream rule now lives above the marker, and the memory file and its index line are deleted
- Phase 5: the conventions repo row in worktree `the conventions repo-peek-ecosystem` (branch `peek-ecosystem-row`); registry check OK (0 problems); the conventions repo's issue 868
- Phase 6: the first-user repo's issue 44–#47 transferred → peek#2–#5
  - GitHub rewrote most qualified references itself on transfer (peek#1, the first-user repo's issue 43, #48 and the
    transferred bodies), but not `the first-user repo's issue 44` in peek#3 nor the bare `(#44)`–`(#47)`
    in the first-user repo's issue 48; both patched by hand, after checking each body was unchanged since it was read
  - each transferred body's "transfers to the package repo once it exists" now reads "Filed in
    the first-user repo as the first-user repo's issue 4N; transferred here in #1"
  - the first-user repo `CLAUDE.md` repointed to peek#2–#5 (the first-user repo 9f3efd3, from a worktree, pushed to main)
  - re-search: no `the first-user repo's issue 4[4-7]` in peek/the first-user repo issue bodies (outside the provenance lines),
    comments, or tracked files of peek, the first-user repo, the conventions repo, the governance repo, knowledge (planning/ excluded)
- Code-check round 1 (branch): Clean. Reviewer noted that pkgdown 2.2.0's `init_site()` sends
  `man/figures/logo.png` to realfavicongenerator.net on any local build without favicons (it skips
  on CI); the local scratchpad site build in Phase 2 did that once. `pkgdown/favicon/` from that
  build is now committed, as flooded's is, so no later local build uploads it; `has_favicons()` TRUE.
  Stale deploy comment in `pkgdown.yaml` fixed (`url:` was already set)
- Code-check round 2: 2 fragile, both fixed — testthat failure snapshots gitignored (shown ignored
  with a planted file); README's NEWS/CITATION.cff/LICENSE links made absolute (pkgdown builds no
  root NEWS.html and does not copy CITATION.cff). Also the workflow header no longer says it deploys
- Code-check round 3: 1 fragile, fixed — `man/peek-package.Rd` predated the pkgdown URL in DESCRIPTION
  (regenerated). Mechanism named by the reviewer: each file is read by several tools and was checked
  against one. Loop ended by enumeration of the generated-file set (6): Rd regenerated (drifted),
  NAMESPACE and CITATION.cff regenerate with no diff, CLAUDE.md built from the conventions repo's b4f3852 = the conventions repo head,
  logo's only input (Package) unchanged, favicons made after the logo was committed. No round found a
  defect inside a previous round's fix
