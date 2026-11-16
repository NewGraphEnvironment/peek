# Review round 3, meaning: `research/bayesian_alignment.md` at `a0d145e`

Read 2026-11-16 (finished 17:39Z). Round 2's file was read whole, then the author's account of it
(`findings.md`, "Review round 2"), then the diff `9c7c472..a0d145e` sentence by sentence. Every
changed sentence was held to its code line, its page (read again from the PDF: BDA3 pp. 90, 91,
96, 150, 151, 201, 202, 412, 413, 416, 450; Rethinking p. 219) or its probe. The probes were
re-run in a detached worktree of `a0d145e`, since removed (R 4.5.2, unmarked 1.5.2). Nothing in
the checkout was changed but this file. Probe code is at the end.

In the order it matters:

1. **One changed sentence is wrong.** "In brief": "the logged run does not count fits that raised
   an error". It does: `recovery_run()` counts them, the log prints "0 errors" for each design,
   and `research/recovery.csv` has an `errors` column. What the row says is right (counted apart,
   left out of bias and coverage, and the refusal does not read the count).
2. **The boundary probe now leans the other way.** 81, 190 and 4 reproduce. But "So the defect is
   a check that misses, more than a fit that arrives unwarned" sizes a behaviour from one
   construction, and round 2 gave four. On those four, re-run here, 0.007 to 0.097 of fits came
   back with every check passed, and the other check failed in 0.79 to 0.97. The other check is
   only ever the optimiser's code 1, which is the iteration limit: given ten times the iterations
   unmarked's default start reaches code 0 in 61 of 200 where it had in 6.
3. **Four sentences taken from round 2's file are stronger than their sources**, the share round
   2 found of round 1's: "Eight of the nine are matters of arithmetic" (five are; three are cuts
   on a continuous value); "A penalty on the logit pulls an estimate toward one half" (one of
   `occuPEN()`'s three penalties does, and it moves detection too); "what the books would offer
   in their place" (#14); "with no decision on record" (round 2's own evidence sits against it
   for one row of nine).
4. **Five fixes landed in one copy of a sentence and not in its twin**: `se_delta`'s row still
   says "it prints"; "nobody decided it" is still in the pooling section; "nearer the bar" is
   still in the boundary section; #11 still says a skipping protocol "does not harm the fit",
   which #12 was corrected for; the bar section's "the tests assert there are none" lost the
   row's "on a standard design".
5. No verdict among the 53 is wrong. `bar_errors_left_out` as `should change` is right.

The mechanism is in its own section. In short: the file says each fact up to five times, the
check holds only the row, and a fix is written from the reviewer's sentence at the place the
reviewer pointed.

## Round 2's findings

### Its five numbered findings

| round 2 asked | now |
|---|---|
| 1. `boundary_reads_headline` leaves out that the fit failed `optimiser`; carry the count on 200 | fixed in the row, the prose and "In brief"; now overstated the other way in one sentence (finding 2 above), and round 2's three other constructions were not carried |
| 2a. #14, "cannot meet a two-sided coverage bar by construction" | fixed: "may not meet", and "the issue plans to measure it" is the issue's own line |
| 2b. #13, "That is the case in which" for BDA3 p. 90 | fixed: "The nearest thing in the books is an analogy, since #13 has no model" |
| 3. "What to measure" would flatter the penalty | fixed in substance (truth away from one half, a penalty fixed before any result, every standard design). The sentence that carries it is narrower than worded (below), and the old framing is still in "Can an estimate sit at 0 or 1?" |
| 4. `bar_errors_left_out` is `no bearing` while its change is listed | fixed: `should change`, named in the fourth item; six rows in four items. The new "In brief" sentence about it is wrong |
| 5. "nobody decided" | fixed in "In brief"; not fixed at line 413 ("No pooling **differs**, and nobody decided it") |
| 5. "sets itself against" | fixed: "finds the less satisfactory way", which is p. 96's "we find it more satisfactory" |
| 5. "the case of BDA3's separation page" | fixed: "like the case on ... in a model that is not a logistic regression" |
| 5. "at a boundary the fit prints" | fixed in "In brief" ("can print ... or no interval at all"); not fixed in `se_delta`'s row ("it prints") |
| 5. the last bullet of "Limits" | fixed; one clause now says less than the check does (below) |

### "Every changed row", the rows that were not ok

| row | round 2 asked | now |
|---|---|---|
| `se_delta` | "can print": most boundary fits on the closure design print no `se` | not fixed in the row; fixed in "In brief", so the two now disagree |
| `boundary_limit` | what is "where the optimiser stopped" is the logit and its standard error, not the estimate on the probability scale | not fixed: the row is unchanged, and so is the prose's "an estimate the book calls meaningless" (p. 412 calls the coefficient and its standard error meaningless; of the limit itself p. 413 says "makes no sense in this application") |
| `sample_checks` | cite p. 91 for an estimate at the edge | fixed |
| `diag_pass_fail` | p. 150 bears on one check of nine | fixed and now overstated the other way ("Eight of the nine are matters of arithmetic") |
| `bar_errors_left_out` | the verdict | fixed |
| `boundary_reads_headline` | incomplete | fixed |
| `gof_keeps_missing` | the row gives p. 450 as the reason the fit is sound; the page gives ignorability, and soundness is the measurement | not fixed: the row is unchanged. Small |

### "New claims"

