# Task: Read electrofishing passes into detection records (#26)

The first-user repo's `fdis_passes.R` builds one row per pass and one per pass and species from the provincial export, taking knowledge's kept visits and species-code table. knowledge reads the same export and sums catch and effort over a visit's passes, so its published tables cannot feed a removal estimate (measured on knowledge 0.4.42, `research/boundary.md`, question 1).

## Context

Electrofishing passes are the data the removal model (#12) was built for, and the
repeats occupancy can use. Today only the first-user repo's `fdis_passes.R` builds them, from the raw
provincial export. knowledge now publishes the per-pass tables (knowledge 0.4.46,
`knw_fdis_passes()`, written by its `0240` as `fdis_passes.csv` and `fdis_pass_catch.csv`).
So peek gets one reader, `pk_records_fdis()`. It turns knowledge's files on disk into the
detection-record table, writes the `NA` rows through `knowledge::knw_fdis_species()`, and its
output runs through `pk_history_build(visit = "replicate", count = TRUE)` into `pk_fit_removal()`.

What exploration found, and why the plan is shaped as it is:

- knowledge's files are on **the M1 Max only** (61,388 passes, 73,567 pass × code catch rows,
  build of 2026-11-19); the M4 Max's knowledge build predates the passes. The first-user repo's `passes.parquet`
  holds the same 61,388 passes.
- `pass_status` already carries the visit's unknown catch: all 394 passes of the 367 visits
  whose `catch_status` is `unknown` are `no_record`. So the first-user repo's fourth status, `unknown`, needs
  no rule of its own.
- 1,037 kept visits have no UTM point, and 2,630 passes have no fishing time.
- knowledge's code table (`data/fdis_species_codes.csv`) is not in the installed package
  (`^data$` is in its `.Rbuildignore`), so the caller passes it as a file, as the first-user repo fetches it.
- **A new file under `R/` must be named in `recovery_sources_none`, and that list lives in
  `R/recovery.R`, which is in all five models' code digests.** One line there invalidates all
  five recovery bundles and costs every logged run. The plan keeps `R/recovery.R`'s code
  untouched (decision 6).
- knowledge imports sf, crate, DBI, dplyr, janitor, readxl and more, for the one function the
  reader calls, so it **goes in Suggests**, with `Remotes:`. (The plan first said GDAL made it
  wrap at most; the rule's own text says GDAL does not trigger that clause, so the reason is
  weight. Plan review, 2026-11-25.)

## Decided at the gate

Settled in the body at #2's gate (owner, 2026-11-16, and 2026-11-22): knowledge publishes
passes and peek reads them; the table mapping in `research/records.md`; the pass's catch is the
`count`; unknown is written, not inferred.

Owner, 2026-11-24, at this gate:

1. **`fdis_catch_per_length()` stays out of peek.** The reader carries fished length, width
   and area as extra columns, so a caller computes catch per length. peek gets no new family.
   `research/boundary.md`'s row says so.
2. **The EB/MW blocking overlay goes to knowledge's code table.** peek reads whatever code table
   it is given and holds no fish rules. A knowledge issue is filed (draft below). Until it
   lands, a pass that caught only SP, AF, WF, TR or SLV says EB/MW absent where the first-user repo said
   unknown; the help page says so, and the comparison shows it.

Mechanism, decided here (one line of why each):

3. **Name and arguments:** `pk_records_fdis(passes, pass_catch, sites, codes, survey, taxa = NULL)`,
   each of the first four a CSV path: knowledge's `fdis_passes.csv`, `fdis_pass_catch.csv`,
   `fdis_sites.csv` and `fdis_species_codes.csv`. The names follow `pk_records_<detail>`, as
   #25's body sets. **CSV only**: it is the form `0240` writes and `0299 PULL=TRUE` restores,
   and reading Parquet would add arrow for a version (v3) not yet published.
4. **knowledge in Suggests** (`knowledge`, no floor: nothing the reader calls changed after
   0.4.3, and a Suggests floor is not enforced; `Remotes: NewGraphEnvironment/knowledge`).
   The reader stops with a message naming the install when knowledge is absent. Tests use
   `skip_if_not_installed("knowledge")`, and Phase 5 checks that CI actually ran them rather
   than skipping (a skip that hides a test is the trap).
