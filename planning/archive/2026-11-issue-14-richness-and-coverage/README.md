## Outcome

Richness and sample coverage, peek's fifth estimate and the second with no likelihood: how
many species the community a set of units samples holds, and how complete the sample is.
`pk_sim_richness()` draws presence at each site and detection on each visit from known
values, and records two truths: the community (every species with some chance of detection
in a unit) and the species present at the sampled sites. `pk_fit_richness()` wraps iNEXT
3.0.2 (in `Suggests`): richness from `ChaoRichness()`, its interval running from the species
observed to iNEXT's upper end, and sample coverage from `estimateD()` with no interval. One
sample check, `seen_twice`, fails where the estimate falls back on the species seen once
alone; the coverage check fails under 0.9. Thirteen recovery designs run live, 71 mutation
rows, logged runs on the M4 Max, a section of `research/recovery.md` and an article
(`vignettes/richness.Rmd`). Records to the species x units matrix was split out as #59.

What the gate assumed and the prototype overturned, each taken to the owner by question
before a recovery test: that Chao's estimate is a lower bound (it runs 2 to 4% above the
truth from about 150 units), that iNEXT's richness interval could be reported (it starts
above the species observed, so a survey that has found every species cannot hold the truth:
0.611 at 1,000 units), and that iNEXT's coverage interval holds a survey's own coverage (0.70
to 0.78). The bar for a lower bound was withdrawn for a count's bar, the interval's lower end
was replaced, coverage lost its interval, and the standard range was chosen by a rule the
owner approved before its run: 600 to 2,000 units of the camera spread. Read as written that
rule excluded 400 units by half a Monte Carlo error, where the exploratory runs had pointed to
about 150; the floor of 150 is the owner's alone to take (decision 25).

## Measurement

- **Against the papers and iNEXT** (`tests/testthat/test-pk_fit_richness.R`): each of the
  estimate's three forms and the coverage's two written out by hand, agreeing to a relative
  1e-4 for richness (1e-3 for the standard errors iNEXT rounds) and 1e-12 for coverage; equal
  to `ChaoRichness()` number for number and to `DataInfo()` at its 4 decimals.
- **The prototype** (1,000 surveys of each design first written): iNEXT's richness interval
  0.85 to 0.92 up to 250 units, 0.61 at 1,000; the estimate 2 to 4% high from 150 to 1,000
  units, by up to 12 Monte Carlo errors; iNEXT's coverage interval 0.74 to 0.78 against a
  survey's own coverage.
- **The range run** (2,000 surveys a spread and size, eight sizes, four spreads; made three
  times on the M1 Max and again on the M4 Max with the same cells): the camera spread inside
  at 150, 250, 600, 1,000 and 2,000; 400 is 4.2% high, half an error short of the two to
  spare, so the floor is 600 (3.5 errors inside on the mean, 10 on the interval). The second
  camera spread would have chosen the same floor. The coverage estimate is within 0.0003 of the
  surveys' own coverage in every cell of the camera spread, and 0.0067 off at its worst (equal
  detection at 60 units).
- **The sample check:** first two rows, one each for the species seen once and twice; the
  range run showed them failing on the best surveys (with equal detection, in every survey
  from 600 units, each estimated exactly), so one row is kept (decision 27).
- **The logged run** (2,000 surveys a design, M4 Max, `050c61d`): the three standard designs
  meet the bar, richness 3.5%, 1.9% and 0.2% high, its interval holding the truth in 0.949,
  0.964 and 0.967; coverage 0.000 off at three decimals. Outside: `sixty` 18% low, `few_units` 48% low,
  `many_rare` 50% low, `repeat_few` 19% low, `many_rare_400` 16% high. The other four models'
  rows came back identical in every column they had, and the three choices made by rule
  (overlap's smoothing and interval, richness's range) unchanged.
- **The nine logged runs side by side on the M4 Max:** 42 minutes.
- **The mutation table:** 536 of 536 noticed at `115ab9c` in 4 hours 10 minutes on the M4
  Max; 420 of 436 tests red. Of the 16 not, 14 have the reasons earlier models gave, and two
  were richness's with none: each got a row, both noticed by id at `51552a4`. Running the 67
  new rows by id first found one the table would have found hours later. The table's time is
  uneven (50 rows on two live files took about 90% of it), so an end estimated from its
  progress was hours late; #63 asks to run its rows side by side.
- **The suite:** `devtools::check()` 27 minutes 48 seconds on the M1 Max (26 of them tests),
  0 errors, 0 warnings, 1 note (the clock); the live richness file adds 78 s.
- **Code review:** five rounds and an enumeration (`review-verdict.md`). Round 1 found the
  code defects; rounds 2 to 5 found prose claiming more than its guard held, and one article
  guard, written as a fix, that held at the logged seed only and would have stopped the build
  at 6 of 24 seeds.
- **A weakness left to the owner, unmeasured by any kept script:** where iNEXT's estimate adds
  no species, the upper end is iNEXT's short normal one. Round 1 measured that branch in
  0.022, 0.105 and 0.760 of fits at 600, 1,000 and 2,000 units, and among those fits whose
  survey had missed a species the interval held the truth in 0.18, 0.65 and 0.51. The bar
  holds overall.

## Evidence

- `data-raw/logs/richness_range/20261123_i14_*`: the range run and its three repeats.
- `data-raw/logs/recovery_run/20261123_i14_*`: the five logged recovery runs and the mutation table.
- `data-raw/logs/overlap_smoothing/20261123_i14_*`, `data-raw/logs/overlap_interval/20261123_i14_*`,
  `data-raw/logs/multiscale_samples/20261123_i14_*`, `data-raw/logs/bayesian_alignment/20261123_i14_*`.
- `research/recovery.md`, "Richness and coverage"; `research/recovery_range.csv`,
  `research/recovery*.csv`; `research/dependencies.md`.

## Owed

- An issue in the first-user repo, drafted and shown: `wi_models.R` moves from `iNEXT::iNEXT()` to
  `pk_fit_richness()`. With it the fish-detection course file; its units are site-years or
  site-seasons taken as independent, its sets have 565 and 1,255 units (the first under the
  floor of 600), and `AsyEst`'s symmetric interval went below the species observed on a test
  survey.
- The follow-up issue for the review against the two books (decision 17), drafted and
  shown: richness added to the alignment check's `models`, joining move 4 (#69).
- Move 2 (#67) in `planning/backlog.md` on `main` waits on this pull request: its state is
  rewritten to `**waiting** on PR #N` once the PR is open.

Closed by: the pull request for #14 (merge pending)
