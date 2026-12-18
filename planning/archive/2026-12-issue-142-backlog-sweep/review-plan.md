# Plan review of the backlog sweep 2026-12-18 (#142)

Blockers raised: 0
Owner forks: 0

A Plan agent read the plan, the drafted text, #137, #139, pull requests #128 and #136, move 15's
plan and the code they name, on 2026-12-18. Each finding was checked before it was folded.

## Findings and verdicts

1. **Gap: #139's cost was stated for every option and is true of some.** Confirmed:
   `recovery_code_digest()` hashes the parsed code, so help text costs no run; `records_steps` is
   outside every digest, so a helper costs none; `check_terms()` is in `R/utils.R` and called by two
   models. Folded: the cost by option, in the paragraph, the bullet and #139's drafted text.
2. **Gap: #139 was compared with the open moves and not with the singles on the same fit.**
   Confirmed for #107 and #38. Folded: named beside each other in the bullet, not batched, since
   each has its own gate.
3. **Ordering: the helper option has an unstated wait on move 13**, which settles what a history's
   column is. Confirmed in batches 17 and 18. Folded in the bullet.
4. **Ordering: the top three put a move with no code ahead of a finished pull request that edits
   the same files.** Confirmed: #128 and move 15 share `R/pk_history_times.R`, its test,
   `data-raw/recovery_mutate.R` and `NEWS.md`. Folded: #121 first, move 15 second.
5. **Acceptance: the edit to #139's body had no drafted text.** Folded: the text is in
   `findings.md`, with what was not measured.
6. **Assumption: #137 "would conflict" with #136 holds in one file of three.** Confirmed by the
   hunks: only `research/dependencies.md` has the same lines. Folded.
7. **Assumption: #136 rewrites the paragraph around #137's third claim.** Confirmed. Folded: the
   bullet says each claim is read again on `main` first.
8. **Scope: the resume block must carry no home path.** Folded: the block is read before the push.

Checked and held, by the review: the frozen set against the live list, the placed count, the
draft's coverage and lanes, #137's and #139's cited lines, no open batch that either fits, no
closure missing, and the simulation, which it ran again with every figure the same.

## Files the plan names

```
planning/backlog.md
planning/active/findings.md
R/utils.R
R/pk_fit_occupancy.R
R/recovery.R
R/records-columns.R
research/boundary.md
research/dependencies.md
research/lessons.md
CLAUDE.md
```
