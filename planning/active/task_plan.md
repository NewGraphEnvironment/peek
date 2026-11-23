# Task: Going public: the bar a release clears first, and the steps of the flip (#8)

**If we do it:** peek goes public only after a release that shows its outputs are valid, and the
flip publishes nothing we meant to keep private. **If we never do:** "private until well tested"
has no test, and the flip is improvised the day someone needs it.

peek is private until "it releases something well tested that sets a high bar for showing its
outputs are valid" (owner, 2026-11-14, in the private first-user repo's step 7). Nothing says
what clears that bar, or what the flip involves.

## Decided at the gate

No plan gate ran in this pane: the coordinator dispatched the park, and its plan gate reads this
file and `review-plan.md`. The phases are a draft from exploration on 2026-11-23 (UTC), revised
by the Plan review (`review-plan.md`, 22 findings: 2 blockers). The questions only the owner can
answer are under `## Open decisions`.

Mechanism, decided in the plan:

- **The ledger is prose in `research/public.md`, not a script.** Most bar items need judgment (a
  literature read, differences "explained"); each row names the artifact it was judged from.
- **The review records counts, never the hits.** `research/`, `planning/`, issues and PR bodies of
  this repo all become public at the flip. The hit list goes into one new issue in the private
  first-user repo (the one the owner's 2026-11-14 decision lives in). In this repo it is
  referred to only as "an issue in the private first-user repo": no repo name, no number, no link.
- **The literature check is split into its own issue** (filed in Phase 3): every method's
  references and each article read against knowledge's `statistics` store (knowledge#216 closed
  2026-11-17; knowledge is public), with #18's six rows `outside the books`, #14's closure and
  unseen species, and #23's penalty. (Review finding 2 on the Open decisions: mechanism.)
- **The real-tables check needs no new text**: #25 (step 5), #26 (step 4), #27 (step 3) and #28
  (step 3) each already compare their reader's output with the current tables. The ledger cites
  them. (The review said #26 lacked it; `gh issue view 26` shows step 4 does.)
- **#8 stays open after this PR** (`Relates to #8`): the flip is its last deliverable.
- **This PR fixes no standing hit.** It measures and records; the remedy for every kind is the
  owner's (Open decision 2), so the PR stays one reviewable change (review 16).

Found while exploring (2026-11-23, each confirmed by the review):

- Models: #3, #11, #12, #13 closed; #14 open (in flight). #2 closed; readers #25 to #29 open.
- `DESCRIPTION`: Version 0.0.0.9000; Imports `chk`, `stats`, `utils`; Suggests `activity`,
  `bookdown`, `FSA`, `ggplot2`, `knitr`, `overlap`, `rmarkdown`, `testthat`, `unmarked`; no
  `Remotes:`, no chef, no crate. No tags exist.
- Private repos named in this repo's text: soul, the first-user repo, chef, flick (all PRIVATE by
  `gh repo view`). The issue's "waits on chef" does not apply today.
