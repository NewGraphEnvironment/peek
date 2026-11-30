# peek#93: occupancy's search on a form, what the references read left, and removal's checks

## Outcome

Backlog move 8, three batches and six issues in one pull request. Batch 9 (#85): the occupancy fit
searches each design of two or more independent columns on the orthogonal form multi-scale
occupancy uses (`design_search()`, moved to `R/utils.R` and shared), with the map back kept in the
frame a goodness-of-fit refit is handed; where a design is on a form the whole fit hands `optim()`
a relative tolerance of 1e-12 (owner's decision 14, asked when the prototype missed #85's rule as
written). Batch 10: `cited_keys()` reads a key in a chunk's strings, a caption's (#76), and four
statements were reworded to their page (#74). Batch 12: removal's goodness-of-fit skip reads the
catch before the passes (#98); its `optimiser` row is not run, with its reason
(`convergence$not_run`, #95); and a hard design, `p_differs`, with a rule written before its run
(`recovery_verdict_p_differs()`), measured capture that differs among sites: the rule said a
second statistic is worth having, filed as #105 (#96). Every bundle was rebuilt on the Apple M4
Max; only occupancy's three designs with two or more columns and removal's checks and new design
moved, as said beforehand. Learned (CLAUDE.md, "What peek#93 added"): a rule held to an independent
search measures that search too; two searches agree on coefficients only to about 1e-6; a seed
chosen on a fit that stopped short can stop showing its case; never edit a script a run is reading;
state what a reader reads once, by its rule; a login shell over ssh corrupts a tar stream.

## Measurement

- #85's prototype, 120 surveys (150 sites, 5 visits, x around 30): on the form at unmarked's default
  tolerance, `x + I(x^2)` short of the likelihood's top by more than 1e-6 in 31 of the 103 surveys
  where `poly(x, 2)` fails no check (largest 8.8e-4), against 1.3e-3 for unmarked on `poly`'s own
  columns; with `reltol = 1e-12`, within 2.0e-10 on all 103, measured again on the fit as shipped.
  Today's fit was short by up to 5.96. Neither kind still searched as written came back short and
  silent: `~ 0 + x` within 1.4e-4 of a rescaled fit, a spread of 1e-4 of the mean failing the
  Hessian check in 120 of 120.
- Tests held to unmarked called directly: twenty re-toleranced to measured values (1e-5 or 5e-5,
  measured 3.4e-9 to 7.1e-6); two surveys reseeded; a separation's headline row not held.
- Occupancy's logged run: `covariates` and `falling_p_by_pass` moved by under 1e-5 in the summary;
  `split`'s `boundary: psi` 0.658 to 0.766, `optimiser` 0.949 to 0.992, `hessian` 0 to 0.008; its
  hard-case limit re-set from 0.8 to 0.85 (2.5 to 6.3 Monte Carlo errors).
- `p_differs`, 2,000 surveys: abundance 28.9 where the truth is 40 at p 0.3 (coverage 12.5%), 42.8
  at p 0.7 (66.4%), no flag; the rule's four numbers all miss, by 22 to 409 Monte Carlo errors.
- `cited_keys()` held to R's parser over every R chunk of the seven articles: 2,842 lines, all
  1,701 string constants found, more read on 78 comment lines, none a key.
- References: five rows to `supports`, 125 of 125 held to page and quote. Digests unmoved by #74.
- Runs: eleven side by side on the M4 Max in 2 hours 51 minutes, beside another session's job; the whole
  mutation table, 693 of 693 noticed, 3 hours 46 minutes; the alignment check passes on three
  models, 118 of 118 planted defects.
- Review: code, three rounds ending on the enumeration against R's parser; write-up, rounds 4 to 7
  ending on two enumerations (15 moved cells; 373 sentences, `review-sentences.csv`); round 8 on
  the fix for CI's one failure (871fd18) and round 9 on the articles' edit of "pass" (eb510b6),
  both clean; nine rounds in all (`review-verdict.md`).
- Wrong turns kept: the 1e-6 rule against a noisy reference; the mutation script edited mid-run,
  twice; `write.csv()` churning the references record; a tar stream through a login shell; a
  waiter started with a trailing `&` and removed; a made-up test case with a wrong miss; hand lists
  of what the caption reader reads, wrong three rounds running.

## Evidence

`data-raw/logs/recovery_run/2026112*_i93_*`, `data-raw/logs/multiscale_samples/20261127_i93_*`,
`data-raw/logs/multiscale_shared/20261127_i93_*`, `data-raw/logs/multiscale_starts/20261127_i93_*`,
`data-raw/logs/overlap_smoothing/20261127_i93_*`, `data-raw/logs/overlap_interval/20261127_i93_*`,
`data-raw/logs/richness_range/20261127_i93_*`, `data-raw/logs/references/20261127_i93_*`,
`data-raw/logs/bayesian_alignment/20261128_i93_*`; the prototype's code and output in `findings.md`.

## Owed

- The penalised-fit table measured again on the form, and which coefficients its penalty acts on: move 5's (#70), whose body carries it.
- The second goodness-of-fit statistic for removal, if #96's rule says it is worth having: the issue filed in Phase 4, placed by the next `/backlog-sweep`. The rule said so: #105.

Closed by: the pull request for #93.
