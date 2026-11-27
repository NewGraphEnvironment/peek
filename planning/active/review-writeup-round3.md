# Review: the write-up, round 3 (#92)

## Checklist read

- code-check.md, `## Mechanisms`: the prose of all fourteen H3s read, tables skimmed: "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output" and "A guard's scope, escape hatches, and remedies" read closely; "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently" and "One fact derived twice" read for their rules. From "Rules that stand alone", "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it" from their index lines.
- code-check-r.md, code-check-shell.md, code-check-spatial.md, code-check-python.md: index lines only. Round 2's fixes change comments, prose and one inline-R sentence of the article; no code path changed. Against the article's new inline values I checked "knitr and pandoc rewrite a caption" (no caption changed) and "A duplicate knitr chunk label" (the render succeeded).

How it was checked: a clone at `d83ab38` (`/tmp/r3w/peek`), installed into a scratch library. From that install I read `recovery_multiscale.rds` (summary, flags, gof, built), `samples_multiscale.rds` (all 78 kinds, the range cells), `shared_multiscale.rds` (facts and the 24 kinds) and the four other bundles' `built`. I also read `data-raw/logs/recovery_run/20261127_i92_runs_compare_main.txt`, the starts logs and README, issue #86's body and the titles of #49 and #86 to #92, and `git show 2858c0e:` of `R/recovery-multiscale.R` and `research/recovery.md`. I rendered `vignettes/multiscale.Rmd` from the install and read it as text, and ran `data-raw/bayesian_alignment_check.R multiscale` on the clone: PASS, 37 rows. I searched for round 2's claims with line breaks folded over R/, tests/, data-raw/ (not logs/*.txt), research/, vignettes/, NEWS.md and CLAUDE.md. The enumeration's 15 new items and the six re-reads are appended to `writeup-claims-checked.md`: 203 items, 5 wrong now.

## Round 2's fixes

