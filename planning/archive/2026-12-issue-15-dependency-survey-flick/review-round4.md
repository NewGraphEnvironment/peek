## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose (table rows skipped) of all fourteen H3s under `## Mechanisms` (A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice), plus "Documentation Staleness". Its other headings were not read (the diff is markdown prose and one merge; none of them names a tool or shape this diff uses).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read; none names a tool, shape or pattern this diff uses (the merge touches no R, shell or spatial code of its own).

## Clean

No issues found.

### Question 1: the hand resolution of research/lessons.md

- Re-ran the three-way merge (`git merge-file` of the PR head 7519a47, the merge-base 71545b9 and origin/main 3fe2ba2) and compared it with HEAD: the only difference is the one conflicted hunk, the header's `**Issues:**` line. HEAD's line is the base list followed by `#134, #142` (main's) and `#15` (the PR's); the rest of the line is identical on both sides and is kept unchanged.
- No conflict marker remains in research/lessons.md at HEAD.
- Lessons: the base has 115 bullet lessons, the PR adds 1 (the #15 lesson under "Prototypes, rules and verdicts chosen on results"), main adds 6; HEAD has 122 = 115 + 1 + 6. No line of the file is duplicated. Line count agrees too: 465 + 6 (PR) + 35 (main) = 506.

### Question 2: does anything main brought in make a sentence untrue

- DESCRIPTION: main changed only `Version` (0.4.0 to 0.5.0) and `Date`; Imports (chk, stats, utils) and Suggests (activity, bookdown, FSA, ggplot2, iNEXT (>= 3.0.0), knitr, knowledge, overlap, rmarkdown, testthat, unmarked) are unchanged. NAMESPACE is unchanged between 7519a47 and HEAD.
- R/: the only `pkg::` calls main added are `chk::chk_string` and `chk::chk_subset` (pk_records_wi's `model_only`); the Latin-1 handling of 0.4.1/0.4.2 adds no package call. Tests and the vignette add none either.
- research/dependencies.md: its claims about peek itself (iNEXT in Suggests at 3.0.0 or later; FSA, overlap and activity in Suggests as oracles; knowledge in Suggests for the electrofishing reader calling `knw_fdis_species()`; readers, events, effort, histories and simulations our own; the WI scripts moved into peek as `pk_records_wi()`) all still hold. No version of peek is stated in it.
- research/boundary.md: main added no export, family or reader; its peek claims (seven families, `pk_records_fdis()` reading knowledge's per-pass files, question 5's tables on the fit) still hold. No version of peek is stated in it.
- CLAUDE.md above its marker (line 331): main changed nothing above the marker (its hunks are at lines 966, 3601 and 3609, in the synced conventions). The sentences naming `pk_records_wi()` ("a Wildlife Insights camera-trap download, with its checks as an attribute"; "a Wildlife Insights bundle") stay true with `model_only` and its new check `rec_model_only`. No version is stated above the marker.
- The merge commit message's claims ("no new import or export, and its new code calls only chk") were checked against the merged DESCRIPTION, NAMESPACE and main's R/ diff and hold.

### Private text

This findings file was checked for private repository names, hosts, home paths, client names and course references: none found.

index, diff and changed files read from file
