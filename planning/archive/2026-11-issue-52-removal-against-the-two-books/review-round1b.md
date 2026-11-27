# Review round 1b: the removal read against its pages, its numbers and its issues (#52)

Reviewed at `8265083` against `origin/main` `2858c0e`, 2026-11-26. Scope: the prose and table of
`research/bayesian_alignment_removal.md`, the two new rows of `research/bayesian_alignment.md`,
the statements of absence, the measured numbers, the counts, and issues #95, #96, #97. The
scripts and each row against the code were left to the other reviewer.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped), and
  in full "An assertion that matches an interpolated value cannot see the claim around it" and
  "Extracted PDF text carries corrupted glyphs, and a tolerant parser turns them into wrong
  numbers"; 22 headings not read.
- `code-check-r.md`: "Numeric routines that err at their edge, and `round()`"; 131 not read.
- `code-check-shell.md`: "A verification command can be shadowed by a shell function or alias";
  74 not read.
- `code-check-spatial.md`: none of 98 (nothing spatial in the diff).
- index, diff and changed files read from file.

## Findings

Six, all in `research/bayesian_alignment_removal.md`, all of the kind "says a little more than
the thing it is about". None changes a verdict. The two new pattern rows, every measured number
and the three issues are clean (below).

- **[severity: fragile]** `research/bayesian_alignment_removal.md:102-108` — two glosses on BDA3
  p. 80 go past the page. (a) "The approach it then describes gives N a Poisson distribution
  with an unknown mean, **which is a model for the sites together**." Exercise 6 has one N:
  "data y1, ..., yn modeled as independent Bin(N, θ)", five counts of the same waterbuck on five
  days. Raftery's Poisson with unknown mean is a prior on that single N, not a distribution over
  units that each have their own. The step to "the sites together" is the file's, not the
  page's. (b) "and says why it is awkward": what the page calls difficult is "Defining a
  convenient family of prior distributions on (N, θ)", not the problem. The row `shared_p`
  (line 242) words the same page safely ("with an approach that gives the size a
  distribution").
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `research/bayesian_alignment_removal.md:144-146` and row `one_start`
  (line 225) — "Any numerical method may find a mode, **within reasonable bounds on the
  parameters**" and "any numerical method within reasonable bounds is the book's (BDA3 ch. 13,
  p. 312)". The page's bounds are where starting points come from, in the paragraph on
  conditional maximization: "It should be possible to find a range of reasonable starting points
  based on rough estimates of the parameters and problem-specific knowledge about reasonable
  bounds on the parameters." It does not say a search is made within bounds, which is what the
  row leans on for `optimize()` over -20 to 20. The other two halves of the sentence are on the
  page as written ("any of these, in principle, can be applied"; "The derivatives can be
  determined analytically or numerically"). This is the loosest of the 67 citations.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `research/bayesian_alignment_removal.md:100-101` — "the pattern file
  quotes both books on the ground between (Rethinking ch. 13, p. 408 and BDA3 ch. 5, p. 115)".
  The pattern file's Rethinking quote from p. 408 is the no-pooling sentence ("This means we
  assume that each pond tells us nothing about any other pond.", `research/bayesian_alignment.md:332`),
  which is the end this same sentence has just described. Only its BDA3 quote (line 334) is on
  the ground between. Page 408 itself does name partial pooling (its item 3), so the page
  citation stands; what is untrue is what the pattern file is said to quote.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_removal.md:277-279` — "so a removal model
  and **its closed population** are in neither." The word claim holds: `removal`, `depletion`,
  `electrofish`, `catchab` and `closure` each match no page of either book (searched on the
  whole text, ligatures replaced, line-end hyphens joined, and again with all white space
  removed). "Neither book has a removal model" (lines 55, 241) also holds against a wider family
  (below). But the closed-population half rests on one word. Both exercises this file cites
  estimate one unknown N from repeated samples of it, which is a closed population without the
  name: p. 80 (one N behind five days' counts) and p. 233 (the fish in a pond, sampled again "a
  few days later"). Rethinking pp. 545-547 also has a population trapped with a probability.
  What neither book has is a statement or test of closure as an assumption (`closed population`,
  `open population`, `immigra|emigra` and `closed to` match nothing in the sampling sense).
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** `research/bayesian_alignment_removal.md:38-39` ("three failed
  checks") and `:157` ("three checks fail") — on the two-pass design `research/recovery_flags.csv`
  rows 247-253 give 0.1295 for `any`, `hessian`, `boundary: p` and `catch_declines`, and 0.0115
  for `standard_errors`. Since `any` equals each of the three, the `standard_errors` failures
  are inside the same fits: 23 of the 259 fits whose catch did not fall fail four checks, not
  three. The row `catch_did_not_fall` (line 232) and #95 name the three that fail on every such
  fit and are true as written; the two prose counts are short by one on about 9% of those fits.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/bayesian_alignment_removal.md:93` — the heading lists
  "(Rethinking ch. 13; BDA3 ch. 3, 5)" and the section cites BDA3 ch. 8, p. 233 at line 109. In
  the pattern file and the multi-scale file no section cites a chapter its heading leaves out
  (16 sections compared by script); this is the one that does. Lesser, and possibly intended:
  the heading at line 119 names Rethinking ch. 3 where the section's text cites no page of
  Rethinking, only the row `interval_level` it points to.
  - **Rule:** code-check.md "One fact derived twice"

## What was checked and held

**The 67 citations (63 by chapter and page, 4 quotes), on 27 pages, each opened.** Apart from the
three sentences above, each says what its page says.

- Rethinking: 44 (MLE as the quadratic approximation under a flat prior), 56 (95% a convention
  not easy to defend), 61 (four reasons to simulate; software validation and research design;
  dummy data), 161 (selection-distortion), 219 (AIC and its three conditions), 408 (the quote;
  complete pooling "assume[s] that the population of ponds is invariant"; no pooling; partial
  pooling).
- BDA3: 63 (averaging over nuisance parameters), 80 (the quote; exercise 6), 84 (the
  approximation on (µ, log σ), "restricting σ to positive values"; observed information), 89
  (the quote; "generally cannot be estimated consistently unless..."; underidentified: a
  likelihood equal for a range of values), 90 (convergence to the edge, "even in the limit"), 91
  (a positive parameter and "any finite sample size"; operating characteristics), 92 (a
  confidence region, "at least"), 99 (exercise 3, "sometimes called the 'delta method'"), 115
  ("not forced to choose"), 146 (a point estimate "must be substituted"; the sufficient
  statistic; averaging over the parameters), 172 (AIC for a point estimate), 201 (the quote; the
  two kinds of estimand), 202 (finite-population inference "more robust"; observed data depend
  on the collection mechanism), 233 (exercise 11, capture-recapture), 261 (log densities), 270
  (fake-data debugging: truth first, compare, many simulations), 311 (several starts), 312, 313
  (a mode can be a poor point estimate, under "Posterior modes on the boundary"), 412 (the
  number "and its standard error are essentially meaningless"; the MLE at minus infinity), 450
  (missing at random and distinct parameters).
- Also opened, as neighbours or search hits: BDA3 145, 199, 349, 428, 431, 485; Rethinking 363,
  365, 545.
- One sentence held only loosely, and not new here: "A test statistic is chosen for an aspect of
  the data that matters" (line 165) cites p. 146, where the nearest words are "how the fit of a
  model depends on the aspects of the data and parameters being monitored"; the plain statement
  ("test quantities, the aspects of the data we wish to check") is on p. 145. The pattern and
  multi-scale files already cite p. 146 for it.
- "as the pattern file quotes (Rethinking ch. 3, p. 61)" and "the page whose sentence on a
  sufficient statistic the multi-scale file quotes": both true (`bayesian_alignment.md:240, 254`;
  `bayesian_alignment_multiscale.md:76`).
