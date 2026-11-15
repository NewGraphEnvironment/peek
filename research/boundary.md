# Where peek stops: its boundary with the rest of the ecosystem

**Verified:** 2026-11-15 · **Issues:** #7 (from NewGraphEnvironment/soul#605, rule 1) ·
**Produced by:** each tool's `NAMESPACE` on its default branch, read through the GitHub API, and
the `kind: tool` rows of soul's `ecosystem.yml` at `origin/main` · **Status:** settled at #7's
plan gate; the two open questions below go to #2.

## One subject

peek turns detection records from any survey into what was there and how often it was missed.

- **In:** files on disk. Fetching them is bag's. Camera images and their metadata are flick's.
- **Interface:** one detection-record table. A camera day, an electrofishing pass and a PCR
  replicate all become visits and replicates, and no step downstream can tell which it was. Its
  schema lives in crate (owner, 2026-11-15), beside flick's photo-table schema; the columns are
  fixed in #2 and registered then.
- **Out:** tidy tables, and fit objects that carry their diagnostics. Never a formatted table, a
  map or prose: chef and gq render those, and report assembly is NewGraphEnvironment/logic#90.
- **Covariates:** read from link, fresh, wet, flooded, drift and knowledge, with provenance
  taken from each source.

## Every tool, checked for what peek would repeat

All 29 `kind: tool` rows, plus flick, which soul#605 plans and which has no repo yet. Exports
were matched against the words of peek's subject (detect, occupancy, event, effort, history,
camera, photo, species, taxon, activity, richness, capture, removal, visit, survey, sample) and
the hits read. peek has no row in `ecosystem.yml` yet (NewGraphEnvironment/soul#868).

| tool | status | exports | relation to peek |
|---|---|---|---|
| link | active | 70 | peek reads from it: access, as a covariate |
| fresh | active | 50 | peek reads from it: habitat and network position, as covariates |
| wet | active | 60 | peek reads from it: flow and temperature, as covariates |
| flooded | active | 18 | peek reads from it: floodplain, as a covariate |
| drift | active | 33 | peek reads from it: land cover, as a covariate |
| knowledge | active | 70 | peek reads from it, and **it already reads fish records**: see below |
| crate | active | 15 | holds the detection-record schema; peek reads to that shape with `crt_schema_*` |
| bag | active | 14 | fetches to disk; peek reads what it wrote |
| flick | planned | none yet | owns camera images and their metadata; peek takes the records made from them |
| chef | active | not yet a package | peek hands it tidy tables |
| gq | active | 37 | peek hands it data for maps and figures |
| flows | active | not a package | the CI workflows peek already calls |
| fly | active | 12 | no overlap (`fly_camera_patb` is an airphoto camera model) |
| cd | active | 25 | no overlap |
| floodplains | active | not a package | no overlap |
| breaks | active | 1 | no overlap |
| diggs | active | 1 | no overlap |
| mc | active | 19 | no overlap |
| fpr | active | 85 | no overlap: its `fpr_photo_*` go to flick and `fpr_kable` to chef (soul#605) |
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
| kmlr | dormant | not a package | no overlap |

peeking#48 step 8 checked four of these (knowledge, ngr, chef, fpr).

## knowledge already reads fish records

knowledge turns the provincial FDIS electrofishing export and the Fish Data Submission workbooks
into site visits: `knw_fdis_place()` and `knw_fdis_quality()` place and filter the visits,
`knw_fiss_visits()` reads the workbooks "as visits, with the effort they recorded", and
`knw_fdis_species()` returns "catch, presence and absence per FDIS site visit and species".

That presence and absence is what was caught, with no model of what was missed, so the two
subjects do not overlap: knowledge says where sampling did and did not catch a species, and peek
says how often a species that was there was missed. The reading does overlap. #2 plans an FDIS
reader carried over from peeking's `fdis_passes.R`.

## Open questions, for #2's plan gate

1. **Does peek read the FDIS export itself, or take knowledge's visits?** It turns on whether
   knowledge's tables keep catch per pass, which a removal estimate needs and
   `knw_fdis_species()`'s per-visit sum does not show. Not measured here.
2. **Species names and taxonomy have no family.** peeking's `species_table.R`,
   `species_taxa.R` and `species_names_check.R` look names up through rgbif and iNaturalist. A
   lookup over the network is a fetch, so by the rule above it is not peek's; where it goes is
   not settled.