| round 2 on | now |
|---|---|
| "neither column is a measurement" should not reach the `estimate` column | not fixed (as `boundary_limit` above) |
| "which is peek's case": BDA3 p. 416 sets the constant term apart | not taken. The sentence stands without it: p. 416 gives the constant term a prior too, a weaker one (Cauchy, scale 10) |
| `boundary_reads_headline` cites no page; p. 412 is its page | fixed |
| pp. 203 and 449 say the model-checking point more directly than p. 202 | not taken; p. 202 does say it. Optional |
| the stopping question belongs to #8 as much | not taken. Optional |
| the share of sites near 0 or 1 is not the defect; the slope is | fixed: the row and prose now say a slope that has run away, and the 0.96 is gone |
| "In brief": "Three change ... The other two" (three or four by the file's own test) | not fixed: now "Three rows ... The other three rows", with `gof_keeps_missing` still in the second group |
| "What to measure": only `pen.type = "Bayes"` runs, `lambda` defaults to 0, both logits are pulled | fixed in part: the designs and the fixed penalty are said; which penalty, and that it moves detection, are not |
| #12, "should say that #12's recovery designs measure it" | fixed |
| #12, "so the bar's rule should count those sites" settles a gate question | fixed as "this review's advice". The advice itself is carried a step too far (below) |
| #14, "do not share strength across species ... (`no_pooling`)" | fixed by taking round 2's sentence nearly whole; that sentence is a step past its pages (below) |
| "Limits", first bullet: the path does not exist; the two loops are comments | fixed: the loops are in `findings.md` in full and reproduce; the path is said as where the findings will be archived |

### "The should-change rows" and "Anything else"

| round 2 on | now |
|---|---|
| `recovery_gof_off`: the issue's line should name what rests on it (`research/recovery.md`'s "at most 0.001", the article's `stopifnot()`) | not in the file's line; the row has the general statement. For the issue's body |
| the first issue holds four questions, and the fourth (what pass means) is the likeliest to be closed unanswered | not changed |
| "the passage would favour the mean of the fitted values" | fixed. The new sentence is round 2's and it holds: pp. 201-202 are about finite-population estimands |
| "an AIC from a fit with a failed check" | fixed: "at a boundary" |
| the header's log does not exist yet | known and accepted |
| "(Rethinking ch. 2, 3, 7 ...)" on a section that cites no page of ch. 2 | fixed |
| "Missing" 6: the headline row's mean is over visited sites, said nowhere | not fixed. Small |

No finding of round 2 was itself wrong on the facts. Two of its sentences, taken into the file,
are too strong (the mechanism section).

## Every changed sentence

`ok` means the sentence says what its line, page or output says. Sentences are in file order.

### "In brief"

| sentence | rests on | verdict | why |
|---|---|---|---|
| "Nine more are differences with no decision on record" | the 9 `differs` rows; #3's gate | overstated, slightly | Holds for eight. For `interval_level`, #3's gate decision 4 sets the bar on "the 95% interval", a record of the level if not of the default. The phrase is round 2's, and round 2 gave that evidence against it in the same paragraph. "eight" or "with no decision of their own on record" |
| "Six rows, in four issues." | table; the list | ok | six `should change` rows; four items naming six ids |
| "Three rows change what a fit carries or reports. ... The other three rows are about the checks' own evidence." | the six rows | overstated | `gof_keeps_missing` is a row of `fit$diagnostics` that says fail on a sound survey: what a fit reports, as much as a boundary row that says pass. The list agrees: its first three items are about a fit and only the fourth is "What the recovery log says ran". Four and two |
| "At a boundary a fit can print a standard error near zero beside an interval from nearly 0 to nearly 1, or no interval at all, and none of it is a measurement." | `R/utils.R:9`, `:12`; `recovery_flags.csv` (closure: 0.094 with no standard error) | ok | the row it summarises still says "it prints" |
| "it misses a slope that has run away: of 200 such fits it passed 81, though another check failed in nearly all of them" | the `set.seed(21)` probe | ok for this probe | 81 and 190 reproduce. See "The boundary probe" |
| "A check that was not run is logged as never having failed." | `recovery_flags.csv`: `gof` 0 for all 11 designs | ok | |
| "And the logged run does not count fits that raised an error." | `R/recovery.R:63-66`; `data-raw/recovery_run.R:66-67`, `:79`, `:85-89` | **wrong** | It counts them (`errors <- errors + 1L`), prints them ("%d errors": 0 for every design in the committed log) and writes them (`errors` column, 0 in all 26 rows). They are left out of bias and coverage, and the refusal reads `meets_bar`, which does not read `errors`. "the logged run's refusal does not read its count of fits that raised an error; there are none today" |
| "whether a penalty helps the hard designs has not been measured" | | ok | |
| "A fair measurement needs designs whose truth is away from one half, since a penalty on the logit pulls an estimate toward one half." | `unmarked::occuPEN()` | overstated | see "What to measure" |

### "What does the headline estimate describe?"

| sentence | rests on | verdict | why |
|---|---|---|---|
| heading, "BDA3 ch. 8, 10, 16" | the section's citations | ok | |
| "The passage's kind of estimand is a statement about the surveyed sites themselves, which the fit cannot make today (next question)." | BDA3 pp. 201-202; `no_site_state` | ok | p. 201: "finite-population estimands are unobserved but often observable". The next question adds the reserve this one leaves out: with one occupancy for all sites the point value is the estimate again |
| "No recovery target holds the headline row when a formula has covariates, since slopes are held to the bar through `predict()`." | `R/recovery-occupancy.R:104-118`, `:147-152` | ok | true of the parameter whose formula has covariates. `falling_p_by_pass` holds occupancy's headline row, and occupancy has no covariate there |
| "Where a covariate splits the sites, occupied on one side and empty on the other, the slope runs away, which is the separation of BDA3's logistic example (BDA3 ch. 16, p. 412)" | the probe; p. 412 | ok | A fair description, and closer than it looks. What the likelihood sees is that no site on one side has a detection, and p. 412's example is that: "of the 87 African Americans in the survey that year, none reported". The split being in the unobserved state does not weaken it, because no detection can come from an empty site. It is not owed to detection of 0.9: at 0.5 over three visits 176 of 200 fits had more than 0.9 of sites within 0.01 of 0 or 1. One reserve: the slope ran away in 199 of the 200 fits, not 200 (below) |
| "and the check does not see it: on 200 such surveys it passed 81" | the probe | ok | |
| "Another check failed in nearly all of them, most often the optimiser's own" | the probe | overstated, slightly | "nearly all" is 190 of 200, fair. "most often" is not: the optimiser's was the only other check that failed (`hessian` 0, `standard_errors` 0, the three counts 0). Say "always the optimiser's own" and give 190 |
| "and 4 came back with every check passed (measured for this review)" | the probe | ok, with a reserve | One of the four is not a missed fit: fit 155 has a slope of 13.7 with a standard error of 4.9, a finite maximum, because one occupied site went undetected. Three runaway slopes came back unwarned |
| "So the defect is a check that misses, more than a fit that arrives unwarned." | one construction | overstated | see "The boundary probe" |

### "Can an estimate sit at 0 or 1?", "Is the bar a fair test", "What happens to the fits that fail a check?", AIC

| sentence | rests on | verdict | why |
|---|---|---|---|
| heading, "Rethinking ch. 3, 7; BDA3 ch. 13, 16" | pp. 56, 214; 313-317, 412 | ok | |
| "A fit that raises an error is left out, which costs nothing while there are none; the tests assert there are none, and the logged run's refusal does not read that count: **should change**, before a model whose own optimiser can raise." | `R/recovery.R:63`; `test-recovery-occupancy.R:75`; `recovery_run.R:85-89` | ok, one qualifier dropped | The test asserts none on a standard design (line 75 is inside the `for (design in standard)` of line 69); no test asserts it for a hard design. The row says "on a standard design" |
| "... over eight checks of nine: also **should change**." | `recovery_gof_off` | ok | |
| "Pass or fail against a fixed limit **differs** from the book's way of reading the one check that is a test, by its size (BDA3 ch. 6, p. 150)" | p. 150 | ok | the page reads a tail-area probability by how extreme it is, and by what the misfit means |
| "a fit at a boundary fails the second, so an AIC from a fit at a boundary should not be compared" | Rethinking p. 219 | ok | the page: "reliable only when ... (2) The posterior distribution is approximately multivariate Gaussian". "should not be compared" is the file's step from "not reliable"; a short one |

### The rows

| row | rests on | verdict | why |
|---|---|---|---|
| `boundary_reads_headline` | `R/pk_diag_boundary.R:35`; p. 412; the probe | ok | "as under separation" is the careful form of the prose's "which is the separation". Numbers reproduce |
| `sample_checks` | `R/pk_fit_occupancy.R:368-370`; BDA3 p. 91 | ok | p. 91: "recognize the difficulties of applying the normal approximation if one is interested in parameter values near the edge of parameter space". "does not hold" is a shade past "difficulties of applying"; "is not to be relied on" is the page |
| `diag_pass_fail` | `R/fit-object.R:42`; the nine checks; p. 150 | overstated | "Eight of the nine are matters of arithmetic, where a limit is the natural form." Five are: a code that is 0 and four counts. Three are cuts on a continuous value: the smallest eigenvalue against `1e-6`, and each estimate's distance from 0 or 1 against 0.01. Those two limits are the ones the issue's starting row named ("within 0.01 of a boundary; smallest eigenvalue above 1e-6"), and the file itself calls the first "a number neither book sets" and says the check beside it "turns on the sign of an eigenvalue near zero". Round 2 wrote "eight of which are counts, a code and an eigenvalue" and left the two boundary rows out; the file compressed that. As written the row also argues its own verdict away: if eight limits are natural and the ninth is `gof_alpha`'s, nothing is left to differ |
| `bar_errors_left_out` | `R/recovery.R:63`; the CSV; the test; the script | ok | every clause holds. The verdict is right: see below |

### `bar_errors_left_out` as `should change`

Right. The change is one line in `data-raw/recovery_run.R`, which takes the model as its argument,
so it is the script #11 and #12 will run and not a copy of it. A logged run that leaves errored
fits out of bias and coverage and then writes "every standard design meets the bar" is a guard
that fails toward pass for the first model whose fit can raise. That it costs nothing today is
said in the row ("nothing turns on it for occupancy today") and in the prose. `no bearing` with a
line in each model's paragraph was the other honest form; round 2 offered both and this is the
better one, because the list already carried the change.

"In brief" is not honest about it as written, for two reasons: the sentence is wrong (above),
and it drops "today there are none", so it reads as a defect in the evidence that exists.

The count: six `should change` rows (`se_delta`, `boundary_reads_headline`, `gof_keeps_missing`,
`no_site_state`, `recovery_gof_off`, `bar_errors_left_out`); four items under "What should
change", naming all six and nothing else. The three that "In brief" says change what a fit
carries or reports are `no_site_state`, `se_delta` and `boundary_reads_headline`. By the same
test `gof_keeps_missing` is a fourth.

### The boundary probe

Re-run as in `findings.md` (`set.seed(21)`): `boundary` passed 81, `optimiser` failed 190, every
check passed 4. Exact.

- **"nearly all" for 190 of 200 is fair** for this construction. Of the 81 that passed
  `boundary`, 77 failed `optimiser`, so the phrase holds on either reading of "them".
- **It is the favourable construction of the four round 2 ran.** Those four, re-run here with
  round 2's code and seed:

  | sites, visits, detection | fits kept | `boundary` passed | `optimiser` failed | every check passed |
  |---|---|---|---|---|
  | 80, 4, 0.9 | 200 | 82 | 190 (0.95) | 3 (0.015) |
  | 80, 3, 0.5 | 176 | 67 | 139 (0.79) | 17 (0.097) |
  | 200, 4, 0.9 | 200 | 69 | 172 (0.86) | 12 (0.060) |
  | 30, 4, 0.9 | 146 | 52 | 142 (0.97) | 1 (0.007) |

  Round 2 put it as "about one in twenty comes back with nothing flagged" and asked that the
  issue carry the count. The file carries one row of this table, the one with the fewest.
- **What warns is the iteration limit.** Every failed `optimiser` row is code 1 with no message,
  which for `optim()` is "iteration limit reached". On the same 200 surveys unmarked's default
  start gives code 0 in 6 at its default limit and in 61 with `maxit = 1000`, each of the 200
  with a finite standard error. So "another check failed in nearly all" is a fact about a limit
  of 100 iterations, which is p. 412's own point ("a function of how long the iterative fitting
  procedure goes before giving up").
- **So "the defect is a check that misses, more than a fit that arrives unwarned" should go.**
  It is a sizing sentence, and "Limits" says these probes are "to show a behaviour, not to size
  it". Round 1's row had the alarming half; this one has the reassuring half, with an adjective
  on it. What the outputs support is the counts: in four constructions `boundary` passed 0.35 to
  0.41 of fits, the optimiser's code was the only other check that failed, in 0.79 to 0.97, and
  0.007 to 0.097 came back with every check passed.

### "What to measure"

"A penalty on the logit pulls an estimate toward one half, which is the truth in two of the three
hard designs, so the measurement needs designs whose truth is elsewhere and a penalty fixed
before any result."

- **The designs.** `R/recovery-occupancy.R` has five hard designs, with true occupancy 0.5
  (`low_p`), 0.5 (`small`), 0.1 (`rare`), 0.5 (`closure`) and 0.7 (`falling_p`). "the three hard
  designs" are the three the bullet names, and two of those three are at 0.5: the count is right
  and the phrase reads as if there were three. "two of the three it names".
- **Which penalty.** `occuPEN()` has three (`pen.type`), and `lambda` defaults to 0, no penalty.
  - "Bayes": `0.5 * lambda * sum(params^2)` over every coefficient, both intercepts included.
    The only one that runs with no covariates.
  - "Ridge": the same over every coefficient but the two intercepts; "Ridge requires covariates."
  - "MPLE": `lambda * sum(abs())` of the occupancy coefficients' distance from a plain logistic
    regression's; "MPLE requires occupancy covariates."

  So the sentence is true of one of three, the one the three named designs can use. The bullet
  now also says "and to every standard design", and two of those have covariates, where the other
  two penalties run and neither pulls an intercept toward one half.
- **It is half of what the penalty does.** "Bayes" pulls detection's logit toward 0 too, and
  detection's truth is 0.1, 0.3 and 0.3 in the three designs, none at one half. Occupancy then
  moves with detection, and past one half: on one low-detection survey occupancy is 0.999, 0.492
  and 0.348 at `lambda` 0, 0.5 and 2, while detection goes 0.040, 0.089, 0.153. On one
  rare-species survey occupancy goes 0.148, 0.154, 0.170, away from its truth of 0.1. "pulls an
  estimate toward one half" is round 2's sentence shortened, and round 2's own three numbers
  already showed the estimate crossing.
- **What the measurement issue needs that the file does not say:** the penalty type and that it
  acts on detection; that `lambda` is 0 unless set; all five hard designs or a reason for three.
- "a penalty fixed before any result", "no code under `R/` changes" and "the form of the penalty
  is not the two books'" are right. BDA3's is a t prior on each coefficient with a weaker one on
  the constant term (pp. 412, 416); `occuPEN()`'s are Hutchinson et al.'s and Moreno and Lele's.

### "What this means for each model"

**#12**, against the issue and the rows.

| sentence | verdict | why |
|---|---|---|
| "which is like the case on BDA3's separation page in a model that is not a logistic regression (`boundary_limit`, `se_delta`): whatever the optimiser returns there is not a measurement" | ok | the issue: "the estimate does not exist there" |
| "Leaving such a site out of a mean is selection on the estimate (`bar_among_the_rest`); the issue leaves that to its gate" | ok | the issue: "the gate decides whether such a site is left out of a mean or reported as a bound" |
| "and this review's advice is to count those sites, not drop them" | overstated | It carries a lesson from a bounded scale to an unbounded one. For occupancy a boundary fit is counted in the bias as a value near 1. Here the paragraph has just said the returned number "is not a measurement", and an abundance that ran toward infinity, counted in a mean, is that mean. The issue's own second option, "reported as a bound", is the one that counts the site without averaging the number. The advice the rows support is narrower: do not drop them silently; report how many, and give the gate a rule that does not average what the optimiser returned |
| "Passes that stop because of what earlier passes caught leave the likelihood as it was" | ok | BDA3 p. 450 |
| "for occupancy that was measured to leave the estimate sound, and for removal nothing is measured, so its recovery designs should include a stopping rule" | ok | one design of 200 surveys for occupancy; "sound" is the file's word for a mean of 0.505 and coverage of 0.945 |
| "and a goodness-of-fit simulation has to reproduce it (`gof_keeps_missing`)" | ok, and ahead of its row | true where the protocol stops early (BDA3 p. 202). The row and the list leave it as a question: "decide whether it should take a stopping rule" |
| "Its optimiser can raise (`bar_errors_left_out`)." | ok | |

**#13.**

| sentence | verdict | why |
|---|---|---|
| "judged by its frequency properties, which BDA3 finds the less satisfactory way" with the quote | ok | p. 96, said of methods with no probability model, which this is |
| "Its hard case is a true overlap of 1, where the truth and not the estimate is at the edge, and the estimator is biased low" | ok | the issue: "identical distributions (true overlap 1: biased low, asserted)" |
| "so a flag on the estimate's distance from 1 will not fire" | overstated, slightly | It follows from "biased low" only if the bias is larger than the flag's limit, and #13 plans no such flag and no limit (its diagnostics are "a sample check on detections per species"). Nothing is measured. "cannot be relied on to fire". The inference is round 2's |
| "The nearest thing in the books is an analogy, since #13 has no model: for a true value on the boundary, [quote]" | ok | p. 90, and the quote is about a true value on the boundary |
| "Its interval there has to be measured and not assumed (`bar_coverage`)." | ok | |

**#14.**

| sentence | verdict | why |
|---|---|---|
| "The estimators it wraps are built from counts taken over all species together" | ok | the issue's sample check is "on coverage and on the species seen once and twice" |
| "what the books would offer in their place is a model of the species' detection probabilities as draws from one distribution, the pooling of `no_pooling`'s pages" | overstated | Rethinking p. 408 and BDA3 p. 115 pool estimates among units that were observed. #14's estimand is a count that includes species never seen, and pooling the seen species' detection does not give it; that takes a model of the unseen ones, which is on neither page and is the detection literature's (#8). "in their place" promises a replacement the pages do not hold. The sentence is round 2's, taken nearly whole. "the books' nearest offer is to pool the species' detection probabilities (those pages); counting the species never seen is outside them" |
| "That is a difference for its gate to choose and its article to state." | ok | |
| "An estimator that is a lower bound may not meet a two-sided coverage bar (`bar_coverage`); the issue plans to measure it, and its gate should say what the bar is for a bound before any result exists." | ok | the issue: "If iNEXT misses the bar on a standard design: the numbers and the choice ... go to the owner". The half of the bar a lower bound meets first is the bias (5% relative for counts), which the sentence does not name |

### "Limits of this review"

- **First bullet**, "Their code is in the review's findings, archived under `planning/archive/`
  with issue 18": ok as a statement of where they will be. All four probes are in `findings.md`
  with their code, and the two stop-after-detection loops are now written out.
- **Last bullet**, against the header of `data-raw/bayesian_alignment_check.R` at `a0d145e`:
  - "fails when a cited line moves or changes": ok.
  - "when an exported function gains a default that holds a number": says less than the check
    does. Since round 2 the check asks the loaded package for every default of every exported
    function, `NULL` aside (`~1` for `psi` and `p` is owned by `covariate_place`), and for every
    element of `recovery_bar` and `recovery_rule_occupancy`. The clause is the round-1 design.
    It also fails when a held value changes, not only when one is gained.
  - "one of the four things a row is held to that way (a prior or penalty, AIC, c-hat, a state
    given back)": ok. `mentions` has those four, under `R/` only, and holds a count, so it fails
    on a line lost as well as gained.
  - "Other rows that say what the code does not do are held by nothing": ok, and it is the
    header's "code that does what a row says it does not, in words the tripwire does not hold".
  - "It does not see a constant inside a function body that no row anchors, or a function's
    meaning changing around a line that stands": ok.

  The check run on the file as committed: 27 quotes, 15 and 24 pages, 53 rows, 23 settings;
  FAILED on six problems, each a `should change` row that names no issue yet.

