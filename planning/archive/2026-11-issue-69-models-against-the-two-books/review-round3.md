# Review round 3: the mechanism, and the enumeration put to the test (#69)

Reviewed at `86d6525`, 2026-11-25, 17:07 to 17:29 UTC by `date -u`. Rounds 1 and 2 were not
seen before the brief; their four findings files were read as part 1 asks. Both the scripts and
the research files are covered.

## Checklist read

- The index: its Python, R, shell and general sections read in the file. The spatial
  section's 98 headings were read as the project's `CLAUDE.md` carries them (the same index),
  not from the file.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3s under "Mechanisms" (table rows skipped).
  "Documentation Staleness" in full; "An assertion that matches an interpolated value cannot
  see the claim around it" and "Extracted PDF text carries corrupted glyphs, and a tolerant
  parser turns them into wrong numbers" in part (their rule and first table). 21 headings not
  read.
- `code-check-r.md`: 6 of 132 headings, each its rule and first paragraphs, not the whole
  section: "`source()`ing a config into the render environment leaks it into the next render",
  "A `data-raw/` script must load the source tree, not the installed package",
  "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising", "Rscript reads a
  script as it runs", "`$` on a list partial-matches", "`paste()` with a zero-length argument
  returns length ONE". 126 not read.
- `code-check-shell.md`: 3 of 75: "A verification command can be shadowed by a shell function
  or alias" and "A Python CLI redirected to a log writes nothing until it exits" in full,
  "`git worktree prune` deregisters every missing worktree in the repo" in part. 72 not read.
- `code-check-spatial.md`: none of 98 (nothing spatial in the diff).

## What was run

Two clones under the scratchpad: `r3/peek` (kept as committed) and a clone of it,
`r3/plant/peek`, for planted defects. Both are clean by `git status --short` now; the one log
the check rewrote in `r3/peek` was restored with `git checkout`. The repo's checkout was not
touched but for this file.

- The check as committed: `PASS`, exit 0. Occupancy 25 quotes, 119 citations, 53 rows, 24
  settings, 31 numbers; multi-scale 4, 57, 37, 29, 19.
- The planted-defects runner as committed, 17:11:13 to 17:17:28 UTC, tree "as committed":
  **116 defects, 116 as expected; 68 failures the check can report (64 `bad()` calls and 4
  reasons), 66 seen red, 2 excused.** These are the numbers `planning/active/findings.md:550`
  states before the run.
- `python3 planning/active/enumeration/quantified_list.py`: 159 lines, 100, 52, 2 and 5 by
  file, as the enumeration says.
- Scripts written for this round, each over the clone: the lister's own filter run over the
  14 sentences rounds 1 and 2 found, at the commit each was found at; the changed sentences the
  filter leaves out (75), searched for the brief's other words, ordinals, superlatives and
  numbers; every bold verdict in the prose of both files held to its row's verdict; every
  number of the multi-scale file held to the enumeration's table of numbers; the pattern
  file's quantified sentences that stand word for word at the base, and which of them moved;
  no `file:line` outside either table; the tripwires' lines counted over each model's files.
- Both books' whole text (`pdftotext -layout`) searched for an optimiser's limits and for the
  model's topics; BDA3 pp. 89, 146, 311, 312, 313 and 465 and Rethinking p. 211 opened.
- `research/recovery.csv`, `recovery_flags.csv`, `recovery_gof.csv`, `recovery_starts.csv`,
  `recovery_states.csv` and `recovery_penalised.csv` read for the numbers of both files.
- A numerical probe of the algebra the statistic's row rests on (below, part 2b).
- `gh issue view` for #19 to #23, #33, #38, #39, #40, #44, #49, #52, #56, #64, #68, #69, #80
  and #81.

## Part 1: the mechanism

In my words, from the four findings files: **a statement was written from another statement
of the fact, not from the thing it is about.** The other statement was the neighbouring
sentence, the plan's box, the prose the consolidation deleted, a source file's bold lead-in, a
reviewer's "true instead", or the script as it was before the split. Each such statement is a
copy, and a copy is right only until the thing, or the sibling it was copied from, moves. That
is why 8 of round 2's 13 findings were inside round 1's fixes: a fix is the newest copy.

It has three faces, and the enumeration states one and a half of them.

