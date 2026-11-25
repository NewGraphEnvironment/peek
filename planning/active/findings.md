# Findings — Read electrofishing passes into detection records (#26)

## Issue context

**If we do it:** electrofishing passes become detection records, so a pass is a repeat for occupancy and its catch feeds a removal estimate (#12). **If we never do:** the fish reports keep `fdis_passes.R`, and the removal model has no data to run on.

## Problem

peeking's `fdis_passes.R` builds one row per pass and one per pass and species from the provincial export, taking knowledge's kept visits and species-code table. knowledge reads the same export and sums catch and effort over a visit's passes, so its published tables cannot feed a removal estimate (measured on knowledge 0.4.42, `research/boundary.md`, question 1).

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
4. Compare against peeking's `passes.parquet` and `pass_catch.parquet` on the Elk River watershed group, and explain every difference.
5. Guards shown red.

Relates to #2, #12

## Exploration at the gate (2026-11-24)

- knowledge publishes the passes from 0.4.46 (`knw_fdis_passes()`); `0240` writes
  `data/fdis/derived/fdis_passes.csv` and `fdis_pass_catch.csv`, and `0299` carries them in the
  unpublished v3 set as Parquet. On disk only on m1 (build of 2026-11-19): 61,388 passes, 73,567
  pass × code rows (fish codes only, with `n_caught` above 0 or `NA`).
- peeking's `passes.parquet` holds the same 61,388 passes; its `pass_catch.parquet` has 98,978 rows
  because it keeps every code (NFC, not-fish) with a `caught` flag.
- Visit `catch_status` on m1's `fdis_sites.csv`: fish 29,453, zero 21,767, unknown 367. Every
  pass of an unknown visit is `no_record` (394). `pass_status`: fish 35,642, nfc 25,279,
  no_record 467. 58 passes of fish visits and 15 of zero visits are `no_record`.
- 1,037 visits have `flag_no_utm`; 2,630 passes have no fishing time; 110 carry
  `flag_effort_sentinel`. ELKR holds 2,930 passes.
- knowledge's code table is in its repo's `data/`, which its `.Rbuildignore` excludes, so it is
  not in the installed package.
- knowledge imports sf (GDAL): wrap at most under the dependency rule, so Suggests.
- Installed knowledge: m4 0.4.41, m1 0.4.40; main 0.4.50.
- `recovery_sources_none` lives in `R/recovery.R`, in every model's digest (decision 6).

## Building the reader (Phase 2, 2026-11-25)

- `knw_fdis_species()` per pass, on the hand-written fixture, gives what its documentation says:
  CT blocks WCT; AF blocks the species it names and SLV through `char`; an SLV pass blocks BT;
  DV alone is a BT absence with no pooling; a species caught on the pass is present, never
  blocked. It also shows the code table blocks only for the species knowledge models: an AF pass
  says CT and LSU absent, as it says EB and MW absent. So decision 2's gap is wider than EB and
  MW, and the knowledge issue says so.
- On m1's files: 90 of the 110 passes flagged `flag_effort_sentinel` have a fishing time (the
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
- Machine change on m4: knowledge 0.4.41 to 0.4.50; pak also updated crate to 0.21.0, which
  knowledge requires.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| Auto mode refused steps 5 and 5b run as one script extracted from the skill | Ran each command written out |