- `research/recovery.md`:818-826, the paragraph under "### The designs, and the rule", read in full: true. The three parts are the floor (0.8 in #11's plan, 0.96 from #68, 0.93 from #92, read on three samples, a line it says was chosen after both lines were seen, and two samples until #92, which is main's `recovery_floor_multiscale$samples`), the share (decided by the form's rule, written at #92's gate) and the range (0.3 to 0.7 on main). The header's "only the bundle's rule changed" matches the compare log.
- `R/recovery-multiscale.R`:1-8, `tests/testthat/test-recovery-multiscale.R`:3-9 and the alignment `standard_rule` row now say the three is the floor's line, chosen on results: true. **One copy was missed:** `tests/testthat/test-recovery-bundle.R`:338-339 (finding 3).
- The alignment file's "theta near its ceiling" is gone. What remains is true: sample detection is 0.936 or more in every bundle, and the half-the-sites surveys were run at psi 0.5 only.
- The public.md artifact cell is true: 962c446, 2026-11-27.
- The starts README cutover date is true: the first file is 2026-11-27.
- The article's answer now gives three reasons. **One of them is untrue** (finding 1): this is a defect inside round 2's fix.

## The mechanism

All three rounds found the same assumption. A sentence that quantifies over "what was measured", "what was tried" or "what was set by a rule" was written over the set its author had in mind: one artifact, or one list. The words reach further than that set. The guards and the enumeration's checks then read the same artifact, so they agreed with the sentence by construction (code-check.md "A proxy is not the property", and its "a sentence describing a figure is a claim about the criterion" paragraph). Here are the instances, by round:

- "only", "nine ... all of them 60 or 100 sites" (round 1): taken from the samples bundle's kinds at 60 and 100 sites; one is 40 sites, and four are outside on occupancy.
- "not tried" (round 1): taken from the floor grid; the range grid had tried more sites and more samples.
- "admits surveys no one measured: theta near its ceiling" (round 2): taken from the eight recovery designs; the form's cells at theta 0.86 were measured.
- "the three samples" among the parts set by a rule (rounds 1 and 2): taken from the plan's list of parts; `recovery_form_choose()` returns only the share.
- "occupancy had been simulated at 50% alone" (this round): taken from the bundles; #86's probe simulated 0.3 and 0.7.
- "every survey measured inside the rule meets the bar" (this round): taken from `samples_multiscale.rds`'s 31 in-rule kinds; the shared-water designs are inside the rule and miss.

Every place this assumption reaches in the write-up and the named comments, and whether it holds now:

| place | claim | holds now? |
|---|---|---|
| R/recovery-multiscale.R:1-8 | parts chosen later; the line on results | yes |
| R/recovery-multiscale.R:40-49 | the line a choice made on results | yes |
| tests/testthat/test-recovery-multiscale.R:3-9 | parts by rule; the line after both seen | yes |
| tests/testthat/test-recovery-bundle.R:338-339 | "the samples a site" among the rules' answers | **no** (finding 3) |
| data-raw/multiscale_samples.R:13-24 | floor by rule, "read on three samples (peek#92; two until then)", the form and range by rules | yes (silent on the line's provenance, claims nothing about it) |
| data-raw/logs/multiscale_samples/README.md:60-80 | "the three rules' answers" | yes |
| research/recovery.md:818-826 | three parts; the line after results | yes |
| research/recovery.md, floor section ("The rule reads one line ... made on results") | | yes |
| research/recovery.md:1301-1316, "What this does not show" | higher floor at 0.6 not measured; no design near theta's top or sample detection's floor; form at psi 0.5 alone | yes |
| research/bayesian_alignment_multiscale.md:55-57 ("What changed") | share and range "each by a rule"; "every survey measured inside the rule now meets the bar with room" | provenance yes; **the last clause no** (finding 2) |
| research/bayesian_alignment_multiscale.md:172-176 | three parts by rule; the line after both seen | yes |
| research/bayesian_alignment_multiscale.md:177-181 | "31 of the 78 the script measures"; nine outside | yes (scoped to the script) |
| research/bayesian_alignment_multiscale.md:182-184 | "admits surveys no one measured" | yes |
| research/bayesian_alignment_multiscale.md:185 | "no survey measured inside the rule misses, so it is aligned" | **no** (finding 2) |
| research/bayesian_alignment_multiscale.md:227 (`standard_rule`) | provenance; "every kind measured inside the rule meets the bar with room" | provenance yes; **the last no** (finding 2) |
| vignettes/multiscale.Rmd:363-368 (answer) | three reasons; provenance with the one choice on results | provenance yes; **reason three no** (finding 1) |
| vignettes/multiscale.Rmd:371 | "In the measurement those rules read, all 31 kinds ... meet" | yes (scoped) |
| vignettes/multiscale.Rmd:309 (chunk comment) | "every survey measured inside the conditions meets the bars"; the guard reads the samples bundle alone | the prose it guards is scoped, so the guard holds that sentence; the comment's own words are finding 2's claim |
| vignettes/multiscale.Rmd, "How many samples does a site need?" and "Over what occupancy?" ("Every survey so far has ... 50%") | the line on results; "so far" in the article's order | yes |
| vignettes/multiscale.Rmd:1602-1604 | only the higher floor untried | yes |
| NEWS.md:23 | "Each was set by a rule ... but for one choice made on their results" | yes |
| NEWS.md:23 | "Every survey measured inside the conditions meets the bars." | **no** (finding 2) |
| CLAUDE.md:33-36 | floor read on three samples; share and range "each chosen the same way" | yes (claims no rule for the line) |
| data-raw/logs/multiscale_starts/README.md:19 | cutover date | yes |

## Findings

- **[wrong]** vignettes/multiscale.Rmd:365 (rendered: "...; and occupancy had been simulated at 50% alone. So each of the three was set by a rule ...") — round 2 added this clause as the reason for the range. Occupancy had been simulated away from 50% before #92. A probe for #68's plan review ran 2,000 surveys a kind at occupancy 0.3, 0.5 and 0.7 (35 sites, two samples, site detection 0.96), and at 0.7 the site state missed its line by 2.7 Monte Carlo errors. That probe is the reason #86 gives for itself: "a probe at 0.7 missed the bar on a survey the rule calls standard" (issue #86 body; main's research/recovery.md, "Occupancy away from 0.5", which this branch removed). What was true is that no measurement (no logged run) had been made away from 0.5, which is #86's title. The value comes from `shared$psi`, the samples bundle's psi. Neither it nor any guard in the chunk can see the probe, so the clause passes its render.
  - **Rule:** code-check.md "A proxy is not the property"

- **[wrong]** NEWS.md:23 ("Every survey measured inside the conditions meets the bars."), research/bayesian_alignment_multiscale.md:57 ("every survey measured inside the rule now meets the bar with room"), :185 ("no survey measured inside the rule misses, so it is **aligned**") and :227, the `standard_rule` row ("every kind measured inside the rule meets the bar with room"). These are untrue against the shared-water measurement. Its three designs are inside the rule on every part: 80 sites, psi 0.5, theta 0.6, 0.65 and 0.3 with 5, 3 and 9 samples at every site, sample detection 0.936, site detection 0.984, 0.940 and 0.949. `tests/testthat/test-recovery-bundle.R`:394-402 asserts exactly that ("the survey each design's kinds vary is inside the rule"), and the article calls them "each inside the conditions". Yet 16 of the 24 kinds in `shared_multiscale.rds` have `meets` FALSE. For example, `balanced` at a correlation of 0.5 has a coverage of psi of 0.899, `fewer` and `rarer` at 0.75 have 0.882 and 0.877, and with all the DNA carried coverage is 0.427 and the bias +0.123. NEWS reports those misses two sentences later in the same entry, and the alignment file's own verdict at :185 rests on the claim. The 31-of-31 count holds for `samples_multiscale.rds` only. That is how the article scopes it (":371, In the measurement those rules read") and how the alignment file scopes it at :177 ("31 of the 78 the script measures"). Round 2's enumeration checked NEWS 3 and alignment 3 and 11 against that bundle alone. If sites that share water are meant to be outside the rule because they break the model's independence (`visits_independent`), the sentences have to say so. The rule as code and as tests holds them inside.
  - **Rule:** code-check.md "A proxy is not the property"

- **[wrong]** tests/testthat/test-recovery-bundle.R:338-339 — the comment says "the package's rule is their answers: the samples a site and the share of sites that must have them, and the range of occupancy". The samples a site is no rule's answer. The assertion under it, `expect_identical(rule[["samples"]], form$samples)`, holds the rule to `recovery_form_multiscale$samples`, a fixed fact (3), and `recovery_form_choose()` returns only `share`. The three is the floor's line, chosen after both lines were seen. This is the claim round 2's second finding had fixed in R/recovery-multiscale.R, research/recovery.md, the alignment row and test-recovery-multiscale.R. This copy was missed (added in ec9300d).
  - **Rule:** code-check.md "Documentation Staleness"

index, diff and changed files read from file