1. **A sentence that counts or quantifies** ("every such fit", "the one exception", "ten rows").
   This is the enumeration's statement, and it is right.
2. **A sentence that says what a source says or does, with no quantifier in it**: "The
   documentation says so", "sets it aside", "whose first word is", "at the least site detection
   the rule allows". The enumeration does not name this face. Its filter reaches such a sentence
   only when another word of the sentence happens to be on its list (below, 2a).
3. **A guard or a list whose scope is a copy of a set taken when it was written**: a tripwire
   counted over "the models' files" after the script became one model a run; `models` held to
   `reviews` one way; a header's list of names. The enumeration has the scripts' half of this
   ("one fact written twice with nothing holding the copies equal"). It misses that its own
   candidate set is an instance: its file list names five files and its parser reads four
   (finding 4).

**Every place the mechanism reaches**, with what holds each. "Run here" means the sentence
was run over what it names in this round.

| place | how many | held by | state |
|---|---|---|---|
| quantified sentences the branch wrote or changed | 159 | the enumeration's last column | 78 run here: all hold but #1, #27 and #49 (findings 1 and 3) |
| the two table rows of `research/README.md` the branch wrote or changed | 2 | nothing: outside the set (finding 4) | run here: both hold (37, 26, 11 and 53 are the entries' counts; the parts the row names are among the eleven rows that are the model's own; four rows cite no page, as the row allows) |
| sentences that attribute or characterise with no quantifier, multi-scale file | 51 outside the set | the read | run here: one overstated (finding 2), one sibling of a fixed limit (finding 5) |
| pattern-file quantified sentences standing word for word at the base | 112 | outside the set by construction | 2 moved place; the one that carries measurements ("On the three low-detection designs every penalty ...") run over `recovery_penalised.csv`: holds |
| bold verdicts in the prose against the table's verdicts | 16 and 38 pairs | nothing in the check | script here: 0 mismatches |
| counts of rows written as words or digits in prose ("Thirty-seven ... twenty-six ... eleven"; "Fifty-three", "Four", "Nine", "Six"; README's 37, 26, 11, 53; `CLAUDE.md`'s "four of them") | 12 | nothing: planted "Thirty-nine ... twenty ... nineteen" in a copy, `PASS` | true today |
| which models are read: `models`, "The models" in the pattern file, `CLAUDE.md`'s paragraph, two README rows | 4 copies | the check holds `models` to `reviews` only | agree today |
| issue bodies the files point at: #81, and #11 to #14's lead-ins | 5 | nothing | #81 carries a sentence round 2 cut back in the file (finding 6); the four lead-ins as round 1 noted |
| the scripts' pairs | the table's 10 | as its last column says | five planted here, all red (part 2d) |

## Part 2: the enumeration put to the test

**(a) The candidate set.** The script gives 159, the table's count. Three things about the
set do not hold as the enumeration states them.

- It says the set has the changed sentences of `research/README.md`. It has none (finding 4).
- The lister's own filter over the 14 sentences rounds 1 and 2 found: 12 are in the set and 2
  are not ("The documentation says so", no word of the list; and the README row, which the
  lister never splits). Three of the 12 are in the set only by another word of their sentence:
  "at the least site detection" by `3 replicates` and `60 sites`, "sets it aside" by `each`
  and `neither`, "whose first word is" by `one`. So the word list is a proxy that held for
  the findings it was made from.
- The filter leaves a number word out when " is", " was" or " of them" follows it, which the
  enumeration's description does not say. One changed sentence that counts was dropped by it:
  `CLAUDE.md`'s "four of them were questions about what a `pk_fit` carries". Run here: #19 to
  #22 are the four, and #21 closed last, 2026-11-20. It holds.

Of the 75 changed sentences outside the set, 14 hold one of the brief's other words, an
ordinal, a superlative or a number. Each was read. Two are measurements with no word of the
list, and both hold: `stop_case`'s "biases of +0.000, +0.004 and +0.003" (0.00029, 0.00352,
0.00311 in `recovery.csv`) and the pattern file's "on 200 such surveys mean occupancy was
0.505", which stands from the base. The sentences found untrue or overstated are findings 2
and 5.

