# Code-check round 2, #45: shares as percents in the articles

## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`, by heading. Read 7: "Moving prose into a code chunk hides it from tools that scan the document"; "A duplicate knitr chunk label fails the build, and reading the diff will not find it"; "ggplot2 legends and labels: a key for an unused factor level, and ggrepel labels that must avoid each other"; "`$` on a list partial-matches, so a longer sibling key answers for a missing one"; "`kable()` with no `format` writes a pipe table, and `kable_styling()` rebuilds it without `table.attr`"; "`strsplit()` drops a trailing empty field, so a trailing separator vanishes"; "Verify a float-formatting fix in its consumer, not through `as.numeric()`". Not read: 119.
- `code-check-shell.md`, by heading: read 0, not read 72. The diff has no shell code.
- `code-check-spatial.md`, by heading: read 0, not read 94. The diff has no spatial code.
- `code-check.md`, by heading: the prose of all 14 H3s under `## Mechanisms` (table rows and evidence skipped), plus "An assertion that matches an interpolated value cannot see the claim around it". Not read: 23 of the stand-alone and security/spreadsheet headings.
- soul `conventions/writing.md`: "State each claim by the code's definition", "Check that each guard covers the set its sentence names", "A caption names every mark the figure draws", "A sentence beside a table says what it shows, never what it holds", "Define, read and cite every statistic you name".

## What I checked

- Knitted both articles from a scratch copy against the installed package, at HEAD 8c09d05 (after the round-1 fixes). Both render. No chunk labels are duplicated.
- Pulled every number the prose prints from the bundle and checked it against the rendered text.
- Stripped the rendered HTML down to its prose, tables and captions, with `<pre>` blocks removed, and scanned it for decimals. The only ones left are the two bridge sentences ("60% as 0.6"), the `unmarked` version and DOIs. There is no "N in M", no "percentage points" and no Bias column or axis.
- Rendered figure 1 and inspected it. The caption names the circle, the dot, the joining line and the blue and red colours. The two closure rows run in the order the caption gives (visit share above, use share below). Covariate order matches. Every point is inside the 0% to 100% limits, so none is dropped.
- Round-1 fixes:
  - The closure row's wording matches `pk_sim_occupancy()` (redrawn with `turnover`, then drawn as `rbinom(psi)`).
  - Figure 1's caption names the line.
  - `ex_low - bar > 0` can fail.
  - records.Rmd's bridge sentence comes before the first decimal a reader sees.
  - The "can still run high" guard holds at whole percents: small 53% against 50%, rare 12% against 10%. Its set is a problem, though; see finding 1.

## Findings

- **[severity: bug]** vignettes/occupancy.Rmd:136-137, and the guard at 117-123. The answer says "So a fit that passes every check can still run high". Line 355 says the same ("surveys that pass every check and still run high"), and the guard comment claims to cover both lines. The guard reads `bias_rest`, which `recovery_run()` takes over fits with no failed check among the checks those fits run. Goodness of fit is never run in recovery (`not_run == "gof"`). The article defines checks at line 91 as "tests the package runs on every fit", which includes goodness of fit, and the answer never says it was left out. So the sentence names nine checks and the guard covers eight. The claim is probably true, since goodness of fit rejects only about 4% when the model holds, but nothing measures it. The bullet at line 683 already says it correctly: "pass every check run". Use the same words, "passes every check these fits run" or "every check run", in both sentences.
  - **Rule:** none. writing.md "Check that each guard covers the set its sentence names" is the closest.
  - **Inside a round-1 fix?** yes. The guard was added in 8c09d05, and the sentence it guards came with that fix.

- **[severity: bug]** vignettes/occupancy.Rmd:568. "Its interval holds that value at `r pct(sts_cover)` of a survey's sites or more" prints "94% ... or more". But `sts_cover` is 0.936 (`drops`), so the lowest value is below the 94% the sentence promises. The only guard is `sts_cover >= b$bar[["coverage"]]` (0.90), which does not hold the printed number. The fix is to print the minimum without rounding it up (`pct(floor(100 * sts_cover) / 100)`, or one decimal, "93.6%"), or to drop "or more". Either way, guard the printed value. The wording predates this branch, but this paragraph was rewritten in the branch.
  - **Rule:** code-check.md "One fact derived twice" (its last paragraph: "guard on the printed value (`round(x, dp) > cut`)").
  - **Inside a round-1 fix?** no.

- **[severity: fragile]** vignettes/occupancy.Rmd:677-679. "The fits the check does not flag" names the `boundary` check from the sentence before. The number after it is `low$truth + low$bias_rest`, and `bias_rest` is over fits with no failed check of any kind: 1,433 fits. Fits the boundary check alone does not flag number 1,437, since four also fail `optimiser`. The printed 47% does not move, but the sentence names a different set from the one the code computes. The sentence just before it already uses the code's set ("among the fits with no failed check"). Write it the same way: "The fits with no failed check are off the other way". The wording predates this branch, and the branch rewrote the number at the end of the sentence.
  - **Rule:** none. writing.md "State each claim by the code's definition" is the closest.
  - **Inside a round-1 fix?** no.

- **[severity: fragile]** vignettes/occupancy.Rmd:171 (figure 1 caption). "A dot inside its circle means the estimates are right on average" has no guard. What makes it true is the marker sizes (`size` 4 against 1.8) at this figure's width and height. At the rendered size the circle's radius is about 2.3 points on the x scale, a little wider than the 2-point bar. Today it holds by margin. The farthest blue row is 0.7 points off (long_weak) and the nearest red row is 3.0 points off (rare, whose dot sits just outside its circle). A hard design that lands 2.0 to 2.3 points off would draw inside its circle while missing the bar, and the build would pass. Hold the margin: for example, `stopifnot(max(abs(std psi bias)) < 0.01, min(abs(hard psi bias)) > 0.025)`. Or reword the sentence so it does not tie "inside" to the bar.
  - **Rule:** code-check.md "A proxy is not the property" ("a sentence describing a figure is a claim about the criterion the figure only stands in for").
  - **Inside a round-1 fix?** no. The caption changed in round 1 only to name the line.

/Users/airvine/Projects/repo/peek/planning/active/review-round2.md
