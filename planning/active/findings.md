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
