# Plan review — #7

Plan agent, spawned 2026-11-15 18:54 UTC, returned about five minutes later, after Phase 1 and
Phase 2 had landed. Its findings, each with what was done. Probed before acting where marked.

| # | finding | verdict | action |
|---|---|---|---|
| B1 | crate is public, so the crate issue Phase 5 files is public text, and "for peek" names a private repo | confirmed (`gh api repos/NewGraphEnvironment/crate`: public) | not filed here: drafted, shown to the owner, filed with #2 when the columns exist |
| G1 | the first-user repo functions with no family: covariates, writers, estimate and prediction tables, taxonomy, `fdis_catch_per_length()` | confirmed by reading the function list | function-to-stem map added to `research/boundary.md`; a new stem is the owner's, asked in the final report |
| G2 | metric sources: downloads and CRAN checks exist on CRAN only; no dates on REST tags; `NeedsCompilation` absent from a source DESCRIPTION; system requirements are transitive; record codecov's stamp; r-universe gives off-CRAN reverse dependencies | confirmed (r-universe endpoint probed: 200 for a registered owner, 404 otherwise) | script gains r-universe, coverage stamp, transitive system requirements, visibility; downloads were already gated on CRAN presence; tags are counted, dates come from releases and CRAN |
| G3 | no decision rule; "build our own" rows have nothing measured | confirmed | rule written to `findings.md` before any result was read |
| G4 | peek#5 lists the same reading packages; peek#8 needs a public/private column; rgbif is used for taxonomy in the first-user repo | confirmed | visibility column; pointers in Phase 5; rgbif's row says what the first-user repo uses it for |
| O1 | issue edits before merge link to a file not yet on main | confirmed | bodies name the path and the PR, no URL to main |
| O2 | the stem map must precede the broadcast | accepted | map lands in Phase 2b, before Phase 5 |
| A1 | "26 repos on 2026-10-13" was a last-push count, since overwritten | plausible | acceptance is the day flagged and the difference explained |
| A2 | 29 tool rows plus flick is 30 | already so | none |
| A3 | crate's registry has no photo-table row yet | confirmed (`crate_registry.csv`) | wording changed to "planned" |
| S1 | candidate search is unbounded; NEWS hand-read for all | accepted | list closed at 51 rows; NEWS read for the candidates recommended use or wrap |
| S2 | git history goes public at the flip, so `research/` cannot be cleaned later | accepted in part | `research/dependencies.md` is written as public text; `boundary.md` already names private repos, as CLAUDE.md does, and peek#8 step 1 owns that |
| Ac1 | naming test is sound under both runners; it would flag a re-export | accepted | none |
| Ac2 | pkgdown accepts empty selectors, but a documented topic outside the seven sections fails `check_pkgdown()` | accepted | sentence added to CLAUDE.md |
| Ac3 | name the fields that change with the date | accepted | named in `research/dependencies.md` |
