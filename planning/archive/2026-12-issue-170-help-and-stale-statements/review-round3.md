## Checklist read

- code-check-python.md: in full.
- code-check-r.md: by heading. Read: "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "testthat counts an uncaught error under `error`, not `failed`", "Inserting a helper between a roxygen block and its function rebinds `@export`", "Under `R CMD check`, tests run from a temp dir against the INSTALLED package" (first 5,000 characters), "Moving prose into a code chunk hides it from tools that scan the document", "Tests that silently do not run". 136 of 142 not read beyond the index.
- code-check-shell.md: no heading matched (the diff has no shell code). 79 of 79 not read beyond the index.
- code-check-spatial.md: no heading matched (nothing spatial in the diff). 103 of 103 not read beyond the index.
- code-check.md: the prose of all 14 H3s under "Mechanisms" (table rows skipped), "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it", "Do not edit files a long test run is reading". 22 of 39 not read beyond the index.
- index, diff and changed files read from file (of the index, its headings; of the changed files, the parts the diff touches and what they lean on, read in the checkout)

## Sentences checked

Additions made after round 2, first:

- `R/pk_diag_gof.R`, `man/pk_diag_gof.Rd`, "With many replicates a sample, one count the model gives a tiny chance can carry it in the same way, so read the p-value there too": holds. 80 sites, 3 samples, detection 0.08, 39 simulated surveys: with the model true, c-hat 0.05 to 1.12 at 3 replicates and 0.48 to 10.9 at 24 (5 seeds each); with one sample at each of three sites set to 0.8, 3.1e11 to 2.0e12 at 24, p 0.025 on all 4.
- `NEWS.md`, the #166 bullet: holds, by the same runs and the occupancy ones below. It sits under a development heading, above 0.11.0, which is the version on `origin/main`.
- `planning/active/findings.md`, multi-scale's c-hat: the model-true ranges for seeds 1 to 4 came out to the digit. The other ranges are the same in kind (my three high samples were not placed as theirs were).
- `research/bayesian_alignment.md`, `research/references.csv`, renumbered again: right, see "Cited lines".

Then the rest, in the order of the diff:

- `CLAUDE.md`, the sentence on peek#2 cut: right, #2 is closed. No other copy.
- `NEWS.md`, the #145 bullet: holds; both examples run and put `NA` at row 3.
- `R/pk_diag_gof.R`, "A value well above 1 can be overdispersion": holds, softer than what it replaces.
- "With many visits most of the distinct histories are seen at one site": holds. 91% to 94% on 4 sound surveys of 150 sites and 27 visits.
- "one the model gives a tiny chance can carry the whole statistic": holds by #166's example (99.7% from one history).
- "near 0 or in the hundreds where the model holds": near 0 holds (0.01 to 0.17 here); the hundreds rest on #166's logged 503, not met here.
- "in the billions where it does not, and is no measure to widen a standard error by. Read the p-value": holds by #166's example; not run again here. `research/references.md` says the paper uses c-hat to widen standard errors, which this does not contradict.
- `R/pk_fit_multiscale.R`, `@return`, the shapes and order of `psi`, `theta` and `p`: holds by the code and by rounds 1 and 2's measurements; the example confirms `psi`.
- `R/pk_fit_multiscale.R`, the example and its comment: runs, no warning, `NA` at site 3 only; the later examples redefine `y` and `fit`, so none reads the changed ones.
- `R/pk_fit_occupancy.R`, "With many visits the c-hat in that row's `note` may measure nothing": holds; "that row" is the goodness-of-fit row named in the paragraph above it.
- `R/pk_fit_occupancy.R`, `@return`, `psi` and `p` in the order of `fit$states$site$site`: holds. `rows` is `which(visited)` and the design is built from the kept rows in that order; the new expectation holds `p` to it.
- `R/pk_fit_occupancy.R`, the example and its comment: runs, no warning, `NA` at site 3 only.
- `man/*.Rd`: `devtools::document()` in a scratch clone changes no file; `checkRd()` reports nothing on the three pages.
- `data-raw/logs/recovery_run/README.md`: holds. The log names `a2d2cee`, one test of 51 red. Run again in a clone at HEAD: the same. "Four tests noticed it already" rests on the plan's table and rounds 1 and 2.
- `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`: 43 lines changed, each only in its line number.
- `research/boundary.md`, header: agrees with what follows.
- `research/boundary.md`, "The reading does overlap, and is split ... #2 built the steps after the read": holds, and agrees with open question 1 in the same file and with `CLAUDE.md`.
- `research/boundary.md`, "held the functions peek began from", "all are built but two": holds. Every row of the table that goes to a family was read against `NAMESPACE`; only the three sources' readers (#28, open) and the Bayesian checks are not there.
- `research/boundary.md`, the two table rows: `pk_records_wi()` is exported; #28 names the same three scripts.
- `research/dependencies.md`, "peek imports one package beyond R's own": holds, `DESCRIPTION` imports chk, stats and utils.
- `research/dependencies.md`, crate to be imported once #29 registers the schema, and camtrapdp if #5 decides: holds, #29 is open and its first decision is the import. The definition of the verdict "use" says such a package is in `Imports`; crate's row keeps that verdict while the prose says it is not yet, which the plan records as chosen, and camtrapdp's row was already the same case.
- `research/dependencies.md`, the rest of that paragraph: rewrapped, no fact changed; iNEXT's floor agrees with `DESCRIPTION`.
- `research/dependencies.md`, "that import would by itself keep peek off CRAN for as long as it is not": agrees with the rule in the same file.
- `research/lessons.md`, the new lesson (changed after an earlier round): holds. "40 seconds": the row took 43 seconds from launch to exit here, 16 of them after the log's start line. "Over 10 minutes" agrees with the time between the commit and the first log.
- `research/recovery.md`, abundance's coverage: 0.966, 1.000 and 0.973 match its table and `research/recovery.csv` (0.96565, 0.9999, 0.9729); the cause agrees with the 0.33 without the widening given earlier in the section.
- `research/references.csv`, the six line ranges: match the three files, as do the mentions of lines 10, 12, 31 and 32.
- `vignettes/removal.Rmd`, "since its ends are rounded out to whole fish": is the code's `floor()` and `ceiling()`, holds at any number of passes, and agrees with the article's earlier paragraph and `?pk_fit_removal`.

Copies looked for outside `planning/`: c-hat and overdispersion, whole fish and narrower than a fish, crate as an import, #2 as a reader or as the next issue, "move into peek", and the order of fitted values. None makes an old claim.

**Cited lines.** Each of the 45 `file:line` references to the three help pages in the alignment files names the same line text at the merge base and at HEAD. The alignment check passes for occupancy, multi-scale and removal, one at a time, in a clone, so it wrote no log.

**Tests.** In a clone, `test-pk_fit_occupancy.R` (51), `test-pk_diag_gof.R` (20, one skipped), `test-references.R` (7), `test-names.R` and `test-peek-package.R`: none failed, none in error. Under `R/` the diff changes only roxygen lines.

**Private text.** The added lines were searched for home paths, network addresses, email addresses, tokens, ports and remote-login commands: none found.

Not run here: the whole suite, the bundle tests, the lint count, the render of the article, and the repository's own public scan.

## Clean
No issues found.
