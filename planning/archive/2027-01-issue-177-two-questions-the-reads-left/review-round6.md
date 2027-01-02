# Review round 6 (terminal enumeration over round 5's fix): branch `177-backlog-move-25-two-questions-the-reads`

Read at commit `7f36516`, on 2027-01-01 UTC; this round's clock readings run from 05:38 to
05:48 UTC. Nothing in the checkout was changed but this file (`git status --porcelain --ignored`
printed nothing before it was written). No log was regenerated: the check was not run, and the
package was loaded from the source tree for two probes of the statistic and one read of a
bundle, none of which writes.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows skipped), and in
  full "Documentation Staleness" and "An assertion that matches an interpolated value cannot see
  the claim around it"; 23 headings not read.
- `code-check-r.md`: 3 headings read in full, for this round's own probes ("A `data-raw/` script
  must load the source tree, not the installed package", "Rscript reads a script as it runs, so
  never edit a script while a run of it is in flight", "`Rscript -e` supplies `--args` itself,
  so adding your own shifts every argument by one"); 141 not read.
- `code-check-shell.md`: 6 headings read in full, for this round's own probes ("`git diff a..b`
  compares TIPS; a change on `a` shows up as the branch's", "Git plumbing calls whose default
  answers a different question", "A failed `git fetch` leaves the comparison you make next
  reading stale refs", "`gh api` prints an HTTP error's body on stdout and exits 1, ignoring
  `--jq`", "A verification command can be shadowed by a shell function or alias", "`grep -c`
  prints the count AND exits 1 when it is zero"); 75 not read.
- `code-check-spatial.md`: no heading read (the diff uses no spatial tool); 103 not read.
- index, diff and changed files read from file

## Enumeration

Sizes: **J 26, K 3, L 37** (66 members). L is 30 sentences on the branch review and 7 on the
plan review, which `task_plan.md` also calls "the review".