## The mechanism

**The file says each fact up to five times, and only one of the five is tied to anything.** A
choice has a row, a sentence in its question's "Where it stands", often a sentence in "In
brief", an item under "What should change", and a clause in one or more model paragraphs. The
check holds the row to its line, its page and the CSVs. The other four are prose that the check
cannot read against the row. `CLAUDE.md` has the rule for code ("A fact is written once"); the
research file does not follow it for itself.

Three habits work on that structure, and each round's findings are one of them.

1. **A copy is written from the copy beside it, not from the source.** The row is written from
   the line, the page or the output. "Where it stands" is then written from the row, "In brief"
   from "Where it stands", the model paragraph from "In brief". Each step is a paraphrase that
   has to be shorter, and what a shorter sentence drops is a qualifier: "on a standard design",
   "the refusal", "can", "in one fit", a denominator, the name of the construction. Round 1's
   "four of them change what a fit carries" and this round's "the logged run does not count fits
   that raised an error" are the same event: the row is right and its summary is not.
2. **A fix is made where the reviewer pointed, in the reviewer's words.** Two consequences.
   - The reviewer names one copy, so the other copies keep the old sentence. Round 2 said
     "can print" of the row and of "In brief"; one got it. It said "nobody decided" of "In
     brief"; line 413 kept it. It said of #12 that nothing is measured; #11 kept "does not harm
     the fit".
   - The reviewer's sentence goes in as if it were a source. It is not: it was written fast,
     about a different draft, and nobody audited it. Round 2 found two of round 1's sentences
     too strong after they were taken whole. This round finds four of round 2's: "eight of
     which are counts, a code and an eigenvalue"; "pulls every logit toward 0, a probability of
     0.5"; "What the books offer here is a model of the species' detection probabilities"; and
     "With no decision on record". Review files now share an ancestor with the text they will
     next be asked to check.
