# Code check, round 1 (#8): NEWS.md, README.md Ecosystem table, research/public.md, and the two other repos' diffs

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: "Reproducibility" and "Two repos pinning the same remote at different tags is an unsolvable install" (the diff's dependency row is about `Remotes:`); 132 headings not read (no R code in the diff).
- code-check-shell.md: none read; 76 headings not read (no shell in the diff).
- code-check-spatial.md: none read; 99 headings not read (no spatial code in the diff).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped), and "Documentation Staleness"; 24 other headings not read.

index, diff and changed files read from file.

## What was checked, and held

Each claim below was checked against the artifact named, on 2026-12-01:

- NEWS: five estimates each with a simulator and an article (NAMESPACE has the five `pk_sim_*` and five `pk_fit_*`; `vignettes/` has the five model articles plus `peek.Rmd` and `wildlife-insights.Rmd`, every link target exists).
- NEWS: the bar, "a probability within 2 percentage points (a count within 5%)", interval coverage 90% "where an estimate has an interval": `recovery_bar`, `recovery_bar_count`, `recovery_meets_bar()` in `R/recovery.R`; every parameter's `scale` in the five bundles is probability, count or point (richness coverage), and every standard row in each bundle has `meets_bar` TRUE.
- NEWS: "tested on every build": the recovery tests skip only on CRAN, and R-CMD-check.yaml runs on every pull request and push to main.
- NEWS: `pk_history_build()` feeding the occupancy, multi-scale and removal fits; the two readers; each reader compared against the tables in use (public.md's reader row).
- public.md dependency row: DESCRIPTION's Imports and Suggests are exactly the 11 CRAN packages named, `stats`, `utils` and `knowledge`; `available.packages()` on cloud.r-project.org has all 11 and not `knowledge`; `knowledge` is PUBLIC (`gh repo view`) and in `Remotes:`; it entered DESCRIPTION in #26's commit; `pk_records_fdis()` calls `knowledge::knw_fdis_species()`.
- public.md release row and Status: no `v*` tag exists; DESCRIPTION is `0.0.0.9000`; ten bar rows, nine met.
- public.md step 8: peek's `hooks` GET returns an empty list, flooded's lists a Zenodo receiver; `inst/CITATION` reads `Config/DOI`; `update-citation-cff.yaml` runs on a push to main that touches DESCRIPTION; `/gh-pr-merge <PR> first-release=X.Y.Z` is the skill's syntax and it refuses a repo that already has a `v*` tag.
- public.md step 9: the registry script's `capability_problems()` fails an active showcase tool with no `### <repo> — ` heading in the capabilities file, which it reads from that repo's default branch, so the ordering stated is right.
- README Ecosystem block: it equals what `member_block(reg, repos, "peek")` writes from the conventions branch's registry (the 12 `readme: true` rows, tools then data, registry order, peek bold and unlinked with "(this package)"); every repo in it is PUBLIC; peek's GitHub homepage is set, as `readme: true` needs; the section sits after Learn more and before Data and methods, as `readme.md` orders it.
- Capabilities entry: 2,000 surveys a design (every bundle's `reps` is 2000); readers for eDNA PCR replicates and fish camera sets are open issues (#27, #28, both OPEN).
- Public text: no private repo is named in the peek diff; the conventions repo and the capabilities file are named by role.

## Findings

- **[severity: fragile]** NEWS.md:50 — "Every fit returns its estimates with intervals" is not true of every estimate. `pk_fit_richness()` returns sample coverage with `se`, `lower` and `upper` all `NA` (R/pk_fit_richness.R:208; its roxygen at line 55 says "no standard error and no interval"), and the bundle holds it on scale `point`. The next bullet (NEWS.md:56) does concede "where an estimate has an interval", so the release notes contradict themselves across two bullets. The first quantifier needs the same qualification, for example "with intervals where they have one".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** capabilities diff (other_repos.diff), the Enables bullet — "Every guard was shown to catch a planted defect: 694 of 694 before the repository went public." 694 of 694 counts **defects** that some test noticed. It does not count guards. The artifact it cites (public.md's "Every guard shown red" row, and `data-raw/logs/recovery_run/20261201_i8_recovery_mutate_flip.txt`) says 530 of the suite's 547 tests turned red, and the 17 that did not are given reasons. Read with "guard" meaning a test, which is what the row's title means, the sentence claims all 547 caught a defect, which is false. Say what the number measures instead, for example "each of 694 planted defects was caught by a test before the repository went public".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/public.md:143-146 (step 9), with the conventions repo's `readme: true` flag — step 9's plan does not mention the registry's weekly `member-readmes` job. That job runs Mondays at 13:37 UTC (the conventions repo's ecosystem-check workflow, the `readmes` subcommand). It compares every active tool's README block with a fresh `render --member` from the registry on the default branch, and two windows follow from the order the Status line sets:
  1. **peek's README:** #8 merges first and carries the block with peek's own row. Until the registry row gains `readme: true`, the registry's fresh render for peek has no peek row. The README counts as adopted because it has a block, so it reads `STALE`.
  2. **The other 11 member READMEs** (link, fresh, wet, flooded, drift, fly, cd, knowledge, floodplains, crate, stac_floodplains_bc): once the registry pull request merges, each one's block lacks the new peek row. Each reads `STALE` until it is re-rendered in its own repo.

  The workflow's own comment expects window 2 ("a registry pull request stales every member README until each is rendered again in its own repo"), so this is no defect in the job. But the step list is the plan of record for the flip, and it says only that peek's README carries the table. Unless the re-renders in 11 other repos are listed as part of step 9, the next Monday's run fails, and the failure looks unrelated to peek.
  - **Rule:** code-check.md "Written data outlives the fix"

## Notes, not findings

- At the release merge, `/gh-pr-merge` step 7 promotes the development heading and adds its bullet "under it", written `* <line>`. In this NEWS.md that bullet lands between `# peek 0.1.0` and the "The first release." paragraph, as a separate `*` list ahead of the `-` list. It renders and parses. Say so only if the order matters to the owner.
- One of the read-only `gh api .../hooks` probes printed a webhook receiver URL that carries an access token. It is not repeated here, and nothing in the diff carries it.
