## Checklist read

- The conventions repo `conventions/writing.md`: "A sentence beside a table says what it shows, never what it holds"; "Check that each guard covers the set its sentence names".
- The conventions repo `conventions/code-check.md`, `## Mechanisms` H3s: guard that fails toward pass; fixture that cannot reach the failure mode; proxy is not the property; verification that reads its own output; guard's scope; fix lands in one of two callers; restore the bug and prove the guard fires; shared working tree; wrapper's exit; zero-length, empty and unset; probe broken before the world; written data outlives the fix; serialization loses meaning; one fact derived twice.

Reviewed commit b1d5559. Rendered both articles from a detached worktree of HEAD installed to a scratch library (`R CMD INSTALL --library=<scratch>/lib`, `R_LIBS=<scratch>/lib`). Both rendered without error. Worktree removed afterwards.

## Findings

- **[severity: fragile]** vignettes/richness.Rmd:464, vignettes/overlap.Rmd:409. The guard `startsWith(d$note[not_run], "not run: ")` lets through a note that is the bare prefix with no reason after it. I checked it on test inputs: it stops on `""`, on `NA`, on a note with no prefix and on `"not run (nsim = 0)"`, but it passes `"not run: "`. That note would print a blank cell in "Why not run". The sentence says "the last column gives the reason the fit records for each" would then be false and the render would still pass. It cannot happen today, because both reasons are fixed strings in R/ (`convergence$none` in `pk_fit_richness.R:141` and `pk_fit_overlap.R:129`, and the `gof_skip.*` methods). To close it, also require `nzchar(why[not_run])`.
  - **Rule:** code-check.md, "Zero-length, empty, and unset are three different things"; writing.md, "Check that each guard covers the set its sentence names".
- **[severity: fragile]** vignettes/richness.Rmd:478-481, vignettes/overlap.Rmd:419-422. The paragraph under each table repeats in its own words the reasons the new column now prints. The two agree today (see the enumeration), but nothing ties the prose to the notes. If a note in R/ changes, the column follows it and the prose does not. In richness the wordings already differ: the column says "fits no detection probability to any species, so there is no survey to simulate", and the prose says "no model is fitted". Both say there is no fitted model of detection to simulate from, so this is not a contradiction. It is a second copy of the same fact.
  - **Rule:** writing.md, "A sentence beside a table says what it shows, never what it holds"; code-check.md, "One fact derived twice".

No bug. The render passes, the table shows the right reasons, the blanks fall on the right rows, and `not_run` is the same set the Passed column calls "not run".

## Enumeration

| claim | verdict | evidence |
|---|---|---|
| Table: "Why not run" shows the fit's reason on each not-run row (richness) | holds | Rendered: optimiser, hessian and standard_errors print "the estimate is computed from the data, with no likelihood to maximise" (`pk_diag_convergence.R:39` adds `"not run: "` to `convergence$none`, `pk_fit_richness.R:141`). gof prints "the estimate fits no detection probability to any species, so there is no survey to simulate" (`pk_diag_gof.R:80` with `gof_skip.pk_richness`, `pk_fit_richness.R:257-259`). |
| Same, overlap | holds | Rendered: the three convergence rows print the same text (`pk_fit_overlap.R:129`). gof prints "the estimate has no model of the detections behind it, so there is no survey to simulate" (`gof_skip.pk_overlap`, `pk_fit_overlap.R:439-441`). |
| Rows that were run show a blank | holds | Rendered: coverage and seen_twice (richness), detections_a and detections_b (overlap) print yes and an empty cell. Blank by construction: `ifelse(not_run, ..., "")`. |
| Four rows are not run in each table | holds, guarded | Rendered: 4 "not run" in each. Guards: `richness.Rmd` checks-guards `sum(is.na(d$pass)) == 4`; `overlap.Rmd:335` `sum(is.na(d$pass)) == 4`. |
| `not_run <- is.na(d$pass)` is the set the Passed column calls "not run" | holds | Passed is now `ifelse(not_run, "not run", ...)`, so both columns read the same vector. |
| Guard `stopifnot(all(startsWith(d$note[not_run], "not run: ")))` fails on an empty, NA or unprefixed note | holds | Probe: `""` stops, `NA` stops (`all(NA)` is NA and `stopifnot` refuses it), "because" stops, "not run (nsim = 0)" stops. |
| The same guard holds "gives the reason ... for each" | partly | It passes a bare `"not run: "`, which would leave the reason blank (finding 1). |
| `sub("^not run: ", "", d$note)` removes only the prefix | holds | Anchored. The rendered reasons start where the prefix ends. |
| "Four of the six are not run, and the last column gives the reason the fit records for each" (both) | holds | Count guarded. The column is `d$note` with the prefix removed, as rendered. |
| Richness: "The first three ask about a search for best-fitting values" | holds | Their asks: "Did the search ... finish?", "Do the data pin the estimate down ...", "Could an uncertainty be worked out ...". All three come from the optimiser (`pk_diag_convergence.R`). |
| Richness: "this estimate is computed from the counts with no search" agrees with the note | holds in substance | The note says "computed from the data, with no likelihood to maximise". "Counts" and "data" name the same incidence counts, and "no search" means no likelihood to maximise. |
| Richness: "The last asks whether the data look like data the fitted model would produce, and no model is fitted" agrees with the note | holds in substance | The note says "fits no detection probability to any species, so there is no survey to simulate". Both say nothing fitted can generate a survey. The wording differs (finding 2). |
| Richness: "That leaves two" / "Both pass here" | holds, guarded | Rendered yes on both. Guard: `all(d$pass[d$check %in% c("coverage", "seen_twice")])`. |
| Overlap: "this estimate is computed from the detections with no search" agrees with the note | holds in substance | The note says "computed from the data, with no likelihood to maximise". The data are the detection times. |
| Overlap: "there is no model to produce any" agrees with the note | holds | The note says "has no model of the detections behind it, so there is no survey to simulate". |
| Overlap: "the two counts of detections, which pass here" | holds, guarded | Rendered yes on both. `overlap.Rmd:335`: `all(d$pass[!is.na(d$pass)])`. |
| Render of both articles | holds | `rmarkdown::render` from the scratch install wrote `richness.html` and `overlap.html` with no error. |
