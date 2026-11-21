# Terminal enumeration for #45's code-check (after round 5)

Mechanism (rounds 3-5): a sentence names its set in the reader's words, a guard tests the code's
variable, and nothing maps one to the other.

Set: every sentence, caption, legend label and table caption in the rendered occupancy article
that names the inside/outside set or the model distinction. Round 5 listed 29
(`review-round5.md`, `## Enumeration`): 25 mapped exactly to `kind == "standard"` / `"hard"` or
were true of their own members. The four that did not were fixed in the commit after round 5, each
with a guard on the set its words name, each shown red by hand (`scratchpad/red.R`):

| row | words | maps to | guard (shown red) |
|---|---|---|---|
| answer, outside sentence | "the estimate of occupancy, where there is one, is off, most often high ... only some" | `hard_psi` (red occupancy rows); split the one red survey without one, flagged in every fit | `identical(setdiff(unique(hard$design), unique(hard_psi$design)), "split")`, `flag("split") == 1` (split_exception) |
| table 3 caption | "... and in the last row the same surveys fitted with one that does" | `hard_tab` rows, `fixed` last | row order is the table's construction |
| figure 1 caption | "occupancy there is 0% or 100% at every site, so there is no estimate of it" | split's design (`f$split$elev_above == 0`), its targets hold only `p` | `identical(setdiff(names(labels), unique(psi$design)), "split")`, `f$split$elev_above == 0` |
| states paragraph | "these surveys", "each of these kinds of survey" | `in_table` (table 2) | `far$design %in% in_table$design`, `cal$design %in% in_table$design`, min-coverage design `%in% in_table$design` (these_surveys) |

All 29 rows now map. The loop ends on this enumeration.

## After rounds 9 and 10 (percentage points)

The set: every place the rendered occupancy article uses "percentage point" or "of the truth".
Three, each mapped:

| line (rendered text) | words | held by |
|---|---|---|
| bar paragraph | "within 2 percentage points of the truth ... 48% to 52% ... 13% to 17%" | bounds computed from `b$bar[["bias"]]` and the table's truths; `bar_pts` whole |
| bar paragraph | "not 2% of the truth, which at 50% would be 49% to 51%" | computed from `ex_wide * (1 ± bar)` |
| "was it here?" paragraph | "within 2 percentage points as the estimates above are" | `abs(far$bias) <= b$bar[["bias"]]`, which implies the one-decimal print |

The CLAUDE.md rule (lines 143-154) names this as the only place a share's gap meets "% of the
truth" (round 10 read it end to end). The coverage claim beside it, "about as often as it claims",
is held to 2.5 points of `formals(pk_fit_occupancy)$level`, the level no recovery design overrides.
The loop ends on this enumeration.
