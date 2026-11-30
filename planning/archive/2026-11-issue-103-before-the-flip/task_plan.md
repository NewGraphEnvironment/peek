# Task: Backlog move 10: Before the flip: write as public from here, and scrub what is current (#103)

**If we do it:**
- From this merge on, no commit, issue or pull request adds to what the flip has to clean.
- The tree, `CLAUDE.md` and the issue text get scrubbed while the bar's last rows are still being met.
- The flip becomes the nine steps of `research/public.md` and nothing more.

**If we never do:**
- Every commit until the flip adds to the counts. History already holds the private names in 102 commits, the issues and PRs in 272 lines of private `name#N` references and 322 naming the first-user repo.
- The choice between rewriting history and publishing a fresh repository gets made on flip day, under time pressure, by whoever needs peek public.


## Context

peek turns public at the flip (#8). Every commit, issue and pull request until then adds names
that the flip has to clean. The owner decided on 2026-11-27: scrub what is current, rewrite no
history, and flip in place. Batch 13 has three pieces: the `--pre-public` run that #8 deferred
(decision 3), the remedy #8 left open (decision 2), and the text above `CLAUDE.md`'s marker.
That text is now **52.8 KB against the conventions repo's 30 KB line**, and `check_public_render.sh --above`
flags **69 lines** of it: 67 cite only `peek#N`, and 2 cite other private repos (the conventions repo's rule 1
and the governance repo's report assembly).

Measured today at `6268c04`, with the terms of the #8 scan:
- **The tree:** about 530 lines. 443 are in `planning/archive/`: hosts 146, the first-user repo 169,
  private `name#N` 70, home paths 54, the course 2. Outside the archive, the lines are in
  `data-raw/records_fdis_compare.R` (24) and its log and README (9), `research/boundary.md`
  (17), the two dependency CSVs and `research/dependencies.md`, `research/records.md`,
  `research/recovery.md`, `research/README.md`, `planning/backlog.md` (5),
  `data-raw/bayesian_alignment_mutate.py` (1), `research/public.md` (1),
  `R/recovery-occupancy.R` (1) and `tests/testthat/test-recovery.R` (4, the placeholder
  home path with a placeholder name that `home_tilde()` is tested on).
- **Issues and pull requests, current text only** (titles, bodies, comments): 123 lines across
  20 issues and 29 pull requests.

## Decided at the gate (owner approved the plan, 2026-11-29)

1. **The split** (a scope fork, so it is yours). This pull request takes the repository side:
   `--pre-public`, `CLAUDE.md`, the tree, and the scan. The current text of issues and pull
   requests goes to a new issue naming move 10, together with the three revision deletions you
   make by hand (#8, #6, #27) and their GraphQL check. That work is API edits, not a diff that
   `/code-check` can read, and it reuses this branch's substitution map. Per #103 the new issue
   goes nowhere in `planning/backlog.md`. #103 closes with this pull request.
2. **#8's stranded claim is released** (mechanism). #8's `in-flight` claim names the branch of
   PR #61, which merged on 2026-11-23, and origin no longer holds that branch. #8 stays open for
   the flip and the release. This move does #8's decisions 2 and 3, so the move's member
   re-check runs with `--skip 8`.
3. **The slimmed lessons go to `research/lessons.md`, regrouped by topic** (mechanism). Each
   "What peek#N added" bullet is moved whole and word for word under a topic heading, with its
   `#N` and date kept in the bullet. Issue-headed sections would make the conventions repo's `research_check.sh`
   flag the file as a log; the repo already accepts a `words` flag. `CLAUDE.md` keeps a pointer
   saying to read the file before a model's plan, a long run, or a review of a write-up, and that
   a branch's new lessons go there, not into `CLAUDE.md`.
4. **Hosts become the CPU they name** ("on the M4 Max"), as `CLAUDE.md` already writes them
   (mechanism). The machine stays the subject of the measurement, and no host name remains.
   Home paths become repo-relative or sibling paths. A private repo's `name#N` or name is
   described in words ("the first-user repo's issue 48"). The map from names to replacements
   names what it replaces, so it is kept beside the terms file in the first-user repo's
   issue 51, never in this repository.
5. **Two things stay, each as an accepted line in the scan's record:**
   - `R/recovery-occupancy.R`'s comment. It is part of occupancy's recovery sources, so editing
     it costs a logged run. #103 says it rides the next move that pays for that run, or waits.
   - The test's placeholder home path. It is a placeholder rather than a login, and the
     test exercises the macOS home form.
6. **`data-raw/records_fdis_compare.R` names the owner's tables, not the first-user repo**
   (mechanism). Its environment variable, named for the first-user repo, becomes `OWNER_TABLES_DIR`, and its log's README records the
   rename.
7. **The scan gains two splits** (mechanism):
   - The `github` surface becomes `github` (current text) and `github_revisions` (earlier
     revisions and renamed titles), so that the flip's step 1 can read what is current.
   - The R&D tracking line in pull request bodies counts as its own kind, `rd_tracking`, instead
     of `private_ref`, because the conventions keep that line on purpose.
8. **The course section moves to private session memory** (decision 4): a file in this
   project's memory folder, with frontmatter (the memory index is generated). The course
   mention in the pkgdown paragraph is reworded to point at that rule.

## Phase 0: Settle the move
- [x] Release #8's stranded claim (`gh api -X DELETE repos/NewGraphEnvironment/peek/issues/8/labels/in-flight`) and say so in a comment on #8
- [x] Before building: `bash "$T/skills/_shared/members_check.sh" <origin> 103 <branch> --batch 13 --skip 8` (T from `<conventions repo>_published_tree`). On a non-zero exit, or any line but `FREE`, build nothing: write the line under `## Open decisions` and stop

## Phase 1: Write as public from here (`--pre-public`)
- [x] Run `/claude-md-init --pre-public` on the branch: `.claude/visibility` set to `pre-public` and tracked, the `.gitignore` negation, then steps 2 to 8 to rebuild the text below the marker as public. Commit on the branch only, never on `main`
- [x] Verify that `check_public_render.sh` passes below the marker, and that the scan's `claude_below` column is 0 for the private kinds

## Phase 2: `CLAUDE.md` above the marker
- [x] Write `research/lessons.md`: a provenance header (`**Verified:**`, `**Issues:**`, `**Produced by:** moved from CLAUDE.md at <sha>`), with every bullet of the 14 "What peek#N added" blocks under topic headings that carry no issue number
- [x] Prove that nothing was lost: a script checks that every bullet removed from `CLAUDE.md` is in `research/lessons.md` (normalised for the provenance appended to it)
- [x] Add the pointer in `CLAUDE.md` and a row in `research/README.md`
- [x] Move the course section to a memory file, then delete it from `CLAUDE.md`
- [x] Reword: the two lines citing the conventions and governance repos' issues, in words; the first-user repo's name and issue in "peek" and "Repository Context"; the course mention in the pkgdown paragraph; the one host line
- [x] Verify that the text above the marker is 30,000 bytes or less, and that `check_public_render.sh --above` flags only `peek#N` lines

## Phase 3: Scrub the tree
- [x] Write the substitution map (scratch, outside the repo) and add it, beside the terms, to the first-user repo's issue 51
- [x] Apply it with a scratch script to `planning/archive/`, `planning/backlog.md`, `research/*.md`, the dependency CSVs (the candidates file and the measured file together, so a re-measure reproduces them), `data-raw/bayesian_alignment_mutate.py`, and `data-raw/records_fdis_compare.R` with its log and README (decision 6). Read every changed line in the diff before committing
- [x] Before editing a log, grep for any md5 or checksum citation of it
- [x] Verify by re-running the probe: the tree's count is 0 for every kind except the two accepted lines (decision 5)

## Phase 4: The scan and its record

(Changed by the Plan review, `review-plan.md`: the new issue is filed first; `rd_tracking` is a
terms-file `exempts` key; the split is probed for double counting and shown red on a saved
fixture; the scan gains a tree-only form; the full scan runs at the last commit before the
archive. Phase 5 adds the pointer's wider trigger, the revisions decision and the merge of
`main`.)

- [x] File the new issue (draft in Phase 5) before `research/public.md`'s flip step names it
- [x] Merge `main`; where `CLAUDE.md` moved, re-run `/claude-md-init` step 5, then the byte count, the render check and the coverage again
- [x] `data-raw/public_scan.py`: add the `github` / `github_revisions` split and the `rd_tracking` kind (decision 7). Show each split red by hand on a planted line, since this script is not a test of `R/`
- [x] Push the branch, fetch the pull-request refs, and run the scan at the branch's HEAD
- [x] Update `research/public.md`:
  - the counts table, with the new columns and kind
  - "What the counts say"
  - the owner's remedy, which settles #8's decision 2
  - the flip's steps 2 and 3, rewritten (the remedy is decided, `--pre-public` is done, and the course section has moved)
  - the accepted lines
  - the header
- [x] Update the places in the first-user repo's issue 51 (a comment: the run, its counts and the map)

## Phase 5: The next piece and the record
- [x] Name the new issue in the archive README
- [x] `CLAUDE.md`: the lessons pointer says to read the file at the start of a branch's work, and that `/compact-prep` and `/planning-archive` write lessons there; one line records the owner's 2026-11-27 decision that earlier revisions stay (except the three deleted by hand); one line says to run the scan's tree-only form before `/planning-archive`
- [x] Comment on the next open issue that pays for an occupancy logged run, if any, that the comment in `R/recovery-occupancy.R` rides it
- [x] Record on #8 (body edit) that decisions 2 and 3 are settled by #103, and that its flip steps stand

**Draft issue: "Before the flip: scrub the current text of issues and pull requests (move 10)"**
- If we do it: the current titles, bodies and comments of the 20 issues and 29 pull requests that hold private names read as public, and the revisions naming the course or #27's survey design are gone.
- If we never do: the flip publishes 123 current lines naming private repos, hosts and home paths.
- The work: apply the map in the first-user repo's issue 51 to current text through the API (each item's before and after kept in scratch and read); you delete the earlier revisions of #8 and #6 that name the course, and of #27's body, in the web UI; then check each through GraphQL `userContentEdits`. Done when the scan's `github` column is 0, except `rd_tracking`.

## Owed at the end
- None in this pull request. The occupancy comment waits on the next logged run (recorded in `research/public.md`), and the revision deletions are in the new issue.

## Validation
- [x] Tests pass (no file under `R/` changes): `test-references.R`, `test-recovery-bundle.R`, `test-peek-package.R`, `test-names.R`, then `devtools::test()` with no live recovery files beyond what CI runs
- [x] `data-raw/bayesian_alignment_check.R` run, since a file it may cite moved
- [x] `/code-check branch` clean
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion, then `/gh-pr-push`, with `Closes #103` and `Relates to #8`

How each change is proved:
- The byte count above the marker, and `check_public_render.sh --above` before and after.
- The bullet-coverage script for the lessons move.
- The scan, run before and after, on the tree (and on `github` / `github_revisions` once split).
- The planted lines for the scan's splits, shown red by hand.
- No bundle digest moves, because nothing under `R/` changes.

This pull request's own text is written as public: no private names, hosts or terms in `planning/`, commits or the pull request body.

