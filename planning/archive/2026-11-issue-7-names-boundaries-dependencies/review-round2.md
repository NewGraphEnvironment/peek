# Code check, round 2: #7 (`ea20cbd...25e26b6`, fixes `ab711d7...25e26b6`)

Reviewer run 2026-11-15, written 19:55 UTC. Nothing in the checkout was edited, staged or run
except this file. Code ran in a detached worktree of `25e26b6` under the session scratchpad,
since removed with `git worktree remove --force`. `data-raw/dependencies_measure.R` was not run;
its functions were evaluated one at a time from the parsed file, on the committed CSV, on
hand-made rows, and (`measure_github()` only) on two small repos. About 70 GitHub API calls in
all. Each finding says how it was checked.

## Checklist read

- `INDEX.txt`: in full.
- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 mechanisms (tables skipped), plus "Percent-encode a URL
  at construction, not at consumption" and "Documentation Staleness". 16 of 38 headings read,
  22 not read.
- `code-check-r.md`: 24 read, 97 not read (index line only). Read: "Read-back shape must match
  write-back shape", "A URL handed to a reader goes through R's 60 s connection timeout",
  "`R CMD build` ships every top-level directory not in `.Rbuildignore`", "`$` on a list
  partial-matches, so a longer sibling key answers for a missing one", "as.POSIXct on a Date
  pins UTC midnight; on a character it uses the machine zone", "as.POSIXct on character infers
  ONE format for the whole vector", "`nzchar(NA)` is TRUE — non-empty checks silently pass NA",
  "`paste()` with a zero-length argument returns length ONE, not zero", "`strsplit()` drops a
  trailing empty field, so a trailing separator vanishes", "Under `R CMD check`, tests run from
  a temp dir against the INSTALLED package", "CSV whitespace: `trim_ws` and `strip.white` do
  not do what the name suggests", "`sort()` and `order()` collate by `LC_COLLATE`, so a
  canonical form is locale-dependent", "`package_version()` errors on a pre-release version
  string", "`tryCatch(warning = )` DISCARDS the value the expression produced", "`match()`
  treats NA as a matchable VALUE, so two unknowns join to each other", "`unlist()` prefixes a
  `split()` group's name, so reassembling by name silently yields all-NA", "`[[` on a named
  ATOMIC vector with an absent key is an error, not `NULL`", "`data.frame()` recycles a scalar
  against a zero-length column", "`\<` and `\>` are word boundaries in R's default regex, not
  escaped `<` and `>`", "Rscript reads a script as it runs, so never edit a script while a run
  of it is in flight", "`bind_rows()` of all-`NULL` is a 0 x 0 tibble, and a typed template
  must take its types from the rows' source", "`c(name = x)` keeps `x`'s own name, so a value
  from a named vector becomes `name.X`", "`tryCatch()` nests its handlers, so a `stop()` in one
  is caught by a later one", "`ifelse()` with an all-NA test returns a logical vector, whatever
  `yes` and `no` are".
- `code-check-shell.md`: none read (the diff holds no shell script), 71 not read.
- `code-check-spatial.md`: none read (nothing spatial in the diff), 94 not read.

## Findings

Six findings. Five are inside round 1's fixes. None changes a use, wrap or build verdict; the
first changes two published counts.