3. **A count from a probe is given a word that sizes it.** "Limits" says the probes show a
   behaviour and do not size it. The prose then says "nearly all", "most often", "sound",
   "calibrated", "will not fire", "does not harm", and one sentence that ranks two risks. A
   count has no direction; an adjective does, and a reviewer pushes on the direction. So round 1
   objected to the alarming half, the fix wrote the reassuring half, and round 3 objects to
   that. The sentence will keep swinging until it is a count.

**What would stop it**, in the order of what it costs:

- **Counts, not adjectives, for anything "measured for this review":** the numbers, the
  construction, and where there is more than one construction the range. `estimate_at_mean`
  ("0.306 against 0.322 in one fit") is the form.
- **One home.** The row carries the claim with every qualifier. "In brief" and the model
  paragraphs name rows and add no fact a row does not hold. Where a summary must restate, it is
  checked as a subset of its row at the time it is written, and again when the row moves.
- **Grep the phrase when fixing it**, not the place the reviewer named: `nobody decided`,
  `prints`, `nearer the bar`, `does not harm` each had a twin one search away.
- **Re-derive a reviewer's sentence before using it**, and say in `findings.md` what it was
  checked against. A finding is a pointer to a source, not a replacement sentence.

### Every place the mechanism still reaches

**A. A copy that says more than, or other than, its row or source.**