**(b) The evidence.** 78 of the 159 rows were run over what the last column names: #1, #5,
#6, #9, #11, #13, #14, #17 to #19, #22 to #27, #34 to #38, #40, #41, #43, #45 to #47, #49,
#50, #52 to #55, #59 to #65, #67 to #69, #71 to #74, #76, #77, #79, #81 to #85, #87 to #89,
#91, #92, #94, #96, #100, #121, #126, #133, #134, #141 to #143, #147, #151, #153, #155 to #159.
Three do not hold as written: #1 (finding 3) and #27 with #49 (finding 1). The rest hold. Two
worth recording:

- #17 and #66, "with equal samples and replicates the fitted number of samples with a positive
  equals the observed number". Probed numerically with the package loaded from the clone: on
  balanced surveys of 40 x 5 x 6 the fitted and observed counts agree to 1e-4 (30 and 29.99994;
  72 and 72.00008; 53 and 53), with theta differing among sites too (64, 66, 60 each side). On
  the `goby_like` shape they do not (118 against 137.6; 196 against 162.8), nor with replicates
  missing at random (67 against 66.5). So the condition round 2 wrote into "In brief" is the
  right one, and it is needed.
- #147, the penalised fit. At sd 10 the boundary shares above zero are `falling_p` 0.0015,
  `low_p_psi_0.8` 0.0015 and `split` 0.027; at sd 2.5 and 1.5 none; the six standard designs
  meet the bar at all three; mean occupancy falls and mean detection rises on all three
  low-detection designs at every scale. Round 2's exception is right.

**(c) The table of numbers.** Every number the multi-scale file writes in digits is in the
table with the right source (a script over the file: nothing left over). One measured count
written as a word is not there: the "four surveys" of the row `standard_rule`. Its sentence
names `data-raw/multiscale_samples.R`, and `research/recovery.md:1070` has the four. The
table's "held by" for 0.808 and +0.035 is "the entry's `numbers_other`": that list exempts a
number from the pool and holds it to nothing, so the two rest on the read of
`research/recovery.md` (0.808; +0.0354), which is right.

**(d) The scripts' pairs.** Planted in `r3/plant/peek`, each watched red and restored:

| planted | printed |
|---|---|
| `|ridge` added to the pattern's copy of `likelihood_no_prior`'s words alone | `FAIL the tripwire likelihood_no_prior looks for /penal|prior|occuPEN/ in this model's entry and for /penal|prior|occuPEN|ridge/ in the pattern's: one row's words, written twice, that differ` |
| `|akaike` added to multi-scale's copy of `aic`'s words alone | the same failure, for `aic` |
| multi-scale's count for `aic` 4 to 3 | `FAIL choice aic: 4 lines of this model's code match /aic/, where its row was written against 3` |
| "199 of them by default" to 99 in a copy of the multi-scale file | `FAIL the setting pk_fit_multiscale(nsim) is 199 in the code, and its row gof_simulate_plugin does not hold it` |
| "within 0.02" to 0.03 in the pattern file's row `bar`, `multiscale` run | `FAIL the setting recovery_bar[bias] is 0.02 in the code, and the pattern's row bar does not hold it` |

The runner's 116 cases cover the other rows (the `pattern` list three ways, `models` and
`reviews` both ways, the pins on both files). The row for the books' files and offsets is read,
not run: `data-raw/references_check.R:127-139` compares the file and offset of BDA3, the one
book the references record holds, and fails if the line's form changes.

Pairs the table lacks. Each agrees today, so none is a finding; they are places the mechanism
reaches in the scripts with a comment as one copy:

- the five CSVs of the number pool: the check's header (`check.R:44-46`), the body's comment
  (`check-model.R:247`) and `csvs` (`check-model.R:249`);
- the lines a tripwire counts, said in each entry's comment (`check.R:191-193`, `:292-294`):
  counted here, both right (one made and three passed for occupancy; two of the fit and two of
  `R/fit-object.R` for multi-scale);
- the runner's "four in the check ... three in `data-raw/pages_read.R`" (`mutate.py:21-23`):
  four and three;
- which model is the pattern: `models[1]`, the runner's `MODEL`, and the fixture's
  `# entry: occupancy`. A change to the first fails loudly.

## Part 3: inside round 2's fixes

Each fix read against what it names.

