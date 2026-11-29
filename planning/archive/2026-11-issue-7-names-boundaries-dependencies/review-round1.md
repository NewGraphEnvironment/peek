# Code check, round 1: #7 (`ea20cbd...ab711d7`)

Reviewer run 2026-11-15, about 19:18 to 19:30 UTC. Nothing in the checkout was edited or run;
code ran in a detached worktree of `ab711d7`, since removed. `dependencies_measure.R` was not
re-run. Each finding says how it was checked.

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 mechanisms (tables skipped), plus "Percent-encode a URL at
  construction, not at consumption", "Documentation Staleness" and the opening of "An assertion
  that matches an interpolated value cannot see the claim around it". 17 of 38 headings read,
  21 not read.
- `code-check-r.md`: "A URL handed to a reader goes through R's 60 s connection timeout",
  "`$` on a list partial-matches, so a longer sibling key answers for a missing one",
  "as.POSIXct on character infers ONE format for the whole vector", "CSV whitespace: `trim_ws`
  and `strip.white` do not do what the name suggests", "`ifelse()` with an all-NA test returns a
  logical vector, whatever `yes` and `no` are", "`nzchar(NA)` is TRUE — non-empty checks silently
  pass NA", "`paste()` with a zero-length argument returns length ONE, not zero", "`match()`
  treats NA as a matchable VALUE, so two unknowns join to each other", "`data.frame()` recycles a
  scalar against a zero-length column". 9 read, 112 not read (index line only).
- `code-check-shell.md`: none read (the diff holds no shell script), 71 not read.
- `code-check-spatial.md`: none read (nothing spatial in the diff), 94 not read.

## Findings

- **[severity: bug]** `data-raw/dependencies_measure.R:121-125, 131-135` — issues and pull
  requests opened by bots are counted as "outside" items. The GraphQL query asks for the item
  author's `login` only, and `first_response_days()` drops an author only when the login is in
  `insiders`, which is built from non-bot commits, so a bot is never an insider. The `Bot` test
  is applied to repliers, not to the item's author.
  - Checked by asking GitHub for the same newest-50 lists with `__typename` on the author. chk:
    15 pull requests by `github-actions` and 3 by `poisson-fledge-bot`, plus 2 people, is exactly
    the CSV's `outside_items = 20`. jmbr: 36 bot items of 38. newdata: 23 of 24. rgbif: 43 of 58.
    ssdsims: all 9 are `github-actions` pull requests.
  - What it makes wrong: the "outside issues and pull requests answered" column for every repo
    with automation, the definition at `research/dependencies.md:61-63` ("opened by someone who
    did not commit"), and `research/dependencies.md:212-213`, where "6 of 20 outside issues and
    pull requests were answered" is called chk's weakest number. chk is one of the two
    dependencies taken, and 18 of those 20 are its own bots' pull requests. ssdsims' "0 of 9" is
    nine unmerged bot pull requests.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** `data-raw/dependencies_measure.R:103-104` — `deps_recursive`, printed as
  "packages it installs", counts base packages, which ship with R and are never installed.
  `tools::package_dependencies()` returns `methods`, `utils`, `stats`, `tools` and the rest as
  listed, and nothing removes them (recommended packages such as Matrix and MASS are counted
  too).
  - Recomputed from CRAN's database today: chk 6, of which 3 are base (methods, tools, utils);
    rlang 1, which is `utils`, so it installs nothing; checkmate 2, one base; unmarked 18, of
    which 8 are base and 3 recommended; FSA 80, 9 base; vegan 14, 7 base and 6 recommended.
  - Prose that carries the numbers: `research/dependencies.md:64-65` (the definition), `:144-145`
    ("18 packages installed"), `:159-160` (FSA "installs 80 packages"), `:211` (chk "installs 6
    packages"), and every table's eighth column. The ordering between candidates mostly
    survives; the figures do not.
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: bug]** `data-raw/dependencies_measure.R:99-105` — for a candidate not on CRAN, an
  import that is itself not on CRAN is counted as one package and nothing it brings is followed,
  because `package_dependencies()` returns nothing for a name CRAN's database does not hold. The
  same gap empties `system_requirements_deps`, so "needs" is wrong as well.
  - Checked against the repos' DESCRIPTION files: jmbr imports embr, and the CSV gives jmbr 34
    packages and embr 71. smbr2 imports `smbr` and `cmdstanr` (neither on CRAN); the table says
    "42; none" where smbr itself reads "76; Stan toolchain". tmbr imports embr and reads 49.
  - `research/dependencies.md:64-66` says the column is "every package its imports bring" and
    that needs includes "what an import brings"; `:178` says "jmbr and smbr need JAGS and the
    Stan toolchain", which leaves out smbr2. No verdict turns on it (all are "not taken now"),
    but 7 of the 13 model-builder rows and every other off-CRAN row are a floor, unlabelled.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: bug]** `research/dependencies.md:233-234` — "Codecov answers with a server error
  for a repo it does not know, so 'not published' and 'could not be read' look alike for 9
  candidates; the log lists them." The log lists none (its only failed reads are MuMIn and
  flick), and the CSV has 15 candidates with a repo read and no coverage, not 9. Probed today:
  `api.codecov.io` answers 200 with no totals for a repo it holds no coverage for
  (eDNAoccupancy, unmarked, lme4, crate) and 404 for an unknown owner. The sentence describes
  the earlier `codecov.io` 503 that `planning/active/findings.md` records as fixed.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "The probe is broken before the world is"

