# Code-check round 5 of #45

Reviewed at HEAD b520869, branch `45-write-shares-as-percent-in-the-articles`. Line numbers are
those of `vignettes/occupancy.Rmd` at b520869 unless a row names another file.

## Checklist read

- `code-check-python.md`: read in full. Nothing in the diff is Python.
- `code-check-r.md`, read by heading. The sections whose index line names something the diff
  uses: "Moving prose into a code chunk hides it from tools that scan the document" (figure and
  table captions are built in chunks; none carries a citation key) and "A duplicate knitr chunk
  label fails the build" (no label added). Nothing else applies to b520869, which changes prose,
  two caption strings, two legend labels and one `stopifnot()`.
- `code-check-shell.md` and `code-check-spatial.md`: no heading names a tool, shape or pattern
  the diff uses.
- `code-check.md`: the prose of every H3 under `## Mechanisms`, without the evidence rows. The
  ones that bear on this diff: "A proxy is not the property" (its last paragraph: a sentence
  describing a figure is a claim about the criterion the figure stands in for), "A guard's scope,
  escape hatches, and remedies" (terminate by enumeration), "Restore the bug and prove the guard
  fires" (ask what would make the predicate true), "One fact derived twice". From "Rules that
  stand alone": "An assertion that matches an interpolated value cannot see the claim around it".
- `writing.md` by index (CLAUDE.md): "State each claim by the code's definition" and "Check that
  each guard covers the set its sentence names".

