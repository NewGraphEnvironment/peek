# Task: Make Get started show what a survey missed, on a survey a reader can rerun (#47)

**If we do it:** the first page a reader opens shows, on a survey they can rerun, that the share of
sites where a species was seen is not the share it holds, and how peek closes the gap. **If we never
do:** Get started walks the pipeline correctly but leaves its point to the last paragraph, on a survey
where the gap is too small to notice, built from code the reader cannot see.

The pipeline article (`vignettes/peek.Rmd`) falls short as a first page in four ways: the payoff is
last and weak, the detection history is never named, a reader cannot run it, and its one figure is not
the point.

## Decided at the gate

Mechanism, decided while planning (2026-12-31), each with its reason:

- **The survey is `long_weak`'s facts, read from `recovery_designs_occupancy()`**, never typed: 60
  sites, 12 weekly visits, occupancy 50%, detection 15%. The issue names it. Over 1,000 draws made
  while planning, with other seeds, the species is seen at 43% of sites on average, held at 50% and
  fitted at 51% (`findings.md`).
- **The seed is 20261231, fixed here before it was run**, the date it was chosen, as the other example
  scripts seed. It is kept whatever it shows. If a sentence does not hold on it, the sentence changes,
  not the seed. In about 1 draw in 5 of those made while planning, the fit lands farther from the share
  held than the share seen does. If this is such a draw, the opening still gives the three numbers, says
  the fit overshot and that the interval holds the truth, and never says the fit came closer.
- **The three short cameras come in after week 10, and the one that fails does so after week 10**, not
  week 5 as now. A site with 10 visits still detects the species 80.3% of the time where it is there
  (1 - 0.85^10), so every site stays inside the design's rule (at least 80%). It also ends on a
  fortnight, so the section on the choice of visit keeps whole periods.
- **The truth travels as the file's `truth` attribute** (`psi` and `p`, one value each, and `z`,
  one value a site, named by site). `pk_sim_occupancy()` returns `psi` a site and `p` and `z` a site and
  visit, unnamed; the script takes `z[, 1]`, since a site's state does not change here.
  `pk_records_check()` drops attributes, so the article reads
  the truth from the table as loaded and never assigns the checked copy over it.
- **The two-panel figure is one ggplot with facets**, sites down and weeks across in both panels. No
  package is added for it.
- **The title is "From Detection Records to What Was Missed"**, the issue's own example. The file name,
  and so the page's address and its place as Get started, stay.
- **The full mutation table is not run**: nothing under `R/` changes, so no model's code digest moves
  and no logged run is due. The new rows are run by id.
- **These phases are for answer (a) below.** On any other answer Phase 1 is planned again before it is
  built: (b) and (c) add a file under `R/` and a help page, so the last line of Validation changes too.

## Open decisions

1. **How does a reader of Get started get the example survey?** The page needs a table of records the
   reader can load, and the backlog leaves this choice to you.
   - (a) Recommended: a second example file inside the package, loaded with one line, the way five help
     pages load their example now. Nothing new appears in the function reference. It can be
     changed or removed later; only someone who copied the page's line would notice.
   - (b) a named dataset with a help page of its own. The line is shorter to type, and the reference
     gains a Datasets section. Removing or renaming it later would break code that uses it.
   - (c) a new function that simulates records. Readers could make surveys of their own, but it is a
     new public function to name, document and keep.
   - (d) show the code that builds the survey, folded, on the page. Nothing ships, and a newcomer
     meets about 45 lines of simulation on the first page.
   - (e) a second made-up Wildlife Insights download, read by the reader a camera project would use on
     its own. The download already in the package has 7 sites and was not drawn to show a gap, so a new
     one has to be made and kept, and the first page then starts from one platform's format.
   If not answered: the build ships the example file, as (a).

## Phase 1: the example survey

- [ ] `tests/testthat/test-records_start.R`, written first and failing. It holds the shipped file to:
      `pk_records_check()` accepts it; its `truth` has the design's `psi` and `p`, one `z` a site, named;
      sites and weeks are the design's; `pk_history_build(visit = 7)` detects only at sites that hold the
      species; the three states the article names are each in it (three cameras in early, one unit that
      cannot say, units that detected nothing); a camera in early and the one that failed are both among
      the first 20 sites, which the figure draws
