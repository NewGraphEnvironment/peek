# Findings — Dependency survey: add flick now its repo exists, and measure again (#15)

## Issue context

**If we do it:** peek's dependency survey and boundary notes measure flick as the package it now is, so a choice between building on flick and building around it rests on the repo, not on "has no repo yet". **If we never do:** `research/boundary.md` and `research/dependencies.md` keep saying flick has no repo, and the survey's candidate list leaves it out.

## Problem

The issue-7 archive README owes this: "`data-raw/dependencies_candidates.csv` gains flick's repo once it exists, and the survey is measured again". flick's repo now exists and is scaffolded (flick's issue 1, merged 2026-11-16 UTC), with no functions yet. `research/boundary.md` and `research/dependencies.md` still say flick has no repo.

## Proposed Solution

Add flick to `data-raw/dependencies_candidates.csv`, re-run `data-raw/dependencies_measure.R`, commit the log under `data-raw/logs/dependencies_measure/`, and revise the two research files. A scaffold with no functions measures thin, so this can wait until flick's names and boundary issue lands, which gives the survey something to read.


## Also owed: knowledge's row (added by #26)

#26 added knowledge to `data-raw/dependencies_candidates.csv` and gave its verdict in `research/dependencies.md` (wrap: in Suggests for the electrofishing reader's one call to `knw_fdis_species()`), but kept its row out of `research/dependencies.csv`, whose rows are measured on one day (`data-raw/dependencies_rule_check.R` refuses two dates). The full re-measure here writes that row; `data-raw/dependencies_tables.py` then needs a `VERDICT` entry for knowledge, and the prose paragraph naming the row as pending is revised. Its one-package measurement is `data-raw/logs/dependencies_measure/20261124_i26_dependencies_measure_knowledge.txt`.

## Also: the file is over the research check's line

`research_check.sh` flags `research/dependencies.md` at 3,068 words against its line of 3,000 (backlog pass, 2026-11-26). When this issue revises the file, revise in place and cut what the new measurement supersedes, so it comes back under.


## Decisions

- 2026-12-17: measure flick in the survey now. Taking flick on as a dependency, to show the odd photo in reports, comes later, once the photo handling is settled; this issue does not add it.


## Errors Encountered

| Error | Resolution |
|-------|------------|