What I checked against: the installed bundle (md5 d94b87a7…, equal to
`inst/vignette-data/recovery_occupancy.rds`); `R/recovery-occupancy.R` lines 1-175 (every
design's `kind`, simulator and fit); `tests/testthat/test-recovery-occupancy.R` lines 27-71
(`meets_rule()`, which measures the rule on mean psi and mean per-site detection, and the
`breaks_assumption` split); the article rendered from a copy.

**Build.** `git worktree add --detach /tmp/peek-r5 b520869`, then `rmarkdown::render()` of
`vignettes/occupancy.Rmd` there, output to the scratchpad. Exit 0; the log holds no `Error` and no
`Execution halted`, so every `stopifnot()` passed. Worktree removed with `git worktree remove
--force`; `git status --short` in the checkout is empty. The checkout was not written to except
for this file.

**(a) The four changes, checked.**

1. **"Inside the range tested, on surveys fitted with a model that matches how they were drawn".**
   The set is right, design by design (rule from `meets_rule()`, simulator against fit from
   `R/recovery-occupancy.R`):

   | design | kind | meets rule | fit matches simulator | reader's set |
   |---|---|---|---|---|
   | camera_weeks | standard | yes (100, 0.5, 0.94) | yes, constant psi and p | inside, matching |
   | pcr_visits | standard | yes (175, 0.4, 0.97) | yes | inside, matching |
   | drops | standard | yes (138, 0.6, ≥0.87) | yes, unmade visits as NA | inside, matching |
   | long_weak | standard | yes (60, 0.5, 0.86) | yes | inside, matching |
   | covariates | standard | yes on mean psi and mean detection | yes, `psi ~ elev`, `p ~ log(days)` as drawn | inside, matching |
   | falling_p_by_pass | standard | yes (150, 0.7 inclusive, 0.808) | yes, `p ~ pass` as drawn | inside, matching |
   | low_p | hard | no (detected 0.27) | yes | outside |
   | small | hard | no (20 sites) | yes | outside |
   | rare | hard | no (psi 0.1) | yes | outside |
   | closure | hard | yes | no, turnover not in the model | not matching |
   | falling_p | hard | yes | no, one p for falling p | not matching |
   | split | hard | yes | no, a step in elev is not in the logit-linear family | not matching |

   So `kind == "standard"` is exactly rule ∧ matching, and `hard` exactly ¬rule ∨ ¬matching. The
   guard behind "right on average and honest" (`all(std$meets_bar)`, L44) reads that set. Round
   4's finding 1 is resolved: the article no longer leans on its three-item assumption list.
2. **"is off, most often high".** The guard's set (`hard_psi`, L112) is exactly the figure's red
   rows: both are the `^psi` rows with `kind == "hard"`, six rows over five designs (low_p 62.2
   against 50, small 53.9/50, rare 13.0/10, closure 77.3 against 50 and against 84.0, falling_p
   75.7/70). Five above, one below: `5 > 1` holds, and the guard fails if that count turns. "Off"
   is held for each of the six by L44 (`meets_bar` false) and by the per-row bias guards (L120,
   L622-623), all at |bias| > 0.02. But the sentence's set is all of `hard`, which includes
   split, and split has no row in `hard_psi`: finding 1.
3. **Coverage sentence.** "with no detection" and "on average" match `states_survey()` and
   `states_summary()`; the floor 93.6% is drops' 0.9360. "These kinds of survey" is finding 4.
4. **Caption, split has no row.** Held by L154 (`setdiff(...) == "split"`). The reason it gives
   is finding 3.

## Findings

- **[minor]** vignettes/occupancy.Rmd:142-147 (guard L110-113) — "Outside the range, or with a
  model that does not match the survey, the estimate of occupancy is off, most often high, and
  the checks catch only some of it". The new wording puts split in the sentence's set by name
  (`hard`), and both claims fail for it:
  - **"is off"**: split has no occupancy truth in `b$summary` (its only row is `p`), and the one
    occupancy measurement the bundle has for it, conditional occupancy at sites with no detection
    (`b$states`), lands on its truth: mean 7.59e-5 against 7.53e-5, bias 6e-7. The article's
    own caption (L181-182) and split bullet (L720-721) say there is no occupancy to hold
    against a truth, which a reader sets against "is off".
  - **"the checks catch only some of it"**: `flag("split")` is 1.000; `boundary_fitted` flags every
    fit (the split bullet prints "100%").

  The guard reads `hard_psi`, which drops split silently, so the guard's set is the sentence's
  set less one member. Before b520869 the set word was "where an assumption is broken", which
  round 4 read as not covering split; the round-4 fix brought it in. Fix: name the exception,
  e.g. "…the estimate of occupancy is off, most often high, and the checks catch only some of
  it: … . (Where a covariate splits the sites there is no occupancy to hold against a truth, and
  the checks flag every fit.)" and pin the carve-out: `identical(setdiff(unique(hard$design),
  unique(hard_psi$design)), "split")` and `flag("split") == 1`. Or scope the claim: "…where it has
  a truth to be held against".
  - **Rule:** writing.md, "Check that each guard covers the set its sentence names";
    code-check.md, "A proxy is not the property"
  - **Inside a round-4 fix?** yes (changes 1 and 2)

- **[nit]** vignettes/occupancy.Rmd:679-681 (table at L646-666) — Table 3's caption now reads
  "Surveys outside the range tested or fitted with a model that does not match them". Its last
  row is falling_p_by_pass ("The same surveys, fitted with a detection for each pass"), which is
  `standard`: inside the rule and fitted with the model it was drawn from. The old wording ("with
  an assumption broken") could be read as being about the surveys; the new one names the fit, so
  it is false of that row. The intro (L642-643) carves the row out ("The last row is the one above
  it fitted correctly"); the caption does not. Fix: end the caption's first sentence "…, and in
  the last row the same surveys fitted with a model that matches them".
  - **Rule:** writing.md, "State each claim by the code's definition"
  - **Inside a round-4 fix?** yes (change 1, carried to the caption)

- **[nit]** vignettes/occupancy.Rmd:181-184 — The new caption sentence gives split's missing row
  the reason "it has no single occupancy to set against a truth", and the next sentence explains
  that the covariates survey, which also has no single occupancy, gets three rows at three
  elevations. The reason does not separate split from covariates. What does (the code's
  definition): split's `targets()` (R/recovery-occupancy.R:160-162) holds only `p`, because
  occupancy is 0% or 100% at every site and the fit reaches it only where its search is stopped,
  so a predicted occupancy at an elevation is a boundary value with no interval (the split
  bullet, L714-718). Fix, e.g.: "The survey with a covariate that splits the sites has no row:
  its occupancy is 0% or 100% at every site, which the fit reaches only where its search is
  stopped, so it gives no estimate to hold against a truth."
  - **Rule:** writing.md, "State each claim by the code's definition"; CLAUDE.md agent-operations
    §3, "Documents that share an ancestor corroborate nothing" ("for 'you can tell X by looking at
    Y', check that Y separates X from not-X")
  - **Inside a round-4 fix?** yes (change 4)

- **[nit]** vignettes/occupancy.Rmd:579-583 (guards L559-576) — "held to the same bar on these
  surveys … In each of these kinds of survey". In the reader's words "these" is the five surveys
  of Table 2, the subject of the paragraph before (L552, "Every row meets the bar … the fits
  behind the table"); falling_p_by_pass is not in that table (`in_table`, L506) and first appears
  in the next section. The code's set is `sts`, all six standard kinds (L559, held to
  `setequal(sts$design, std$design)`). Today the values coincide: the floor (drops, 0.9360), the
  farthest (long_weak, bias 0.0167 against by-pass 0.0102) and the calibration (long_weak, 0.0170
  against 0.0099) all come from Table 2 surveys. The floor holds for any subset, but the two
  "at its farthest" pairs would print a by-pass number under "these surveys" if by-pass became
  the max, and nothing refuses it. Fix: either say "on the surveys inside the range, the by-pass
  fit below included", or add `far$design %in% in_table$design, cal$design %in% in_table$design`
  to L570-576.
  - **Rule:** writing.md, "Check that each guard covers the set its sentence names"
  - **Inside a round-4 fix?** yes (change 3 took "these" as the scope)

## Enumeration

Every sentence, caption, legend label and table caption in the rendered occupancy article that
names the inside/outside set, or the matching/non-matching model, or an assumption, at b520869.
Code variables: `std` = `s$kind == "standard"`; `hard` = `s$kind == "hard"`; `hard_psi` = `^psi`
rows of `hard`; `in_table` = `std` less falling_p_by_pass; `sts` = `b$states$kind == "standard"`.

| line | text | set it names | code variable | verdict |
|---|---|---|---|---|
| 135-136 | "Inside the range tested, on surveys fitted with a model that matches how they were drawn, the estimates are right on average and their intervals are honest" | rule ∧ matching | `std` (L44 `all(std$meets_bar)`) | maps exactly |
| 136-139 | "The range is at least 60 sites, a species at 30% to 70% of them, and enough visits that a site holding the species shows it at least 80% of the time" | the rule | `b$rule`; tests measure mean psi and mean per-site detection | maps (per-site wording of a mean was on main; out of scope) |
| 139-142 | "There, over 2,000 … the farthest any average estimate lands … 50.7% where 50.0% … holds it in 94% to 97%" | "There" = rule ∧ matching | `std` (`worst`, `cover_lo`, `cover_hi`) | maps exactly |
| 142-144 | "Outside the range, or with a model that does not match the survey, the estimate of occupancy is off, most often high" | ¬rule ∨ ¬matching, six designs incl. split | `hard_psi` (five designs, no split) | **does not map** (finding 1) |
| 144-146 | "and the checks catch only some of it: 28% … 2% … 12%" | same set | `flag()` for low_p, small, rare, closure; split is 100% | **does not map** for split (finding 1) |
| 146-147 | "So a fit that passes every check run can still run high" | small and rare | L129-132 | maps |
| fig 1 legend (L159) | "inside the range, with a model that matches" | rule ∧ matching | `psi$kind == "standard"` | maps exactly |
| fig 1 legend (L160) | "outside it, or with a model that does not match" | ¬rule ∨ ¬matching, rows with occupancy | `psi$kind != "standard"` = `hard_psi` | maps exactly (split has no row, said in the caption) |
| fig 1 caption L181-182 | "The survey with a covariate that splits the sites has no row: it has no single occupancy to set against a truth" | split | L154 | maps for the member; the reason does not separate split from covariates (finding 3) |
| fig 1 caption L187 | "Blue marks are surveys inside the range tested, fitted with a model that matches how they were drawn" | rule ∧ matching | `kind == "standard"` | maps exactly |
| fig 1 caption L187-188 | "Red marks are surveys outside that range, or fitted with a model that does not match them" | ¬rule ∨ ¬matching | `kind == "hard"` among psi rows | maps exactly |
| fig 1 caption L188-189 | "'How close does it come?' and 'Where does it break?' describe each kind" | every row | by-pass is in "Where does it break?" | maps |
| 233-237 | "The model makes three assumptions: closure, independence, no false positives" | the model's assumptions | none (definition) | not a set claim any more; no sentence now leans on it as the inside/outside test (round-4 finding 1 resolved) |
| 365-367 | "'Where does it break?' has surveys that pass every check run on them and still run high" | small and rare | L129-132 | maps |
| 488-491 | "The range tested is a rule about the survey, set before any result was seen" | the rule | `b$rule` | maps (does not claim rule = standard) |
| 496 | "The surveys in the table below are inside the range, and each is held to two bars" | Table 2's rows | `in_table` (all `std`, `meets_bar`) | maps (true of its members; "matching" not restated, not false) |
| Table 2 caption L542 | "Surveys inside the range tested, each simulated 2,000 times" | Table 2's rows | `in_table` | maps (true of its members; not exhaustive, by-pass is in Table 3 by design) |
| 552 | "Every row meets the bar, and none of the fits behind the table came back with a failed check" | Table 2's rows | `in_table` (L549) | maps exactly |
| 579 | "held to the same bar on these surveys" | Table 2's five | `sts` (six) | **does not map**: superset by falling_p_by_pass; values agree today (finding 4) |
| 580-582 | "at its farthest, 14.1% where the true values give 12.5%" | these surveys | `far` over `sts` (long_weak) | value maps; set as row above (finding 4) |
| 582-583 | "In each of these kinds of survey, its interval holds that value at 93.6% or more of a survey's sites with no detection, on average" | these kinds | `sts_cover_floor` over `sts` (drops) | holds for the subset by construction (a floor); set word as row above |
| 584-586 | "calibrated … At their farthest, sites given 14.1% held the species 12.4%" | these surveys | `cal` over `sts` (long_weak) | value maps; set as row above (finding 4) |
| 642-643 | "Each row below is a survey outside the range, or one fitted with a model that does not match how it was drawn. The last row is the one above it fitted correctly, for comparison." | Table 3's rows: five `hard` plus by-pass | `hard_tab` rows (L646-666) | maps, with the carve-out in the next sentence |
| Table 3 caption L679-681 | "Surveys outside the range tested or fitted with a model that does not match them" | all six rows | five `hard` + falling_p_by_pass (`standard`) | **does not map** for the last row (finding 2) |
| 690 | "In 28% of these surveys" | low_p | `flag("low_p", "boundary: psi")` | maps |
| 701 | "This breaks closure" | closure | turnover in simulator, L609 `turnover > 0` | maps |
| 707-708 | "Fitted as if every pass had the same detection … Fitted with a detection for each pass (`p = ~pass`), it meets the bar" | falling_p; by-pass | `fall`; `fixed$meets_bar` (L624) | maps |
| 708-709 | "These surveys only have detection that differs from pass to pass" | falling_p's surveys | `f$falling_p` | maps |
| 720-721 | "This survey is not in the table above, which is about occupancy, and here there is no single occupancy to hold against a truth" | split | L674 | maps for the member (unchanged; same reason as finding 3) |

Rows still open: L142-146 (finding 1), Table 3's caption (finding 2), figure 1's split sentence
(finding 3), L579-586 (finding 4). Findings 1, 2 and 4 are the round-3 mechanism one step on:
b520869 named the set by the code's definition, and three places now say that definition of a
set the code holds differently (a guard that drops split, a table with one standard row, a guard
over six surveys where the prose means five). Finding 1 is the one with weight: the sentence
names split, and the bundle measures the opposite of both its claims for split.