- [ ] `data-raw/records_start.R`: loads the source tree, reads the facts from
      `recovery_designs_occupancy()$long_weak$facts`, seeds 20261231, draws with `pk_sim_occupancy()`,
      writes the bursts of pictures as the article's hidden chunk does now, and saves
      `inst/extdata/records_start.rds` (`version = 2`). It stops unless the history built from the
      records is, cell for cell, the one drawn. A second run writes the same bytes
- [ ] `data-raw/recovery_mutate.R`: a row that changes `long_weak`'s detection in
      `R/recovery-occupancy.R` and names this test, with a line for it in the header's list of row groups. Commit the example file
      first: the script tests a copy of HEAD and does not refuse on an uncommitted `inst/`. Shown red by id

## Phase 2: the article

- [ ] Title, `description:` and `\VignetteIndexEntry` say what the page is for
- [ ] It opens with the answer: seen at X% of sites, fitted at Y% with its interval, held at Z%, and one
      sentence on how wide this survey's interval is, computed from the fit. A hidden chunk above it loads
      and fits. If the sentence uses "percentage points", it defines them there
- [ ] Figure 1, near the top: one axis from 0 to 100%, three marks for the one survey (seen, fitted with
      its interval, held)
- [ ] The first visible chunk is `library(peek)` and the one line that loads the records; the hidden
      45-line chunk is gone. A line says the fit needs unmarked and how to install it. The checked table is
      never assigned over `records`, as the page does now
- [ ] What the hidden chunk defined is read from the records instead: the sites in early and the failed
      one (`short`, `failed`), the first day, the number of weeks. The visible line
      `history[c(1, short[1], failed), ]` names its sites, so it runs for a reader. The sentence that the
      history is cell for cell the one drawn goes, or says the script that built the file holds it, since
      the drawn history does not ship
- [ ] **Detection history** is named in bold where the sites-by-visits table is first described
- [ ] Figure 2: the first 20 sites' camera timeline beside the same sites' detection history as a grid
      (detected, not detected, `NA`)
- [ ] Every number in the prose is computed and held by a `stopifnot()`: sites, weeks, occupancy and
      detection come from the file and its `truth`; the opening's numbers are held to the ones the
      visible fit returns further down
- [ ] "What does it not do?" is re-read against what has shipped. Known stale: it says peek does not
      build detection times (`pk_history_times()` does), it gives only two history shapes
      (`pk_history_matrix()` makes a third table), and it does not say that `min_share` leaves short
      visits out or that `pk_history_days()` gives each visit's days
- [ ] `tests/testthat/test-records_start.R` gains a test that runs the article's visible chunks alone, in
      order, in a new environment under `globalenv()` (under `baseenv()`, `system.file()` misses the source
      tree). It drops chunks by their headers (`echo = FALSE`, `include = FALSE`), since `knitr::purl()`
      keeps them. It reads `vignettes/peek.Rmd`, or in `R CMD check` the installed
      `system.file("doc", "peek.Rmd")`, and is skipped only where neither, or knitr or unmarked, is there.
      Read in the check's log that it ran. Shown red by hand, by hiding the chunk that loads the records
- [ ] Each new `stopifnot()` is shown red by hand

## Phase 3: before the pull request

- [ ] `NEWS.md`: a bullet under a development heading. The pull request says `Bump: patch`
- [ ] Merge `origin/main`: two readers now being built (#27, #28) change the same last section of the
      article, so re-read it after the merge
- [ ] Lint, tests, `pkgdown::check_pkgdown()`, `R CMD check` and the article's render, each against an
      install of the branch in a scratch library, run side by side where they do not depend on each other
- [ ] Read both figures at the width the site shows them
- [ ] `/code-check branch`, then `/planning-archive` and `/gh-pr-push`

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved:

- the example file: its test, its mutation row, and two runs of the script giving one checksum;
- a reader can run every line: the article's visible code, extracted and run with `Rscript` in an empty
  folder against the scratch install, gives the estimates the page prints, at the page's 3 digits. This is
  the check that sees a missing `library(peek)`, which the test cannot;
- the article: it renders with every `stopifnot()` passing, from the installed branch;
- nothing else moved: `git diff --stat origin/main -- R/ man/ NAMESPACE _pkgdown.yml` is empty.
