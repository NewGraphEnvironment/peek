# Findings — Going public: the bar a release clears first, and the steps of the flip (#8)

## Issue context

**If we do it:** peek goes public only after a release that shows its outputs are valid, and the flip publishes nothing we meant to keep private. **If we never do:** "private until well tested" has no test, and the flip is improvised the day someone needs it.

## Problem

peek is private until "it releases something well tested that sets a high bar for showing its outputs are valid" (owner, 2026-11-14). Nothing said what clears that bar, or what the flip involves.

## Proposed Solution

`research/public.md` is the ledger: the bar row by row, what turns public at the flip, and the steps of the flip. Its first pull request writes it; this issue stays open until the flip.

### The bar

Each row names what clears it and the artifact it is judged from (`research/public.md`, "The bar"):

- **Every model recovers known values**, held to the bar set at #3's gate (mean estimate within 0.02 of the truth for a probability, 5% of the truth for a count; 95% intervals covering it in at least 90% of fits), with each hard case asserting what it is measured to do: occupancy (#3), multi-scale occupancy (#11), removal (#12) and activity overlap (#13), and richness and coverage (#14, PR #72) meet it in their bundles.
- **Every method's references and each article read against the statistics literature**, including what #18 left outside its two books: #60.
- **Each reader that ships checked against the real tables**, every difference explained: the comparison step of #25 and #26 (met); #27 and #28 when they land (decision 4).
- **Every guard shown red**: one full `data-raw/recovery_mutate.R` run after #14 merges, every defect noticed, each test no row turned red given a reason in `research/recovery.md`. Met by #63 (PR #78): at `06c5ff5`, after #14 merged, 537 of 537 noticed and the 14 tests no row turned red each a kind `research/recovery.md` gives a reason for; #67's two rows, merged after it, noticed by id at `38da9ef`. Later rows are run by id, and the whole table again before the flip (`research/public.md`).
- **A release tagged, with NEWS describing it**; the version is the owner's.
- **Every dependency public**, on CRAN or in a public repository: met on 2026-11-23 (all on CRAN or shipped with R, no `Remotes:`).

### What it waits on

#60 and the readers #25 to #28 (#14 merged in PR #72). No dependency waits: peek imports neither chef nor crate today. Re-check `DESCRIPTION` whenever it gains a package.

### What turns public

Every surface was read on 2026-11-23 (`data-raw/public_scan.py`): git history on every ref with each pull request's head, the tree, `CLAUDE.md`, every issue and pull request with its earlier revisions, and the Actions logs. `research/public.md`, "What becomes public", holds the counts by kind and surface; the places are listed in an issue in the private first-user repo. What to do about each kind is the owner's (below).

### The flip

`research/public.md`, "The flip", in order: re-run the review at the flip's commit; the remedy for issue and pull-request text; `CLAUDE.md` above the marker, then `/claude-md-init --public-clean`; the site's `noindex` and `llm-docs` lines with the job that guards them, together; the README's install note; remote branches and Actions logs; the owner flips it; the release, Zenodo, `Config/DOI` and `/citation-cff`; the ecosystem registry row.

Done: the remedy for issue and pull-request text (#103, #110), and the `CLAUDE.md`, site and README steps (PR #114). On 2026-12-01: the review again at `fb2d3ca` found nothing beyond the accepted lines, every merged branch was deleted, the two Actions log lines were left (owner), and the whole mutation table ran again, 694 of 694 noticed (PR #115). The owner flipped the repository on 2026-12-01, and the conventions repo drops peek from its private-repo list in its own pull request. Left: the release, Zenodo, `Config/DOI` and `/citation-cff`; the ecosystem registry row's `showcase` and `readme`.

## Decisions

The owner, 2026-11-23, at the plan gate: build it, with these answers.

- 1 Scope now: a, a readiness PR now, #8 stays open for the flip
- 2 Remedies: decided 2026-11-27 (#103): scrub what is current and rewrite no history; the repository is flipped in place. The tree and `CLAUDE.md` were scrubbed by #103's pull request; the current text of issues and pull requests by #110, taken into that pull request. The earlier revisions of #8 and #6 that named the course were deleted by hand; #27's were left (owner, 2026-11-30: its current body states the design generically).
- 3 /claude-md-init --pre-public now: a, run it in a follow-up after this PR. Done by #103's pull request: `.claude/visibility` reads `pre-public`
- 4 The reader row (owner, 2026-11-30): the bar asks that every reader the release carries is checked against the real tables. The two built readers, electrofishing (#26) and Wildlife Insights (#25), are; the eDNA and fish-camera readers (#27, #28) add sources, not the package's mechanics, so each is checked by its own comparison step when it lands and neither holds the flip. That leaves one row: a tagged release, cut at or after the flip.

Relates to #2, #3, #7, #9, #60, #103, #110











## Errors Encountered

| Error | Resolution |
|-------|------------|
| Read peek as having Zenodo's webhook: one command printed peek's hooks and flooded's, and the single URL was flooded's (peek returned `[]`) | The Plan review caught it; corrected `research/public.md` and the plan; probe one repo per call |

## Plan review (2026-12-01)

- Zenodo is not on peek (confirmed: 0 hooks; flooded 1). Owner action before the merge.
- `showcase: true` needs the public website to place peek in a How It Works step
  (`data/showcase_site.yaml`; `layouts/partials/showcase-check.html` fails the build otherwise).
  Confirmed. Owner's choice of step.
- `/gh-pr-merge` adds `* <first line of ## Summary>` under the promoted heading (SKILL.md step 3
  and step 7), so the PR's Summary line is written to read as a release bullet.
- `render --member` needs `<!-- BEGIN ecosystem.yml -->`/`<!-- END ecosystem.yml -->` markers in
  README, under `## Ecosystem` between "Learn more" and "Data and methods it builds on".
- `readme.md`: the DOI lives in `Config/DOI`, no badge; the follow-up drops the README DOI.
- The registry check fails without the capabilities section (confirmed against the capabilities
  repo's main: 1 problem) and passes with the branch's (0 problems).

## Checks before the PR (2026-12-01)

- `devtools::check()` at `6905db4`: 0 errors, 0 warnings, 1 note, "unable to verify current time"
  (the check could not reach its clock service; environmental). Tests 35m of 39m46s.
- `public_scan.py --only tree` at HEAD with the terms built from the first-user repo's issue (the
  body's JSON and each later comment's, latest winning: 7 kinds), on a copy of the conventions
  repo's floor without peek, which it still lists while that repo's PR dropping it is open: the
  same 5 tree hits as `origin/main` (the accepted lines), nothing new.
