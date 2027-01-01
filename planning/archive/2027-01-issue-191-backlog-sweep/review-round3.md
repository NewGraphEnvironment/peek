# Code-check round 3, enumeration, U001 to U094 (#191)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all fourteen H3s under `## Mechanisms` (table rows and evidence blocks skipped); under "Rules that
  stand alone", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it" and
  "A link to a repo-hosted artifact must be *tracked*, not merely present". The other 21 headings by name only.
- `code-check-r.md`: "Moving prose into a code chunk hides it from tools that scan the document". The others by index line or name.
- `code-check-shell.md`: "`grep -c` prints the count AND exits 1 when it is zero" and "A variable in a sed replacement is parsed, so
  its `\` and `&` are not literal". The others by name.
- `code-check-spatial.md`: none in full, every heading by name; the diff has no spatial code.
- The index, the diff and the changed files were read from file: the index whole by heading, the diff for
  `planning/backlog.md` and the head of `backlog_edits.py`, the changed files for what the units name.

## Findings

- **[severity: bug]** planning/backlog.md:1013 (batch 36's Touches) and 1015-1031 (its text). #187's body was edited again at
  2027-01-01T04:28:49Z, after this pass wrote the batch, and the batch was not read against it since. The body now asks for a third
  correction, outside the help: the header comment of `tests/testthat/test-pk_fit_richness.R`, and `research/recovery.md` after
  it, give a variance as written out from the papers, and the coverage with no species detected in exactly two units has no row in
  `research/references.csv`. Two things follow.
  - `tests/testthat/test-pk_fit_richness.R` is not on batch 36's Touches, so a clash on it is not seen and a plan made from the
    batch leaves it out. Line 155 of that file also holds a copy of #187's second sentence.
  - The batch says what #187 asks for (one sentence, and two to set right) and leaves the third correction out.

  Places it reaches: batch 36, the body of #196 (a copy of it), and the batch's text in `planning/active/backlog_edits.py`:79 and
  `task_plan.md`. Earlier rounds changed this batch's text, and not this line. Fix: add the path, and a sentence naming the third
  correction; then write #196 back from the file.
  - **Rule:** code-check.md "Written data outlives the fix"
- **[severity: bug]** issue #187, its last line; planning/active/progress.md:118. The pass's pointer, "Move 31 of
  `planning/backlog.md`: read batch 36 there before planning.", is gone from #187. Its edit history has the line at 04:20:24Z and not
  at 04:28:49Z: an edit that reads as made from an older copy of the body took it out, and the pass's own edit at 04:34:00Z went on from there.
  The other eleven members have theirs, read now by API. `progress.md` says all twelve bodies name their move and batch. Why it
  matters: a session that starts from #187 is not sent to move 31, and plans it alone. Fix: put the line back, and read the twelve
  bodies again just before the pull request, since #187 and #185 were both edited while this review ran.
  - **Rule:** none
- **[severity: bug]** planning/backlog.md:1024 (U080). "On four richness designs the fits that pass both checks average further from
  the truth than all fits do." It is seven of the thirteen. In `research/recovery.csv`, the distance of the mean from the truth,
  all fits then those with no failed check: `sixty` 5.53, 6.11; `few_units` 14.31, 17.93; `many_rare` 14.88, 15.75;
  `second_survey` 5.97, 6.20; and, not counted, `one_fifty` 0.14, 0.36; `repeat_few` 5.80, 5.95; `even` 1.40, 3.58. The four are
  the rows of #188's table, whose own sentence ("on each of the four designs below") is true. Why it matters: the suggested answer
  for #188 is a sentence in `?pk_fit_richness` of what was measured, and this is the sentence it would be written from. The same
  text is in #196, `backlog_edits.py`:90 and `task_plan.md`:153. Fix: "on the four richness designs in its table", or "on seven of
  the thirteen richness designs".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

Mechanism of the first two: an issue's body moved after the pass had read or written it, while another session was at work on it.
Every member's body was read again now for it. #185 moved too, and the file no longer counts its lessons, so nothing else in batches 35 and 36 is stale.

## #196 against batch 36

Word for word the same: the title, the Touches, the text, the gate and the members (3,342 characters compared whole), and "Why
here" is the last cell of Order row 36. The member table's four titles are the issues' titles now. The body on GitHub is
the saved copy but for the title line the copy opens with. So both changes above go into both.

## Units

| unit | source opened | verdict |
|---|---|---|
| U001 | the frozen list in `findings.md` counted (30); open issues listed by API: today's less the three umbrellas, plus #27, is the same 30; Moves table at `96e2553`: 22, 24, 25, 26, 27, 29 unticked | held |
| U002 | API: #179 to #183 (5) and #185 to #189 (5), 0 comments on each of the ten; no mention of any in the file at `96e2553`; #193 and #194 end "Split from #28 ... at its plan gate". That every single was read is the pass's own account; each single's line was checked at U008 | held |
| U003 | `git show 96e2553:DESCRIPTION` 0.11.2; the merges of #190 (move 23, #47) and #184 (move 28, #56) are ancestors of `96e2553` | held |
| U004 | bodies: #179 to #183, #185, #186 from #56, #187 to #189 from #80; branches exist for moves 22, 24, 25, 26 and 29 and none for 27; #28's branch, decision 15, one reader a pull request | held |
| U005 | rerun, seed 1: 18.047 and 33.886, with the record added 20.387 and 40.306; `research/recovery.csv`: 0.75124, 0.77049, 0.77947 and 0.8645, 0.8985, 0.9145, as #181 has them | held |
| U006 | #187's edit history: the two sentences came at 03:51Z, the file's commit `5c68b8f` at 04:20Z. Rerun: `ChaoRichness()` 28, 28.02, lower end 28; the fit 35 to 43.547, iNEXT's own lower end 35.639. The body gained a third correction at 04:28Z, which the clause does not deny: finding 1 | held |
| U007 | #56's script rerun on the four models' files: 0 of 29, 1 of 2, 12 of 15, 2 of 3; those files are unchanged since `96e2553` | held |
| U008 | CRAN index: unmarked 1.5.2; crate issue 73 open, latest release 0.29.0; the eight singles walked: #29 and #51 wait, and #4, #5, #38, #97, #107 and #139 each have a question for a gate or the owner, in the body or in the file's line | held |
| U009 | pull request #195 merged 04:23:06Z, `DESCRIPTION` 0.12.0, #27 closed 04:23:07Z, after `5c68b8f` | held |
| U010 | fresh search, 12 subjects, issues and pull requests, this repo left out, and 8 wider ones. No open pull request on any. The open issues that hit were opened at the match, or for the wider searches read by title: other work that shares a word. One exists in a private repository that uses this package's estimates, and one tracks the work; neither asks for any of it, so no batch changes | held |
| U011 | the conventions repo's script run on `96e2553`'s copies and on the checkout: 24,282; 3,159 then 3,215; 3,069; 4,865; 3,221. Of the 13 files, no other is flagged | held |
| U012 | the diff's only addition under `## Closed and transferred` is #27, closed by its own pull request | held |
| U013 | API: #191, "Backlog sweep 2027-01-01" | held |
| U014 | #185 open, in batch 35; 1 member | held |
| U015 | #196's title and table: 4 members; move 29 open, not ticked | held |
| U016 | #197; batches 37 and 38, one member each; waits on 31, as batch 37 says | held |
| U017 | #198; 3 members; batch 39 says why it waits on 29 | held |
| U018 | #193 open; 1 member | held |
| U019 | #194 open, its last line says after move 22; 22 is ticked | held |
| U020 | batch 35's gate; `CLAUDE.md`:312-319 is the rule that every branch reads and adds; both counts over 3,000 | held |
| U021 | batch 36's gate and the four bodies. "One run serves all four": the check reads all models in one run | held |
| U022 | #180; batch 37's gate and cost | held |
| U023 | #189; batch 38's gate; `new_pk_fit` with no likelihood in both fits | held |
| U024 | #182 edits the pattern file, #183 overlap's, #186 the check: all three | held |
| U025 | #193, "Open for the gate": the reader's name alone; its decisions are listed above it | held |
| U026 | #194, "Open for the gate": items 1 and 3 open, 2 answered; `R/records-pcr.R` on main opens a workbook with readxl | held |
| U027 | number only | no claim |
| U028 | both files were cut under 3,000 words by #132 and are over now: 3,215 and 3,069 | held |
| U029 | Moves row 30 is #185 and batch 35 | held |
| U030 | `research/lessons.md` exists | held |
| U031 | `research/lessons_results.md` exists | held |
| U032 | absent from the tree, as "a new" says | held |
| U033 | absent from the tree, as "a new" says | held |
| U034 | `research/README.md` exists, and names the two files | held |
| U035 | `CLAUDE.md` exists, and names the two files | held |
| U036 | the conventions repo's script at HEAD: 3,215 and 3,069; its limit 3,000. #185 holds lessons 1 to 20, 1 to 7 from #56 and 8 to 20 from #80; a search of `research/` and `CLAUDE.md` on main and on #80's branch finds none of four of their phrases, and #80's branch leaves `research/lessons.md` as it is | held |
| U037 | the topic is `research/lessons.md`:169, 556 words; without it the file is 2,659. The 20 lessons walked against the topics: 14 or so are of reads, rows, searches and closing lists, the rest of write-ups | held |
| U038 | 69 over against 215 | held |
| U039 | `CLAUDE.md`:312-317; `research/README.md`:28-29; no other file outside `planning/` but the two themselves, each of which names the other | held |
| U040 | #132's archive, README line 11 and findings lines 82-84; both files' headers say produced by #132. #103 first made `research/lessons.md`, and #132 rewrote it whole | held |
| U041 | no path of the six is in `recovery_sources` | held |
| U042 | a gate; the topic exists | held |
| U043 | `research/lessons_results.md`:158 is the topic; #185 puts some of its lessons under it | held |
| U044 | an instruction | no claim |
| U045 | follows from a move of text | held |
| U046 | reachable: 2,659 and 2,190 words once each topic is out | held |
| U047 | label | no claim |
| U048 | #185 | held |
| U049 | number only | no claim |
| U050 | #196's title | held |
| U051 | Moves row 31 is #196 and batch 36 | held |
| U052 | `R/pk_fit_overlap.R` exists | held |
| U053 | `R/pk_fit_richness.R` exists | held |
| U054 | `R/pk_diag_sample.R` exists; `?pk_diag_sample` is in the gate | held |
| U055 | `man/pk_fit_overlap.Rd` exists | held |
| U056 | `man/pk_fit_richness.Rd` exists | held |
| U057 | `man/pk_diag_sample.Rd` exists | held |
| U058 | `vignettes/overlap.Rmd` exists; line 248, the list #179 adds to | held |
| U059 | `vignettes/richness.Rmd` exists; lines 295 and 308 hold both sentences | held |
| U060 | `data-raw/richness_range.R` exists; line 20 holds the first | held |
| U061 | `research/recovery.md` exists; lines 2177 to 2182 hold both | held |
| U062 | on #65's branch, where richness's section goes | held |
| U063 | `research/bayesian_alignment_overlap.md` exists | held |
| U064 | on #80's branch | held |
| U065 | `data-raw/bayesian_alignment_check.R` exists | held |
| U066 | `data-raw/logs/bayesian_alignment/` exists | held |
| U067 | `research/references.csv` exists; rows on both help pages | held |
| U068 | `research/README.md` exists | held |
| U069 | `CLAUDE.md` exists; line 27 holds the first | held |
| U070 | `NEWS.md` exists. Each of the 19 paths is right; the list is one short: finding 1 | held; the list is short |
| U071 | `R/pk_fit_overlap.R`, `R/pk_fit_richness.R`: no likelihood, the convergence and goodness-of-fit rows not run, two sample checks that run in each. The article beside them is named in the next sentences | held |
| U072 | label | no claim |
| U073 | `R/pk_fit_overlap.R`:1-88 read whole: no sentence of what is taken as given | held |
| U074 | `vignettes/overlap.Rmd`:248-257, three; the fourth searched for in `R/`, `man/`, `vignettes/`, README and NEWS: none. It stands in the alignment file's row `detection_even`, which is where #179 comes from | held |
| U075 | label | no claim |
| U076 | `R/pk_fit_richness.R`:23-27 has the first two; `vignettes/richness.Rmd`:314-321 has three | held |
| U077 | #187's body; `R/pk_fit_richness.R`:38-41 and 47-50; each example rerun breaks its sentence. The body names a further correction outside the help: finding 1 | held |
| U078 | first: `CLAUDE.md`:27, `data-raw/richness_range.R`:20, the comment at `R/pk_fit_richness.R`:185, and the article and recovery notes. Second: `tests/testthat/test-pk_fit_richness.R`:155, the row `interval_none_added` on #80's branch, the article 295, the recovery notes 2181 | held |
| U079 | `research/recovery.csv`: 0.75124, 0.77049, truth 0.79411; `research/recovery_flags.csv`: 0 of 2,000 fail either check at both sizes | held |
| U080 | `research/recovery.csv`, `bias` against `bias_rest`, all 13 richness designs walked: 7 and not 4. Finding 2 | **false** |
| U081 | `recovery_code_digest()`, `R/recovery.R`:305-328, parses and deparses, so a comment changes nothing; `data-raw/richness_range.R` is changed in its header alone | held |
| U082 | every `file:line` in the five alignment files walked: only overlap's (19 on these files) and richness's (18) cite a file this batch edits; the pattern's, multi-scale's and removal's cite none | held |
| U083 | the 37 rows on this batch's files walked: two notes name a line of the file, `vignettes/overlap.Rmd`'s (lines 251-253) and `R/pk_fit_overlap.R`'s (line 18) | held |
| U084 | overlap's row, line 212, and richness's on #80's branch, line 229: both "should change"; each has its anchor in its entry of the check | held |
| U085 | a rule; it reaches rows and paragraphs in both files (#179 and #181 in overlap's, #187 and #188 in richness's) | held |
| U086 | `research/bayesian_alignment_richness.md` is on #80's branch and not on main | held |
| U087 | `research/README.md`:24 on main, and line 25 on #80's branch: "the row that should change" in each | held |
| U088 | #181's three options | held |
| U089 | #181, option 2; both counts would be rows, so either species under 400 fails one | held |
| U090 | #188's two options | held |
| U091 | `R/pk_fit_overlap.R` and `R/pk_fit_richness.R` hold `diag_sample` and are in their models' `recovery_sources`. That the measurement is an issue of its own is the plan's | held |
| U092 | batches 37 and 38 each rerun those bundles | held |
| U093 | label | no claim |
| U094 | #196's table: the same four, each open | held |

94 units, U001 to U094, each with its own line; none is left.
