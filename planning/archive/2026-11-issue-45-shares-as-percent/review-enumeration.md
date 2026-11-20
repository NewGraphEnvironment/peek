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