- **The new guard** (`check-model.R:405-410`): fires from either copy (above). Its case in the
  runner narrows multi-scale's copy and expects one failure; with the guard gone the narrowed
  words still count no line, so the case would read NOT AS EXPECTED. It is evaluated only in a
  block of a model beside the pattern and only when the package loads, and a run that cannot
  load the package fails anyway. Sound.
- **"this model's code"** in the failure and five expectations of the runner: the five are at
  `mutate.py:298, 433, 435, 437, 469`, and each case passed.
- **The body's header** (`check-model.R:4-8`): "the constants it sets above its entries" are
  `books`, `verdicts`, `needs_page`, `book_names`, `frag_min` and `near`, all above the first
  entry. True.
- **The runner's two sentences** (`mutate.py:29-31`, `:114-117`, `:335-338`): every run names
  one model; the pattern's rows in a second-model run come from the pattern entry's `file` in
  the tree the case runs in. True.
- **The check's header** (`check.R:81-82`): 66 of 68 seen red and 2 listed with a reason. True.
- **The multi-scale file**: "as both books compute" (BDA3 p. 261, Rethinking p. 211), "where
  BDA3 takes a written or a numerical one" (p. 312), "a method BDA3 names" (p. 313), "which
  BDA3 asks for sometimes" and "the clause, which opens with the word sometimes" (p. 311): each
  on its page. "In the one such scenario measured it rejected each of 200 surveys" and "no more
  often than sound ones": 1.000 of 200, and 0.020 against 0.045. "With equal samples and
  replicates": probed (2b). "A measured number is the logged run's unless its sentence says
  where else it is from": run over every sentence with a measured number, and it holds. Its
  sibling in the header paragraph was left (finding 5), and "an exception its entry names" sits
  in a sentence that is still wider than the check (finding 3).
- **The pattern file**: `gof_refit` is as Phase 1 left it; the `split` exception is the CSV's;
  "for each model the check reads" is true of two.
- **`planning/active/findings.md:214`**: "Eight rows" names eight.

## Findings

No bug. Six things, all `fragile`.

