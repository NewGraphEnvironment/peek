# Code check, round 3 (#8): the mechanism behind rounds 1 and 2, every place it reaches, and round 2's fix

## Checklist read

- code-check-python.md: in full.
- code-check-r.md: "`cffr::cff_create()` writes a CRAN DOI for any package that shares a name with a CRAN package" (step 8 relies on the citation workflow). 135 headings not read: the diff has no R code.
- code-check-shell.md: none read. 76 headings not read: the diff has no shell.
- code-check-spatial.md: none read. 99 headings not read: the diff has no spatial code.
- code-check.md: the prose under `## Mechanisms`, read through "A guard's scope, escape hatches, and remedies", with table rows and evidence blocks skipped. The later Mechanisms H3s were read by heading only. 25 other headings not read.

index, diff and changed files read from file.

## The mechanism

All three earlier findings come from one habit. A sentence used a quantifier ("every fit ... with intervals", "every guard", "nothing downstream") that the author wrote from a picture of the typical member, without walking the members. Two variants:

- **one population counted as another:** 694 defects reported as if they were guards or tests;
- **one store searched as if it were the world:** this repo searched, but not its private siblings, for anything that reads peek.

The step 9 omission is the same habit at the level of consequences. The plan named the effect on peek's README and did not walk every README the registry render reaches.

## Every place it reaches, each checked on 2026-12-01

| claim (where) | checked against | verdict |
|---|---|---|
| Five estimates, each with a simulator from known values and an article (NEWS) | NAMESPACE, `vignettes/`, the overlap and richness simulators' docs | holds |
| Every fit returns its estimates, "each with an interval where it has one" (NEWS) | `pk_fit_richness()` coverage has NA bounds; boundary-flagged rows are NA | holds |
| "A failed check is a row, never an error" (NEWS) | every `abort_chk` in the overlap, richness and removal fits checks an input or a memory limit, never a diagnostic | holds |
| "a check that does not apply is a row that says why" (NEWS) | `pk_diag_convergence.R:55-81` pastes `not run: <reason>`; removal's `not_run` carries its reason | holds |
| Probability within 2 points, a count within 5%, coverage of 90% where there is an interval (NEWS, capabilities) | `recovery_meets_bar()` in `R/recovery.R:46`: `point` rows are held to bias only | holds |
| Each article names the surveys outside its conditions (NEWS, capabilities) | each of the five model articles has a "Where does it break?" section | holds |
| `pk_history_build()` feeds the occupancy, multi-scale and removal fits (NEWS) | as R1 checked | holds |
| Each reader compared with the tables before it, every difference explained (NEWS) | public.md's reader row and its logs | holds |
| 694 defects, one at a time, in its code, caught before the flip (capabilities) | the flip log reads "694 of 694 mutations noticed" at `fb2d3ca`. Each worker has its own worktree with one row's defect, and every row's file is under `R/` | holds |
| Round 2 fix: the sibling repo's lab-plan script simulates and fits each candidate design with the multi-scale model and judges it by peek's bar (capabilities) | the file exists on that repo's default branch. It calls `pk_sim_multiscale()` and `pk_fit_multiscale()` per cell and judges with `peek:::recovery_meets_bar`. The capabilities file names private repos elsewhere (crate's and dna's Serves lines) | holds |
| Every dependency public, `knowledge` through `Remotes:` (public.md) | DESCRIPTION; no `v*` tag; R2 checked the transitive deps | holds |
| Step 8: no webhook; `inst/CITATION` and the citation workflow take `Config/DOI` | the hooks GET returns 0. The flows `r-citation-cff.yaml@v1` recipe drops cffr's DOI and CRAN identifiers and sets `doi` from `Config/DOI`. CRAN has no package named `peek` anyway | holds |
| Step 9: an active showcase tool needs its `### peek — ` section; the weekly check stales the README blocks | `capability_problems()`; the `showcase` visibility check passes now peek is PUBLIC. The showcase branch differs from the registry's `main` only by peek's two flags (and the conventions README's peek row going from private to public), so peek's block still equals the render | holds |
| The two YAML flags (other repos) | `FLAGS = ("showcase", "readme")` take the boolean `true` as written | holds |

## Findings

## Clean

No issues found.

## Notes, not findings

- research/public.md, dependency row: "until #26 the row read "no `Remotes:` field" (2026-11-23)". `git log -S` shows `Remotes:` entered DESCRIPTION in #26's commit `ffc45f5` (2026-11-24). The row kept the old wording until this branch, so for a week it was stale. That week includes the review at `fb2d3ca` that the Status line lists. Read with the house idiom ("until #N, X" meaning X held before #N), the sentence is true. Read literally ("the row read X until #26"), it is not. Change it only if the owner wants the record of that stale week.
- The NEWS bar sentence names "a probability" and "a count". The overlap coefficient and sample coverage are held to the same 2-point bar without being probabilities. That understates what is held; it does not overstate it.
