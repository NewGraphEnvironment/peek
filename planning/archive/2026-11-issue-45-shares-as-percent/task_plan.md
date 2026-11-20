# Task: Write shares as percent in the articles, with truth and estimate side by side (#45)

`vignettes/occupancy.Rmd` writes occupancy, detection and bias as decimals because the code
prints them that way. It then translates them for the reader in three places ("within 0.02 (two
percentage points)", "+0.1 is an estimate ten percentage points too high", "the bias is +0.05:
five percentage points high"), and uses "a 6 in 10 chance" and percentages elsewhere.
`vignettes/records.Rmd` already writes shares as percent, so the two articles differ.

"Percentage points" is itself a hurdle: a reader asked the difference between a point and a
percent change (owner, 2026-11-19). Showing the truth and the average estimate side by side needs
neither term.

The opening paragraph also puts its conditions before its finding, leaves two of them vague
("enough visits", "neither rare nor nearly everywhere"), and says "a check flags it" and "none
flags" where its own table has 28% and 2%.

## Decided at the gate (owner, 2026-11-19)

- **Precision:** one decimal in the table of surveys inside the range (50.0% vs 50.7%); whole
  percents in the hard-case table, its bullets and the opening.
- **Bias:** defined once, in bold, in "How close does it come?", as the standard name for the
  gap between the average estimate and the truth. No column, axis or caption uses it.
- **First figure:** replaced by truth and average estimate as two marks per row (open circle for
  the truth, filled dot for the estimate) on a 0–100% occupancy axis. It is no longer a gap axis.
- **The bar in the reader's words: % on the bounds, with an explanation.** The owner turned down
  both "within 2% of the truth" (which reads as a share of the truth: 49% to 51% at 50%, a
  stricter test than the bar) and the term "percentage points". The article says that the average
  estimate must sit no more than 2 above or below the truth on the 0–100% scale. It gives worked
  bounds for two or three truths taken from the table (e.g. 50% → 48% to 52%, 27% → 25% to 29%),
  and one sentence saying the 2 is added to and taken away from the truth, never a share of it.
  Every bound is computed from `b$bar[["bias"]]` and the table's truths, and held by a
  `stopifnot()`. The CLAUDE.md rule gets the same line: the gap between two shares is written as
  bounds in %, never "% of the truth" and never "percentage points".
- **records.Rmd changes by one sentence**, against the issue's expectation: after "What does the
  choice of visit change?" its prose gives detection as `round(est14$estimate[2], 2)` against
  `round(est$estimate[2], 2)`, a share written as a decimal. It becomes percents.
- The issue has no comments; its body's `## Plan` items map to Phases 1, 2 and 3.

## Phase 1: The rule in CLAUDE.md

- [x] Add to "One article per model" (`CLAUDE.md:135`), with the owner and date: a share is a
      percent in prose, tables and figure axes; a gap between a truth and an estimate is shown as
      the two numbers side by side; for a count, a gap is "percent of the truth", in those words;
      decimals stay only in code, its printed output and argument values, with one sentence that
      bridges them ("the code writes 60% as 0.6"). Also: "bias" is defined once by its standard
      name and is not a column.

## Phase 2: The occupancy article

Before any edit, record the word and line counts of the rendered text of `occupancy.Rmd` and
`records.Rmd`, using the same strip-and-count method that will be run after.

- [x] Before counts recorded in `findings.md`
- [x] Helpers in the setup chunk: `pct()` takes a `digits` argument, and `signed()` is removed
      once nothing calls it.
- [x] **Opening paragraph**: the finding comes first, then the range as numbers, then the
      checks' rates as computed numbers in place of "a check flags it" / "none flags", with what
      they add up to. Remove "shares between 0 and 1". Each number keeps a `stopifnot()` in
      `answer-guards`.
- [x] **First figure** (`fig-bias`): one row per survey quantity on a 0–100% x axis, with an open
      circle at `truth` and a filled dot at `mean`, coloured inside or outside the range as now.
      The two rows for the species that moves between visits are kept. The caption describes the
      marks; "+0.1" and the shaded band go. The guards check every truth and mean lies within the
      axis limits.
- [x] **"What does one survey look like?"**: "6 in 10" and "3 in 10" become 60% and 30%, with
      the bridging sentence once. The fit paragraph gives the estimate, the naive share and the
      truth as percents.
- [x] **"Was it here?" prose and figure**: "more than 1 chance in 10" becomes "more than 10%";
      the y axis is labelled in percent.
- [x] **"How close does it come?"**: bias is defined in bold once, using its own example as two
      numbers. The range rule becomes percents, the 1 − 0.7^5 line is said in percents, and the
      bar is written as decided. The opening paragraph's "within" uses the same form. The
      `range-guards` move with it.
- [x] **Table of surveys inside the range**: columns Survey, Quantity, Truth, Average estimate,
      Coverage, with the two shares at one decimal.
- [x] **State-recovery paragraph**: the largest gap is given as the two numbers side by side,
      and calibration is written as a percent, never a decimal.
- [x] **Hard-case table and bullets**: survey descriptions give detection, occupancy and turnover
      as percents. Columns Survey, Truth, Average estimate, Coverage, Fits with a failed check.
      The bullets give estimate-against-truth pairs.
- [x] **Goodness-of-fit table caption**: the detection values from `g$p` are written as percents.
- [x] **records.Rmd**: the fortnight sentence becomes percents. Read the rest of the article
      against the rule.

## Phase 3: Verify and offer for review

- [x] Install the branch (`R CMD INSTALL .`), then `pkgdown::build_article()` both articles;
      every `stopifnot()` passes. `lintr::lint()` on both files shows no new lints.
- [x] Grep the rendered occupancy text for decimals outside code blocks and for "percentage
      point". Neither should appear, except the bridging sentence.
- [x] Word and line counts before and after, recorded in `findings.md`.
- [x] The rendered page published as an Artifact for review on a phone.

## Validation

- [x] Tests pass (`devtools::test()`; no file under `R/` or the bundle changes, so
      `recovery_sources` and the alignment check are untouched; confirm with `git diff --stat`)
- [x] `/code-check branch` clean (five rounds, ended on an enumeration: `review-verdict.md`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion, then `/gh-pr-push`

How each change is proven: every number in prose is still computed from the bundle or the fit,
and the build fails if a `stopifnot()` breaks. The rendered-text grep covers the notation rule. A
before/after strip-and-diff of the rendered text shows that only the intended prose changed.
