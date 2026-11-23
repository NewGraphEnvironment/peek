# Findings — Going public: the bar a release clears first, and the steps of the flip (#8)

## Issue context

#8's body as rewritten on 2026-11-23 (Phase 3); the copy taken at the park named private repos, and `git log -- planning/active/findings.md` keeps it.

**If we do it:** peek goes public only after a release that shows its outputs are valid, and the flip publishes nothing we meant to keep private. **If we never do:** "private until well tested" has no test, and the flip is improvised the day someone needs it.

### Problem

peek is private until "it releases something well tested that sets a high bar for showing its outputs are valid" (owner, 2026-11-14). Nothing said what clears that bar, or what the flip involves.

### Proposed Solution

`research/public.md` is the ledger: the bar row by row, what turns public at the flip, and the steps of the flip. Its first pull request writes it; this issue stays open until the flip.

### The bar

Each row names what clears it and the artifact it is judged from (`research/public.md`, "The bar"):

- **Every model recovers known values**, held to the bar set at #3's gate (mean estimate within 0.02 of the truth for a probability, 5% of the truth for a count; 95% intervals covering it in at least 90% of fits), with each hard case asserting what it is measured to do: occupancy (#3), multi-scale occupancy (#11), removal (#12) and activity overlap (#13) meet it in their bundles; richness and coverage wait on #14.
- **Every method's references and each article read against the statistics literature**, including what #18 left outside its two books: #60.
- **Each reader checked against the real tables**, every difference explained: the comparison step of #25, #26, #27 and #28.
- **Every guard shown red**: one full `data-raw/recovery_mutate.R` run after #14 merges, every defect noticed, each test no row turned red given a reason in `research/recovery.md`.
- **A release tagged, with NEWS describing it**; the version is the owner's.
- **Every dependency public**, on CRAN or in a public repository: met on 2026-11-23 (all on CRAN or shipped with R, no `Remotes:`).

### What it waits on

#14, #60, and the readers #25 to #28. No dependency waits: peek imports neither chef nor crate today. Re-check `DESCRIPTION` whenever it gains a package.

### What turns public

Every surface was read on 2026-11-23 (`data-raw/public_scan.py`): git history on every ref with each pull request's head, the tree, `CLAUDE.md`, every issue and pull request with its earlier revisions, and the Actions logs. `research/public.md`, "What becomes public", holds the counts by kind and surface; the places are listed in an issue in the private first-user repo. What to do about each kind is the owner's (below).

### The flip

`research/public.md`, "The flip", in order: re-run the review at the flip's commit; the remedy for issue and pull-request text; `CLAUDE.md` above the marker, then `/claude-md-init --public-clean`; the site's `noindex` and `llm-docs` lines with the job that guards them, together; the README's install note; remote branches and Actions logs; the owner flips it; the release, Zenodo, `Config/DOI` and `/citation-cff`; the ecosystem registry row.

### Decisions

The owner, 2026-11-23, at the plan gate: build it, with these answers.

- 1 Scope now: a, a readiness PR now, #8 stays open for the flip
- 2 Remedies: decided after Phase 2's counts (not answered yet)
- 3 /claude-md-init --pre-public now: a, run it in a follow-up after this PR

Relates to #2, #3, #7, #9, #60


## Errors Encountered

| Error | Resolution |
|-------|------------|
| `gh api graphql` exit 1 on the first scan: 50 issues a page, each with 100 comments and 100 edits of each, is over GitHub's node limit | Ten a page, 20 edits a comment, and `totalCount` checked so a cut page stops the script |
| `sed -i 's/…/'` failed: `sed` here is BSD, not GNU | Edits made with the Edit tool or Python |
