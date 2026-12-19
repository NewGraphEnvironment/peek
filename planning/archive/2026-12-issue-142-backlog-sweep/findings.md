# Findings — Backlog sweep 2026-12-18 (#142)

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
#135
#137
#139
#140
#142

## What was probed, 2026-12-18, `origin/main` at `9b3d87d`

- **Changed since the last pass:** `git diff --stat 711c941 origin/main -- R tests vignettes
  data-raw` is empty. `research/lessons.md` gained one lesson.
- **#137's claims, on `main`:** `research/boundary.md:75` (#2 plans an FDIS reader) and `:80`
  ("move into peek"), `CLAUDE.md:309` (peek#2 is the next issue), `research/dependencies.md:16`
  (two dependencies now) and `:309` to `:310` (cannot go to CRAN). `DESCRIPTION` imports chk, stats
  and utils. Pull request #136's branch (`7519a47`) still has every one, though it edits all three
  files.
- **#139's premise:** `check_terms()` (`R/utils.R:60`) aborts on a `|` in a formula, and
  `pk_fit_occupancy()` calls it on both (`R/pk_fit_occupancy.R:197`). `pk_history_units()` keeps
  the site as it was in `place`. The `no_pooling` row of `research/bayesian_alignment.md` says no
  decision not to pool is recorded.
- **What an edit costs:** `R/pk_fit_occupancy.R` is in occupancy's recovery sources, and
  `R/utils.R`, which holds `check_terms()`, in all five models' (`recovery_sources`,
  `R/recovery.R`). The digest is of the parsed code, so help text alone moves none, and a helper in
  a file of its own listed in `records_steps` (`R/records-columns.R`) moves none.
- **ubms and spOccupancy:** `research/dependencies.md` records ubms as not taken, since it needs
  Stan, and spOccupancy as second, if a spatial or multi-species model is needed.
- **Open pull requests:** `git merge-tree` against `main` conflicts for #128 in `NEWS.md` and
  `research/lessons.md`, and for #136 in `research/lessons.md`.
- **Move 15:** its plan is on `140-backlog-move-15-latin-1-names-in-the-his`, parked, no code yet.
- **#99:** its sentence is still at `vignettes/removal.Rmd:527` and `research/recovery.md:1682`.
- **unmarked:** 1.5.2 on CRAN.

## #139 measured

The issue lists ubms, spOccupancy, a helper, or a refusal. `unmarked::occu()`, which
`pk_fit_occupancy()` wraps, also takes `(1 | group)` in its formulas. 40 simulated surveys, unmarked
1.5.2, seed 142: 59 places, six years each (354 site-years), eight visits, detection 0.4, a place
covariate with a true slope of 0.8 on the logit scale, a place standard deviation of 1.2.

| fit | mean slope | mean standard error | spread of the estimates | 95% interval covers 0.8 |
|---|---:|---:|---:|---:|
| `~1 ~ x` | 0.598 | 0.116 | 0.144 | 55% |
| `~1 ~ x + (1 \| place)` | 0.741 | 0.195 | 0.183 | 95% |

The mean estimated place standard deviation was 1.081. Forty surveys at one setting show the
direction, not a coverage to quote as the method's. Not measured: whether peek's own steps (the
search on an orthogonal form, the boundary check, the goodness-of-fit bootstrap, `predict()`) hold
for such a fit.

```r
suppressMessages(library(unmarked))
set.seed(142)
n_place <- 59; yrs <- 6; J <- 8
place <- factor(rep(seq_len(n_place), each = yrs)); n <- length(place)
xp <- rnorm(n_place); x <- xp[place]
one <- function(sd_place) {
  b <- rnorm(n_place, 0, sd_place)
  z <- rbinom(n, 1, plogis(0 + 0.8 * x + b[place]))
  y <- matrix(rbinom(n * J, 1, 0.4 * z), n, J)
  umf <- unmarkedFrameOccu(y, siteCovs = data.frame(x = x, place = place))
  f0 <- occu(~1 ~ x, umf)
  f1 <- occu(~1 ~ x + (1 | place), umf)
  g <- function(f) { s <- SE(f)["psi(x)"]; c(est = unname(coef(f)["psi(x)"]), se = unname(s)) }
  c(g(f0), g(f1), sd = sigma(f1)$sigma[1])
}
r <- t(sapply(1:40, function(i) one(1.2)))
colnames(r) <- c("est_plain", "se_plain", "est_re", "se_re", "sd_re")
print(round(colMeans(r), 3))
cat("true slope 0.8; 95% interval covers: plain", mean(abs(r[,1]-0.8) < 1.96*r[,2]), " random", mean(abs(r[,3]-0.8) < 1.96*r[,4]), "of 40\n")
cat("empirical sd of estimates: plain", round(sd(r[,1]),3), " random", round(sd(r[,3]),3), "\n")
```

## #139's body, as drafted

