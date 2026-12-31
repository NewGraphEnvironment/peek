# Findings — Backlog move 20: what the help, an article and the notes say that no longer holds (#170)

## Measured while planning, 2026-12-29, at `3e5b871`

- **The order holds in the code.** With sites 3, 17 and 40 of 60 left out, `fitted$psi` and the rows of
  `fitted$p` each equal the value from the coefficients at `fit$states$site$site`, and
  `psi[fit$states$site$site] <- fit$fitted$psi` leaves `NA` at 3, 17 and 40.
- **Planted defects, each in a scratch worktree, one model's fit tests run on it:**

  | defect | tests | red |
  |---|---|---|
  | occupancy: rows of `fitted$p` reversed always | 51 | 4 |
  | occupancy: reversed only where a site was left out | 51 | 0 |
  | multi-scale: rows of `fitted$theta` reversed only where a site was left out | 55 | 2 |
  | multi-scale: rows of `fitted$p` reversed only where a site was left out | 55 | 2 |

- **#99's case holds:** 30 of 30 abundance intervals have width 0 at 20 passes and a capture probability of
  0.95. At `four_pass` (30 sites, 4 passes, 50 fish, 0.7), 150 surveys: every interval held the truth, 67%
  of sites caught every fish, every lower end was the catch, and the narrowest interval was 3 fish. So
  the clause does not explain the coverage even there; the rounding does.
- **`DESCRIPTION` imports chk, stats and utils.** crate is in no field.
- **The alignment check passes on occupancy** before any edit, in 5 seconds.
- **`research/references.csv`** gives line numbers for the three help pages' reference entries that were
  already out of date (`R/pk_diag_gof.R`: "lines 59 to 61", now 67 to 69).
- **A mutation run by id** tests only the files its rows name first, so the reader tests that need a newer
  knowledge do not stop it; the whole suite does skip two of them on an older one.
- **Three open pull requests** edit files here: #169 edits `CLAUDE.md`; those for #161 and #162 edit `NEWS.md`,
  `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/README.md`, `research/lessons.md`, and
  for #161 `CLAUDE.md`. Neither touches the three help pages or the statements.

- **c-hat on sound surveys**, 4 a setting, 39 simulated surveys each: 0.99 to 1.19 at 100 sites, 5 visits,
  detection 0.3, with 40% to 57% of the distinct histories seen once; 0.01 to 0.17 at 150 sites, 27 visits,
  detection 0.08, with 91% to 94% seen once. The check passed all 8. The plan review reproduced #166's example
  to the digit: p 0.02, c-hat 286579917369.84.

- **Multi-scale's c-hat does the same (2026-12-30, found by review round 2, reproduced):** 80 sites, 3 samples,
  psi 0.5, theta 0.5, p 0.08, 39 simulated surveys, 4 seeds a setting. With the model true, c-hat 0.05 to 0.64 at 3
  replicates and 0.48 to 10.9 at 24. With three samples set to a detection of 0.8, 0.75 to 6.4 at 3 replicates and
  1.3e11 to 1.7e12 at 24, each with p 0.025. So the help says it of both fits.

## Issue context

**If we do it:** a user of `pk_fit_occupancy()` can line `fitted$psi` up with the sites they passed and
does not widen standard errors by a c-hat that measures nothing, and the removal article and the
research notes say what holds now. **If we never do:** a user who matches those
values to sites by row number puts them on the wrong sites wherever a site had no visit, c-hat values in the billions print with help that calls them overdispersion, and four
statements stay false.

Move 20 of `planning/backlog.md`, which holds each batch as it stands. Start it with `/planning-init`
on this issue's number: one phase per batch, one pull request. When the plan finds that a batch, or
one of its members, is more than one pull request's work, it carries the first piece and files each
other piece as its own issue naming move 20.

**Waits on:** no other move.

## Batch 24: What the help says of a fit's values

**Why here:** both add to the help of the same fits and move lines the two alignment files cite, so those rows are updated and the alignment check run once; with help text alone, no logged run

**Touches:** `R/pk_diag_gof.R`, `R/pk_fit_occupancy.R`, `R/pk_fit_multiscale.R`, `man/pk_diag_gof.Rd`, `man/pk_fit_occupancy.Rd`, `man/pk_fit_multiscale.Rd`, `tests/testthat/test-pk_fit_occupancy.R`, `data-raw/recovery_mutate.R`, `data-raw/logs/recovery_run/`, `research/bayesian_alignment.md`, `research/bayesian_alignment_multiscale.md`, `data-raw/logs/bayesian_alignment/`, `research/references.csv`, `research/lessons.md`, `NEWS.md`

