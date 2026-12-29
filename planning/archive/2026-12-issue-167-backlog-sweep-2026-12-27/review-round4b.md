# Review round 4b: every sentence of the plan, the findings and the 2026-12-29 entry (#167)

## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 mechanisms, table rows skipped (a line past 900 characters was cut there in 11 of the 14), and "Documentation Staleness"; the other 24 headings by name only.
- code-check-shell.md: "A failed `git fetch` leaves the comparison you make next reading stale refs" and "A variable in a sed replacement is parsed, so its `\` and `&` are not literal"; the other 77 by name only.
- code-check-r.md: "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default"; the other 141 by name only.
- code-check-spatial.md: by name only (103); nothing here is spatial.

Index, diff and changed files read from file.

## Findings

- **[severity: fragile]** planning/active/progress.md, "Session 2026-12-29", third bullet (B224) — "The files several moves edit hold each move's lines in different places" can hold for `data-raw/recovery_mutate.R`, whose rows are grouped by subject, and does not for two others that moves 18, 19 and 20 all name. `NEWS.md` has no development heading on `main` (its first line is `# peek 0.9.0`), so each of the three adds one, with its bullet, at the top; move 18's plan says so in words. `data-raw/logs/recovery_run/README.md` takes each branch's paragraph at its end. Two such additions, tried on scratch copies with `git merge-file`, conflict in both files. `planning/backlog.md`'s paragraph of 2026-12-26 records that the second one did conflict, on pull request #160. A coordinator who reads the sentence would expect the three pull requests to merge one after another without a conflict, and each merge will put the next in one. The outcome, no section per move, can stand: a section named for a move does not belong in `NEWS.md`, and whichever merges second resolves it. Remedy: say that those two files take each move's lines in the same place, and that the second to merge resolves it there.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No finding hits a line an earlier round's fix changed; B224 has stood since the pass was written.

## False as written, and nothing acts on them

Three more sentences do not hold to the letter. None would change what a later session does, so they are not findings under the brief's bar; each is a few words to put right.

- B073, planning/active/task_plan.md, "Orders outside the moves": "Batches 24 and 25 say the order." They do for the others listed; #65 is in neither. Its order is in its own line of `planning/backlog.md` and at the end of its body, so a session planning it is told. An earlier round cut the sentence after this one.
- B017, planning/active/task_plan.md, "Decided at the gate": "#99 has stood on a public page since 2026-11-27". That is about when #99 was filed. The clause was written on 2026-11-21 and published with pull request #53, merged on 2026-11-22 (UTC).
- B153, planning/active/findings.md, "What was measured": the list of what changed since `4198f48` leaves out `DESCRIPTION`, `CLAUDE.md` and `.github/workflows/R-CMD-check.yaml`. The sentence after it, that nothing under `R/` or `vignettes/` changed, holds, and is the one the plan rests on.

## Every sentence, with its verdict

