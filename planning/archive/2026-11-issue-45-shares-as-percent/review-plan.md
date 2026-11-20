# Plan review for #45 (Plan agent, 2026-11-20, background beside Phase 2)

Findings in the reviewer's numbering, with the verdict after probing each against the tree.

| # | kind | finding | verdict |
|---|---|---|---|
| 1 | Blocker | calibration "as a percent" is a gap written as %; show `mean` and `mean - calibration` (R/recovery.R:167-170) side by side, worst row by `which.max(abs(calibration))`, guard the share in [0,1] | taken |
| 2-3 | Gap | "95 times in 100", "94 to 97 times", "95 surveys of 100" are "N in M" shares | taken: 95%, 94% to 97% |
| 4 | Gap | gof "about 1 survey in 20" | taken: "about 5%", guard restated |
| 5 | Gap | hard-table caption says "Bias and coverage" | taken |
| 6 | Gap | "rest" estimate is `truth + bias_rest`, valid only for one true psi | taken: guard `length(f$low_p$psi) == 1` |
| 7 | Gap | "stuck at 0 or 1", "a probability of 1", "an occupancy of 1" | taken: 0% / 100% (three already done) |
| 8 | Gap | records.Rmd:80-81 prints `truth$psi`, `truth$p` as 0.6, 0.3 | taken, with the fortnight sentence |
| 9 | Gap | `%in% 1:10` guard existed for `number_words` | already done (bar_pts) |
| 10 | Gap | `b$bar == 0.02, coverage == 0.9` guard stale | taken: removed, words now computed |
| 11 | Gap | old axis-limit guard; new "within limits" guard vacuous | already done: closure and covariate layout guarded; add closure order |
| 12 | Gap | bias-example comment in decimals | already done (guard removed with the decimal example) |
| 13 | Gap | the dot hides the circle when the gap is under 1 | taken: larger open circle, smaller dot, caption says so |
| 14 | Gap | the ±2 band cannot be seen | taken: the caption does not claim it |
| 15 | Gap | closure labels keyed on gap units | already done: labels dropped, caption names the order |
| 16 | Gap | legend for truth versus estimate | already done (shape legend) |
| 17 | Gap | `scales` not in Suggests | already done: own label function |
| 18 | Assumption | 26.9% is not a whole percent for the worked bound | already done: worked on 50% and 15%, guarded |
| 19 | Assumption | state-recovery precision | taken: one decimal, as inside the range |
| 20 | Assumption | "what they add up to" undefined | already done: sentence written, rates guarded |
| 21 | Assumption | 1 − 0.7^5 in percents | already done |
| 22 | Acceptance | grep whitelist; strip-and-count method | method is `scratchpad/count.R` (rendered HTML, `pre`/refs removed, p/li/td/th/caption/h text, words); the grep names the version and date as allowed |
| 23 | Acceptance | new `stopifnot()` shown red by hand | taken: Phase 3 item, recorded in progress.md |
| 24 | Acceptance | Phase 1 box | ticked in 05b64ff |
| 25 | Ordering | before counts from HEAD before edits | done before any article edit |
| 26 | Ordering | remove `signed()` after its callers | taken: the hard table's call goes in this phase |
| 27 | Scope | README.md:30-31 "6 in 10", "3 times in 10" | taken: same reader (pkgdown home), two words |
| 28 | Scope | `data-raw/recovery_tables.R` `signed()` and research tables | out of scope: research documents, not articles |
