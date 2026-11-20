# Code-check round 6 of #45: the delta c5e04fd..ee26b03 (vignettes/occupancy.Rmd)

## Checklist read

- `code-check-python.md` (read in full): no Python in the delta; nothing applies.
- `code-check-r.md` (by heading): "Moving prose into a code chunk hides it from tools that scan
  the document", "A duplicate knitr chunk label fails the build" (ran the grep: the only
  duplicate is `setup`, across two separate documents), "ggplot2 legends and labels: a key for
  an unused factor level" (figure 2 uses `scale_x_discrete(drop = FALSE)` and an empty `all 5`
  bar; the axis keeps the level, and the fill legend has no unused level), "A `for` loop that
  builds `aes()`", "`c(name = x)` keeps `x`'s own name".
- `code-check-shell.md`, `code-check-spatial.md` (by heading): no index line names a tool or
  shape the delta uses.
- `code-check.md`: the prose of every H3 under `## Mechanisms`, plus "An assertion that matches
  an interpolated value cannot see the claim around it".
- `vignettes/occupancy.Rmd` in full; CLAUDE.md "Numbers in an article".
- Rendered the article from a detached worktree at ee26b03 (`rmarkdown::render`, OK, no
  `(key?)`), stripped the HTML to text, and looked at figures 1 and 2. Read MacKenzie and Royle
  (2005) via pdftotext of the Zotero PDF; the scratchpad `mr2005.txt` was not present.

## Findings

**[medium]** vignettes/occupancy.Rmd:138-143 and 160, 667 — The rare species survey misses two
of the conditions, not the one the words give. Its facts are 175 sites, 3 visits, detection
30%, so a site holding the species shows it with chance 1 - 0.7^3 = 66%, under the 80%
condition; the package's own test agrees (`meets_rule("rare")` in
`tests/testthat/test-recovery-occupancy.R` returns `detected = FALSE`). The opening's second
bullet names it only as "a species at 10% of sites", the guard comment claims "the first three
outside the conditions by the one the words give", and the guard checks only
`f$rare$psi < rule[["psi_low"]]`, never that the rare survey meets the other two conditions. So
the sentence and guard cover "misses at least the rarity condition", while the words tell the
reader that rarity alone set it apart. The same reading carries into "Each row below is a survey
that misses one of the conditions". The small survey (20 sites; 50%; 83%) and the low-detection
survey (100 sites; 50%; 27%) each miss exactly one condition, so rare is the only exception.
Fix: either name what the rare survey misses (for example "a species at 10% of sites with 3
visits at 30% detection") or pick a rare design that meets the detection condition. Then make
the guard check that each of the three meets the two conditions the words do not give, so the
guard maps to the claim. Right now it would fail for rare, which is the point.
**Rule:** code-check.md, "A guard's scope, escape hatches, and remedies"
(a restatement's population is checked against its source), and "An assertion that matches an
interpolated value cannot see the claim around it" (check the population the sentence names,
not only the value).

**[low]** vignettes/occupancy.Rmd:109 — `worst$design %in% names(labels)` cannot fail. The setup
chunk holds `identical(names(labels), unique(s$design))`, and `worst` is a row of `std`, which
is a subset of `s`, so the membership is true by construction. What it means to guard, that the
label printed is a row of figure 1, is already covered by its neighbour
`worst$parameter == "psi"`: the figure draws every row whose parameter starts with `psi`. Drop
the clause, or replace it with one that could fail, such as
`labels[[worst$design]] %in% levels(droplevels(psi$survey))` once `psi` exists, or
`worst$design != "split"`.
**Rule:** code-check.md, "Restore the bug and prove the guard fires" ("ask what would have to
change for the predicate to be true... a guard whose two operands are derived from each other").

**[low]** vignettes/occupancy.Rmd:313-315 — Two of figure 2's three new guards cannot fail.
`sum(bars$n[bars$kind == "Detected"]) == n_seen` restates the construction (the Detected bars
are `table()` of `hits[seen]` over levels 1 to 5, so they sum to `length(hits[seen])`).
`sum(bars$n) == nrow(y)` and the `hits == 0` sum both follow from `n_seen + n_missed ==
n_occupied` and `!any(seen & !occupied)`, which `example-guards` already holds. The caption's
claims hold by construction, so nothing is wrong on the page. Only
`all(bars$n[bars$kind != "Detected"] > 0)` (orange and grey both drawn) can fail. Keep that one
and drop or label the others.
**Rule:** code-check.md, "Restore the bug and prove the guard fires" (same passage).

Checked and found sound:
- MacKenzie and Royle (2005) p. 1108 define p* as "the probability of detecting the species at
  least once at an occupied site". They write "While not presented here, generally the optimal
  surveying strategy requires ... (0.85 < p* < 0.95)". The article's "call this chance p\*, and
  the most efficient designs they found generally reach 85% to 95%" does not say more than that,
  and the 80% rule is no longer attributed to them.
- Figure 2 caption against the drawn marks: dark bars ("the bars count the sites..."), orange,
  grey, axis none to all 5. The `all 5` bar is empty (0 sites) and its level shows. The prose
  just before the figure ("At the other 12 it was present and all 5 visits missed it, as the
  figure below shows") matches the orange bar. No text left over from the old grid ("cells",
  "band", "rows") remains in the article.
- "the range" has no prose left (only code comments), and figure 1's legend and caption, the two
  table captions and the hard-section intro read consistently as "the conditions". The three
  model-mismatch surveys meet all three conditions (the test's `breaks_assumption`).
- "under 1%" (falling_p 0.45%) and "every fit" (split 100%) are guarded. The hard table prints
  falling_p as "0%", which does not contradict it.
- No share is written as a decimal or "N in M" outside code in the rendered text.
- The setequal guard on "the other surveys tried" covers the enumerated set.
