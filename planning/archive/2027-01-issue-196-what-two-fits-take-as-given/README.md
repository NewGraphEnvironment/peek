# What two fits take as given, and what their checks cannot see (#196)

## Outcome

The help of `pk_fit_overlap()` and `pk_fit_richness()` now states everything each estimate takes as
given (#179, #187), and says that a fit can pass both of its checks and still be far from the truth
(#181, #188), as the owner chose over a new row in every fit and over a measurement first. The
sentences about iNEXT's interval and sample coverage that were said of every survey are said of those
they hold of, in the help, the article, the recovery notes, the tests' header and the comments; the
two alignment files were read again and no row of theirs should change now. Nothing a fit computes
changed, so no logged run and no mutation table were owed. What was learned: a sentence that gives
where an effect starts has to name the bar it was read by, and its guard has to read every case it
covers (`research/lessons_results.md`, "Articles, write-ups and their review").

## Measurement

- iNEXT 3.0.2 hides, by rounding to 3 decimals, that its interval starts above the species observed
  where the estimate adds about 0.02 of a species or less at a level of 0.95 (0.008 at 0.8, 0.1 at
  0.999). The help had said an interval always starts above where species are added.
- With no species added and 30 of 35 species each in exactly two of 200 units, iNEXT's interval runs
  from 35.639 to 43.547. The help had called that interval short.
- At 100 detections of each species, 9 of the 45 pairs of activity patterns simulated average more
  than 2 percentage points low, the lowest at a true overlap of 65.4%. The first wording gave 65% as
  where running low begins; pairs below it run low by less, and the sentence now names the bar.
- The plan called one form of the sample coverage iNEXT's own. The paper's table gives one form, and
  two of its appendices were not read, so the help says only that the table does not give the other.

## Evidence

- `data-raw/logs/bayesian_alignment/20270102_i196_*`: the alignment check on all five models, and its
  127 planted defects, each failing as expected.
- `review-round*.md`: three review rounds, the last a walk of the 124 sentences and code chunks the
  branch wrote or changed.

Closed by: the pull request for branch 196-backlog-move-31-what-two-fits-take-as-gi
