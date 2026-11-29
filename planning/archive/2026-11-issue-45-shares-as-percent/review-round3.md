# Code-check round 3 of #45

Reviewed at HEAD d2010d5, branch `45-write-shares-as-percent-in-the-articles`.

## Checklist read

- `code-check-python.md`: read in full. Nothing in the diff is Python.
- `code-check-r.md`, read by heading. The sections whose index line names something this diff
  uses: "Moving prose into a code chunk hides it from tools that scan the document" (the
  caption is built in a chunk), "A duplicate knitr chunk label fails the build" (`fig-bias` was
  renamed to `fig-estimates`; no label is duplicated and nothing outside `planning/` refers to
  the old one), "`tolerance` in testthat is RELATIVE" (none used), "`sprintf("%g", x)`…" and
  "`as.integer("NaN")`…" (looked at for the `pct()` formatter; neither applies),
  "Under `R CMD check`, tests run from a temp dir against the INSTALLED package" and
  `r-packages.md`'s "Install the branch before building an article whose bundle changed"
  (the article reads the bundle through `system.file()`).
- `code-check-shell.md` and `code-check-spatial.md`: no heading names a tool, shape or
  pattern this diff uses.
- `code-check.md`: the prose of every H3 under `## Mechanisms`. I read "A guard that fails
  toward pass", "A proxy is not the property", "Verification that reads its own output",
  "A guard's scope, escape hatches, and remedies", "Restore the bug and prove the guard fires"
  and "One fact derived twice" closely, and skimmed the other eight.
- The conventions repo `conventions/writing.md`: "State each claim by the code's definition" and "Check that
  each guard covers the set its sentence names".

What I checked against: the bundle (`inst/vignette-data/recovery_occupancy.rds`, read with
Rscript), `R/recovery.R` (`recovery_meets_bar()`, `recovery_run()`, `states_survey()`,
`states_summary()`), `R/recovery-occupancy.R` (`recovery_rule_occupancy` and its header),
`tests/testthat/test-recovery-occupancy.R:31-62` (which designs meet the rule),
`R/pk_sim_occupancy.R:90-94` (turnover), the worked example refitted with seed 1, and figure 1
drawn at 6 x 5.8 in from a purled copy in the scratchpad, to measure its panel and markers.

## Findings

