# Enumeration after round 11 (#14, the article changes asked after PR #72 opened)

Rounds 9 to 11 reviewed `vignettes/richness.Rmd` from `30c0373` on. Rounds 10 and 11 each
found a defect inside the previous round's fix, so the loop ends on this enumeration of what
round 11's fixes changed, beside round 11's own enumeration (`review-round11.md`) for the rest.

**The mechanism** both repeats came from: the definition of a unit was paraphrased in other
sections as asking for pooled visits, where it asks that units be independent. Its reach,
enumerated by search, not recall: `grep -rn -i "definition of a unit asks\|as the definition
of a unit"` over `vignettes/`, `R/`, `man/`, `research/` and `NEWS.md` returns 0 lines, and
#59's body returns 0 after its edit on 2026-11-24.

| claim (after round 11's fixes) | verdict | evidence |
|---|---|---|
| No survey pools each site's visits into one unit | holds | every design with `visits` above 1 (`repeat_visits`, `repeat_few`) is fitted on `pk_sim_richness()`'s matrix, one column per visit (`R/pk_sim_richness.R:105-107`) |
| Pooling would make the units independent | holds | the simulator draws `held` once per species and site and repeats it across that site's visits (`R/pk_sim_richness.R:105-106`); pooled columns are one per site, and sites are drawn independently |
| The two that visit sites again count each visit as a unit | holds | `units_of()` is sites x visits (article line 94); the tables' unit counts are 600 and 150 |
| Where `iNEXT` can compute one, the interval runs from the species observed to an upper end `iNEXT` computes | holds | lower end is the observed count (figure 3's `stopifnot(all(again$lower == again$observed))`, `R/pk_fit_richness.R`); where the standard error or upper end is not finite the fit blanks `se`, `lower` and `upper` together (`R/pk_fit_richness.R:203`, `no_interval()` in `R/utils.R:24-27`) |
| `one_fifty` is 150 sites each visited once, from the same community as `repeat_few` | holds, and now guarded | guard `f$one_fifty$visits == 1, f$one_fifty$spread == f$repeat_few$spread` added beside `units_of("repeat_few") == units_of("one_fifty")`; the render at `20:41` local passed every `stopifnot()` |
| The 150 separate units average 30.1 against 24.2 for 15 sites x 10 | holds | bundle means 30.143 (MC error 0.239) and 24.202 (0.143); guard `> 3` leaves 2.94 species, about 10.5 errors (`review-round11.md`) |

Every other claim in the changed passages: `review-round11.md`'s enumeration, unchanged by
these fixes (figure 3, the three Chao2 bullets, the unit definition, "Six words", "Five
things").

## After round 12 (`b1d5559`, the checks table's reason column)

Round 12's enumeration (`review-round12.md`, 16 rows) covers the column. Its two findings were
fixed in the next commit; the claims those fixes change:

| claim | verdict | evidence |
|---|---|---|
| Every not-run row prints a reason | holds, and now guarded against an empty one | `stopifnot(all(nzchar(trimws(why[not_run]))))` in both articles; shown red by hand on notes `"not run: "` and `""` (it stops) |
| The prose under each table no longer restates the reasons | holds | both paragraphs now go from "the last column gives the reason the fit records for each" straight to the run checks; the reasons appear once, in the column, from `diagnostics$note` |
| "That leaves two" (richness) / "the two counts of detections, which pass here" (overlap) | holds | round 12's rows for the run checks, unchanged; existing guards `sum(is.na(d$pass)) == 4` and the pass guards |
