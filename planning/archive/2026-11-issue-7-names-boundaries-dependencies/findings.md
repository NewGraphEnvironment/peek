# Findings — Function names, families and boundaries, and a survey of the packages peek could build on (#7)

## Issue context

**If we do it:** every function in #2 and #3 gets a name and a home from one agreed scheme. Each dependency is taken because it was measured against the alternatives, including writing our own. **If we never do:** #2 and #3 start in parallel and each picks its own names, its own idea of a "survey", and whichever model package its author knows.

## Problem

Nothing in peek says how functions are named or grouped, where peek stops and the rest of the ecosystem starts, or how candidate packages are chosen. The first-user repo's issue 48 step 8 checked only four packages (knowledge, ngr, chef and fpr) against what peek might repeat. Two of those are on their way out under the conventions repo's issue 605: ngr is retiring and fpr is going back to fish passage only. #3 also says fits are "wrapped rather than rewritten", which decides the build-or-wrap question before anything has been measured.

## Proposed Solution

### 1. Names and families
- **Prefix and word order.** Our siblings use a short prefix (`fl_`, `lnk_`, `frs_`, `wet_`, `bag_`, `chf_`, `flk_`). Pick peek's (`pk_`?) and one rule for word order.
- **Families** follow the pipeline: read and check, events and effort, histories, fit, simulate, diagnose. Each gets a name stem and a `reference:` section in `_pkgdown.yml`.

### 2. The boundary: one subject (the conventions repo's issue 605, rule 1)
peek turns detection records into what was there and how often it was missed.
- **In:** files on disk. Fetching them belongs to bag; camera images and their metadata belong to flick.
- **Interface:** a single detection-record table that no step downstream can trace back to its source. Camera days, electrofishing passes and PCR replicates all become visits and replicates. Decide whether its schema lives in crate, next to flick's photo-table schema.
- **Out:** tidy tables, and fit objects that carry their diagnostics. Never formatted tables, maps or prose: chef and gq render those, and report assembly is another repo's work.
- **Covariates:** read from link, fresh, wet, flooded, drift and knowledge, with provenance taken from each source.
- Check every tool row in the conventions repo's `ecosystem.yml`, plus the conventions repo's issue 605's planned packages, for anything peek would repeat.

### 3. The dependency survey: use, wrap, or build our own
Explore every option. Take the best tool to build on, and write our own when a fresh start gives better quality. Measure each candidate:
- **Activity, measured, not inferred from the last push.**
  - Commits by people (not bots or org-wide sweeps), releases and tags, and how quickly issues and pull requests get answered.
  - Whether the repo is the package's real home, and not a fork or mirror of one maintained elsewhere.
  - Whether anyone uses it: CRAN or r-universe presence, downloads, and reverse dependencies.
  - Poisson Consulting pushed 26 of its active public repos on the same day (2026-10-13), so the last-push date says nothing about whether a package is maintained.
- **Build quality:** CRAN check results across platforms, whether it has tests and how much they cover, compiled or system dependencies (JAGS, Stan, TMB), and breaking API changes between versions.
- **Licence**, and its fit with ours.
- **For a model:** whether it recovers known values in #3's simulations. That is the deciding test.

Candidates, as a start:
- **Reading:** camtraptor, camtrapR, wildrtrax, rgbif, naturecounts, and Poisson Consulting's bisonpictools (wood bison camera-trap data, with shinybisonpic and runbisonpic).
- **Fitting:** unmarked, ubms, spOccupancy, overlap, activity, iNEXT, and Poisson's model-builder family:
  - embr, jmbr, smbr/smbr2 and tmbr, for fitting in JAGS, Stan and TMB;
  - mcmcr, mcmcderive and universals, for working with posterior samples;
  - term and nlist, for parameter names and numeric lists;
  - extras, newdata and rescale, as helpers.
- **Simulation:** ssdsims, as a worked example of testing by simulation.
- **Argument checks:** chk.
- **Our own:** crate, bag, flick.

Poisson are collaborators. Where a conversation with them would settle a question faster than measuring, the survey says so; the owner decides whether to have it.

**Output:** `research/dependencies.md`, one row per candidate with the measurements and a use, wrap or build recommendation, re-measurable later. The naming and boundary decisions go above CLAUDE.md's marker. Both are settled at this issue's plan gate.

Blocks #2 and #3. Relates to #4, #5, the conventions repo's issue 605, the conventions repo's issue 869, another repo's report assembly, the first-user repo's issue 48

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Boundary walk (2026-11-15)

