# Branch review, round 3 (d1f147e)

## Checklist read

- code-check-python.md: in full.
- code-check-r.md, by heading: "Moving prose into a code chunk hides it from tools that scan the document", "A design matrix does not hold everything a formula says", "`tolerance` in testthat is RELATIVE, so it pins a published figure far more loosely than it looks", "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are", "Numeric routines that err at their edge, and `round()`". About 165 headings not read.
- code-check-shell.md: no heading read (the diff adds no shell code). All not read.
- code-check-spatial.md: no heading read (nothing spatial). All not read.
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`, tables and evidence blocks skipped. Rules that stand alone, Security, Spreadsheets: not read.

Index, diff and changed files read from file.

## Mechanism

The earlier rounds' findings share one shape: a sentence about the code that lists the code's
cases by hand, written from the cases its author had in mind (a worked example, the main path),
beside code whose real case split is decided somewhere else (the branches of `design_search()`,
the order of `gof_skip()`, a regex's leftmost-match scan). Nothing holds the two lists to each
other, so they agree only on the cases the author tried. What ends it is running each sentence
over the settings it does not name.

Where that reaches in this diff, and what I found at each:

- `?pk_fit_occupancy` / `?pk_fit_multiscale`, "Four kinds of formula are searched as written",
  against `design_search()`'s two exits (`ncol < 2`, `qr()` rank < ncol over the rows with data).
  One column covers `~ 1` and `~ 0 + x`. Rank-deficient covers columns that repeat one another (an
  intercept beside a constant covariate counts as "a multiple of it") and the near-collinear square
  (rank read at `qr()`'s 1e-7). I found no fifth kind. Probe: `~ x + I(2 * x)` on occupancy fails
  `hessian` in 8 of 8 seeds, as stated. The measured clauses (0.001 for `~ 0 + x` rescaled, every
  fit at a spread of 1e-4 failing) match findings.md. Holds.
- `?pk_fit_occupancy`, "the units of a covariate do not change the fit" and the tolerance sentence,
  against `occupancy_core()`: `control` is set from `on_form` for the whole fit. QR is unchanged by
  column scaling, and LINPACK's rank test is relative. Holds.
- NEWS #85 numbers: 119 of 120 and 5.96 come from issue #85's body (short by more than 0.001);
  "within 1e-6 ... where poly fails no check" is findings' 0 of 103 at the tight tolerance. Holds.
- `occupancy_core()` comments (8.8e-4, 31 of 103, 2e-10; both starts the same point on the form)
  against findings.md and `design_search()` (intercept first, `r[, 1] = e1`). Holds.
- `gof_skip.pk_removal()` comment, `?pk_fit_removal`, removal.Rmd, research/recovery.md, NEWS #98,
  against the new order: the mean-pass test catches a rise and a tie (`>=`) at any K, and the
  two-pass reason is now reached only where the catch fell. Holds.
- `pk_diag_convergence()` docs, fit-object.R comment, NEWS #95, against `not_run` / `none` /
  code: removal's row has value NA, pass NA, and a note that carries the search's warnings. The
  other two rows read as before. I grepped every reader of `convergence$code`: only
  `recovery_run-fits.R`, which now writes "not run". Holds.
- `recovery_in_rule_removal()` comment, the `p_differs` design comment, `recovery_verdict_p_differs()`
  comment (bias from the run's own MCSE; coverage SE `sqrt(c(1-c)/surveys)` an upper bound, since
  a survey's share lies in [0, 1]; margin rules), NEWS #96 (18% from the bundle's table; the low
  and high halves from progress.md's first run). Holds.
- research/references.md counts (100 / 32 / 9 / 6 = 147, "Nine rows, of two kinds", six not-read
  rows all in function documentation) against `research/references.csv`. Line numbers 251-253 for
  the overlap sentence. Holds.
- **`cited_keys()`'s comment in R/utils.R, and the list of misses in `tests/testthat/test-references.R`'s
  header.** Here the hand list disagrees with the regex. That is the finding below.

## Findings

- **[severity: fragile]** R/utils.R:563 (the first bullet of `cited_keys()`'s comment) and
  tests/testthat/test-references.R:15-19. The comment says "the whole of what it reads in a chunk"
  includes "a key in a string that opens and closes on one line is read, a caption's or any
  other's". That is false. `gregexpr("\"[^\"]*\"?|'[^']*'?", ...)` pairs quote characters left to
  right, so any odd quote of the same kind earlier on the line shifts the pairing, and the key ends
  up between two matches. Probed at d1f147e (scratch script in the session's scratchpad, `r3probe/ck2.R`):
  - `cap <- "A 5\" culvert, after @odd2020"`, a string that opens and closes on one line, returns
    nothing. The same happens on a chunk header, `fig.cap = "A 5\" pipe, @k"`.
  - `  the end", fig.cap = "see @after2021")`, the closing line of a string that ran over lines
    followed by a one-line caption, returns nothing. The closing quote pairs with the caption's
    opening quote. (Bullet 3 says such a closing quote "pairs with none", which holds only when no
    other string follows it on the line.)

  An even number of escaped quotes restores the pairing (`"The \"floor\" design, @k"` is read), so
  the case only shows on the inputs the bullets did not try. The test header's list of keys "the
  reader does not return" names two kinds (built in code or read from a bundle; a later line of a
  string that runs over lines) and misses this third. Its frame sentence also says "peek#67's
  review planted each", which is not true of the bullets this branch rewrote. CLAUDE.md:177-181,
  `data-raw/vignette_bib.R:69-71` and research/references.md:224-230 all defer to the comment, so
  they inherit the false sentence.

  It fails toward pass. A caption key after an odd escaped quote, or after a multi-line string's
  close, is seen by neither the article's `.bib` guard nor the references test, and the comment
  tells the next reader that it is.

  Fix: state the rule as the regex runs it (left to right, each quote opens a match that the next
  same-kind quote on the line closes, whatever escapes it, so an odd quote earlier on the line hides
  a later string's key). Add this case to the test header's list, or make the reader skip `\"` and
  `\'` and say what is left. Then plant the two lines above as tests.
  - **Rule:** code-check.md "A guard that fails toward pass" (a comment stating a property is an
    unexecuted claim; execute it over the population it quantifies over)