- **[severity: bug]** vignettes/occupancy.Rmd:127-138 — The opening defines "the range" as
  the survey rule alone (at least 60 sites, a species at 30% to 70% of them, visits that show it
  at least 80% of the time), then says that inside it the estimates are right on average. The
  numbers that follow ("There… the farthest… 50.7% where the truth is 50.0%", "94% to 97%") are
  guarded over `std`, which holds only the designs with `kind == "standard"`: inside the rule
  **and** fitted with a model whose assumptions they meet. By the code's own definition three
  hard designs are inside the range: `closure`, `falling_p` and `split`. That is
  `recovery_rule_occupancy`, the header of `R/recovery-occupancy.R`, and
  `test-recovery-occupancy.R:53-61`, which expects `all(meets_rule(...))` for
  `c("closure", "falling_p", "split")`. In the bundle, `closure` averages 77% where its truth is
  50%, `falling_p` averages 76% where its truth is 70%, and `split` has no occupancy that holds.
  So the sentence as written is false for three of its members. The paragraph then contradicts
  its own definition. "Outside the range the estimate of occupancy runs high, and the checks
  catch only some of it: … and 12% for a species that moves between visits" puts `closure`
  outside the range two sentences after a definition that puts it inside. The figure's legend
  and caption have it right ("inside the range tested, fitted with a model whose assumptions they
  meet"; "outside it, or an assumption broken"). The answer paragraph does not. This was already
  on main ("On simulated surveys of at least 60 sites…"), but the branch rewrote the paragraph and
  made the range explicit, and the paragraph now governs both of its guards. A fix needs both
  sentences. For example: "Inside the range tested, where the survey meets the model's
  assumptions, …", and "Outside the range, or where an assumption is broken, the estimate of
  occupancy runs high". The second form is held for `low_p`, `small`, `rare`, `falling_p` and
  `closure` against occupancy at a visit (guards at L112, L617-618). It is not held for
  `closure` against use (77% where use is 84%) or for `split`, which has no occupancy row, so
  the wording should keep to the truths the table uses or say so.
  - **Rule:** writing.md, "State each claim by the code's definition"; code-check.md, "A proxy
    is not the property"
  - **Inside a round-1 or round-2 fix?** no. It is the same mechanism R1 and R2 named: the
    sentence's set is not the guard's set.

- **[severity: fragile]** vignettes/occupancy.Rmd:577-578 — "Its interval holds that value at
  93.6% of a survey's sites or more" reads as a floor for each simulated survey: in any one
  survey, at least 93.6% of its sites with no detection are covered. The code computes something
  else. `states_survey()` gives each survey's share covered, and `states_summary()` takes
  `coverage = mean(u$covered)`, the **mean over 2,000 surveys** of that share
  (`R/recovery.R:156,170`). The chunk then takes the minimum over the five standard designs and
  floors it (L556-558). Individual surveys, particularly those with only a few sites without a
  detection, fall well below 93.6%, so the per-survey reading is false. R2 added the comment
  "rounded down at one decimal, so no survey sits below it". It uses "survey" for a kind of
  survey (a design), while the sentence uses it for one simulated survey. The floor is correct
  for designs only. Suggested wording: "on average over a survey's sites, its interval holds
  that value 93.6% of the time or more, in every kind of survey". The comment's "no survey"
  should become "no kind of survey".
  - **Rule:** writing.md, "State each claim by the code's definition"; code-check.md, "A guard's
    scope, escape hatches, and remedies" (a guard that reads a coarser grain than its property)
  - **Inside a round-1 or round-2 fix?** yes, partly. The R2 floor fix reworked this sentence's
    number and wrote the comment. The "of a survey's sites" wording is older.

- **[severity: fragile]** vignettes/occupancy.Rmd:169-174 — The R2 guard for "a dot inside
  its circle means the estimates are right on average" tests the dot's **centre** against the
  circle. At this width the marks have size. Measured from the built figure (6 x 5.8 in): the
  panel is 96.8 mm for 110 axis points, so 0.88 mm a point. The circle (shape 1, size 4,
  stroke 1.1) has its ring about 2.0 points from its centre, with the ring itself spanning about
  1.7 to 2.3. The dot (shape 16, size 1.8) has a radius of about 1.1 points, about 1.4 with its
  border. So the thresholds allow states the caption would misdescribe. A standard row at
  `gap < 0.01` (1.0 point) can put its dot through the ring (1.0 + 1.4 > 2.3). A hard row at
  `gap > 0.025` (2.5 points) can leave most of its dot overlapping the ring. On today's data the
  rare species' gap is 3.03 points, so its dot overlaps the ring (it spans 1.6 to 4.4 points from
  the centre). In the rendered PNG that dot visibly abuts its circle, and the many-visits and
  high-elevation dots (0.72 and 0.69) touch their rings from inside. The figure still reads
  correctly, so this is not a wrong figure today. But the guard's comment ("every row outside
  it well beyond") overstates the margin, and the guard would pass a figure that says the
  opposite of the table. The guard should take both radii into account (hard gap > ring +
  dot, about 3.7 points at these sizes; standard gap < ring - dot), or the markers should change
  size so that today's 0.72 and 3.03 clear those bounds.
  - **Rule:** writing.md, "Check that each guard covers the set its sentence names" (at the
    precision written); code-check.md, "A proxy is not the property" (a sentence describing a
    figure is a claim about the criterion the figure stands in for)
  - **Inside a round-1 or round-2 fix?** yes (R2's caption guard)

The other R1 and R2 fixes check out. The figure caption names its joining line. The closure
row's turnover wording matches `pk_sim_occupancy()` L90-94. `ex_low - bar > 0` can fail if the
bundle's bar changes. records.Rmd:191 carries the decimal bridge. "every check run" matches
`not_run == "gof"`. The two "or more" floors are floors by construction. "The fits with no failed
check" matches `bias_rest` and `coverage_rest`, and `low_rest` is guarded on a single true psi.
I found no defect in them.

## Mechanism

Each sentence names its set in the reader's words: "the range", "every check", "the fits the
check does not flag", "94% or more", "a dot inside its circle", "a survey's sites". Each guard
names its set by the code's variable: `std` (kind standard), the `any` flag over eight checks,
`bias_rest`, a rounded minimum, a centre-to-centre gap, a mean over surveys. Everyone assumed the
word and the variable name the same set at the same precision, and no step maps the word back to
the code's definition. The relevant definitions are `recovery_rule_occupancy` plus the kind
label, `states_summary()`'s mean, and the markers' radii. The guards hold the variable, so they
pass while the sentence describes a neighbouring set: a superset ("the range" includes
`closure`, `falling_p` and `split`), a finer grain (per survey against mean over surveys), or a
coarser precision (a rounded-up minimum, a marker's centre against its edge). Every R1 and R2
finding and all three above are this one assumption. The enumeration below walks every
quantified or comparative claim against its guard.

## Enumeration

Line numbers are those of vignettes/occupancy.Rmd at d2010d5 unless the row names another file.
"Out of scope" means the text is unchanged by this branch, or only its unit was reworded, and
the rule's percent requirement is met.

| line | claim | set or number it names | guard | verdict |
|---|---|---|---|---|
| 127 | "Inside the range tested, the estimates are right on average and their intervals are honest" | the range = the survey rule, which includes closure, falling_p and split | L100-103 over `std` (kind standard) only | **not held** (finding 1) |
| 128-130 | at least 60 sites, 30% to 70%, at least 80% | `b$rule` | read from the bundle; L80 names | held |
| 130-132 | "the farthest any average estimate lands from its truth is 50.7% where the truth is 50.0%" | max \|bias\| over `std`: long_weak psi | L97, L101-102 (pair differs at 1 dp) | held for `std` (but "There" inherits row 1's set). The superlative is not guarded at printed precision: covariates high elevation prints 73.1/73.8, the same 0.7 gap |
| 132-134 | "built to hold the truth in 95%… holds it in 94% to 97%" | min and max coverage over `std` | L101-102 (≥ 0.90, ≥ 0.93); rounded to nearest (accepted) | held for `std`; set as row 1 |
| 134-135 | "Outside the range the estimate of occupancy runs high" | the code's set outside the rule: low_p, small, rare | L112 (`bias > 0.02` each) | held for the code's set |
| 135 | "the checks catch only some of it" | flag shares < 100% | values printed; L113-115 | held |
| 135-136 | "28% of fits fail a check where detection is too low" | `flag("low_p")` any = 0.2835 | L113 (0.2 to 0.4) | held |
| 136-137 | "2% for a small survey or a rare species" | 0.0175 and 0.016 | L114 (equal at whole percent) | held |
| 137 | "12% for a species that moves between visits", as part of "Outside the range" | closure, which meets the rule | none | **not held** (finding 1) |
| 137-138 | "a fit that passes every check run can still run high" | small and rare among fits with no failed check | L121-124 (truth + bias_rest above truth at whole percent) | held |
| 176-177 caption | open circle truth, filled dot average over 2,000, line joins them | construction | L155-159, L189-191 | held |
| 178 caption | "A dot inside its circle means … right on average" | centre gap by kind | L173-174, centre only | held on today's data; guard looser than the marks (finding 3) |
| 179-180 caption | three covariate rows from the top: -1, 0, +1 SD | `cov_rows` order and y | L166 | held |
| 181-182 caption | two closure rows from the top: at a visit, then use | `closure_rows` order and y | L164-165 | held |
| 183-185 caption | blue inside the range with assumptions met; red outside or broken | `kind` | construction L152 | held |
| 198/200 axis | "Occupancy", 0% to 100% | | L163 (truth and mean inside 0-1) | held |
| 245-247 | "60% chance … 30% chance" | sim arguments | L265 | held |
| 269 | "A 60% chance for each site put the species at n of the 100" | `n_occupied` | L263-264 | held |
| 333 | estimate "well above" the share of sites with a detection | 54% against 45% | L324 (`> seen + 0.05`) | held |
| 334 | "its interval holds the 60%" | 40.9% to 66.0% | L323 | held |
| 334-335 | "It is still below 60%" | 54% | L324 `< 0.6`, full precision | held (margin 6 points; same print/guard window as on main) |
| 336 | "interval for detection holds the true 30%" | | L323 | held |
| 345-346, 368, 404, 716 | "stuck at 0% or 100%", "occupancy of 100%" | unit reworded only | | out of scope |
| 357/361 | "The nine checks", "All nine pass here" | | L325 | out of scope (unchanged), held |
| 362-363 | "surveys that pass every check run on them and still run high" | small and rare, rest | L121-124 | held |
| 433 | "A site with a detection has a probability of 100%" | | L416 | held |
| 434-435 | "every site less likely…; n of them still have more than a 10% chance" | `empty$estimate > 0.1` | L418-419 | held |
| 451 axis | probability axis in percent | | | held |
| 462-466 | Bias bullet: truth 40%, average 45%, "leans high"; "The tables below put the truth and the average estimate side by side" | hypothetical; both tables | both tables carry both columns | held |
| 467-469 | coverage near 95%, well below and well above | | | out of scope (unchanged) |
| 488-490 | misses 70%, "all five miss about 17%", "so 83%" | 0.7^5 = 0.168 | L474 | held |
| 492 | "each is held to two bars" | `recovery_meets_bar()` has two conditions | R/recovery.R:31 | held |
| 492-494 | "no more than 2 above or 2 below the truth" | `abs(bias) <= 0.02` | L476-477; R/recovery.R:31 | held |
| 494-496 | "50% … from 48% to 52%; 15%, from 13% to 17%" | camera_weeks psi and long_weak p truths | L479-481 | held |
| 496-498 | "not 2% of the truth, which would be a narrower bar" | true for any truth below 100% | L163 (psi); p truths are < 1 by construction | held |
| 498 | "coverage must be at least 90%" | `b$bar` | read | held |
| 538 caption | each simulated 2,000 times | | L29 | held |
| 548 | "Every row meets the bar, and none of the fits … came back with a failed check" | `in_table` | L545 | held (unchanged) |
| 549-551 | "eight of the checks … the two more" | `n_run`, `n_extra` | L61-66 | held (unchanged) |
| 574 | "held to the same bar on these surveys" | standard states | L567 | held |
| 575-577 | "close… at its farthest, 14.1% where the true values give 12.5%" | max \|bias\| over standard states: long_weak | L562, L567, L570 | held |
| 577-578 | "holds that value at 93.6% of a survey's sites or more" | read as per survey; the code gives the mean over surveys, min over designs | L556-558, L567 | **not held** as read (finding 2) |
| 578-579 | "sites hold the species about as often as the probabilities say" | \|calibration\| ≤ bar | L567 | held |
| 579-580 | "At their farthest, sites given 14.1% held the species 12.4% of the time" | `cal`, `cal_held` = mean share occupied | L563-564, L568, L570 | held |
| 636-637 | "outside the range, or one that breaks an assumption"; "last row … fitted correctly" | | | out of scope (unchanged); correct by the code's rule |
| 642-653 table | detection 10%; occupancy 10%; 30% redraw chance; (60%, 40%, 20%) | `f$...` | read from facts; L666 | held |
| 648-649 table | "before each visit after the first, each site has a 30% chance of being drawn again as holding the species or not" | `pk_sim_occupancy()` L90-94 | read from facts | held |
| 656-657 table | Truth and Average estimate, whole percent | | computed | held |
| 660 table | "Fits with a failed check" 0% for falling_p (0.45%) and by pass (0.05%) | | | out of scope (column and its precision unchanged) |
| 675-678 caption | "Truth, average estimate and coverage are for occupancy"; "every one but goodness of fit" | | L62 (`not_run == "gof"`) | held |
| 683-684 | "In 28% … every site is occupied, and the boundary check flags it" | | | out of scope (unchanged) |
| 685-686 | "most of why coverage is 64%; … with no failed check it is 88%" | | L619 | held (unchanged) |
| 686-688 | "fits with no failed check are off the other way: … 47% where the truth is 50%" | `low_rest` | L616, L626-629 | held |
| 689-691 | "runs high: 54% where 50%…; 13% where 10%" | | L629-630 | held |
| 691-692 | "98% or more of the fits pass every check run" | floor of 1 - max(any flag) | floored in place | held by construction |
| 692-693 | "intervals are wide, … still hold the truth" | | L618 | held (unchanged) |
| 694-698 | "neither of the two…: average 77%, at a visit 50%, use 84%" | | L631-632 | held |
| 698-699 | "12% of these fits fail one of the checks run" | | L115 | held |
| 700-701 | "runs high: 76% where the truth is 70%"; "it meets the bar" | | L618, L630 | held |
| 704-714 | split bullet | | L665-668 | out of scope (unchanged) |
| 718 | "in 5% of the surveys with many visits and weak detection" | | L615 | out of scope (unchanged), held |
| 721-723 | "nearly always fails", "often passes", "still fails about 5% of surveys, which is how the check is set" | g_strong, g_differs, g_holds (4% in the table) | L620, L737 (\|g_holds - 1/20\| ≤ 0.03) | held at "about" |
| 754-756 caption | "half … 95% and half 5%; moderately 60% and 10%" | `split_p()` from the bundle | L602 | held |
| records.Rmd:79-81 | 60 sites, 8 weeks, "60% chance … 30% chance" | `truth` list (L33) | read | held |
| records.Rmd:191 | "which writes a share as a decimal, 60% as 0.6" | bridge | | held |
| records.Rmd:224-226 | "detection probability of X% where it was Y%: a fortnight is more likely to detect deer than a week" | est14 p against est p | records.Rmd:221 (at whole percent) | held |
| README.md:30-32 | "60% … 30% of the time, so fewer than half the sites show a detection" | static output 0.45 | none (static README) | held; claim unchanged |
