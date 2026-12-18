# Code-check round 1, branch `142-backlog-sweep-2026-12-18` against `origin/main` (9b3d87d)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms`, table rows skipped; "Documentation Staleness" from the index. Not read: the other 25 headings under "Rules that stand alone", "Security" and "Spreadsheets and PDFs" (no shape this diff uses).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read in full. The diff is Markdown prose with one R snippet in `findings.md` that I re-ran as written. No R, shell or spatial heading names a tool or pattern the diff uses, so all headings in those three files went unread.
- I read the index, the diff and the changed files from file.

## What was verified (read-only)

- Frozen set: it matches the live open-issue list (33 numbers, the same set). `backlog_moves.sh unplaced` on the file names only #142. `backlog_moves.sh list` parses the table, and the two new singles bullets have the `- #N: ...` form.
- Nothing under `R/`, `tests/`, `vignettes/` or `data-raw/` changed between `711c941` and `9b3d87d`.
- `check_terms()` sits at `R/utils.R:60` and refuses `|`. `pk_fit_occupancy.R:197-198` calls it on both formulas, and multiscale calls it too.
- `recovery_code_digest()` parses with `keep.source = FALSE`, so help text alone does not move it. `R/utils.R` is in all five models' sources. `records_steps` lives in `R/records-columns.R`, which no model lists.
- The claims #137 names are still at `research/boundary.md:74-75` and `:80`, `CLAUDE.md:309` and `research/dependencies.md:16` and `:310` on main. They are still on #136's head `7519a47`, which edits all three files.
- PRs #128 and #136 are both open and `dirty`. `git merge-tree` shows conflicts in NEWS.md and research/lessons.md for #128, and in research/lessons.md only for #136. #128 closes #121 and #136 fixes #15.
- unmarked on CRAN is 1.5.2. `research_check.sh` gives the same five FLAG word counts as the paragraph.
- `research/dependencies.md`'s verdicts on ubms and spOccupancy match what the branch says of them.
- #137 and #139 have 0 comments. #139's body now holds the drafted text word for word.
- I re-ran the findings.md simulation as written. It gave the same output: 0.598 / 0.116 / 0.741 / 0.195 / 1.081, coverage 0.55 and 0.95, spread 0.144 and 0.183.
- No home path, host, private repo name or client appears in the diff.

## Findings

- **[severity: fragile]** planning/backlog.md:105-109 (the new `**Verified:**` paragraph), and the same claim in #139's body, option 4, as drafted in planning/active/findings.md "#139's body, as drafted". The paragraph says "#139's premise holds". It offers as evidence that the plain fit's 95% interval "covered the truth in 55%" against 95% with the random intercept. #139's premise is that intervals on a place covariate come out **too narrow**. The measurement does not separate that from a different estimand.
  - The truth 0.8 is the conditional (place-specific) slope. A fit that leaves the place out estimates an attenuated, population-averaged slope.
  - Its own table shows most of the coverage loss comes from that shift, not from narrow intervals. The mean estimate is 0.598 against 0.8, while the mean standard error is 0.116 against a spread of 0.144 (ratio 0.81).
  - With that ratio and no shift, coverage would be about 89% (|Z| < 1.96 × 0.81). The 55% comes mostly from the 0.2 gap between estimands.
  - The random-intercept fit also averages below the truth (0.741). Its 95% rests on a standard error 1.7 times wider.
  - The owner reads this at #139's gate to choose between a random intercept, a hand-off and a refusal. The backlog paragraph quotes the 55%/95% pair as the premise's proof and does not give the two averages.
  - #139's body gives the averages and hedges "no coverage to quote". It still presents 55% as the plain fit's interval failure.
  - Fix: state what was shown. The left-out fit's slope averaged 0.60 against a place-level 0.8, and its standard error ran about 20% under its spread. Or drop "premise holds" for the coverage pair.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** planning/backlog.md:456 (the new `- #137:` bullet). The bullet lists the files in the order `research/boundary.md`, `research/dependencies.md`, `CLAUDE.md`. It then says #136 "rewrites the paragraph around the third claim". Read in the bullet's own order, the third claim is `CLAUDE.md`'s.
  - #136's diff leaves that sentence and its paragraph untouched. `CLAUDE.md:309` reads the same on `7519a47`, and #136's only `CLAUDE.md` hunk is at line 320, in the Boundary section.
  - The paragraph #136 rewrites is `research/dependencies.md`'s "What was decided", around "two dependencies now". That is the third claim only in #137's own order.
  - The bullet's remedy ("each is read again on `main` first") limits the harm. Still, the pointer sends the #137 session to the wrong file to look for #136's rewrite.
  - Fix: name the file ("the paragraph around the `research/dependencies.md` claim").
  - **Rule:** none
