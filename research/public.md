# Going public: the bar a release clears first, and the flip

**Verified:** 2026-11-23, at `eac8ed0` on `main` · **Issues:** #8 (the bar and the flip), #9
(the umbrella), #60 (the literature check) · **Produced by:** the artifact each row names, and
the commands in "How the review was made" · **Status:** the bar is not met: five of its ten
rows are not met, each waiting on work still open; nothing has been flipped.

peek stays private until it releases something well tested that sets a high bar for showing its
outputs are valid (owner, 2026-11-14). This file says what clears that bar, row by row, what was
found when every surface that turns public at the flip was read, and the steps of the flip.

## The bar

A row is met when the artifact it names shows it. "Waits on" is what has to land first.

| row | what clears it | state on 2026-11-23 | artifact | waits on |
|---|---|---|---|---|
| Occupancy recovers known values | every standard design inside the bar set at #3's gate: mean estimate within 0.02 of the truth for a probability (5% of the truth for a count), 95% interval covering it in at least 90% of fits; each hard design asserts what it is measured to do | met: 6 standard designs, 17 quantities, all inside; 6 hard designs | `research/recovery.md`, "Occupancy"; `inst/vignette-data/recovery_occupancy.rds`, built at `413bfde` on 2026-11-22, 2,000 surveys a design | |
| Multi-scale occupancy recovers known values | the same bar | met: 5 standard designs, 17 quantities, all inside; 3 hard designs | `research/recovery.md`, "Multi-scale occupancy"; `inst/vignette-data/recovery_multiscale.rds`, the same build | |
| Removal recovers known values | the same bar | met: 3 standard designs, 6 quantities, all inside; 2 hard designs | `research/recovery.md`, "Removal"; `inst/vignette-data/recovery_removal.rds`, the same build | |
| Activity overlap recovers known values | the same bar | met: 4 standard designs, 4 quantities, all inside; 5 hard designs | `research/recovery.md`, "Activity overlap"; `inst/vignette-data/recovery_overlap.rds`, the same build | |
| Richness and coverage recover known values | the same bar | not met: the model is not built | its section of `research/recovery.md` and its bundle, when they exist | #14 |
| Every method's references and each article read against the literature | each citation checked against the page that says it, and each row #18 left `outside the books`, closure, unseen species and the penalty given a verdict with a source | not met: not started | #60 | #60; #14 for its article |
| Each reader checked against the real tables | the reader's output compared with the tables the owner uses now, and every difference explained | not met: no reader is built | the comparison step of each reader's issue: #25 step 5, #26 step 4, #27 step 3, #28 step 3 | #25, #26, #27, #28 |
| Every guard shown red | one full run of `data-raw/recovery_mutate.R`, at a named commit, after #14 merges: every defect noticed, and each test on its "no row turned red" list given a reason in `research/recovery.md` | not met, though it holds through activity overlap: at `910b471` on 2026-11-22 all 466 defects were noticed and 374 of 387 tests turned red, and the 13 that did not each have a reason in `research/recovery.md`, "Activity overlap", "Each guard shown red" (`data-raw/logs/recovery_run/20261122_i13_recovery_mutate_overlap.txt`). The per-model logged runs under `data-raw/logs/recovery_run/` are not this row | the log of that run, named here when it is made | #14, and any reader that adds rows |
| A release tagged, with NEWS describing it | a version tag on `main` and a NEWS section under that version, made by the merge's release bookkeeping; the version number is the owner's | not met: `DESCRIPTION` is `0.0.0.9000`, no tag exists, and `NEWS.md` holds only the development section | `DESCRIPTION`, `NEWS.md`, `git tag` | every row above |
| Every dependency public | each package in `Imports` and `Suggests` is on CRAN or in a public repository | met: `chk`, `activity`, `bookdown`, `FSA`, `ggplot2`, `knitr`, `overlap`, `rmarkdown`, `testthat` and `unmarked` are on CRAN; `stats` and `utils` ship with R; there is no `Remotes:` field. Checked against CRAN's package index on 2026-11-23 | `DESCRIPTION`; the check is `available.packages()` on `https://cloud.r-project.org` | re-checked whenever `DESCRIPTION` gains a package |