Holds: J 23, K 3 (each cut, and what is left holds), L 36. Does not hold: none. Not measured:
J 3 (J22, J25, J26: the public-text scan, whose terms are kept outside the repository) and L 1
(L19: the pull request's body, which is not opened yet). Three of L's 36 hold in the part that
can be measured and say so in their verdict (L21, L24, L26). Seven more say in their verdict
what they hold of (J20, L13, L14, L22, L25, L28, L34).

### What changed outside the branch while this round read

Nothing. The default branch's tip, asked of GitHub at 05:38 and at 05:47 UTC, was `89138f1`,
as round 5 left it; its push record has one event after `0821878` (the merge of pull request
200 at 05:25:54 UTC). Pull requests 192 and 199 are open and unmerged. #81, #83, #177, #182,
#198 and #201 are open.

### How each kind was measured

- **git**: `git log`, `git blame`, `git show <commit>:<file>`, `git diff <a> <b>`; the default
  branch's tip from the local ref and from GitHub, which agree (no fetch was made).
- **GitHub**: the REST API, read-only, 05:38 to 05:47 UTC on 2027-01-01: issues' states and
  dates, #81's and #177's bodies, the default branch's commits and its push record.
- **code**: run with the package loaded from the source tree at `7f36516`.
- **rounds**: `review-round1.md` to `review-round5.md` and `review-plan.md`, read at HEAD.
- **words**: lines that do not start with `|`, joined and split on white space, at each commit
  named.

`f` is `planning/active/findings.md`, `t` is `task_plan.md`, `p` is `progress.md`.

### J: every sentence or cell on a `+` line of round 5's fix

The fix is `7f36516`; its diff of `f` is the four places below and nothing else, and the commit
adds `review-round5.md` beside it.

| id | where | the claim | measured against | verdict |
|---|---|---|---|---|
| J1 | `f:183-184` | on a survey of 40 sites, 5 samples and 6 replicates fitted with one value each, the statistic was 1.982111 | code: `set.seed(3)`, `pk_sim_multiscale(40, 5, 6, psi = 0.5, theta = 0.6, p = 0.4)`, `pk_fit_multiscale(y, nsim = 0)`, `multiscale_chisq()` on the fitted values: 1.982111; each of the three fitted values has one value over the sites | holds |
| J2 | `f:184` | and 1.982111 with the 200 samples dealt to other sites at random | code: the 200 rows of samples permuted (199 moved), the same fitted values: 1.982111 | holds |
| J3 | `f:184-185` | the survey drawn after `set.seed(3)` | J1: that seed gives the number written, to six decimals | holds |
| J4 | `f:185` | the probe's script is not kept | git: the statistic's function is named in the package, its test file, the mutation table and planning files; no tracked file is a probe of it | holds |
| J5 | `f:185-187` | with replicates 4 to 6 not run at half the sites, 3.510723 both ways when samples were dealt within each number run | code, the same survey with replicates 4 to 6 missing at the first 20 sites, fitted again: 3.510723, and 3.510723 with samples dealt among the sites of each half | holds |
| J6 | `f:297`, first cell | the pattern's header had a clause "... are what is open" | `4f6ae4c`: "#38 and #33 are what is open"; `be51a28`: "#38 and #107 are what is open" | holds |
| J7 | `f:297`, second cell | cut | the header at HEAD ends its list of issues at "the owner answered both on 2027-01-01" | holds |
| J8 | the same | it listed the issues open about the file | J6 | holds |
| J9 | the same | it was found short twice | `review-round1.md` and `review-round2.md` each have a finding on the clause | holds |
| J10 | the same | round 1 found #33 in it, closed since 2026-11-29 | `review-round1.md`; GitHub: closed 2026-11-29T05:52:11Z | holds |
| J11 | the same | its rewording named #38 and #107 | `be51a28`'s line (J6) | holds |
| J12 | the same | round 2 found #182 open and not in it | `review-round2.md`; GitHub: 182 open, filed 2026-12-31 | holds |
| J13 | the same | a list of what is open is GitHub's to give | a reason, not a fact; no list is left in the row (J16) | holds |
| J14 | `f:297`, third cell | GitHub was asked at each round that found it short | round 1 (#33 closed), round 2 (#182 open), round 3 (the reason given for the cut, short of #182; its row C63), round 4 (the cell's list, short of #198; its row D7): each file says GitHub was read | holds |
| J15 | the same | `review-round1.md` to `review-round4.md` hold what each saw | the four files, at the lines J14 names | holds |
| J16 | the same | no list is kept here | the row | holds |
| J17 | the same | round 4 found the one this cell held short too | `review-round4.md`, D7 and its first finding; the cell at `590a659` held the list, without #198 | holds |
| J18 | `f:297`, fourth cell | cut in round 2 | `0ad4a4b` removes the clause from the header | holds |
| J19 | the same | its list here cut in round 4 | `eeb9dc5` removes the list from the cell | holds |
| J20 | `f:341` | the section was written before the review's fifth round | `0d21d54` (05:18:55 UTC) wrote 38 of the section's 40 lines, and `review-round5.md` read at that commit from 05:20. The other two lines are round 5's fix: this sentence, and the scan's line with its commit (J24) | holds, of the section as round 5 read it |
| J21 | `f:341` | so that round read it | `review-round5.md`, F31 to F55: each bullet of the section has a row | holds |
| J22 | `f:374-375` | the scan was `data-raw/public_scan.py --only tree`, its terms rebuilt outside the repository | the script is in the tree and takes `--only tree`. **Not measured**: that it was run, and on which terms | not measured |
| J23 | `f:375` | at `e346474` | `e346474` (05:16:25 UTC) was the branch's head until `0d21d54` (05:18:55), the commit that wrote the bullet | holds |
| J24 | `f:375` | at origin's default branch as it was then, `0821878` | GitHub's push record: the default branch was `0821878` from 04:25:55 to 05:25:54 UTC; the second merge (`48dd47b`, 05:03:42) has it as its second parent | holds |
| J25 | `f:375-376` | the counts by kind are the same | **not measured**: the scan's terms are kept outside the repository | not measured |
| J26 | `f:376` | no kind has a file on the branch that the default branch lacks | **not measured**: as J25. The four `+` lines of the fix were read for home paths, scratch paths, host names, account names and private repository names: none | not measured |

### K: what round 5 listed as not holding, measured again at HEAD

| id | round 5's member | now | verdict |
|---|---|---|---|
| K1 | F14, `f:185-186` then: "rounds 1 to 3 of the review each showed the same on a survey of their own" | the clause is gone; what is left of the parenthesis is J3 and J4. No file outside the round files has the words | cut; what is left holds |
| K2 | F20, `f:298` then: "of an issue filed twenty minutes before" | the clause is gone; the sentence it ended is J17. No file outside the round files gives a time for that issue | cut; what is left holds |
| K3 | F32, `f:342-343` then: "each line names the commit it was measured at" | the sentence is gone; its place has J20 and J21. The scan's second side, which round 5 found named by a branch that had moved, is named by its commit (J24). The two bullets that name no commit (`f:351-354`, `f:372-373`) now stand under no sentence that says they do | cut; what is left holds |

### L: every other sentence of `f`, `t` and `p` about the review itself

Found by reading the three files and by a search of them for the words review, round, fix, cut
and each fix's commit; the lines of the resume block in `p` that instruct a session and say
nothing of this review are left out.

| id | where | the claim | measured against | verdict |
|---|---|---|---|---|
| L1 | `f:73` | the count of twelve is round 4's, 2027-01-01 | `review-round4.md`, E78 and its fourth finding; the file parsed at HEAD: 12 rows are anchored on that table, one begins with each of the two names | holds |
| L2 | `f:73` | this line first read as if the two were all | `590a659`: "Two rows … are anchored …: the rows that begin …" | holds |
| L3 | `f:298`, fourth cell | the two part headings were changed in round 1 of the review | `review-round1.md`'s finding on lines 134 and 264; `be51a28` adds the chapters to both | holds |
| L4 | `f:311`, third cell | the two counts were first kept as counts of surveys and not of verdicts, without being held to the bundle | `590a659`'s row: "counts of surveys and rows, not verdicts, kept" | holds |
| L5 | the same | round 4 held them to it: the bundle, rebuilt for #109, has 102 kinds, 49 inside the rule and 12 outside that meet by 2 errors or more | `review-round4.md`, E52, E134 and its second finding; the bundle at HEAD: 102, 49 (all meet, the least margin 3.33), 16 outside meet, 12 by 2 or more; built 2026-12-02 at a commit of #109 | holds |
| L6 | the same | the sentence predates this branch | the file at the first merge-base and at the park commit has both counts | holds |
| L7 | `f:311`, fourth cell | left, and filed as #201 | the research file's lines 184 to 185 still have both counts; GitHub: 201 open, filed 05:02:41 UTC, its title on these counts | holds |
| L8 | `f:312`, fourth cell | cut from the row in round 4 | `eeb9dc5`'s one change to `research/README.md` removes the phrase; `review-round4.md`, E13 | holds |
| L9 | the same | it predates this branch | the row at the first merge-base has the phrase | holds |
| L10 | `f:320-321` | the pattern's 4,865 at the merge-base and 5,344 at `4f6ae4c`, before the review | words: 4,865 at both merge-bases, 5,344 at `4f6ae4c`, the commit round 1 read | holds |
| L11 | `f:321-322` | multi-scale's 2,848 and overlap's 2,998, which the review's fixes have not moved | words at `4f6ae4c`, at each of the five fix commits and at HEAD: 2,848 and 2,998 every time | holds |
| L12 | `f:322-323` | the pattern's count after the review is under "After the review", below | `f:377`: 5,345 at `e346474`. Round 4 listed this pointer as not measured (its D19), the section not yet written. Words at HEAD, after round 5's fix: 5,345 | holds |
| L13 | `f:323` | taken once its last fix was committed | the last commit to change the pattern's file is `0ad4a4b`, round 2's fix, before `e346474`. One review fix came after the count (`7f36516`); it changes `f` and adds a round file, and leaves the count at 5,345 | holds, of the last fix to that file |
| L14 | `f:325` | the heading "What the review found that was not changed" | its two bullets: round 2's third finding (L15) and the heading round 1 named as not this branch's (L20); both are unchanged at HEAD. A heading, with no count: what round 4 found and left, the two counts, is not under it but at `f:311` (L7) | holds, of its two bullets |
| L15 | `f:327-330` | round 2 read the row's new sentence beside the table's legend and noted that every other row whose difference the owner decided to keep carries `differs by design` | `review-round2.md`, its third finding: the legend quoted, six such rows named, and the two `differs` rows that name the owner for something else | holds |
| L16 | `f:330-332` | the verdict is kept because #81 names it: its second option, the one the owner answered, says "the read's row stays `differs`, as occupancy's does" | GitHub: #81's option 2, "One statistic, as now", ends in those words; #177's answer 1 is that option | holds |
| L17 | `f:332-333` | the legend says what a `differs by design` row holds, and does not say a row that records a decision must be one | `research/bayesian_alignment_multiscale.md:202-203` | holds |
| L18 | `f:333-334` | changing it is the owner's, and `review-round2.md` lists what a change would touch | `review-round2.md`: the label, the part's sentence, "in the same rows and for the same reasons" and the counts in `f` | holds |
| L19 | `f:334` | the pull request's body names it | **not measured**: the pull request is not opened. The step that opens it lists this (`t:239`) | not measured |
| L20 | `f:335-336` | the pattern's heading "Is the optimiser believed?" names Rethinking ch. 2 and BDA3 ch. 4 and 13, and its part also cites Rethinking ch. 4 and BDA3 ch. 14, since #93 | the heading at line 205; the part cites Rethinking ch. 4, p. 111 and BDA3 ch. 14, p. 356; `review-round1.md` names the heading as the one exception and not this branch's; the citation of ch. 4 entered with the commit that moved `search_form` to the pattern's file | holds |
| L21 | `f:336-337` | not this branch's, and left; the pull request's body names it | the heading is the same at the first merge-base and at HEAD. Its last clause is **not measured**, as L19; the step lists it (`t:237-238`) | holds, but the last clause |
| L22 | `f:339` | the heading "After the review (2027-01-01)" | `0d21d54`, after the fixes of four rounds; the line under it says which round it came before (J20) | holds, read with the line under it |
| L23 | `f:343-344` | the default branch moved to 0.12.0 while the review ran, and was merged at `48dd47b` | GitHub's push record: 04:23:05 to 04:25:55 UTC, between round 1's fix (03:42:56) and round 4's read (from 04:26); `DESCRIPTION` reads 0.12.0 at `0821878`; the merge's parents are `eeb9dc5` and `0821878` | holds |
| L24 | `f:359-360` | at `4f6ae4c`, before the review and the second merge: 0 failed, 6,519 passed, the same 4 skipped | git: `4f6ae4c` is before `be51a28` and `48dd47b`. The counts are **not measured**: the suite is not run in a review round | holds, for the order |
| L25 | `p:109-110` | the branch review ran four rounds, each with its fixes committed (`be51a28`, `0ad4a4b`, `590a659`, `eeb9dc5`) | the four commits' subjects, rounds 1 to 4 in that order; true at `0d21d54`, which wrote it before round 5 | holds, when written |
| L26 | `p:113-114` | `findings.md`, "After the review", has each result | the section has a bullet for the merge, the suite, the lints with `check_pkgdown()` and `document()`, each log and the scan. That the scan found nothing is **not measured** (J25) | holds, but the scan's result |
| L27 | `p:114` | one thing found that predates this branch was filed as #201 | L7; `review-round4.md`'s second finding | holds |
| L28 | `p:115-116` | next: the review's last round, over round 4's fixes, the merge and the logs; its verdict; the archive and the pull request | `review-round5.md`: its four sets are the lines since round 4's read, the two logs, the merge and round 4's members that did not hold; `t:219`, `t:232-240` unticked. True when written; a sixth round followed | holds, when written |
| L29 | `t:219` | unticked: `/code-check branch`, its fixes committed | the review has not ended | holds |
| L30 | `t:248` | unticked: `/code-check` clean | as L29 | holds |
| L31 | `t:15-17` | the plan was reviewed before it was committed (`review-plan.md`), and each part below says what the review changed | the baseline commit adds the plan and `review-plan.md` together; each of the four parts opens "The review changed this part" | holds |
| L32 | `t:102-103` | Part A: origin is merged and not only noted; the baseline run is one model at a time; the lints are counted before any edit | `review-plan.md`, findings 2, 3 and 15 | holds |
| L33 | `t:119-120` | Part B: the references rows' line numbers are printed and recorded, since no test holds them; the bookkeeping of a drop names every cell | `review-plan.md`, findings 13 and 8 | holds |
| L34 | `t:161-163` | Part C: removal's row is left out; what is run for `bar_refuses` is named; the count in `research/references.md` that moves is told from the one that does not; the closing search reads lower case and one more file | `review-plan.md`, findings 12, 6, 10 and 14. Finding 10 raised one count; the checkbox (`t:192-197`) names two that do not move | holds, of the count the plan review raised |
| L35 | `t:209-212` | Part D: the branch review, the suite and the lint come before the logs; the check's log is committed before the planted defects run; the merge and the pull request have checkboxes | `review-plan.md`, findings 1, 3 and 2. Rounds 5 and 6 came after the logs; round 5's fix changes no file either log names | holds |
| L36 | `f:131` | the heading "After the plan review (2026-12-31)" | `review-plan.md` is dated that day; the section's word counts are its finding 14's; the baseline commit holds both | holds |
| L37 | `p:33-35` | the Plan-agent review is folded in, and ran before the park | `review-plan.md`: fourteen findings folded, one declined; it is in the baseline commit, whose subject says parked | holds |

## Clean

No issues found: the enumeration shows nothing above its source of truth.

Round 5's three members that did not hold are each cut, and nothing written in their place
says more than `git log`, GitHub, the code or the round files bear out. The one number the fix
added, the commit of the default branch the scan was compared with, is the default branch's
tip for the whole hour the scan falls in.

## Noted, not findings

For the steps still to run, which the brief for this round gives as not yet done:

- **`t:234-240`, what the pull request's body carries.** The step lists the `standard_rule`
  rows left without the page, the other rows a search found without it, how far the pattern's
  file grew, the heading "Is the optimiser believed?" and `gof_statistic`. It does not list the
  two counts filed as #201 or the row `gof_refit` (#182), which this round was told the pull
  request will name. The step is unticked and says nothing false.
- **`f:325`, "What the review found that was not changed"** has the two things found by rounds
  1 and 2. What round 4 found and left is recorded in the claims table (`f:311`), not there
  (L14).
- **`p:109-116`** is one round behind by design, and now two: it says four rounds and a last
  one to come. Nothing in it was false when written (L25, L28).

## Not checked

The test suite and its two counts (L24), the alignment check and its planted defects (neither
run; no file either reads has changed since round 5 ran the check at `0d21d54`),
`data-raw/public_scan.py` (J22, J25, J26), `data-raw/references_check.R`,
`data-raw/recovery_run.R` and `R CMD check`; every sentence of the three files that is not
about the review, which rounds 3 to 5 enumerated; the five earlier round files and
`review-plan.md`, which are each reader's statements at the commit it read.
