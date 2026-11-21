# Code-check round 7 of #45: the delta c5e04fd..79d9769 (vignettes/occupancy.Rmd)

## Checklist read

- `code-check-python.md` (read in full): no Python in the delta; nothing applies.
- `code-check-r.md` (by heading): "Moving prose into a code chunk hides it from tools that scan
  the document", "A duplicate knitr chunk label fails the build" (grep over the article: no
  duplicate), "ggplot2 legends and labels: a key for an unused factor level", "`[[` on a named
  ATOMIC vector with an absent key is an error" (`labels[[worst$design]]`), "`paste()` with a
  zero-length argument returns length ONE".
- `code-check-shell.md`, `code-check-spatial.md` (by heading): no index line names a tool or
  shape the delta uses.
- `code-check.md`: the prose of every H3 under `## Mechanisms` (evidence tables skimmed, not
  read), with weight on "A guard's scope, escape hatches, and remedies", "Restore the bug and
  prove the guard fires" and "One fact derived twice" ("Ask a rule engine for its compiled
  predicate rather than re-reading its input"); plus "An assertion that matches an interpolated
  value cannot see the claim around it" under Rules that stand alone.
- `vignettes/occupancy.Rmd` in full; the delta file; round 6's findings; the rule in
  `R/recovery-occupancy.R` (`recovery_rule_occupancy`, `plain()`) and `meets_rule()` in
  `tests/testthat/test-recovery-occupancy.R`; the bundle's `facts`, `rule`, `descriptions` and
  `flags`.
- Rendered the article from a detached worktree at 79d9769 (`rmarkdown::render`, OK, worktree
  removed, checkout untouched), stripped the HTML to text and looked at figure 1.

## Findings

**[medium]** vignettes/occupancy.Rmd:173-174 — Bullet 3 now names a set the article itself
says holds two surveys, and gives the rate of one. "They flag 28% of the fits where detection is
too low for the visits made" is, by bullet 1's own condition (a site holding the species shows it
at least 80% of the time), every survey that misses the detection condition. Since round 6's fix,
bullet 2 and the guard at 151 say that is both the low-detection survey (1 - 0.9^3 = 27%) and the
rare species (1 - 0.7^3 = 66%). The 28% is the low-detection survey alone (`flag("low_p")` =
0.2835); the rare species' fits are flagged 2% (0.016), and appear in the same sentence under a
different description. A reader who follows the conditions reads 28% as covering the rare species
too, which overstates by fourteen times how often its fits are flagged. The guard at 126 holds
only the number's range, not the set the words name. The same blur sits in the label "Low
detection, few visits" (figure 1, the hard table, the bullet heading at 724): the rare survey has
the same 3 visits and also too little detection for them, so the label no longer tells the two
apart by anything the article states. Fix: name the survey in bullet 3 by its own numbers or
label ("of the fits with detection of 10% on 3 visits", or "of the low-detection survey's fits"),
and consider a label that says "Very low detection" or gives the 10%.
**Rule:** writing.md, "Check that each guard covers the set its sentence names" / "State each
claim by the code's definition"; code-check.md, "A guard's scope, escape hatches, and remedies"
(a restatement's population checked against its source).
**Inside a round-6 fix?** yes: the sentence is from ee26b03, but the round-6 fix to bullet 2 is
what put the rare survey inside the set it names.

**[low]** vignettes/occupancy.Rmd:684 — The hard table's rare row still describes the survey only
by "occupancy 10%, 175 sites, 3 visits", leaving out the detection of 30% that bullet 2 now gives
as part of what sets it apart. It does not contradict bullet 2, but a reader checking the table
against the conditions sees one condition missed where the article now says two, while the
low-detection row next to it does give its detection. Fix: add ", detection %s" with
`pcts(f$rare$p)` to that row, as the low-detection row has.
**Rule:** writing.md, "State each claim by the code's definition"; code-check.md, "A guard's
scope, escape hatches, and remedies".
**Inside a round-6 fix?** yes (a consequence: the fix changed what the article says about the
rare survey; the row did not follow).

Checked and found sound:
- `missed()` against the code's rule. The test's `meets_rule()` takes per-site, per-visit `p`
  from the simulated truth, sets a missed visit's miss chance to 1, averages the at-least-once
  chance over sites, and holds `mean(psi)` to the range. `missed()` instead recycles `x$p` over
  `x$visits`, ignores missing visits, and tests `any(psi)` out of range. For the three designs it
  is applied to these agree: all three are `plain()` designs, which take a scalar `psi` and `p`
  (their `targets()` builds `truth = c(psi, p)`) and have no missing visits by construction. The
  results match the test's: small 83% (meets detection, misses sites), rare 66% (misses psi and
  detection), low_p 27% (misses detection). The one divergence that could matter, `any` against
  `mean` for a vector `psi`, fails toward a red build, not a silent pass. The guard checks the
  exact set each survey misses, so it would now catch rare being named by rarity alone.
- Bullets 2 and 3 enumerate all six hard designs once each (setequal guard at 150), and the
  three model-mismatch designs meet every condition (`missed()` of closure, falling_p and split is
  empty; the test's `breaks_assumption` says the same).
- No sentence left saying a survey misses "the" or "one" condition: 674 says "at least one", and
  the table caption's "miss a condition" reads as at least one. "range" survives only in code
  comments.
- Bullet 3's "2% of the small survey's and of the rare species'" (1.75%, 1.60%), "12%"
  (0.1175), "under 1%" (0.45%) and "every fit" (100%) match the bundle and are guarded.
- Figure 1 renders with the new legend labels unclipped at fig.width 6.
