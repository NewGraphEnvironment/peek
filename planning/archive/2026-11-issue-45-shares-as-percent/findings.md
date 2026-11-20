# Findings — Write shares as percent in the articles, with truth and estimate side by side (#45)

## Issue context

**If we do it:** a reader of any peek article sees "at 50% of sites, the estimates average 62%" and needs no term to read it. **If we never do:** the occupancy article keeps three notations for one quantity (0.6, "6 in 10", 60%) and a "bias" the reader has to decode, and the four model articles to come copy it.

## Problem

`vignettes/occupancy.Rmd` writes occupancy, detection and bias as decimals because the code prints them that way. It then translates them for the reader in three places ("within 0.02 (two percentage points)", "+0.1 is an estimate ten percentage points too high", "the bias is +0.05: five percentage points high"), and uses "a 6 in 10 chance" and percentages elsewhere. `vignettes/records.Rmd` already writes shares as percent, so the two articles differ.

"Percentage points" is itself a hurdle: a reader asked the difference between a point and a percent change (owner, 2026-11-19). Showing the truth and the average estimate side by side needs neither term.

The opening paragraph also puts its conditions before its finding, leaves two of them vague ("enough visits", "neither rare nor nearly everywhere"), and says "a check flags it" and "none flags" where its own table has 28% and 2%.

## Proposed Solution

**A rule for every article**, in `CLAUDE.md` under "One article per model":

- a share is written as a percent in prose, tables and figure axes;
- a gap between a truth and an estimate is shown as the two numbers side by side;
- for a count, a gap is "percent of the truth", in those words;
- decimals stay only in code, its printed output and argument values, with one sentence that bridges them ("the code writes 60% as 0.6").

**Applied to the occupancy article:**

- the opening paragraph: finding first, the range as numbers, the checks' rates with what they add up to;
- the two results tables: "Truth" and "Average estimate" in place of "Bias";
- the first figure's axis, so its caption no longer explains "+0.1";
- the bullets under "Where does it break?" and the paragraph on "was it here?".

Every number stays computed from the bundle and held by its `stopifnot()`. `records.Rmd` is read against the rule; nothing in it is expected to change.

## To settle at this issue's gate

- **Precision.** Inside the range the gaps are under one percent (50.0% against 50.7%), so that table needs one decimal; the hard cases read well as whole percents.
- **Whether "bias" keeps a place**: defined once, since the methods literature uses the word, or dropped from the article.
- **The bar in the reader's words**: "within 2 of the truth, so 48% to 52% where the truth is 50%".

## Plan

- [ ] The rule in `CLAUDE.md`.
- [ ] The opening paragraph, the two tables, the figure and the bullets, with their guards.
- [ ] Word and line counts before and after, and the rendered page offered for review.

The pull request for #21, which edited the same article, merged on 2026-11-20, so this starts from `main` as it is.

Relates to #11, #12, #13, #14



## Errors Encountered

| Error | Resolution |
|-------|------------|

## Plan review (2026-11-20)

`review-plan.md` holds the 28 findings and each verdict. Folded in during Phase 2:
calibration shown as two shares (`mean` and `mean - calibration`, R/recovery.R
`states_summary()`), the "N in 100" and "1 in 20" shares, "0 or 1" as 0% / 100%,
records.Rmd's opening sentence, README.md's example sentence (same reader on the pkgdown
home page), a larger open circle under a smaller dot. Out of scope: `data-raw/recovery_tables.R`
and the tables in `research/recovery.md`, which are research documents, not articles.

## Word and line counts (rendered prose)

Method: `scratchpad/count.R` renders each article, drops `pre`, scripts and the reference
list, and counts words in headings, paragraphs (not those inside list items), list items,
table cells and captions. Run on a copy of `main`'s articles and on the branch's, with the
same installed package.

| article | words before | words after | source lines before | after |
|---|---|---|---|---|
| occupancy | 3,174 | 3,518 (+344, +11%) after code-check; 3,399 (+7%) before it | 703 | 792 |
| records | 836 | 849 | 245 | 245 |

The issue did not forecast a count. What set the floor: the bar is now explained with two
worked truths and a sentence on what the 2 is not (owner, at the gate), and every gap that
was one signed number is now two numbers. The opening is longer by the range written out
and the checks' three rates.

## Guards shown red by hand

`scratchpad/red.R` purls the article, applies one defect to the bundle after it is read, and
runs it. Each defect stopped the build at the intended guard; the unbroken bundle passed.

| defect | guard that fired |
|---|---|
| long_weak psi mean set to its truth | `round(100 * worst$mean, 1) != round(100 * worst$truth, 1)` |
| closure "any" flag share 1% | `flag("closure") > max(flag("small"), flag("rare"))` |
| long_weak p truth 16% | `ex_low == 0.15` |
| states' farthest mean set to its truth | `round(100 * far$mean, 1) > round(100 * far$truth, 1)` |
| calibration sign flipped | `round(100 * cal$mean, 1) > round(100 * cal_held, 1)` |
| small psi mean 50.1% | `round(100 * small_psi$mean) > round(100 * small_psi$truth)` |
| closure "ever used" truth 70% | `round(100 * clo_visit$mean) < round(100 * clo_used$truth)` |
| closure rows' means differ | `identical(closure_rows$mean[1], closure_rows$mean[2])` |
| low_p two true occupancies | `length(f$low_p$psi) == 1` |

records.Rmd's fortnight guard was tightened from `>` to the rounded `>` it prints; not shown red.
| small psi `bias_rest` set to 0 (round 1 fix) | `round(100 * (small_psi$truth + small_psi$bias_rest)) > round(100 * small_psi$truth)` |
| rare psi mean 12% (round 2 fix: circle margin) | `all(gap[psi$kind == "hard"] > 0.025)` |

The small-survey pair defect was changed to a mean of 46% (below the truth by more than the circle's
reach), since a mean of 50.1% is now caught first by the circle-margin guard.
| pcr_visits p mean 69.05% (round 3 fix: farthest at printed precision) | `all(printed_gap(std) <= printed_gap(worst) + 1e-09)` |

Round 3 removed the circle-margin guard with the caption claim it held ("a dot inside its
circle means right on average"); the caption now says the line's length is the gap, true by
construction. The bar-example defect (long_weak p truth 16%) now trips the farthest guard first.
| every hard psi bias made negative (round 4 fix: "most often high") | `sum(hard_psi$bias > 0) > sum(hard_psi$bias < 0)` |
| split "any" flag share 90% (round 5 fix) | `flag("split") == 1` |
| falling_p_by_pass states bias 1.9% (round 5 fix) | `far$design %in% in_table$design` |
