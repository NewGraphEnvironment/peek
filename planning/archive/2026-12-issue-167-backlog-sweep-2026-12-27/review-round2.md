## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (tables skipped; the longest paragraphs were cut at 600 characters in my reading), and "Documentation Staleness"; 24 of 39 not read.
- `code-check-shell.md`: "`gh` CLI" (its first part) and "A failed `git fetch` leaves the comparison you make next reading stale refs"; 77 of 79 not read.
- `code-check-r.md`: none; 142 not read (the diff holds no R).
- `code-check-spatial.md`: none; 103 not read (nothing spatial).

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:756 — the single #97 is kept as it stood: "If yes it is a plan of its own, beside #38 and the first-user repo's issue 6". Read through the API on 2026-12-29, that issue 6 was closed as completed on 2026-12-24, three days before this pass. The new **Verified:** paragraph says every single's body was read for whether what it waits on still holds, and "the other singles stay, each for the reason it gives" (lines 225 to 226). `planning/active/findings.md` lines 16 to 17 say only #132's wait has lapsed. What #97 waits on, the owner's answer, does still hold. Its pointer does not: a session planning #97 would look for open work to plan beside, where the comparison of occupancy and removal on real passes is already done and is a result to read. Line 33 calls the same issue open, but that is the dated record of 2026-11-27 and stays. Remedy: drop the clause from #97's line, or say that the issue closed on 2026-12-24 and its result is read first. `backlog_edits.py` would need the same edit, since `findings.md` calls it the whole change to the file.
  - **Rule:** code-check.md "Written data outlives the fix"
- **[severity: fragile]** planning/active/task_plan.md, "Orders outside the moves" — "Only #65 can start with no answer from the owner" is not what #65 says. Its body reads "Decide at the gate between a file per model ... and consolidating in place", and nothing records that as answered. #65's line in `planning/backlog.md` names no gate either, so neither place tells a session that a choice is open. The order given for #65 (after move 20) is right, and so is the edit to its body. Only the claim that it needs no answer is wrong. Remedy: cut that reason, or say that #65's gate is the form of the split.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Neither finding hits a line an earlier round changed.

## Checked and held

- **The script and the file.** `backlog_edits.py` over `origin/main`'s file, with the stand-in replaced by #170, gives `planning/backlog.md` byte for byte; a second run refuses with exit 1. The lanes print the six clashes the plan lists. The members reader lists the seven issues under moves 18 to 21, and the umbrella check finds no difference between #170 and the file.
- **Counts.** 26 frozen issues, all still open: 7 batched, 17 singles, the track and this pass. The word counts match the research check. Citations by line are 4, 17 and 24, and the read of removal cites none of the files batch 24 edits. Nothing under `R/` or `vignettes/` changed between `4198f48` and `89a39d5`, which is version 0.9.0. Of the plan's files only `CLAUDE.md` moved on main since the park.
- **The c-hat figures** in the file, #170 and #166 against `findings.md`: every range, the "under a billion", the 24 and 2 failures, and both rules' shares. The simulation was not run again.
- **Costs.** `R/pk_diag_gof.R` is in all five models' lists, and the two fit files in one each. The digest parses and deparses, so comments and help do not reach it; tests and `data-raw/recovery_mutate.R` are in no list.
- **#145 in the code.** Multi-scale returns `fit$data$rows` and its `fitted$psi` follows `states$site$site` (run on a survey with two sites left out). Occupancy's table takes its `site` from the kept rows. The suite holds only the dimensions of `fitted$p` where a site is left out.
- **Touches, batch 24.** The help's c-hat wording is quoted in no article, test or script. The tests and README that print c-hat print the note, which help text alone does not change. The reference rows that give help line numbers are in `research/references.csv`, which is listed. The alignment check counts c-hat in lines of code, so new help text does not trip it.
- **Touches, batch 25.** The clause is on one line of `vignettes/removal.Rmd` and one of `research/recovery.md`; no reference row is anchored on either. The three claims of #137 stand at the lines given, and no other file repeats them.
- **Touches, batch 26.** The test's two headings, the mutation row, the two sections the log directory's README names, and the topics in `CLAUDE.md` and `research/README.md`. No other tracked file outside `planning/` names a section of either note.
- **The reasons for others to wait.** #81 and #83 wait on the owner's answer in their bodies. #38, #107 and #139 have open gates. #56 and #80 are each a read with its own plan. #81's second option is a sentence in two of the help pages. #27's and #28's gates are answered in their bodies.
- **Other repos.** Of the open issues across the organisation that name c-hat, the check or the fit, none outside this repo is about these subjects. The first-user repo's issue on large c-hat values is closed as the reworded clause says, and its body names #166. unmarked 1.5.2 is CRAN's latest.
- **The paragraphs added to #166, #132 and #65**, and #170's head, "four statements" included.
- **Private text.** Home paths, host access, and names of private repos and people were searched for in the added lines; nothing found.