5. **Table rules beyond `records.md`:**
   - `site` is the UTM point (`zone_easting_northing`); a visit with no point is its own site,
     keyed by `site_visit`, as a fuzzed camera deployment is.
   - `visit` is `site_visit`, and `replicate` is `pass_index` as text.
   - `start` and `end` are the pass date at UTC midnight, `NA` where knowledge flags the date
     as junk (`flag_junk_date`, added in Phase 2: five passes carry years like 200 or 999).
   - A UTM part is read as a number and written in full (added in Phase 2: a CSV writer can
     shorten 600000 to `6e5`).
   - `effort` is `fishing_time_s` in `s`; a missing time gives `effort` and `effort_unit` both `NA`.
   - Rows: each fish code caught is a row with `detected` 1 and `count` = `n_caught` (`NA` for a
     sentinel); an `nfc` pass gets one no-taxon row with 0; a `no_record` pass gets one no-taxon
     row with `NA`.
   - `NA` rows: for each taxon in `taxa` that `knw_fdis_species()`, run per pass (KEY as its
     unit, `pooled = NULL`), says is `blocked` on a pass that did not catch that taxon.
   - `taxa = NULL` means every fish code in the code table (changed in Phase 2 from "every fish
     code caught in the files": that default gave a species never caught in the survey no `NA`
     row where a code hid it, so its history read 0 there).
   - Extra columns: `KEY`, `method_number`, `haul_or_pass`, `fished_length_m`,
     `fished_width_m`, `area_m2`, and `flag_effort_sentinel` (added in Phase 2: the flag also
     marks a sentinel length, while a sentinel time is already `NA`). Multi-method visits are kept and `method_number` rides along,
     since knowledge leaves which passes form one closed population to the caller.
   - DV is not pooled into BT: names stay as the source wrote them.
   - The reader ends in `pk_records_check()`.
6. **The list of files outside the recovery sources:** the reader's file is listed in a new
   vector `records_readers` in `R/records-columns.R`, which is itself outside every digest, and
   `test-recovery-bundle.R` reads `recovery_sources_none` and `records_readers` together.
   Reason: an entry in `recovery_sources_none` would rebuild all five bundles for one list line.
   `R/recovery.R`'s comment is updated to name both, and a comment does not move the digest
   (parse/deparse drops comments). The reader's helpers stay in its own file; nothing in a
   model's sources is edited.
7. **The comparison runs on the M4 Max from a copy of the M1 Max's files:** the three knowledge CSVs, with sha256
   recorded at both ends in the log, plus the first-user repo's ELKR parquet already on the M4 Max. This avoids an
   ssh-driven run.
8. **Mutation rows run by id**, not the whole table. The reader touches no recovery source and no
   bundle, and the whole table is 211 minutes.

Machine change (approval of this plan approves it):

| package | the M4 Max | the M1 Max | how | undo |
|---|---|---|---|---|
| knowledge | 0.4.41 → 0.4.50 | 0.4.40 → 0.4.50 | `pak::pak("NewGraphEnvironment/knowledge")` | `pak::pak("NewGraphEnvironment/knowledge@v0.4.41")` (the M1 Max `@v0.4.40`) |

No other repo pins a knowledge floor that this moves. Nothing is staged beside it to remove
afterwards.

knowledge issue to file (knowledge is public, so the draft names no private repo):

> **Title:** Code table: let an unidentified-fish code block brook trout and mountain whitefish absences
>
> **If we do it:** a pass that caught only an unidentified code (SP, AF, WF, TR, SLV) carries no
> brook trout or mountain whitefish absence, as it already carries none for the species the
> table models. **If we never do:** every reader of the table that asks about EB or MW counts
> such a pass as their absence, or keeps its own overlay.
>
> ## Problem
> `blocks_absence_of` names only the species knowledge tunes. SP and AF ("could be anything")
> do not block EB or MW, or any other species outside that set (CT, the suckers); WF
> (whitefish, general) does not block MW; TR blocks `char`, which `knw_fdis_species()` reads as
> BT's group, not EB's; SLV blocks nothing in the table and hides BT only through the function's
> own rule for BT. That rule is BT's alone, so a pass that caught only `BT/DV` or `DV/BT` hides
> BT and reads as a DV absence.
>
> ## Proposed Solution
> Add `EB;MW` to SP and AF, `MW` to WF, and `EB` to TR and SLV, with the reasons the table
> already gives for its own species. Whether "could be anything" should block every fish
> species, whether EB belongs in group `char`, and whether the BT rule should hold for DV too,
> are questions for the table's owner.
>
> (Draft corrected after the plan review, 2026-11-25: SLV's list is empty, and the gap is wider
> than EB and MW.)

## Phase 1: Tests first, on passes written by hand

- [x] `tests/testthat/helper-fdis.R`: writes small CSVs to a temp directory, in knowledge's
  column shapes. Cases: a fish pass; an `nfc` pass; a `no_record` pass; a pass with a blocking
  code (CT → WCT `NA`; AF → BT `NA`); a multi-method visit; a sentinel catch (`count` `NA`); a
  visit with no UTM; a pass with no fishing time; a pass with `flag_nfc_conflict`.
- [x] `tests/testthat/test-pk_records_fdis.R`: every rule in decision 5, row by row; the output
  passes `pk_records_check()`; a 3-pass depletion runs through
  `pk_history_build(x, taxon, visit = "replicate", count = TRUE)` into `pk_fit_removal()`,
  and occupancy's history builds; refusals (missing file, missing column, a code not in the
  table, knowledge absent through a mocked `requireNamespace`).
- [x] The bundle test reads `records_readers` (decision 6) and stays green with the digests
  unmoved.

## Phase 2: The reader

- [x] `R/pk_records_fdis.R`: argument checks with chk; read the four CSVs as character, then
  type them; join `sites` for the point, watershed group and year; build the unit rows and the
  catch rows.
