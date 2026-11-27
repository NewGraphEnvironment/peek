# Review round 3: the enumeration, tested on the things its entries name (#52)

Reviewed at `b76d17d` against `origin/main` `2858c0e`, 2026-11-26, 23:37Z to 00:02Z. The job
was to break `planning/active/review-enumeration.md`: is its set whole, and does each entry
that rests on the author's own read hold on the thing itself. Everything that ran, ran in a
clone named `peek` under the session's scratch directory, at the same commit, its tree clean
before and after; nothing in the repo was touched but this file.

## Checklist read

- `code-check-python.md`: in full (9 headings).
- `code-check.md`: the prose of all 14 headings under "Mechanisms", table rows and the
  `<!-- evidence -->` blocks skipped; of the 24 headings after them, in full "An assertion that
  matches an interpolated value cannot see the claim around it" and "Documentation Staleness";
  22 not read beyond their index lines.
- `code-check-r.md`: 2 of 132 in full ("Numeric routines that err at their edge, and
  `round()`"; "A `data-raw/` script must load the source tree, not the installed package"); 130
  not read beyond their index lines.
- `code-check-shell.md`: 1 of 75 in full ("A verification command can be shadowed by a shell
  function or alias"); 74 not read beyond their index lines.
- `code-check-spatial.md`: none of 98 (nothing spatial in the diff); index lines only.
- The index: all 725 of its non-empty lines are lines of the repo's `CLAUDE.md` (compared by
  script, none missing), which was read whole. The diff at `/tmp/codecheck.dtdDCo/diff` is
  byte-identical to `git diff origin/main...HEAD`. Read whole, in the repo at `b76d17d`: the two
  research files' hunks, the `README.md` and `CLAUDE.md` hunks, the three files under
  `planning/active/enumeration/`, the entry `reviews$removal`, and the three earlier reviews.
  `review-enumeration.md` was regenerated from its two scripts and is byte-identical to the
  committed file, so its entries were read in `enumeration_write.py`. `findings.md`,
  `progress.md`, `task_plan.md` and `review-plan.md` were read only where a search led;
  `bayesian_alignment_mutate.py` was not read again (unchanged since round 2, as is the check
  apart from `n_pages` 67 to 68). Index, diff and changed files read from file.

## The mechanism

The enumeration names the right mechanism ("a sentence written from another sentence about the
fact, and not from the thing it is about") and then applies it one generation short. It asks of
each unit "what does this rest on?" and accepts, as the answer, **another sentence about the
code**: a comment in `removal_core()`, the reason `gof_skip.pk_removal()` returns, the help
page, a sentence of `research/recovery.md`, a reader's report. Those are the sentences the
research file's sentence was written from, so the two columns of the enumeration agree by
construction. Rounds 1 and 2 caught the mechanism between a fix and a review (sentence from a
reviewer's sentence); the first generation (sentence from the code's comment or from
`research/recovery.md`) has the same shape and was listed as evidence. Where such a sentence
is a universal about what the code does ("the fit reproduces", "never narrower", "at most
one"), nothing ran it over what it quantifies over, and both that fail do so at the edges
this file is about: a catch that did not fall, and many passes.

Every place it reaches, that is every unit whose entry rests on prose about the code, with
what a run or a read of the thing gave:

| unit | the claim | its entry rests on | on the thing |
|---|---|---|---|
| 83, rows 121 `gof_statistic`, 122 `gof_not_run` | the fit reproduces the mean pass of capture; with two passes it matches the catch on each pass exactly | `removal_core()`'s comment; `gof_skip.pk_removal()` and its comment | **fails** where the catch rose (finding 1) |
| 64 | the interval is never narrower than a fish | `research/recovery.md` ("cannot be narrower than a fish") | **fails** from about 15 passes (finding 2) |
| 13, 72, row 110 `one_start` | at most one maximum | `removal_core()`'s comment | holds on 3,000 random surveys with a catch (below); with no catch every p is one, which row 118 says |
| 73, row 117's first sentence | no maximum inside 0 and 1 where the mean pass is not below the middle pass | `removal_mean_pass()`'s comment | holds (232 of 232 such surveys fall all the way to the lower edge on a grid; by algebra at two passes) |
| 51 | one p is what lets a site whose own catch did not fall be read | the help page | holds (a site of 5, 9, 14 among 29 that fall: fitted, with an interval) |
| 84 | one comparison is left at three passes | `research/recovery.md` | holds (three pooled catches, one total, one parameter) |
| 99, row 129 `standard_rule` | the rule was written before any result of this code | the header of `R/recovery-removal.R` | holds by #12's archive (the rule in Phase 1, the prototype in Phase 3); git cannot show it, since the rule and its first run are one commit, `73125b0` |
| row 109 `log_scale` | a p near 0 or 1 stays finite | the comment above `removal_nll()` | holds over the interval searched |
| row 115 `abundance_interval` | never falls below the catch; can hold a site where every fish was caught | the help page | holds (no lower end below its catch in any fit run here; lower end equal to the catch at high p) |
| row 118 `sample_checks` | with no catch the likelihood is equal for every p | the code | holds (range 0 to 0 over the grid) |
| 153, rows 107, 115, 129 | what Chao (1987), Carle and Strub and the catch floor's paper say | the help page, a test's comment, `research/recovery.md` | not testable here; the file's Limits say so |

The two that fail have siblings outside the diff, which is where they were taken from:
`research/recovery.md:1354` ("its interval cannot be narrower than a fish") and `:1384` ("none
at two, where the model matches the summed catch exactly"), the help page's "With two passes
the model fits that exactly", and the reason and comment of `gof_skip.pk_removal()`.

## Findings

Six. Two are statements of the research file untrue of the code; one is a sentence the fixes
made untrue; three are in the enumeration itself. None changes a verdict.

- **[severity: bug]** `research/bayesian_alignment_removal.md:176-179` (unit 83: "The fit
  reproduces the mean pass on which fish were caught, so with two passes nothing is left to
  compare"), `:241` (row `gof_statistic`: "The fit reproduces the mean pass of capture ... so
  one comparison is left at three passes and none at two") and `:242` (row `gof_not_run`: "The
  check is not run with two passes, where the fit matches the catch on each pass exactly, nor
  where the catch did not fall") — **OUTSIDE the round-2 fixes** (unchanged since `8e06150`),
  and the enumeration's entry for unit 83 names the two comments as what it rests on. It is true
  only where the likelihood has a maximum inside 0 and 1. Where the catch rose the search ends
  at the lower edge, the fitted shares of the passes are equal, and the fit reproduces neither
  the mean pass nor the catch on each pass. Reproduced:

  | survey | catch by pass | what the fit expects | the `gof` row |
  |---|---|---|---|
  | 50 sites of (4, 6), `nsim = 19` | 200, 300 | 250, 250 (chi-square 20) | "not run: with two passes the model fits the catch on each pass exactly" |
  | 50 sites of (20, 25, 30), `nsim = 19` | mean pass 2.133 | mean pass 2.000 | "not run: the catch did not fall from pass to pass, so there is no fitted abundance to simulate from" |

  On the two-pass design from the logged run's seed (`set.seed(20261115)`, 2,000 surveys, which
  gives the CSV's 259 fits whose catch did not fall): on 216 fits (0.108) the catch rose, the
  fit's expected catch is up to 11.5 fish from the observed on a pass, the fitted mean pass is
  0.004 to 0.093 below the observed, and the row gives the two-pass reason on every one of the
  2,000, since `gof_skip.pk_removal()` tests the passes first. On the other 1,784 (the 43 ties
  among them) the largest gap is 3e-06 of a fish. So "nor where the catch did not fall" is a
  reason no two-pass fit is ever given, and "matches exactly" is said by the row itself of fits
  it is false of. The rest of the three sentences stands: among 1,222 random surveys of 2 to 6
  passes with a maximum inside, the fitted mean pass is the observed one to 5e-08. A wording
  that holds: where the likelihood has a maximum inside 0 and 1 the fit reproduces the mean
  pass of capture, so with two passes it then matches the catch on each pass. The reason the
  row gives a two-pass fit whose catch rose is the code's to fix and is outside this diff: it
  wants an issue of its own, with `research/recovery.md:1384` and the help page beside it.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `research/bayesian_alignment_removal.md:139-141` (unit 64: "the
  interval, never narrower than a fish, holds the truth at nearly every site") — **INSIDE a
  sentence the last three commits changed** (`eff0df6` reworded its last clause; this clause is
  older), and the entry for unit 64 (the `four_pass` cell and one fish in 125) does not carry
  it. The ends are `floor(total + missed / spread)` and `ceiling(total + missed * spread)`, and
  where the fish missed are few enough both sums are the catch itself in floating point, so
  both ends are the catch. Reproduced with `pk_sim_removal(30, K, n_fish = 40, p)` over seeds 1
  to 20, `nsim = 0`:

  | passes, p | intervals of width 0 | fits with a failed check |
  |---|---|---|
  | 15, 0.97 | 510 of 600 | 0 of 20 |
  | 20, 0.95 | 600 of 600 | 0 of 20 |
  | 25, 0.90 | 600 of 600 | 0 of 20 |
  | 10, 0.985 | 0 of 510 | 3 of 20 |
  | 4, 0.70 (one seed) | 0 of 30, narrowest 4 fish | 0 |

  At 15 passes and p 0.97, seed 1: every site reads N 40, standard error 2e-11, lower 40, upper
  40, with all six checks passing. It is far outside the rule (3 or 4 passes) and true at four
  passes, where the sentence sits, but "never" is said of the interval. It holds as "at least a
  fish wide there" or with the clause cut. Not a finding of this diff: an interval of no width
  with nothing flagged is the code's, and `research/recovery.md:1354` says "cannot be".
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `research/bayesian_alignment_removal.md:274` (unit 148: "It fits
  nothing new.") — **OUTSIDE the sentences the fixes changed, and made untrue by them.** Since
  round 1's fix the file reports, in three places (`:161-162`, `:164-165`, row
  `catch_did_not_fall` at `:237`), what `pk_fit_removal()` returns on a survey of 50 sites that
  each caught 20, 25 and 30: a fit made for this read, of a survey no design and no test holds.
  The entry for unit 148 says so itself ("the runs made for the review are of surveys typed by
  hand"), which is evidence against the sentence it is entered for. The header's "Produced by"
  names the code, the logged run, the search and the check, and no producer for that result;
  it is on record only in the planning notes. The result itself holds (below) and cannot move
  with the machine: the search cannot end below -20, where the curvature is smallest. Say what
  was fitted (one survey typed by hand, and by what call), or give it a producer.
  - **Rule:** none (nearest: code-check.md "Documentation Staleness", which is about scripts and
    variables; a sentence about the whole file left standing after a fix elsewhere in it)

- **[severity: fragile]** `planning/active/review-enumeration.md:164` (unit 119, row
  `passes_needed`), from `planning/active/enumeration/enumeration_write.py:221-223` — **INSIDE
  the enumeration's own text.** The entry says "BDA3 p. 89, Rethinking p. 546: read on its page
  in Phase 2 and opened again by round 1b's reader". Neither is true of p. 546: the citation was
  added in `ebe38f4`, after Phase 2 and after round 1b, whose list of Rethinking pages opened
  is 44, 56, 61, 161, 219, 408 with 363, 365 and 545 as neighbours. The entry's own note
  ("read by me while round 2 ran") and unit 151's entry ("pp. 365 and 546 of Rethinking read
  after") contradict it. The script gives every page a row cites the one string `P2`, and
  cannot know which pages Phase 2 read: the mechanism, in the code that lists it. The same
  template gives all 34 rows "read against the function around the line by round 1's reader",
  which is said of row sentences that reader could not have tested by reading the function:
  the two clauses of finding 1 (they need a run at the edge), and the sentences added to rows
  after round 1, which the six notes cover. The row's sentence itself holds on its page
  (below). For the record, who has read p. 546: the author, round 2's reader, and this round.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `planning/active/enumeration/sentences_list.py:44` — **INSIDE the
  enumeration** (the candidate set). The splitter ends a sentence only before a capital, a
  backtick, an asterisk or a quote mark, so a sentence that opens with "peek" stays in its
  neighbour's unit, and its claim has no entry:
  - unit 36 holds "Fitted beside p they gave a p of 0.447 ..." and "peek removes them by
    conditioning: the catches of a site given its total do not depend on how many fish it held,
    so the likelihood has p alone." Its entry is #12's archive row for 0.447 only.
  - unit 78 holds "The `optimiser` check reads a code the fit writes as 0 ..." and "peek's rule
    is that a check not run is a row that says so." Its entry is `code = 0L`, the flags and the
    run of 50 sites.

  So the set is 168 sentences in 166 units. Both orphans hold: `removal_nll()` has no term in
  the fish a site held, and the rule is the repo's `CLAUDE.md` ("a check not run is a row that
  says so") and `convergence$none`. Nothing else is merged, cut or missing: every line the
  branch adds to the four files is inside a unit, apart from the table's two header rows and
  the two lists of pages, which the script's docstring leaves out by name (compared by script,
  251 added lines that are not blank; a second scan for a full stop before a lower-case letter found these two
  and no other).
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `planning/active/enumeration/head.md:27-28` ("Five sentences were
  tightened while this list was made, each named below") — **INSIDE the enumeration's own
  text.** `eff0df6` changed five sentences; three entries say so (units 12, 57 and 64). The
  entries for "at most one maximum" (units 13 and 72) and "the book's case" (unit 73) do not
  name the change. A typed count beside entries typed apart. Smaller, in the same file: unit
  5's entry lists the pattern file's quotes as on Rethinking pp. 44, 56, 61, 408 and BDA3 pp.
  115, 270, 311, 412; the pattern also quotes Rethinking pp. 161 and 219 and BDA3 pp. 91, 202,
  312 and 313, each a page this file cites. The unit's sentence holds all the same: none of the
  four quotes here is one of the pattern's 25.
  - **Rule:** code-check.md "One fact derived twice"

## The five questions

**1. Is the candidate set whole?** Yes, apart from the two merged sentences of finding 5.
`sentences_list.py`, run to a file of mine, gives the 166 units of the committed list.
Each unit takes its own entry: 132 entries for 132 units that are not rows of the removal
table, all used, in the file's order but for two of the pattern file's lines, and no unit's
text holds the key of a second entry. A table row as one unit hides the two clauses of
finding 1 and nothing else found: each row's other sentences were read here against the code,
a page or a cell (below).

**2. Entries that rest on the author's own read or run.** In "What was tested".

**3. Does an entry's evidence carry its sentence?** Not for units 64, 83 and 148 and row 119
(findings 2, 1, 3 and 4), nor for the two orphans of finding 5. The entries that name a
comment are the table under "The mechanism".

**4. The counts at the top.** Each is computed from the files and each is right: 34 rows (the
check: 34 for 34); 17 and 17 against the entry's `pattern`, which has 17 names; the tally is
the check's line; 7 rows differ, 2 of them not under a pattern's name, and the entry for unit
16 says in words that the third is `missing_visit`, whose pattern row is `aligned`; 4 quotes
and 68 citations, the check's own counts; 7 parts. Three of them shown red in the clone, each
stopping the script with "a count does not hold": a chapter cut from a heading, a chapter
cited that the heading lacks, and a `file:line` put into the prose. A line cited in words
("line 98 of the fit's file") passes, as the regular expression reads; the file has none.

**5. #95's body** (updated 2026-11-26T23:32:34Z). Every sentence is true of the code:
`code = 0L` is a literal and `pk_diag_convergence()` passes `optimiser` on 0; `optimiser`
fails 0 of 2,000 on `two_pass_low_p`, where `catch_declines` has 0.1295 and `hessian` the same;
50 sites of (20, 25, 30) pass `optimiser`, `hessian` (1.0306e-06 against 1e-06) and
`standard_errors`, and fail `boundary` and `catch_declines` only; `convergence$none` returns
all three rows not run; ten sites of (5, 5, 5) end at a logit of -16.3444; both files are in
removal's recovery sources. "Where the passes caught the same number the search stops short of
the edge" held on every flat survey tried, 1 site of (1, 1) to 100,000 sites of
(500, 500, 500), and on two whose mean pass is the middle pass with unequal catches (-16.3 to
-18.9), while a catch that rose ended at -20 (by one fish among 31 sites, at -19.9992).

## What was tested

**The units the last three commits changed.**

| unit | held? | on what |
|---|---|---|
| 12 (delta method) | yes | BDA3 p. 99: "any estimand, such as the LD50 ... This is sometimes called the 'delta method.'"; `var_n`'s second term is the derivative of T / caught in the logit, squared, times its variance |
| 13, 72 ("at most one maximum") | yes | 3,000 random surveys (2 to 6 passes, 1 to 60 sites, p constant, falling or rising by pass), the likelihood on a grid of 0.01 over the interval: one basin on 1,258 of one draw of 1,500, falling to the lower edge on 232, to the upper on 10, never two; `optimize()` within 8e-11 of the grid's best on every one of the other 1,500 |
| 57 (p. 90, "the true value") | yes | "If θ0 is on the boundary of the parameter space ... will not necessarily be appropriate, even in the limit" |
| 64 ("wider there than its level needs") | yes; its older clause no | `four_pass` 0.9999; finding 2 |
| 73 ("the book's case") | yes | BDA3 p. 412: the estimate at minus infinity, "that number and its standard error are essentially meaningless" |
| 74, 75, 76, 78 | yes | 50 sites of (20, 25, 30): logit -20, `hessian` 1.0306e-06 passing, `optimiser` and `standard_errors` passing, `boundary` and `catch_declines` failing, no standard error or interval for p or any N; the flags' cells; 259 fits of the two-pass design from the logged seed fail `catch_declines` and the same 259 fail `hessian` |
| row 112 `optimiser_code_fixed` | yes | 0.1295 is the cell of `catch_declines`; no maximum inside the interval on those fits: at two passes the likelihood rises with q wherever the second pass caught as many as the first, a tie included |
| row 117 `catch_did_not_fall` | yes | as 74 to 76 |
| row 119 `passes_needed` | yes; its entry no | Rethinking p. 546 (running head "16. Generalized linear madness"): "there is no good way to estimate p, not without lots of data at least ... we cannot do any better than relative population estimates, unless we have a good way to know p". "The same" is fair: one count of pelts a year against a size that changes each year is one catch a population. The page's "not without lots of data at least" is not carried over; the clause after the colon is the page's own. Finding 4 |
| 154 (the absence) | yes | `removal`, `depletion`, `electrofish`, `catchab`, `closure`: 0 in each book, with `recapture` 3 in BDA3 as the control |

**Over sixty other units**, weighted to a paraphrase of a page and to a claim about the code. Each
held unless marked.

- Pages opened and read against the sentence: BDA3 pp. 63 (unit 30), 80 (46, 48, row 127), 84
  (55, 56, row 111), 89 (27, 29, rows 108, 118, 119), 91 (56, rows 132, 135), 92 (59, row 115),
  115 (45), 146 (80, 81, rows 121 to 123), 172 (row 124), 201 (31, 33, row 113), 202 (34, 90,
  row 139), 233 (49), 261 (68), 270 (96, rows 131, 134), 311 and 312 (69, rows 110, 111), 313
  and 412 (70), 450 (89, row 125); Rethinking pp. 44 (row 107), 56 (row 106), 61 (96, rows 128,
  129), 161 (97, row 137), 219 (row 124), 365 (38), 408 (44, 45).
- Run: unit 36 (0.447 is the archive's row "30 x 3, N 40, p 0.4"); 38 (the test holds the
  logit of p to `multinomPois()`'s within 1e-5); 40, 52, 61, 62, 65 (a site with no catch among
  five that have one: 0, and `NA` for the rest); 51; 82, 86, 87; 92, 93 (a missing catch
  refused, in the message's words); rows 120 `whole_fish` (a catch 1e-9 from whole is taken and
  rounded, one 1e-4 from whole refused, one site fitted), 119 (one pass refused, and
  `pk_sim_removal(5, 1, ...)` returns a 5 by 1 matrix), 124 `aic` (`-2 * loglik + 2`), 118
  `sample_checks` (the note's count on a survey with one rising site), 116.
- Cells: units 53, 63, 85, 99, 100, 101 and rows 115, 121, 136, 137 against
  `research/recovery.csv`, `recovery_flags.csv` and `recovery_gof.csv`: every number is the
  cell of the design and quantity its sentence names, at the rounding written.
- Counts and names: units 10, 15, 16, 21, 94, 103, 105 (each `differs by design` row names an
  owner, a date and an issue; every `aligned`, `differs` and `differs by design` row cites a
  page), 143, 149, 151, 164, 165, 166; rows 129, 134, 135, 138, 139 against
  `R/recovery-removal.R`; rows 160 and 161 against `fit_checked()` and `recovery_meets_bar()`;
  issues #38, #52, #95, #96, #97 open and #12, #18 closed.
- **Not held:** unit 83 and the clauses of rows 121 and 122 (finding 1); unit 148 (finding 3).
- Held loosely, as round 1b recorded: "A mode at the edge is a poor summary" (unit 70, row
  117) is "the mode can be a poor point estimate" where the posterior is asymmetric, under
  "Posterior modes on the boundary of parameter space" (p. 313); "warns that one parameter a
  unit is not estimated consistently" (row 108) is "generally cannot ... unless" (p. 89).

**The check.** `Rscript data-raw/bayesian_alignment_check.R removal` at `b76d17d` in the clone:
PASS, exit 0 read apart from `tail` (4 quotes, 68 citations, Rethinking 8 cited and 8 listed,
BDA3 21 and 21, 34 rows for 34, `settings: 20`). The runner was not run.

## Not findings, for the author

- "At most one maximum" (units 13, 72, row `one_start`): with no catch at all the likelihood
  is the same for every p, which row `sample_checks` says. No sentence is wrong for it.
- The survey of 50 sites sits 3% above the `hessian` limit (48 sites fail it). It cannot move
  with the machine, for the reason under finding 3, but it would move with the limit or the
  interval searched, and the check holds lines, not that result.
- `research/recovery.md:1358` ("Those fits put p at its lower edge") is the clause round 2
  found untrue of 43 of the 259; it is outside this diff and still there.