| ids | source read | verdict |
|---|---|---|
| B001 to B002 | title | no claim |
| B003 to B004 | issue #167's body; the reader of unplaced issues on `origin/main`'s file names #166 (and #167) | held |
| B005 | a description | no claim |
| B006 to B007 | #167's body; `backlog_edits.py`; #170, the one umbrella filed | held |
| B008 to B009 | an instruction, a label | no claim |
| B010 | the Moves table, the Order rows, the 26 frozen numbers against `issues.jsonl` and the file | held |
| B011 | heading | no claim |
| B012 | `progress.md`, 2026-12-27 | held |
| B013 | label | no claim |
| B014 | batch 24; citations by line counted in the two alignment files (jointly: 4 and 17 in one, 24 in the other) | held |
| B015 to B016 | #99's and #137's bodies; batch 25 | held |
| B017 | `git log -S` on the clause, and the merge date of the pull request that published the article (#53) | false |
| B018 | the 2026-11-27 **Verified:** paragraph and the single's old line | held |
| B019 | Moves row 21; #132 has no other umbrella | held |
| B020 | `review-plan.md`, finding 2; the sweep's rule on a shared file | held |
| B021 | both rows against `origin/main`'s file, unchanged; both branches exist | held |
| B022 | the lines of #38, #56 and #80; #56's and #80's decisions | held |
| B023 | `task_plan.md` has no open decision; the gate cells of batches 24 to 26 | held |
| B024 | the coordinator's rule for a sweep that counts 0 closures | held |
| B025 to B026 | headings | no claim |
| B027 | each member's premise in the tree, #51's body. The unmarked half is not re-read here | held |
| B028 | heading | no claim |
| B029 to B030 | Moves row 20, Order row 24 | held |
| B031 | `R/pk_diag_gof.R` help; the help of both fits, which gives no order for `fitted`; #166's example run | held |
| B032 | `recovery_sources`; digests on a copy (note: five models; a warning: one) | held |
| B033 | `findings.md`'s settings; digests on a copy | held |
| B034 to B035 | Order rows 24 and 25 | held |
| B036 | `vignettes/removal.Rmd`, `research/recovery.md`, `research/boundary.md`, `research/dependencies.md`, `CLAUDE.md` | held |
| B037 to B038 | #99's body; Order row 25 | held |
| B039 to B044 | Moves row 21, Order row 26, batch 26; `test-pk_records_check.R` | held |
| B045 | the plans on both branches, three open decisions each (answered 2026-12-29, after the date given) | held |
| B046 to B047 | heading, list mark | no claim |
| B048 | both branches' plans and their reviews, as of 2026-12-27 | held |
| B049 | list mark | no claim |
| B050 | `?pk_diag_gof`'s sentence on c-hat and the article's clause | held |
| B051 | issues filed since the last pass: #166 and #167 only | held |
| B052 to B053 | #27's and #28's bodies and lines; their files are in no model's sources | held |
| B054 | heading | no claim |
| B055 | the `waits on` cells of moves 18 to 21 | held |
| B056 to B057 | `git diff --name-only` of each branch (four planning files); none names #99, #132, #137, #145 or #166 | held |
| B058 | the carry lines of all 26 batch sections | held |
| B059 | `issues.jsonl`: on 2026-12-27 none was open (#169 came on 2026-12-28) | held |
| B060 to B061 | labels in `issues.jsonl`; #9's body | held |
| B062 | heading | no claim |
| B063 to B065 | `lanes` on the file: six clashes, all UNORDERED, the paths as given (`CLAUDE.md`, shared by 19, 20 and 21, is passed over by the script's own rule) | held |
| B066 | heading | no claim |
| B067 to B071 | each single's body and line against the Touches of batches 24 and 25 | held |
| B072 | `research/records.md`'s sections per source; the three bodies | held |
| B073 | batches 24 and 25: #65 is in neither | false |
| B074 | heading | no claim |
| B075 to B076 | the research check run on the tree: five files flagged | held |
| B077 to B078 | heading, label | no claim |
| B079 to B092 | #170's title and head, compared by script; the umbrella check prints no difference; four statements counted (#99's one, #137's three) | held |
| B093 | heading | no claim |
| B094 to B104 | #166's paragraph, compared by script; each figure against `findings.md`; `recovery_sources` | held |
| B105 to B107 | #132's last paragraph, compared by script; both branches' plans; the research check | held |
| B108 to B109 | #65's and #29's last lines, compared by script; `research/recovery.md:1683`, `research/dependencies.md:13` and `:291` | held |
| B110 to B111 | heading, label | no claim |
| B112 to B115 | counts by script: 26, 7, 17, 1, 1; labels and states; `unplaced` names only #167 | held |
| B116 to B118 | a planned step, headings | no claim |
| B119 to B127 | the merge commit; the frozen file in the git directory; the edit script's output; #170 with no label; the bodies | held |
| B128 to B135 | unticked steps, heading | no claim |
| B136 | `unplaced`, `members` (7), `tick` on scratch copies of all four open moves, `lanes` (6), the model cells. The scan is not re-read here | held |
| B137 to B138 | headings | no claim |
| B139 to B140 | #167's body | held |
| B141 | description | no claim |
| B142 to B143 | #167's body, compared by script | held |
| B144 | process | no claim |
| B145 | #167's body | held |
| B146 to B148 | process, instruction, heading | no claim |
| B149 | `git show 89a39d5:DESCRIPTION` | held |
| B150 | only #166 (and #167) unplaced in `origin/main`'s file; whether it has a comment is not in the data given | not re-read |
| B151 to B152 | #167; every single's body; #160's merge time | held |
| B153 | `git diff --name-only 4198f48 89a39d5` | false |
| B154 | the same: nothing under `R/` or `vignettes/` | held |
| B155 to B156 | #166's example run on this tree: 0.02, both figures, 116 and 102 | held |
| B157 to B180 | the simulation was not run again, by the brief; every figure quoted from here in the file, #166 and #170 agrees with it | not re-read |
| B181 to B182 | the two columns overlap between sound and unsound settings | held |
| B183 to B184 | seven one-line changes on a copy, digests of all five models before and after | held |
| B185 to B187 | counted: 4, 17 and 24; none to the two files named | held |
| B188 to B190 | each line opened; `DESCRIPTION`. The first boundary claim opens at the end of line 76 | held |
| B191 to B192 | the research check; the test; `rec-meaning` in `data-raw/recovery_mutate.R`; the log directory's README | held |
| B193 to B194 | both branches' plans | held |
| B195 | a search of other repos | not re-read |
| B196 | `first_user.jsonl`: closed as completed 2026-12-28, its body names #166. `Nothing else` rests on the search | held |
| B197 | CRAN | not re-read |
| B198 | heading | no claim |
| B199 to B200 | the script run on `origin/main`'s file: with the stand-in replaced it is the file byte for byte; a second run refuses | held |
| B201 | heading | no claim |
| B202 to B215 | `issues.jsonl` (all 26 open, labels); both branches; `89a39d5` | held |
| B216 | heading | no claim |
| B217 to B219 | the merge's parents; `git diff --name-only 89a39d5 origin/main`; the hunks sit below the marker; `CLAUDE.md:322` | held |
| B220 | label | no claim |
| B221 to B222 | `issues.jsonl`; #161's body. #162 was answered too, ten minutes later, after this entry's re-read | held |
| B223 | the script's output; `unplaced` | held |
| B224 | `NEWS.md`, `data-raw/logs/recovery_run/README.md`, both branches' plans, a trial merge of each | false |
| B225 to B226 | #170, #166, #132, #65; ticks on copies; `lanes`. The scan is not re-read here | held |
| B227 to B232 | the fix commits of the three rounds and the finding lists they answer (read only for these six sentences) | held |

232 ids: 157 held, 4 false, 44 no claim, 27 not re-read; the sum is 232.
