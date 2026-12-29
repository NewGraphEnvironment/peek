## Checklist read

- `code-check-python.md`: in full (11 headings).
- `code-check.md`: the prose of all 14 headings under Mechanisms, tables skipped, and "Documentation Staleness"; 24 of 39 not read.
- `code-check-shell.md`: "`gh` CLI", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring `--jq`", "`a && b || c` runs `c` when any step before the `||` fails", "A failed `cd` lets every later command run in the directory you were already in", "A failed `git fetch` leaves the comparison you make next reading stale refs", "`grep -c` prints the count AND exits 1 when it is zero"; 73 of 79 not read.
- `code-check-r.md`: none; 142 not read (the diff holds no R).
- `code-check-spatial.md`: none; 103 not read (nothing spatial).

index, diff and changed files read from file

## Findings

- **[severity: bug]** planning/backlog.md:226 — "the first-user repo has an open issue on very large c-hat values, which batch 24 answers" no longer holds. Read through the API on 2026-12-29, the issue there on that subject was closed as completed on 2026-12-28, before this paragraph was committed. Its body records what was found and names #166 as filed here, so batch 24 is not what answers it. The build's re-read covered peek's frozen issues only, so it missed this. A session planning move 20 would look for an open issue to answer or link, and would miss that the work there is finished. Say that it was open on 2026-12-27 and has since closed, with #166 as what it left here, or cut the clause. The same text is in `planning/active/backlog_edits.py`, which `task_plan.md` and `findings.md` call the one copy, and the record is in `planning/active/findings.md` ("Other repos' open work").
  - **Rule:** code-check.md "Written data outlives the fix"
- **[severity: fragile]** planning/active/progress.md:35 — kind: a repo's bare name, where `CLAUDE.md` (lines 65 to 67, above the marker) asks for its role. The exception for `planning/` is in pull request #169, which is open and not on `main`. No file under `planning/` on `main` holds that name, so this would be the first. Either that pull request lands before this one, or the line follows the rule as it stands.
  - **Rule:** none

## Checked and held

- The edit script over `origin/main`'s file, with the stand-in replaced by #170, gives `planning/backlog.md` byte for byte; a second run refuses with exit 1.
- Issue #170 holds the text of batches 24 and 25 as the file has it. Its head's claims, "four statements" included, hold.
- The sources: `R/pk_diag_gof.R` is in all five models' lists. On a copy, a help line there changes no digest, the note's format changes all five, and each dropped-site warning changes its own model's alone. The help-line edit was not repeated in the two fit files; the digest drops comments in every file.
- #145: on a survey with three sites left out, `fitted$psi` and the rows of `fitted$p` follow `states$site$site`. The suite compares only the dimensions of `fitted$p` there. Multi-scale returns `fit$data$rows`; occupancy does not.
- #166's example gives the quoted p-value, chi-square, c-hat, 116 and 102. #99's gives 30 of 30 intervals of width 0.
- Each simulated figure in the file, #170 and #166 against `findings.md`; the simulation was not run again.
- Batches 25 and 26 against the lines they describe, the test's two headings, the mutation row and the log directory's README. The word counts match the research check. The line citations are 4, 17 and 24. No Touches line was found to miss a file.
- 26 open issues less this pass's own and the track: 7 batched and 17 singles. The members list, the six clashes, and the ticks of moves 20 and 21 on a copy. unmarked 1.5.2 is CRAN's latest. #151 is closed by pull request #160 as the Closed line says.
- The paragraphs added to #166, #132 and #65.
