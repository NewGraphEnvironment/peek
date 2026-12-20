# Findings — Backlog sweep 2026-12-19 (#146)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## Frozen set

#4
#5
#9
#15
#27
#28
#29
#38
#47
#51
#56
#59
#65
#80
#81
#83
#97
#99
#104
#107
#121
#122
#123
#125
#126
#130
#131
#132
#137
#139
#145
#146

## What was probed, 2026-12-19, `origin/main` at `9a42227`

- **Pull request #144 (move 15) merged at 20:11 UTC, while the Plan review ran.** The set above was
  listed again after it, and everything below was read again on the new `main`. `main` carries move
  15's tick, so the branch starts from it.
- **Changed since the last pass:** under `R/`, `tests/` and `data-raw/`, only what #144 changed.
  `pk_history_build()` still counts periods from midnight UTC (batch 17), and
  `R/pk_history_matrix.R` (batch 18) does not exist yet.
- **No move is free:** `backlog_moves.sh free` and `next` both print `NONE`. Move 13 waits on pull
  request #128, and move 14 on move 13.
- **Open pull requests** (`git merge-tree` with `main`): #128 conflicts in `NEWS.md`,
  `research/lessons.md` and `tests/testthat/test-pk_history_times.R`; #136 in `research/lessons.md`.
  Neither touches `planning/backlog.md`, or the two fit files #145 names.
- **Other repos:** a code search of the organisation for `pk_fit_occupancy` found no code outside
  this repository that reads `fitted$psi`.
- **#99:** its sentence is still at `vignettes/removal.Rmd:527` and `research/recovery.md:1682`.
- **unmarked:** 1.5.2 on CRAN.

## #145 measured

A simulated survey of 60 sites and four visits, `pk_fit_occupancy(y, psi = ~elev)`, with sites 3,
17 and 40 set to `NA` (seed 145): the warning is "3 sites with no visit left out of the fit.",
`fitted$psi` has 57 values and no names, and `states$site$site` runs 1, 2, 4, 5, ...: the row of `y`
of each site kept. `pk_fit_multiscale()` on 40 sites with sites 5 and 9 never sampled does the
same: 38 values, and `states$site$site` lacks 5 and 9.

- **Where else the kept sites are named:** `fit$data$y` keeps the caller's row names, which
  `pk_history_build()` sets from the sites. Multi-scale also carries `fit$data$rows`; occupancy has
  no such element.
- **What the help says:** both pages say of `states$site` that "`site` is the row of `y`", so a site
  left out "is a gap in it". Neither says that `fitted` is in the same order, and `?pk_fit`, which
  lists the parts of a fit, does not list `fitted`.
- **What is tested:** `states$site$site` against the kept rows, in both fits, and that `fitted$psi`
  is in that order: against unmarked's own prediction on the kept rows in occupancy, and through the
  site states worked by hand from it in multi-scale (corrected at `/code-check` round 1).
  Occupancy's `fitted$p` is held by its size alone where a site is left out: with its rows reversed,
  the 51 tests of `test-pk_fit_occupancy.R` all pass (round 2).
- **What an edit costs:** `recovery_code_digest("occupancy")` is unchanged by an added roxygen line in
  `R/pk_fit_occupancy.R` and changed by a renamed variable there. 17 rows of
  `research/bayesian_alignment.md` and 24 of `research/bayesian_alignment_multiscale.md` cite the two
  files by line, and the alignment check fails a row whose line has moved, so an added help line
  means updating them.
- **What reads `fitted$psi`:** the goodness-of-fit check simulates a survey from it beside the kept
  rows of `y` (`gof_simulate.pk_occupancy`), so a value for every site passed in changes that too.

## #145's body, as drafted

The `## Problem` section's second sentence, "Nothing in the returned object says which rows were
kept, so code that binds `fitted$psi` back onto its own site table by position silently misaligns.",
becomes:

````markdown
The fit does say which rows were kept: `fit$states$site$site` is the row of `y` of each, in the order of `fitted$psi`, and `fit$data$y` keeps the row names `y` came with. But neither `fitted$psi` nor the help says the two are in the same order, so code that matches `fitted$psi` to its own site table by row number, as a join or an index does, puts values on the wrong sites, with only the warning to show for it. Adding it to the table as a column usually stops with an error, since the lengths differ. `pk_fit_multiscale()` is the same for a site with no sample.
````

The `## Proposed solution` section becomes:

````markdown
Options, smallest first:

1. Help text: `?pk_fit_occupancy` and `?pk_fit_multiscale` say that `fitted` is in the order of `fit$states$site$site`, with an example that lines them up. The tests already hold `fitted$psi` to that order in both fits. They do not hold the rows of occupancy's `fitted$p` to it where a site is left out (reversed, they fail no test in `tests/testthat/test-pk_fit_occupancy.R`), so one expectation there goes in with the text. No logged recovery run, since the digest reads code and not comments. The lines that `research/bayesian_alignment.md` and `research/bayesian_alignment_multiscale.md` cite move, so those rows are updated and the alignment check is run.
2. The kept rows' indices returned beside `fitted$psi` (multi-scale already has them in `fit$data$rows`, occupancy does not), or named in the warning.
3. A row per input site, `NA` for a dropped one. The goodness-of-fit check simulates from `fitted$psi` beside the kept rows, so it changes too.

Options 2 and 3 change code, and cost the logged recovery run of each model changed.

Until then a caller can write `psi <- rep(NA_real_, nrow(y)); psi[fit$states$site$site] <- fit$fitted$psi`, with no need to drop rows before the call.
````

## #130's body, as drafted

Its "Waits on" paragraph (from "Waits on pull request #128 (#121)" to "merged in pull request
#138.") becomes:

````markdown
Waits on pull request #128 (#121), which gives `pk_records_wi()` the cameras' offset. Moves 12 and
15, which it also waited on, have merged (pull requests #138 and #144). This move's new step keys
names as #144 does, through `records_key()` and `records_unit_label()` in `R/records-columns.R`.
````

## The pass's text, as drafted

Nothing else in `planning/backlog.md` changes, unless a pull request merges or an issue closes
before the build (`task_plan.md`, Phase 1's third box).

### The `**Verified:**` paragraph, before "How to use this file"

````markdown
**Verified:** 2026-12-19 against 32 open issues, moves 13 and 14 open · **Produced by:** a read
of the one open issue body this file placed nowhere, #145 (no comment), and of every placed issue
changed since the last pass · probed against `origin/main` `9a42227`, after move 15 merged in pull
request #144: what changed under `R/`, `tests/` and `data-raw/` since the last pass is that move's,
and the periods counted from one UTC midnight that move 13 changes are still in
`pk_history_build()` · no move can start: move 13 waits on pull request #128 and move 14 on move
13, so finishing #128 is what frees one · #145's premise holds in part, on a simulated survey of 60
sites with three never visited: `fitted$psi` has 57 values and no names, and the help does not say
what order they are in, but the fit does name the sites kept, in `states$site$site`, each one's row
of `y`; on 40 sites with two never sampled, `pk_fit_multiscale()` does the same · what is left of
#145 is that `fitted` does not point there; help text that says so changes no model's recovery
digest (measured with a help line added to `R/pk_fit_occupancy.R`), and a change to what a fit
returns or warns costs that model's logged run, so it is a single · pull requests #128 and #136 are
open and each conflicts with `main`, #128 in `NEWS.md`, `research/lessons.md` and
`tests/testthat/test-pk_history_times.R`, #136 in `research/lessons.md` · unmarked 1.5.2 is still
CRAN's latest (#51) · `research_check.sh` flagged `research/recovery.md` (24,071 words, #65),
`research/lessons.md` (7,211, #132), `research/bayesian_alignment.md` (4,838),
`research/bayesian_alignment_removal.md` (3,221) and `research/dependencies.md` (3,080 on `main`,
which pull request #136 revises): no new issue · no closure proposed · this pass is #146.
````

### The `## Singles` bullet, at the end of that list

````markdown
- #145: which sites `fitted$psi` holds, where a site with no visit was left out; `states$site$site` already gives each one's row of `y`, so the smallest remedy is help text in `pk_fit_occupancy()` and `pk_fit_multiscale()` that says `fitted` follows that order. That costs no logged run, but it moves lines that the two alignment files cite, so those citations are updated and the alignment check is run. Its gate is whether that is enough: the rows beside `fitted`, a warning that names them, or a value for every site passed in (`NA` where left out) is a code change, and costs the logged run of each model changed (multi-scale already returns the rows, in `fit$data$rows`); if one is chosen, plan it beside #81, #107, #139 and #38 where those are also a yes. #83 edits rows of the same two alignment files. It waits on nothing (model: sonnet).
````

### The line at the end of `## Closed and transferred`

````markdown
Closed since the report of 2026-12-18, by move 15's pull request https://github.com/NewGraphEnvironment/peek/pull/144: #135 (Latin-1 names in the history steps) and its umbrella #140.
````