#145: `fitted$psi` has one value for each site kept, and nothing says which. `fit$states$site$site`
gives each one's row of `y`, in the same order, so the smallest remedy is help text in
`?pk_fit_occupancy` and `?pk_fit_multiscale` that says so, with an example that lines them up, and one
expectation that holds the rows of occupancy's `fitted$p` to that order where a site is left out, with
its mutation row. #166: `?pk_diag_gof` says that a c-hat "well above 1 is overdispersion". With many
visits most of the distinct histories are seen once, one rare history can carry the chi-square, and
c-hat then measures nothing a user could correct by. Measured on 24 surveys a setting with the model
true, 39 simulated surveys each: c-hat ran from 0.42 to 1.51 at 100 sites, 5 visits and a
detection of 0.3; from 0.24 to 2.85 at 10 visits and 0.2; and from 0.00 to 503 at 150 sites, 27 visits
and 0.08. With three sites of high detection added to that last setting it was never under a billion,
and the check failed all 24, against 2 of 24 with the model true: the p-value still separates them.

Gate, for each: help text alone, or a change to code. Help text costs no logged run, since the digest
reads code and not comments. For #145 the kept rows beside `fitted`, a warning that names them, or a
value for every site passed in costs the run of each model changed (multi-scale already returns the
rows, in `fit$data$rows`). For #166 a note on the row is written in `R/pk_diag_gof.R`, which is in all
five models' recovery sources, so it costs five logged runs; and neither rule tried for when to write it tells
a c-hat that can be read from one that cannot. The share of histories seen once marked every sound
survey of 10 visits, those with a c-hat near 1 included. The largest term's share of the chi-square
ran from 0.15 to 1 on sound surveys at 27 visits and up to 0.65 at 10. Printing that share beside c-hat,
with no rule, is a change to the same note and the same five runs. A warning when the fit is made, which
#166 also asks about, can be written in `R/pk_fit_occupancy.R` for occupancy's run alone, and needs a
rule for when, as the note does. A statistic that groups
histories would be occupancy's own, in `R/pk_fit_occupancy.R`, chosen by a rule written before its run
as removal's `gof_sites` was: at least occupancy's logged run, and a pull request of its own. If code
is chosen for either, that issue is split from this move and the help text goes in without it, and the
split is planned beside #38, #81, #107 and #139 where those are also a yes, since they pay for the same
runs. The
lines the two alignment files cite move either way, so those rows are updated and the alignment check
is run; the page behind the help's sentence on c-hat is already in `research/references.md`, on its
`gof_chat` row. #81's second option is one sentence in two of these help pages: it stays a single, its
answer the owner's, and if that is the answer before this is built the sentence goes in here. The other
singles that would edit these files (#38, #56, #80, #83, #107, #139) each wait on an answer or a plan of
their own, so this move goes first.

Members: #145, #166.

| issue | title |
|---|---|
| #145 | pk_fit_occupancy(): fitted$psi drops all-missing sites without saying which |
| #166 | Occupancy goodness of fit: with many visits one detection history can carry the chi-square and c-hat |

## Batch 25: Statements that no longer hold

**Why here:** small edits to prose with no run of their own, so they share batch 24's review and its one wait on the check

**Touches:** `vignettes/removal.Rmd`, `research/recovery.md`, `research/boundary.md`, `research/dependencies.md`, `CLAUDE.md`

#99: the removal article and `research/recovery.md` say that abundance's interval cannot be narrower
than a fish. That is true of the designs measured and false at many passes, where both ends can be the
catch. The smallest edit cuts the clause; one that keeps it says it of the designs measured, and in
the article is held by a guard, as the numbers beside it are. #137: `research/boundary.md` says #2 plans an
electrofishing reader and that functions are still to move into peek; `CLAUDE.md` calls #2 the next
issue its sizing rule applies to; and `research/dependencies.md` says peek takes crate now and cannot go
to CRAN while it does, where `DESCRIPTION` imports chk and base packages alone and crate waits on #29.
Each is made to say what holds now, with the CRAN consequence kept as conditional; #29, which would make
it true, comes after. Gate: whether an interval of width 0 is reported as it is (suggested, since
at 20 passes essentially no fish is missed) or widened to one fish, a change to `R/pk_fit_removal.R`
that costs removal's logged run and would be split from this move.

Members: #99, #137.

| issue | title |
|---|---|
| #99 | Abundance's interval "cannot be narrower than a fish": true of the designs measured, false at many passes |
| #137 | Three stale claims in the research notes and CLAUDE.md: #2's reader, the plan-split example, crate as an import |