- The two new pattern rows: `bar_count` (p. 270; "set at #3's gate" agrees with
  `R/recovery.R`'s comment and #12's decision 4, "5% relative for counts"; richness's 5% agrees
  with `research/recovery.md`) and `interval_follows_parameter` (p. 412) say what their pages
  say. "Fifty-five choices" is the row count (55), and the pattern file has no other count the
  two rows made stale.

**Statements of absence.** Word families run over both books, each hit read: `remov`, `deplet`,
`electrofish`, `catchab`, `closure`, `closed`, `zippin|seber|delury|leslie|moran|carle|strub|otis|chao|royle|dorazio|raftery`,
`recapture|capture`, `without replacement`, `abundance`, `population size|number of (fish|animals|individuals) in`,
`hypergeometric`, `fish`, `trap`, `tag`, `catch|caught`, `multinomial`, `occupancy|detection`,
`conditional likelihood|conditioning on the total`, `sequential design|stopping rule`,
`immigra|emigra`, `petersen|lincoln|schnabel|jolly|cormack`, `successive|repeated pass`. Nearest
things found: BDA3 p. 233 (capture-recapture, cited), p. 80 (cited), p. 349-350 (unseen species
on a trapping expedition, citing Seber 1992), p. 485 (an animal-abundance reference); Rethinking
pp. 545-547 (hares trapped with a probability, the lynx-hare model), p. 499 (occupancy models
named). No removal or depletion model in either.

