# Code-check round 3 — branch `7-function-names-families-and-boundaries-a` at `ad8860b`

Reviewed `ea20cbd...ad8860b` (whole branch) and `25e26b6...ad8860b` (since round 2), 2026-11-15,
finished about 20:25 UTC. Everything run was run in a detached worktree of `ad8860b` (removed
afterwards) or in temp copies; nothing in the checkout was touched except this file.
`dependencies_measure.R` was not run. Network probes made: `tools::CRAN_package_db()` and
`tools::CRAN_check_results()` once; four GitHub commit searches and two commit listings
(poissonconsulting, public); three GraphQL reads (activity, nimbleEcology, iNEXT).

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (tables skipped). Under
  "Rules that stand alone": "Percent-encode a URL at construction, not at consumption",
  "Documentation Staleness", "An assertion that matches an interpolated value cannot see the
  claim around it". Not read beyond the index line: the other 11 stand-alone rules, the 6
  Security headings, the 4 Spreadsheets and PDFs headings.
- `code-check-r.md`: 14 sections read in full: "`$` on a list partial-matches…",
  "`nzchar(NA)` is TRUE…", "`paste()` with a zero-length argument…", "`strsplit()` drops a
  trailing empty field…", "`data.frame()` recycles a scalar against a zero-length column",
  "`match()` treats NA as a matchable VALUE…", "`ifelse()` with an all-NA test…", "CSV
  whitespace: `trim_ws` and `strip.white`…", "`package_version()` errors on a pre-release
  version string", "`[[` on a named ATOMIC vector…", "`c(name = x)` keeps `x`'s own name…",
  "Under `R CMD check`, tests run from a temp dir…", "`R CMD build` ships every top-level
  directory…", "A URL handed to a reader goes through R's 60 s connection timeout". The other
  107 of its 121 headings: index line only.
- `code-check-shell.md`: none read in full (the diff has no shell); all 71 by index line.
- `code-check-spatial.md`: none read in full (the diff has no spatial code); all 94 by index line.

## Mechanism

**Every value in the survey travels on a channel with fewer states than the thing it describes,
and the only check on the channel is a second copy of it kept by hand.**