- The private condition is stated in: `README.md:29-30` (line 30 also holds "peek is under active
  development…", which stays: the sentence is rewritten, not dropped); `_pkgdown.yml:3-8` and
  `:12`; `.github/workflows/pkgdown.yaml:1-2`, `:22-26`, `:44`, `:49-54`; `CLAUDE.md:3-5`,
  `:27-35`, and the course section at `:321` (above the marker; `/claude-md-init --public-clean`
  rebuilds only below it, and also writes `.claude/settings.json` and `.gitignore`).
- `.claude/visibility` reads `internal`.
- The issue holds eight identical dispatch-claim comments about 2 min 17 s apart, 06:32 to
  06:49 UTC 2026-11-23: a dispatch loop re-claimed it. Reported to the owner, not built here.

## Open decisions

1. **Scope now.** The umbrella (#9) lists #8 last, and most of its bar cannot clear today.
   - (a, recommended) **A readiness PR now:** the ledger, the review of what becomes public, the
     literature-check issue, and #8's body rewritten once. #8 stays open for the flip.
   - (b) **Put #8 back:** release the claim, build nothing, dispatch it again after #14 and the
     readers merge. Costs nothing now; any history problem is found at the flip.
2. **Remedies, decided after Phase 2's counts.** Not decided by the plan; the counts go to the
   owner with these options per kind:
   - git history (pushed commits, `refs/pull/*`, gh-pages): rewrite with `git filter-repo`
     (every SHA cited in `planning/archive/` changes), publish a fresh repo with squashed history,
     or accept;
   - GitHub text (titles, bodies, comments, edit history): refile the issue, delete old
     revisions one by one in the web UI, or accept;
   - standing names in the tree (the first-user repo's name, host names, the course): rewrite in
     a follow-up PR, or accept as harmless.
3. **`/claude-md-init --pre-public` now?** It makes every writer treat peek as public from today,
   so the flip shrinks and no new hit is added; it drops the internal conventions from
   `CLAUDE.md` while the repo is still private. (a) run it in a follow-up after this PR; (b) not
   until the flip.

## Phase 1: The ledger, `research/public.md`

- [ ] Write `research/public.md`: header `**Verified:** <date> · **Issues:** #8, #9 ·
      **Produced by:** the commands in "How the review was made"`, then one row a bar item with
      what clears it, its state, the artifact, and what it waits on:
  - recovery, one row a model: `research/recovery.md`'s section and the bundle
    `inst/vignette-data/recovery_{occupancy,multiscale,removal,overlap}.rds`, and #14's when it
    merges, against the bar from #3's gate;
  - the literature check: the issue Phase 3 files;
  - the real tables: #25 step 5, #26 step 4, #27 step 3, #28 step 3;
  - every guard shown red: met only by one full `data-raw/recovery_mutate.R` run at a named SHA
    after #14 merges, its log path named, and each test on its "no row turned red" list tied to
    a reason in `research/recovery.md` (the per-model logs under `data-raw/logs/recovery_run/`
    are not that run);
  - a release tagged with NEWS: by `/gh-pr-merge`'s release bookkeeping; the version is the
    owner's;
  - every dependency public, "public" meaning on CRAN or in a public repo: each Imports and
    Suggests package checked on CRAN (`research/dependencies.csv` has no visibility for
    `overlap` and no row for `bookdown`, `ggplot2`, `knitr`, `rmarkdown`, `testthat`).
- [ ] Add the file to `research/README.md`'s index.

## Phase 2: What becomes public

Run every scan after Phase 1's file and the planning files are written, and again in Phase 3.

- [ ] Ref set: `git fetch origin '+refs/pull/*/head:refs/remotes/origin/pr/*'`, then scan
      `git log -p --remotes=origin --tags` (not `--all`: that takes the shared stash and unpushed
      local branches). Record the commit count and the SHA of `origin/main`. This covers
      gh-pages and the remote branches.
- [ ] Kinds, each counted separately: the three forms of soul's `private_refs.sh` (URL, `name#N`,
      bare name), read from its private-repo list at a recorded soul SHA and date (record the
      list's size, never its names); host names, from the tailnet hostnames in `CLAUDE.md`'s
      infrastructure section, counted unless inside a CPU or OS string (`Apple M[0-9]`,
      `apple-m[0-9]-`); the camera-trap course and its instructor; `/Users/` and the owner's login
      name; client or project slugs (`<client>_<region>_<year>`). Also run soul's
      `check_public_render.sh --above CLAUDE.md` for the text above the marker.
- [ ] GitHub text: through GraphQL, titles, bodies, comments, review comments, `userContentEdits`
      and `RenamedTitleEvent`s of every issue and PR (42 issues and 17 PRs on 2026-11-23), with
      the same kinds. Known hits already: #25 names a host; #25 and #28 cite the first-user repo;
      #8 cites it and soul.
- [ ] Actions: count the run logs (`gh run list`), and grep a sample of the newest per workflow.
- [ ] Write the counts by kind and surface into `research/public.md` ("How the review was made":
      commands, soul SHA, date, list size). Put the hit list in one new issue in the private
      first-user repo.

## Phase 3: The flip, written as steps checked against the files

- [ ] Add "The flip" to `research/public.md`, in this order: (1) re-run Phase 2 at the flip SHA;
      go on only on zero hits or hits the owner accepted; (2) the GitHub-text remedy for every
      issue and PR, #8 included; (3) rewrite or move the `CLAUDE.md` text above the marker
      (`:3-5`, `:27-35`, `:321`), then `/claude-md-init --public-clean` (it also writes
      `.claude/settings.json` and `.gitignore`, and sets `.claude/visibility`); (4) remove
      `noindex: true` and `llm-docs: false` with their comments from `_pkgdown.yml`, and the
      `noindex` job with its comments and `needs:` from `.github/workflows/pkgdown.yaml`,
      together; (5) rewrite `README.md:29-30`; (6) delete merged remote branches; review or delete
      Actions logs; (7) the owner flips it: `gh repo edit NewGraphEnvironment/peek --visibility
      public`; (8) then the release, Zenodo (its GitHub integration archives public repos'
      releases; check before relying on it), `Config/DOI`, `/citation-cff`; (9) peek's row in
      soul's `ecosystem.yml`, a PR in soul.
- [ ] File the literature-check issue (Decided at the gate), its body free of private names.
- [ ] Rewrite #8's body once: the bar as the ledger's rows, "waits on" corrected (no chef, no
      crate today), the flip pointing at the ledger, the literature issue's number, no private
      repo named.
- [ ] Clean the planning files of private names (this file's first-user repo reference is in
      words already; check `progress.md` and `findings.md`, whose copy of #8's body names private
      repos) before `/planning-archive`, since `planning/archive/` becomes public.

## Validation

- [ ] Tests pass (no `R/` change is planned; run the suite only if a file it reads changes)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] `private_refs.sh . origin/main HEAD` exits 0 (added 0), and a read of the added lines for
      course, host and login words finds none
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: every ledger row names an artifact a reader can open; the scan's
commands, soul SHA and date are in the ledger, so a re-run gives the counts again; the flip's
lines are checked by `grep -n` against the files at the commit the ledger names.
