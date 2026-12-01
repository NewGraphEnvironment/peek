# Code check, round 2 (#8): round 1's fixes, then the whole diff again

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: "Reproducibility" and "Two repos pinning the same remote at different tags is an unsolvable install" (the dependency row is about `Remotes:` and a suggested package). 132 headings not read: the diff has no R code.
- code-check-shell.md: none read. 76 headings not read: the diff has no shell.
- code-check-spatial.md: none read. 99 headings not read: the diff has no spatial code.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, with table rows and evidence blocks skipped. 25 other headings not read.

index, diff and changed files read from file.

## Round 1's fixes, checked

1. **NEWS.md:17, "each with an interval where it has one".** This holds. `pk_fit_richness()` returns sample coverage with no interval. An estimate flagged by the boundary check has `NA` bounds by design, and the qualifier covers that too. The same claim is made in three other places, and none overstates: the next NEWS bullet ("where an estimate has an interval"), the capabilities entry ("a 95 % interval, where there is one") and its Models line ("returns its checks beside its estimates").
2. **Capabilities entry, "Each of 694 defects planted one at a time in its code was caught by its tests".** This holds. `data-raw/recovery_mutate.R` has 694 rows, and every row's `file` is under `R/`, so the defect is in the package's code. A row counts as noticed only when a test it names fails, errors or crashes (line 6128). The flip log `data-raw/logs/recovery_run/20261201_i8_recovery_mutate_flip.txt` reads "694 of 694 mutations noticed" and finished 2026-12-01T05:50Z, before the flip. The defect-versus-test conflation does not recur in the diff: public.md's guard row keeps 694 defects apart from 530 of 547 tests.
3. **research/public.md step 9, the weekly README check.** This holds. In the conventions repo, `member-readmes` runs Mondays only, as `ecosystem_registry.py readmes`. It compares each active tool's README block with `member_block()` rendered from the registry on its default branch. A repo that is not `readme: true` but has a block counts as adopted and is compared (the `has`/`continue` logic). So peek's block, which already lists peek, reads STALE until the flags merge. After they merge, each other member's block lacks the peek row until that repo re-renders. The conventions repo's own README job renders without `--showcase`, so the two flags do not stale it.

## Also re-checked, and held

- The dependency row. `knowledge` is PUBLIC, and so is every repo in its `Remotes:` (crate, flooded, fresh, gq, wet). The one package it imports from GitHub, crate, is PUBLIC as well. No dependency, direct or transitive, is private.
- The two readers named in the capabilities entry's Data line as open issues are both OPEN, and their titles match: eDNA PCR replicates, and fish camera sets.
- `recovery_meets_bar()` holds a `point` row (sample coverage) to the 0.02 bias bar with no coverage bar. That matches NEWS's "a probability within 2 percentage points" and "where an estimate has an interval".

## Findings

- **[severity: fragile]** other_repos.diff, the capabilities entry, **Serves** line: "programs; nothing downstream reads it yet." The artifact does not support this. A private sibling repository has a lab-planning script under `data-raw/`, tracked on its default branch. It installs peek pinned to a commit, simulates and fits each candidate design with `pk_sim_multiscale()` and `pk_fit_multiscale()`, and judges each design against peek's own bar (`peek:::recovery_meets_bar`). Elsewhere in the capabilities file, each Serves line names the repos that use the tool (for example, crate's names two private repos that read its tables). So a reader takes "nothing downstream reads it yet" as "no repo depends on peek", and that is false. The line should name that use, as the file's other Serves lines do, or drop the clause.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
  - **Inside a round 1 fix?** no