- **[severity: bug]** `data-raw/dependencies_measure.R:23-26, 349-353, 365` and
  `data-raw/dependencies_tables.py:92-105` — the "needs ..." clause fires on a word in the
  requirement text, not on a requirement. R2camtrapdp is ruled out as "needs Python", and the
  CSV's own `system_requirements` cell for it reads `Python (>= 3.8) with the 'frictionless'
  package (optional; only for validate_frictionless())`. Nothing a user must install, so by the
  rule ("something the user installs apart from R packages") the clause should not fire.
  - Walked every row: the clause fires for 9 candidates. The other 8 hold up (camtrapR:
    ExifTool in its own field; occumb and jmbr: rjags or jagsUI in the closure; ubms, flocker,
    bisonpictools, smbr: rstan and StanHeaders in the closure; smbr2: those plus cmdstanr
    unresolved). R2camtrapdp is the one false positive, and "needs Python" is its only clause.
  - What it makes wrong: `research/dependencies.md:20` ("bars 24" is 23), `:52` (9 is 8, and
    R2camtrapdp is listed), `:57` ("24 of 47"), and `:109` (the row's "44; Python | needs
    Python"). Its verdict, "not taken", does not turn on it.
  - The same list misses in the other direction, as a judgement on the disclosed list and not
    a mismatch with it: tmbr imports TMB and nimbleEcology imports nimble, both of which
    compile C++ at run time, the same need the row for smbr calls "Stan toolchain". Their rows
    (`:163`, `:148`) read "nothing more". TMB has no `SystemRequirements` on CRAN and nimble's
    is "GNU make", so no pattern over that text can see either. Both are ruled out by other
    clauses already, so no count moves.
  - Checked by printing the matched text for every row from the CSV, and by `rule_out()` on a
    hand-made row carrying only that `system_requirements` string: `needs Python`.
  - **Inside a round-1 fix?** yes
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `data-raw/dependencies_tables.py:83-85` with
  `data-raw/dependencies_measure.R:354-364` — the assertion that refuses a "use" verdict passes
  when the clauses could not be measured. `rule_out` is empty both when every clause was tested
  and none fired, and when the GitHub read failed and "archived", "a fork or mirror" and
  "unmaintained" were never tested. Did not fire in the committed run (chk, crate and camtrapdp
  were all read); it is about the next run.
  - Checked in the copy: with chk's GitHub columns emptied and `gh_found = FALSE`, as a failed
    repo read writes them, `rule_out()` returns nothing, `dependencies_tables.py` exits 0, and
    the row reads `no repo read | no repo read | no repo read | 3; nothing more | nothing |
    use`. Positive control: with chk's `rule_out` set to `unmaintained` the script exits 1 and
    names it. A failed commits read alone does the same (`commits_read = FALSE`, CRAN release
    from 2020: no clause).
  - The document says a clause that cannot be measured does not fire (`:71`), which is a fair
    rule for a row. For the three candidates marked "use" it means the guard cannot tell
    "passed" from "not tested". crate is covered by accident: off CRAN with no repo read it
    gets "no public source read".
  - **Inside a round-1 fix?** yes
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `data-raw/dependencies_measure.R:347, 358-360` and
  `data-raw/dependencies_tables.py:103, 124` — one failed read is still written as an absence,
  and one absence as a failed read, because the DESCRIPTION and tree reads have no `*_read`
  column. Did not fire in the committed run.
  - A failed DESCRIPTION read for a candidate that is not on CRAN leaves `repo_licence` unset,
    and `rule_out()` writes "no licence stated". Checked on a hand-made row (off CRAN, repo
    read, no `repo_licence`): `no licence stated; not on CRAN`. That is the opposite of the
    script's header at lines 11-12.
  - The table then prints the same cell as "not read", so the two columns of one row disagree.
    Checked in the copy with embr's DESCRIPTION fields emptied: licence `not read`, ruled out
    by `no licence stated; not on CRAN`.
  - The reverse case: a DESCRIPTION that was read and has no `License` field prints "not read"
    in the licence column (`tables.py:124`), where it is a real absence.
  - A failed tree read leaves `has_src` empty, and for a candidate not on CRAN `needs()` then
    prints "nothing more" where "compiled" was not measured (`tables.py:103`).
  - `planning/active/findings.md:140-141` says "each read has a `*_read` column". Of the ten
    reads, three do (commits, response, coverage) and the repo read has `gh_found`; releases,
    tags, tree, DESCRIPTION, r-universe and downloads have none. `description_package` being
    empty is the only trace of a failed DESCRIPTION read, and nothing consults it.
  - **Inside a round-1 fix?** yes
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** `data-raw/dependencies_measure.R:354-364, 392-394, 408-411` — the fix
  for round 1's overlap finding measures whether the repo is the package's home
  (`repo_behind_cran`) and then does not let the rule read it. `rule_out()` still takes
  "unmaintained" and "archived" from whatever repo was measured. The committed data is clean
  only because the stale copy was taken out of the candidate list (`dependencies_candidates.csv`,
  overlap); no row has `repo_behind_cran = TRUE` today.
  - Checked with round 1's overlap row as the fixed script would write it (on CRAN, published
    2024-01-19, repo behind CRAN, 0 commits by people): `rule_out()` returns `unmaintained`,
    while `dependencies_tables.py:128-129` prints "repo is behind CRAN: not its home" in the
    same row. With `archived = TRUE` on the copy: `archived`.
  - So a copy named again in the candidate list, or one CRAN's URL field points at, rules a
    package out on the copy's history, which is the defect round 1 reported, one step over.
  - **Inside a round-1 fix?** yes
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `data-raw/dependencies_measure.R:123, 145` and
  `research/dependencies.md:86-89` — a pull request its own author merged counts as answered.
  The query asks for `mergedAt` and not `mergedBy`, and line 145 adds the merge time as a reply
  whoever merged. The document says the column counts "a reply or a merge from anyone else".
  - Measured: nimbleEcology's "3 of 7; 0.3 d" includes its pull request 32, opened and merged
    the same day by one login, with no comment or review. That login is an "outsider" only
    because nobody committed to the repo in the year. Without it the row is 2 of 7.
  - Checked by asking GitHub for the same newest-50 lists with `mergedBy`, for nimbleEcology,
    iNEXT, universals, chk and checkmate, and reproducing each row's counts from them (iNEXT 1
    of 2, universals 1 of 1, chk 2 of 2, checkmate 11 of 25, nimbleEcology 3 of 7). iNEXT's one merge is by
    someone else. checkmate has three self-merged ones too, but those come from the accepted
    limit (its maintainer's commit has no login).
  - `first_response_days()` on a hand-made node (outsider, no replies, merged an hour later by
    the author): 0.04 days, answered.
  - **Inside a round-1 fix?** no (line 145 predates the fix; the document's sentence was
    rewritten in it)
  - **Rule:** code-check.md "A proxy is not the property"

- **[severity: fragile]** `data-raw/dependencies_measure.R:358-360` and
  `research/dependencies.md:33, 45-46` — the rule's first clause has three parts, "no public
  source, no stated licence, or a licence that bars redistribution or commercial use", and the
  script tests two. Nothing reads what a licence allows, so the third part cannot fire, while
  line 45 says the script applies the clauses and the column "is the rule and not a judgement".
  - Checked: `rule_out()` on a hand-made row with licence `CC BY-NC 4.0` returns nothing.
  - No candidate is wrongly passed today. Every licence in the CSV is MIT, GPL, BSD or Apache
    except msocc ("None.", caught) and eDNAoccupancy (`file LICENSE`). I read that file: it is
    the USGS software notice, which allows use, copying, modification and distribution.
  - **Inside a round-1 fix?** yes
  - **Rule:** code-check.md "A proxy is not the property"

One stale number in the planning notes, which the data now contradicts:
`planning/active/findings.md:103` says "45 with a GitHub repo read". The log and the CSV say 44
since overlap's repo was removed. The round-1 section (line 145) corrects the column count from
that paragraph and not this figure. (**Rule:** code-check.md "Written data outlives the fix".)

## Checked and found sound

- **`rule_out()` against the CSV.** Recomputed for all 47 measured rows from the CSV's own
  columns: every row gives the `rule_out` the CSV holds. Walked each clause over every row:
  - "unmaintained": 7 rows have 0 commits by people with commits read. Five have no CRAN
    release since 2024-11-15 (eDNAoccupancy, msocc, mcmcderive are not on CRAN; nimbleEcology
    2024-06-27; activity 2023-09-27) and fire. iNEXT (2025-07-30) and iNEXT.3D (2025-10-31) do
    not. mcmcderive's 7 non-bot commits are all CI and automation changes that landed across
    the organisation's repos (read from GitHub), so 0 is right for it.
  - "a fork or mirror": `fork` is TRUE for iNEXT and iNEXT.3D only, both with
    `cran_names_repo = TRUE`; `mirror` is FALSE in every row. Fires for none, as disclosed.
  - "CRAN check error": occumb, lme4, rlang, each "ERROR 2"; no other row's checks hold ERROR
    or FAILURE.
  - "not on CRAN": the 14 rows off CRAN that are not ours. None of the 17 off-CRAN names is on
    CRAN under another case (checked against today's package database).
  - "no licence stated": msocc. "no public source read": flick (GitHub answers 404 today).
    "archived": none.
- **`needed_by()` / `measure_deps()`.** Recomputed `deps_installed` for all 30 candidates on
  CRAN from today's package database, and for all 16 off-CRAN candidates with a repo from their
  DESCRIPTION files: every count and every `deps_unresolved` matches the CSV. No package in any
  CRAN closure is outside CRAN's database, so nothing is counted without being followed there.
  The four unresolved names (mcmcdata, timer, chktemplate, cmdstanr) are not on CRAN.
- **Failed reads.** `try_read()` returns a marked object that `is.null()` does not take for
  absent; a host that does not answer gives `failed() == TRUE`. `measure_github()` on a repo
  that 404s returns `gh_found = FALSE` and nothing else; on a repo with no commits in the year
  it returns `commits_read = TRUE` with a 0-row frame. Apart from the two paths in the third
  finding, each empty cell prints as "not read", "no repo read" or "none published" as it
  should: downloads, r-universe, commits, coverage, tests, response and installs were each
  traced.
- **`first_response_days()` and the bot filter.** On hand-made nodes: a `Bot` author, a login
  ending `-bot`, an insider, a deleted author and an item older than 24 months are all left
  out; an outsider with no reply, a reply only from a bot, only from themself, or from a
  deleted account is unanswered. chk's 189 commits in the year split 132 people, 24 sweep, 33
  bot in the CSV; GitHub lists 33 by `github-actions[bot]` and `poisson-fledge-bot[bot]`, and
  three people.
- **`dependencies_tables.py`.** Run twice in the copy: `research/dependencies.md` is
  byte-identical to the committed file both times, so all six tables are the generator's and
  the replacement is idempotent. The block pattern stops at a line opening `<!-- `, so a
  missing end marker fails the "exactly one" check and cannot swallow the next table. The
  document is written once, after every block matched.
- **Prose against the CSV and log**, every number outside the tables: 47 measured; five named
  dependencies with no clause; rlang and lme4 at ERROR on 2 of 13; overlap's January 2024
  release; 110 repos and 26 on 2026-10-13; 13 candidate repos on 2026-10-12; 30 of 44 with a
  coverage figure; 52 columns; every repo public; camtrapdp 0.6.1, 7 of 10, 100%; camtrapR 94
  and ExifTool; unmarked 13 platforms, 7 installed, 3 authors, 5 of 5; nimbleEcology June 2024;
  FSA 36 test files, 9 reverse dependencies, 63 installed; activity September 2023, 0 of 5;
  iNEXT 70,015 downloads, a fork, 2 test files; the family's 5 and 8 members, extras 97.1%;
  smbr2 48 commits and no release, smbr 9 and one release from 2018; ssdsims 68; chk 3
  installed, 97.7%, 31 reverse dependencies, checkmate 1 commit; overlap 0.3.5 against 0.3.9.
  All agree, except the counts in the first finding.
- Not re-checked: `research/boundary.md`, `R/peek-package.R`, `_pkgdown.yml`,
  `tests/testthat/test-names.R` and `CLAUDE.md` were read in the diff and are unchanged since
  round 1 found them sound; the statements read by hand from NEWS files; whether Codecov's
  `updatestamp` dates the coverage figure (checkmate's is 2024-02-09 and the table prints the
  figure without it).

## Checked, not raised

- The log's sweep list prints "poissonconsulting 2026-05-06: 1 candidate repos" and
  "2026-03-07: 2" under a header that says three or more. The threshold counts every repo
  carrying the message, bot commits included, and the list counts only the repos where a
  person's commit was marked. On 2026-05-06 "fledge: Bump version to ..." landed by bot in chk,
  jmbr and newdata and by a person in term; that one commit is the sweep. The classification
  fits the definition; the line reads oddly.
- `row$system_requirements` in `rule_out()` partial-matches `system_requirements_deps` for a
  row that is not on CRAN, so that text is pasted twice into `needs`. The patterns give the
  same answer either way.