The dependency row reads `DESCRIPTION`, not `research/dependencies.csv`: the survey measured
candidates, and has no row for `bookdown`, `ggplot2`, `knitr`, `rmarkdown` or `testthat`. A
package that is public but not on CRAN keeps peek off CRAN while it is imported, and does not
keep peek private.

## What becomes public

At the flip the repository turns public whole: its tree, every commit on its branches and pull
requests, the built site's history on `gh-pages`, every issue and pull request with its earlier
revisions, and the Actions logs. Each was read on 2026-11-23 for names that must not be
published. This file records counts only: the places they come from are listed in an issue in
the private first-user repo, since everything here turns public too.

Matching lines, by kind and surface:

| kind | history | commits holding it | tree | `CLAUDE.md` above the marker | `CLAUDE.md` below it | issues and pull requests | Actions logs |
|---|---|---|---|---|---|---|---|
| a private repo's URL | 1 | 1 | 0 | 0 | 1 | 0 | 0 |
| a private repo's `name#N` | 122 | 32 | 79 | 4 | 1 | 275 | 0 |
| a private repo's bare name | 41 | 8 | 3 | 0 | 18 | 0 | 0 |
| the first-user repo's name | 240 | 51 | 122 | 2 | 0 | 324 | 0 |
| a host name | 119 | 31 | 59 | 0 | 1 | 25 | 0 |
| the camera-trap course or its instructor | 13 | 7 | 4 | 4 | 0 | 10 | 0 |
| the owner's login or a home path | 35 | 23 | 32 | 0 | 2 | 0 | 0 |
| a client or project slug | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

What the counts say:

- **Nothing is in the Actions logs**, none of the 19 commits only `gh-pages` holds has a hit,
  and no client or project slug is anywhere.
- **The names are in all three of the places that cost most to change.** Git history holds
  them in 102 commits; the issues and pull requests in their bodies, comments and earlier
  revisions; the tree in 299 lines, 247 of them in `planning/archive/`, which cites the hosts
  a logged run was made on and the first-user repo by name. Of the rest, 2 are comments in
  `R/` that name the first-user repo, so they ship with the package's source, and 4 are a
  test's placeholder home path (`/Users/someone`), counted by the pattern and harmless.
- **`CLAUDE.md` below the marker** is the synced appendix, which `/claude-md-init
  --public-clean` rebuilds at the flip; its counts go with it.
- **`CLAUDE.md` above the marker**, read by soul's `check_public_render.sh --above`, has 39
  lines flagged: 37 cite only peek's own issues, private today and public at the flip, and 2
  cite other private repos. The course section is above the marker, so the rebuild does not
  reach it.

What to do about each kind is the owner's, once these counts are read (#8): rewrite history or
publish a fresh repository, refile issues or delete their revisions, rewrite the standing names
or accept them. This pull request changes none of them.

### How the review was made

- **When and on what:** 2026-11-23, 16:37 UTC; this branch's tree, and origin's refs after
  `git fetch origin '+refs/pull/*/head:refs/remotes/origin/pr/*'`: 481 commits, `origin/main`
  at `eac8ed0`, no tags; 43 issues and 17 pull requests; 184 Actions runs, the newest log of
  each of the 4 workflows read.
- **The command:** `python3 data-raw/public_scan.py --terms <terms.json> --conventions
  <filter_conventions.sh> --ref HEAD --hits <hits.tsv>`. The private repos are read from GitHub
  (79 in the organisation on the day, peek excluded) and held to the floor list in soul's
  `skills/_shared/filter_conventions.sh`, at soul `431d836`; the three forms are those of
  soul's `private_refs.sh`. The other kinds' patterns are in the terms file, which names what
  it looks for and so is kept with the places, in the private issue. A host name inside a CPU
  string is not counted.
- **What a count is:** lines that match, so one line naming two repos counts once a kind; and
  "commits holding it" counts commits. Issues and pull requests are read through GitHub's
  GraphQL API: titles, bodies, comments, review comments, every earlier revision of a body or a
  comment, and every renamed title. The script stops rather than count a page it could not read
  whole.
