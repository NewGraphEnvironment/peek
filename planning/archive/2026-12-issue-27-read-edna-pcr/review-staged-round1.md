## Checklist read

- `code-check-python.md`: in full (the diff changes no Python).
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (tables skipped), and "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". 23 other headings not read.
- `code-check-r.md`, by heading: "`match()` treats NA as a matchable VALUE, so two unknowns join to each other"; "`paste()` with a zero-length argument returns length ONE, not zero"; "`sort()` and `order()` collate by `LC_COLLATE`, so a canonical form is locale-dependent"; "Cross-function consistency for label/string normalization"; "Tests that silently do not run"; "Base name shadowing in formal args"; "testthat counts an uncaught error under `error`, not `failed`"; "`expect_false(identical(x, y))` cannot fail when the two are different types"; "Inserting a helper between a roxygen block and its function rebinds `@export`". 133 not read.
- `code-check-shell.md` (81 headings) and `code-check-spatial.md` (103): index lines only, none names anything this diff uses.
- index, diff and changed files read from file (`R/pk_history_build.R` in full; `data-raw/recovery_mutate.R`, the tests and the helper as their changed parts).

## Findings

- **[severity: bug]** R/pk_history_build.R:201 (and man/pk_history_build.Rd:233) — the help page's recipe for a sample covariate can give a sample another sample's value, with no error. It matches `paste(site, visit)` to `paste(site, visit)`, and a space can be inside a site or visit name. Run with sites "pond" (visits "1 2", "9") and "pond 1" (visit "2"), and litres 5, 7 and 1: sample "2" of "pond 1" gets 5, not 1, since both keys are "pond 1 2". Names with a space are ordinary in this package (its own example has "reach 1"), and the function's code avoids this very join ("a " / " inside a site or visit joins nothing"). NEWS.md:13-14 sends people here to rebuild their covariates. The same line uses `row(h[, , 1])`, which stops with "a matrix-like object is required as argument to 'row'" for a survey of one site, or of one visit a site, because `h[, , 1]` drops to a vector. Possible fix: take the row from `row(attr(h, "visits"))`, and match on the places of the site and the visit, or on a separator that cannot be in a name.
  - **Rule:** none
- **[severity: fragile]** R/pk_history_build.R:106-109 (and man/pk_history_build.Rd:180-183) — "It matters only where no sample had a replicate run after its first positive: the goodness-of-fit check is then not run" is false as written. `multiscale_stopped()` also needs a sample with a positive and a replicate left after it. Run on 30 sites x 2 samples x 3 replicates, with the positives all in a third replicate and 8 samples with a closed gap and no positive: no sample had a replicate run after its first positive, and the check ran (`gof` value 0.25, 19 simulated surveys). `?pk_fit_multiscale` states both conditions ("and some sample had one left"). Possible fix: say that it matters where the closed gap is in a sample with a positive and no sample had a replicate run after its first positive.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found right

- 150 random tables (labels as numbers, text, accented text, with spaces, tied as numbers; with and without `start`; unknown results): the new array, laid out by its two attributes, is the old array cell for cell; no gap is left within a site or a visit; `visit = "visit"` and `visit = "replicate"` are identical to the old code's.
- NEWS's sizes: 30 x 120 x 360 from the old code and 30 x 4 x 3 from the new.
- A fit of the array with its two attributes gives the same estimates and diagnostics (20 simulated surveys) as without them. `fit$states$sample` is read by `visits` with no `NA`, also where a site was left out.
- The help page's examples run and print what their comments say; the help page and `NAMESPACE` are what roxygen writes; `lintr` finds nothing in `R/pk_history_build.R`.
- `test-pk_history_build.R`, `test-pk_records_pool.R` and `test-names.R` pass (one skip, for an installed package older than the test needs). With the old `R/pk_history_build.R`, 6 of the 39 tests of `test-pk_history_build.R` fail.
- `data-raw/recovery_mutate.R`: every edit of all 1,033 rows is found exactly once in its file and every planted file parses. All 10 `history-array-*` rows were planted in a copy: each turned at least one test of `test-pk_history_build.R` red, and the unmutated copy turned none.
- The diff was searched for home and temporary paths, ssh, local hosts and e-mail addresses: none found.