- **[severity: fragile]** `research/bayesian_alignment_multiscale.md:110` and `:173` (row
  `optimiser_limits`), with `planning/active/review-enumeration.md:72`, `:94` and `:217-219` —
  "The limits on the search are numbers neither book sets", and the enumeration's claim that a
  universal negative was run and holds: "no page of either book names a tolerance or an
  iteration limit for an optimiser". BDA3 does, in chapter 18. Under "Using the EM algorithm
  to find the posterior mode", printed p. 465: "The EM algorithm is considered to converge when
  none of the parameter estimates changes by more than a tolerance criterion, which we set here
  to the unnecessarily low value of 10^-16." Ran `pdftotext -layout` over the whole book and
  searched for `tolerance`: one hit that is about a search; then
  `pdftotext -f 475 -l 475 -layout`, which shows the sentence on the page headed "18.6. EXAMPLE:
  AN OPINION POLL IN SLOVENIA 465". Rethinking has no such passage (searched
  for `tolerance`, `maxit`, `reltol` and `converge`: 25 lines with the last, none about a search). So the enumeration's rows #27 and #49 rest on a search
  that has a hit. The file's sentence is true only of peek's two numbers, 1000 and `1e-12`; the
  book does set a convergence tolerance for a mode-finder, on the change in the estimates, and
  says of a very small one that it is unnecessary, which bears on `1e-12`. True instead: neither
  book gives a limit for this kind of search; BDA3's one worked tolerance is EM's, 1e-16 on the
  change in the estimates, which it calls unnecessarily low (BDA3 ch. 18, p. 465). The page is
  not among the pages read. INSIDE the enumeration (two rows whose evidence does not hold);
  outside round 2's fixes.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_multiscale.md:184` (row
  `gof_keeps_missing`) — "A rule that stops after a batch is not read, and the check fails its
  sound surveys". What was measured is one construction: the scenario where the model holds,
  replicates 4 to 6 not run where the first three showed a positive, 20 of 20 rejected at seed
  61 with 39 simulated surveys each, and a reviewer's 40 of 40 (`research/recovery.md:1013-1019`,
  whose bold lead-in the row copies). The help page says less: "it can fail a survey the model
  fits" (`R/pk_fit_multiscale.R:41-42`). A rule with a smaller first batch, or a survey with few
  positives, stops fewer samples and is not measured. This is the sibling of "rejects every such
  survey", which round 2 cut back to its one scenario, in the present tense and with no word of
  the enumeration's list, so the set does not hold it. True instead: in the one such rule
  measured the check rejected each of 20 sound surveys. INSIDE the enumeration (a sentence the
  set lacks); outside round 2's fixes.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/bayesian_alignment_multiscale.md:10-12` — INSIDE a round-2
  fix, and row #1 of the enumeration. "each number written to three or more decimals held to a
  cell of the recovery CSVs or to an exception its entry names". Round 2 changed the count of
  exceptions and left the "each". A number inside a code span is not read (the check's header
  says so), and the row `two_starts` writes one: `` `0.001` ``. Planted in a copy: that span
  changed to `` `0.123456` ``, then
  `MD=<copy> Rscript data-raw/bayesian_alignment_check.R multiscale`: `numbers: 19 written to
  three or more decimals` and `PASS`. Control, the same number outside the span: `FAIL the
  number 0.123456 is in no recovery CSV`, 20 numbers. Round 2's reader named this in a
  parenthesis of its first finding and the fix did not take it. True instead: each such number
  outside a code span.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/review-enumeration.md:24-34`, with
  `planning/active/enumeration/quantified_list.py:13` and `:21` — INSIDE the enumeration. It
  says the candidate set is "every sentence of ... `research/README.md` ... that is not in that
  file word for word at the base" and holds a word of the list, and counts "159 sentences: 100
  ... 52 ... 2 ... 5", which gives that file none. The lister reads a table row only when it
  opens ``| ` `` and drops every other line that opens `|`; the README's rows open `| [`. Run
  here: it reads 4 sentences from that file, the prose above the table, and neither of the two
  rows the branch wrote or changed. Those two rows hold three and seven matches of the list
  (`53 choices`, `each`, `every`; and `37 choices`, `26 of`, `each`, `one`, `the one`, `three`, `two`). One of
  round 1's findings was in that very row ("each with ... a page"). The zero read as "nothing
  there to list". Both rows were run here and hold, so nothing in the README is untrue; what
  does not hold is the enumeration's statement of what it covers. The same paragraph does not
  say the filter drops a number word before " is", " was" or " of them" (part 2a).
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `research/bayesian_alignment_multiscale.md:18-20` — outside the set
  (no word of the list), and the sibling of a sentence the enumeration itself changed. "The
  numbers are multi-scale's rows of `research/recovery*.csv`, the logged run of
  `research/recovery.md`, unless a sentence says they are occupancy's or names another run."
  The enumeration changed the limit at `:218` from "A number" to "A measured number" because
  "the file also gives the code's own values (a level of 0.95, 199 simulated surveys, the
  rule's eight), which are no run's" (`review-enumeration.md:211-213`). The header paragraph
  says the same thing of "The numbers" and was left. One limit, written twice, fixed once.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** GitHub issue #81's body (not in the repo; filed by this read) —
  INSIDE a round-2 fix, in the sense that the fix reached the file and not the issue the file
  files. `gh issue view 81 --repo NewGraphEnvironment/peek`: "the statistic sees replicates of
  a sample that agree more than one p allows (every such survey rejected)". Round 2 cut that
  sentence back in the file to "in the one such scenario measured it rejected each of 200
  surveys"; round 1's fix had edited this body to match the file, and round 2's did not. The
  words are `research/recovery.md:996`'s, which stands on `main` and is not this branch's. The
  rest of the body agrees with the file as it is now, the condition "with equal samples and
  replicates" included.
  - **Rule:** code-check.md "Written data outlives the fix"

## Does the enumeration stand?

Not as written, and nearly. Its mechanism is right and one face short (attributions with no
quantifier). Its scripts table stands: every pair it says the check holds went red when
planted, and the runner is 116 of 116. Its table of numbers stands for every number in digits.
Of its 159 rows, 78 were run and three do not hold (#1, #27, #49). Its candidate set is
narrower than it says in two ways: one file it names is not read, and a sentence with no word
of its list is outside it. Reading what the set leaves out found two sentences (findings 2
and 5) and no other.

/Users/airvine/Projects/repo/peek-23/planning/active/review-round3.md
