# Progress — Backlog move 10: Before the flip (#103)

## Session 2026-11-29

- Plan-mode exploration — phases approved by user
- Created branch `103-backlog-move-10-before-the-flip-write-as` off origin/main
- Scaffolded PWF baseline from issue #103 with approved phases
- Next: start Phase 0

## Phase 0 and 1, 2026-11-29
- #8's stranded claim released, with a comment there; the member re-check of batch 13 printed nothing (rc 0).
- `--pre-public`: `.claude/visibility` reads `pre-public`, tracked; the conventions below the marker rebuilt from the conventions repo's published main (`4b00ceaf`); `check_public_render.sh --file` clean.
- The scan's patterns still find 5 lines below the marker, all the conventions repo's own convention text (a private repo's bare name in four examples, and a generic home path written with a placeholder name). They are the conventions repo's to change at the source, not here; recorded as the residue below the marker.
- The conventions repo's floor list of private repos names one repo GitHub now reports public (made public 2026-11-29, 16:59 UTC), so `public_scan.py` refuses its list, as it should. The probes here ran on a scratch copy of the floor without that name.
- Commits: `2716551`

## Phase 2, 2026-11-29
- The text above the marker went from 52,838 to 23,361 bytes. The 93 bullets of the 14 "What peek#N added" blocks are in `research/lessons.md` under eight topic headings, each ending with its issue and date. One bullet's host name in an `ssh` example became `<host>`.
- Coverage: every removed non-blank line of `CLAUDE.md` is a line of `research/lessons.md` (with the appended provenance stripped), except the 14 block headers, the 5 reworded lines and the 9 lines of the course section, which went to private session memory.
- `check_public_render.sh --above` flags 48 lines, every one of them peek's own `#N` or name. `research_check.sh` flags `research/lessons.md` for words only (5,272), as it does four other files here.

## Phase 3, 2026-11-29
- The Plan review returned (`review-plan.md`): 22 findings, one blocker (the `rd_tracking` kind as planned could not work). Its fixes are folded into Phases 4 and 5.
- The tree scrub, a scratch script with ordered rules, touched 117 files. The rules are posted to the first-user repo's issue 51, beside the terms. On the working tree the scan's patterns now find only what is accepted: the comment in `R/recovery-occupancy.R`, the four placeholder lines of `tests/testthat/test-recovery.R`, and five lines of the conventions repo's convention text below the marker.
- The changed lines were read for grammar. Fixed: "a loaded the M1 Max" (twice) and "a the first-user repo". One archived prototype's R variable for the tight fit became `m_tight`, not a CPU name. No replaced host sits inside a command.
- `data-raw/records_fdis_compare.R` names the owner's tables (`OWNER_TABLES_DIR`), and its log's labels match; its README says so. The script parses.
- One planted case of `data-raw/bayesian_alignment_mutate.py` tests a repo-qualified issue number, so it now plants `other#99` (a repo-qualified number naming no real repo). The runner: 118 defects, 118 as expected, 4 minutes.
- Tests pass: `test-pk_records_check.R` 9, `test-references.R` 5, `test-names.R` 2, `test-peek-package.R` 1, `test-recovery-bundle.R` 28. `data-raw/dependencies_tables.py` rewrites the dependency tables unchanged.

## Phase 4 (part), 2026-11-29
- Filed #110 (the current text of issues and pull requests, and the earlier revisions of three items deleted by hand). `main` had not moved (nothing to merge at `fb482c7`).
- Probed on #103: GitHub lists an edited item's newest edit with its current body, and a rename's `currentTitle` is the title it now has. So the old `github` surface counted each edited item's current text twice; the review's finding 4 holds.
- `data-raw/public_scan.py`: a pure `item_texts()` splits each item into current texts and earlier ones (an edit equal to the current text is left out, and only a rename's `previousTitle` is kept); a terms kind's `exempts` blanks its pattern from the kinds it names; `--only tree` reads the tree and `CLAUDE.md` alone. Shown red by hand on a fixture item and a planted R&D line: dropping `exempts` counts the line as a private repo's `name#N`; restoring the old texts puts the current body and title among the revisions. With the fix, all six checks pass.
- The tree-only form found one line of this branch's own notes naming a host (a variable in an archived prototype, described by its old name); reworded. A `git stash` run by mistake took the uncommitted scan changes and was popped straight back; nothing was lost (`git stash list` empty, the changes on disk).

## Phase 4 and 5, 2026-11-29
- `CLAUDE.md` gained the rule that the repository is written as public, with the scan's tree-only form to run before `/planning-archive` and the owner's 2026-11-27 remedy; the lessons pointer widened (review findings 5, 6, 8). Above the marker: 24,133 bytes.
- #107 has a comment: if it pays for occupancy's logged run, it rewords the comment in `R/recovery-occupancy.R`. #8's body records decisions 2 and 3 as settled by #103, with #110 for the rest.
- The full scan at `ee9211d`. A first run at 17:21Z read 64 of 308 Actions logs before the API's hourly limit (spent by other work on the account) refused the rest; after the reset at 17:31:49Z the same command read 307 (run 46231071324 has no log), 17:32 to 17:48Z, with every other count unchanged. The conventions repo's floor still lists a repo GitHub made public that day (an open issue in the conventions repo drops it), so the run's conventions were a scratch copy without it.
- What the reading says: the tree holds 5 accepted lines, `CLAUDE.md` above the marker none, below it 5 lines of the conventions repo's text; the current text of issues and pull requests 96 matching lines in 26 items (#110, whose body was corrected from the earlier quick count of 123 lines, which had taken the R&D line for a private reference); 202 of 886 commits hold a name, 5 of them this branch's (the scrub's removed lines); none in the Actions logs or the 44 commits only `gh-pages` holds.
- `research/public.md`: the remedy, the new table with the current text apart from earlier revisions and the R&D line as its own kind, "What the counts say", "How the review was made", and the flip's steps 1 to 3. The places and the added terms kind are a comment on the first-user repo's issue 51.

## Code-check round 1, 2026-11-29
- Seven findings, all real; fixed. The first-user repo's pattern was case-sensitive and read `_` and `-` as part of a word, so the scrub and the scan both missed the name capitalised and inside identifiers: 6 tree lines in 5 files (two of them this branch's own), and history short. The pattern now ignores case and takes `_`/`-` as boundaries (terms in the first-user repo's issue 51 updated); the 6 lines reworded.
- The revisions deleted by hand are every earlier revision of #8 and #6 that names the course and every earlier revision of #27's body, not "three": `CLAUDE.md`, `research/public.md`, #8's body and #110's body (with the measured counts) say so.
- `CLAUDE.md`'s pre-archive check names where its terms and floor come from, and what to do when the conventions repo's floor still lists a repo made public.
- `public_scan.py` reads merge diffs too (`--cc`); `research/public.md` names the Actions artifacts as not read, and describes the text below the marker correctly.
- The records_fdis_compare log matches the script's printing (padding, case, the table's header); the archived CSV keeps its CRLF line endings, so its diff is the one changed line.
- The full scan again at `e1b1397`, 18:32 to 18:47Z, with the widened pattern and merge diffs: history now 708 lines in 88 commits for the first-user repo (629 and 82 before; the widening, the merge diffs and this branch's sixth commit together), host 391 in 96; every other column as before. `research/public.md` carries it.

## Code-check round 2, 2026-11-29
- Four findings, all real; round 1's fixes held and every number matched the third scan.
- The host kind read `_` as part of a word, the defect round 1 fixed for the first-user kind: it now takes `_` as a boundary (not `-`, which would count `grep -m1` and the like). One archived review line and one R variable in `data-raw/records_fdis_compare.R` (renamed `n_method1`) were the tree's hits; an in-flight comment on #8 is current text, for #110.
- The course kind missed a reversed path form in one archive line: reworded, and the kind matches that form.
- The bare-name kind counts only the conventions repo's bare list; the names the conventions repo leaves to a reader (ordinary words) are not counted. `CLAUDE.md` and `research/public.md` now state the rule by that definition instead of "no private repo".
- The history paragraph of `research/public.md` no longer says all of the branch's history hits are removed lines.
- The full scan a fourth time, at `866e5f1`, 19:32 to 19:47Z, with the round 2 terms: host 399 lines in 99 commits and 11 current lines (the added one is the in-flight comment on #8), course 30 in 14; 210 of 890 commits hold a name, 7 of them this branch's; current text 97 lines in 27 items. `research/public.md`, #110's body and the first-user repo's issue 51 carry it.

## Code-check round 3 and the enumeration, 2026-11-29
- Three findings, all real; the second inside round 2's fix (its host pattern stopped counting a host name followed by `-`). Fixed: the host kind takes `_` and `-` as a boundary on its right, `_` only on its left; the login kind counts a second login's config directory, and the one archived line holding it is reworded; one count in `research/public.md` (26 items, split across a line) now says 27.
- Since rounds 2 and 3 each found a defect inside the fix before them, the loop ends on an enumeration (`review-enumeration.md`): 93 private terms, as bare strings, over all 742 tracked text files, case ignored, any non-alphanumeric boundary. Every hit is accepted or not the name. The probe's own first form had a trailing boundary on path prefixes that hid the four test placeholders; fixed before the run recorded.
- The tree-only form then found five lines in this branch's own review files that quote a private form (the reviewers' wording); reworded, so the tree holds only the accepted lines.
- `research/public.md` no longer lists the private memory repo among the example names.
- The final full scan at `1bc01ab`, 20:32 to 20:47Z, with the round 3 terms: login 153 lines in 54 commits in history (151 and 52 before); 212 of 892 commits hold a name, 8 of them this branch's; every other count as the fourth run. `research/public.md` carries it.
- Review verdict: ended on an enumeration after 3 rounds, inside-a-fix yes (`review-verdict.md`). Validation: the tests that read edited files pass (no file under `R/` changed, so no bundle digest moved); the alignment check passes for all three models; the planted-defects runner 118 of 118. `main` has not moved.

## After the PR opened, 2026-11-29: the conventions repo and the governance repo by role
- The owner asked that peek's text name neither the conventions repo nor the governance repo (in their words, scrub the two repos' names). Every repo use in the tree is rewritten by role ("the conventions repo", "the governance repo"), in 63 files; the English word "logic" stays. Left: `CLAUDE.md`'s marker line, which its tooling writes and reads, the same marker as a constant in `data-raw/public_scan.py`, and the conventions repo's own generated text below the marker (24 lines), which changes only where that repo writes it.
- The terms file gains a kind for the two names (the marker blanked); it is posted to the first-user repo's issue 51. #110's scope gains the same names in current issue and pull-request text.
- The owner also asked to file the issue lifting the scan into the conventions repo: done, outside this repository.
- Code-check round 4 (`review-round4.md`) read the three commits after the verdict: six findings. Fixed: this file's own quote of the instruction named both repos; `research/public.md` now says what the new kind counts for each name; five sentences the rewrite mangled; the archive README's byte count and its count of rounds; a lesson's unmeasured call count. Accepted: identifiers of the conventions repo's shared shell code inside archived commands are written with a `<conventions repo>` placeholder, at the owner's word that the name goes; the originals are in git history and that repo.

## #110 taken into this pull request, 2026-11-29
- At the owner's word, #110's work joined this branch. A scratch script read the title, body, comments, reviews and review comments of the 34 items the sixth scan named, rewrote their current text with the tree's rules (the R&D tracking line left as it is), and wrote every change to a diff that was read before any edit. Read and refined once: a bare organisation-qualified name, a possessive after the conventions repo, and a capital after bold text. Applied to 33 texts; a second dry run found nothing to change.
- The same scan's reading of all 81 issues and 30 pull requests at 23:45Z: current text holds no line of any kind but the R&D tracking line (28 lines). Earlier revisions keep theirs, by the remedy.
- `data-raw/public_revisions_list.py` lists the revisions the owner deletes by hand and exits 1 while any remain: 15 on 2026-11-29 (#8's body 6, #6's body 2, #27's body 7). Shown both ways: with the terms file's course pattern made to match nothing it lists only #27's 7.
- Code-check round 5 (`review-round5.md`) read #110's edits, the revision list and the new prose: two stale numbers in GitHub text (the PR body's round count, #110's R&D line count), both fixed; the API edits, the script and every other number held.
- Triaged with the owner, 2026-11-30: #8's and #6's revisions name the course only in passing; #27's survey design was in its current body (the gate's answers) and in 3 of its 7 earlier revisions; after the rewrite the old current body made it 4 of 8. At the owner's word the answers in #27's current body are rewritten generically (the specifics are in private memory), and the owner deletes the old versions. `data-raw/public_revisions_list.py` now lists #27's revisions by a `design` kind of the terms file, not all of them: 12 to delete (6 of #8, 2 of #6, 4 of #27).
- Code-check round 6 (`review-round6.md`): the script sound; four stale statements (the docstring's date, the PR body's byte count, the remedy sentence in `research/public.md` and #110's body that still read as every revision of #27, and this file's count) fixed; and #27's rewrite still credited the answers to the owner's records, against the private rule that issue text never presents the design as the owner's. That paragraph now says only when the questions were asked and settled; the revision it leaves behind is the 13th to delete, and the terms file's `design` kind names its phrase.
- 2026-11-30: the owner deleted the 8 revisions of #8 and #6 that named the course, and chose to leave #27's earlier revisions: its current body is generic, and the detail is a sampling design, not money or a client. `data-raw/public_revisions_list.py` checks #8 and #6 only and reads 0.
