# Findings — Backlog move 15: Latin-1 names in the history steps (#140)

## Issue context

#140 is batch 19 of move 15; its measurements are #135's. Body of #140 (read at the plan):
a history builds from a table whose visit or replicate labels are spelled in Latin-1, and in a C
locale a name spelled both in Latin-1 and in UTF-8 stays one name in every step after the read.
Remedy: one unit key shared by every step after the read and the steps' own text keys, fixed with
one test-and-mutation chain, with a test in a C locale reached through the argument that reaches
it and a mutation row for each fix. Not `enc2utf8()` on its own. At the gate: which spelling a
unit's name carries where one name comes in two (the first, as `unique()` keeps it, unless the
owner says otherwise).

## Measured at the plan (2026-12-18, `main` at `9b3d87d`, R as installed on this Mac)

- #135's first case stops: `invalid multibyte string at '<e9>t<e9>'` (a Latin-1 visit, UTF-8 locale).
- #135's second case, C locale: `pk_history_build(y, "deer", visit = "replicate")` gives
  `Rivi<e8>re / v1  0 NA` (the detection lost); `nrow(pk_effort_tally(y, by = "day"))` is 20.
- `pk_records_check(y)` passes the table, with two units where there is one site's two spellings.
- `pk_history_units(y, by = "visit")` returns two `site` names, `Rivi<e8>re / v1` and
  `Rivi<U+00E8>re / v1`, for one place.
- `en_US.ISO8859-1` is installed here, so the Latin-1 session case can be tested in-process.
- `records-columns.R`, `pk_records_check.R`, `pk_effort_tally.R` and `pk_history_build.R` sit in
  `recovery_sources_none` (`R/recovery.R`), and the history times and units files in
  `records_steps`: no model's digest reads any, so no logged run.

## Errors Encountered

| Error | Resolution |
|-------|------------|

## Re-run of #135's three cases against the branch (2026-12-19, Phase 3 committed, `54b51d6`)

- UTF-8 session: a Latin-1 visit label `été` builds (`pk_history_build(visit = "visit")` columns `b`, `été`; `main` stopped with `invalid multibyte string`).
- C locale: one site in Latin-1 and in UTF-8, `visit = "replicate"`: one row `Rivière / v1` with `1 0` (`main`: `1 NA`, and the name as the escape `Rivi<e8>re`); `pk_effort_tally(by = "day")` has 10 rows (`main`: 20); `pk_history_units(by = "event")` returns one `site`, `Rivière / e`.
- `en_US.ISO8859-1` session: `text_rank(c(a, u, o))` and `text_rank(c(o, u, a))` for unknown-encoding `àx`, UTF-8 `àx` and `łx` give `1 1 2` and `2 1 1`: one name, one rank, whichever row comes first (`main`: `2 2 1` and `2 1 1`: the first row's rank depends on table order).
