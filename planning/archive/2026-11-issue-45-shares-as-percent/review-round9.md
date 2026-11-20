# Code-check round 9 of #45 (a1bb2cc, delta 20ef314..HEAD)

## Checklist read

- code-check-python.md: read in full (nothing in it applies to an Rmd or CLAUDE.md diff).
- code-check.md, `## Mechanisms`: the prose of all fourteen H3s read, with the evidence tables
  stripped. The ones the diff touches: "A guard that fails toward pass", "A proxy is not the
  property" (a sentence about a figure is a claim about its criterion), "A guard's scope, escape
  hatches, and remedies" (compression both ways, a sentence's quantifier), "Restore the bug and
  prove the guard fires", "One fact derived twice" (guard the printed value).
- code-check.md, standalone: "An assertion that matches an interpolated value cannot see the claim
  around it" (read in full).
- code-check-r.md, by heading: "`tolerance` in testthat is RELATIVE" (compare at the published
  precision), "Moving prose into a code chunk hides it from tools that scan the document" (index
  line). code-check-shell.md and code-check-spatial.md: no heading names a tool or shape in this
  diff.
- vignettes/occupancy.Rmd read in full at a1bb2cc. Rendered from a detached worktree of HEAD
  (removed afterwards); the rendered text was checked for the new sentences, for "percentage
  points" before its definition, and for decimal shares outside code.

Measured from the render and the bundle:
- Bar paragraph: "within 2 percentage points ... 50% it must fall from 48% to 52%, and where it is
  15%, from 13% to 17%. That is not 2% of the truth, which at 50% would be 49% to 51%." Arithmetic
  is computed (`ex_wide * (1 -/+ bias)`) and right.
- "Was it here?": far = long_weak, mean 14.1%, truth 12.5% (gap 1.6 points); coverage floor 93.6%
  (the six kinds run 93.6% to 96.7%); cal = long_weak, same row as far, 14.1% held 12.4%.
  `sts` has one row per design and `bias == mean - truth` exactly.
- "three things should hold" is followed by three sentences, one per check. Correct.
- "percentage points" first appears at line 530, the definition. The opening, captions and
  hard-section bullets do not use it, and none says "2 above or below". No decimal share
  outside code, its output, or the sanctioned "60% as 0.6".
- `identical(far$design, cal$design)` holds today and does carry "in the same survey".

## Findings

**[low]** CLAUDE.md:146 — The new sentence "A gap between two shares is in **percentage points**"
covers the case the sentence before it rules out: a truth and an estimate are two shares, and
the line before says that gap is "shown as the two numbers side by side ... never as a signed
difference". The text it replaced was scoped to "a bar on that gap". The article does the scoped
thing (a bound in points, the gaps as side-by-side pairs). But a later model's article written
from this rule could fairly print "the estimates land 1.6 percentage points above the truth".
Fix: scope the sentence to the bar or bound, e.g. "A bar on that gap is in **percentage
points** ...".
**Rule:** code-check.md, "A guard's scope, escape hatches, and remedies" (compression runs both
ways: a sentence that widened its population is unsupported until checked against its source).

**[low]** CLAUDE.md:148-150 — The paragraph now requires "one sentence that this is not 2% of the
truth" and, two lines later, says "Never '% of the truth' for a share". The article does both
(occupancy.Rmd:534, "That is not 2% of the truth"). The intent, never *express* a share's gap
as a percent of the truth, is clear on a careful read, but the rule as written forbids the
sentence it requires. Fix: carve out the required contrast, e.g. "Never '% of the truth' for
a share, except in that one contrasting sentence".
**Rule:** none (internal contradiction in an instruction file).

**[low]** vignettes/occupancy.Rmd:622 (guard at 611) — "within 2 percentage points as the
estimates above are" is a new claim about the printed pair (14.1% beside 12.5%). It is held
only by `abs(far$bias) <= b$bar[["bias"]]`, at full precision. A bias of up to 0.02 can still
print as a 2.1-point gap at one decimal (for example 0.14151 beside 0.12149 prints 14.2% and
12.1%), and the guard would pass it. Today's margin is wide (1.6 points). The opening's
matching claim is held at printed precision by `printed_gap()`. Fix: add
`abs(round(100 * far$mean, 1) - round(100 * far$truth, 1)) <= bar_pts` beside the existing
check.
**Rule:** code-check.md, "One fact derived twice" (a published number has two derivations, the
value and its printed form: guard on the printed value); code-check-r.md, "`tolerance` in
testthat is RELATIVE" (compare at the published precision).

**[low]** vignettes/occupancy.Rmd:623 (guard at 611) — "Its interval should hold that value about
as often as it claims" is a two-sided claim tied to the intervals' stated level (95%). The only
guard is `sts_cover >= b$bar[["coverage"]]`, one-sided at 90%. A kind covering 99.9% (which
the article's own Coverage bullet calls "wider than they need to be") or one at 90.0% would
still render this sentence. The values support it today (93.6% to 96.7%). Fix: either weaken
the words to what the guard holds ("at least as often as the bar asks"), or add an upper bound
and a nearness-to-95% check on `range(sts$coverage)`.
**Rule:** code-check.md, "A proxy is not the property" (a sentence describing a result is a
claim about the criterion; the guard must hold what the sentence says, not an adjacent bar).

Checked and not a finding: the relative-example arithmetic; three checks for "three things";
no use of "percentage points" before its definition; no leftover "2 above or below"; no decimal
share in prose, captions or tables; the opening, figure captions and hard bullets do not
contradict the definition; `identical(far$design, cal$design)` matches "in the same survey".
