# Findings — Read electrofishing passes into detection records (#26)

## Issue context

**If we do it:** electrofishing passes become detection records, so a pass is a repeat for occupancy and its catch feeds a removal estimate (#12). **If we never do:** the fish reports keep `fdis_passes.R`, and the removal model has no data to run on.

## Problem

The first-user repo's `fdis_passes.R` builds one row per pass and one per pass and species from the provincial export, taking knowledge's kept visits and species-code table. knowledge reads the same export and sums catch and effort over a visit's passes, so its published tables cannot feed a removal estimate (measured on knowledge 0.4.42, `research/boundary.md`, question 1).

## Proposed Solution

A reader in the `records` family that takes knowledge's per-pass tables from disk and returns the detection-record table.

## Decisions

Settled at #2's gate (owner, 2026-11-16):

- **knowledge publishes passes, and peek reads them.** One parser of the export in the ecosystem. the knowledge issue that asked for the per-pass tables closed on 2026-11-20, so this issue no longer waits on it.
- **The table is fixed** (`research/records.md`): the site is the visit's point, the `visit` the site visit, the `replicate` the pass; fishing time is the `effort`, and fished length and area ride as extra columns.
- **The pass's catch is the `count`** (added 2026-11-22, when #12 merged): `pk_history_build(x, taxon, visit = "replicate", count = TRUE)` builds the sites x passes catches `pk_fit_removal()` takes, so the reader fills `count` with the fish caught on each pass and the plan's tests run its output through both.
- **Unknown is written, not inferred.** A pass where another code hides a species gets an `NA` row for that species (`fdis_detect()` and knowledge's blocking rules); a pass with only "no fish caught" is a no-taxon row with 0; a pass with no catch record is a no-taxon row with `NA`.

To decide at this issue's gate:

1. **`fdis_catch_per_length()`** has no family: catch per 100 m is not a table from a fit (`research/boundary.md`).
2. **The blocking overlay** for the two species knowledge does not model (`fdis_overlay`): stays here, or goes to knowledge's code table.

## Plan

1. Tests first, on a few passes written by hand: fish, "no fish caught", no record, a blocking code, a multi-method visit.
2. The reader, from knowledge's per-pass files.
3. The `NA` rows, through `knowledge::knw_fdis_species()` per pass, as `fdis_detect()` does.
4. Compare against the first-user repo's `passes.parquet` and `pass_catch.parquet` on the Elk River watershed group, and explain every difference.
5. Guards shown red.

Relates to #2, #12

## Exploration at the gate (2026-11-24)

- knowledge publishes the passes from 0.4.46 (`knw_fdis_passes()`); `0240` writes
  `data/fdis/derived/fdis_passes.csv` and `fdis_pass_catch.csv`, and `0299` carries them in the
  unpublished v3 set as Parquet. On disk only on the M1 Max (build of 2026-11-19): 61,388 passes, 73,567
  pass × code rows (fish codes only, with `n_caught` above 0 or `NA`).
- the first-user repo's `passes.parquet` holds the same 61,388 passes; its `pass_catch.parquet` has 98,978 rows
  because it keeps every code (NFC, not-fish) with a `caught` flag.
- Visit `catch_status` on the M1 Max's `fdis_sites.csv`: fish 29,453, zero 21,767, unknown 367. Every
  pass of an unknown visit is `no_record` (394). `pass_status`: fish 35,642, nfc 25,279,
  no_record 467. 58 passes of fish visits and 15 of zero visits are `no_record`.
- 1,037 visits have `flag_no_utm`; 2,630 passes have no fishing time; 110 carry
  `flag_effort_sentinel`. ELKR holds 2,930 passes.
- knowledge's code table is in its repo's `data/`, which its `.Rbuildignore` excludes, so it is
  not in the installed package.
- knowledge imports sf (GDAL): wrap at most under the dependency rule, so Suggests.
- Installed knowledge: the M4 Max 0.4.41, the M1 Max 0.4.40; main 0.4.50.
- `recovery_sources_none` lives in `R/recovery.R`, in every model's digest (decision 6).

## Building the reader (Phase 2, 2026-11-25)

- `knw_fdis_species()` per pass, on the hand-written fixture, gives what its documentation says:
  CT blocks WCT; AF blocks the species it names and SLV through `char`; an SLV pass blocks BT;
  DV alone is a BT absence with no pooling; a species caught on the pass is present, never
  blocked. It also shows the code table blocks only for the species knowledge models: an AF pass
  says CT and LSU absent, as it says EB and MW absent. So decision 2's gap is wider than EB and
  MW, and the knowledge issue says so.
- On the M1 Max's files: 90 of the 110 passes flagged `flag_effort_sentinel` have a fishing time (the
  flag also covers a sentinel length; the largest time is 9,995 s), so effort is the time as
  given and the flag rides as a column. Five passes have dates with a 3-digit year
  (`200-07-17`); knowledge flags them `flag_junk_date`, and the reader gives them no `start` or
  `end`. 53 visits flagged `flag_no_utm` still carry UTM numbers: the flag decides, not the
  numbers.
- The empty-pass rows were built with a length-1 `NA` beside a zero-length vector, which failed
  on a survey where every pass caught a fish. The round-trip test found it.
- The example found the second bug: `write.csv` wrote an easting of 600000 as `6e+05`, so the
  site read as `11_6e+05_5500000`. readr shortens numbers too, so the UTM parts are now read as
  numbers and written in full.
- All five recovery digests are unchanged with the reader and `records_readers` added.
- Machine change on the M4 Max: knowledge 0.4.41 to 0.4.50; pak also updated crate to 0.21.0, which
  knowledge requires.

## The Elk River comparison (Phase 4, 2026-11-25)

Log `data-raw/logs/records_fdis_compare/20261125_i26_records_fdis_compare_elkr.txt`, at
`2beb4d5`, knowledge 0.4.50; inputs copied from the M1 Max with sha256 equal at both ends (passes
`925c7156…`, pass_catch `6c5c4942…`, sites `04efee2e…`); the first-user repo's parquet identical on the M4 Max and
The M1 Max; the code table identical at the first-user repo's fetch commit and knowledge main.

- Province: 118,333 rows, 61,388 passes, 51,587 visits, 41,691 sites, about 40 s; 1,037 visits
  their own site, 26 passes with no date, 2,630 with no effort; 19,020 rows for a species a code
  hid (default taxa: every fish code in the table).
- Elk River: 2,930 passes against the first-user repo's 2,931. The one more is `38570_3_1_1_1`: knowledge's
  v3 placement leaves its visit with no watershed group, where v2 put it in ELKR, so cutting by
  each side's own group drops it from the reader's side. The reader keeps it province-wide.
- Replicate, visit, site, date, fishing time, length: no difference. Area: 143 differ, all in
  the last binary digit (largest relative difference 2.2e-16 province-wide).
- Status: identical but for two passes the first-user repo calls `unknown` (visit catch unknown), which
  the reader writes as no record: the same `NA`.
- Catch: 2,743 pass x code rows the same; one only in the first-user repo, the dropped visit's.
- Hidden rows: with the first-user repo's overlay, the reader and the first-user repo's own reading block the same 64
  rows for WCT, BT, EB and MW; the overlay adds 7 EB and 8 MW rows over knowledge's table.
- Removal: 381 Elk River visits have a third pass of method 1; 369 have a BT catch known on
  every pass.
- Province-wide, 39 passes have a recorded width of 0: knowledge keeps it with an area of 0,
  the first-user repo made it missing. None in the Elk River group; the reader carries knowledge's.
- The two refusals of the script shown red by hand: a missing input stops it (exit 1), and one
  Elk River fishing time changed in a copy of the passes ends it with "1 passes whose fishing
  time differs" (exit 1).

## The review rounds (2026-11-25)

- Round 4 found the comparison's removal cut took "a pass numbered 3" for "three passes of
  method 1". Passes are numbered across a visit's methods, and 12 of the Elk River visits with
  three or more passes give each pass its own method number. Selected on the property, 369
  visits have three or more method-1 passes, and every one has a BT catch known on its first
  three. The help page's removal paragraph had said to leave out the passes of a second method,
  which would cut those 12 visits to one pass; it now says the caller chooses the passes of one
  closed population, and why keeping only the first method can fail. Whether those 12 are one
  depletion recorded as several methods is not something the files say.
- `R CMD check` at `a493d5a`: 0 errors, 0 warnings, 0 notes, 19 minutes. The suite after round 1's
  fixes: 452 tests, 0 failed, 0 errors, one skip (`goccu()` at 23 samples, unmarked 1.5.2), 18
  minutes on the M4 Max.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Auto mode refused steps 5 and 5b run as one script extracted from the skill | Ran each command written out |
| The comparison's first message named a column by its variable (`eff`) | Labels in words; logged run redone at `2beb4d5` |
