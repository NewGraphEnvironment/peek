# Code-check round 4 of #45

Reviewed at HEAD acbc66a, branch `45-write-shares-as-percent-in-the-articles`. Line numbers are
those of `vignettes/occupancy.Rmd` at acbc66a unless a row names another file.

## Checklist read

- `code-check-python.md`: read in full. Nothing in the diff is Python.
- `code-check-r.md`, read by heading. I read the sections whose index line names something
  this diff uses: "Moving prose into a code chunk hides it from tools that scan the document"
  (the figure caption is built in a chunk; it has no citation keys, and `cited_keys()` reads
  the source), "A duplicate knitr chunk label fails the build" (no label is duplicated),
  "`tolerance` in testthat is RELATIVE" (its published-precision recipe, used here as the
  yardstick for `printed_gap`) and "`sprintf("%g", x)`…" (looked at for `pct()`; it does not
  apply).
- `code-check-shell.md` and `code-check-spatial.md`: no heading names a tool, shape or
  pattern this diff uses.
- `code-check.md`: the prose of every H3 under `## Mechanisms`, without the evidence blocks.
  The ones that bear on this diff: "A proxy is not the property", "A guard's scope, escape
  hatches, and remedies" (terminate by enumeration), "Restore the bug and prove the guard
  fires", "A guard that fails toward pass" and "One fact derived twice".
- The rule the diff adds: `CLAUDE.md` lines 143-151, "Numbers in an article".

What I checked against: the installed bundle, whose md5 equals `inst/vignette-data/recovery_occupancy.rds`
(d94b87a7…); `R/recovery.R` lines 25-50 and 70-175 (`recovery_meets_bar()`, `recovery_run()`,
`states_survey()`, `states_summary()`); the header of `R/recovery-occupancy.R` (what makes a
design hard); and both articles rendered from a detached worktree at acbc66a.

**(c) Build.** I made a `git worktree add --detach` at HEAD under `/tmp`, rendered
`vignettes/occupancy.Rmd` and `vignettes/records.Rmd` there with `rmarkdown::render()`, and
removed the worktree afterwards. Both exited 0. Neither log contains an error or
`Execution halted`, so every `stopifnot()` passed. I read the rendered prose of the answer, the
figure 1 caption, the "was it here?" paragraph and the "Where does it break?" bullets, and
they print the values the guards hold: 50.7%/50.0%, 94% to 97%, 28%, 2%, 12%, 93.6%, 14.1%/12.5%,
14.1%/12.4%. The checkout was not written to except for this file.

**(a) The four changes, checked.**

1. **Answer, "on surveys that meet the model's assumptions" / "or where an assumption is
   broken".** There is a defect inside it: see findings 1 and 2.
2. **"In every kind of survey… 93.6% or more of a survey's sites, on average".** The number is
   right. `min(sts$coverage)` is 0.9360172 (drops), and its floor at one decimal prints 93.6%.
   "On average" matches `states_summary()`, which takes the mean over surveys of each survey's
   share covered. Two of the sentence's set words are wider than the code's: finding 3.
3. **Figure 1 caption, "The longer the line, the farther…".** This is held by construction:
   `geom_segment(x = truth, xend = mean)` at L187 draws a line whose length is |mean − truth|.
   Round 3 measured the marks: the ring sits about 2.3 points from its centre and the dot's
   radius is about 1.4. So a line shorter than about 3.7 points on the 0-100% axis is hidden
   under them. That covers every standard row and the rare-species row. The visible length is
   max(0, gap − 3.7), which still rises with the gap, so the sentence stays true. It no longer
   contradicts the legend or the "How close does it come?" range paragraph. One quantifier
   in the same caption ("for each kind of survey") is finding 4.
4. **`printed_gap` guard (L108-109).** I planted a defect: a standard row moved to print a
   0.8 gap while `worst` stays long_weak. The guard fires. `round(100 * x, 1)` and `pct(x, 1)`
   agree on every standard row's mean and truth (0 of 17 differ), so the guard reads what the
   page prints. Today the gap ties at 0.7 (covariates, high elevation: 73.8% where the truth
   is 73.1%), which the comment allows. Its set is `std`, which includes the by-pass rows the
   tables do not print at one decimal. That is a superset of what the reader can check, so the
   guard is stricter than the sentence. No defect.

