# #103: Backlog move 10, before the flip

## Outcome

peek is written as public from here. `.claude/visibility` reads `pre-public`, and the conventions
below `CLAUDE.md`'s marker are rebuilt as for a public repository (#8's decision 3).

The owner's remedy of 2026-11-27 (#8's decision 2) is applied to the repository's side:
- The current tree is scrubbed of private names in 117 files, most of them in `planning/archive/`. History is not rewritten.
- The text above `CLAUDE.md`'s marker went from 52,838 to 24,925 bytes. Its 93 dated lessons moved word for word to `research/lessons.md`, grouped by topic, and the course rule moved to private session memory.
- `data-raw/public_scan.py` counts the current text of issues and pull requests apart from their earlier revisions, counts the R&D tracking line as its own kind, reads merge diffs, and has a tree-only form that `CLAUDE.md` says to run before a branch is archived.
- `research/public.md` holds the remedy, the new counts and the flip's first three steps.

The current text of issues and pull requests (123 lines in 34 items) was #110, filed by this move and then taken into its pull request at the owner's word: 33 texts rewritten through the API, after which current text holds only the R&D tracking line. The 8 earlier revisions of #8 and #6 that name the course, which the owner deleted by hand, are listed by `data-raw/public_revisions_list.py`, which exits 0 once none is left; #27's earlier revisions were left, by the owner's choice. The one comment in `R/recovery-occupancy.R` rides #107's logged run, if it pays for one.

What was learned is that a scrub and the scan that checks it shared one set of hand-written patterns, so a form no pattern named was invisible to both. The first three review rounds found these forms:
- the first-user repo's name capitalised or inside an identifier;
- a host name inside an identifier;
- a reversed path form of the course's name;
- a second login's config directory.

The loop ended on an enumeration of every private term as a bare string over every tracked file, not on a quiet round.

## Measurement

`data-raw/public_scan.py` read every surface six times on 2026-11-29. The last run was at `fefe3a2`, from 23:17 to 23:33 UTC, over 897 commits, 81 issues, 30 pull requests and 309 of 312 Actions logs, with a kind for the two repos' names the owner asked to have scrubbed after the pull request opened:
- **The tree:** 5 accepted lines (the occupancy comment, and four test placeholder paths), and one line of this move's own notes, reworded after the run. `CLAUDE.md` above the marker holds none of the counted kinds; below it, 29 lines of the conventions repo's own text.
- **The current text of issues and pull requests:** 123 lines in 34 items.
- **History:** 252 commits hold a name.
- **The Actions logs:** 2 lines, commit subjects a checkout step printed. **The 44 commits only `gh-pages` holds:** none.

The first scan read only 64 Actions logs: the API's hourly limit, shared with other work on the account, refused the rest. Each later run waited for the reset first.

The first reading's single `github` column counted an edited item's current body twice, since GitHub lists the newest edit with the current text. The split fixes that.

The review enumeration covered 93 terms over 742 files, and every hit was accepted or was not the name (`review-enumeration.md`). The planted-defects runner gave 118 of 118. The tests that read edited files pass. No file under `R/` changed, so no bundle digest moved.

## Evidence

The scan's counts by kind and surface are in `research/public.md`, "What becomes public". The places behind them, the terms and the substitution map are kept in the first-user repo's issue 51, as they name what must not be published. The review is `review-round1.md` to `review-round3.md`, `review-enumeration.md` and `review-verdict.md` here.

Closed by: the pull request for branch 103-backlog-move-10-before-the-flip-write-as
