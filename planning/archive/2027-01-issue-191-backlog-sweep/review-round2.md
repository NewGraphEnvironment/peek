# Review round 2: what changed since round 1, the Verified paragraph, batch 36, #196 and the script

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), "Documentation Staleness", and "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"; the other standalone headings by title only.
- `code-check-r.md`: "Numeric routines that err at their edge, and `round()`" (the claim under review is about a rounding); the other headings not read, since the diff holds no R.
- `code-check-shell.md`, `code-check-spatial.md`: no heading read; the diff has no shell script or spatial code.
- The index by its copy in the project's rules; the diff from git over the same commits; the changed files from the checkout.

## Findings

- **[severity: fragile]** planning/backlog.md:1021 (and `planning/active/backlog_edits.py`:87, #196's body, and the sentence of #187's body it came from) — "where the estimate adds little the lower end it returns is the species observed" is still false of most surveys a reader would call "little". It hits change 2 of the list since round 1, and it is the wording round 1 itself proposed. iNEXT 3.0.2, over 240 made-up surveys (20 to 200 units, one to four species detected once, 1 to 40 detected twice, two common ones):
  - the lower end equals the species observed only where the estimate adds 0.020 of a species or less (12 of 240). From 0.024 up it is above them in all 228 others;
  - `ChaoRichness(c(40, 1, rep(2, 10), 10, 12), "incidence_freq")` is 13 observed, an estimate of 13.049 and a lower end of 13.001, so an interval wholly above a community of 13. #187's example, which adds 0.02, sits at the edge of where it holds.

  Why it matters: batch 36 rewrites public help from this sentence, and the help would again say of a class of surveys what holds of a few. Fix: say it as an example and not a rule: "iNEXT rounds to three decimals, so where the estimate adds only about 0.02 of a species the lower end can be the species observed". #187's own proposal ("the first as the article has it", "it can sit wholly above the truth") is right and needs no threshold.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** planning/backlog.md:1026-1030 (and `backlog_edits.py`:94-96, #196's body) — the list of what is read again in the two alignment files is still short of what the batch makes untrue, and the sentence before it says the other rows "are renumbered". It hits change 4. On move 29's branch these also state the help as it is now, or leave open the question this batch answers:
  - overlap file: the paragraph at 148-154 ("Neither the fit's help nor the article says so (#179)"), false once the help says the fourth thing, and in prose, which the check does not anchor; the row `sample_checks` ("Whether a row should say so is Issue #181"); the summary at 52-56 and "What should change" at 217-221;
  - richness file: lines 164-165 ("The help has the first two (#187)"); the rows `sample_checks` ("Whether anything a fit holds could say so is Issue #188") and `unflagged_worse`; the summary at 45-47, line 159 and "What should change" at 231-235.

  Why it matters: the alignment check passes on all of them after the move, so nothing else would show them. Each names its issue, so one sentence closes the class without a longer list: "every row and paragraph of the two files that names #179, #181, #187 or #188 is read again".
  - **Rule:** code-check.md "Written data outlives the fix"

## The script

Run on a copy of `origin/main`'s file (0821878): it edits, a second run refuses with exit 1, and with the stand-ins replaced the result is byte-identical to `planning/backlog.md`. The only line of main's file it changes is #29's single (0.28.0 to 0.29.0). It reads before it opens for writing, and each refusal comes before the write. The closed line lands at the end of the closed section. No defect found.

## Sentences checked

### Changed since 5c68b8f

| sentence | source | result |
|---|---|---|
| the first new example of #187 holds of iNEXT's interval | run: 28 observed, 28.02, 28 to 28.998 | held |
| the second holds of the fit's, which starts at 35, where iNEXT's starts at 35.6 | run: the fit 35 to 43.547 with both checks passing; iNEXT 35.639 to 43.547 | held |
| move 22 merged after the report as #195 (0.12.0) and closed #27 | GitHub: merged 04:23:06 UTC on 2027-01-01, #27 closed a second later; `DESCRIPTION` 0.12.0 | held |
| lessons.md 3,159, and 3,215 once move 22 had merged; lessons_results.md 3,069 in both | the research check now; word counts at 5c68b8f | held |
| batch 35: 3,215 and 3,069, read after move 22 merged | the same | held |
| batch 36: iNEXT rounds, so where the estimate adds little the lower end is the species observed | run | **false as a rule**, first finding |
| batch 36: each of the two also stands outside the help, the article and the recovery notes among the places | `vignettes/richness.Rmd` 295 and 308, `research/recovery.md` 2178 to 2182 | held for both |
| batch 36: `interval_from_observed` and `interval_none_added` say what the two sentences get wrong; the second is anchored on one of them | the two rows; the check's entry, line 569; both unchanged in substance on the branch's newest local commit (117f273) | held; **not the only ones**, second finding |
| batch 40: `wi_csv_read()` is strict and takes what its messages call the file's owner; used as it stands | `R/records-wi.R`:127, `whose`, `by_hand` | held, with one exception: line 128's message for a missing file says "The bundle has no" whatever `whose` is. `pcr_file_read()` tests the path first, and a weir reader that does the same needs no edit there, so no finding |
| batch 41: why it came after move 22; `pcr_workbook_read()` reads each cell as its own type | the Moves row's wait; `R/records-pcr.R`:33-55 | held |
| closed section: #27 by move 22's pull request | as above | held |
| move 22's row ticked, batch 27 ticked with its link | came with main | held |

### The rest of the Verified paragraph

Ten bodies, #193 and #194, `96e2553`, the claims, #187's 18.0, 20.4, 33.9 and 40.3, #186's counts, the singles' reasons and the word counts of the other files were checked at round 1 and have not changed; the five word counts were read again by the research check and hold. #181's figures read again in `research/recovery.csv`: 0.75124, 0.77049, truth 0.79411, and coverages 0.8645, 0.8985: held. That nothing else is open in the organisation was not searched again.

### The rest of batch 36

| sentence | source | result |
|---|---|---|
| `?pk_fit_richness` states two of three, and leaves out the third | help, "What the estimate is of" | held |
| the help says both sentences of every survey | help, "The interval, and what has none" | held |
| #188: on four designs the fits that pass both checks average further from the truth | recovery.csv, `bias` against `bias_rest`: -14.88 and -15.75, -14.31 and -17.93, -5.53 and -6.11, -5.97 and -6.20 | held of the four #188 names. It is also so on `one_fifty`, `repeat_few` and `even`, so "four" is #188's table and not a count of all; no finding |
| the row `visits_independent` of each file says the help should change, and its anchor moves | overlap 213, richness 229; the check, 493 and 594 | held |
| `research/README.md` says each file has a row that should change | lines 24 and 25 on move 29's branch | held |
| #80 writes the richness file, so this waits on move 29 | its branch | held |

### #196 to #198

By script, each batch's title and whole text are in the umbrella's body as in the file (36 in #196, 37 and 38 in #197, 39 in #198), and GitHub's copy of #196 has the new wording. So both findings are in #196 too.

### `progress.md` and `task_plan.md`

- `progress.md`, the build's second entry: #187's sentences are "now in batch 36 with the files that hold copies of the first". The batch no longer lists those files (change 3). True when written, and a dated log entry, so no finding.
- `task_plan.md`: the report says moves 22 and 24 have no pull request, lessons.md is 3,159 words, and move 35 waits on 22. It is the report as parked, and `progress.md` records what landed since; no finding. The open boxes match what is left to do.
- Four findings at round 1: three and one, held.

Private text, in the lines added to these files since 5c68b8f: searched for home paths, env files, local addresses, ports and email addresses; none found.
