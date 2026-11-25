# The enumeration that ends the branch review of #69

Round 2 found defects inside round 1's fixes, so a quiet round cannot end the loop: an
enumeration does. This is its second form. Round 3 was asked to break the first, and did:
three of the 78 rows it ran did not hold, and the set itself passed over sentences of the kind
it was built to catch. What follows is the set with no filter.

## The mechanism

**A statement written from another statement of the fact, and not from the thing it is about.**
Round 3's words, and better than the first form's, which had two of its three faces:

- **A sentence that counts or quantifies** (every, each, only, the one, never), true of what
  was measured and written as true of everything of the kind. Rounds 1 and 2 cut twelve back.
- **An attribution with no such word**: "the documentation says so", "sets it aside", "numbers
  neither book sets", "outside both books". The page, the help page or the book was not opened
  for that sentence; a neighbouring sentence was.
- **In the scripts, one fact written twice** with nothing holding the copies equal: a
  tripwire's words in two entries, a comment's list against the code, a failure's words
  against what it counts.

And the first form of this file was an instance: its candidate set was a list of words, taken
for the set of sentences that could be wrong. Its filter kept 12 of the 14 sentences rounds 1
and 2 had found, and it read no row of `research/README.md` at all.

## The candidate set

`planning/active/enumeration/quantified_list.py`, run from the package's root, lists **every
sentence** of `research/bayesian_alignment_multiscale.md`, and every sentence of
`research/bayesian_alignment.md`, `research/README.md`, `CLAUDE.md` above the conventions and
`data-raw/logs/bayesian_alignment/README.md` that is not in that file word for word at the
base (`d13a138`). Nothing is left out for its words. Left out by kind: headings, the quotations
(the check finds each on its page), and the two lists of pages. A table row is split into its
sentences and keeps its row's name, and so is each item of a list. `enumeration_write.py` beside it holds
what each rests on and prints any sentence with no entry.

**250 entries: 155 in the multi-scale file, 82 in the pattern file, 4 in `CLAUDE.md`,
9 in the two READMEs.** Each was read against what the last column names. Where a reading
changed the sentence, the column says at which round.

What the set does not hold, and who read it instead: the planning notes, which are the record
of the work and not what is known (rounds 1 and 2 read them for accounts that disagree); and
the scripts' comments, which each round's code reviewer read against the code.

**Round 4 ran all 241 entries of the second form** against what each names: 234 held, and it
found the set complete as the lister defines it. The seven that did not hold are fixed, the
lister now makes a list's items entries of their own (it had glued an item to the sentence
before it, so one cell answered for several claims), and two cells that stated a count are
read from the files by the script that writes this table.

## Every negative about the books, in both files

A sentence that says a book does not say, treat, teach, set or have a thing is the face of the
mechanism no row's anchor or page can hold, so each is listed, in both files whole and not
only where the branch changed them, with the words the whole text of both PDFs was searched
for. The first form of this file searched three phrases for one of them and was wrong; the
second searched one word family for another and missed two passages. Round 4 searched each
again with words of its own, and its findings are in the last column.

| sentence | where | searched for | what the books have |
|---|---|---|---|
| neither book teaches occupancy at two scales | multi-scale, "In brief" and its limits; `visits_independent` follows from it | multi-scale, multiscale, environmental DNA, eDNA, occupancy | Rethinking names occupancy models (pp. 249 and 499, with a bibliography entry on p. 578 and its index); BDA3's one multiscale is of Gaussian processes (p. 502). Holds |
| neither book teaches occupancy models beyond their name, closure, the parametric bootstrap or c-hat | pattern, "In brief", the part on what is not detected, `gof_refit`, `gof_chat`, `closure_case`, the limits | occupancy; closure, closed population; parametric bootstrap; c-hat, overdispersion factor, variance inflation | the two namings above; BDA3 p. 96 names the bootstrap; nothing for the others. Holds |
| neither book says anything about an optimiser's convergence code | pattern, the part on the optimiser, `optimiser_code` | convergence code, return code, exit code, convergence flag | nothing. Holds |
| the eigenvalue's limit, and the cuts of the checks, are numbers neither book sets | pattern, `hessian_limit`, `diag_pass_fail` | eigenvalue; round 4 its own words | BDA3 p. 318, of a prior's eigenvalues. Holds |
| neither book treats independence of visits, or of samples and replicates, for this model | both files, `visits_independent` | round 4's words | holds |
| counting the data among the simulated surveys is not on BDA3 p. 146 | pattern, `gof_p_value` | the page, read | holds (round 4) |
| how a log records a check not run is not a question either book takes up | pattern, `recovery_gof_off` | round 4's words | holds |

Three sentences on what the books lack are gone, having failed. The search's limits are "the
fit's own" (it was "numbers neither book sets", and BDA3 p. 465 sets a tolerance). And two
rows of the pattern file, `no_false_positive` and `bar_refuses`, with the new file's row of
the first name, say what the code does and that their verdict is #18's. What became of each
row's sentence, from `git log -p` on the file:

