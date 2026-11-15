# Code-check round 4 — branch `7-function-names-families-and-boundaries-a` at `85233b8`

Reviewed `ea20cbd...85233b8` (whole branch) and `ad8860b...85233b8` (since round 3), 2026-11-15,
20:39 to 21:02 UTC. Everything run was run in a detached worktree of `85233b8` under a temp
directory (removed afterwards) or in temp copies of its files; nothing in the checkout was touched
except this file. Network reads made: `data-raw/dependencies_measure.R` three times, each on three
candidates into a temp directory (of the six allowed); `tools::CRAN_package_db()` once; two commit
listings and three GraphQL reads on public repos. `data-raw/dependencies_fail_check.R` was not run.

## Checklist read

- `code-check-python.md`: in full (8 of 8 headings).
- `code-check.md`: the prose of all 14 headings under `## Mechanisms` (table rows skipped). Under
  "Rules that stand alone", in full: "Documentation Staleness", "An ordered dispatch makes severity
  ordering load-bearing, and nothing enforces it", "A preview flag is only safe if it previews";
  the first 40 lines of "An assertion that matches an interpolated value cannot see the claim
  around it". Index line only: the other 10 stand-alone rules, the 6 Security headings, the 4
  Spreadsheets and PDFs headings.
- `code-check-r.md`: read in full: "`tryCatch()` nests its handlers…", "`system2(stdout = TRUE)`
  warns on a non-zero exit…", "`nzchar(NA)` is TRUE…", "`ifelse()` with an all-NA test…",
  "as.POSIXct on character infers ONE format…", "`c(name = x)` keeps `x`'s own name…", "`sub()`
  takes one replacement…", "A URL handed to a reader goes through R's 60 s connection timeout".
  Read the opening 10 to 30 lines (the rule and its first example), not to the end: "`strsplit()` drops
  a trailing empty field…", "`paste()` with a zero-length argument…", "`as.integer("NaN")` is
  `0`…", "`match()` treats NA as a matchable VALUE…", "CSV whitespace: `trim_ws` and
  `strip.white`…", "`data.frame()` recycles a scalar against a zero-length column", "`$` on a list
  partial-matches…", "`package_version()` errors on a pre-release version string", "`unlist()`
  prefixes a `split()` group's name…". The other 104 of its 121 headings: index line only.
- `code-check-shell.md`: none read in full (the diff has no shell); all 71 by index line.
- `code-check-spatial.md`: none read in full (the diff has no spatial code); all 94 by index line.

## Mechanism

