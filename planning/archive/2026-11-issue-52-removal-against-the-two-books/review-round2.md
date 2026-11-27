# Review round 2: the round-1 fixes, each tested on the thing it is about (#52)

Reviewed at `0262b2e` against `origin/main` `2858c0e`, 2026-11-26, 23:19Z to 23:32Z. First job:
every sentence the last commit added or changed, in `research/bayesian_alignment_removal.md`,
`research/bayesian_alignment.md` and #95's body. Second job: the 34 rows and the prose once
more against the code, and the two scripts. Everything run was run in two clones named `peek`
under the session's scratch directory; nothing in the repo was touched but this file.

## Checklist read

- `code-check-python.md`: in full (9 headings).
- `code-check.md`: the prose of all 14 headings under "Mechanisms", table rows skipped (no
  line of it is over the 900 characters my print cut at); of the 24 headings after them, in
  full "An assertion that matches an interpolated value cannot see the claim around it",
  "Documentation Staleness" and "Extracted PDF text carries corrupted glyphs, and a tolerant
  parser turns them into wrong numbers"; 21 not read beyond their index lines.
- `code-check-r.md`: 3 of 132 in full ("Numeric routines that err at their edge, and
  `round()`"; "A `data-raw/` script must load the source tree, not the installed package";
  "Rscript reads a script as it runs, so never edit a script while a run of it is in flight");
  129 not read beyond their index lines.