- `no_false_positive` stood as on `main` through round 3 ("neither book treats a false
  detection"). This enumeration's own search after round 3 found Rethinking p. 49 against it
  and it was reworded (`d302151`). Round 4 found BDA3 pp. 245 and 16 to 19 against the
  rewording, and it was reworded again (`776cf30`). Round 5 found Rethinking pp. 8 to 9, 521
  and 554 against that, and it was cut (`6f04e8b`).
- `bar_refuses` stood as on `main` through round 3 ("Neither book sets such a rule"). Round 4
  found Rethinking p. 555 nearer than the page it cited, and it was reworded (`776cf30`). Round
  5 found p. 555's own next paragraph and p. 97 against the rewording, and it was cut
  (`6f04e8b`).

Each row's rewording was found short of a page again, so the sentences are deleted and not
reworded once more. The verdict cells stand as #18 left them, the one sentence of the prose
that states the first row's verdict says whose it is and that #83 asks it again, and #83 lists
the passages found, each quotation there found on its page by a script before filing.

| # | where | sentence | rests on |
|---|---|---|---|
| 1 | multiscale | **Verified:** 2026-11-25 · **Issues:** #39 (this read), on #69's branch; #11 built what it reads; #18 read the pattern it copies, in `research/baye... | the check: quotes, pages, rows; a number to three decimals or more outside a code span, against the CSVs and the entry's two exceptions (round 3 planted one inside a code span and it passed, so the sentence says outside); the issues named, each read |
| 2 | multiscale | The two books are McElreath, *Statistical Rethinking*, 2nd ed. (2020; Rethinking) and Gelman et al., *Bayesian Data Analysis*, 3rd ed. (2013; BDA3). | the two PDFs the check opens |
| 3 | multiscale | Pages are the printed ones, and each quote carries its citekey, the form the check reads. | the four quotes, each in the check's form and passed by it |
| 4 | multiscale | A principle the pattern file quotes is cited here by its page and not quoted again. | the four quotes here are on pages or sentences the pattern file does not quote; the check's 4 and 25 |
| 5 | multiscale | A measured number is from multi-scale's rows of `research/recovery*.csv`, the logged run of `research/recovery.md`, unless its sentence says it is ... | the table of numbers under this one (one statement of it since round 3; the limits had a second) |
| 6 | multiscale | **What was read.** `pk_fit_multiscale()` estimates occupancy, the probability that a sample from an occupied site holds the species' DNA (theta), a... | `?pk_fit_multiscale`, its first paragraph |
| 7 | multiscale | It copies the pattern occupancy set, with one difference in kind: the likelihood and the optimiser are peek's own, where occupancy's are a wrapped ... | `likelihood_product`, `optimiser_limits`; the pattern's `likelihood_no_prior` is anchored on `unmarked::occu(` |
| 8 | multiscale | Thirty-seven choices were each tied to the line of code that makes them: twenty-six are choices of the pattern made again in this model's code, und... | written by the script that writes the table; 37 rows and the entry's `pattern` of 26, which the check holds both ways |
| 9 | multiscale | **What stands.** What is new here follows the books where they speak to a fit made by hand. | the four clauses after it, each in this table (reworded at round 2) |
| 10 | multiscale | The likelihood is computed on the log scale, as both books compute; its gradient is written out, where BDA3 takes a written or a numerical one; the... | BDA3 p. 261 and Rethinking p. 211; BDA3 pp. 312, 313, 311 (reworded at round 2) |
| 11 | multiscale | Both states the likelihood sums out are given back, each with an interval, and where one parameter is stuck at a boundary only the states computed ... | `no_site_state`, `sample_state`, `state_reads_by_row`; `?pk_fit_multiscale`; 99 kept and 236 lost in `research/recovery.md` (reworded at round 1) |
| 12 | multiscale | The three hard designs each say what the estimate means where the model cannot work, and the fit under a protocol that stops at a positive is held ... | `one_sample_case`, `theta_high_case`, `low_p_case`; `stop_case` is a standard design of the logged run |
| 13 | multiscale | **Where it differs.** As the pattern does, in the same rows and for the same reasons, among them no prior, a goodness-of-fit check simulated from o... | a script over both tables: each of the ten rows here that differs or differs by design has a pattern's name and the pattern's verdict. The sentence names six of the ten, and says among them since round 4 |
| 14 | multiscale | One of those is sharper here. | the next sentence |
| 15 | multiscale | With equal samples and replicates the statistic cannot see theta that differs among sites, a misfit only a model with a second level can have and t... | `research/recovery.md`, Goodness of fit; of four scenarios one holds, one is seen, one is not run, this one is rejected at 0.020 (reworded at rounds 1 and 2) |
| 16 | multiscale | **What should change.** One row: the rule that calls a design standard has a floor on site detection below where the bar is measured to hold (`stan... | the table's one `should change`, which the check counts and holds to #49 |
| 17 | multiscale | The issue was open before this read, and the read agrees with it. | #49, filed before this branch; the row's verdict |
| 18 | multiscale | **What this is not.** A refit of anything, or a second read of the choices made in code every model shares: the interval's arithmetic, the boundary... | `recovery_sources`: the files named are in every model's list, and the diff changes no file under `R/` |
| 19 | multiscale | Neither book teaches occupancy at two scales. | both books' text searched: Rethinking names occupancy models on p. 499 and in its index; BDA3's one multiscale is of Gaussian processes |
| 20 | multiscale | Each part gives the principle first, then where this model stands against it. | the five parts, each with both paragraphs |
| 21 | multiscale | What the code does, and the line that does it, is in the table of choices below. | each bold verdict names its row in backticks; round 1's reader matched them |
| 22 | multiscale | *The principle.* A model is checked on a measure of the distance between the data and what the model would produce, chosen for an aspect of the dat... | BDA3 p. 146, as the pattern file's part on goodness of fit |
| 23 | multiscale | The same page says what makes a measure useless, in its example of a normal model checked on its own variance: | BDA3 p. 146, quoted; the check finds the quote on the page |
| 24 | multiscale | A quantity the fit reproduces will sit near its observed value whatever else is wrong. | BDA3 p. 146: the posterior will automatically be centered near the observed value |
| 25 | multiscale | *Where it stands.* The statistic **differs** (`gof_statistic`), as occupancy's does, and here the book's own example is the case. | both files' rows of that name, each `differs` |
| 26 | multiscale | With equal samples and replicates the number of samples with a positive is reproduced by the fit, so the statistic's zero class adds nothing, and w... | `research/recovery.md`, Goodness of fit: algebra, found in #11's plan review |
| 27 | multiscale | It sees replicates of a sample that agree more than one detection allows: in the one such scenario measured it rejected each of 200 surveys. | 1.000 of 200 in `research/recovery_gof.csv`, one scenario (cut back at round 2) |
| 28 | multiscale | It cannot see theta that differs among sites, and in the scenario measured it rejected such surveys no more often than sound ones. | 0.020 against 0.045 in `research/recovery_gof.csv` (cut back at round 2) |
| 29 | multiscale | The article says so; the help pages do not. | `vignettes/multiscale.Rmd` and the two help pages, read by rounds 1, 2 and 3 (reworded at round 1) |
| 30 | multiscale | A measure for that aspect would be one the fit does not reproduce, such as the spread among sites of the share of their samples with a positive; wh... | #81, read: it asks that question and builds nothing |
| 31 | multiscale | The rest of the check is the pattern's (`gof_simulate_plugin`, `gof_keeps_missing`, and the shared rows of the pattern file). | the two rows named, and the pattern's `gof_refit`, `gof_p_value`, `gof_alpha`, `gof_chat`, made in `R/pk_diag_gof.R` |
| 32 | multiscale | *The principle.* Both books compute on the log scale: | BDA3 p. 261, quoted; Rethinking p. 211 |
| 33 | multiscale | Rethinking adds log-probabilities with a function that does it in a way that is numerically stable (Rethinking ch. 7, p. 211). | Rethinking p. 211: log_sum_exp, in a way that is numerically stable |
| 34 | multiscale | A mode is found from the derivatives of the log density, and BDA3 is indifferent to how they are had: | BDA3 p. 312, the sentence before the one quoted |
| 35 | multiscale | BFGS is among the methods it names for a search that uses the gradient alone (BDA3 ch. 13, p. 313). | BDA3 p. 313 |
| 36 | multiscale | And more than one start is a practice for when it is needed: the pattern file quotes the clause, which opens with the word sometimes (BDA3 ch. 13, ... | BDA3 p. 311, the clause the pattern file quotes (reworded at round 2) |
| 37 | multiscale | *Where it stands.* **Aligned** (`log_scale`, `gradient_analytic`, `optimiser_limits`, `covariance_from_hessian`, `two_starts`, `start_from_data`). | the six rows named, each aligned |
| 38 | multiscale | The second start does different work here than for occupancy. | the next three sentences |
| 39 | multiscale | There the default start stops at a worse answer on about one survey in twenty of one design, and the second start is the remedy. | 0.049 in occupancy's rows of `research/recovery_starts.csv` |
| 40 | multiscale | Here it almost never ends elsewhere, on any standard design, and it is kept because it costs one more search. | 0.000 on each of the five standard designs; round 1's reader measured both directions on 300 surveys of each: at most 7.5e-09 apart in log-likelihood |
| 41 | multiscale | Where it does matter the rule keeps the better of two ends and does not find the top: with an uncentred quadratic of a covariate drawn around 30 bo... | `research/recovery.md`, The two starts: 120 surveys, by hand (cut back at round 1) |
| 42 | multiscale | The limits on the search are the fit's own. | the anchor's two values. It claims nothing of the books now: it said neither book sets such numbers, and BDA3 sets a tolerance for one example of another algorithm (ch. 18, p. 465; round 3 found it by searching the whole text for the word, where the search made for the first enumeration looked for three phrases) |
| 43 | multiscale | *The principle.* A discrete state summed out of the likelihood loses nothing, because it can be computed afterwards (Rethinking ch. 15, p. 517), an... | Rethinking p. 517, BDA3 p. 520, as the pattern file uses them |
| 44 | multiscale | An estimate that has run to the edge is where the search stopped, and its standard error with it (BDA3 ch. 16, p. 412). | BDA3 p. 412, the passage the pattern file quotes |
| 45 | multiscale | *Where it stands.* **Aligned** (`state_summed_out`, `no_site_state`, `sample_state`, `state_reads_by_row`). | the four rows named, each aligned |
| 46 | multiscale | The model has two unseen states where occupancy has one, and both are given back. | `fit$states$site` and `fit$states$sample`; occupancy's fit has the first |
| 47 | multiscale | What this model adds to the pattern is which rows lose their interval at a boundary. | `state_checked()` took one set of parameters a table until #11 (`research/recovery.md`) |
| 48 | multiscale | An empty sample beside a positive one is computed from theta and detection alone, so it keeps its interval when only occupancy is stuck; a sample a... | `state_reads_by_row`'s line; `?pk_fit_multiscale` |
| 49 | multiscale | That follows the passage more closely than blanking a whole table would: only the number that is where the search stopped, and what is computed fro... | BDA3 p. 412, the passage the pattern file quotes; a reading |
| 50 | multiscale | *The principle.* A model is underidentified where the likelihood is equal over a range of values (BDA3 ch. 4, p. 89), and no amount of care in fitt... | BDA3 p. 89; Rethinking p. 169, quoted |
| 51 | multiscale | *Where it stands.* **Aligned** (`sample_checks`, `one_sample_case`). | the two rows |
| 52 | multiscale | With one sample a site only the product of occupancy and theta is in the data. | the likelihood's two factors; `research/recovery.md`, `one_sample` |
| 53 | multiscale | The fit recovers the product, reports a split that is where the search stopped, and fails the sample check on every such fit. | `one_sample`: the product at -0.000; `sites_resampled` fails by construction, a count of zero, and 1.000 in the flags |
| 54 | multiscale | The check asks for one site sampled twice, which says the two can be told apart and not that they are told apart well: sites with one sample beside... | `diag_sample.pk_multiscale()`: `resampled >= 1`; `research/recovery.md`: +0.028 and +0.008 with theta 0.6, +0.118 and +0.070 with theta 0.3 (reworded twice at round 1) |
| 55 | multiscale | *The principle.* Whether a design can work is found by simulating it, as the pattern file quotes (Rethinking ch. 3, p. 61). | Rethinking p. 61, which the pattern file quotes |
| 56 | multiscale | *Where it stands.* The rule was written before any result, which is the pattern's practice, and every standard design meets the bar: the largest bi... | `R/recovery-multiscale.R`'s header; `research/recovery.csv`, multi-scale's standard rows: the largest bias and the lowest coverage, by a script |
| 57 | multiscale | But the rule also says where a design is standard, and `data-raw/multiscale_samples.R` then put surveys at its floor outside the bar: with 3 replic... | `research/recovery.md`: +0.0354, +0.0318, +0.0203 at 0.808 against 0.8 (reworded at round 1) |
| 58 | multiscale | So the rule names surveys the bar does not hold on, and it **should change** (`standard_rule`, #49). | the four surveys of the row; #49 |
| 59 | multiscale | The article claims the kinds of survey tested and not the range, so nothing published says otherwise. | `research/recovery.md` says so, and round 2's reader opened `vignettes/multiscale.Rmd` for it |
| 60 | multiscale | The hard designs are **aligned** (`theta_high_case`, `low_p_case`): each measures what the estimate means outside the range and says it. | the two rows named |
| 61 | multiscale | One row per choice, with the line of code that makes it, which the check holds: no other part of this file cites a line. | a script over each file: no line outside the table has a `file:line` |
| 62 | multiscale | A row whose name is one of the pattern file's makes that choice again in this model's own code. | the entry's `pattern`, held both ways; each of the 26 anchors is in a file of this model's own |
| 63 | multiscale | A verdict of aligned, differs by design or differs cites a page; `differs by design` names where the decision is recorded. | the check: such a row with no page fails; the three `differs by design` rows each name the owner's decision |
| 64 | multiscale `interval_level` | Intervals default to 0.95, as occupancy's do, and `level` is an argument. | the default the check holds; both signatures |
| 65 | multiscale `interval_level` | One interval at that level is a convention the book declines to defend (Rethinking ch. 3, p. 56). | Rethinking p. 56, as the pattern's row |
| 66 | multiscale `estimate_at_mean` | With covariates each of the three `estimates` rows is the model's value at the mean of that part's design over the rows with data: the mean fitted ... | `at_mean()` and `design_kept()`'s `x_mean`; BDA3 p. 202; the theta target of `theta_covariate` |
| 67 | multiscale `estimate_at_mean` | A slope is held to the bar through `predict()`, as theta's is on the design with a covariate. | `theta_covariate`'s targets |
| 68 | multiscale `likelihood_no_prior` | Maximum likelihood with no penalty, searched by `optim()`: the mode under a flat prior (Rethinking ch. 2, p. 44), where BDA3's advice for a logisti... | the anchor; the tripwire counts no line with a prior's or a penalty's words; Rethinking p. 44, BDA3 p. 412 |
| 69 | multiscale `likelihood_no_prior` | What it costs here is in the rows `theta_high_case` and `low_p_case`. | the two rows |
| 70 | multiscale `likelihood_no_prior` | Decided for peek: owner, 2026-11-16, #18. | the pattern's row and `research/recovery.md`, A penalised fit (reworded by the first enumeration) |
| 71 | multiscale `likelihood_product` | peek's own likelihood, where occupancy's is a wrapped package's. | `multiscale_nll()`; `unmarked::occu(` in occupancy's fit |
| 72 | multiscale `likelihood_product` | With the site's state and each sample's summed out, the sum over every pattern of a site's samples is a product over its samples, since a sample ho... | `multiscale_terms()`'s comment and code; held to an enumeration in the tests (`research/recovery.md`) |
| 73 | multiscale `likelihood_product` | Summing a discrete state out is the book's way to fit such a model (Rethinking ch. 15, p. 517), with an unobserved indicator a unit (BDA3 ch. 22, p... | Rethinking p. 517, BDA3 p. 520 |
| 74 | multiscale `likelihood_product` | `unmarked::goccu()` is its test oracle and not its backend. | `research/recovery.md`, decided at #11's gate; the fit calls no unmarked function |
| 75 | multiscale `log_scale` | Every term of the likelihood is kept on the log scale, and two are added there without leaving it, so a site with many samples cannot underflow (BD... | `multiscale_terms()`: `log.p = TRUE` on each term, `log_add()` called twice; BDA3 p. 261 |
| 76 | multiscale `log_scale` | Rethinking's code adds on the log scale the same way (Rethinking ch. 7, p. 211). | Rethinking p. 211 |
| 77 | multiscale `gradient_analytic` | The gradient is written out and not differenced: on the logit of each probability, what the data say less what the model expects. | `multiscale_gradient()`'s comment and code |
| 78 | multiscale `gradient_analytic` | Either way is the book's (BDA3 ch. 13, p. 312), and the tests hold this one to a central difference. | BDA3 p. 312, quoted; `research/recovery.md`: a central difference, to 1e-6 |
| 79 | multiscale `optimiser_limits` | The search is BFGS, which the book names among the methods that find a mode from gradients alone (BDA3 ch. 13, p. 313), stopped at 1000 iterations ... | the anchor and the line above it; BDA3 p. 313. The limits are called the fit's own: it said neither book sets them, untrue of BDA3 p. 465 (round 3) |
| 80 | multiscale `optimiser_limits` | `optim()`'s own code is read by the check the pattern's row `optimiser_code` holds. | `convergence = list(code = m$convergence`, read in `R/pk_diag_convergence.R` |
| 81 | multiscale `two_starts` | Fitted from two starts, every coefficient at zero and a crude estimate from the data; the first is kept unless the other's log-likelihood is more t... | `multiscale_core()`: `starts`, `margin`, and the line that drops a start that errored |
| 82 | multiscale `two_starts` | The book asks for more than one start sometimes, not always (BDA3 ch. 13, p. 311). | BDA3 p. 311 |
| 83 | multiscale `two_starts` | With this likelihood the second almost never ends elsewhere: it is the kept fit in 0.000 of fits on every standard design, where occupancy's is in ... | `research/recovery_starts.csv`: multi-scale's five standard rows, and occupancy's 0.049 |
| 84 | multiscale `start_from_data` | The second start is a crude estimate from the data, each on its intercept: the share of sites with a positive, of their samples with one, and of th... | `multiscale_start()`; BDA3 p. 312 |
| 85 | multiscale `covariance_from_hessian` | The covariance is the inverse of the Hessian `optim()` returns at the kept fit, made symmetric first; where it cannot be inverted the fit has no st... | the anchor and the three lines after it; the pattern's `se_finite` and `hessian_limit` |
| 86 | multiscale `covariance_from_hessian` | The curvature at the mode is where a standard error comes from (Rethinking ch. 2, p. 44 and BDA3 ch. 4, p. 84). | Rethinking p. 44, BDA3 p. 84, as the pattern file uses them |
| 87 | multiscale `sample_checks` | `sites_with_detection`, `sites_resampled`, `samples_replicated` and `replicates_without_detection` must each be at least 1. | `diag_sample.pk_multiscale()`, four rows with a limit of 1; the check holds the four names |
| 88 | multiscale `sample_checks` | With no site sampled twice only the product of psi and theta is in the likelihood, and with no sample replicated only that of theta and p: the like... | `?pk_fit_multiscale`, Diagnostics; BDA3 p. 89 |
| 89 | multiscale `sample_checks` | One such site or sample passes the check, which says the split exists and not that it is well estimated. | the same four lines: `>= 1` |
| 90 | multiscale `state_summed_out` | A site with no positive is empty or missed, and so is a sample: two mixtures, one inside the other (Rethinking ch. 12, p. 376 and BDA3 ch. 22, p. 5... | `multiscale_terms()`; Rethinking p. 376, BDA3 p. 520 |
| 91 | multiscale `no_site_state` | `fit$states$site` gives each fitted site the probability that it holds the species given its samples: 1 with a positive, and with none the state th... | `multiscale_states()`; Rethinking p. 517 |
| 92 | multiscale `no_site_state` | Recovery holds it on every design. | `recovery_designs_multiscale()`: the loop that gives every design `states_multiscale` |
| 93 | multiscale `sample_state` | The second unseen state is given back too: | the next sentence |
| 94 | multiscale `sample_state` | `fit$states$sample` has, for each sample taken, the probability that it held the DNA, 1 with a positive (Rethinking ch. 15, p. 517). | `multiscale_states()`; `?pk_fit_multiscale` |
| 95 | multiscale `sample_state` | At a site with no positive it is the site's state times the sample's. | `u <- w[...] * v[taken]` |
| 96 | multiscale `state_reads_by_row` | A state names the parameters it was computed from, row by row: an empty sample beside a positive one reads theta and p only, and one at a site with... | the anchor: `reads` |
| 97 | multiscale `state_reads_by_row` | So where one parameter is flagged at a boundary, only the states that read it lose their interval for that, since only that number is where the sea... | `state_checked()` reads `parameters` by row; BDA3 p. 412 (reworded at round 1) |
| 98 | multiscale `gof_statistic` | One statistic: the samples with 0, 1, up to k positive replicates against what the fitted values expect. | `multiscale_chisq()` |
| 99 | multiscale `gof_statistic` | With equal samples and replicates the fitted number of samples with a positive equals the observed number at the maximum, so the statistic cannot s... | `research/recovery.md`, Goodness of fit; BDA3 p. 146, quoted in the first question |
| 100 | multiscale `gof_statistic` | It rejects 0.020 of such surveys, 0.045 where the model holds and 1.000 where detection differs among samples. | `research/recovery_gof.csv`, multi-scale's three scenarios that ran |
| 101 | multiscale `gof_statistic` | Whether a second statistic is wanted is #81. | #81 |
| 102 | multiscale `gof_simulate_plugin` | Surveys are simulated from one set of fitted values, 199 of them by default, where a predictive check averages over what the parameters might be (B... | `gof_simulate.pk_multiscale()`; the default the check holds; BDA3 p. 146 |
| 103 | multiscale `gof_simulate_plugin` | Follows from maximum likelihood: owner, 2026-11-16, #18. | the pattern's row of the same name |
| 104 | multiscale `gof_keeps_missing` | A simulated survey is given the data's replicates not run, not the rule that left them out, where simulating data as observed depends on how they w... | `gof_simulate.pk_multiscale()`; BDA3 p. 202 |
| 105 | multiscale `gof_keeps_missing` | Under a protocol that stops a sample's replicates at its first positive the fit is sound (BDA3 ch. 18, p. 450; the row `stop_case`), and the check ... | `stop_after_positive` meets the bar; `gof_skip.pk_multiscale()`; BDA3 p. 450 |
| 106 | multiscale `gof_keeps_missing` | A rule that stops after a batch is not read: in the one such construction measured, in `tests/testthat/test-recovery-multiscale.R`, the check rejec... | `tests/testthat/test-recovery-multiscale.R`, named in the sentence since round 4: 20 of 20, seed 61, as `research/recovery.md` records (cut back at round 3; it said the check fails its sound surveys) |
| 107 | multiscale `gof_keeps_missing` | Naming a rule is #38. | #38 |
| 108 | multiscale `aic` | AIC is on every fit and nothing compares two fits: it is defined for a point estimate such as this one (BDA3 ch. 7, p. 172), and Rethinking gives t... | the anchor; the tripwire counts four lines with aic in this model's files and none compares; BDA3 p. 172, Rethinking p. 219 |
| 109 | multiscale `covariate_place` | Each formula defaults to `~1`. | the three defaults, which the check holds |
| 110 | multiscale `covariate_place` | Occupancy takes site covariates, theta those and sample covariates, detection those and replicate covariates; nothing says which part a covariate b... | `multiscale_data()`: the five refusals after `vars`; Rethinking pp. 161 and 185 |
| 111 | multiscale `design_from_kept_data` | Each design is built from the rows that hold data: the sites with a sample, the samples taken, the replicates run. | `design_kept()` and its three calls |
| 112 | multiscale `design_from_kept_data` | A function of a covariate is worked out from those rows alone, as the documentation says. | `?pk_fit_multiscale`, Covariates |
| 113 | multiscale `offset_refused` | An offset is refused in each of the three formulas, as the pattern refuses it, so effort enters with a free coefficient (Rethinking ch. 11, p. 357). | `check_terms()`, called for each of `psi`, `theta`, `p`; Rethinking p. 357 |
| 114 | multiscale `no_pooling` | A random-effect term is refused and each fit stands alone (Rethinking ch. 13, p. 408 and BDA3 ch. 5, p. 115). | `check_terms()`; Rethinking p. 408, BDA3 p. 115 |
| 115 | multiscale `no_pooling` | A site's samples share its state, which is the model's own structure and not pooling across sites. | the likelihood: one state a site; a reading |
| 116 | multiscale `missing_visit` | A replicate not run adds nothing to the likelihood, a sample with none was not taken, and a site with no sample is left out with a warning: sound w... | the two anchors and the warning; BDA3 p. 450 |
| 117 | multiscale `missing_covariate` | A covariate missing where there is data is refused, at each of the three levels: neither dropped nor filled within the model, which is the book's o... | `multiscale_data()`: the three `anyNA` refusals; Rethinking p. 499 |
| 118 | multiscale `visits_independent` | Samples are independent given the site's state and replicates given the sample's, and a site's state does not change between samples: the model's a... | `?pk_fit_multiscale`, its second paragraph |
| 119 | multiscale `visits_independent` | Neither book treats them for this model. | as occupancy's row; neither book teaches the model |
| 120 | multiscale `no_false_positive` | Nothing is detected where the species or its DNA is absent, at either scale. | `pk_sim_multiscale()`: `* z` and `* rep(a, n_replicate)` |
| 121 | multiscale `no_false_positive` | A positive from contamination is outside the model. | `?pk_fit_multiscale` |
| 122 | multiscale `no_false_positive` | The verdict is the pattern's row's, and whether it stands with the passages found since is #83. | #83, which lists each passage with its page; the pattern's row of the same name |
| 123 | multiscale `sim_truth` | A simulated survey carries the values it was drawn from and both states the simulator drew; replicates not run default to 0. | the anchor: `z` and `a`; `missing = 0`, which the check holds |
| 124 | multiscale `sim_truth` | Dummy data from a known model (Rethinking ch. 3, p. 61). | Rethinking p. 61, as the pattern's row |
| 125 | multiscale `standard_rule` | A design is standard with at least 35 sites, psi from 0.3 to 0.7, theta from 0.1 to 0.9, a chance of at least 0.8 that a site holding the species g... | the eight values, each held by the check to this row; the file's header comment |
| 126 | multiscale `standard_rule` | Simulation is how a design is shown to work (Rethinking ch. 3, p. 61), and `data-raw/multiscale_samples.R` then put four surveys at the rule's floo... | Rethinking p. 61; `research/recovery.md`: none of the four meets what a standard design is held to, the largest bias +0.0354 |
| 127 | multiscale `standard_rule` | No recovery design is such a survey. | `research/recovery.md`: the lowest site detection of a standard design is 0.84 |
| 128 | multiscale `standard_rule` | Issue #49. | #49; the check holds the row to it |
| 129 | multiscale `recovery_gof_off` | Every recovery fit runs with the goodness-of-fit check off, as the pattern's do, and the check's power is measured apart. | the `every` tripwire: each line of `R/recovery-multiscale.R` that calls the fit has `nsim = 0` |
| 130 | multiscale `recovery_live` | 1,000 surveys a design, live, from the logged run's seed: many simulated data sets (BDA3 ch. 10, p. 270). | the anchor, and the seed in the logged run's table |
| 131 | multiscale `estimand_parameter` | The truth an estimate is held to is the value a survey was simulated from (Rethinking ch. 3, p. 61 and BDA3 ch. 10, p. 270). | `plain()`'s targets; Rethinking p. 61, BDA3 p. 270 |
| 132 | multiscale `estimand_parameter` | With one sample a site the product of psi and theta is held too. | `designs$one_sample$targets` |
| 133 | multiscale `heterogeneity_case` | The goodness-of-fit check's power is measured on three scenarios, with a fourth it is not run on: its operating characteristic (BDA3 ch. 4, p. 91),... | `recovery_gof_multiscale()`: four; `research/recovery_gof.csv`: 99 simulated surveys, three ran |
| 134 | multiscale `stop_case` | A standard design stops a sample's replicates at its first positive, and its estimates meet the bar (biases of +0.000, +0.004 and +0.003): measured... | `research/recovery.csv`, `stop_after_positive`: +0.000, +0.004, +0.003, each row meeting the bar; the pattern file's probe of 200 surveys |
| 135 | multiscale `stop_case` | What is skipped depends only on what earlier replicates showed (BDA3 ch. 18, p. 450). | `recovery_stop_multiscale()`; BDA3 p. 450 |
| 136 | multiscale `one_sample_case` | One sample a site: only the product of psi and theta is in the data. | as the question above |
| 137 | multiscale `one_sample_case` | It is recovered, and the split is where the search stopped (psi +0.043, theta -0.057), with `sites_resampled` failing on every fit. | `research/recovery.csv` and the flags: +0.043, -0.057, 1.000 |
| 138 | multiscale `one_sample_case` | A parameter the data cannot settle, measured and said (BDA3 ch. 4, p. 89 and Rethinking ch. 6, p. 169). | BDA3 p. 89, Rethinking p. 169 |
| 139 | multiscale `theta_high_case` | DNA in nearly every sample: theta is flagged at its boundary in 0.316 of fits, which report no interval for it, so its coverage is 0.617 over all f... | `research/recovery.csv` and the flags, `theta_high` |
| 140 | multiscale `theta_high_case` | The flag is the right one for an estimate at the edge (BDA3 ch. 16, p. 412). | BDA3 p. 412, as the pattern's `boundary_limit` |
| 141 | multiscale `low_p_case` | Few replicates at low detection: psi runs +0.039 high over all fits and +0.037 among the fits with no failed check, so for most of them no check sa... | `research/recovery.csv`, `low_p`; 0.224 of its fits fail a check, so 0.776 do not |
| 142 | multiscale `low_p_case` | Found by simulating the design (Rethinking ch. 3, p. 61); a pass is not a statement that an estimate is sound. | Rethinking p. 61; the pattern's `diag_pass_fail` |
| 143 | multiscale | One row. | the check: 1 row, 1 named |
| 144 | multiscale | It is an issue, so it is planned and reviewed on its own. | #49 |
| 145 | multiscale | `standard_rule`: the rule's floor on site detection is below where the bar is measured to hold. | the row |
| 146 | multiscale | Whether the rule asks for more, or the claim is narrowed to the surveys measured, is the owner's (#49). | #49's two ways; `research/recovery.md` says it is the owner's |
| 147 | multiscale | It reads the choices this model makes in its own code. | each of the 37 anchors is in a file `recovery_sources` lists for multi-scale and not for occupancy, or in its test file |
| 148 | multiscale | A choice made in a file every model shares is read once, in the pattern file, and the check holds a setting made there to the pattern file's row. | the entry's eleven `pattern:` owners, held to the pattern file's rows |
| 149 | multiscale | It fits nothing new. | the diff: no file under `R/` or `tests/` changes, and no script of a run |
| 150 | multiscale | A page cited without a quote is checked to exist, to be in the chapter named where the page's running head gives one, and to be listed below; its m... | the check's pages section; its header |
| 151 | multiscale | Each page listed was read for this file's rows, the ones the pattern file also cites among them. | 30 lookups by the page's words and one by eye before the rows were written; the three pages added since (Rethinking p. 49, BDA3 pp. 16 and 245) opened when their row was; round 4 opened the page behind every entry |
| 152 | multiscale | Statements about the code hold at this file's commit. | the check's anchors, at the commit its log names |
| 153 | multiscale | Move 3 of the backlog (#68) edits what several rows are anchored to, and whichever of the two pull requests merges second runs the check and reads ... | #44 moves `check_terms()`, where `offset_refused` and `no_pooling` are anchored; #49 the rule, `standard_rule`'s anchor |
| 154 | multiscale | Occupancy at two scales and a species that arrives or leaves between samples are in neither book. | both books' text searched for multi-scale, eDNA, occupancy, closure and closed population (round 4 searched again) |
| 155 | multiscale | Every page cited above, as the check enumerates them. | the check: 13 and 15 cited, 13 and 15 listed |
| 156 | pattern | **Verified:** 2026-11-25 by the check, every quote on its page and every row on its line, when the file was consolidated (#64); the verdicts are as... | the check's log |
| 157 | pattern | Six rows did, and each was changed by its issue: what a fit reports at a boundary and what the boundary check reads with covariates (#19), the stat... | the six rows the file before named: two by #19, one by #20, one by #21, two by #22 |
| 158 | pattern | What #21 left open is #38. | the file before |
| 159 | pattern | **What was measured.** For an estimate that runs to the edge, BDA3 proposes a weak prior that keeps it finite. peek is maximum likelihood on purpos... | the file before: no scale brings all three within the bar; `research/recovery.md`, A penalised fit |
| 160 | pattern | Each part gives the principle first, then where the pattern stands against it. | the eleven parts |
| 161 | pattern | What the code does, and the line that does it, is in the table of choices below, by the name each part gives in backticks. | each bold verdict names its row in backticks; round 1's reader matched them |
| 162 | pattern | *Where it stands.* Taking the interval on the logit scale is **aligned** (`interval_wald_logit`, `interval_coefficient`): it is the book's approxim... | the two rows named; the file before |
| 163 | pattern | At a boundary neither the interval nor the standard error is a measurement, by the passage above. | the file before, same passage (BDA3 p. 412) |
| 164 | pattern | A fit with occupancy at 1 would print a standard error of 0.0009 beside an interval from nearly 0 to 1 (measured on the example in `?pk_diag_bounda... | the file before, word for word but the tense: #19 took both columns from a flagged estimate |
| 165 | pattern | So an estimate the boundary check flags keeps its value and reports neither (`se_delta`, #19): **aligned**. | `se_delta` |
| 166 | pattern | `level` is an argument, so `interval_level` **differs** only in its default. | the file before; `interval_level` |
| 167 | pattern | *Where it stands.* The headline row **differs by design** (`estimate_at_mean`): it is a convention, documented, the wrapped package's, and kept (ow... | the file before, word for word |
| 168 | pattern | What the boundary check reads is **aligned** (`boundary_reads_headline`). | the file before ('is now aligned') |
| 169 | pattern | So the check reads every fitted value too (#19; what that was measured to catch is in `research/recovery.md`). | `boundary_reads_headline` |
| 170 | pattern | Holding recovery to the parameter a survey was simulated from is **aligned** (`estimand_parameter`). | `estimand_parameter`, which has the two pages the sentence had |
| 171 | pattern | *Where it stands.* The mixture is **aligned** (`state_summed_out`), and so is giving the state back (`no_site_state`, #20): it is what a survey is ... | the file before |
| 172 | pattern | Its value is one line of arithmetic on the fitted values, and the logit of that value is linear in the fitted logits and logs, which is why a Wald ... | the file before, the same two clauses in another order |
| 173 | pattern | With one occupancy for all sites that the search ran to 1, the value is nearly 1 at every site. | the file before, word for word |
| 174 | pattern | With one occupancy for all sites the mean of the states over sites is the estimate again, so the share of surveyed sites occupied would be a new nu... | the file before |
| 175 | pattern | Neither book teaches occupancy models beyond naming them, and the model's other two assumptions, nothing detected where the species is absent and v... | the two rows' verdict cells, which are #18's; the sentence says so of `no_false_positive` since round 6, which found it stating the verdict flat while #83 asks it again |
| 176 | pattern | *Where it stands.* No prior **differs by design** (`likelihood_no_prior`): peek is maximum likelihood on purpose (owner, 2026-11-16, #18). | `likelihood_no_prior` |
| 177 | pattern | The boundary check is **aligned** (`boundary_limit`): it is the right flag for an estimate the book calls meaningless. | the file before, word for word |
| 178 | pattern | What a weak penalty does to the hard designs was measured as that, and not made a change (below): a penalty moves every fit, so it would end an ord... | #23; the file before said nobody had measured it, which its own later section contradicted |
| 179 | pattern | *Where it stands.* **Aligned** (`two_starts`, `start_from_data`, `hessian_limit`, `se_finite`, `sample_checks`), and the pattern's own history is t... | the five rows named, each aligned; 0.049 as before |
| 180 | pattern | Neither book says anything about an optimiser's convergence code, so that one row is **outside the books** (`optimiser_code`). | `optimiser_code`, as before |
| 181 | pattern | *Where it stands.* Simulating from one set of fitted values **differs by design** (`gof_simulate_plugin`): maximum likelihood has one. | `gof_simulate_plugin` |
| 182 | pattern | Refitting each simulated survey is the parametric bootstrap, which neither book teaches: **outside the books**, with c-hat (`gof_refit`, `gof_chat`). | `gof_refit`, `gof_chat`; BDA3 p. 96, read again at round 2 |
| 183 | pattern | One statistic where the book would choose a measure for each failure that matters **differs** (`gof_statistic`), and the cost is measured: broken c... | `gof_statistic`; 0.130 rejected with closure broken, so 0.87 pass, as before |
| 184 | pattern | The cut **differs** (`gof_alpha`), and less than it first reads: what differs is one tail where the book reads two, and a word, pass, in a table wh... | the file before, word for word from 'what differs' |
| 185 | pattern | And a simulated survey is given the data's missing visits, not the rule that made them, which **differs** (`gof_keeps_missing`). | `gof_keeps_missing`; the file before |
| 186 | pattern | Under a protocol that stops visiting a site after its first detection the fit is sound, because visits skipped for what earlier visits showed are i... | the file before: 0.505 against 0.5, coverage 0.945, 200 surveys |
| 187 | pattern | The check rejected such surveys all the same, so it reads the history and is not run where the visits look stopped (#21). | `gof_keeps_missing`: 12 of 12 |
| 188 | pattern | Whether a fit should name a stopping rule is #38. | the file before |
| 189 | pattern | *Where it stands.* **Aligned** (`bar`, `bar_mean_error`, `recovery_live`, `recovery_logged`, `standard_rule`), and it is the strongest part of the ... | the five rows named, each aligned; the file before |
| 190 | pattern | Five rows hold a detail worth carrying to a model that copies it: the coverage bar is a floor below the level the interval claims, by design (`bar_... | the five rows named in the sentence, each read |
| 191 | pattern | *Where it stands.* **Aligned** (`diag_with_every_fit`, `bar_among_the_rest`): nothing is dropped, and recovery reports every quantity twice, over a... | the two rows; the file before |
| 192 | pattern | The second is selection measured. | the file before |
| 193 | pattern | The boundary check selects on the estimate itself, so on the low-detection design the bias is +0.122 over all fits and -0.027 among the rest: a rea... | `bar_among_the_rest`: +0.122 and -0.027 |
| 194 | pattern | Pass or fail against a fixed limit **differs** (`diag_pass_fail`) from the book's way of reading the one check that is a test, by its size (BDA3 ch... | the file before, word for word from 'by its size' |
| 195 | pattern | *Where it stands.* Nothing in peek says which covariate belongs on occupancy and which on detection when one could drive both, as elevation can: **... | the file before; `covariate_place` |
| 196 | pattern | Refusing an offset **differs** (`offset_refused`), and no decision about effort is recorded. | `offset_refused` |
| 197 | pattern | Leaving out visits not made is **aligned** under the condition BDA3 states (`missing_visit`). | `missing_visit` |
| 198 | pattern | Refusing a missing covariate **differs** (`missing_covariate`): it avoids the two treatments the book calls unsafe and does not offer the book's ow... | the file before; `missing_covariate` |
| 199 | pattern | *Where it stands.* **Aligned** (`closure_case`, `falling_p_case`): where a hard case breaks an assumption on purpose, the pattern measures what the... | the two rows; the file before, less a count of hard cases that it gave as three and listed two of |
| 200 | pattern | *Where it stands.* No pooling **differs** (`no_pooling`), and no decision not to pool is on record. | `no_pooling` |
| 201 | pattern | Within a fit, sites with the same covariates share one occupancy and one detection, and the cost of that is the heterogeneity the goodness-of-fit s... | the file before, two sentences joined |
| 202 | pattern | AIC is **aligned** for what peek fits (`aic`), on BDA3's page, which defines it for a point estimate (BDA3 ch. 7, p. 172). | the file before, word for word |
| 203 | pattern | One row per choice, with the line of code that makes it, which the check holds: no other part of this file cites a line. | a script over each file: no line outside the table has a `file:line` |
| 204 | pattern `interval_wald_logit` | Coverage 0.942 to 0.966 on the six standard designs. | `research/recovery_designs.csv`: six standard designs of occupancy; the range is the file before's |
| 205 | pattern `estimate_at_mean` | With covariates the `estimates` row is the mean of the fitted logits carried back to a probability: for a factor a value no visit has, and not the ... | the file before: the row and the deleted sentence joined |
| 206 | pattern `gof_keeps_missing` | The check is not run where no site was visited after its first detection and some site had an occasion left, and its row and its documentation say ... | the file before, 'Since #21' moved to the end |
| 207 | pattern `bar_errors_left_out` | The logged run writes nothing if a standard design has one, and the tests assert none there, so the selection never reaches a design held to the ba... | the file before, 'Changed by #22' shortened |
| 208 | pattern `bar_refuses` | The verdict is #18's, and whether it stands with the passages found since is #83. | #83; the verdict cell is as on `main`. The sentence on the books that stood here is cut: the section on negatives above this table has what became of each row's |
| 209 | pattern `recovery_gof_off` | How a log records a check not run is not a question either book takes up (#22). | the file before, 'Changed by #22' shortened |
| 210 | pattern `state_summed_out` | The likelihood is the wrapped package's, with the state summed out; in peek's own code the mixture is in the expected counts of the goodness-of-fit... | the file before's prose, written into the row at round 1; `R/pk_fit_occupancy.R:494` is in the statistic |
| 211 | pattern `state_summed_out` | A history with no detection is absent or missed: a mixture (Rethinking ch. 12, p. 376), named for this case (Rethinking ch. 15, p. 499), with one u... | the file before; its new first clause is of line 494, read at rounds 1 and 2 |
| 212 | pattern `no_site_state` | Its interval is a Wald interval on the logit, from every coefficient; a site with no detection has none where the boundary check flags the estimate... | the file before, and 'where the fit has no covariance' from its prose |
| 213 | pattern `no_site_state` | Recovery holds it on every design against the same formula at the simulated values and against the states the simulator drew (#20). | the file before, 'Changed by #20' shortened |
| 214 | pattern `no_false_positive` | The model's assumption. | `?pk_fit_occupancy` |
| 215 | pattern `no_false_positive` | The verdict is #18's, and whether it stands with the passages found since is #83. | #83; the verdict cell is as on `main`. The sentence on the books that stood here is cut: the section on negatives above this table has what became of each row's |
| 216 | pattern `closure_case` | Closure broken on purpose: occupancy +0.273 against occupancy at a visit, with the interval holding it in 0.029 of fits; 0.1175 of fits flagged, an... | the file before: the row and the deleted sentence joined; each number a cell of the CSVs |
| 217 | pattern `heterogeneity_case` | The goodness-of-fit check's power is measured on four scenarios, 200 surveys each: 0.040 rejected where the model holds, 0.545 and 1.000 where dete... | the file before; `research/recovery_gof.csv`: 200 in each of occupancy's rows |
| 218 | pattern `falling_p_case` | Detection that falls by pass, fitted with one value, biases occupancy +0.057; a value for each pass brings every quantity inside the bar: a failure... | the file before's prose; all four rows of `falling_p_by_pass` meet the bar (round 1's reader) |
| 219 | pattern `no_pooling` | No decision not to pool is recorded: the term was refused in #3's last review round because the fit's own design read it as something else, and the... | the file before; #3's plan, decision 3 (round 2's reader) |
| 220 | pattern | A row whose verdict is should change names its issue and is listed here by its name. | the check's last block |
| 221 | pattern | Six rows were, after #18, and each was changed by its issue: what a fit reports at a boundary and what the boundary check reads with covariates (#1... | as above; the dates are the file before's |
| 222 | pattern | What a weak penalty does to the hard designs and to every standard design was measured at #23 with the wrapped package's own penalised fit (`unmark... | the file before; `research/recovery.md`, A penalised fit |
| 223 | pattern | At the three scales (sd 10, 2.5, 1.5) every standard design still meets the bar, and at sd 2.5 and 1.5 the boundary check stops firing (at sd 10 it... | `research/recovery.md`: at most 0.002, apart from `split`, 0.027 (the exception written in at round 2; the sentence stood without it on `main`) |
| 224 | pattern | Decided (owner, 2026-11-16): peek stays maximum likelihood. | the file before |
| 225 | pattern | A weak penalty used as a check rather than an estimator is #33. | the file before |
| 226 | pattern | The pattern is read here on single-season occupancy. | `models[1]` |
| 227 | pattern | Each other model's own read is a file beside this one, held by the same check. | one such file, which the check reads |
| 228 | pattern | A row there that makes one of these choices in the model's own code carries the name it has here, and a setting made in a file every model shares i... | the entry's `pattern` and its `pattern:` owners (reworded here: for each model the check reads) |
| 229 | pattern | Multi-scale occupancy: `research/bayesian_alignment_multiscale.md` (#39). | the file, and #52, #56 and #80, each open and unread |
| 230 | pattern | Removal: not yet read (#52). | #52, open |
| 231 | pattern | Activity overlap: not yet read (#56). | #56, open |
| 232 | pattern | Richness and sample coverage: not yet read (#80). | #80, open |
| 233 | pattern | The bodies of #11, #12, #13 and #14 hold what this review said to each model before it was built. | each body read 2026-11-25; round 1's reader read them again |
| 234 | pattern | Occupancy models beyond their name, closure, independence of visits, the parametric bootstrap and c-hat are not in the two books. | the table of negatives above this one; as on `main` but for beyond their name and a false detection, which is no longer in the list |
| 235 | pattern | The rows `no_false_positive` and `bar_refuses` carry that verdict from #18 too, and #83 asks it of each again, with the passages a later search of ... | both rows' verdict cells; #83 |
| 236 | pattern | The prose above the table cites no line of code: a row's is the only one, and the check holds it. | the same script |
| 237 | pattern | It covers occupancy: each other model's read is its own file ("The models", above). | `models` |
| 238 | README.md [`bayesian_alignment.md`](bayesian_alignment.md) | The pattern every model follows, read against *Statistical Rethinking* and *Bayesian Data Analysis*: 53 choices, each tied to its line of code, wit... | 53 rows; the pattern file's sections as they stand (reworded in Phase 1) |
| 239 | README.md [`bayesian_alignment.md`](bayesian_alignment.md) | Read on single-season occupancy. | the same |
| 240 | README.md [`bayesian_alignment_multiscale.md`](bayesian_alignment_multiscale.md) | Multi-scale occupancy read against the same two books: 37 choices, 26 of them the pattern's made again in this model's own code and 11 its own (amo... | the counts of this table's row for the same sentence; 4 rows cite no page, which the sentence allows (reworded at round 1); its list of the 11 says among them since round 4, having named ten |
| 241 | README.md [`bayesian_alignment_multiscale.md`](bayesian_alignment_multiscale.md) | Held by the same check, as its second model | `models` |
| 242 | CLAUDE.md | **Read against two books before it is copied** (peek#18): `research/bayesian_alignment.md` holds every choice in this pattern against *Statistical ... | the pattern file's 53 rows, each with one verdict (the check) |
| 243 | CLAUDE.md | Before a model's plan, read its rows and what the issues the review filed settled (peek#19 to peek#23): four of them were questions about what a `p... | #19 to #23; #21 closed 2026-11-20, #38 open |
| 244 | CLAUDE.md | A model's own read is a file beside the pattern's (`research/bayesian_alignment_<model>.md`, owner, 2026-11-25, peek#69), and "The models" in the p... | the two files; the pattern file's section of that name |
| 245 | CLAUDE.md | The check (`data-raw/bayesian_alignment_check.R`, with the body it sources once a model, `data-raw/bayesian_alignment_check-model.R`) covers occupa... | `models`; the entry's `owners` and `pattern`; both reviewers of round 2 read it against the code |
| 246 | README.md | From 2026-11-25 (#69) the check reads a file for each model in its `models`, and a log has a block a model, headed `== <model>: <file> md5 <md5>`, ... | the driver's loop and its `say()` lines; the log |
| 247 | README.md | A run with `MD=` set, or of fewer models than `models` holds, writes no log, so a day's file is always of every model. | the driver's last block; shown by hand and by both code reviewers |
| 248 | README.md | The check is two files from that date, `data-raw/bayesian_alignment_check.R` (each model's settings, and the loop) and `data-raw/bayesian_alignment... | the runner prints both md5s |
| 249 | README.md | `20261125_i69_bayesian_alignment_check.txt` and `20261125_i69_bayesian_alignment_check_planted-defects.txt` were each written more than once that d... | `git log --follow` on each; true of 'through that branch's review' once the last logs are committed |
| 250 | README.md | `git log --follow` on each file has every one; the file is the last, and names the commit it ran at. | the same |

## What making the enumeration changed

Its first form: "Decided for every model" became "Decided for peek" (two models have no
likelihood); "A number is the logged run's" became "A measured number", and round 3 then found
the same limit written a second time in the file's opening, so it is said once now; "for every
model" in the pattern file's "The models" became "for each model the check reads".

Its second form: the row `no_false_positive` in both files, and the limits of both, stopped
saying the books do not treat a false detection; the pattern file's limit that occupancy models
"are not in the two books" says "beyond their name", as the file says elsewhere.

Round 4, which ran every entry: `no_false_positive` in both files says what the books do have
and where (Rethinking p. 49, BDA3 pp. 245 and 16), not what they lack; `bar_refuses` in the
pattern file names Rethinking p. 555 beside BDA3 p. 150 and says "for a simulation";
`gof_keeps_missing` in the new file names the test file its 20 surveys are from; the new
file's "Where it differs" and the index's row each say "among them" before a list that is not
the whole.

Round 5, which read only what round 4's fixes changed (23 entries; 19 held): the two limits
that said a false positive is in the books "only as a test's or a record match's" are cut,
and the two rows' sentences on the books with them (above); and this file said a list is one
entry after the lister had stopped making it one.

Round 6, which read only what round 5's fixes changed: the pattern file's header names #83,
and its one sentence of prose that gives `no_false_positive`'s verdict says the verdict is
#18's and that #83 asks it again. The rest of what it found was in this file and in #83.

## How the loop ended

Six rounds. The findings of each, counted from its files (`grep -c '^- \*\*\['` over
`review-round<n>.md` and `review-round<n>b.md`):

| round | findings | where the round looked |
|---|---:|---|
| 1 | 17 | the whole branch, two reviewers |
| 2 | 13 | the whole branch, two reviewers |
| 3 | 6 | the whole branch, and the first enumeration |
| 4 | 6 | every entry of the second enumeration, 241 |
| 5 | 3 | what round 4's fixes changed |
| 6 | 6 | what round 5's fixes changed, and #83 |

Each of rounds 2 to 6 found at least one defect inside the fix before it; each round's file
says of each finding whether it was.

**No round was clean, and the loop is stopped here by decision, not by a quiet round.** What
the decision rests on:

- Round 4 ran all 241 entries then in the set against what each names, and rounds 5 and 6 the
  entries that changed after. Round 6 found no sentence untrue in what either research file
  says of the code, the books or the measurements. Its six were: four statements in these
  notes and in #83 about the review itself (how often a sentence was reworded; that findings
  fell in number; that #83 listed every passage; what a row cited "since #18"), one sentence
  of the pattern file that stated a verdict without saying #83 asks it again, and the pattern
  file's header, which did not name #83.
- The scripts were last found wanting at round 2. Round 3 planted a disagreement in five of
  the pairs the table below says the check holds, and each failed as it should. Rounds 4 to
  6 did not read the scripts, which have changed since round 2 only in the two pinned counts
  of page citations.
- What round 6's fixes changed has had no fresh reader. It is: three clauses in the pattern
  file and one in the new file's header, each naming #83 or #18; four sentences of #83; and
  this section and the paragraph on the two rows above, which are now taken from `git log`
  and from each round's file, not from memory of them.

A seventh reader would be reading the review's account of itself. That is the owner's to ask
for; the pull request says so.

## Every measured number of the multi-scale file, with its source

| numbers | source | held by |
|---|---|---|
| 0.000, 0.020, 0.045, 1.000, 0.316, 0.617, 0.902, 0.943, +0.000, +0.003, +0.004, +0.008, +0.037, +0.039, +0.043, -0.057 | the logged run, multi-scale's rows of `research/recovery*.csv` | the check, to a cell at that precision; both rounds' readers, to the design and quantity its sentence names |
| 200 surveys, 99 simulated surveys each | the logged run, `research/recovery_gof.csv` | read |
| 0.049, "about one survey in twenty" | the logged run, occupancy's rows of `research/recovery_starts.csv`; each sentence says it is occupancy's | the check, by the pattern's rows in the pool |
| 0.808, +0.035, four surveys, 35, 40 and 60 sites, 40 and 100 sites, 3 replicates | `data-raw/multiscale_samples.R`, named in each sentence; `research/recovery.md` has them | the first two by the entry's `numbers_other`; the rest read |
| 20 sound surveys of a rule that stops after a batch | `research/recovery.md`, Goodness of fit: the tests, seed 61 | read |
| 120 fits, a covariate around 30 | by hand, `research/recovery.md`, "The two starts", which the sentence cites | read |

Everything else that is a number in the file is the code's own value and is held by the check
as a setting (0.95, 199, 0, the rule's 35, 0.3, 0.7, 0.1, 0.9, 0.8 and 0.5, the sample checks'
1) or by its row's anchor (1000 iterations, `1e-12`, `0.001`, 1,000 live surveys; the two in code spans are read by no part of the check); or is a
count of this file's own rows, written by the script that writes the table (37, 26, 11); or is
a page, a chapter, an issue or a date.

## The scripts: one fact written twice

The candidate set there is every pair of places that must agree and that nothing held equal
when round 2 began. Found by reading both entries and both files for a name or a value that
appears twice:

| the fact | its copies | held by |
|---|---|---|
| a tripwire's words | each entry's `mentions` | the check, since round 2: a name two entries share must hold the same words; planted |
| a tripwire's count | each entry's `mentions`, against that model's files | the check; the two counts differ by design and each is its model's |
| a setting's value | the code, and the row that owns it (its own file's, or the pattern's) | the check; planted for both kinds of owner |
| a row's name shared with the pattern | the model's `choices` and its `pattern` list | the check, both ways; planted three ways |
| which models are read | `models` and the entries of `reviews` | the check, both ways since round 1; planted both ways |
| a pinned count | the entry, and the file | the check, for any file name since Phase 2; planted on both files |
| the books' files and offsets | the check's `books`, and `data-raw/references_check.R`, which reads them from the check's text | that script's own guard, which fails if the line is not there |
| what the body reads from the driver | the body's header comment | nothing, so the comment no longer lists names (round 2) |
| what a failure counts | the failure's words, and five expectations of the runner | the runner: a case fails if the words change (round 2 changed both together) |
| how often each log was written | the logs' README | nothing, so the README no longer counts (round 1) |