- **[severity: bug]** `research/dependencies.md:67-68` — "most publish none" is the reverse of
  the CSV: 30 of the 45 candidates with a repo read have a `coverage_pct`, and 15 do not.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: bug]** `research/dependencies.md:235-236` and
  `data-raw/dependencies_measure.R:226` — "iNEXT has no NEWS file in the repo CRAN names"
  contradicts the CSV (`has_news` is TRUE for iNEXT) and the repo (`AnneChao/iNEXT` has `NEWS`
  at its root). Separately, the `has_news` pattern `^NEWS(\.md)?$` sees only the root, so the
  column is FALSE for three packages that ship one: lme4 (`inst/NEWS.Rd`), Hmsc
  (`inst/NEWS.md`) and nimbleEcology (`inst/NEWS`). That is 3 of the column's 6 FALSE values.
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** `data-raw/dependencies_candidates.csv:23` (overlap) and
  `planning/active/task_plan.md:97` — overlap's activity and tests were measured on
  `mikemeredith/overlap`, which the CSV itself shows is not where the CRAN release comes from:
  `repo_version` 0.3.5 and `last_push` 2022-11-22, against CRAN 0.3.9 published 2024-01-19 under
  a different maintainer, with no URL or BugReports on CRAN. `research/dependencies.md:164-166`
  gives "no commit by a person in the year" as half of overlap's disqualification, and the table
  gives it 0 test files; both are facts about the old copy. The CRAN-date half of the clause
  holds on its own, but the clause needs both. The plan ticks "whether DESCRIPTION's URL and
  BugReports name this repo" as measured; the script has no such check and the CSV no such
  column, and comparing `repo_version` with `cran_version` would have caught this row.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `data-raw/dependencies_measure.R:163, 184, 198-199, 213, 233` and
  `data-raw/dependencies_tables.py:107, 117-120` — a failed read becomes a zero or an absence in
  the CSV and the tables, with only a log line to say so, against the script's own comment at
  line 25. None fired in the committed run (the log shows no such line), so this is about the
  next run.
  - A failed commits read becomes `list()`, so `commits_people` is 0, which is the input to the
    "no commit by a person in 12 months" clause.
  - A failed tree read gives `test_files = 0`, `has_src = FALSE`, `has_news = FALSE`;
    `tree$truncated` is not read either.
  - A failed GraphQL read gives `outside_items = 0`, which the tables print as "none opened":
    `response_read` is written to the CSV and never consulted by `dependencies_tables.py`.
  - A failed r-universe read gives `r_universe = FALSE`, printed "not on r-universe".
  - `releases` is fetched without `.limit = Inf`, so it stops at 100.
  - Visible today in flick's row (`research/dependencies.md:224`): nothing was read, and the
    row says "not on r-universe" (never asked) and needs "none".
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things" ; code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `research/dependencies.md:20` and the verdict column — the rule is
  applied to some candidates and not to others with the same measurements. nimbleEcology has 0
  commits by people and was last published on CRAN on 2024-06-27, more than 24 months before
  2026-11-15, so it fails the maintenance clause exactly as overlap and activity do, and reads
  "not taken" where they read "disqualified". mcmcderive (0 commits by people, never on CRAN)
  fails it too. Fourteen candidates that are not ours are off CRAN, which the last clause
  disqualifies from use, and two of them (eDNAoccupancy, msocc) carry the word. So "Three
  candidates were disqualified by the rule below and two more only for use as written" counts
  the word, not the rule. No use or wrap verdict changes.
  - **Rule:** none

- **[severity: fragile]** `data-raw/dependencies_measure.R:169, 192, 280-283` — a commit whose
  email maps to no GitHub account has `login` NA. It counts in `commits_people`, is dropped
  from `commit_authors`, and its author is missing from `insiders`, so that person's own issues
  count as outside items. checkmate's row shows it: "1 (0)", one commit by nobody
  (`research/dependencies.md:207`), and its "11 of 25" may include its maintainer's own items.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** `data-raw/dependencies_measure.R:59-60` — `tools::CRAN_package_db()`
  and `tools::CRAN_check_results()` read through `readRDS(gzcon(url(...)))` (R 4.5.2,
  `tools:::read_CRAN_object`), which stops at R's 60 s `timeout`. On a slow link the run stops
  before measuring anything. It fails loudly, so nothing wrong is written.
  - **Rule:** code-check-r.md "A URL handed to a reader goes through R's 60 s connection timeout"

## Checked and found sound

- `R/peek-package.R`, `tests/testthat/test-names.R`, `_pkgdown.yml`: `devtools::test()` gives
  FAIL 0, PASS 5; `pkgdown::check_pkgdown()` is clean and `build_reference_index()` writes with
  all seven empty sections (pkgdown 2.2.0). No CI run exists for the branch yet.
- `python3 data-raw/dependencies_tables.py` reproduces all 51 table rows in
  `research/dependencies.md` exactly. The CSV has 51 rows and 47 columns, 30 on CRAN, 45 with a
  repo read, every visibility `public`, no repo measured twice.
- `research/boundary.md`: 29 `kind: tool` rows in the conventions repo's `ecosystem.yml` today, every status
  matches, all 20 export counts match each tool's `NAMESPACE`, every function named exists, and
  the first-user repo's `main` is at `9f3efd3` with every script named present. The function-to-family map
  was not checked function by function.
- The other counts in `research/dependencies.md` (3 + 2 disqualified verdicts, 13 in the
  model-builder family, 26 of 110 repos on 2026-10-13, 13 candidate repos on 2026-10-12, the
  rlang and lme4 ERROR counts, each number quoted in the paragraphs under the tables) agree with
  the CSV and the log.
- Not checked: the statements read by hand from NEWS files, "two runs gave the same 47 columns",
  and whether Codecov's `updatestamp` dates the coverage figure (for a repo with no coverage it
  is the time of the last query, so it may not).
