## Outcome

The branch for the flip's last two steps, after the owner made peek public on 2026-12-01. It
prepares the first release: at the plan gate the owner chose `0.1.0` and a short NEWS summary of
what the release holds, and the merge (`/gh-pr-merge <PR> first-release=0.1.0`) cuts it. In
`research/public.md` it corrects the bar's dependency row: `knowledge` has been suggested
through `Remotes:` since #26. It also records how the release, its DOI and the registry row land.
For step 9, the registry row gains `showcase` and `readme`. That needed three things outside
peek: a section in the organisation's capabilities file, a pull request in the conventions repo,
and, the Plan review found, a How It Works step on the public website, which is still the
owner's call. peek's README now carries the rendered Ecosystem table.

The plan first said Zenodo was switched on for peek. It isn't: one command printed two
repositories' webhooks, and flooded's was read as peek's. The Plan review caught it, and the
correction is in `research/public.md` step 8 and `research/lessons.md`. `/code-check branch`
ran three rounds and ended on a clean round 3, with no defect found inside an earlier fix
(`review-verdict.md`). Rounds 1 and 2 found four claims their sources did not support, and all
four were fixed.

## Measurement

- `devtools::check()` at `6905db4`: 0 errors, 0 warnings, 1 note (the check could not reach its
  clock service). Tests took 35 of the 39m46s.
- `public_scan.py --only tree`: the same 5 tree hits as `origin/main`, the lines the owner
  accepted. Run on a copy of the conventions repo's floor without peek, which still lists it.
- The registry check with peek's two flags: 1 problem against the capabilities file on its
  default branch (no `### peek — `), 0 against the branch that adds it.
- peek's webhooks: 0 (flooded's: 1, Zenodo's).

## Owed

- `/gh-pr-merge <PR> first-release=0.1.0` (the owner's instruction): tag `v0.1.0`, GitHub release
- Confirm Zenodo archived `v0.1.0`; read the concept DOI from the record
- Before the merge: the owner switches peek on in Zenodo's GitHub settings, and `gh api repos/NewGraphEnvironment/peek/hooks` lists Zenodo's receiver
- Follow-up PR under #8: `Config/DOI` in `DESCRIPTION` (`inst/CITATION` reads it; the citation workflow rewrites `CITATION.cff`), `research/public.md` step 8 done. No DOI badge in README (`readme.md`)
- The website places peek in a How It Works step (`data/showcase_site.yaml`) before its showcase data is next refreshed, or its build fails: which step is the owner's
- The conventions repo's PR dropping peek from its private-repo floor merges before the registry PR
- After the registry PR merges, the other members' READMEs re-render their Ecosystem table (the weekly `readmes` job lists them)
- Merge the capabilities PR, then the conventions PR; other members' READMEs list peek at their next render (the conventions repo's weekly `readmes` compare flags stale ones)
- Mark #8 done by hand once step 9 has merged: its body says every step is done

Closed by: the pull request for branch 8-going-public-the-bar-a-release-clears-fi