Rounds 1 and 2 were all one of two shapes: a read with three outcomes (measured yes, measured
no, not measured) written to a two-valued cell, or a property (an outside user, a person's
commit, the package's home, what must be installed) read from one stand-in with nothing
independent to say when the stand-in fails. Round 2's fix closed the first shape **inside the
rule**: `rule_apply()` now has three outcomes per clause, and the check proves it for seven
failed reads. That part is real, and I could not break it on the seven it names.

What the fix did not change, and where the mechanism now lives:

1. **The check's model of a failed read is a list written beside the script, not the script.**
   `failures` and `must_mark` in `dependencies_rule_check.R:42-88` are a hand transcription of
   what `dependencies_measure.R`'s `try_read()` branches leave. Those are the "two lists that
   happen to agree". Nothing executes the measuring script against a failed read: the committed
   log holds one failure in 51 candidates (flick's 404), and every `*_read` cell in the CSV is
   either `TRUE` (44) or empty (3). So each failure path in the measuring script has run zero
   times, and one of them does something its author did not write (finding 8).
2. **A not-measured value that arrives on a column the list does not name still reads as a
   pass.** Two columns do it: `repo_behind_cran` (finding 4) and `deps_unresolved` (finding 5).
   For the first, the check *asserts* the leak: it requires an on-CRAN row whose DESCRIPTION
   could not be read to stay clean.
3. **The definitions upstream of the rule are stand-ins nobody has compared with the property.**
   "Outside" is "did not commit in 12 months" (finding 1), "sweep" is "same owner, UTC day and
   message stem in three candidate repos" (finding 2), "what peek needs" is the candidate row
   and not what it installs (finding 3). Each is wrong on today's data, in the rows where it is
   quoted.
4. **The check is fed from one base row.** The 23 known answers edit camtrapdp (on CRAN, repo
   read). Arms that need another kind of row are covered only by part 1, which compares the rule
   with columns the same rule wrote (finding 6).

### Every place it reaches: the rule's inputs

One line per column `rule_apply()` reads. (a) success, (b) a failed read, (c) legitimately absent.

| column | written at (`dependencies_measure.R`) | (a) | (b) | (c) | does (b) look like (a) or (c) to the rule? |
|---|---|---|---|---|---|
| `on_cran` | 84-86, 98 | `TRUE` | the CRAN database read is not wrapped: the run stops | `FALSE` | **closed.** No (b) state exists. No candidate name differs from a CRAN name only by case (17 off-CRAN names checked against CRAN today) |
| `gh_found`, `repo_named` | 152-155, 278-281 | `TRUE`, name | `FALSE`, name kept | `FALSE`, name empty | **closed.** "the repo could not be read"; check 22 of 22; mutation caught. For an off-CRAN row (b) also fires "no public source read", which is toward ruled out |
| `role` | candidate list | text | none | none | closed |
| `repo_behind_cran` | 366-368 | `TRUE`/`FALSE` | empty (DESCRIPTION unread) | empty (not on CRAN, no repo) | **open: (b) reads as "not behind", so the repo is its home.** Finding 4 |
| `cran_names_repo` | 365 | `TRUE`/`FALSE` | derived, no read of its own | empty (CRAN names no GitHub repo) | **closed.** Empty is read as "CRAN does not name it", so a fork fires; known answer "a fork, with no word from CRAN" |
| `licence` | 105 | text | none (CRAN database) | never empty on CRAN | closed |
| `repo_licence`, `description_read` | 218-225 | text, `TRUE` | empty, `FALSE` | empty, `TRUE` | **closed.** Untested "licence" against "no licence stated"; check 2 of 2 (crate, bag); my mutation M26 caught |
| `archived`, `fork`, `mirror` | 161-162 | `isTRUE()` of the field | empty with `gh_found` `FALSE` | `FALSE` | **closed.** The rule's `blank()` branch cannot be reached from the script and is tested anyway |
| `cran_checks`, `cran_flavors` | 89-91, 101-102 | `"OK 13"`, 13 | none (the read is not wrapped) | `""`, 0 | **closed.** "CRAN checks" untested. The factor levels match CRAN's today (`OK NOTE WARNING ERROR FAILURE`, no other value in 334,488 rows), and the counts sum to the flavors for all 30 |
| `cran_published` | 100 | date | none | none | closed |
| `commits_read`, `commits_people` | 169-186, 370-376 | `TRUE`, n | `FALSE`, empty | `TRUE`, 0 | **closed in the rule** (untested "unmaintained", check 3 of 3). **Open upstream twice:** the failed read plants a row in the commit table (finding 8), and the count's definition misplaces a sweep (finding 2) |
| `deps_installed` | 311-321 | n | empty (off CRAN, DESCRIPTION unread) | 0 | **closed** for that read; check 2 of 2 |
| `deps_unresolved` | 319-322 | empty | **a name: an import whose requirements were never read** | empty | **open: the clause is tested as if they had been read.** Finding 5 |
| `system_requirements` | 107 | text | none | empty | closed |
| `repo_system_requirements` | 226 | text | empty | empty | closed only through `deps_installed`, which the same block leaves empty off CRAN. Nothing tests that the rule reads this column at all (M13a, finding 6) |
| `system_requirements_deps` | 317-327 | entries | a needed package that is not on CRAN gets no entry (`match()` gives `NA`, dropped at 318) | empty | **open, not reached today.** No off-CRAN candidate that another imports states a requirement, and no on-CRAN candidate has a deep dependency outside CRAN (both checked) |

### Every place it reaches: what `dependencies_tables.py` prints for an empty cell

| cell | empty CSV cell prints | verdict |
|---|---|---|
| CRAN version, date | cannot be empty when `on_cran` is `TRUE` | closed |
| CRAN checks | **nothing** after the semicolon (a package with no check rows) | open, cosmetic: the "ruled out" cell beside it says "untested: CRAN checks" |
| downloads; reverse dependencies | "not read" for both, though the reverse-dependency count was read | closed |
| r-universe | "not read"; `FALSE` prints "not on r-universe", which is measured only in the repo owner's universe (`measure.R:255-257`) | open, cosmetic, no clause |
| licence | off CRAN: "none stated" if the DESCRIPTION was read, else "not read" | closed |
| commits | "not read"; "repo is behind CRAN" when known; **an unknown `repo_behind_cran` prints the counts as the home's** | open with finding 4 |
| test files; coverage | "not read; …"; `0` prints as 0 | closed |
| outside items | "not read"; 0 prints "none opened" | closed as a cell; the number is finding 1 |
| packages installed; needs | "not read"; "compiled: not read" when neither CRAN nor the tree says | closed |
| ruled out of use by | "nothing" plus any "untested:" | closed, given current columns |
| the "use" guard (`tables.py:84`) | reads the stored `rule_out` and `rule_untested` | **closed at `ad8860b`** (part 1 of the check: 47 of 47 rows equal the recomputed rule; re-running `tables.py` leaves `dependencies.md` byte-identical). It holds only while someone runs the check before the tables: nothing makes `tables.py` refuse a CSV whose rule columns are older than the rule file |

### Checked and sound

- The seven stems agree in `pk_families` (`R/peek-package.R:11`), `_pkgdown.yml` (seven sections,
  same order), the CLAUDE.md table and `test-names.R`: `records, events, effort, history, fit,
  sim, diag`. `devtools::test()`: 3 tests, 0 failed, 0 errors. `pkgdown::check_pkgdown()` on
  pkgdown 2.2.0: no problems, and `build_reference_index()` builds with all seven sections empty.
- Prose numbers that hold against the CSV and the log: 23 of 47; the three "use" rows clean with
  nothing untested; 30 of 44 publish coverage; all 44 repos public; 26 of 110 on 2026-10-13 and
  13 candidate repos on 2026-10-12; rlang and lme4 ERROR 2 of 13; unmarked 7 installs, 3 authors,
  5 of 5; FSA 36 test files, 9, 63; chk 3, 97.7%, 31; iNEXT 70,015 and 2 test files; smbr2 48 and
  no release, smbr 9 and one release from 2018; overlap January 2024; nimbleEcology June 2024;
  activity September 2023; the six helpers on CRAN out of eight ("mostly").
- `description_package` equals the candidate's name in all 44 repos read, so no row was measured
  on another package's repo. Nothing asserts it.
- rjags, jagsUI, rstan and StanHeaders each state a requirement on CRAN today, so each appears
  in the entries the "needs" clause searches.

## Findings

- **[bug]** `data-raw/dependencies_measure.R:131-135, 185`; `research/dependencies.md:205-206`,
  table rows at `:163` and `:158` — an "outside" item is one opened by anyone with no commit in
  the last 12 months, so in a repo with no commits the owner is an outsider. All five of
  activity's "outside issues" (#19 to #23) were opened by MarcusRowcliffe, whom GitHub reports
  as `OWNER` of `MarcusRowcliffe/activity`: notes to himself, none from a user. The write-up
  gives "none of 5 outside issues answered" as a reason activity is unmaintained. nimbleEcology's
  "2 of 7" is the same: five of the seven are by people GitHub marks `CONTRIBUTOR` (four by one
  of them, one a pull request its author merged). The set of insiders is empty exactly when
  `commits_people` is 0, which is every candidate the maintenance clause is about, so the number
  is least true where it is quoted. It feeds no clause; it feeds the table and that sentence.
  GraphQL returns `authorAssociation` on each issue and pull request, which is the property.
  - **Inside an earlier fix?** no (the same function as round 1's bot fix and round 2's
    self-merge fix; neither touched who counts as an insider)
  - **Rule:** code-check.md "A proxy is not the property"

- **[bug]** `data-raw/dependencies_measure.R:335-338`; `research/dependencies.csv` row
  `universals`; `research/dependencies.md:176, 287-288` — the sweep key is owner, UTC day and
  message stem, and the stem of a merge commit carries its branch name. universals and
  mcmcderive have the same year: seven commits by one person, all organisation-wide
  housekeeping (CODEOWNERS, three CI changes, a formatter, version-bump automation), and five
  bot bumps. mcmcderive reads 0 commits by people and is ruled out as unmaintained. universals
  reads 1, because its `Merge pull request #12 from poissonconsulting/codeowners-joethorley`
  landed on 2026-06-05, a day after the same merge in chk, mcmcderive, mcmcr, nlist and term,
  and the seven candidate repos merged that day used the branch `add-codeowners`. universals was
  last on CRAN on 2022-09-22, so that one commit is all that keeps "unmaintained" from firing:
  with it classed as the sweep it is, the clause table reads unmaintained 6 and any clause 24 of
  47. No verdict changes (universals is "not taken now"). The stated limit, "a sweep that touched
  fewer than three of them is counted as ordinary work", does not cover it: this one touched 16.
  Second face of the same key, opposite direction: the three-repo threshold counts bot commits
  (`n_repos` is taken over every commit, `sweep` only excludes bots afterwards), so a person's
  commit is classed a sweep when bots made the matching commit elsewhere. The log shows it:
  `:61` and `:65` list days with 2 and 1 candidate repos under a header that says `>= 3`
  (`:58`); on 2026-05-06 the one repo is term, a `fledge: Bump version` by a user account
  beside three bot bumps in chk, jmbr and newdata. No count near zero is affected today.
  - **Inside an earlier fix?** no
  - **Rule:** code-check.md "A proxy is not the property"

- **[bug]** `research/dependencies.md:76-78` — "peek needs neither, so nothing turns on it
  here" is contradicted by the survey's own dependency data. chk, the one argument-check
  package peek takes into `Imports`, installs three packages (`deps_installed` 3): lifecycle,
  rlang and cli. So peek installs rlang on every machine. As CRAN reported during this review,
  all three carried an ERROR on at least one platform (rlang 2 of 13, cli 2, lifecycle 1);
  camtrapdp and iNEXT also bring rlang, and spOccupancy, the second fitting backend, brings
  lme4. The clause judges the candidate's own row and never what it installs, which is the
  reason to say the clause is too blunt, not a reason nothing turns on it.
  - **Inside an earlier fix?** no
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `data-raw/dependencies_rule.R:44`; `data-raw/dependencies_rule_check.R:80` —
  `home <- found && !yes(row$repo_behind_cran)` reads an empty `repo_behind_cran` as "not
  behind". The cell is empty when the repo's DESCRIPTION could not be read, so a failed read
  makes the repo the package's home and the maintenance clause is then decided from its
  commits. Fed to the rule: universals with the DESCRIPTION unread stays `out=[] untested=[]`;
  activity with the DESCRIPTION unread still fires "unmaintained" from a repo not shown to be
  its home; with `repo_behind_cran = TRUE` the same row gives `untested=[unmaintained]`. This
  is round 1's stale-copy finding returning whenever one read fails. The check does not miss
  it, it requires it: `must_mark` for "the DESCRIPTION read" names a clause only for off-CRAN
  rows, so universals (on CRAN, release older than 24 months, clause live) is among the 21
  that must stay clean.
  - **Inside an earlier fix?** yes (round 1's `repo_behind_cran`, round 2's rule reading it,
    and round 2's check)
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "Zero-length,
    empty, and unset are three different things"

- **[fragile]** `data-raw/dependencies_rule.R:94-100`; `data-raw/dependencies_measure.R:292-293,
  317-318` — an import in neither CRAN nor the candidate list is, by the script's own comment,
  one where "what it brings is unknown", and the rule tests the separate-install clause as if it
  were known: it only matches the import's *name* against four patterns. crate's row with
  `deps_unresolved = "somepkg"` gives `out=[] untested=[]`, so the "use" guard would pass an
  import whose requirements nobody read. Six rows carry unresolved imports today (bisonpictools,
  embr, jmbr, smbr, smbr2, tmbr); all are ruled out by "not on CRAN", so no verdict rests on it.
  It matters for the rows that clause exempts: our own, which is where the next unresolved
  import will appear. The same gap one step in: `measure_deps()` takes requirements from CRAN's
  database only, so an off-CRAN candidate followed through its DESCRIPTION contributes its
  imports and not its own `SystemRequirements` to whoever imports it. Not reached today.
  - **Inside an earlier fix?** yes (round 1's `deps_unresolved`, round 2's three-outcome rule)
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[fragile]** `data-raw/dependencies_rule_check.R:116-156`; `planning/active/findings.md:187-194`
  — the check passes with defects in the rule that the mutation table does not list. Each row
  below is one edit to a copy of `dependencies_rule.R`, asserted to have taken, run against the
  committed CSV. "Part 1 off" is how the 25-of-25 table was run.

  | defect restored | with part 1 | part 1 off |
  |---|---|---|
  | on CRAN, old release, no repo named: "unmaintained" no longer marked untested (`if (old_cran && found)`) | caught, only as "differs from the stored column: overlap" | **passes** |
  | the repo's own `SystemRequirements` never read (`repo_system_requirements` dropped) | **passes** | **passes** |
  | a check `FAILURE` no longer counts | **passes** | **passes** |
  | `non-?commercial` dropped from the licence pattern | **passes** | **passes** |
  | `ACM` and `no redistribution` dropped | **passes** | **passes** |
  | ExifTool dropped from the separate installs | caught, only by the stored column (camtrapR) | **passes** |
  | Stan matched by `cmdstanr` alone | caught, only by the stored column (4 rows) | **passes** |
  | JAGS matched by the word alone, not by `rjags` or `jagsUI` | **passes** | **passes** |

  The first row is the arm the write-up calls "the case of an untested clause that matters"
  (overlap); its only witness is a comparison of the rule with its own stored output. The second
  is the only arm that reads an off-CRAN candidate's own requirements, which is the arm crate's
  "use" verdict rests on. The cause is one base row: all 23 known answers edit camtrapdp, so no
  case has an on-CRAN row with no repo, or an off-CRAN row with a requirement of its own, and
  the JAGS case ("rjags (JAGS 4.x.y)") cannot tell a match on the package name from a match on
  its requirement text. "25 defects, one per branch of the rule, 25 caught" is true of the 25
  and not of the rule's branches.
  - **Inside an earlier fix?** yes (round 2's check)
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md
    "Restore the bug and prove the guard fires"

- **[fragile]** `data-raw/dependencies_rule.R:29` — the fix for R2camtrapdp drops every entry
  that contains the word "optional", and an entry is a whole `SystemRequirements` field. A
  required install beside an optional one in the same field is dropped with it:
  `"JAGS (>= 4), pandoc (optional, for vignettes)"` gives `out=[] untested=[]`, and so does a
  brought `"rstan (GNU make, pandoc (optional))"`, which also loses the package name the clause
  matches on. No row is wrong today: the only entries dropped are stringi's ICU4C (in 21 rows),
  igraph's two optional libraries (1 row) and R2camtrapdp's Python. Part 3 of the check prints
  an entry that names a separate install and says "optional", for a person to read; it stops
  nothing.
  - **Inside an earlier fix?** yes (round 2's "optional" fix)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[fragile]** `data-raw/dependencies_measure.R:284` (with `:169`) — when the commits read
  fails, `measure_github()` returns `commits_read = FALSE` and no `commits` element, and
  `gh_part$commits` then partial-matches `commits_read`. So `commit_all[[pkg]]` becomes `FALSE`,
  the `gh_part$commits <- NULL` on line 286 removes nothing, and `do.call(rbind, commit_all)`
  turns the `FALSE` into a commit row: repo `"FALSE"`, owner `"FALSE"`, not a bot (reproduced
  with a two-element list). No candidate's count changes, because no repo is named `"FALSE"`,
  and if every commits read failed the run would stop at line 335. It is the one failure path
  in the script I could show doing something other than what is written, and it has never run:
  all 44 commit reads in the log succeeded. `gh_part[["commits"]]` is exact.
  - **Inside an earlier fix?** yes (round 1 added `commits_read`, which is the sibling name
    that answers)
  - **Rule:** code-check-r.md "`$` on a list partial-matches, so a longer sibling key answers
    for a missing one"
