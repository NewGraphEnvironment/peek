# Task: Backlog move 31: what two fits take as given, and what their checks cannot see (#196)

**If we do it:** a user of `pk_fit_overlap()` or `pk_fit_richness()` reads in its help everything the
estimate takes as given, and what its two checks cannot see. **If we never do:** the help of both
leaves out an assumption that one wrong record or one night-blind camera breaks, and a fit that
passes every check is taken for a good one.

One batch (36), four members (#179, #187, #181, #188), one pull request. Words only: help, articles,
comments and the records that cite them. Nothing a fit computes or returns changes, so no logged run
and no mutation table are owed.

## Open decisions

1. **An overlap fit can pass both of its checks and still run low. Say so in the help, or in the fit itself?** (#181) The checks pass from 50 detections of each species. Measured on one pair of species whose patterns nearly coincide, the estimates averaged 75.1% at 100 detections of each and 77.0% at 200, where the truth is 79.4%.
   - (a) Recommended: in the help of `pk_fit_overlap()` and `pk_diag_sample()` only. A fit returns what it does now, and a user learns of it by reading the help. #181 closes. It can be undone: a row or a note can still be added later.
   - (b) a new line in every fit's checks that warns, between 50 and 400 detections, that the estimate may run low, and never counts as a failure. Every user sees it without reading the help. It is built later, as an issue of its own with move 32, and shares the long runs that move makes anyway. The help sentence is still written here. It can be taken out later, at the cost of those runs again.
   - (c) a note on the two lines there are now, with no new line. Built later and undone as (b) is.
   If not answered: the help says it and the fit stays as it is, as (a).
2. **A richness fit can pass both of its checks while its estimate is half the community. Say so in the help, or first measure whether anything in a fit could warn of it?** (#188) On simulated surveys of 60 units with many rare species the estimates averaged 15 of 30 species, and the fits that passed both checks averaged 14.
   - (a) Recommended: in the help of `pk_fit_richness()` and `pk_diag_sample()` only. A fit returns what it does now. #188 closes. It can be undone: the measurement can still be made later.
   - (b) the help sentence here, and a new issue for the measurement, built with move 32. It may find nothing that warns; a new check is built only if it finds something. Nothing a fit returns changes until then, so there is nothing to undo.
   If not answered: the help says it and no measurement is filed, as (a).

## Decided at the gate

No gate in this pane: these are this session's, 2027-01-01, each a choice of mechanism.

- **The help states the assumptions in the article's words.** Overlap gets a section of its own,
  "What the estimate takes as given"; richness gets its third beside the two it has.
- **The fourth assumption goes last in the overlap article's list,** so the lines above it stand, and
  the article's list of what was not tried gains it.
- **A number the help quotes is held by a `stopifnot()` in that estimate's article,** read from the
  bundle, with a comment naming the help page. The help has no guard of its own.
- **No new test.** Nothing computed changes, and a test with no row of the mutation table is listed by
  it as never seen red. The two iNEXT cases the reworded sentences rest on run in a hidden chunk of
  the article, which fails the build when iNEXT stops doing what the sentence says.
- **Once the help states them, `visits_independent` reads `outside the books` for overlap,** as the
  pattern's, multi-scale's and removal's rows do. The row is then about the events and the times alone,
  and points to `pooled_pattern` and `detection_even` for the other two, which are read against pages and
  differ. **For richness it reads `differs`,** on the row's own two pages on wrong records (Rethinking
  p. 8, BDA3 p. 420), since the estimate assumes none. The pull request says the session chose both.
- **The two open pull requests are merged in if they land first,** at the start and again before the last
  check run. #192 moves the richness section of
  `research/recovery.md` to `research/recovery_richness.md`; #202 edits the alignment check, the overlap
  file and `research/references.csv`. Each edit here is found by its text, never by a line number in
  this plan.

## Phase 1: Batch 36, activity overlap (#179, #181)

- [ ] Before building: the backlog's members re-check for batch 36, as /planning-init step 4 gives it
- [ ] Read the owner's answers to the open decisions, in #196's body; file the issue that (b) or (c)
      asks for, naming move 32
- [ ] `git fetch`, merge `origin/main`, and say which of #192 and #202 it holds
- [ ] `R/pk_fit_overlap.R`: a section "What the estimate takes as given", below the paragraph on times as
      angles, so the lines the references' notes name stay put. Draft: "The estimate takes four things as
      given. Each detection is its own event, so a burst of pictures of one animal has been counted once:
      see `pk_events_group()`. A species has one pattern over the places and dates its detections come
      from. The times of day are the ones that matter to the animals: `pk_history_times()` takes them,
      by default, against each day's sunrise and sunset. And a species is as likely to be detected at one hour as at
      another while it is active: the estimate reads when a species was detected as when it is active, so
      a camera that detects less well at night makes a species look less active then. Nothing in a fit
      tests any of the four."
- [ ] `R/pk_fit_overlap.R`, "Diagnostics" (#181): the two counts pass from 50, and the range the estimate was
      measured to work in starts at 400 of each. A fit can pass both and run low where overlap is high: on
      one pair with a true overlap of 79.4%, the two averages at 100 and at 200. At 100 some pairs from a
      true overlap of about 65% up ran low too. Say "measured at 100 and 200", never "between 50 and 400"
- [ ] `R/pk_diag_sample.R`, the overlap paragraph: a pass says there are enough detections for the
      large-sample estimator, not that the estimate is close; link to the fit's help
- [ ] `vignettes/overlap.Rmd`: "three things" becomes four, the fourth last; "What was not tried?" gains
      detections likelier at some hours (four things become five); the
      guard on the numbers the help quotes goes in `hard-guards` or below, since a references note names lines above it
- [ ] `devtools::document()`; build the article; commit

## Phase 2: Batch 36, richness (#187, #188)

- [ ] Before building: the backlog's members re-check for batch 36, as /planning-init step 4 gives it
- [ ] `R/pk_fit_richness.R`, "What the estimate is of": the third assumption. Draft: "It also takes the
      species as told apart correctly, in a community that does not change while the survey runs. One
      detection recorded as a species the survey did not otherwise detect is a species detected in
      exactly one unit, which is what the estimate adds species from."
- [ ] `R/pk_fit_richness.R`, "The interval": iNEXT's interval starts above the species observed unless the
      estimate adds so little that rounding to 3 decimals hides it (about 0.02 of a species at the default
      level, more at a higher one), so a survey that has found every species **can** get an interval wholly
      above the truth. No copy may say that happens only where species are added: with none added iNEXT's own
      lower end can be above them too (35.639 on 35). Keep "the species not observed as log-normal (Chao
      1987) and starts above" on one line, or change its references row with it
- [ ] `R/pk_fit_richness.R`, the case where nothing is added: the normal interval is about a count **above** the
      species observed, close to it where most species were detected in many units and well above it where
      many were detected in only two (30 of 35 in exactly two: 35 to 43.5; in exactly three: 35 to 38.9);
      "It is short" goes, or says of which surveys
- [ ] `R/pk_fit_richness.R`, coverage: where no species was detected in exactly two units the form is iNEXT's
      own, which no paper read gives. Keep "Coverage is the estimator of Chao et al. (2014) for sampling
      units," on one line: a references row is anchored on it, and its claim is read again
- [ ] `R/pk_fit_richness.R`, "Diagnostics", and `R/pk_diag_sample.R`, the richness paragraph: passing both
      does not say the estimate is close, with the design of many rare species at 60 units (#188). Say it
      of that design: at 400 units of the camera spread the fits that pass are closer than all fits are
- [ ] The copies, each found by its text:
  - the comment above `richness_core()` ("so it cannot hold a truth the survey has reached")
  - `vignettes/richness.Rmd`: the third form's "is short"; "Wherever its estimate adds species"; "Why is the
    interval not iNEXT's?" ("Wherever the estimate adds species", "so is the whole interval"); "Data and
    software", which says the coverage is worked by hand from the papers' formulas
  - the richness section of the recovery notes: "By hand" (the coverage with
    none in exactly two, and the first form's standard error and upper end), and "What iNEXT's intervals did"
    ("an interval that is wholly above it", "a short normal one")
  - `CLAUDE.md`, above the conventions marker: "iNEXT's starts above them wherever its estimate adds species"
  - `data-raw/richness_range.R`, its header: the same sentence
  - `tests/testthat/test-pk_fit_richness.R`, its header (the first form's variance is Chao's with the units'
    factor as iNEXT carries it, which the test holds between the plain one by the factor and by its
    square; the coverage with none in exactly two is iNEXT's), the comment "a little above", and the name of
    the test "coverage is the paper's estimator, with and without a species seen twice"
- [ ] `vignettes/richness.Rmd`: a hidden chunk with the two iNEXT cases, and a guard on the numbers the help quotes
- [ ] Search again for each old phrase over `R/`, `man/`, `vignettes/`, `research/`, `tests/`, `data-raw/`,
      `CLAUDE.md`, `README.md` and `NEWS.md`, and give each hit left a reason in `findings.md`
- [ ] `devtools::document()`; build the article; commit

## Phase 3: Batch 36, the records that cite these lines

- [ ] Before building: the backlog's members re-check for batch 36, as /planning-init step 4 gives it
- [ ] `research/bayesian_alignment_overlap.md`: `visits_independent` read again, its anchor in the check's entry
      moved to the help's sentence on events, with the one on the fourth assumption second, its verdict as
      decided above; then each other passage that
      names #179 or #181 (the header and its status, "Where it differs", "What should change" twice, "Below
      the floor", "Is detected the same as active?", "Which of the pattern's rows
      hold here?" on `detection_even`, `sample_checks`, `detection_even`)
- [ ] `research/bayesian_alignment_richness.md`: the same for `visits_independent`, whose new
      sentence is its first anchor and the old line its second, so both stay held; and each passage that names
      #187 or #188 (header, status, "What should change" twice, the two parts on the checks and on what is
      taken as given, `interval_from_observed`, `interval_none_added` with its anchor, `sample_checks`,
      `unflagged_worse`)
- [ ] "What should change" in each file says nothing now, and which issue changed the row, as removal's does:
      the row in words, never its name in backticks, which the check reads as a row that should change
- [ ] Renumber the rows that only moved, from the check's output, one model at a time; then read every
      `file:line` in the two files' prose; set `n_pages` and `n_quotes` to what the check counts
- [ ] `research/references.csv`: each row whose line was reworded is read again; the two notes that name a
      line of these files (`vignettes/overlap.Rmd`, lines 251-253; `R/pk_fit_overlap.R`, line 18) still hold
- [ ] `research/README.md`: the rows of the two files no longer say a row should change
- [ ] `NEWS.md`: what the two help pages now say, under the development heading
- [ ] The alignment check passes on each of the two models, run by name (which writes no log); commit

## Phase 4: Checks and the pull request

- [ ] Side by side, since none reads another's output: the suite (`TESTTHAT_CPUS=4`),
      `lintr::lint_package()`, `pkgdown::check_pkgdown()`, and both articles rendered from the source tree
- [ ] The recovery bundle test passes from the source tree: no digest moved
- [ ] `/code-check branch`: every sentence written here against what defines it (the code, iNEXT's source, a
      cell of a CSV), and each copy of it
- [ ] After the review's last edit: merge `origin/main` again, and where it brought anything in, renumber and
      run the suite again. Then, tree clean, the alignment check over every model and its planted defects,
      each to its log; commit the logs, and edit no cited file after them
- [ ] The public scan over the tree; then the archive and the pull request, with `Bump: patch`

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: a sentence about the estimate, by the code or a bundle value its article
guards; a sentence about iNEXT, by the two cases run in the article; a cited line, by the alignment
check and `tests/testthat/test-references.R`; that nothing computed changed, by the recovery bundle
test, whose digest leaves comments out.