## Findings

- **[bug]** vignettes/occupancy.Rmd:131-132 (with L227-231) — The answer now says "Inside the
  range tested, on surveys that meet the model's assumptions, the estimates are right on
  average and their intervals are honest." The article states the model's assumptions once,
  as a closed list: "The model makes three assumptions": closure, independence and no false
  positives (L227-231). Two hard designs meet the survey rule (`meets_rule`) **and** all three
  of those assumptions:
  - **`falling_p`**: no turnover, independent passes, no false positives. Its estimates average
    76% where the truth is 70% (`fall$bias` 0.057; the article's own bullet at L699-700).
  - **`split`**: same. Its occupancy has no truth to hold against, the `boundary_fitted` check
    flags 100% of fits, and the conditional-occupancy intervals are blank at 98.7% of sites
    (`b$states` coverage 0).

  The code calls them hard because each breaks an assumption the list never names. The header
  of `R/recovery-occupancy.R` says it outright for split ("breaks the assumption that occupancy
  changes smoothly with a covariate"). For falling_p the assumption is that detection is the
  same on every visit unless a covariate says how it changes, which the article states only in
  passing ("Fitted as if every pass had the same detection"). So by the article's own
  definitions the sentence is false for falling_p and does not hold for split, while its
  guards (L100-103, L108-109) cover `std` (kind standard) only. This is round 3's finding 1
  one axis over: round 3 used the survey rule as the reader's word for the set, and this round
  it is "the model's assumptions". The same gap sits under the figure legend ("an assumption
  broken"), the hard table's caption (L673) and the "Where does it break?" opening (L635), but
  those were on main. The fix lands in one place, the list. Add the assumption falling_p
  breaks, for example "- detection is the same on every visit to every site, unless covariates
  say how it differs, which is called **constant detection**". That also names what the
  goodness-of-fit table's heterogeneity rows break. Then either add split's ("occupancy changes
  gradually with each covariate, never from none to all at one value") and change "three" to
  the new count, or keep split out of the list and name it as an exception in the answer ("and
  where no covariate splits the sites into all and none"). An optional mechanical tie: a named
  vector in the setup chunk giving each hard design its reason (outside the rule, or which
  assumption), held by `stopifnot(setequal(names(why), hard$design))`, so a new hard design
  cannot arrive without a reason the prose names.
  - **Rule:** writing.md, "State each claim by the code's definition"; code-check.md, "A proxy
    is not the property"; code-check.md, "A guard's scope, escape hatches, and remedies" (the
    class recurs one axis over)
  - **Inside a round-3 fix?** yes (fix 1)

- **[minor]** vignettes/occupancy.Rmd:138-139 — "Outside the range, or where an assumption is
  broken, the estimate of occupancy runs high". The round-3 fix added "or where an assumption
  is broken", which puts both closure rows into the sentence's set. Figure 1 comes two lines
  later ("The figure below sets each kind of survey's average estimate of occupancy beside its
  truth"), and one of its red rows runs **low**: closure held against use, a dot at 77% left of
  its circle at 84%. The closure bullet (L693-697) says the estimate is "neither of the two
  things it might be read as". Round 3 flagged this ("keep to the truths the table uses or say
  so"), and acbc66a did neither. The guards behind "runs high" are L116 and L616-617, against
  the truth at a visit only, which is the hard table's truth by its caption (L674-675). Fix:
  "…the estimate of occupancy is off, and most often high", or "runs high against the truths in
  the table below". Hold it with a guard over the red figure rows (for example, every hard
  `psi` row prints apart from its truth at whole percents, and only the closure-against-use row
  runs low).
  - **Rule:** writing.md, "Check that each guard covers the set its sentence names";
    code-check.md, "A proxy is not the property"
  - **Inside a round-3 fix?** yes (fix 1)

- **[nit]** vignettes/occupancy.Rmd:576-577 — "In every kind of survey, its interval holds that
  value at 93.6% or more of a survey's sites, on average." The floor, its precision and "on
  average" are right (see (a) 2). Two set words are wider than the code's:
  - "**every kind of survey**" stands as a bare universal. The code's set is the standard kinds
    (`sts`, L553). The hard kinds go down to 0.1% (closure), 0% (split) and 67% (low detection).
    The paragraph's opening "these surveys" scopes it, but the new sentence opens a fresh
    universal without it.
  - "**a survey's sites**": the code counts only sites with no detection (`states_survey()`
    drops detected rows). A detected site's state is known, and its interval is blanked, so it
    would count as not covered.

  Fix: "In each of these kinds of survey, its interval holds that value at 93.6% or more of a
  survey's sites with no detection, on average."
  - **Rule:** writing.md, "State each claim by the code's definition"
  - **Inside a round-3 fix?** yes (fix 2)

- **[nit]** vignettes/occupancy.Rmd:174 — The caption the branch rewrote opens "The estimate of
  occupancy beside the truth, for each kind of survey". The figure has no row for split, and
  L149 asserts that split is the only kind missing. The caption never says so; the split bullet
  (L712-713) says it is missing from "the table above" only. Main's answer sentence carried
  the same quantifier ("for each kind of survey tried"), so the answer's L142-143 is out of
  scope, but the caption's wording is new. Fix: add to the caption "A covariate that splits the
  sites has no row: there is no single occupancy to hold against a truth", or make L712 read
  "not in the figure or the table above".
  - **Rule:** writing.md, "State each claim by the code's definition"
  - **Inside a round-3 fix?** no (fix 3 left this sentence of the caption alone)

## Enumeration

Every quantified or comparative claim in prose, captions and tables the branch changed, at
acbc66a. Verdicts: **held** (a guard covers the sentence's set at its printed precision),
**held by construction** (the value is computed into the sentence, or drawn by the code the
sentence describes), **out of scope** (text unchanged by the branch, or only its unit
reworded, with the percent rule met), or **not held** (a finding above). Rows marked † were
added this round.

| line | claim | set or number it names | guard | verdict |
|---|---|---|---|---|
| 131-132 † | "Inside the range tested, on surveys that meet the model's assumptions, the estimates are right on average and their intervals are honest" | rule ∩ the three listed assumptions: std **plus** falling_p and split | L100-103, L108-109 over `std` | **not held** (finding 1) |
| 132-134 | at least 60 sites, 30% to 70%, at least 80% | `b$rule` | read from the bundle; L80 names | held by construction |
| 134-137 | "the farthest any average estimate lands from its truth is 50.7% where the truth is 50.0%" | max \|bias\| over `std`: long_weak psi | L97, L101-102 (apart at 1 dp), L108-109 (no row prints a wider gap; ties at 0.7; plant fires) | held for `std` (inherits row 1's set) |
| 137-138 | "built to hold the truth in 95%… holds it in 94% to 97%" | min and max coverage over `std`: 0.942, 0.966 | L101-102; rounded to nearest (accepted) | held for `std` (inherits row 1's set) |
| 138-139 † | "Outside the range, or where an assumption is broken, the estimate of occupancy runs high" | low_p, small, rare, closure (both truths), falling_p | L116 (low_p, small, rare), L616-617 (closure at a visit, falling_p) | **not held** for closure against use, a red figure row at 77% against 84% (finding 2) |
| 139 | "the checks catch only some of it" | flag shares under 100% | L117-120 | held |
| 139-140 | "28% of fits fail a check where detection is too low" | `flag("low_p")` 0.2835 | L117 | held |
| 140-141 | "2% for a small survey or a rare species" | 0.0175 and 0.016 | L118 (equal at whole percent) | held |
| 141 | "12% for a species that moves between visits" | `flag("closure")` 0.1175 | L118-119, L616 | held (closure is now inside the sentence's set via "assumption broken") |
| 141-142 | "a fit that passes every check run can still run high" | small and rare, fits with no failed check | L125-128 | held |
| 142-143 | "The figure below sets each kind of survey's average estimate … beside its truth" | every kind but split | L149 | out of scope (main: "for each kind of survey tried") |
| 174 † | caption: "for each kind of survey" | every kind but split | L149, unstated | **not held** (finding 4) |
| 174-175 | open circle the truth, filled dot the average over 2,000, line joins them | construction | L158-163, L187-195 | held by construction |
| 176 † | "The longer the line, the farther the estimates land from the truth on average" | segment length \|mean − truth\| | `geom_segment` L187 | held by construction (visible length max(0, gap − ~3.7 pt) rises with the gap) |
| 176-178 | three covariate rows from the top: −1, 0, +1 SD | `cov_rows` order and y | L170 | held |
| 178-180 | two closure rows from the top: at a visit, then use | `closure_rows` order and y | L168-169 | held |
| 181-183 | blue inside the range with assumptions met; red outside or broken | `kind` | L156 | held by construction (the word "assumption" shares finding 1's list) |
| 196/198 | axis "Occupancy", 0% to 100% | | L167 (truth and mean inside 0-1) | held |
| 243-245 | "60% chance … 30% chance"; "The code writes a share as a decimal, 60% as 0.6" | sim arguments | L263 | held |
| 267 | "A 60% chance for each site put the species at n of the 100" | `n_occupied` | L262 | held |
| 331-332 | estimate "well above" the share of sites with a detection | 54% against 45% | L322 (`> seen + 0.05`) | held |
| 332 | "its interval holds the 60%" | 40.9% to 66.0% | L321 | held |
| 332-333 | "It is still below 60%" | 54% | L322 `< 0.6` at full precision | held (accepted) |
| 334 | "interval for detection holds the true 30%" | | L321 | held |
| 343-344, 366, 402, 715 | "stuck at 0% or 100%", "occupancy of 100%" | unit reworded only | | out of scope |
| 355/359 | "The nine checks", "All nine pass here" | | L323 | out of scope (unchanged), held |
| 359-361 | "surveys that pass every check run on them and still run high" | small and rare, fits with no failed check | L125-128 | held |
| 431 | "A site with a detection has a probability of 100%" | | L414 | held |
| 431-433 | "every site less likely…; n of them still have more than a 10% chance" | `empty$estimate > 0.1` | L416-417 | held |
| 449 | probability axis in percent | | | held by construction |
| 460-464 | bias bullet: truth 40%, average 45%, "leans high"; "The tables below put the truth and the average estimate side by side" | a hypothetical; both tables | both tables carry both columns | held |
| 465-467 | coverage near 95%, well below and well above | | | out of scope (unchanged) |
| 486-488 | misses 70%, "all five miss about 17%", "so 83%" | 0.7^5 = 0.168 | L472 | held |
| 490 | "each is held to two bars" | `recovery_meets_bar()` has two conditions | R/recovery.R:31 | held |
| 490-492 | "no more than 2 above or 2 below the truth" | `abs(bias) <= 0.02` | L474-475; R/recovery.R:31 | held |
| 492-494 | "50% … from 48% to 52%; 15%, from 13% to 17%" | camera_weeks psi and long_weak p truths | L477-479 | held |
| 494-495 | "not 2% of the truth, which would be a narrower bar" | true for any truth below 100% | L167; p truths below 1 | held |
| 496 | "coverage must be at least 90%" | `b$bar` | read | held by construction |
| 535-538 caption | each simulated 2,000 times | | L29 | held |
| 546 | "Every row meets the bar, and none of the fits … came back with a failed check" | `in_table` | L543 | held (unchanged) |
| 547-549 | "eight of the checks … the two more" | `n_run`, `n_extra` | L61-66 | held (unchanged) |
| 573 | "held to the same bar on these surveys" | standard states | L566 | held |
| 573-576 | "close… at its farthest, 14.1% where the true values give 12.5%" | max \|bias\| over standard states: long_weak | L561, L566, L569 | held |
| 576-577 † | "In every kind of survey, its interval holds that value at 93.6% or more of a survey's sites, on average" | min over standard kinds of the mean over surveys of the share of no-detection sites covered (0.9360172), floored at 1 dp | L554-557, L566 | number and "on average" held by construction; "every kind" and "a survey's sites" **not held** as worded (finding 3) |
| 577-578 | "sites hold the species about as often as the probabilities say" | \|calibration\| ≤ bar | L566 | held |
| 578-579 | "At their farthest, sites given 14.1% held the species 12.4% of the time" | `cal`, `cal_held` | L562-563, L567, L569 | held |
| 635-636 | "outside the range, or one that breaks an assumption"; "last row … fitted correctly" | | | out of scope (unchanged; its "assumption" shares finding 1's list) |
| 641-652 table | detection 10%; occupancy 10%; 30% redraw chance; (60%, 40%, 20%) | `f$...` | read from facts; L665 | held by construction |
| 646-649 table | "before each visit after the first, each site has a 30% chance of being drawn again as holding the species or not" | `pk_sim_occupancy()` L90-94 | read from facts | held |
| 655-656 table | Truth and Average estimate, whole percent | | computed | held by construction |
| 659 table | "Fits with a failed check" 0% for falling_p (0.45%) and by pass (0.05%) | | | out of scope (column and its precision unchanged) |
| 673-677 caption | "Truth, average estimate and coverage are for occupancy"; "every one but goodness of fit" | | L62 (`not_run == "gof"`) | held |
| 682-683 | "In 28% … every site is occupied, and the boundary check flags it" | | | out of scope (unchanged) |
| 684-685 | "most of why coverage is 64%; … with no failed check it is 88%" | | L618 | held (unchanged) |
| 685-687 | "fits with no failed check are off the other way: … 47% where the truth is 50%" | `low_rest` | L615, L625-628 | held |
| 688-690 | "runs high: 54% where 50%…; 13% where 10%" | | L628-629 | held |
| 691 | "98% or more of the fits pass every check run" | floor of 1 − max(any flag) | floored in place | held by construction |
| 691-692 | "intervals are wide, … still hold the truth" | | L617 | held (unchanged) |
| 693-697 | "neither of the two…: average 77%, at a visit 50%, use 84%" | | L630-631 | held |
| 697-698 | "12% of these fits fail one of the checks run" | | L118 | held |
| 699-700 | "runs high: 76% where the truth is 70%"; "it meets the bar" | | L617, L629 | held |
| 703-713 | split bullet | | L664-667 | out of scope (unchanged; see finding 4 for "the table above") |
| 717 | "in 5% of the surveys with many visits and weak detection" | | L614 | out of scope (unchanged), held |
| 720-722 | "nearly always fails", "often passes", "still fails about 5% of surveys, which is how the check is set" | g_strong, g_differs, g_holds | L619, L736 | held at "about" |
| 753-755 caption | "half … 95% and half 5%; moderately 60% and 10%" | `split_p()` from the bundle | L601 | held by construction |
| records.Rmd:79-81 | 60 sites, 8 weeks, "60% chance … 30% chance" | `truth` list | read | held by construction |
| records.Rmd:191 | "which writes a share as a decimal, 60% as 0.6" | the bridge sentence | | held |
| records.Rmd:224-226 | "detection probability of X% where it was Y%: a fortnight is more likely to detect deer than a week" | est14 p against est p | records.Rmd:221 (at whole percent) | held |
| README.md:30-32 | "60% … 30% of the time, so fewer than half the sites show a detection" | static output 0.45 | none (static README) | held; claim unchanged |

Rows still open: L131-132 (finding 1), L138-139 (finding 2), L174 (finding 4) and L576-577
(finding 3). All four are the round-3 mechanism: a set word in the reader's language ("the
model's assumptions", "an assumption broken", "each kind", "every kind", "a survey's sites")
that is wider than the code's variable. The one with weight is finding 1, because the word
there is defined in the article itself as a list that leaves out two of the code's reasons for
calling a design hard.