Round 3's sentence still describes what is left: **a value travels on a channel with fewer states
than the thing it describes, and the only check on that channel is a second copy of it.** What
changed is where. Inside one row, and inside `rule_apply()`, I could not find it any more. It now
sits in three places the two checks do not look: between rows (one row's number depends on other
rows' reads), in the function that writes the rule's answer into the CSV (checked only against
itself), and in the rule's constants and grammar (no known answer sits at a boundary).

### Round 3's four places

1. **The check's model of a failed read was a hand copy, and no failure path had run: closed for
   what it names, with two edges open.** `read_failures` is one list in
   `data-raw/dependencies_rule.R:167-188`, used by both checks, and the committed output
   (`data-raw/logs/dependencies_measure/20261115_dependencies_fail_check_three-candidates.txt`)
   shows ten reads forced and 30 rows as modelled. In two forced runs of my own (one repo's
   commits, one repo's DESCRIPTION) the row whose read failed came out as the model says. A
   recording wrapper around the row shows the rule reads
   22 columns over every candidate and every modelled failure, and `rule_inputs` is those 22: none
   read and not listed, none listed and not read. The edges: the model is per row, and one
   failure crosses rows without a mark (finding 1); and the list of reads is kept by hand
   (finding 4).
2. **A not-measured value on an unmodelled column read as a pass (`repo_behind_cran`,
   `deps_unresolved`): closed.** `home` now needs `no(row$repo_behind_cran)`; restoring the old
   reading (`no <- function(x) !yes(x)`) is caught by the known answer "repo version unread", and
   the committed fail-check output shows activity with the DESCRIPTION unread as
   `untested: unmaintained`. An unfollowed import leaves "what X would bring" untested, and a real
   failure produces it: with `DEPENDENCIES_FAIL='^DESCRIPTION of poissonconsulting/embr'` on jmbr,
   embr and universals, jmbr's `deps_unresolved` became `embr || timer` and its row read
   `untested: what embr, timer would bring`. So the import path is safe across rows. Still in the
   code and not reached today: an off-CRAN candidate's own `SystemRequirements` does not travel to
   a candidate that imports it (`dependencies_measure.R:346` reads CRAN's database only; no
   off-CRAN row states a requirement today, 0 of 17), and the on-CRAN branch of `needed_by()`
   returns `unresolved = character(0)` whatever its deep dependencies are (none of the 30 on-CRAN
   candidates has one outside CRAN, checked against CRAN's database during this review).
3. **Upstream definitions were stand-ins ("outside", "sweep"): closed for the two named.**
   "Outside": I re-derived three repos from GitHub with separate code (author association `NONE`,
   `FIRST_TIMER` or `FIRST_TIME_CONTRIBUTOR`, 24 months, bots out, first reply by someone else or a
   merge by someone else) and got the CSV's numbers: camtrapdp 5 of 8, median 0.2 d; unmarked 4 of
   4, 0.9 d; chk 1 of 1, 0.1 d. "Sweep": the year's commits of universals and mcmcderive, read
   directly, are the same seven housekeeping commits by one person and five bot bumps, and both
   rows now read 0 by people, 7 sweep. What remains is that a sweep is relative to the repos whose
   commits were read, which is finding 1.
4. **All known answers edited one base row: closed for words, packages and the branches the cases
   name; open for boundaries, grammar and the column writer.** There are 50 cases on three bases
   (41 on camtrapdp, 2 on overlap, 7 on crate), and both positive controls I restored from the
   author's own list were caught. Of 58 further mutations, 18 were caught and 40 survive with part
   1 removed; 24 of the 40 change the rule's answer (findings 2 and 3).

### Every other place it reaches at `85233b8`

| place | the two copies, or the missing state | reached today? |
|---|---|---|
| `commits_people`, `commits_sweep` (`dependencies_measure.R:373-386`) | a commit is a sweep only if it is seen in three of the owner's repos **whose commits were read**; `commits_read` is per row and says `TRUE` | no failed read today; finding 1 |
| `rule_columns()` (`dependencies_rule.R:140-150`) | part 1 of the check compares it with its own output; parts 2 and 3 call `rule_apply()` and never `rule_columns()` | finding 2 |
| the 24-month and zero-commit thresholds (`dependencies_rule.R:112, 116`) | `730` is typed again in the check (`dependencies_rule_check.R:54`), and no case sits near either boundary | finding 3 |
| `split_top()`, the "optional" filter, word matching (`dependencies_rule.R:31-63`) | the cases cannot tell a semicolon split from none, depth-aware from not, "contains" from "starts with", or case-sensitive from not | finding 3 |
| the names of the script's reads (`dependencies_fail_check.R:20-24`) | a hand list of ten against twelve `try_read()` sites | the two unlisted write only the log; finding 4 |
| the separator `" || "` | `dep_sep` in the rule file, read by the measuring script, and typed again in `dependencies_tables.py:164` | agree today; nothing compares them |
| "no CRAN check results" in the rule check (`dependencies_rule_check.R:40-44`) | a hand model of a state the script can write (a package with no check rows); not a `try_read()`, so the fail check cannot force it | matches by reading: `paste()` over no rows is `""`, written as `""`, read back as missing, and `cran_flavors` is 0 |
| the DESCRIPTION and commits arms for an on-CRAN row with an old release (`dependencies_rule_check.R:57-66`) | part 2 prints "must mark 2" for each, and both are crate and bag, the off-CRAN arm: no on-CRAN row with an old release passes every clause today, so that arm of `must_mark` runs on nothing, and the "no clean row can show it" stop is per change, not per arm | covered instead by three known answers and by activity in the fail check |
| word matching by exact case | on CRAN today 12 packages spell `python`, 4 `jags` and 2 `exiftool` in a way the three words miss | no candidate brings one (checked); disclosed as "matched by name" |
| an issue whose author's account is gone (`dependencies_measure.R:163-164`) | no login reads as "not an outside item" | not measured; feeds no clause |

### Claim (a): the rule check catches a restored defect on its own

Not as stated. Method: one exact-text edit to a copy of `dependencies_rule.R`, asserted to occur
once and to have changed the file, then the check run three ways in a temp tree: with part 1
(`dependencies_rule_check.R:27-36`) removed; whole, against the committed CSV; and whole, against
the CSV with its three rule columns rewritten by the mutated `rule_columns()`, which is what the
measuring script would write. The unmodified rule passes the first two. Controls from the author's
list, both caught all three ways: `ERROR` dropped from the check pattern; "not on CRAN" never
firing.

58 mutations (and six more probes of one threshold, to find its range): **18 caught, 40 survive
with part 1 removed.** 16 of the 40 are equivalent on every
row either script can produce, so they are not defects. 24 change the rule's answer; for 13 of the
rule's 17 I ran the unmodified and the mutated rule on one row and print both answers below, and
the 7 in `rule_columns()` are shown by the cells they change.

Survive and change the answer (24):

| id | edit | part 1 off | part 1 on, committed CSV | part 1 on, CSV rewritten by the mutated rule | an input the two rules answer differently |
|---|---|---|---|---|---|
| C1 | `rule_columns()`: `out` and `untested` swapped | survives | caught (stored column) | **survives** | 50 cells differ |
| C2 | `rule_columns()`: `needs_named` indexed `seq_len(sum(judged))` | survives | caught | **survives** | 11 cells differ |
| C6 | `rule_columns()`: bundled labels dropped from `needs_named` | survives | caught | **survives** | 6 cells differ |
| C3 | `rule_columns()`: rule indexed `seq_len(sum(judged))` | survives | caught | caught (part 2) | 36 cells |
| C4 | `rule_columns()`: `rule_untested` always `""` | survives | caught | caught (part 2) | 9 cells |
| C5 | `rule_columns()`: `rule_out` reversed | survives | caught | caught (part 2) | 32 cells |
| C7 | `rule_columns()`: `as_of - 400` passed on | survives | caught | caught | 2 cells |
| I4 | `as_of - 730` to `as_of - 600` | survives | **survives** | survives | published 650 days ago, 0 commits: passes, mutated `unmaintained` |
| I6 | `as_of - 730` to `as_of - 480` | survives | **survives** | survives | same shape; the range that passes is 473 to 799 |
| I1 | `commits_people == 0` to `<= 1` | survives | caught (rescale) | survives | old release, 1 commit: passes, mutated `unmaintained` |
| S1 | `split_top()` no longer splits at `;` | survives | **survives** | survives | `JAGS (>= 4); pandoc (optional)`: `needs JAGS`, mutated nothing |
| S2 | `split_top()` ignores parentheses | survives | **survives** | survives | `Python (>= 3.8, optional)`: nothing, mutated `needs Python` |
| R1 | "optional" matched case-sensitively | survives | **survives** | survives | `JAGS (Optional)`: nothing, mutated `needs JAGS` |
| R2 | the package name not stripped from a brought entry | survives | **survives** | survives | `rPython: `: nothing, mutated `needs Python` |
| N1 | words matched ignoring case | survives | **survives** | survives | `python3`: nothing, mutated `needs Python` |
| N3 | a word must start its item | survives | **survives** | survives | `a working JAGS installation`: `needs JAGS`, mutated nothing |
| N4 | words also matched against package names | survives | **survives** | survives | `rPython: `: nothing, mutated `needs Python` |
| A1 | `^none` case-sensitive as `^None` | survives | **survives** | survives | licence `none`: `no licence stated`, mutated nothing |
| A2 | `trimws()` dropped before the licence-file test | survives | **survives** | survives | `file LICENSE ` with a trailing space: untested, mutated nothing |
| A16 | left boundary dropped from the `NC` pattern | survives | **survives** | survives | licence `Zinc 1.0`: nothing, mutated "bars commercial use" |
| O1 | "not on CRAN" put first | survives | caught | survives | order of the joined text only |
| O3 | "needs …" put first | survives | caught | survives | order only |
| O2 | "what … would bring" put first | survives | **survives** | survives | order only |
| E2 | `dep_sep` changed to `" ;; "` | survives | caught | not a fair test (the CSV's data keeps the old separator) | the check builds its inputs with `dep_sep` itself |

Survive and are equivalent on every row the scripts can write (16): `blank()` without the `""`
test, without `is.null()`, with `trimws()`; `yes()` and `no()` without `as.logical()`;
`split_top()` keeping empty items; `commits_people == 0` without `as.integer()`; `cran_flavors ==
0` dropped, and `blank(cran_checks)` dropped (the two always move together); `yes(commits_read)`
dropped, and `!blank(commits_people)` dropped (likewise); only `archived` tested for the three
flags; `blank(cran_published)` dropped; `ours` by `grepl("own")`; `separate` taken as "all but
bundled"; `licence` chosen by which is non-empty.

Caught (18): `split_top()` splitting only at `;`; `entries_of()` keeping the first entry; `no()` as
`!yes()`; the "optional" filter applied to the whole field; the unresolved imports, the brought
packages, the candidate's own requirement and the repo's own requirement each dropped from
`required()`; packages matched by substring; `as_of - 1000`; commits never zero; "repo could not be
read" for any row with no repo; fork needing CRAN's explicit no; "unmaintained" without a source;
`home` needing a version off CRAN; "no licence stated" whenever blank; the licence pattern
case-sensitive; "no public source" for any row with no repo.

### Claim (b): the fail check holds `read_failures` to what the measuring script writes

Held, for the ten reads and three rows it runs, with these limits.

- **Every `try_read(` call, by parsing the script:** twelve sites. Ten are forced (lines 118, 183,
  196, 217, 226, 231, 244, 261, 275, 283). Two are not: "the GitHub rate limit" (92) and "repos of
  <org>" (448). Both write only log lines, and the second is never reached with chk, activity and
  crate (no owner has three). Unwrapped reads (the candidate list, `tools::CRAN_package_db()`,
  `tools::CRAN_check_results()`) stop the run when they fail, so they have no failed state to model.
- **`rule_inputs` against the columns the rule reads:** equal, 22 and 22, recorded while applying
  the rule to all 47 rows under every modelled failure and five further edits.
- **Ways it passes while the model is wrong:**
  1. *Across rows.* The model predicts each row from the same row of an untouched run, and every
     forced failure hits all three rows at once, in three owners' repos. A read that fails for one
     candidate and changes another's row is outside what it can show. One such path is safe
     (imports, above) and one is not (finding 1).
  2. *Columns it compares as empty against empty.* chk, activity and crate all have no
     `repo_system_requirements` and no `deps_unresolved`, so the model's entries for those two
     columns are never compared with a value. Removing either from `read_failures` would leave the
     fail check passing. I could not make that matter to a clause: with either left in place by a
     wrong model, the rule still marks the row.
  3. *The table cells.* `cells()` (`dependencies_fail_check.R:39-44`) reads
     `system2(..., stdout = TRUE)` without its status, and nothing compares the cells with anything.
     If the tables script died in `--rows` mode, the check would print two spaces and still end
     "fail check passed" (reproduced with a stand-in command). The eleven blocks in the committed
     output are complete, and each "not read" in them is where it should be.

### Checked and sound

- **The prose of `research/dependencies.md` against the CSV and the log.** 24 of 47 ("about half");
  none of chk, crate, camtrapdp, unmarked, iNEXT has a clause, and the three marked "use" have
  nothing untested; the count of bullets under "Two clauses changed…" (two changed, one by name,
  one should change); iNEXT and iNEXT.3D are forks CRAN names; rlang and lme4 ERROR on 2 of 13;
  chk, camtrapdp and iNEXT all bring rlang (CRAN's database: chk installs lifecycle, rlang, cli);
  overlap January 2024; 110 repos, 26 on 2026-10-13, 13 candidates on 2026-10-12; 30 of 44 publish
  coverage; all 44 repos read are public; camtrapdp 0.6.1, 100%, 5 of 8 (three of the five within
  a day); camtrapR 94 and ExifTool; unmarked 13 platforms, 7, three authors, 4 of 4; ubms, flocker,
  occumb, eDNAoccupancy, msocc, nimbleEcology as described; FSA 36, 9, 63; activity September 2023;
  iNEXT 70,015, a fork, 0 commits, 2 test files; the five fitting packages off CRAN; six of eight
  helpers on CRAN; extras 97.1%; smbr2 46 and no release, smbr 8 and one from 2018; ssdsims 68;
  chk 3, 97.7%, 31; checkmate 1 commit and 1 package; universals and mcmcderive both unmaintained.
  The one count that does not hold is "ten reads" (finding 4).
- **The gates in `dependencies_tables.py`.** With `ERROR` dropped from the rule, it exits 1 with
  the check's message and leaves the document byte-identical. With lme4 marked "use" it refuses
  (fired clause); with overlap marked "use" it refuses (untested clause); with an extra verdict it
  refuses. Run unmodified it rewrites six tables and the document is byte-identical.
- **`first_response_days()`, `subject()`, `measure_deps()`, the hook in `try_read()`, `--rows`:**
  read as code and exercised by three live runs; no defect found beyond finding 1. The hook raises
  before the read is attempted, so what follows is the script's real failure path.
- **Python checklist:** the script's name shadows no standard module, no f-string breaks a line
  inside its braces, and no `re.match` with `$` validates a value.

## Findings

- **[fragile]** `data-raw/dependencies_measure.R:373-386` (with `:200`, and
  `data-raw/dependencies_rule.R:115-116`) — whether a commit counts as a person's depends on the
  commits of the owner's *other* candidate repos having been read, and nothing marks a row whose
  count moved because another row's read failed. Measured: with universals, mcmcderive and chk
  only, universals reads 1 commit by a person and 6 sweep; with the same three and
  `DEPENDENCIES_FAIL='^commits of poissonconsulting/chk'`, universals and mcmcderive each read
  **7 by people, 0 sweep**, `commits_read` `TRUE`. In both runs universals' row is `rule_out`
  empty, `rule_untested` empty: three candidates are already too few to see all seven. In the committed CSV universals is ruled out as unmaintained on exactly
  those seven commits being sweeps (0 by people, 7 sweep, last on CRAN 2022-09-22), and
  mcmcderive likewise. So the direction is toward a pass, and the row that passes is not the row
  whose read failed. How many reads must fail: a sweep seen in exactly three candidates (the log
  has isolated ones on 2026-01-20 and 2026-11-09) turns into people's commits in two repos when one
  read fails; universals' own seven landed on days when the log counts 8 to 14 candidates with a
  sweep commit, so for it the flip takes a run of failures across the owner's repos, which is the
  shape a rate limit or an outage gives, since 15 of that owner's 16 candidates are measured one
  after another. No number in today's CSV is
  affected: all 44 commit reads succeeded. The stated limit ("sweeps are found only among the
  candidates") covers the candidate list, not a failed read. Neither check can see it: the rule
  check works one row at a time, and the fail check fails all three rows together in three owners'
  repos, where the untouched run has no sweep at all (chk: `0 sweep` there, `35 sweep` in the
  survey).
  - **Inside an earlier fix?** yes (round 3's sweep rule; round 1's `commits_read`)
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A fixture that cannot reach the failure mode"

- **[fragile]** `data-raw/dependencies_rule.R:140-150`; `data-raw/dependencies_rule_check.R:27-36`;
  `data-raw/dependencies_tables.py:88-99` — `rule_columns()` writes the three columns the tables
  and the "use" guard read, and the only thing that checks it is itself. Parts 2 and 3 of the check
  call `rule_apply()` directly; part 1 calls `rule_columns()` and compares the result with what
  `rule_columns()` wrote. Shown: with `out` and `untested` swapped in `rule_columns()` and the
  CSV's rule columns rewritten by it (as the measuring script would), the whole rule check passes
  and `dependencies_tables.py` exits 0 and rewrites the document: "any clause 9 of 47", "a clause
  that could not be tested 24", overlap "ruled out of use by: unmaintained", activity "nothing;
  untested: unmaintained". The "use" guard does not notice because it ORs the two columns. Two
  more pass the same way: `needs_named` computed for the wrong row (11 cells of "what else it
  needs" wrong) and bundled labels dropped. All seven mutations of `rule_columns()` survive with
  part 1 removed, so "57 of 57 caught with part 1 removed" was a table with no row for this
  function. The fail check would catch the swap, because it compares `rule_apply()` on its own
  model with the stored columns, but on three rows with no `own:` row among them (the row
  alignment is what `which(judged)` is for), it is outside the tables gate, and the document says
  to run it after changing the measuring script, not the rule.
  - **Inside an earlier fix?** yes (round 2's rule file and check; round 3's tables gate)
  - **Rule:** code-check.md "Verification that reads its own output" ; code-check.md "Restore the bug and prove the guard fires"

- **[fragile]** `data-raw/dependencies_rule_check.R:100-193, 206-210` (with `:54`);
  `data-raw/dependencies_rule.R:31-63, 112, 116`; `research/dependencies.md:305-307`;
  `planning/active/findings.md:223-227` — the known answers hold no case at a boundary or on the
  requirement grammar, so the rule can move there with the check green. The 24-month threshold can
  be anything from 473 to 799 days, with part 1 or without it (472 and 800 are caught; 473, 480,
  600 and 799 pass): the cases use 30 and 800 days, the check carries its own `730`, and no
  candidate was last published in that gap (iNEXT is at 473 days, nimbleEcology at 871). "No commit" as `<= 1` survives without part 1
  and is caught with it only because rescale's stored column changes. `split_top()` can stop
  splitting at semicolons or stop honouring parentheses, the "optional" test can become
  case-sensitive, a word can be required to start its item, and a word can be matched against
  package names: all five pass the whole check on today's CSV, and each changes the answer on a
  plausible requirement (table above). The closing guard enforces a case for every word and
  package, by substring (`rstan` is satisfied by the `rstantools` case), and nothing for a branch
  or a threshold, so "a known answer for every word, package and branch the rule matches on" is
  true of words and packages. No candidate's row is wrong today.
  - **Inside an earlier fix?** yes (round 3's 50 known answers and their closing guard)
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode" ; code-check.md "Restore the bug and prove the guard fires"

- **[fragile]** `data-raw/dependencies_fail_check.R:20-24, 39-44`; `research/dependencies.md:308-309`
  — the reads the fail check forces are a hand list of ten names; the measuring script has twelve
  `try_read()` sites. The check stops when a listed name matches no read, and not when the script
  has a read the list lacks, so a read added later that feeds a clause is modelled as changing
  nothing and never forced. "Makes each of the measuring script's ten reads fail" counts the list,
  not the script. Today the two unlisted reads (the rate limit, an owner's repo list) write only
  log lines. In the same file, `cells()` takes the tables script's output without its exit status,
  so a crash there prints an empty line under a check that ends "passed".
  - **Inside an earlier fix?** yes (round 3's fix 1, the fail check)
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check-r.md "`system2(stdout = TRUE)` warns on a non-zero exit instead of raising, so a `tryCatch(error =)` around it never fires"