- 29 `kind: tool` rows in the conventions repo's `ecosystem.yml` at origin/main, plus flick (planned, no repo).
  peek has no row yet (the conventions repo's issue 868).
- One real adjacency: knowledge reads the FDIS export and the Fish Data Submission workbooks into
  site visits with catch, presence, absence and effort (`knw_fdis_species()`, `knw_fiss_visits()`).
  Its subject differs (no model of what was missed) but the reading overlaps #2's planned FDIS
  reader. Whether knowledge keeps catch per pass was not measured; it goes to #2's gate.
- Species-name lookups in the first-user repo (`species_table.R`, rgbif, iNaturalist) fit no family and are
  fetches by the boundary rule. Open, for #2.

## The decision rule, written before any measurement was read (2026-11-15)

**Use** means peek calls it directly and lists it in `Imports`. **Wrap** means peek's own
function is the interface and the package is one backend, in `Suggests`. **Build** means we
write it.

Disqualified from *use* by any one of:

- no public source, or no stated licence, or a licence that bars redistribution or commercial use;
- archived, or the repo measured is a fork or mirror and not the package's home;
- a CRAN check ERROR on any flavor on the day measured;
- no commit by a person in 12 months and no CRAN publication in 24;
- a system library beyond a compiler (JAGS, the Stan toolchain): such a package is never an
  import, so it is wrap at most;
- not on CRAN, unless it is our own: an off-CRAN import needs `Remotes:` and bars peek from
  CRAN later.

Among what survives: on CRAN with clean checks, tests present, and outside issues answered is
*use*. Every fitting package is *wrap* at most, because a peek fit object carries peek's
diagnostics whatever fitted it, and each is provisional until peek#3's recovery test.

*Build* when what peek needs is small enough to hold and test ourselves (a closed-form
likelihood, a reader for a format we already parse), or when every candidate is disqualified.
Its cost is sized by what the first-user repo has already written: `nll_product()` in `goccu_check.R`, the
readers in `wi_bundle_read.R`, the checks in `wi_checks.R`.

## Errors Encountered (continued)

| Error | Resolution |
|-------|------------|
| `$ operator is invalid for atomic vectors` on `desc$message` | `gh::gh(.accept = "application/vnd.github.raw")` returns a raw vector, not a list: `rawToChar()` |

## The survey (2026-11-15)

- 51 candidates (47 packages and four "our own" rows), 30 on CRAN, 45 with a GitHub repo read
  (44 from round 1 on, once overlap's stale copy was dropped from the list).
  One run takes about 3 min 30 s (19:05:30 to 19:08:59 UTC). Two runs gave identical output in
  all 47 columns.
- Hand check of chk, unmarked and camtrapdp against CRAN's DESCRIPTION and the GitHub API:
  version, publication date, licence, compilation, fork flag and release count all agree.
- The 26-repo day reproduces: 26 of poissonconsulting's 110 public, unarchived repos were last
  pushed on 2026-10-13. In universals and smbr that push was a bot's version bump; the person's
  commit was a day earlier, "Standardize CI via reusable workflows", in 13 candidate repos.
- The first sweep rule (same message) missed that, because each repo's message carries its own
  pull request number and tier. Messages are now compared with parentheticals and digits removed.
- The rule's CRAN ERROR clause disqualifies rlang and lme4 on the day (2 of 13 platforms each).
  Too blunt; said so in `research/dependencies.md` and for the conventions repo's issue 869.
- iNEXT: the repo CRAN names (AnneChao/iNEXT) is a fork of JohnsonHsieh/iNEXT.
- the first-user repo's `goccu_check.R` already holds a product-form likelihood that matches
  `unmarked::goccu()` to 1e-10: the build alternative for multi-scale occupancy.

| Error | Resolution |
|-------|------------|
| Every response time read as zero items, with no error | `gh::gh_gql()` takes `variables = list()`, and a GraphQL failure comes back as `$errors` with HTTP 200: check it and stop |
| Coverage empty for every repo, with no error | `get_json()` returned NULL for any non-200, hiding a 503 from `codecov.io`; the API is `api.codecov.io`, and only a 404 now means absent |
| `vegan` showed 0 test files | it keeps tests outside `tests/testthat/`; count `.R` files under `tests/` |

## Code-check round 1 (2026-11-15): 11 findings, all confirmed, all fixed

`review-round1.md`. What they changed in the survey:

- Issues and pull requests opened by bots were counted as outside users' (chk: 18 of 20). Bot
  authors are now left out; chk reads 2 of 2.
- "Packages it installs" counted base and recommended packages. Now left out: chk 3, unmarked 7,
  FSA 63, rlang 0.
- An off-CRAN import was counted as one package. Now followed through the candidate's own
  DESCRIPTION, and an import in neither CRAN nor the candidate list is named (`deps_unresolved`).
- overlap was measured on a GitHub copy four patch versions behind CRAN. The guess is removed
  from the candidate list; `repo_behind_cran` and `cran_names_repo` now measure "is this the home".
- The rule was applied by hand and unevenly (nimbleEcology and mcmcderive fail the maintenance
  clause too). The script now writes `rule_out` for every candidate, and the table script refuses
  a "use" verdict on a candidate with any clause. 24 of 47 measured packages have one.
- A failed read became a zero. `try_read()` now returns a marked object; the commits, issues and
  coverage reads got a `*_read` column then (the DESCRIPTION and file-listing reads in round 2), and
  the others leave their cells empty; the tables print "not read".
- Three stale sentences in `research/dependencies.md` (Codecov errors, "most publish none",
  iNEXT's NEWS) are rewritten from the CSV.

The earlier "two runs identical in 47 columns" was for the script before these fixes. One run of
the fixed script took 5 min 29 s (19:34:03 to 19:39:32 UTC); the CSV has 52 columns.

| Error | Resolution |
|-------|------------|
| Run died after every API read, in `rule_out()`: `values must be length 1` | `paste()` of fields that are all NULL is `character(0)`: `paste(c(...), collapse = " ")` |

## Code-check round 2 (2026-11-15): 6 findings, 5 inside round 1's fixes, all fixed

`review-round2.md`. The shared mechanism: the rule was a block of code inside the measuring
script that could only run after five minutes of API reads, so nothing ever fed it a failed read
or a hand-made row. Fixes:

- The rule is now `data-raw/dependencies_rule.R`, a function of one CSV row, with three outputs
  per clause: fires, untested, passes. The CSV carries `measured_on`, `repo_named`,
  `description_read` and `tree_read` so the rule can tell "not read" from "none".
- `data-raw/dependencies_rule_check.R` recomputes the rule from the CSV (all 47 rows match the
  stored columns) and then, for each of the 23 rows that pass every clause, writes in what each
  of seven failed reads would leave. Flipped out of "clean": repo 22 of 22 expected, DESCRIPTION
  2 of 2, commits 3 of 3, CRAN checks 21 of 21, licence 23 of 23, archived and fork flags 22 of
  22, file listing 0 of 0 (it feeds no clause). No row wrong.
- "Needs Python" fired on R2camtrapdp's optional requirement. Requirements marked optional are
  now left out, and the check lists each one so a person reads the word that is trusted: one row.
  Ruled out: 23 of 47, was 24.
- A "use" verdict now needs every clause tested as well as passed.
- A pull request merged by its own author no longer counts as answered (`mergedBy`).
- A licence name that says non-commercial rules out; a bare `file LICENSE` is untested.
- A repo behind CRAN no longer feeds the maintenance clause.

Run of the final script: 5 min 31 s (20:00:06 to 20:05:37 UTC), 58 columns. An earlier pair of
runs of the round-1 script, 5 minutes apart, was identical in all 52 columns.

### The check was itself checked, and failed first (2026-11-15)

Restoring a defect in a copy of `dependencies_rule.R` and running the check: the first version
missed 4 of 11. Two were masked (a DESCRIPTION read that failed left two clauses untested, and
"not clean" was satisfied by either), and two had no row in today's data to trigger them (a repo
behind CRAN, a non-commercial licence). The check now requires the named clause for each failed
read, and carries 23 known-answer cases edited from one passing row.

Second mutation table, with the stored-column comparison removed so the check stands on its own:
25 defects, one per branch of the rule, **25 caught**; the unmodified rule passes. The 25: repo
unread, no source, unread licence, blank licence, licence "None", non-commercial licence, bare
licence file (dropped, and loosened), unread fork flags, archived, fork ignoring CRAN, fork never
counting, missing CRAN checks, check ERROR, unread commits, unmaintained never firing, recent CRAN
release ignored, repo behind CRAN treated as home, unread dependencies, separate installs never
firing, optional requirements counted, bundled libraries ruling out, unresolved imports unread,
off-CRAN passing, our own ruled out for being off CRAN.

## Code-check round 3 (2026-11-15): 8 findings, 4 inside earlier fixes, all fixed

`review-round3.md`. Its mechanism: every value travels on a channel with fewer states than the
thing it describes, and the only check on that channel was a second copy of it kept by hand. Four
places it still reached, and what closed each:

1. **The check's model of a failed read was a hand copy of the measuring script, and no failure
   path had ever run.** `data-raw/dependencies_fail_check.R` now makes each of the script's ten
   reads fail for real (`DEPENDENCIES_FAIL`) on chk, activity and crate, and compares each row
   written with the model, column by column. All 30 rows as modelled, 2 min 57 s (20:32:00 to
   20:34:57 UTC); output kept as `data-raw/logs/dependencies_measure/20261115_dependencies_fail_check_*`.
   The model (`read_failures`) lives in `dependencies_rule.R`, one copy for both checks.
2. **A not-measured value on a column the model did not name read as a pass.** A repo version that
   was not read no longer makes the repo the package's home (the check had *required* that leak),
   and an import nobody could follow now leaves "what X would bring" untested.
3. **Definitions upstream of the rule were stand-ins.** "Outside" is now GitHub's author
   association, not "no commit in a year" (activity's five outside issues were its owner's). A
   sweep is matched over three days on the pull request's title, among people's commits only
   (universals and mcmcderive had the same year and read differently). The sentence "peek needs
   neither rlang nor lme4" was wrong: chk brings rlang.
4. **All known answers edited one base row.** Now 50, on three kinds of row, with one for every
   word, package and pattern the rule matches; the check stops if a word or package has none.

Also: "optional" drops one item of a requirements field, not the field; `gh_part$commits`
partial-matched `commits_read` and is now `[["commits"]]`; the tables script runs the rule check
first and writes nothing if it fails.

Mutation table, third version: 57 defects restored one at a time in a copy of the rule (each word,
package and pattern alternative dropped; each field unread; each branch passed or blocked), run
without the stored-column comparison: **57 of 57 caught**, unmodified rule passes. The first
version of the check caught 7 of 11, the second 25 of 25 of a list that round 3 showed was too
short.

Measurements after these fixes: 24 of 47 ruled out by a clause (universals joins), 9 with a clause
untested, 22 clean. Run: 5 min 30 s (20:31:16 to 20:36:46 UTC).

## Code-check round 4 (2026-11-15): 4 findings, all fragile, all inside earlier fixes, all fixed

`review-round4.md`. It found no number or verdict wrong in the data, and re-derived three
candidates' reply counts from GitHub with its own code. It tested "57 of 57" as a claim: of 58
mutations it chose, 18 were caught and 24 changed the rule's answer unnoticed. Fixes:

1. **A failed commits read on one repo changed its owner's other repos' counts, toward a pass**
   (the sweep was no longer visible). New column `owner_commits_read`; with it false, commits
   counted as people's leave "unmaintained" untested. The fail check now leaves chk's commits
   unread among four of the owner's repos: universals and mcmcderive go from 0 to 1 commit by a
   person and still read as unmaintained.
2. **`rule_columns()` was checked only against its own output** (out and untested swapped passed).
   The known answers now run through `rule_columns()` as one table, with an `own:` row in the
   middle, and state the expected `needs_named` too.
3. **No known answer sat on a threshold or the requirement grammar.** 68 cases now: 730 and 731
   days, 0 and 1 commit, `;` and `,` splits, optional inside brackets and capitalised, a word
   mid-sentence, inside another word, as a package's name. Words are now whole words in any case
   ("python3" counts, "Pythonic" does not).
4. **The forced reads were a hand list.** The fail check now takes the `try_read()` sites from the
   measuring script's text (12: ten fill a column, two write only to the log) and stops on one it
   does not know; it asserts what the tables print for each; `cells()` checks the status.

Also: the separator is read from the rule file by the tables script, not typed again; an
off-CRAN candidate's own requirements now travel to a candidate that imports it (no candidate
exercises this today: embr states none).

flick: its row named a repo that does not exist, and with fix 1 that failed read marked crate and
bag untested. The tables script refused to write (its gate ran the rule check). flick has no repo
(owner, 2026-11-15: it will exist soon), so the candidate list names none until it does.

**The enumeration that ends the loop.** `data-raw/dependencies_rule_mutate.py` is now committed:
89 defects restored one at a time (every word, package and pattern; the grammar; every branch;
the column-writing function; round 4's 24 survivors), run without the stored-column comparison.
First run 86 of 89, two known answers added, then **89 of 89**; the three things it cannot see
are listed in the script as equivalent. With it: rule check, 7 changes on 22 clean rows, none
wrong, and 68 of 68 known answers; fail check, 12 of 12 reads accounted for from the script's own
text, 30 rows as modelled, 3 min 52 s (21:12:08 to 21:16:00 UTC).

Measurements: 24 of 47 ruled out by a clause, 8 with a clause untested, 22 clean; 59 columns.