**Numbers.** Every number written to three or more decimals, and every other measured number,
is the cell of the design and quantity its sentence names, at the rounding written:

| in the file | cell |
|---|---|
| 0.966, 1.000, 0.973 | `recovery.csv` N `coverage`: `floor` 0.96565, `four_pass` 0.9999, `varied_n` 0.9729 |
| 0.130 (four places) | `recovery_flags.csv` `two_pass_low_p`: `any`, `boundary: p`, `catch_declines`, `hessian` 0.1295 (259 of 2,000) |
| "on none of the fits of any design" | `recovery_flags.csv` `optimiser` 0 on all five designs |
| +4.474, truth 10 | `recovery.csv` `two_pass_low_p` N `bias_rest` 4.47393, `truth` 10 |
| 0.680, 0.586 | `recovery.csv` `falling_p`: p `mean` 0.68042; N `coverage` 0.58578 |
| "no check ... flags anything" | `recovery_flags.csv` `falling_p` `any` 0 |
| 0.045, 0.115, 0.180; 200 surveys, 99 simulated | `recovery_gof.csv` `holds`, `p_falls`, `p_differs` |
| 0.447 where the truth is 0.4, 30 sites of three passes | #12's archive `findings.md:141` ("30 x 3, N 40, p 0.4", joint p 0.447), and `research/recovery.md` |

What is taken from `research/recovery.md`, "## Removal", agrees with that section: the rule (30
sites, a catch of 30, 3 or 4 passes, p from 0.4 to 0.7), the floor from a restatement of a paper
not read and the 30 sites peek's own, six of seven checks run, the search by gradient on the
floor design, Chao (1987), one comparison at three passes and none at two.

**Counts.** 34 rows; 17 carry a pattern row's name and 17 do not; verdicts 21 aligned, 4 differs
by design, 3 differs, 4 no bearing, 1 outside the books, 1 should change; the seven differing
rows are the four named as the pattern's and the three named as the model's own; every aligned,
differs and differs-by-design row cites a page; 67 citations; the page list at the foot is the
27 pages cited; three standard and two hard designs; three goodness-of-fit scenarios; no
`file:line` outside the table. The check, run in a clone for `removal` alone, passes.

**Issues #95, #96, #97** (all open). Each body is true of the code and the CSVs: #95 (the
literal `code = 0L` at `R/pk_fit_removal.R:234`; `optimiser` 0 of 2,000 where 0.1295 ended at
the edge; `convergence$none` blanks all three rows; both files are in removal's recovery
sources), #96 (five designs; `p_differs` splits the sites between 0.7 and 0.3; 0.180, 0.115,
0.045; #81 is the multi-scale question), #97 (the refusal's words; `stop = FALSE`; #12's
decision 21; #38's title). The research file describes each as it is: #95 the row that should
change with its three options, #96 and #97 the two questions, #38 open beside them.

## Not findings, for the author

- `planning/active/findings.md` (Phase 2) says "Neither book has a likelihood conditioned on a
  statistic to remove a parameter". The research file does not repeat it, and should not: both
  books show the identity the file itself uses at lines 85-87, that counts given their total are
  multinomial where each count is Poisson with a free mean (Rethinking ch. 11, pp. 363-365,
  "Multinomial in disguise as Poisson" and the box on the transformation; BDA3 ch. 16, pp. 428
  and 431, nuisance parameters "used to ensure" a total). Neither was read on its page for a
  citation here beyond locating it; if "It is not far from it" wants a page, these are where to
  look.
