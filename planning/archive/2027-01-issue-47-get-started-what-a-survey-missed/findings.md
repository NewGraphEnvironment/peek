# Findings — Make Get started show what a survey missed, on a survey a reader can rerun (#47)

## Measured while planning (2026-12-31, at `1f97127`)

**The candidate survey over 1,000 draws**, seeds 900001 to 901000, not the seed the plan fixes:
`long_weak`'s facts with four sites' last two weeks not made, fitted with `nsim = 0`.

| | mean over draws |
|---|---|
| sites where the species was seen | 43.0% |
| sites it held | 50.3% |
| occupancy fitted | 51.2% |
| its 95% interval | 35.4% to 66.5% |
| detection, weekly visits | 14.8% |
| detection, fortnight visits | 27.5% |

- Fitted less seen: median 7.6 percentage points, 3.8 to 14.9 in the middle 90% of draws. The rounded
  fit is above the rounded share seen in every draw.
- Some site that held the species was never seen in 99.1% of draws. The interval holds the share held in
  99.9%, and the 50% the survey is drawn from in 96.6%.
- The fit is nearer than the share seen to the share held in 78.7% of draws, so the page may show that it
  is on this survey and may not say a fit always is.
- The interval is about 30 percentage points wide (median 30.4).
- Every fit passed every check run, and detection per fortnight was above detection per week in every draw.

**Read in the code:**

- `pk_records_check()` returns `x[cols]`, which drops a `truth` attribute (run and seen).
- `inst/extdata/records_example.rds` is read by five help pages; it has 12 sites and 4 weeks, too few here.
- `patchwork` is not in `Suggests`, and the two panels share both axes, so facets do.
- `tests/testthat/test-recovery-bundle.R` wants every file under `R/` listed; the plan adds none.
- `vignettes/peek.Rmd` cites no work, so it has no `.bib` and no row of `research/references.csv`.
- The mutation script edits any text file by path, so a row can change the design's facts.

## Issue context

**If we do it:** the first page a reader opens shows, on a survey they can rerun, that the share of sites where a species was seen is not the share it holds, and how peek closes the gap. **If we never do:** Get started walks the pipeline correctly but leaves its point to the last paragraph, on a survey where the gap is too small to notice, built from code the reader cannot see.

## Problem

The pipeline article (`vignettes/peek.Rmd`, renamed from `records.Rmd` so pkgdown shows it as Get started) covers the right ground: records, events, effort, the history, a fit, and what it does not do. It falls short as a first page in four ways:

1. **The payoff is last, and weak.** "Deer were photographed at 68% of sites. The fit puts them at 72%, and … they held 78%" is the closing paragraph. With eight weekly visits at p = 0.3, an occupied site goes unseen 6% of the time (0.7^8), so the survey barely misses anything and the gap the page exists to show is mostly sampling noise. The README's example (45% seen, 54% fitted, 60% true) makes the point better.
2. **The word it depends on is never named.** The title says "a History", but the text never names the sites-by-visits table a **detection history**, in bold where it is first described, as the article conventions in `CLAUDE.md` require.
3. **A reader cannot run it.** `records` is built in a hidden 45-line chunk, so the first visible line, `pk_records_check(records)`, uses a table the reader does not have.
4. **One figure, and it is not the point.** The timeline of the first 20 cameras shows how records become visits. Nothing shows seen against fitted against true, or the history that comes out the other end.

## Proposed Solution

- [ ] **Open with the answer.** A sentence or two up front: on this survey the species was seen at X% of sites, the fit puts it at Y% (interval), and it held Z%.
- [ ] **A survey that misses enough to see it.** Use the facts of a standard occupancy design, read from the design, never typed. `long_weak` (60 sites, 12 visits, psi 0.5, p 0.15, `R/recovery-occupancy.R`) misses an occupied site 14% of the time (0.85^12) and is held to the bar. The design is chosen before the result is seen, never the seed.
- [ ] **Name the detection history** in bold where the table is first described, and retitle the article for what it is for, e.g. "From Detection Records to What Was Missed".
- [ ] **Figure: seen, fitted, true.** One axis, three marks for the one survey: the share of sites with a detection, the fit's estimate with its interval, and the truth. This is the page's point, so it sits near the top.
- [ ] **Figure: records beside the history they become.** Keep the camera timeline, and put the same sites' detection history beside it as a grid (detected, not detected, NA), so a reader sees one become the other.
- [ ] **A reader can run every line.** See the decision below.
- [ ] Every number in the prose stays held by a `stopifnot()`, and the "What does it not do?" list is re-read against what has shipped.

## To settle before the work starts

**How a reader gets the records table:**

1. **A small example table shipped with the package** (recommended for a first page: one line to load it). It is a dataset, so it needs its own `_pkgdown.yml` reference section and a `data-raw/` script that builds it from the simulator.
2. **A simulator that writes records**, as well as histories. That is a new export, and whether a records simulator belongs in the `sim` family (one simulator per model) is a naming question.
3. **Show the building chunk**, folded. Costs no API, but it puts 45 lines of simulation in front of a newcomer.
4. **Read the simulated Wildlife Insights bundle that ships with the package** (added by #25, 2026-11-25): `pk_records_wi(system.file("extdata", "wi_example", package = "peek"), "example")` gives a records table in one line, from a reader a user would run on their own download. Its survey was not drawn to show a gap between seen and held, so it may need a second bundle for that.

Move 23 of `planning/backlog.md`: read batch 28 there before planning.