- [x] `records_readers` in `R/records-columns.R`; `R/recovery.R`'s comment names it.
- [x] Roxygen with a runnable example from the hand-written files (wrapped in
  `requireNamespace("knowledge")`), simulated data only, since the site is public; the help page
  states decision 2's interim effect.
- [x] `DESCRIPTION` (Suggests, Remotes); `_pkgdown.yml` `records` section; `devtools::document()`;
  `pkgdown::check_pkgdown()`. (`_pkgdown.yml` already selects
  `starts_with("pk_records_")`, so it needed no edit.)

## Phase 3: The `NA` rows through knowledge

- [x] Machine change: knowledge upgraded on the M4 Max and the M1 Max (table above).
- [x] `knw_fdis_species()` per pass (KEY as its unit, empty `fish` and `breaks`, as the first-user repo's
  `fdis_detect()` does); a `blocked` status with no catch row of that taxon becomes an `NA` row.
- [x] Tests: CT hides WCT; AF hides BT and the others it names; a `char` code hides BT; DV
  without pooling is a BT absence; a taxon caught on a pass is never also `NA` there; a
  `no_record` pass gets no per-taxon rows beside its no-taxon `NA`.

## Phase 4: Against the first-user repo's passes on the Elk River group

- [x] Copy the M1 Max's three knowledge CSVs to a scratch directory on the M4 Max, with sha256 recorded at both ends.
- [x] `data-raw/records_fdis_compare.R`: reads the copy with the reader, once with knowledge's
  code table and once with the first-user repo's overlay applied to it. Over ELKR (2,930 passes) it compares
  against the first-user repo's `passes.parquet` and `pass_catch.parquet`: units, pass status as no-taxon
  rows, counts by KEY and code, and `NA` rows against `fdis_detect()`'s blocked statuses
  (computed in the script from the first-user repo's pass_catch). It names and counts every difference by
  cause. Log: `data-raw/logs/records_fdis_compare/<date>_i26_records_fdis_compare_elkr.txt`,
  with the logs directory's README.
- [x] Every difference explained in `findings.md`, then in `research/records.md`'s
  electrofishing section (mapping confirmed or corrected, Verified line).

## Phase 5: Guards shown red, docs, and the knowledge issue

- [x] Mutation rows in `data-raw/recovery_mutate.R` for each rule (no-taxon `NA` written as 0,
  blocked rows dropped, replicate not ordered by method then haul, no-UTM visit dropped, effort
  unit kept with no effort, a sentinel count written as 0; and after the plan review: a junk
  date kept, the UTM numbers trusted over `flag_no_utm`, the `taxa` default narrowed to codes
  caught, a reader missing from `records_readers`, flags read in one case only, an easting not
  written in full), run by id on a machine with knowledge installed
  (`Rscript data-raw/recovery_mutate.R <id> ...`); the comparison script's refusals shown red by hand.
- [x] `research/boundary.md`: question 1's reader is built, and the catch-per-length row records
  decision 1. `research/dependencies.md`: knowledge's verdict (wrap: GDAL through sf), plus a
  candidate row measured with `DEPENDENCIES_ONLY=knowledge` into a scratch `DEPENDENCIES_OUT`,
  merged into `research/dependencies.csv`. (Changed: `dependencies_rule_check.R` refuses a
  table measured on two dates, so the row stays out of the CSV until #15's full re-measure,
  which now carries it in its body; the one-package log is committed and the verdict is prose.)
- [x] `NEWS.md` bullet (naming no private repo); CLAUDE.md's two lines on what exists
  (`pk_records_fdis()`, #26); `vignettes/peek.Rmd`'s "does not read files" and "counts by
  pass" bullets (plan review).
- [x] File the knowledge issue (draft above): filed in knowledge's tracker, 2026-11-25.
- [x] Alignment check run (`data-raw/bayesian_alignment_check.R`), since its rows cite `R/` and
  the recovery tests.
- [x] Suite timed (18 min 8 s on the M4 Max, 452 tests, 0 failed); CI's run checked to show the reader's tests ran, not skipped (decision 4): R-CMD-check run 45530554217 passed in 45 min with knowledge 0.4.50 installed from Remotes, 16 skips (the goccu() case and 15 that need a source tree), none in the reader's file.

## Owed at the end (reported, done after merge)

- [ ] the first-user repo can drop `fdis_passes.R` for the reader once peek is installable there: report it
  for the first-user repo's own backlog, with no issue filed from here.

## Validation

- [x] Tests pass
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

How each change is proved:

- The rules: the hand-written cases in Phase 1 and Phase 3, each mutation row turning its test red.
- The real data: the ELKR comparison, every difference counted and explained, and its log committed.
- No recovery cost: `test-recovery-bundle.R` passes with every digest unchanged.
- Removal reads it: a test runs the reader's output through `pk_history_build()` into
  `pk_fit_removal()`.
- `lintr::lint_package()` compared per file against `origin/main`; `devtools::check()`;
  `pkgdown::check_pkgdown()`.