| where | says | its row or source says | |
|---|---|---|---|
| "In brief", line 53 | "the logged run does not count fits that raised an error" | `bar_errors_left_out`: "counted apart ... the logged run's refusal does not read the count" | wrong |
| `se_delta`, row | "at a boundary it prints a value near zero beside an interval" | "In brief": "can print ... or no interval at all"; `recovery_flags.csv`: 0.094 of closure fits have no standard error | the row is behind its summary |
| "Is the bar a fair test", line 315 | "the tests assert there are none" | row: "on a standard design"; the test is inside `for (design in standard)` | qualifier dropped |
| "Can an estimate sit at 0 or 1?", line 199 | "Whether a weak penalty brings the hard designs nearer the bar is a measurement nobody has made" | "What to measure": "What a weak penalty does", with designs away from one half | the framing round 2 objected to, left in one copy |
| "Does anything borrow strength?", line 413 | "No pooling **differs**, and nobody decided it" | row: "No decision not to pool is recorded" | round 2's phrase, left in one copy |
| "In brief", lines 44-50 | three rows about a fit, three about the checks' evidence | the list: three items about a fit (four rows), one about the recovery log (two rows) | four and two |
| #11, line 550 | "A protocol that skips replicates because of what earlier ones showed does not harm the fit" | measured for single-season occupancy only; #12 now says "for removal nothing is measured" | unmeasured for multi-scale; "leaves the likelihood as it was, and #11's recovery designs should measure the rest" |
| #11 and #12 | "the check's simulation has to reproduce the rule" | row and list: "decide whether it should take a stopping rule" | the paragraphs answer what the issue asks. True where a protocol stops; say "where" |
| `boundary_limit`, row; line 198 | "an estimate there and its standard error are where the optimiser stopped"; "an estimate the book calls meaningless" | p. 412: "that number and its standard error", the coefficient | open from round 2 |
| `gof_keeps_missing`, row | "the fit is sound (BDA3 ch. 18, p. 450)" | the page gives ignorability; soundness is the 0.505 and 0.945 in the prose | open from round 2, small |
| "What does the estimate mean when the model is wrong?", line 389; "What to measure", line 510 | "Three hard cases break an assumption on purpose" (two are then described); "the three hard designs" | five hard designs in `R/recovery-occupancy.R`: three outside the rule, two that break an assumption; the third "case" is a goodness-of-fit scenario | two different threes, neither the code's count |
| "In brief", line 28 | "The core of the pattern is what both books ask for", then five things | `two_starts` and `start_from_data` cite BDA3 alone; Rethinking p. 44 says only that the curvature's computation can fail | "both" holds for recovery and for the interval's scale, not for the starts. Small, and from before round 1 |

