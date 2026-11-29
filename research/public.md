# Going public: the bar a release clears first, and the flip

**Verified:** 2026-11-23, at `eac8ed0` on `main`; the references row again on 2026-11-29, at #94's head; the richness row on 2026-11-24, at #14's head, the references row the same day, at #67's, and the guard row the same day, at `06c5ff5` (#63), with #67's rows at `38da9ef` on 2026-11-25, and the multi-scale row's counts at #68's `867fa09` the same day and again at #92's `962c446` on 2026-11-27 · **Issues:** #8 (the bar and the flip), #9
(the umbrella), #60 (the literature check) · **Produced by:** the artifact each row names, and
the commands in "How the review was made" · **Status:** the bar is not met: three of its ten rows are not met, each waiting on work still open; nothing has been flipped.

peek stays private until it releases something well tested that sets a high bar for showing its
outputs are valid (owner, 2026-11-14). This file says what clears that bar, row by row, what was
found when every surface that turns public at the flip was read, and the steps of the flip.

## The bar

A row is met when the artifact it names shows it. "Waits on" is what has to land first.

| row | what clears it | state on 2026-11-23 | artifact | waits on |
|---|---|---|---|---|
| Occupancy recovers known values | every standard design inside the bar set at #3's gate: mean estimate within 0.02 of the truth for a probability (5% of the truth for a count), 95% interval covering it in at least 90% of fits; each hard design asserts what it is measured to do | met: 6 standard designs, 17 quantities, all inside; 6 hard designs | `research/recovery.md`, "Occupancy"; `inst/vignette-data/recovery_occupancy.rds`, rebuilt at `867fa09` on 2026-11-25 (#68) with every row as before, 2,000 surveys a design | |
| Multi-scale occupancy recovers known values | the same bar | met: 4 standard designs, 14 quantities, all inside; 4 hard designs (one, `long_weak`, was standard until the rule's floor on site detection rose from 0.8, #49; the floor is 0.93 since #92) | `research/recovery.md`, "Multi-scale occupancy"; `inst/vignette-data/recovery_multiscale.rds`, rebuilt at #92's `962c446` on 2026-11-27 | |
| Removal recovers known values | the same bar | met: 3 standard designs, 6 quantities, all inside; 2 hard designs | `research/recovery.md`, "Removal"; `inst/vignette-data/recovery_removal.rds`, the same build | |
| Activity overlap recovers known values | the same bar | met: 4 standard designs, 4 quantities, all inside; 5 hard designs | `research/recovery.md`, "Activity overlap"; `inst/vignette-data/recovery_overlap.rds`, the same build | |
| Richness and coverage recover known values | the same bar, with sample coverage held to its bias alone, since it is reported with no interval (#14, decision 20) | met: 3 standard designs, 6 quantities, all inside; 10 hard designs | `research/recovery.md`, "Richness and coverage"; `inst/vignette-data/recovery_richness.rds`, the same build | |
| Every method's references and each article read against the literature | each citation checked against the page that says it, and each row #18 left `outside the books`, closure, unseen species and the penalty given a verdict with a source | not met, in one work: every citation is read (149 rows, none contradicted, none `not read`, #94), 148 of them held to a page and a quote of the work's own PDF in the group library by `data-raw/references_check.R`, and the rows `outside the books`, closure, unseen species and the penalty each say what the literature says (12 rows, 11 with a page; `optimiser_code` has no source in the store). The one work with no PDF in the library is Seber and Le Cren (1967), read in full in JSTOR's read-only view (owner, 2026-11-29), which needs a library item with a note of how it was read. The bar was `no row is not read and no work is outside the library`; the owner reworded it on 2026-11-29 to `no row is not read, and each work is in the library with its PDF or with a note saying how it was read`. It is met when that item and note are in the library | `research/references.md`, with the log of `data-raw/references_check.R`; #60 | #60, #94 |
| Each reader checked against the real tables | the reader's output compared with the tables the owner uses now, and every difference explained | not met: two of four readers are built and checked, electrofishing (#26, `data-raw/logs/records_fdis_compare/20261125_i26_*`) and Wildlife Insights (#25, `data-raw/logs/records_wi_compare/20261125_i25_*`), each with no difference left without a cause; #27 and #28 are not built | the comparison step of each reader's issue: #25 step 5, #26 step 4, #27 step 3, #28 step 3 | #25, #26, #27, #28 |
| Every guard shown red | one full run of `data-raw/recovery_mutate.R`, at a named commit, after #14 merges: every defect noticed, and each test on its "no row turned red" list given a reason in `research/recovery.md` | met: at `06c5ff5` on 2026-11-24, after #14 merged, all 537 defects were noticed and 422 of 436 tests turned red; the 14 that did not are the kinds `research/recovery.md`, "Richness and coverage", "Each guard shown red", gives a reason for: how a fit prints (2), the naming scheme (2), DESCRIPTION's tagline, eight tests that the same seed gives the same result, and the comparison with `goccu()` at 23 samples, which is skipped. The run was made twice on the Apple M4 Max for #63, `main`'s serial script as it was at `4d14dbb` and the rows side by side, and the two logs agree row by row. #67's two rows and four tests reached #63's branch after it: at the merge, `38da9ef`, both rows were noticed by id and turned three of the four tests red (`20261125_i63_recovery_mutate_references.txt`); the fourth, that each literature entry of a `.bib` has a row, reads no file under `R/`, and `research/recovery.md` gives that reason. Before it, at `115ab9c` on #14's branch, all 536 defects were noticed and 420 of 436 tests turned red, two of the 16 left with no reason until each got a row (`data-raw/logs/recovery_run/20261123_i14_recovery_mutate_richness.txt`). The per-model logged runs under `data-raw/logs/recovery_run/` are not this row | `data-raw/logs/recovery_run/20261124_i63_recovery_mutate_serial.txt`, and the side-by-side run it was compared with, `20261124_i63_recovery_mutate_workers4.txt` (`20261124_i63_recovery_mutate-compare_workers4-serial.txt`) | any change that adds rows: run them by id, and the whole table again before the flip |
| A release tagged, with NEWS describing it | a version tag on `main` and a NEWS section under that version, made by the merge's release bookkeeping; the version number is the owner's | not met: `DESCRIPTION` is `0.0.0.9000`, no tag exists, and `NEWS.md` holds only the development section | `DESCRIPTION`, `NEWS.md`, `git tag` | every row above |
| Every dependency public | each package in `Imports` and `Suggests` is on CRAN or in a public repository | met: `chk`, `activity`, `bookdown`, `FSA`, `ggplot2`, `knitr`, `overlap`, `rmarkdown`, `testthat` and `unmarked` are on CRAN; `stats` and `utils` ship with R; there is no `Remotes:` field. Checked against CRAN's package index on 2026-11-23 | `DESCRIPTION`; the check is `available.packages()` on `https://cloud.r-project.org` | re-checked whenever `DESCRIPTION` gains a package |

The dependency row reads `DESCRIPTION`, not `research/dependencies.csv`: the survey measured
candidates, and has no row for `bookdown`, `ggplot2`, `knitr`, `rmarkdown` or `testthat`. A
package that is public but not on CRAN keeps peek off CRAN while it is imported, and does not
keep peek private.

## What becomes public

At the flip the repository turns public whole: its tree, every commit on its branches and pull
requests, the built site's history on `gh-pages`, every issue and pull request with its earlier
revisions, and the Actions logs. Each was read on 2026-11-23, 16:52 UTC, for names that must not be
published. This file records counts only: the places they come from are listed in an issue in
the private first-user repo, since everything here turns public too.

Matching lines, by kind and surface:

| kind | history | commits holding it | tree | `CLAUDE.md` above the marker | `CLAUDE.md` below it | issues and pull requests | Actions logs |
|---|---|---|---|---|---|---|---|
| a private repo's URL | 1 | 1 | 0 | 0 | 1 | 0 | 0 |
| a private repo's `name#N` | 122 | 32 | 75 | 4 | 1 | 272 | 0 |
| a private repo's bare name | 41 | 8 | 3 | 0 | 18 | 0 | 0 |
| the first-user repo's name | 240 | 51 | 120 | 2 | 0 | 322 | 0 |
| a host name | 119 | 31 | 58 | 0 | 1 | 25 | 0 |
| the course or its instructor | 13 | 7 | 2 | 4 | 0 | 9 | 0 |
| the owner's login or a home path | 49 | 30 | 35 | 0 | 3 | 15 | 0 |
| a client or project slug | 0 | 0 | 0 | 0 | 0 | 0 | 0 |

What the counts say:

- **Nothing is in the 183 Actions logs read**, none of the 19 commits only `gh-pages` holds has a hit,
  and no client or project slug is anywhere.
- **The names are in all three of the places that cost most to change.** Git history holds
  them in 102 commits; the issues and pull requests in their bodies, comments and earlier
  revisions; the tree in 245 lines, 205 of them in `planning/archive/`, which cites the hosts
  a logged run was made on and the first-user repo by name. Of the rest, 2 are comments in
  `R/` that name the first-user repo, so they ship with the package's source, and 4 are a
  test's placeholder home path, counted by the pattern and harmless.
- **`CLAUDE.md` below the marker** is the synced appendix, which `/claude-md-init
  --public-clean` rebuilds at the flip; its counts go with it.
- **`CLAUDE.md` above the marker**: soul's `check_public_render.sh --above` flags 39 lines, 37
  of them citing only peek's own issues, private today and public at the flip, and 2 citing
  other private repos. It does not flag the first-user repo's `name#N`, which the table's
  count above the marker includes. The course section is above the marker, so the rebuild does not
  reach it.

What to do about each kind is the owner's, once these counts are read (#8): rewrite history or
publish a fresh repository, refile issues or delete their revisions, rewrite the standing names
or accept them. This pull request changes none of them.

### How the review was made

- **When and on what:** 2026-11-23, 16:52 UTC; this branch's tree once its planning files
  were cleaned, and origin's refs after
  `git fetch origin '+refs/pull/*/head:refs/remotes/origin/pr/*'`: 481 commits, `origin/main`
  at `eac8ed0`, no tags; 43 issues and 17 pull requests; 184 Actions runs, 183 logs read (one
  could not be read; that run did not record which or why, and the script now names both). Origin then held this branch's first commit and not the
  rest, so the history counts move when it is pushed; the flip's first step counts again.
- **The command:** `python3 data-raw/public_scan.py --terms <terms.json> --conventions
  <filter_conventions.sh> --ref HEAD --hits <hits.tsv>`. The private repos are read from GitHub
  (79 in the organisation on the day, peek excluded) and held to the floor list in soul's
  `skills/_shared/filter_conventions.sh`, at soul `431d836`; the three forms are those of
  soul's `private_refs.sh`, written again here: the same tree counts as that script's forms
  give, with the bare form's edges drawn a little differently in history (41 lines against 42
  on 2026-11-23). The other kinds' patterns are in the terms file, which names what
  it looks for and so is kept with the places, in the private issue. A host name inside a CPU
  string is not counted.
- **What a count is:** lines that match, so one line naming two repos counts once a kind, and a
  line holding two kinds counts in each; "commits holding it" counts commits. The run read the
  tree before three lines of a planning file holding home paths were removed; the tree's
  login count here is the run's 38 less those 3. A home path is counted when written from
  `/Users/` or as the projects folder under `~`; other `~/` paths are not. Issues and pull requests are read through GitHub's
  GraphQL API: titles, bodies, comments, reviews and their comments, every earlier revision of
  each, and every renamed title. The script stops rather than count a list it could not read
  whole, and stops on a file in the tree it cannot read. Every Actions run's log is asked for, its latest
  attempt only; a run whose log cannot be read is named with `gh`'s error.
- **What it does not read:** the tree's binary files (18 on the day: the bundles and images; the
  bundles record the machine a run was made on by its CPU, not a host name), and the author and
  committer of each commit, which name the owner. The totals in "What the counts say" (102
  commits, 245 and 205 lines, and the 2 and 4) are read from the hits file the run writes, not
  printed by the script.

