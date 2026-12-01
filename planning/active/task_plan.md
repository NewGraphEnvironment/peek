# Task: Going public: the bar a release clears first, and the steps of the flip (#8)

peek is private until "it releases something well tested that sets a high bar for showing its
outputs are valid" (owner, 2026-11-14). Nothing said what clears that bar, or what the flip
involves. `research/public.md` is the ledger; this issue stays open until the flip.

This branch takes the flip's last two steps: step 8 (the release, a Zenodo DOI, `Config/DOI`,
`/citation-cff`) and step 9 (peek's row in the conventions repo's `ecosystem.yml`). The owner
flipped the repository on 2026-12-01.

## Context found while planning

- `DESCRIPTION` is `0.0.0.9000`; no tag exists. CI on `main` is green at `3e10b8d`. peek has
  **no** webhook: Zenodo is not switched on for it (the plan first said it was, from a misread
  two-call output; the Plan review caught it). The owner switches it on before the merge.
- The bar's dependency row is stale: it says "there is no `Remotes:`", but `DESCRIPTION` now
  suggests `knowledge` (public on GitHub, pinned by `Remotes:`) and `iNEXT` (CRAN). Still met;
  the text is wrong.
- `showcase: true` on an active tool fails the registry check without a `### peek — ` section
  in the organisation's capabilities file (`samples/capabilities.md` in the private repo that
  holds it). `readme: true` needs a homepage: peek's is set and answers 200.
- The release cannot carry its own DOI: Zenodo mints it when the release is cut, so
  `Config/DOI` follows in a small PR after the merge, as flooded's DOI came after a release
  (`5c3d486`, after `v0.8.4`).
  The merge is the owner's instruction, so this branch ends at an open PR, under #8, not
  closing it.

## Decided at the gate

The owner, 2026-12-01:

- Version: first release `0.1.0`, merged with `/gh-pr-merge <PR> first-release=0.1.0`.
- NEWS: the release section is a short summary: an opening line and a few bullets on what the
  release holds (five estimates, the pipeline, two readers, recovery testing, the articles),
  each linking its article. The per-issue bullets stay in git and the closed issues.
- Registry: both `showcase: true` and `readme: true`.

Mechanism (decided in the plan): the README Ecosystem table lands in this PR, rendered from the
conventions repo's branch (`render --readme README.md --member peek`); the capabilities section
is its own PR in the repo that holds it, which must merge before the conventions repo's PR, or
that repo's check fails. No `paragraph:` on the row: its text is agreed with the owner, and it
is optional.

## Phase 1: Release notes and the bar

- [x] Rewrite `NEWS.md`'s development section as the short first-release summary, keeping the heading `# peek 0.0.0.9000 (development version)` for `/gh-pr-merge` to version
- [x] Build the NEWS page (`pkgdown::build_news()` into a temp dir) and check every link resolves
- [x] Dependency row in `research/public.md`: check each `Imports`/`Suggests` package against `available.packages()` on cloud.r-project.org and `knowledge`'s visibility through `gh`; rewrite the row, dated (`iNEXT` on CRAN, `knowledge` public on GitHub through `Remotes:`, suggested only)
- [x] `research/public.md`: the release row and the header's status say the release is cut at this PR's merge as `v0.1.0`; "The flip" steps 8 and 9 name what this PR does and what follows

## Phase 2: Registry row and capabilities (two other repos, one PR each)

- [x] Capabilities repo: branch, add `### peek — ` to `samples/capabilities.md` in its neighbours' shape (as-of line, Models, Data, Enables, Serves, Sources), from peek's README and articles; measured facts only; open the PR
- [x] Conventions repo: branch, add `showcase: true` and `readme: true` to peek's row, re-render its README; `ecosystem_registry.py check` with `--capabilities-md` at the capabilities branch's file; open the PR, saying it waits on the capabilities PR
- [x] peek: write the Ecosystem table into `README.md` with `render --readme README.md --member peek` from the conventions branch, placed by `readme.md`'s section order

## Phase 3: Check and open the PR

- [x] `devtools::check()`: 0 errors, 0 warnings, notes explained (`r-packages.md`: a release passes it)
- [x] `python3 data-raw/public_scan.py --only tree` finds nothing new
- [x] `/code-check branch`
- [ ] `/planning-archive`, then `/gh-pr-push`: the body's `## Summary` opens with the line the merge writes as the release's first NEWS bullet, "The first release: peek turns detection records from any survey into what was there and how often it was missed, and each estimate comes back with the checks that say whether it can be read." (`NEWS.md`'s bullets are `*`, so it joins their list); the body carries `Relates to #8` (not a closing word), the release line `first-release=0.1.0 at the merge`, and links to the two other PRs

## Owed at the end (reported, done after merge)

- [ ] `/gh-pr-merge <PR> first-release=0.1.0` (the owner's instruction): tag `v0.1.0`, GitHub release
- [ ] Confirm Zenodo archived `v0.1.0`; read the concept DOI from the record
- [ ] Before the merge: the owner switches peek on in Zenodo's GitHub settings, and `gh api repos/NewGraphEnvironment/peek/hooks` lists Zenodo's receiver
- [ ] Follow-up PR under #8: `Config/DOI` in `DESCRIPTION` (`inst/CITATION` reads it; the citation workflow rewrites `CITATION.cff`), `research/public.md` step 8 done. No DOI badge in README (`readme.md`)
- [ ] The website places peek in a How It Works step (`data/showcase_site.yaml`) before its showcase data is next refreshed, or its build fails: which step is the owner's
- [ ] The conventions repo's PR dropping peek from its private-repo floor merges before the registry PR
- [ ] After the registry PR merges, the other members' READMEs re-render their Ecosystem table (the weekly `readmes` job lists them)
- [ ] Merge the capabilities PR, then the conventions PR; other members' READMEs list peek at their next render (the conventions repo's weekly `readmes` compare flags stale ones)
- [ ] Mark #8 done by hand once step 9 has merged: its body says every step is done

## Validation

- [x] Tests pass (`devtools::check()`)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proof: the NEWS page builds with working links under the development heading `/gh-pr-merge`
expects; the dependency row is checked against `available.packages()` and `gh repo view`,
dated; the conventions repo's `check` passes with the capabilities branch's file; the README
table is byte-equal to a fresh render.