**B. A reviewer's sentence used as a source.** Four are too strong and are in the tables above:
`diag_pass_fail`'s "Eight of the nine"; "pulls an estimate toward one half"; #14's "what the
books would offer in their place"; "with no decision on record". Two more are round 2's
inferences and are a shade strong: #13's "will not fire"; `sample_checks`' "does not hold". Two
were taken and check out against the source: the estimand sentence (pp. 201-202) and
`bar_errors_left_out`'s verdict.

**C. A count with a sizing word on it.**

| where | word | what the output is |
|---|---|---|
| headline section and row | "nearly all", "most often", "a check that misses, more than a fit that arrives unwarned" | one construction of four; the only other check is the optimiser's iteration limit |
| goodness-of-fit section, `gof_keeps_missing`, #12 | "the fit is sound", "measured to leave the estimate sound" | 200 surveys of one design: mean 0.505 (Monte Carlo error 0.003), coverage 0.945 |
| "In brief" | "it rejects sound surveys" | 12 of 12, one design, 39 simulated surveys each |
| goodness-of-fit section, `gof_alpha` | "a calibrated classical test" | 8 of 200 rejected in one scenario, where 99 simulated surveys make 0.04 the exact rate |
| "What to measure", "In brief" | "pulls an estimate toward one half" | three values of `lambda` on one survey, in which occupancy crossed one half |
| #13 | "will not fire" | nothing |