- `code-check-shell.md`: 1 of 75 in full ("A verification command can be shadowed by a shell
  function or alias"); 74 not read beyond their index lines.
- `code-check-spatial.md`: none of 98 (nothing spatial in the diff); index lines only.
- Index, diff and changed files read from file. The index: its `code-check.md` part read from
  `/tmp/codecheck.8cju0G/index`, and all 725 of its non-empty lines are lines of the repo's
  `CLAUDE.md`, which was read whole. The diff at `/tmp/codecheck.8cju0G/diff` is byte-identical
  to `git diff origin/main...HEAD`; of it, the two research files, the two scripts, the README
  and `CLAUDE.md` hunks, both round-1 reviews and `findings.md` were read whole, in the repo at
  the same commit with the tree clean; `task_plan.md`, `progress.md` and `review-plan.md` were
  read only where they say what was run.

## Findings

Three. The first two are one mechanism: a sentence the fix wrote from round 1's example
describes that example and not the code. Neither changes a verdict; the first is in an issue
body that a design decision will be read from.

- **[severity: bug]** `research/bayesian_alignment_removal.md:237` (row `catch_did_not_fall`:
  "`hessian` fails too while the catch is small, as on each such fit of the two-pass design, and
  passes on a large one"), `:160-162` ("the curvature at the edge grows with the catch"),
  `:164-165` ("on a large survey whose catch did not fall all three convergence rows pass"), and
  #95's body ("the curvature at the edge grows with the catch, so on a large survey whose catch
  did not fall (50 sites that each caught 20, 25 and 30) `optimiser`, `hessian` and
  `standard_errors` all pass") — **INSIDE the round-1 fix**, all four. The size of the catch is
  not what `hessian` reads. The curvature at the edge is about `plogis(-20)` (2.06e-9) times the
  sum over fish of (pass of capture − middle pass), that is the total catch times how far the
  mean pass of capture sits above the middle pass. `hessian` passes once that sum is above about
  485, and the sum is 0 for a catch that is flat, however large. Reproduced with
  `pk_fit_removal(y, nsim = 0)`:

  | survey | fish | sum of (pass − middle) | `hessian` value | checks that fail |
  |---|---|---|---|---|
  | 50 sites of (20, 25, 30) | 3,750 | 500 | 1.03e-06 | `boundary`, `catch_declines` |
  | 1,000 sites of (50, 50, 50) | 150,000 | 0 | 6.5e-09 | `hessian`, `boundary`, `catch_declines` |
  | 5,000 sites of (200, 200) | 2,000,000 | 0 | 3.1e-07 | `hessian`, `boundary`, `catch_declines` |
  | 2,000 sites of (30, 30, 30, 30) | 240,000 | 0 | −2.5e-08 | `hessian`, `standard_errors`, `boundary`, `catch_declines` |
  | 1,000 sites of (50, 50, 50) and one of (50, 50, 51) | 150,151 | 1 | −1.0e-08 | `hessian`, `standard_errors`, `boundary`, `catch_declines` |
  | the same 1,000 and one of (0, 0, 400) | 150,400 | 400 | 8.3e-07 | `hessian`, `boundary`, `catch_declines` |
  | the same 1,000 and one of (0, 0, 600) | 150,600 | 600 | 1.27e-06 | `boundary`, `catch_declines` |
  | 10,000 sites of (100, 100) and one of (0, 300) | 2,000,300 | 150 | 8.0e-08 | `hessian`, `boundary`, `catch_declines` |

  So a survey of two million fish whose catch did not fall fails `hessian`, and where the catch
  is flat or rose by a fish the curvature can come out negative, the fit has no covariance, and
  `standard_errors` fails too (128 of 3,600 random surveys whose catch did not fall, below).
  Where the sum is 0 the value `optimHess()` returns is rounding error in a score whose terms
  cancel, and that error grows with the catch: below 1e-06 in size at every flat survey tried up
  to two million fish, and of either sign past about ten million, far beyond any survey
  (100,000 sites of (50, 50, 50), 15 million fish: 2.3e-06, `hessian` passes; 50,000 sites of
  (200, 200), 20 million: −3.3e-06, `hessian` and `standard_errors` fail; 100,000 sites of
  (500, 500, 500), 150 million: −5.0e-07; 200,000 sites of four passes of 300: 2.0e-05,
  passes). So "passes on a large one" is not rescued at that size either: there it is noise. The
  example the three sentences give is true as written (50 sites of (20, 25, 30): `hessian`
  1.03e-06 against 1e-06, `standard_errors` and `optimiser` pass; the margin is arithmetic, 500
  against 485, and the search cannot end below −20, so it is not the machine's). What is untrue
  is "large": the fix took round 1's "grows with the fish" and its one example, which rises by
  5 fish a pass at every site, and no flat or nearly flat survey was tried. For #95 it matters
  in the direction the issue argues: it says only `catch_declines` and `boundary` say anything
  on a large survey, where on a survey whose catch was flat, or rose by less than that sum,
  `hessian` still failed at every size tried up to two million fish.
  `planning/active/findings.md:329` records the
  finding in the same words ("`hessian` passes once the catch is large"). A wording that holds:
  `hessian` passes where the later passes outran the earlier by enough fish (about 485, summed
  as above), as 50 sites of (20, 25, 30) do, and failed on every flat catch tried up to two
  million fish.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/bayesian_alignment_removal.md:232` (row
  `optimiser_code_fixed`: "where 0.130 of the two-pass design's ended at the edge of the
  interval searched"), #95's body ("where 0.1295 of them ended at the lower edge of the
  interval searched") and `planning/active/findings.md:210` (the same words) — the row's
  sentence is **OUTSIDE the round-1 fix** (unchanged by it); it is the third copy of the clause
  round 1 found ("the search ends at the lower edge of its interval"), which the fix changed to
  "runs toward" in the two places round 1 named and left here and in the issue it edited.
  0.1295 is the share of fits whose catch did not fall (the cell of `catch_declines`), not the
  share that ended at the edge. A run of the design from the logged run's seed
  (`set.seed(20261115)`, 2,000 surveys of `recovery_designs_removal()$two_pass_low_p`, which
  gives the CSV's 259 failing `catch_declines`, `boundary` and `hessian` and its 23 failing
  `standard_errors`): 216 of the 259 ended at −20, and the 43 whose two passes caught the same
  number ended at a logit between −17.9 and −16.1, where the likelihood is flat to the machine
  (0.108 of fits at the edge, 0.0215 short of it; the 23 are among the 43). The same held on
  every one of 224 ties among 3,600 random surveys. It bears on #95's second option, a row that
  reads "whether the minimum is inside the interval searched, away from -20 and 20": such a row
  would pass 43 of these 259 fits. The check's number guard holds 0.130 to the cell and cannot
  see what the sentence says it is the share of.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

- **[severity: fragile]** `research/bayesian_alignment_removal.md:283-285` ("Each book has a
  population of unknown size sampled more than once, BDA3 in the two exercises cited above") —
  **INSIDE the round-1 fix**. True of BDA3 (p. 80: one N behind five days' counts; p. 233: the
  fish of one pond, caught, tagged and caught again). In Rethinking the only candidate is the
  lynx and hare model of ch. 16 (pp. 541 to 549; p. 545 "each hare is trapped with some
  probability", p. 547 "the unobserved population sizes of lynx Lt and hare Ht"), found by a
  word family over the whole text (`trapp|pelts|population size|capture|unknown (size|number)|
  number of (hares|fish|animals|individuals)|census|resampl|second sample`, each hit read; the
  rest are the islands of ch. 9, the tools data, census data and frequentist resampling). There
  the size is a different unknown each year and each year's size has one count of pelts, so no
  size is sampled more than once, and the page says what follows from that: "there is no good
  way to estimate p", "we cannot do any better than relative population estimates" (p. 546).
  The sentence is true of Rethinking only if "a population" is the hares over 21 years, sizes
  changing; read as the bullet's context invites (the removal setting, one unknown size and
  repeated samples of it), Rethinking does not have it. Round 1b's words for that book were "a
  population trapped with a probability", and its "sampled more than once" was said of BDA3's
  two exercises (`findings.md:335` probes those two only); the fix joined them under "each
  book". The file names no page of Rethinking for it. A wording that holds: BDA3 has one
  population of unknown size sampled more than once, in the two exercises cited; Rethinking has
  populations of unknown size trapped with a probability, once a year (ch. 16, pp. 545 to 547).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found sound

What was run or opened, so that a clean line here is a measurement.

**Where the catch did not fall (the row `catch_did_not_fall`, "Is the search believed?", "In
brief").** 28 chosen surveys (rising, flat, mean pass equal to the middle pass with unequal
catches, large and small, two to four passes, one fish, sites with no catch, no catch at all,
and four controls whose catch fell), 11 flat ones of 150,000 to 300 million fish, and 6,000
random ones (2 to 5 passes; 1 to 200 sites; a
mean catch of 0.3 to 400; flat, falling or rising; a tenth with a site of no catch), of which
3,600 had a pooled catch that did not fall, 224 of them ties:

- `catch_declines` fails and the `boundary` row of p fails on every one of them, and on none of
  the controls does `catch_declines` fail. "Two checks fail on every such fit" holds.
- p and every abundance keep their value and have `NA` for `se`, `lower` and `upper` on every
  one. "Reports no standard error and no interval for p or for any abundance" holds.
- "The search runs toward the lower edge" holds as worded: it ends at −20 where the catch rose
  and 2 to 4 short of it where the catch is flat.
- "On the design with two passes and a p of 0.2 that is 0.130 of fits, each of which fails
  `hessian` as well": 259 of 2,000 from the logged seed, `hessian` failing on all 259 and on no
  other fit; the largest curvature among them 2.4e-08. The design cannot reach the size at which
  it passes (300 fish at most, a sum of 150 at most).
- "A survey of 50 sites that each caught 20, 25 and 30 passes `hessian`": yes (table above); 48
  sites fail it, as round 1 measured.
- `optimiser` passes on every fit run here.
- Not a finding, for the author: a survey with no catch at all, which `gof_skip.pk_removal()`
  also calls a catch that did not fall, ends at the **upper** edge (logit 20, p reported as 1),
  the search of a constant function, and fails five checks (`hessian`, `standard_errors`,
  `boundary`, `sites_with_catch`, `catch_declines`). The row `sample_checks` covers it ("equal
  for every p"); the sentences on the lower edge are not about it, and none says so.

**The row `sample_checks`.** The note is `sum(total > 0 & y[, k] >= y[, 1])` of the sites with a
catch, and `sum(total == 0)`: "the sites that caught as many on the last pass as on the first,
and the sites that caught none" is what it counts (a fit of five falling sites, one of no catch
and one of (7, 0, 0) prints "0 of 6 sites with a catch caught as many on the last pass as on
the first; 1 caught none"). "The check reads the pooled catch" is `removal_mean_pass()`.

**The row `abundance_no_catch`.** A site with no catch among sites that have one: estimate 0,
`se`, `lower` and `upper` `NA`, the others with intervals. Where the Hessian is not positive
the fit has no covariance and every abundance is `NA` in all three (2,000 sites of four equal
passes). BDA3 p. 90 is of a true value on the boundary ("If θ0 is on the boundary of the
parameter space ... will not necessarily be appropriate, even in the limit").

**Pages opened for the reworded sentences.**

- Rethinking ch. 11, p. 365 (running head "11.4. SUMMARY", so ch. 11): the Overthinking box
  "Multinomial-Poisson transformation" derives the binomial in multinomial form as the product
  of the two Poisson probabilities divided by the Poisson probability of n, "because this is a
  conditional probability for y1 and y2", and says it carries to k event types. "Poisson counts
  given their total are multinomial" is what it derives.
- BDA3 p. 80: "Defining a convenient family of prior distributions on (N, θ) is difficult,
  partly because of the discreteness of N"; "assigning the parameter N a Poisson distribution
  with unknown mean". Both sentences say the page, and the model for the sites together is gone.
- BDA3 p. 312: "any of these, in principle, can be applied to find the modes"; "The derivatives
  can be determined analytically or numerically". The bounds are gone from the principle and
  the row `one_start` says they are the fit's own.
- BDA3 p. 115: "we are not forced to choose between complete pooling and none at all".
- Rethinking p. 408: complete pooling "the same as estimating a common intercept for all ponds",
  "the population of ponds is invariant"; no pooling in the sentence the pattern file quotes at
  its line 332, on this page. "In the sentence of that page the pattern file quotes" is true.
- The section headings name the chapters their sections cite, each of the eight.
- The absence claim of the last bullet, run again with a positive control (`recapture` 3 hits
  in BDA3, `pooling` 70 in Rethinking): `removal`, `depletion`, `electrofish`, `catchab` and
  `closure` match no page of either book.

**The pattern's row `interval_follows_parameter`.** `fit_checked()` (`R/fit-object.R:78-85`)
blanks a row whose parameter is flagged and, once any is flagged, every row whose parameter is
not in `names(fit$designs)`. A removal fit has the design `p` and the estimates `p` and `N`; an
occupancy fit `psi`, `p` and a multi-scale fit `psi`, `theta`, `p` have no estimate without a
design; an overlap fit and a richness fit (each fitted here) have no design, no `boundary` or
`boundary_fitted` row (`pk_diag_boundary()` returns none), and keep what they were given
(`overlap` with its interval; `richness` with its interval and `coverage` with none, the fit's
own doing). The row is true of all five.

**#95's body.** True of the code apart from the two sentences above: the literal `code = 0L`;
`pk_diag_convergence()` passes on 0; 0 of 2,000 failing `optimiser`; those fits flagged by
`catch_declines` and `boundary` with no interval; `convergence$none` blanks all three rows; the
boundary check flags p within 0.01 of 0 or 1; both files are in removal's recovery sources.

**The check and the runner.** `Rscript data-raw/bayesian_alignment_check.R <model>` for
`removal`, `occupancy` and `multiscale` in a clone at `0262b2e`, tree as committed: PASS each
(removal: 4 quotes, 67 citations, Rethinking 7 pages cited and 7 listed, BDA3 21 and 21, 34
rows for 34, `settings: 20`; its own exit 0 read apart from `tail`). `python3
data-raw/bayesian_alignment_mutate.py` in a second clone, tree as committed, 23:20Z to
23:24:27Z, its own exit 0 and nothing on stderr: 123 `as expected` case lines and no `NOT AS
EXPECTED`, "118 defects, 118 failed as expected; ALL AS EXPECTED", 68 failures the check can
report and 66 seen red, the two unseen the two excused; the clone's tree clean after. The last
commit's two edits to it: no `Name` node `its` is left in the file (parsed), and the docstring
is a docstring. No guard found in either script's diff that fails toward pass; round 1's read
of them stands.

**The rest of the 34 rows and the prose, read once more against the code.** No other statement
found untrue of it. Read with the function around each: `likelihood_conditional`, `log_scale`,
`one_start`, `hessian_from_score`, `abundance_from_p`, `abundance_se`, `abundance_interval`,
`whole_fish`, `passes_needed`, `missing_visit`, `gof_statistic`, `gof_not_run`,
`gof_simulate_plugin`, `aic`, `shared_p`, `visits_independent`, `standard_rule`,
`recovery_false_alarm` (seven checks on a removal fit, six run with `nsim = 0`),
`estimand_parameter`, the three hard and varied cases, `passes_fixed`. Pages and CSV cells
other than those above were not opened again; round 1b's read of them stands.

**Planning notes.** `findings.md`, "The branch review, round 1": the probes it records were
reproduced (50 and 48 sites of (20, 25, 30); ten sites of (5, 5, 5) ending at a logit of
−16.34), and "67 still, over 7 pages of Rethinking now and 21 of BDA3" is the check's count.
Its lines 210 and 329 carry the two statements of the first two findings.
