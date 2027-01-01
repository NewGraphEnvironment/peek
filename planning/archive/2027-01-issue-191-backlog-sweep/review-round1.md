# Review round 1: batches 35 to 38, moves 30 to 32, and their issues

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under "Mechanisms" (table rows and evidence blocks skipped; a few lines longer than 700 characters were cut), and "Documentation Staleness"; the other headings not read.
- `code-check-r.md`: "`deparse()` re-encodes non-ASCII, so it answers about itself rather than the file" and "Numeric routines that err at their edge, and `round()`" (the digest is a parse and deparse, and the claim under review is about a rounding); the other headings not read, since the diff holds no R.
- `code-check-shell.md`, `code-check-spatial.md`: no heading read; the sections under review use no shell or spatial tool.
- Index read in part (its opening and the heading searches above). The batch sections, `## Moves` and `## Order` were read from the checkout at 5c68b8f, the script's text for the same sections, and the issue bodies from file. The rest of the diff is outside this share.

## Findings

- **[severity: fragile]** planning/backlog.md:1020 (and `planning/active/backlog_edits.py`:86, and #196's body) — the list of places where the first claim about iNEXT's interval also stands is not complete, and the second claim has no list at all. The plan is told to say "which copies it sets right" from this list, so a session that follows it leaves these:
  - **First claim** ("starts above the species observed ... wholly above the truth"): `research/bayesian_alignment_richness.md`, which move 29 writes and this batch waits on. On the pushed branch it is there twice: lines 107-108, in full, and the row `interval_from_observed`. The branch's newer local commits word both as "before iNEXT rounds it", and the row then quotes the help's wrong sentence.
  - **Second claim** ("the interval where no species was detected once is short"): `vignettes/richness.Rmd`:295 ("its interval, where `iNEXT` can compute one, is short"), `research/recovery.md`:2181 ("the interval a short normal one"), and the alignment file's row `interval_none_added` ("It is short"). All three are in files the Touches line has, so only the sentence is short of them. On a survey of 200 units with 30 species in two units each and five in twenty, the fit's interval is 35 to 43.547 with both checks passing, so the article's sentence is as wrong as the help's.
  - The rest of the first list holds: article (lines 308 and 698), recovery notes (2178), `CLAUDE.md` (27), the comment above `richness_core()` (185), the script's header (20). Looked for with line breaks folded. Also seen, and no reason to add a path: the label of the mutation row `rich-fit-lower-inext`, and a test comment (`test-pk_fit_richness.R`:155), which is true of its own survey.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** planning/backlog.md:1026 (same copies) — "The row `visits_independent` of each file ... is read again" names the only row to read again, and says the others that cite the help "are renumbered". Two more rows of the richness file are about the very sentences #187 rewords: `interval_from_observed` and `interval_none_added`. In the local commits of move 29's branch (2b52f48) both say what the help says and that it is wrong, citing #187, so once the help is corrected a renumbered row states something false of it. `interval_none_added` is also anchored in the check's entry on the help line being reworded ("#' kind, which none of the papers above gives: a normal interval about a count a little above"), so its anchor moves too, not only that of `visits_independent`. The alignment check would stop on the anchor; it would not see the stale text.
  - **Rule:** code-check.md "Written data outlives the fix"

- **[severity: fragile]** planning/backlog.md:1019 (same copies) — "a small estimate's lower end is the species observed" is false as written. What has to be small is what the estimate adds, as #187's body says ("where the estimate adds little"). iNEXT 3.0.2: `ChaoRichness(c(20, 1, 1, 2), "incidence_freq")` is an estimate of 4.9 with 3 observed and a lower end of 3.171; `c(40, 1, rep(2, 25), 10, 12)` is 28.02 with a lower end of 28. A help sentence written from the file's wording would be a new false statement in a public page. Say "where the estimate adds little, the lower end it returns is the species observed".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Asked for by name

- **Do the added Touches paths cost a logged run? No.** `recovery_code_digest()` parses and deparses the files, which drops comments. On a copy of the tree with up to 60 comment lines reworded and one added in each of `R/pk_fit_richness.R`, `R/pk_fit_overlap.R`, `R/pk_diag_sample.R` and `data-raw/richness_range.R`, the digests of both models' recovery bundles and of the range bundle were unchanged; one line of code added changed it. The article, the recovery notes and `CLAUDE.md` are in no digest. `tests/testthat/test-recovery-bundle.R` compares those digests and no comment.
- **Is the Touches line complete?** Yes for every copy found, the alignment file included. No alignment file cites a line of `R/pk_diag_sample.R`.
- **Do #196 and #197 say what the file says?** Yes. By script, each batch's title, its whole text and its "why here" are in the body character for character; the bodies on GitHub equal the saved ones; the members, waits and titles agree. So each finding above is in #196 too.

## Sentences checked

"Held" means the source says it; gates, suggestions and plans that state no fact are not rows.

### Batch 35, move 30, #185

| sentence | source | verdict |
|---|---|---|
| lessons.md is 3,159 words, lessons_results.md 3,069, over a line of 3,000 | the research check, run now | held |
| fourteen lessons stand only in #185's body | #185, 14 numbered lessons | held |
| a topic "The references and the reads against the two books" can be split off | lessons.md:166 | held |
| most of the fourteen belong there | #185: 8 to 14 and several of 1 to 7 are about the reads | held |
| the second file is over by less | 69 against 159 words | held |
| splitting leaves each file 300 words under | topic sections of 557 and 880 words: 2,602 and 2,189 left | held |
| its topic on articles and their review | lessons_results.md:158 | held |
| `CLAUDE.md` and `research/README.md` say which file holds what | CLAUDE.md:305-307, README.md:28-29 | held |
| #132 wrote both files and found shortening loses a condition, a referent or the order | lessons_results.md, last lesson; #132's archive | held |
| prose only, no logged run | neither file is in `recovery_sources` | held |
| both are over their line; every branch reads them at its start and adds at its end (Order) | the check; CLAUDE.md:300-312 | held |
| #185: 3,069 on main, 3,102 once #65's addition merges | word counts on main and on #65's branch | held |
| #185: 3,106 with #56's lessons | the count then; 3,159 now, which the batch gives | held for its time |

### Batch 36, move 31, #179, #187, #181, #188, #196

| sentence | source | verdict |
|---|---|---|
| the two estimates with no model; two checks each | both fits' help; `diag_sample` methods | held |
| `?pk_fit_overlap` states nothing it takes as given | its roxygen, read whole | held |
| the article states three things | overlap.Rmd:248-257 | held |
| a fourth is stated nowhere | article and help | held |
| `?pk_fit_richness` states two of the article's three and leaves out the third | help "What the estimate is of"; the article's list | held |
| #187 names two more sentences, each true of some surveys and said of all | #187; help, "The interval, and what has none" | held |
| a survey that has found them all gets one wholly above the truth, says the help | pk_fit_richness.R:40-41 | held |
| iNEXT rounds to three decimals | `ChaoRichness` source, `round(out[-1], 3)` | held |
| a small estimate's lower end is the species observed | iNEXT, run | **false**, third finding |
| the interval where no species was detected once is short, says the help | pk_fit_richness.R:50 | held |
| the first claim stands in the article, notes, `CLAUDE.md`, comment, header | the five places | each held; **list not complete**, first finding |
| #181: 75.1% and 77.0% where the truth is 79.4%, both checks passing | recovery.csv `hundred`, `two_hundred` (0.75124, 0.77049, 0.79411); flags 0 | held |
| #188: on four designs fits that pass average further from the truth | recovery.csv `bias` against `bias_rest` for `many_rare`, `few_units`, `sixty`, `second_survey` | held |
| help text moves no digest, so no logged run | digests on a reworded copy | held |
| the rows that cite the help are renumbered | both alignment files cite file:line | held, but see the second finding |
| references.csv is anchored by text; two notes name a line number | rows for overlap.Rmd ("lines 251-253") and pk_fit_overlap.R ("line 18") | held |
| `visits_independent` of each file says the help should change | overlap file:212; richness file | held |
| its anchor in the check's entry moves | check entries of both models | held; not the only one |
| #80 writes the richness file, so this waits on move 29 | #80's branch | held |
| `research/README.md` says each file has a row that should change | README on #80's branch, lines 24 and 25 | held |
| a third row that fails would fail every survey under 400 detections | `recovery_rule_overlap`, 400 | held |
| a row or a note costs that estimate's logged runs | each `diag_sample` method sits in its own model's fit file | held |
| batch 37 or 38 pays for the same runs | digests, below | held |
| #187: 18.0 to 20.4, upper end 33.9 to 40.3, 15 observed, 5 once, 4 twice | run: 18.047, 20.387, 33.886, 40.306 | held |
| #187: 28 observed, 28.02, lower end 28 | iNEXT, run | held |
| #187: 35, and 35 to 43.5, both checks passing | the fit, run: 35, 35 to 43.547 | held |
| #181's table; 24 of 25 pairs inside at 200 detections, this pair the one outside | recovery.csv; recovery_smoothing.csv | held |
| #188's table; 5.9, 1.7 and 1.3 above among flagged fits, 0.9, 0.5 and 0.02 among the rest | recovery.csv with recovery_flags.csv | held |
| #179: occupancy's, multi-scale's and removal's help state what each assumes; `?pk_history_times` has events and the times against the sun | pk_fit_occupancy.R:9, pk_fit_multiscale.R:11, pk_fit_removal.R:10; pk_history_times.R | held |

### Batch 37, move 32, #180, #197

| sentence | source | verdict |
|---|---|---|
| four standard designs are four of the 45 pairs | `recovery_designs_overlap()`, `recovery_smoothing_overlap` | held |
| no design breaks what the estimate takes as given | the nine designs | held |
| `R/recovery-overlap.R` is in the digest of three bundles | `recovery_sources`; test-recovery-bundle.R:27, 515, 746 | held |
| 85, 56 and 67 minutes on 2026-12-02, beside other runs | started and finished lines of the three logs | held |
| the design test and the article say every hard design misses a condition | test-recovery-overlap-designs.R:37; overlap.Rmd:689 | held |
| occupancy's design test has the wording | test-recovery-occupancy.R:44-56 | held |
| the article stops unless four and five; number words end at ten; three more pass it | overlap.Rmd:55, 72; 9 + 3 = 12 | held |
| the design test, public.md, the notes' index and `hard_designs` have the count | designs test:6-7; public.md:20; the index on #65's branch:16; overlap file:202 | held |
| `?pk_fit_overlap` says every pair in range averaged within 0.02 at 400 | pk_fit_overlap.R:22-25; largest 0.013 | held |
| standard designs enter the run that chooses the interval | `recovery_interval_overlap`'s comment | held |
| the article's list of what was not tried names bursts and pooled places | overlap.Rmd, "What was not tried?" | held |
| #180: two of the four are the pairs furthest at 1.25 and at 1.5 | recovery_smoothing.csv: `night_2` with `dusk_uneven`; `dusk_even` with `dusk_wide` | held |
| #180: only `sharp_peaks` holds a pattern the tuning did not see, outside the rule twice | the designs; designs test:53 | held |

### Batch 38, move 32, #189, #197

| sentence | source | verdict |
|---|---|---|
| the three designs, and what each breaks | #189; the article's list | held |
| no design breaks one chance in any unit now | `recovery_designs_richness()` | held |
| `R/recovery-richness.R` is in the digest of three bundles | test-recovery-bundle.R:27, 579, 667 | held |
| 14 and 65 minutes on 2026-12-02; under a minute on 2026-12-26 | the logs (the last is 36 seconds) | held |
| the article stops unless ten hard and thirteen in all; number words end at thirteen | richness.Rmd:58, 74-75, 931 | held |
| public.md, the notes' index and `hard_designs` have the count | public.md:21; the index on #65's branch:17; richness file | held |
| the article stops unless each hard design misses one or two conditions | richness.Rmd:785-786 | held |
| the design test names the ones each misses | test-recovery-richness-designs.R:254-266 | held |
| a new argument's default is a setting the check asks a row for | bayesian_alignment_check-model.R:452-473 | held |
| the article's list names species mistaken for one another and a community that changes | richness.Rmd:918-924 | held |
| #189: two of thirteen designs break one of the three | `repeat_visits`, `repeat_few` | held |

### Moves, Order and paths

| sentence | source | verdict |
|---|---|---|
| move 30: batch 35, 1 issue; move 31: batch 36, 4 issues, waits on 29; move 32: batches 37 and 38, 2 issues, waits on 31 | the sections, the umbrellas | held |
| Order rows 35 to 38: issues, counts, gates | the sections | held |
| every path in the four Touches lines exists, or is marked new | main, but for the files moves 26 and 29 bring (`recovery_overlap.md`, `recovery_richness.md`, `recovery_guards.md`; `bayesian_alignment_richness.md`), each on its branch | held |

Private text in these sections and in the new umbrellas 196 and 197: read for hosts, home paths, private repositories and client names; nothing found.
