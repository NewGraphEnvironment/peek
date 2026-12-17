# Plan review of #127 (backlog sweep 2026-12-15), 2026-12-15

Blockers raised: 1
Owner forks: 0

A Plan agent read `task_plan.md`, `findings.md`, the draft of `planning/backlog.md`, every open
issue's body and comments, pull request #128 and the code the issues name. Each finding below
was probed before it was folded or declined.

## Blocker

- **B1. Batch 16's remedy, `enc2utf8()`, is one the repo rejected.** Probed:
  `R/pk_history_times.R:284-295` sorts through `text_order()`, a copy marked "bytes", and says
  `enc2utf8()` "would rewrite such text as escapes in a C locale"; `data-raw/recovery_mutate.R:6161`
  plants `enc2utf8()` as the defect `times-taxa-enc2utf8`. **Folded:** batch 16 and umbrella 12
  name `text_order()` and `text_sorted()` where they are, never `R/utils.R`, with tests in any
  locale.

## Gap

- **G1.** Batch 17 lacks `R/pk_records_wi.R` and `vignettes/wildlife-insights.Rmd`, whose UTC-day
  text #128 leaves and #125 changes. **Folded.**
- **G2.** Batch 18 lacks `tests/testthat/test-recovery-bundle.R` and a log directory for its
  script. **Folded** (a new `data-raw/logs/richness_units/`).
- **G3.** Batch 16 does not say where the shared sort lives; `R/utils.R` costs five logged runs.
  **Folded** with B1.
- **G4.** Closing #8 leaves `research/public.md` saying step 9 is left. Probed: line 5 and step 9
  say so. **Folded:** a build checkbox edits it when open decision 1 is a; acceptance widened.
- **G5.** #38's singles line says it shares move 8's logged runs; move 8 merged. **Folded:**
  reworded.
- **G6.** #9's member table lacks #118, #125 and #126. **Declined:** the track's table is kept
  by the issues on it; the report names it, and this pass edits no other issue's body.

## Assumption

- **A1.** Batch 18's "no logged run" holds only if #59's measurement adds nothing to
  `R/recovery-richness.R`. Probed: `repeat_visits` and `repeat_few` are at lines 195-196, in
  richness's recovery sources. **Folded** as a constraint in batch 18 and umbrella 14.
- **A2.** `pk_history_units()` sorts no text. Probed: line 247 sorts `row` and `piece_start`.
  **Folded:** batch 16 covers three steps, and the `**Verified:**` line says so.
- **A3.** "One run" of #79's script is three, and it needs a fixes file and the first user's
  bundles. **Folded:** batch 17 says the script is extended and runs once per survey, where the
  bundles are.
- **A4.** `_pkgdown.yml` needs no edit (`starts_with("pk_history_")`, line 22). **Folded:**
  dropped from both Touches lines.
- **A5.** `research/records.md` (2,695 words now) crosses 3,000 after #128. **Folded** as a note
  in batch 17.

## Ordering

- **O1.** #126 waits on move 13 for no reason; its tie to #59 is a topic. **Folded:** #126 is a
  single after #128, and batch 18 is #59 alone.
- **O2.** The top three skipped move 12 before move 13. **Folded:** #128 and move 12 side by side,
  then move 13.
- **O3.** Move 12 and #128 share the mutation table and `NEWS.md`, which `lanes` cannot see.
  **Folded** as a note in the lanes section and the top three.
- **O4.** #27's decision 3 changes `pk_history_build()`. Probed: decision 3 in its body.
  **Folded:** its singles line says it follows move 13.

## Scope

- **S1.** Batch 18 was two pull requests with no shared cost. **Folded** with O1.
- **S2.** Batch 17 is large. **Folded:** its plan may split #122 or #125 out.

## Acceptance

- **Ac1.** The draft encodes only decision 1 a. **Folded:** "Decided at the gate" says what b
  changes in the file.
- **Ac2.** The richness numbers ran backwards. **Folded:** the sentence went with O1.
- **Ac3.** Umbrella 12 overstated the overlap with move 14. **Folded.**
- **Ac4.** `research/README.md` flagged undated. **Declined:** `research_check.sh` from the conventions repo's
  published tree, run 2026-12-15, prints no line for it.
- **Ac5.** Public text: nothing private in the plan, draft or umbrellas. The body of pull request
  #128 carries the R&D tracking cross-reference `/gh-pr-push` writes, the one private pointer the
  conventions allow. **No change.**

## Files the plan names

```
planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
planning/active/progress.md
planning/active/backlog_draft.md
research/public.md
.claude/visibility
CLAUDE.md
```
