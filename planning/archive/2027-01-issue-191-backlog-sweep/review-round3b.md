# Review round 3, share b: the enumeration of batches 37 and 38 (U095 to U205)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under "Mechanisms", table rows skipped, and "Documentation Staleness"; its other headings not read beyond their index lines.
- `code-check-r.md`, `code-check-shell.md`, `code-check-spatial.md`: no section read whole, 0 headings each, since this share is prose, paths and counts and holds no code of theirs.
- index, diff and changed files read from file in part: the index by its copy in the project's rules, which leaves out the headings no review has applied; the diff's first 1,260 lines and its plan's last part, not the plan's second copy of batches 37 to 39; of `planning/backlog.md`, batches 36 to 41 and the rows of moves 27 to 35 and of batches 36 to 38, from the checkout at c079c49. Its older passes were not read.
- The diff holds the earlier review files, so their text was on screen. No verdict below is taken from one: each was read or run from the source named.

## Findings

- **[severity: fragile]** planning/backlog.md:1051 (and :1074; `planning/active/backlog_edits.py`:117 and 140; `planning/active/task_plan.md`:196; #197's body) — "the second part adds a hard design for **each such thing**" is three of four. By the article (`vignettes/overlap.Rmd`:248-257) and batch 36's own count, the estimate takes four things as given: each detection its own event; one pattern over the places and dates; times of day that are the ones that matter to the animals, read against the sun; and, stated nowhere yet, a species as likely to be detected at one hour as another. The three designs named are for the first, second and fourth. Nothing is planned for the third, and nothing says it is left out.
  - Why it matters: the done-when asks that the article say "how far each thing matters". Move 31 adds the fourth to the article's list (#179), so a session either cannot meet it or ticks it with one unmeasured, and the gate never asks whether the sun's shift is measured, folded into the pooled design (dates as well as places) or left out. #180's item 2 has the same "each thing", with the same three examples.
  - Fix: name the gap, as "a hard design for three of the four", and put the third in the gate or under what stays untried; the done-when then says "each of the three".
  - Not one of the changes listed since rounds 1 and 2. Mechanism: a universal over a list kept in another place, not walked.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1049 (and `backlog_edits.py`:115; `task_plan.md`:194; #197's body) — "four of the 45 pairs of patterns the smoothing constant was **chosen on**". It was chosen on 25. All 45 were run, and the 20 outside a true overlap of 0.4 to 0.8 "are run and reported, and choose nothing" (`R/recovery-overlap.R`:17-19). The bundle has 45 pairs and 25 in range, and the four designs are among the 25. #180's body and the alignment row `tuned_on_patterns` both make the distinction; the batch lost it.
  - Why it matters: the first part is about which patterns the tuning saw, and its rule and its article sentence are written from this line, so the wrong number goes to a public page.
  - Fix: "four of the 25 pairs the smoothing constant was chosen on, of 45 run".
  - Not one of the changes listed since rounds 1 and 2. Mechanism: a count shortened from its source with its condition dropped.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1102-1103 (and `backlog_edits.py`:168-169; `task_plan.md`:251-252; #197's body) — the done-when says the article's list of what was not tried no longer names misnamed species or a changing community, and leaves out the item the batch's first design answers. That list opens (`vignettes/richness.Rmd`:920) "No survey here has units of different sizes, such as cameras left out for different lengths of time". A design where half the units detect every species at a fraction of the other half's chance is such a survey, or near enough that the sentence cannot stand as it is. #189 puts the two together itself: under one chance of detection in any unit it cites the recovery notes' "units of unequal effort are not measured".
  - Why it matters: met to the letter, the done-when leaves the article saying no survey has what its new table shows. No guard holds that sentence. The notes have it twice on move 26's branch (`recovery_richness.md`:336 and `recovery.md`, "What this does not show"), both on the Touches line.
  - Fix: add "units of different sizes" to the done-when, or "reworded", since sites visited an unequal number of times stay untried.
  - Not one of the changes listed since rounds 1 and 2. Mechanism: three designs, two of their sentences listed.
  - **Rule:** code-check.md "Documentation Staleness"

## Files the work would change that Touches lacks

No certain one in either batch.

- **Searched:** every tracked file naming a design, `recovery_designs`, a bundle, a run or a count of designs, in `R/`, `tests/`, `data-raw/`, `research/`, `vignettes/`, `man/`, `README.md`, `_pkgdown.yml`, `DESCRIPTION` and `CLAUDE.md`, and the files pull requests changed when the last run with a bundle was added (`data-raw/richness_units.R`).
- **One that depends on the plan, batch 37:** `data-raw/runs_compare.R`. Its `keys` list says what defines a row of a bundle whose table has no `design` column, and the commit that added the units run (332575c) edited it with `data-raw/runs_list.tsv`. A patterns table keyed on two patterns would print "with no key to match them". It is no finding: the smoothing and range bundles have no entry either, and a table with a `design` column needs none.
- **Need nothing:** `data-raw/overlap_interval.R`, `data-raw/recovery_run.R` and `tests/testthat/helper-recovery.R` walk the designs or take a name; `data-raw/richness_units.R` names its two designs; `data-raw/runs_launch.sh` and `runs_collect.sh` read the list; `DESCRIPTION`'s `start-first` already has the three test files.

## #197 against the file

By script: batch 37's and batch 38's titles and whole text (Touches to Members) are in `is/197.md` character for character, 4,162 and 2,824 characters. Its two "Why here" lines are the Order rows' last cells, its wait is the Moves row's, and its two members' titles are GitHub's. The body on GitHub equals the saved one. So each finding above is in #197 too.

## The units

"No claim" is a lead-in, a plan or a question. Paths were tested by script.

| units | source opened | result |
|---|---|---|
| U095, U096 | heading and title; the same title in #197's body, by script | held |
| U097 | `planning/backlog.md` Moves row 32, #197, batches 37 and 38; #197 is open | held |
| U098, U099, U100, U101, U102, U103, U108, U109, U110, U111, U112, U113, U114, U115, U116, U117, U118, U119, U120, U121, U122, U123, U124, U125, U126, U129, U130, U131, U132, U133, U134, U135, U136 | each path tested in the checkout: there | held |
| U104, U105, U106, U107 | each "a new" path tested in the checkout and the four folders of `br2/`: in none | held |
| U127, U128 | not in the checkout; `br2/65/research/recovery_overlap.md` and `recovery_guards.md` are there (move 26, open) | held |
| U137 | #180, "Proposed Solution", items 1 and 2 | held |
| U138 | `R/recovery-overlap.R`:17-19, 34 and 133-138; the smoothing bundle: 45 pairs run, 25 in range, and the rule reads those 25 alone. The four designs' pairs are all among the 25. The new patterns, the range and 400 detections: #180, item 1 | **false** in "the 45 pairs ... the smoothing constant was chosen on"; the rest held |
| U139 | the nine designs in `R/recovery-overlap.R`: none breaks one, held. "Each such thing": walked against `vignettes/overlap.Rmd`:248-257 and batch 36's count of four things | **false** in "each such thing": three of four |
| U140 | #180, last paragraph of its proposal, for the smoothing; the rest is a plan | held |
| U141 | lead-in | no claim |
| U142 | `R/recovery.R`:289-293 with `tests/testthat/test-recovery-bundle.R`:27, 515 and 746 (three digests); the three bundles' `built$machine`, all the M4 Max; logs of 2026-12-02: 16:49:38 to 18:14:53, 17:46:06 and 17:57:04, which is 85, 56 and 67 minutes, all started together | held |
| U143 | a plan; `CLAUDE.md`, the logged run before the mutation table | no claim |
| U144 | batch 36's gate: a row or a note is #181's option, and overlap's; the check's method is in `R/pk_fit_overlap.R`:425, in overlap's digests alone. The wait: Moves row 32 | held |
| U145 | counted: a design inside the range, the counts, the help's sentence, the two parts. Four | held |
| U146 | `tests/testthat/test-recovery-overlap-designs.R`:37 and 48-54; `vignettes/overlap.Rmd`:688; `tests/testthat/test-recovery-occupancy.R`:44-57 | held |
| U147 | the places of U148 | held |
| U148 | `vignettes/overlap.Rmd`:55 (4 and 5) and 72 (ten words, 9 designs and 3 more is 12); the design test:5-6; `research/public.md`:20; `br2/65/research/recovery.md`, the files table, "4 and 5"; `research/bayesian_alignment_overlap.md`:202, "Five hard designs". Looked for others in `R/`, `tests/`, `data-raw/`, `research/`, `vignettes/`, `README.md`: the row `tuned_on_patterns` (four standard) and the list of hard names in `tests/testthat/test-recovery-overlap.R`, both in files on Touches | held |
| U149 | `man/pk_fit_overlap.Rd`, Details, "at 1.5 every pair simulated ... averaged within 0.02"; the bundle's largest at 400 is 0.0131 | held |
| U150 | #180: both parts add to `R/recovery-overlap.R`; the gate has a separate question for each. (Split, each pull request changes that file, so the three runs are made twice; the batch does not say so) | held |
| U151 | a permission | no claim |
| U152 | `data-raw/overlap_interval.R`:56 and 88 run every standard design and the rule reads them all; `overlap_interval` is what a fit returns | held |
| U153, U154, U156 | questions for the gate | no claim |
| U155 | `recovery_designs_overlap()`'s `simulate` is inside the design and not exported; `pk_sim_overlap(n_a, n_b, a, b)` has no such argument | held |
| U157 | the list is at `vignettes/overlap.Rmd`:747-748 and names both, held; "how far each thing matters" rests on U139 | held but for "each thing", first finding |
| U158, U159 | Order row 37; #197's members; #180 open, its last line names move 32 and batch 37 | held |
| U160, U161 | heading and title; the same in #197's body, by script | held |
| U162 | Moves row 32 | held |
| U163, U164, U165, U166, U167, U168, U169, U170, U171, U172, U173, U174, U175, U176, U177, U178, U179, U180, U181, U182, U185, U187, U188, U189, U190, U191, U192 | each path tested in the checkout: there | held |
| U183, U184 | not in the checkout; both in `br2/65/research/` | held |
| U186 | not in the checkout; in `br2/80/research/` (move 29, open) | held |
| U193 | #189, "Proposed Solution", items 1 to 3: three, as worded | held |
| U194 | `vignettes/richness.Rmd`:314-322, the three things; the thirteen designs: `richness_survey()` gives every unit one chance a species; designs 2 and 3 against the third thing's two halves | held |
| U195 | `R/recovery.R`:294-298 with `test-recovery-bundle.R`:27, 579 and 667 (three digests); logs: 16:49:38 to 17:03:58 and 17:54:50 (14 and 65 minutes), 15:41:50 to 15:42:26 on 2026-12-26 (36 s) | held |
| U196 | `vignettes/richness.Rmd`:58 (3 and 10), 931 (13) and 74-75 (thirteen words) | held |
| U197 | `research/public.md`:21, "10 hard designs"; `br2/65/research/recovery.md`, "3 and 10"; `br2/80/research/bayesian_alignment_richness.md`:220, "Ten hard designs" | held |
| U198 | `vignettes/richness.Rmd`:785-786, `%in% 1:2` over every hard design; `test-recovery-richness-designs.R`, "every standard design meets the rule", a line for each of the ten; occupancy's as U146 | held |
| U199 | `data-raw/bayesian_alignment_check-model.R`:452-479: every default of an exported function in a model's files, `NULL` aside | held |
| U200, U201 | questions for the gate | no claim |
| U202 | the design's `simulate` is not exported; `pk_sim_richness(n_species, n_site, n_visit, psi, p)` has no such argument | held |
| U203 | the list is at `vignettes/richness.Rmd`:920-924 and names both, held; but it names one more thing these designs change | **short of one**, third finding |
| U204, U205 | Order row 38; #197's members; #189 open, its last line names move 32 and batch 38 | held |

Units: 111 given, 111 in the table, none left (the script that wrote this table refuses a missing or repeated number). Not held: U138, U139 and U203, and U157 through U139.

Private text in batches 37 and 38 and #197: searched for home paths, hosts, addresses, env files and private repositories; nothing found.