Corrected at code-check round 1: the plain fit's 55% coverage of 0.8 came mostly from its slope
averaging 0.60, not from narrow intervals alone (with its standard error at 0.81 of the spread and no
shift, coverage would be about 89%), so the text states the averages and the standard error instead. Corrected at round 3: the cost
paragraph gives a term's cost as a floor, and a helper's as none only when listed in `records_steps`.

Added after the issue's third option. Nothing else in the body changes.

````markdown
4. The same random intercept through `unmarked::occu()`, which `pk_fit_occupancy()` already wraps
   and which takes `(1 | place)` in its formulas, so no new dependency. On 40 simulated surveys of
   59 places over six years (eight visits, detection 0.4, a place standard deviation of 1.2 on the
   logit scale, a true slope of 0.8 for a covariate measured at the place, unmarked 1.5.2), the slope averaged 0.60 with the place left out, its standard error about a fifth under the spread
   of its estimates, and 0.74 with it in, whose 95% interval covered 0.8 in 95% of fits. That is one setting and forty surveys, so it shows
   the direction and is no coverage to quote. Not measured: whether peek's own steps hold for such
   a fit (the search on an orthogonal form, the boundary check, the goodness-of-fit bootstrap,
   `predict()`).

Of the packages option 1 names, `research/dependencies.md` records ubms as not taken, since it
needs Stan.

What each costs: a term or a coded refusal in `pk_fit_occupancy()` costs at least occupancy's logged recovery run, and a term a recovery design of its own, and every model's run if a step the models share must change for it, which was not measured; a change to the refusal of `|` in `R/utils.R` costs every model's run; a helper in a file of its own listed in `records_steps` (`R/records-columns.R`), or help text alone, costs none.
````

## The pass's text, as drafted

Nothing else in `planning/backlog.md` changes.

### The `**Verified:**` paragraph, before "How to use this file"

````markdown
**Verified:** 2026-12-18 against 33 open issues, moves 13 to 15 open · **Produced by:** a read
of the two open issue bodies this file placed nowhere (#137, #139) and their comments (neither had
any), and of every placed issue changed since the last pass · probed against `origin/main`
`9b3d87d`: nothing under `R/`, `tests/`, `vignettes/` or `data-raw/` changed since the last pass's
`711c941`, so the placed issues' premises stand · #137's three claims are still in
`research/boundary.md`, `CLAUDE.md` and `research/dependencies.md`, and on pull request #136's
branch too, which edits the same three files and corrects none of them, so #137 follows it ·
#139's premise holds: `check_terms()` (`R/utils.R`) refuses a `|` in either formula, and on 40
simulated surveys of 59 places over six years (a place standard deviation of 1.2 on the logit
scale, a true slope of 0.8 for a place covariate) the slope averaged 0.60 with the place left out, its
standard error about a fifth under the spread of its estimates, and 0.74 with the place as a random
intercept, whose 95% interval covered 0.8 in 95% of fits; the second fits were
`unmarked::occu()`'s own, `(1 | place)` in its formula, so the package peek already wraps is an
option that #139's body did not list · both are singles: #139's gate is whether the term is fitted
in peek, handed on or refused, and fitting or refusing it in `pk_fit_occupancy()` costs at least
occupancy's logged run, which no open move pays for, and #137 is prose · move 15 is planned and parked on
its branch (#140) · pull requests #128 and #136 are open and each conflicts with `main`, #128 in
`NEWS.md` and `research/lessons.md`, #136 in `research/lessons.md` · unmarked 1.5.2 is still CRAN's
latest (#51) · `research_check.sh` flagged `research/recovery.md` (24,071 words, #65),
`research/lessons.md` (6,869, #132), `research/bayesian_alignment.md` (4,838),
`research/bayesian_alignment_removal.md` (3,221) and `research/dependencies.md` (3,080 on `main`,
which pull request #136 revises): no new issue · no closure proposed · this pass is #142.
````

### The two `## Singles` bullets, at the end of that list

````markdown
- #137: three stale claims, in `research/boundary.md`, `research/dependencies.md` and `CLAUDE.md`; prose only, with no logged run; after pull request #136, which edits the same three files and rewrites the paragraph around its claim in `research/dependencies.md`, so each is read again on `main` first (model: sonnet).
- #139: a survey that visits the same place in several years, fitted with covariates; its gate is the owner's: a random intercept through `unmarked::occu()`, which peek already wraps, one through another package, a helper that hands the history to spOccupancy, or the limit documented and refused. A term or a coded refusal in `pk_fit_occupancy()` costs at least occupancy's logged run, and a term also a recovery design of its own, and every model's run if a step the models share must change for it, which was not measured; a change to the refusal of `|` in `R/utils.R` costs every model's; a helper in a file of its own listed in `records_steps` (`R/records-columns.R`), or help text alone, costs none. If it is built in the fit, plan it beside #107 and #38 where those are also a yes, since each edits the same fit; a helper comes after move 13, which settles what a history's column is (model: fable then opus).
````
