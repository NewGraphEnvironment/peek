# Going public: the bar a release clears first, and the flip

**Verified:** 2026-12-17, step 9 against the conventions repo's registry on its default branch (#127); 2026-11-23, the bar; "What becomes public" and the flip's first three steps on 2026-11-29 at `fefe3a2` (#103); the reader row reworded to the readers that ship on 2026-11-30 (owner, #8); the dependency row, the release row and the flip's steps 8 and 9 on 2026-12-01 (#8), and the release row and step 8 again after `v0.1.0` the same day; the bar's rows at `eac8ed0` on `main`; the references row again on 2026-11-29, at #94's head; the richness row on 2026-11-24, at #14's head, the references row the same day, at #67's, and the guard row the same day, at `06c5ff5` (#63), and again at `fb2d3ca` on 2026-12-01 (#8), with #67's rows at `38da9ef` on 2026-11-25, and the multi-scale row's counts at #68's `867fa09` the same day and again at #92's `962c446` on 2026-11-27 · **Issues:** #8 (the bar and the flip), #103 and #110 (the remedy), #9
(the umbrella), #60 (the literature check) · **Produced by:** the artifact each row names, and
the commands in "How the review was made" · **Status:** all ten of the bar's rows are met: the tenth, a tagged release, is `v0.1.0`, cut on 2026-12-01 after the flip. The flip's steps 1 to 6 are done: steps 3 to 5 by #114, and on 2026-12-01 the review again at `fb2d3ca`, every merged branch deleted, the two Actions log lines left (owner), and the guard row's whole table run again. The owner flipped the repository on 2026-12-01 (step 7), and the conventions repo's private-repo list dropped peek the same day; step 8 is done: #116 cut `v0.1.0` on 2026-12-01 and Zenodo archived it, and `DESCRIPTION` carries the concept DOI. Step 9 is done: peek's registry row reads `readme: true` on the conventions repo's default branch from 2026-12-01, and `showcase` waits on the website (2026-12-02), which #8's body does not need to close it (read 2026-12-17, #127).

peek was to stay private until it could release something well tested that sets a high bar for
showing its outputs are valid (owner, 2026-11-14). This file says what clears that bar, row by row, what was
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
| Every method's references and each article read against the literature | each citation checked against the page that says it, and each row #18 left `outside the books`, closure, unseen species and the penalty given a verdict with a source | met: every citation is read (149 rows, none contradicted, none `not read`, #94), 148 of them held to a page and a quote of the work's own PDF in the group library by `data-raw/references_check.R`, and the rows `outside the books`, closure, unseen species and the penalty each say what the literature says (12 rows, each with a page; `optimiser_code` has no source in the store). The one work with no PDF in the library is Seber and Le Cren (1967), read in full in JSTOR's read-only view (owner, 2026-11-29) and filed in the library as an item with a note of how it was read. The bar was `no row is not read and no work is outside the library`; the owner reworded it on 2026-11-29 to `no row is not read, and each work is in the library with its PDF or with a note saying how it was read`. | `research/references.md`, with the log of `data-raw/references_check.R`; #60 | #60, #94 |
| Each reader that ships checked against the real tables | every reader the release carries: its output compared with the tables the owner uses now, and every difference explained | met: every reader built is checked, electrofishing (#26, `data-raw/logs/records_fdis_compare/20261125_i26_*`), Wildlife Insights (#25, `data-raw/logs/records_wi_compare/20261125_i25_*`) and Darwin Core archives (#28, `data-raw/logs/records_dwca_compare/20270101_i28_*`), each with no difference left without a cause, and the two readers of PCR results (#27, `data-raw/logs/records_pcr_compare/20270101_i27_*`) with no difference at all. #193 and #194 are not built; each is checked by its own comparison step when it lands, and did not hold the flip (owner, 2026-11-30: readers add sources, not the package's mechanics) | the comparison step of each reader's issue: #25 step 5, #26 step 4, #27 step 3, #28 step 3; #193's and #194's when they land | |
| Every guard shown red | one full run of `data-raw/recovery_mutate.R`, at a named commit, after #14 merges: every defect noticed, and each test on its "no row turned red" list given a reason in `research/recovery.md` | met: at `fb2d3ca` on 2026-12-01, before the flip, all 694 defects were noticed and 530 of the suite's 547 tests turned red; the 17 that did not are the kinds `research/recovery.md` gives a reason for, two of them tests of the references record #94 added. Before it, at `06c5ff5` on 2026-11-24, after #14 merged, all 537 defects were noticed and 422 of 436 tests turned red; the 14 that did not are the kinds `research/recovery.md`, "Richness and coverage", "Each guard shown red", gives a reason for: how a fit prints (2), the naming scheme (2), DESCRIPTION's tagline, eight tests that the same seed gives the same result, and the comparison with `goccu()` at 23 samples, which is skipped. The run was made twice on the Apple M4 Max for #63, `main`'s serial script as it was at `4d14dbb` and the rows side by side, and the two logs agree row by row. #67's two rows and four tests reached #63's branch after it: at the merge, `38da9ef`, both rows were noticed by id and turned three of the four tests red (`20261125_i63_recovery_mutate_references.txt`); the fourth, that each literature entry of a `.bib` has a row, reads no file under `R/`, and `research/recovery.md` gives that reason. Before it, at `115ab9c` on #14's branch, all 536 defects were noticed and 420 of 436 tests turned red, two of the 16 left with no reason until each got a row (`data-raw/logs/recovery_run/20261123_i14_recovery_mutate_richness.txt`). The per-model logged runs under `data-raw/logs/recovery_run/` are not this row | `data-raw/logs/recovery_run/20261201_i8_recovery_mutate_flip.txt`; `20261124_i63_recovery_mutate_serial.txt`, and the side-by-side run it was compared with, `20261124_i63_recovery_mutate_workers4.txt` (`20261124_i63_recovery_mutate-compare_workers4-serial.txt`) | any change that adds rows: run them by id, and the whole table again before the flip |
| A release tagged, with NEWS describing it | a version tag on `main` and a NEWS section under that version, made by the merge's release bookkeeping; the version number is the owner's | met: `v0.1.0`, tagged on `main` at `3cbc1f0` on 2026-12-01 by the merge of #116, whose release bookkeeping promoted `NEWS.md`'s development section to `# peek 0.1.0`; the version is the owner's (2026-12-01). Zenodo archived the release: concept DOI `10.5281/zenodo.24726219` (`Config/DOI`), and `10.5281/zenodo.24726220` for `v0.1.0` | `DESCRIPTION`, `NEWS.md`, `git tag` | every row above |
| Every dependency public | each package in `Imports` and `Suggests` is on CRAN or in a public repository | met: `chk`, `activity`, `bookdown`, `FSA`, `ggplot2`, `iNEXT`, `knitr`, `overlap`, `readxl`, `rmarkdown`, `testthat`, `unmarked` and `xml2` are on CRAN; `stats` and `utils` ship with R; `knowledge`, suggested since #26 for the electrofishing reader (`pk_records_fdis()` calls it for the species a code could hide), is not on CRAN and is installed from its public GitHub repository through `Remotes:`. Checked against CRAN's package index and `gh repo view` on 2026-12-01, and `readxl`, suggested since #27 for workbooks of PCR results, and `xml2`, suggested since #28 for the Darwin Core reader, on 2026-12-31. The row read "no `Remotes:` field" from 2026-11-23 until then, a week after #26 had added one (`ffc45f5`, 2026-11-24) | `DESCRIPTION`; the check is `available.packages()` on `https://cloud.r-project.org` | re-checked whenever `DESCRIPTION` gains a package |

The dependency row reads `DESCRIPTION`, not `research/dependencies.csv`: the survey measured
candidates, and has no row for `bookdown`, `ggplot2`, `knitr`, `rmarkdown` or `testthat`. A
package that is public but not on CRAN keeps peek off CRAN while it is imported, and does not
keep peek private.

## What becomes public

At the flip the repository turns public whole: its tree, every commit on its branches and pull
requests, the built site's history on `gh-pages`, every issue and pull request with its earlier
revisions, and the Actions logs. Each was read on 2026-11-29, from 23:17 UTC, for names that
must not be published, after #103 scrubbed the tree and `CLAUDE.md`. This file records counts
only: the places they come from are listed in an issue in the private first-user repo, since
everything here turns public too. The first reading, on 2026-11-23 before any scrub, is in this
file's history.

**The owner's remedy** (2026-11-27, #103), which settles #8's decision 2: what is current is
scrubbed and history is rewritten nowhere. The tree and `CLAUDE.md` are cleaned (#103), and the
current text of issues and pull requests is edited (#110); git history, earlier revisions and
earlier titles stay, and the repository is flipped in place, since a fresh repository taking the
name would break GitHub's redirect and every link to this repository's issues and pull requests
from the organisation's other repositories. One exception: the earlier revisions that name the
course or its instructor (#8, #6) are deleted by hand in the web UI (#110); #27's earlier revisions,
which hold a field design its current body states generically, are left (owner, 2026-11-30). From 2026-11-29 `.claude/visibility` read
`pre-public`, and from #8's pull request that prepared the flip `public`, so new text is written as public (`CLAUDE.md`, "Repository Context").

Matching lines, by kind and surface:

| kind | history | commits holding it | tree | `CLAUDE.md` above the marker | `CLAUDE.md` below it | issues and pull requests, current | their earlier revisions | Actions logs |
|---|---|---|---|---|---|---|---|---|
| a private repo's URL | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0 |
| a private repo's `name#N` | 228 | 47 | 0 | 0 | 0 | 34 | 199 | 0 |
| a private repo's bare name (the conventions repo's bare list) | 62 | 14 | 0 | 0 | 4 | 0 | 0 | 0 |
| the first-user repo's name | 708 | 88 | 1 | 0 | 0 | 47 | 291 | 0 |
| a host name | 399 | 99 | 0 | 0 | 0 | 11 | 18 | 0 |
| the course or its instructor | 30 | 14 | 0 | 0 | 0 | 1 | 7 | 0 |
| the owner's login or a home path | 153 | 54 | 4 | 0 | 1 | 4 | 7 | 0 |
| a client or project slug | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| the conventions repo's or the governance repo's name | 698 | 100 | 1 | 0 | 24 | 26 | 113 | 2 |
| the R&D tracking line, kept on purpose | 0 | 0 | 0 | 0 | 0 | 28 | 21 | 0 |

What the counts say:

- **The tree holds 5 lines, each accepted,** and one more the scan found, a line of #103's own
  notes that quoted the owner's words with both repos' names, reworded after it: the comment near the top of `R/recovery-occupancy.R`
  that names the first-user repo, left because it is in occupancy's recovery sources and editing
  it alone costs a logged run (it rides the next change that pays for one, #107); and the 4
  lines of `tests/testthat/test-recovery.R` that test `home_tilde()` on a placeholder home path.
  `CLAUDE.md` above the marker holds none of the kinds counted.
- **`CLAUDE.md` below the marker** holds 29 lines, all the conventions repo's own convention text
  as it is built for a public repository: 24 name the conventions repo, four name another private
  repo (one in an example command, three in prose about that repo's own work), and one shows a
  home path with a placeholder name. They change only where the conventions repo writes them.
- **The current text of issues and pull requests** held 123 matching lines in 34 items: 97 in 27
  items before the two repos' names were counted, and 26 naming them, in 14 items. #110, taken
  into #103's pull request at the owner's word, rewrote them through the API with the tree's rules
  (33 texts), and the same scan's reading of every issue and pull request at 23:45 UTC found no
  line of any kind in current text but the R&D tracking line, which is counted apart and stays.
- **History and earlier revisions keep their names, by the owner's remedy.** 252 commits of 897
  hold one; 15 of them are #103's own, mostly through the lines its scrub removed, which its diffs
  carry; history also counts more than on 2026-11-23 because it now reads merge diffs and more
  forms of the names.
- **The Actions logs hold 2 lines in 309 read,** both a commit subject naming the conventions
  repo that a checkout step printed: the same text as history, gone when the logs are deleted
  (the flip's step 6). None of the 44 commits only `gh-pages` holds has a hit, and no client or
  project slug is anywhere.

### How the review was made

- **When and on what:** 2026-11-29, from 23:17 to 23:33 UTC; #103's branch at `fefe3a2`, and
  origin's refs after `git fetch origin '+refs/pull/*/head:refs/remotes/origin/pr/*'`: 897
  commits, `origin/main` at `6268c04`, no tags; 81 issues and 30 pull requests; 312 Actions
  runs, 309 logs read (two runs were still going, and run 46231071324 has no log on GitHub).
  Five runs came before it that day.
  The first read 64 logs before the API's hourly limit, which other work on the same account had
  spent, refused the rest. The next three, at `ee9211d`, `e1b1397` and `866e5f1`, read 307 each,
  and after each a round of #103's review found a form of a name the patterns missed: the
  first-user repo's name capitalised or inside an identifier (6 tree lines, then reworded), a
  host name inside an identifier (one current comment on #8), a reversed path form of the
  course's name, and a second login's config directory. The fifth, at `1bc01ab`, counted all of
  them and read merge diffs. This one adds the kind for the two repos' names (the owner's word,
  after the pull request opened).
- **The command:** `python3 data-raw/public_scan.py --terms <terms.json> --conventions
  <filter_conventions.sh> --ref HEAD --hits <hits.tsv>`. The private repos are read from GitHub
  (78 in the organisation on the day, peek excluded) and held to the floor list in the conventions repo's
  `skills/_shared/filter_conventions.sh`, at the conventions repo's `4b00ceaf`, less one repository GitHub had made
  public that day, which the floor still listed (an open issue in the conventions repo drops it). The three forms
  are those of the conventions repo's `private_refs.sh`, written again here. The other kinds' patterns are in the
  terms file, which names what it looks for and so is kept with the places, in the private issue;
  the R&D tracking line is a kind there whose `exempts` keeps it out of the private repo's
  `name#N`. A host name inside a CPU string is not counted.
- **What a count is:** lines that match, so one line naming two repos counts once a kind, and a
  line holding two kinds counts in each; "commits holding it" counts commits. A private repo's
  bare name counts only when the conventions repo's `PUBLIC_LEAK_BARE_NAMES` lists it; the names it
  leaves to a reader (`PUBLIC_LEAK_BARE_HUMAN`, ordinary words such as chef and flick) are not
  counted, and the tree names some of them, as the conventions repo's own public text does. The
  conventions repo and the governance repo are named by their role, never by name (owner,
  2026-11-29); since 2026-12-28 the conventions repo's bare name may stand in `planning/` (owner).
  A kind of the terms file counts the conventions repo's name in any form, in the tree outside
  `planning/` from that day; a second counts, in `planning/` too, the organisation's name before
  it, a pull request's or issue's number after it, and a path joined to it by a slash; and a third
  (one kind held both repos until then) counts the governance repo's only where it cannot be the
  English word (after the organisation's name, or before `#`, `'s`, `, the` or `, knowledge`); the
  wide search of a review reads every other use.
  The marker line `CLAUDE.md`'s tooling writes is not counted. A home path is
  counted when written from the home directory's absolute prefix, as the projects folder
  under `~`, or as a second login's config directory under `~`; other `~/` paths are not. Issues and pull requests are read through GitHub's
  GraphQL API: titles, bodies, comments, reviews and their comments are the current text; every
  earlier revision and every earlier title are the earlier revisions. An edit whose text is the
  current text is left out: GitHub lists the newest edit with the current body, so the
  2026-11-23 reading, with one column for both, counted each edited item's current text twice.
  The script stops rather than count a list it could not read whole, and stops on a file in the
  tree it cannot read. Every Actions run's log is asked for, its latest attempt only; a run whose
  log cannot be read is named with `gh`'s error.
- **What it does not read:** the Actions artifacts (2 unexpired on 2026-11-29: the check's
  results with the source tarball, and the site; they hold copies of the tree and of `gh-pages`),
  the tree's binary files (19 at `fefe3a2`: the bundles and images;
  the bundles record the machine a run was made on by its CPU, not a host name), and the author
  and committer of each commit, which name the owner. The totals in "What the counts say" (34
  items, 252 and 15 commits, 44 commits) are read from the hits file and git, not printed by the
  script.
- **Between readings:** `python3 data-raw/public_scan.py --only tree` reads the tree and
  `CLAUDE.md` alone, and `CLAUDE.md` says to run it before a branch is archived.

## The flip

In this order, each step checked against the files at `eac8ed0`, steps 1 to 3 again at `fefe3a2` (#103). Line numbers move: find each
by its text before editing.

1. **Re-run the review at the flip's commit** (`data-raw/public_scan.py`, as above). Go on only
   when #110 is closed and every count of the tree, `CLAUDE.md` above the marker and the current
   text of issues and pull requests is zero, or one the owner has accepted (the 5 tree lines
   above, and the R&D tracking line). History and earlier revisions keep theirs, by the remedy.
2. **The remedy is applied before the flip:** the tree, `CLAUDE.md` and the current text of issues
   and pull requests by #103 and #110. The earlier revisions deleted by hand are every one of #8's
   and #6's that names the course (#27's earlier revisions are left, by the owner's choice of
   2026-11-30); GitHub's API cannot delete a
   revision, so the owner deletes them in the web UI ("edited" menu), and
   `python3 data-raw/public_revisions_list.py --terms <terms.json>` lists those still there and
   exits 0 only when none is (8 on 2026-11-30, all deleted by the owner that day). A body edited after #110 keeps its earlier
   revisions, which the remedy accepts.
3. **`CLAUDE.md`.** Rewrite the text above the marker that states the private condition (the
   opening paragraph, "private until a well-tested release", and the paragraph on the site being
   public while the repo is private), and the rule that says the repository is written as
   public. The course section left `CLAUDE.md` for private session memory (#103). Then run
   `/claude-md-init --public-clean`: it rebuilds the text below the marker, writes
   `.claude/settings.json` and `.gitignore`, and sets `.claude/visibility` (`pre-public` since
   #103) to `public`. The text below the marker is already written as public.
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
   read the Actions logs again, or delete them. Done on 2026-12-01: every merged branch is
   deleted, and the two log lines that print a commit subject naming the conventions repo are
   left, by the owner's choice, as the same text history keeps.
7. **The owner flips it:** `gh repo edit NewGraphEnvironment/peek --visibility public`. Done on
   2026-12-01.
8. **The release and its citation:** the release (the bar's last row); a DOI from Zenodo, whose
   GitHub integration archives a public repository's releases (check it does before relying on
   it); `Config/DOI` in `DESCRIPTION`; `/citation-cff`. On 2026-12-01 the repository had no
   webhook (`gh api repos/NewGraphEnvironment/peek/hooks` returned none; flooded's lists
   Zenodo's), so the owner switches peek on in Zenodo's GitHub settings before the merge: a
   release cut before that is never archived. The owner chose `0.1.0`, cut by
   `/gh-pr-merge <PR> first-release=0.1.0` on #8's release pull request, whose `NEWS.md` section
   summarises the release. Zenodo mints the DOI only once the release exists, so `Config/DOI`
   comes in the pull request after it; `inst/CITATION` reads it, and the citation workflow
   rewrites `CITATION.cff` from `DESCRIPTION` on that push. Done on 2026-12-01: the owner
   switched Zenodo on before #116 merged, #116 cut `v0.1.0`, Zenodo archived it
   (`10.5281/zenodo.24726220`, the version; `10.5281/zenodo.24726219`, the concept, which
   `Config/DOI` carries so a citation resolves to the newest release).
9. **peek's row in the conventions repo's `ecosystem.yml`**, a pull request in the conventions repo, with `showcase` and
   `readme` if wanted. The owner wants both (2026-12-01). The registry's check fails an active
   showcase tool with no `### peek — ` section in the organisation's capabilities file, so that
   section's pull request merges first. With `readme`, peek's README carries the rendered
   Ecosystem table, written by #8's release pull request. The registry's weekly README check
   compares each block with a render from the registry's default branch, so peek's block reads
   stale until the registry row merges, and once it does, each other member's README reads
   stale until that repo renders its table again with peek in it.
   Done: the row reads `readme: true` from 2026-12-01; `showcase` was taken out on 2026-12-02
   to wait on the website (read 2026-12-17, #127).