Each of these is defensible alone. Together they are where the next round's findings will come
from, and each becomes unarguable as a count.

## The whole file once more

Read as someone about to plan #11. Beyond what is in the tables above:

- **The counts hold.** 53 rows: 27 aligned, 9 differs, 3 differs by design, 6 should change, 6
  outside the books, 2 no bearing. "Fifty-three choices", "nine checks", "Three differences are
  decisions on the record" (the three `differs by design` rows), "Nine more", "Six rows, in four
  issues", "Five details" in the bar section (a floor; the bias and not its error; one seed;
  errored fits; the check off) and "One thing" to measure all count right.
- **"In brief" against the rows** disagrees in three places: the errored-fits sentence (wrong),
  the three-and-three split, and "with no decision on record" for one row of nine.
- **The rows against "What should change"** agree: six ids, four items, no other verdict listed.
  Two things the items will need when they become issues, which the file has in a row or not at
  all: the range from four constructions for the first; `research/recovery.md`'s "at most 0.001"
  and the article's `stopifnot()` for the fourth.
- **The rows against "What this means for each model"** disagree in the places listed under A,
  and in #12's advice and #14's pooling sentence. The #11 paragraph is the one a reader acts on
  first and it has the unmeasured "does not harm the fit".
- **A reader would take the boundary passage to mean a runaway slope nearly always comes back
  flagged.** That is true at a limit of 100 iterations in the construction shown. #11 writes its
  own call to `stats::optim()`, so it chooses the limit that decides this.
- **A reader would take "What to measure" to mean the three named designs are the hard
  designs**, and that the penalty acts on occupancy alone.
