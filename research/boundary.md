# Where peek stops: its boundary with the rest of the ecosystem

**Verified:** 2026-11-15; flick's row, the registry counts and crate's photo schemas re-read 2026-12-17 (#15); what is
built, against `NAMESPACE`, 2026-12-30 (#137), the PCR readers 2026-12-31 (#27) and the Darwin Core reader 2027-01-01 (#28) · **Issues:** #7 (from the conventions repo's issue 605, rule 1) ·
**Produced by:** each tool's `NAMESPACE` on its default branch, read through the GitHub API, and
the `kind: tool` rows of the conventions repo's `ecosystem.yml` at `origin/main` · **Status:** settled at #7's
plan gate. Question 5 below was settled at #3's gate (2026-11-15), and questions 1 and 2 at
#2's (2026-11-16); questions 3 and 4 go to the gates of #4 and #5. Question 1's reader was built
in #26 (2026-11-25), whose gate also placed catch per length and the code overlay.

## One subject

peek turns detection records from any survey into what was there and how often it was missed.

- **In:** files on disk. Fetching them is bag's. Camera images and their metadata are flick's.
- **Interface:** one detection-record table. A camera day, an electrofishing pass and a PCR
  replicate all become visits and replicates, and no step downstream can tell which it was. Its
  schema is to live in crate (owner, 2026-11-15), and registering it there is #29. flick's photo
  tables are registered there (`nge/photo_files`, `nge/photo_links`).
- **Out:** tidy tables, and fit objects that carry their diagnostics. Never a formatted table, a
  map or prose: chef and gq render those, and report assembly is another repo's work.
- **Covariates:** read from link, fresh, wet, flooded, drift and knowledge, with provenance
  taken from each source.

## Every tool, checked for what peek would repeat

The 29 `kind: tool` rows of 2026-11-15, plus flick, re-read on 2026-12-17. The registry now has
31 tool rows: flick, peek and mm have joined, and altools has left. Exports
were matched against the words of peek's subject (detect, occupancy, event, effort, history,
camera, photo, species, taxon, activity, richness, capture, removal, visit, survey, sample) and
the hits read.

| tool | status | exports | relation to peek |
|---|---|---|---|
| link | active | 70 | peek reads from it: access, as a covariate |
| fresh | active | 50 | peek reads from it: habitat and network position, as covariates |
| wet | active | 60 | peek reads from it: flow and temperature, as covariates |
| flooded | active | 18 | peek reads from it: floodplain, as a covariate |
| drift | active | 33 | peek reads from it: land cover, as a covariate |
| knowledge | active | 70 | peek reads from it, and **it already reads fish records**: see below |
| crate | active | 15 | to hold the detection-record schema, which peek will read to with `crt_schema_*` (#29) |
| bag | active | 14 | fetches to disk; peek reads what it wrote |
| flick | active | 11 | owns camera images and their metadata; peek takes the records made from them. No overlap: `flk_organise_visit` files photos by the site visit they were taken during, which is not a detection |
| chef | active | not yet a package | peek hands it tidy tables |
| gq | active | 37 | peek hands it data for maps and figures |
| flows | active | not a package | the CI workflows peek already calls |
| fly | active | 12 | no overlap (`fly_camera_patb` is an airphoto camera model) |
| cd | active | 25 | no overlap |
| floodplains | active | not a package | no overlap |
| breaks | active | 1 | no overlap |
| diggs | active | 1 | no overlap |
| mc | active | 19 | no overlap |
| fpr | active | 85 | no overlap: its `fpr_photo_*` go to flick and `fpr_kable` to chef (the conventions repo's issue 605) |
| ngr | active, retiring | 46 | no overlap |
| xciter | active | 10 | no overlap |
| cred | active | 26 | no overlap |
| stacs | active | not a package | no overlap |
| rake | active | 5 | no overlap: scraping is a way of fetching |
| dff-2022 | dormant | not a package | no overlap |
| altools | dormant | 8 | no overlap |
| bookkeepr | dormant | not a package | no overlap |
| duncanfunctions | dormant | 7 | no overlap |
| efloraR | dormant | not a package | no overlap |
| a dormant private repo | dormant | not a package | no overlap |

The first-user repo's issue 48 step 8 checked four of these (knowledge, ngr, chef, fpr).

## knowledge already reads fish records

knowledge turns the provincial FDIS electrofishing export and the Fish Data Submission workbooks
into site visits: `knw_fdis_place()` and `knw_fdis_quality()` place and filter the visits,
`knw_fiss_visits()` reads the workbooks "as visits, with the effort they recorded", and
`knw_fdis_species()` returns "catch, presence and absence per FDIS site visit and species".

That presence and absence is what was caught, with no model of what was missed, so the two
subjects do not overlap: knowledge says where sampling did and did not catch a species, and peek
says how often a species that was there was missed. The reading does overlap, and is
split: knowledge reads the export and publishes its passes, and `pk_records_fdis()` (#26) reads those
files into detection records. #2 built the steps after the read.

## Where the first-user repo's functions go

The first-user repo's scripts held the functions peek began from. Each group below goes to one of the
seven families (CLAUDE.md, "Names and families"), out of peek, or to the owner as a question. Of those
that go to a family, all are built but three: the readers of a weir's counts (#193) and of an underwater
camera trap's workbook (#194), and the Bayesian checks, which wait on a Bayesian backend. Read from the first-user repo's `origin/main` at `9f3efd3`, by the
functions each script defines.

| the first-user repo script | what it does | goes to |
|---|---|---|
| `wi_bundle_read.R`, `wi_checks.R` (`wi_checks`, `wi_dms_res`) | read and check a Wildlife Insights bundle | `records`: `pk_records_wi()` (#25) |
| `bruv_to_wi.R` | read two Darwin Core archives of baited video into the same shape | `records`: `pk_records_dwca()` (#28) |
| `andreafsky_to_wi.R`, `lhoste_to_wi.R` | read a weir's counts and an underwater camera trap's videos into the same shape | `records`, not built: #193, #194 |
| `goby_occupancy.R`, `pike_occupancy.R` (the reading) | read PCR results, a column or a row for each PCR | `records`: `pk_records_pcr_wide()`, `pk_records_pcr_long()` (#27) |
| `fdis_passes.R` | read electrofishing passes | `records`: `pk_records_fdis()` (#26), from knowledge's per-pass files |
| `wi_course_tables.R` | independent events, effort and detection histories by season | `events`, `effort`, `history` |
| `fdis_functions.R` (`fdis_detect`), `occupancy_by_days.R` | histories from passes; visit length | `history`; `fdis_detect()`'s rows for a species a code hid are written by `pk_records_fdis()` (#26) |
| `goby_occupancy.R`, `pike_occupancy.R`, `bruv_occupancy.R`, `wi_models.R`, `activity_by_hour.R` | the fits | `fit`: single-season occupancy is `pk_fit_occupancy()` (#3); multi-scale occupancy #11, activity overlap #13, richness #14. Removal (#12) has no script in the first-user repo |
| `goccu_check.R` (`sim`, `nll_product`) | a simulation and our own likelihood | `sim`, `fit` (#11) |
| `wi_models.R` (`mcmc_check`), `wi_occupancy_plots.R` (`occ_ppc`) | convergence and posterior predictive checks | `diag`, once a Bayesian backend is taken; none is (#3) |
| `wi_checks.R` (`wi_country_get`, `wi_wdpa_get`), `wi_bundle_read.R` (`wi_public_counts`), `data_fetch.R` | fetch over the network | out: bag |
| `species_table.R`, `species_taxa.R`, `species_names_check.R` | species names and taxonomy, looked up over the network | out, home not settled: question 2 |
| `wi_occupancy_plots.R` (the plots), `*_render.R`, `*_bib.R`, `site_*.R`, `deck_text.R`, `references_write.R` | figures, report and site assembly | out: gq, another repo's report assembly, or the first-user repo's own |
| `wi_covariates.R`, `fdis_covariates.R`, `fdis_functions.R` (`fdis_access_mask`) | join covariates to sites | **no family: question 3** |
| `fdis_functions.R` (`fdis_codes_overlay`) | which codes hide brook trout and mountain whitefish | out: knowledge's code table (owner, 2026-11-24, #26), which holds it from knowledge 0.22.0 |
| `wi_write.R` (`write_wi`), `wi_course_tables.R` (`wi_course_tables_write`) | write records out, to a platform's format | **no family: question 4** |
| `goby_occupancy.R`, `pike_occupancy.R` (`ci`, `fit_row`, `mm_row`), `wi_occupancy_plots.R` (`occ_samples`, `occ_vs_elevation`, `det_vs_effort`) | estimate and prediction tables from a fit | on the fit: `fit$estimates`, `fit$coefficients` and `predict()` (question 5, settled). The model-comparison rows (`fit_row`, `mm_row`) read `fit$aic` |
| `fdis_functions.R` (`fdis_catch_per_length`) | catch per length of stream fished | out (owner, 2026-11-24, #26): no family takes it; the reader keeps fished length, width and area on every pass, so a caller computes it |

## Open questions

1. **Settled: knowledge publishes passes, and peek reads them** (owner, 2026-11-16, #2's gate).
   Measured on knowledge 0.4.42: its tables sum catch and effort over a visit's passes
   (`scripts/0230-fdis-load.R`, "Catch and effort sum over passes"; `knw_fiss_visits()` sums
   `ef_seconds`), so they cannot feed a removal estimate. Its load script builds the per-pass
   table before it sums. knowledge published it from 0.4.46 (`knw_fdis_passes()`), and peek's
   reader, `pk_records_fdis()` (#26), reads those files: the ecosystem keeps one parser of the
   export.
2. **Settled: bag fetches names, and peek joins a file** (owner, 2026-11-16, #2's gate).
   the first-user repo's `species_table.R`, `species_taxa.R` and `species_names_check.R` look names up
   through rgbif and iNaturalist. A lookup over the network is a fetch, so it is bag's. peek
   keeps each name as the source wrote it (`research/records.md`) and joins a names file from
   disk when the caller gives one.
3. **Covariates have no family.** The boundary says peek reads them from our tools, with
   provenance, and three scripts do it. A stem (`covs`, say) is the owner's to add. For #4's gate.
4. **Writing records out has no family.** #5 has peek publish to Camtrap DP and Darwin Core.
   Either `records` widens to read, check and write, or writers get a stem. For #5's gate.
5. **Settled: tables made from a fit live on the fit** (owner, 2026-11-15, #3's gate). Every
   fit carries a tidy `estimates` table, a `coefficients` table and a `diagnostics` table, and
   `predict()` returns a tidy table for covariate values the caller chooses. No eighth stem.
