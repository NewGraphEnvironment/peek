## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms (tables skipped; the first three with lines cut at 700 characters), and "Documentation Staleness"; 24 of 39 not read.
- `code-check-shell.md`: "`gh` CLI", its first part; 78 of 79 not read.
- `code-check-r.md`: none; 142 not read (the diff holds no R).
- `code-check-spatial.md`: none; 103 not read (nothing spatial).

index, diff and changed files read from file

## Findings

- **[severity: fragile]** planning/backlog.md:308 — "both added to by nearly every branch" is not so, and neither is "The two notes every branch writes" (lines 274 and 720). Of the 24 pull requests merged to `main` after `research/lessons.md` landed (pull request #111), 15 changed it and 7 changed `research/records.md`. Without the seven sweeps it is 12 and 7 of 17. The seven are the ones that touched readers or history steps (#119, #124, #128, #150, #157, #158, #163). The old single said "every branch writes at its archive" of `research/lessons.md` alone, and the batch widened it to both files. A session planning move 21 would weigh the two files as equally busy, when it decides whether to cut or split `research/records.md` and how much to expect from branches merged meanwhile. Remedy: say that most branches add to the first and the reader and history branches to the second. The text is also in `backlog_edits.py` and `task_plan.md`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** planning/active/task_plan.md, "Orders outside the moves" — "Only #65 is planned from its body alone ... and meets a member in one section, so only its body is edited" does not separate #65 from the rest. This is the sentence round 2's fix rewrote. Every single is planned from its issue's body: none has a batch section, and `/planning-init` does not read a single's bullet. #29 also meets a member in one passage: #137 rewrites what `research/dependencies.md` says of crate (lines 13 and 289 to 291), and #29's body plans an edit to that file and does not say that move 20 comes first. The orders in batches 24 and 25 are read by whoever plans move 20, not by whoever plans #29. If #29 goes first, #137's third claim becomes true and batch 25 would be planned on it as stale. Remedy: add the same one line to #29's body, or cut the reason and say that the other orders stand only in batches 24 and 25.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The mechanism behind rounds 1 and 2

The re-read at the go covers the frozen set: this repo's open issues, and whether each is still open. A line also rests on things outside that set: an issue of another repo, a merged pull request, a release, a decision in a body. Nothing lists those, so a kept line was called read when only its own issue had been. "Its issue is open" and "what its line says of other things holds" were taken as one check. Both findings above are its neighbour: a sentence true of one member (`research/lessons.md`, #65) written over the set.

### Every statement about the state of something outside its line

Read on 2026-12-29 from the issues' bodies, the pull requests, CRAN and the tree.

Singles:

| line | what it rests on | verdict |
|---|---|---|
| #27 | gate answered 2026-11-27, with the three answers named | holds, its body |
| #27 | moves 12 and 13 merged | holds, #138 and #157 merged |
| #27 | position indexing not built yet | holds, `R/pk_history_build.R` still names columns by label |
| #28 | gate answered 2026-11-27, three readers | holds, its body |
| #104 | split from #27 at its gate; after #27's long reader | holds, #27 open and not built |
| #29 | crate has no schema yet; an upgrade at the gate | holds, the crate issue is open |
| #5, #4 | a stem is the owner's at each gate | holds, both bodies; no answer recorded |
| #38 | move 3 merged; its gate open | holds, #87 merged |
| #47 | how a reader gets the table is not decided | holds, four options and no answer |
| #51 | no unmarked newer than 1.5.2 | holds, CRAN has 1.5.2 |
| #65 | move 20 rewords one sentence; gate open | holds, `research/recovery.md:1683`, and its body |
| #56, #80 | #52's read merged in #100; #39's pattern set | holds, #100 and #84 merged; neither read is made |
| #83 | the owner's answer not given | holds, no answer in its body |
| #81 | the same; its second option is a sentence in two help pages | holds, its body names both |
| #107 | split from move 5; gate open | holds, #108 merged; its one comment is not an answer |
| #97 | the owner's answer not given; #38 open | holds |
| #97 | the first-user repo's issue 6 closed 2026-12-24 with a result | holds, closed as completed; its comment says where the result is |
| #139 | gate open; move 13 merged; #107 and #38 open | holds |

Lines the diff adds or changes in `planning/backlog.md`:

| line | what it rests on | verdict |
|---|---|---|
| Verified | 26 open issues; moves 18 and 19 open and claimed, each with its plan on its branch | holds; both branches hold a plan and no code |
| Verified | #160 merged as move 17; nothing under `R/` or `vignettes/` changed since `4198f48` | holds, the diff is empty |
| Verified | #99, #137 and #145 wait on nothing, and what each says still holds | holds, the lines are still in the files |
| Verified | #132's wait on #160 is over | holds |
| Verified | #27's and #28's gates are answered | holds |
| Verified | the first-user repo's c-hat issue closed the day after and left #166 here | holds, closed 2026-12-28; its body names #166 |
| Verified | no other open work in the organisation on these subjects | holds, open issues searched by seven terms and open pull requests by one |
| Verified | unmarked 1.5.2 is the latest | holds |
| Moves 20, 21 | wait on no other move | holds |
| Order 26 | both files added to by nearly every branch | **false**, the first finding |
| Batch 24 | #81's answer is the owner's; #38, #56, #80, #83, #107 and #139 each wait on an answer or a plan | holds, each body |
| Batch 24 | `gof_sites` was chosen by a rule written before its run | holds, #81's note on #120 |
| Batch 24 | the page for c-hat is in `research/references.md`, on `gof_chat` | holds, line 150 |
| Batch 25 | crate waits on #29; `DESCRIPTION` imports chk and base packages alone | holds |
| Batch 25 | `CLAUDE.md` calls #2 the next issue its sizing rule applies to | holds after the merge, line 322 |
| Batch 26 | the test's two headings, the mutation row, the two sections named in the log directory's README | holds |
| Closed | #151 closed by #160 | holds |

## Checked and held

- `backlog_edits.py` over `origin/main`'s file, with the stand-in replaced by #170, gives `planning/backlog.md` byte for byte; a second run refuses with exit 1.
- #170 holds the text of batches 24 and 25 as the file has it, and the umbrella check prints no difference. The lanes print the six clashes the plan lists.
- The paragraphs added to #166, #132 and #65 are in those bodies as `task_plan.md` has them.
- The c-hat figures in the file, #170 and #166 against `findings.md`: every range, both rules' shares, the counts of 2 and 24 failures, and "under a billion". The simulation was not run again.
- The other fixes of rounds 1 and 2 hold: the c-hat clause, `findings.md`'s record of it, and the lines of #97 and #65.
- Private text: home paths, names of private repos, e-mail addresses and the course were searched for in the added lines; nothing found.
