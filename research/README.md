# Research

What is known about peek's design, kept current. Each file is one topic, revised in place;
`git log --follow` is its history. The story of the work that found it is in
`planning/archive/`, and the measurements are in `data-raw/logs/`.

| file | what it covers |
|---|---|
| [`boundary.md`](boundary.md) | Where peek stops: its one subject, every ecosystem tool's relation to it, where peeking's functions go, and the questions still open |
| [`records.md`](records.md) | The detection-record table: what a row is, its columns, how each source fills them, and what it leaves to the reader |
| [`dependencies.md`](dependencies.md) | Every package peek could build on, measured, with a use, wrap or build recommendation |
| [`dependencies.csv`](dependencies.csv) | The measurements behind `dependencies.md`, one row per candidate, written by `data-raw/dependencies_measure.R`. `data-raw/dependencies_tables.py` rewrites the document's tables from it, and `data-raw/dependencies_rule.R` is the rule that fills its `rule_out` and `rule_untested` columns |
| [`recovery.md`](recovery.md) | What each model is measured to do on surveys simulated from known values: the designs, the bar, bias and coverage, where it fails and which check says so; what a fit reports at a boundary, and the rule the boundary check holds fitted values to |
| [`recovery_designs.csv`](recovery_designs.csv), [`recovery.csv`](recovery.csv), [`recovery_flags.csv`](recovery_flags.csv), [`recovery_gof.csv`](recovery_gof.csv), [`recovery_starts.csv`](recovery_starts.csv), [`recovery_states.csv`](recovery_states.csv) | The measurements behind `recovery.md`, written by `data-raw/recovery_run.R`. `data-raw/recovery_tables.R` rewrites the document's tables from them |
| [`recovery_smoothing.csv`](recovery_smoothing.csv), [`recovery_interval.csv`](recovery_interval.csv) | For activity overlap (#13): how far the mean estimate sits from the truth for each of 45 pairs of patterns, by detections and by smoothing, written by `data-raw/overlap_smoothing.R`; and the coverage of three bootstrap intervals on each standard design, written by `data-raw/overlap_interval.R`. `data-raw/recovery_tables.R` writes their tables in `recovery.md`, "Activity overlap", each held to its bundle |
| [`recovery_range.csv`](recovery_range.csv), [`recovery_range_theirs.csv`](recovery_range_theirs.csv) | For richness (#14): how far the mean estimate sits from the number of species, how often its interval and iNEXT's own hold it, and how far the coverage estimate sits from the surveys' own, for four spreads of detection at eight numbers of units; and how often iNEXT's interval for the sample coverage holds it at three; both written by `data-raw/richness_range.R` and read in `recovery.md`, "Richness and coverage" |
| [`recovery_penalised.csv`](recovery_penalised.csv) | Bias, coverage and boundary shares of occupancy fitted unpenalised and with three weak penalties on every design (#23), written by `data-raw/recovery_run-penalised.R`; read in `recovery.md`, "A penalised fit" |
| [`bayesian_alignment.md`](bayesian_alignment.md) | The pattern every model follows, read against *Statistical Rethinking* and *Bayesian Data Analysis*: 53 choices, each tied to its line of code, with a verdict, and a page where the verdict is about the books; what should change and what to measure, and what the verdicts mean for the next four models. Held by `data-raw/bayesian_alignment_check.R` |
| [`references.md`](references.md) | The citations in the articles, the function documentation, the README and NEWS, read against the page of the work that says it wherever a copy of the work could be had: what is supported, what is supported in part, what was corrected and what is filed |
| [`references.csv`](references.csv), [`references_sources.csv`](references_sources.csv) | The record behind `references.md`: one row per citation, with a verdict and, where the work was read, its page and words from it, and one row per work, with the copy read. `data-raw/references_check.R` holds the page and quote of each row for a work in the group library to its PDF, and `tests/testthat/test-references.R` holds each line of an article that cites a work by its key, each entry of a function's references and each literature entry of a `.bib` to a row |
| [`public.md`](public.md) | Going public: the bar a release clears first, row by row with its state and artifact; what was found when every surface that turns public at the flip was read, by count; and the steps of the flip |

Naming: `<topic>.md`, revised in place, from 2026-11-15.