- **"Removal is the protocol most likely to stop early"** (#12) has no source in the file or the
  issue. It is plausible and it is the author's; "a protocol that often stops early" claims less.
- **The header's "Status: review complete; what should change is filed as issues (below)"** and
  its log are the known order of work.

## Verdict

**The four should-change issues can be filed from the rows and the list as they stand.** All six
rows are true of their lines, their verdicts are right, and the grouping counts. Two of the four
need something in the body that the file does not yet say correctly:

1. **The boundary issue** (`se_delta`, `boundary_reads_headline`): carry the four constructions
   as counts (`boundary` passed 0.35 to 0.41; the optimiser's code the only other check, failed
   in 0.79 to 0.97; every check passed in 0.007 to 0.097), and that the code is the iteration
   limit. Do not carry "a check that misses, more than a fit that arrives unwarned". Its fourth
   question (what pass means) should say that three of the nine limits are cuts on a continuous
   value, since that is what the question is about.
2. **The recovery-log issue** (`recovery_gof_off`, `bar_errors_left_out`): write it from the row
   and the list item, not from "In brief".

**The measurement issue is not ready to be filed from "What to measure".** It must first name the
penalty (`pen.type = "Bayes"` is the only one the intercept-only designs can run; `lambda` is 0
unless set), say that it pulls detection's logit as well and that occupancy moves with it, and
say five hard designs or why three.

**The file itself is not ready to stand as the record.** Before the final run, exactly these:

| # | where | change |
|---|---|---|
| 1 | "In brief", line 53 | "the logged run's refusal does not read its count of fits that raised an error; there are none today" |
| 2 | headline section, lines 134-136; the row; "In brief" | give 190; "always the optimiser's own", and that its code is the iteration limit; drop "So the defect is ..."; say three of the four unwarned fits had a runaway slope, or give the range from four constructions |
| 3 | `diag_pass_fail`, row | "Five of the nine are exact conditions (a code and four counts). Three are cuts on a continuous value (the eigenvalue; each estimate's distance from 0 or 1), at limits neither book sets. For the one that is a test ..." |
| 4 | "What to measure", line 509; "In brief", line 59 | name the penalty; "two of the three it names"; add that detection is pulled too |
| 5 | `se_delta`, row | "it can print", and "or no interval" |
| 6 | line 413 | "and no decision not to pool is on record" |
| 7 | line 199 | "What a weak penalty does to the hard designs is a measurement nobody has made" |
| 8 | #11, line 550 | "leaves the likelihood as it was; its recovery designs should include such a rule, and where a protocol has one the check's simulation has to reproduce it" |
| 9 | #12, line 560 | "this review's advice is not to drop them silently: report how many, and give the gate a rule that does not average what the optimiser returned" |
| 10 | #14, lines 583-585 | "the books' nearest offer is to pool the species' detection probabilities (`no_pooling`'s pages); counting species never seen is outside them (#8)" |
| 11 | "In brief", lines 44-50 | four rows about what a fit carries or reports, two about the recovery log |
| 12 | "In brief", line 40 | "Eight of them have no decision on record", or "no decision of their own" |

Items 8, 9 and 10 matter most in practice, because those paragraphs are written into the bodies
of #11, #12 and #14. Smaller, and safe to leave: `boundary_limit`'s "an estimate there";
`sample_checks`' "does not hold"; #13's "will not fire"; line 315's "the tests assert there are
none"; the "Limits" clause that undersells the check; the two threes.

After these, a fourth meaning round on the same plan would find the next layer of the same
thing. The cheaper end is the mechanical one: for every sentence in "In brief" and in the four
model paragraphs, write the row id beside it and confirm the sentence holds no fact the row does
not. That is 40 or so sentences and it is the enumeration that shows convergence; another
reviewer saying so does not.

## How the numbers here were made

In a worktree of `a0d145e` (removed), after `pkgload::load_all()`. R 4.5.2, unmarked 1.5.2.

```r
# 1. findings.md's probe, as written, with what else each fit showed
set.seed(21)
res <- lapply(1:200, function(i) {
  elev <- rnorm(80)
  y <- pk_sim_occupancy(80, 4, psi = as.numeric(elev > 0), p = 0.9)
  f <- suppressWarnings(pk_fit_occupancy(y, psi = ~elev, site = data.frame(elev = elev), nsim = 0))
  d <- f$diagnostics; fl <- !is.na(d$pass) & !d$pass
  list(fl = setNames(fl, make.unique(d$check)), slope = f$coefficients$estimate[2], se = f$coefficients$se[2])
})
FL <- t(sapply(res, `[[`, "fl")); colSums(FL)
#> optimiser 190, hessian 0, standard_errors 0, boundary (psi) 119, boundary (p) 0, the three counts 0, gof 0
#> boundary passed 81; every check passed 4; of the 81, optimiser failed 77
#> slope / se below 2 in 199 of 200; fit 155: slope 13.72, se 4.86, every check passed
#> the other three with every check passed: slopes 55.1, 53.5, 60.5 with se 92.0, 70.8, 70.8

# 2. round 2's four constructions, its run() and seed 101, with the optimiser's code kept
#> 80, 4, 0.9:  200 fits: boundary passed 82, every check passed 3,  optimiser failed 190 (codes 0:10 1:190)
#> 80, 3, 0.5:  176 fits: 67, 17, 139 (0:37 1:139)
#> 200, 4, 0.9: 200 fits: 69, 12, 172 (0:28 1:172)
#> 30, 4, 0.9:  146 fits: 52, 1, 142 (0:4 1:142)
#> (fits kept are those with more than 0.9 of sites within 0.01 of 0 or 1, as round 2 kept them)
# one fit, set.seed(3) as in findings.md: f$convergence gives code 1, message NULL, no warnings, start "data"

# 3. the iteration limit, on the surveys of probe 1, unmarked's default start alone
set.seed(21)   # per survey: u <- unmarked::unmarkedFrameOccu(y, siteCovs = data.frame(elev = elev))
# unmarked::occu(~1 ~elev, u)@opt$convergence                                #> 0 in 6, 1 in 194
# unmarked::occu(~1 ~elev, u, control = list(maxit = 1000))@opt$convergence  #> 0 in 61, 1 in 139
#> at maxit 1000: median slope 113, a finite standard error in all 200

# 4. occuPEN
formals(unmarked::occuPEN)[c("lambda", "pen.type")]   #> 0; c("Bayes", "Ridge", "MPLE")
# its nll: Bayes  sum(params^2) * lambda * 0.5
#          Ridge  (sum(params[2:nOP]^2) + sum(params[(nOP + 2):nP]^2)) * lambda * 0.5
#          MPLE   sum(abs(params[1:nOP] - LRparams$coefficients)) * lambda
set.seed(2); u <- unmarked::unmarkedFrameOccu(pk_sim_occupancy(100, 3, 0.5, 0.1))
# occuPEN(~1 ~1, u, lambda = l, pen.type = "Bayes"), l = 0, 0.5, 2
#> psi 0.9986, 0.4922, 0.3475; p 0.0401, 0.0892, 0.1534
#> pen.type "Ridge": "Ridge requires covariates."  "MPLE": "MPLE requires occupancy covariates."
set.seed(4); u2 <- unmarked::unmarkedFrameOccu(pk_sim_occupancy(200, 4, 0.1, 0.3))
#> psi 0.1484, 0.1543, 0.1696; p 0.2442, 0.2462, 0.2535

# 5. the logged run and errored fits
x <- read.csv("research/recovery.csv"); table(x$errors)   #> 0 in all 26 rows
# data-raw/logs/recovery_run/20261116_recovery_run_occupancy.txt: "0 errors" on each design's line
x[x$kind == "hard", c("design", "parameter", "truth")]    #> psi 0.5, 0.5, 0.1, 0.5 (closure), 0.7 (falling_p)

# 6. the check, on the file as committed
# MD=research/bayesian_alignment.md Rscript data-raw/bayesian_alignment_check.R
#> 27 quotes; pages 15 and 24; 53 rows (27, 9, 3, 2, 6, 6); 23 settings; FAILED: 6 problems, each "names no issue"
```
