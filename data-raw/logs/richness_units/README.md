# Repeat visits: a visit as the unit, or a site

Logs of what `pk_fit_richness()` gives where the same sites are visited again, with each visit
counted as a unit and with each site's visits pooled into one.

- **What produced these.** `data-raw/richness_units.R` simulates 2,000 surveys of each of the two
  designs of the recovery run that visit sites again (60 and 15 sites, 10 visits each, the camera
  spread's 30 species) and fits every survey both ways. It prints, for each design and form, the
  average estimate, how much one estimate varies, how often the pooled one is the closer, how often
  the interval holds the truth and its width, the share of fits a check failed on, and the
  coverage estimate against each survey's own, then its visits-as-units averages beside the
  recovery run's. It writes `inst/vignette-data/units_richness.rds`, which the model's article
  reads.
- **The question it answers.** What `pk_history_matrix()` making each site one unit does to the
  estimate (peek#59), where the estimate takes units as independent and visits to a site are not.
- **The filename.** `yyyymmdd_i<N>_richness_units_pooled.txt`: the UTC date the run started, the
  issue of the branch it was made on, the script, and the form it compares with the recovery run's.
- **Why they are kept.** Each is the contemporaneous record of a measurement: the commit it ran at,
  the machine, and every number `research/recovery_richness.md` states from it.

Naming: `yyyymmdd_i<N>_noun_verb-detail_target.ext` from 2026-12-26, the first file here. Which run
the bundle is from is in the bundle itself (`built$commit`, `built$date`).
