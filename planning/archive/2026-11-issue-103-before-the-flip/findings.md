# Findings — Backlog move 10: Before the flip (#103)

## Issue context

**If we do it:**
- From this merge on, no commit, issue or pull request adds to what the flip has to clean.
- The tree, `CLAUDE.md` and the issue text get scrubbed while the bar's last rows are still being met.
- The flip becomes the nine steps of `research/public.md` and nothing more.

**If we never do:**
- Every commit until the flip adds to the counts. History already holds the private names in 102 commits, the issues and PRs in 272 lines of private `name#N` references and 322 naming the first-user repo.
- The choice between rewriting history and publishing a fresh repository gets made on flip day, under time pressure, by whoever needs peek public.

Move 10 of `planning/backlog.md`. Run `/planning-init <this issue>`. It does not flip the repository and does not cut the release; both stay in #8.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 10. It places those issues nowhere in `planning/backlog.md`.

## Batch 13: before the flip

**Why here:** three pieces of work, all in `CLAUDE.md`, `planning/` and the issue text:
- the remedy #8 left open (decision 2, "decided after Phase 2's counts");
- the `--pre-public` run #8 deferred to a follow-up (decision 3, still not done: `.claude/visibility` reads `internal`);
- the text above `CLAUDE.md`'s marker: 48 KB against the 30 KB line the conventions repo sets for it. 39 lines are flagged by `check_public_render.sh --above`, 2 of them citing other private repos.

Each one stops a count from growing, so doing them early is cheaper than doing them at the flip.

**Touches:** `CLAUDE.md`, `.claude/visibility`, `.claude/settings.json`, `.gitignore`, `planning/archive/`, `research/public.md`, `data-raw/public_scan.py`, issue and pull request bodies; `R/recovery-occupancy.R`, one comment naming the first-user repo.

**Decided (owner, 2026-11-27, before the plan):**
1. **History: scrub what is current, rewrite nothing.** The tree, `CLAUDE.md` and the current text of issues and pull requests are cleaned of private names; git history, earlier revisions of issue and pull request text, and renamed titles stay as they are, and peek is flipped in place (no fresh repository). From here, `.claude/visibility` set to `pre-public` keeps new text public-safe, which is the procedure that should have held from the first commit.
2. **Issues and pull requests** (follows from 1): their current bodies and comments are edited; their earlier revisions stay.
3. **The tree's lines in `planning/archive/`** (follows from 1): rewritten in place; the old text stays in history.
4. **The course section above the marker:** moved to private session memory, and removed from `CLAUDE.md`.

**Confirmed (owner, 2026-11-27):** flip in place, with 2 and 3 as written; a fresh repository was weighed and set aside, because a new repository taking the name breaks GitHub's rename redirect and every existing link to this repository's issues and pull requests (about 130 in the organisation's other repositories, the R&D record's among them) would land on the new one.

**The one exception to keeping earlier revisions:** the revisions that name the course or its instructor (#8 and #6, counted in the scan) and the earlier revisions of #27's body, which hold a survey design that stays private, are deleted by hand in the web UI ("edited" menu), each checked afterwards through GraphQL `userContentEdits`. Git history is not rewritten.

The R&D tracking line in pull request bodies stays: it is the one private reference the conventions keep on purpose.

**What the plan settles:**
- The run order is `--pre-public` first (so this move's own text is written as public), then the `CLAUDE.md` slimming into `research/`, then the scan run again.
- The one comment in `R/recovery-occupancy.R` is in occupancy's recovery sources, so editing it costs a logged run. It rides the next move that pays for that run, or waits.

| issue | title |
|---|---|
| #8 | Going public: the bar a release clears first, and the steps of the flip (decisions 2 and 3) |

Relates to #9, #8; the places behind the counts are listed in the first-user repo's issue 51.



