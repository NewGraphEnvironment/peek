# Code-check round 9: eb510b6 ("pass" kept for the sweep)

## Checklist read

- code-check-python.md: read in full (no Python in the diff).
- code-check.md: the prose of each H3 under `## Mechanisms`, table rows skipped. Applied "A guard's scope, escape hatches, and remedies" (copies of a reworded sentence elsewhere) and "A proxy is not the property" (a sentence about a figure or table is a claim about what it stands for).
- code-check-r.md: by heading. Read in full: "Moving prose into a code chunk hides it from tools that scan the document", "knitr and pandoc rewrite a caption: `fig.cap` is evaluated late, and `alt` copies it", "A duplicate knitr chunk label fails the build, and reading the diff will not find it".
- code-check-shell.md, code-check-spatial.md: by heading. No heading's tool, shape or pattern appears in this diff.
- Index, diff and changed files read from file.

## What was run (clone at eb510b6, scratch library)

- Installed the clone into a scratch library and rendered `vignettes/occupancy.Rmd` and `vignettes/removal.Rmd` from it. Both finished with no `stopifnot()` failure.
- Rendered text, searched for pass/passes/passed, fail, "no problem", "not run", "finds nothing" and "Result". Every "pass" left in either page means a sweep or a visit ("detection falls from pass to pass", "an electrofishing pass", "Pass 1" to "Pass 3"). None means a check's outcome.
- Occupancy checks table: all nine rows read "no problem". The guard `nrow(d) == 9, !anyNA(d$pass), all(d$pass)` holds "None of the nine fails here".
- Removal checks table: `optimiser` reads "not run" and the other six read "no problem". The guards `identical(is.na(d$pass), d$check == "optimiser")`, `all(d$pass, na.rm = TRUE)` and `n_pass == 6` hold "the other six find nothing against their limits", and no check that was not run is said to find nothing.
- New sentences: both worked examples come from `pk_sim_occupancy()` and `pk_sim_removal()` (the covariate example also comes from `pk_sim_occupancy()`). Every recovery design and goodness-of-fit scenario in `R/recovery-occupancy.R` and `R/recovery-removal.R` simulates through those functions. So "every survey in this article is simulated" holds for the surveys the articles fit, and it agrees with each article's existing "Data" line.
- `research/references.csv`: every row for the two articles and their `.bib` files has its anchor on exactly one line at eb510b6. No changed line carries a citation key.
- Code lines over 120 characters in the two files: the same lines as before the edit. The new over-length line (occupancy 753) is prose, which lintr does not read.
- Copies of the old wording: `richness.Rmd`, `overlap.Rmd` and `multiscale.Rmd` still say a check "passes" and still have a "Passed" column. They do not quote these two articles and are outside this edit. The help pages (`R/fit-object.R`, `R/pk_fit_occupancy.R`, `R/pk_fit_multiscale.R`), NEWS.md and `research/*.md` use "pass" for the `pass` column of `fit$diagnostics`. None quotes or contradicts the two articles' new sentences.

## Considered, not reported

- Three code comments in chunks no reader sees still use "pass" for a check's outcome: occupancy.Rmd:127 ("and pass nearly every small survey"), occupancy.Rmd:679 ("the check passes") and removal.Rmd:339 ("every other passes"). They are comments, not article text, and nothing reads them.
- removal.Rmd cites real streams with marked fish (Peterson et al. 2004) as the reason for the falling-capture design. "Every survey in this article is simulated" covers the surveys the article fits, as the existing "Data" line already says, so it is not counted as false.

## Clean
No issues found.