## The flip

In this order, each step checked against the files at `eac8ed0`. Line numbers move: find each
by its text before editing.

1. **Re-run the review at the flip's commit** (`data-raw/public_scan.py`, as above). Go on only
   when every count is zero or the owner has accepted the kind it counts.
2. **Apply the owner's remedy to the issues and pull requests**, #8 among them: a body edited
   keeps its earlier revisions visible, so a remedy is a refile or a deletion of revisions, not
   an edit.
3. **`CLAUDE.md`.** Rewrite the text above the marker that states the private condition (lines
   3 to 5, "private until a well-tested release", and its first user named; lines 27 to 35, the
   site public while the repo is private) and decide the course section (the heading at line
   321, which names it), which `/claude-md-init` never rebuilds. Then run
   `/claude-md-init --public-clean`: it rebuilds the text below the marker, writes
   `.claude/settings.json` and `.gitignore`, and sets `.claude/visibility` (now `internal`) to
   `public`. The owner chose to run `/claude-md-init --pre-public` in a follow-up to #8's first
   pull request, so by the flip the text below the marker is already written as public.
4. **The site.** Remove `llm-docs: false` (line 8) and `noindex: true` (line 12) from
   `_pkgdown.yml` with the comment above them (lines 3 to 7), and `params:` (line 11), which
   is then empty; and from
   `.github/workflows/pkgdown.yaml` the `noindex` job (lines 22 to 41), `needs: noindex` (line
   44), and the comments that say the repo is private (lines 1 and 2, 49 to 54). One commit, so
   the guard never stands without the lines it guards.
5. **`README.md`.** Replace lines 29 and 30's first sentence, that the repository is private and
   installing needs a `GITHUB_PAT`; keep the sentence after it, that functions change between
   releases.
6. **What else the repository holds.** Delete the remote branches whose pull requests merged;
   read the Actions logs again, or delete them.
7. **The owner flips it:** `gh repo edit NewGraphEnvironment/peek --visibility public`.
8. **The release and its citation:** the release (the bar's last row); a DOI from Zenodo, whose
   GitHub integration archives a public repository's releases (check it does before relying on
   it); `Config/DOI` in `DESCRIPTION`; `/citation-cff`.
9. **peek's row in soul's `ecosystem.yml`**, a pull request in soul, with `showcase` and
   `readme` if wanted.
