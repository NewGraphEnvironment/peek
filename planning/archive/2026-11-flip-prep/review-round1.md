# Code-check round 1: 8-flip-prep (HEAD dae526e, base origin/main 0086814)

## Checklist read

- code-check-python.md: read in full (nothing in the diff is Python; no rule applies).
- code-check.md: the prose of all fourteen H3s under `## Mechanisms`; in full, "Bare `y`, `n`, ... are booleans in YAML 1.1" and "Documentation Staleness". "A guard that fails toward pass" and "Restore the bug and prove the guard fires" were read for the removed `noindex` job. It is deleted, not changed, so neither applies.
- code-check-shell.md: by heading. The only shell in the diff is the removed job's `run:` block ("An Actions `run:` step with no `shell:` has no `pipefail`", "`a && b || c`"), and both go with the job. Nothing new to check.
- code-check-r.md: by heading. Only YAML and prose changed, so nothing in it applies.

## What was verified (no finding)

- **The workflow parses and runs against the shared workflow.** `.github/workflows/pkgdown.yaml` parses (`yaml::read_yaml`). Its one remaining job sets `permissions: contents: write`, `uses: ...r-pkgdown.yaml@v1` and `with: deploy: true`, and `deploy` is a declared boolean input of `NewGraphEnvironment/flows` r-pkgdown.yaml@v1. Nothing else had `needs: noindex`.
- **`_pkgdown.yml` still builds.** It parses, and `pkgdown::check_pkgdown()` on an export of HEAD prints "No problems found". `template:` keeps `bootstrap: 5`, and the empty `params:` was removed along with its key.
- **Turning llm-docs on does not trip the shared root-page gate.** `pkgdown::build_llm_docs()` (pkgdown 2.2.0) ran on a copy of the deployed `gh-pages` tree with HEAD's `_pkgdown.yml`. It wrote `404.md`, `authors.md`, `index.md`, `LICENSE.md` and `LICENSE-text.md` at the root, plus `llms.txt`. Every root basename is in the default `allowed-pages` list, and `llms.txt` is neither `.html` nor `.md`, so the gate does not read it. 37 `.md` files were written for 40 `.html` with no error.
- **Nothing else reads the removed lines or the job.** No test, `data-raw/` script or vignette names `noindex` or `llm-docs`. The only mentions are `research/public.md`'s flip steps, which are instructions, and `research/recovery.md:647`, which is past tense and still true.
- **The `public` marker on a still-private repo opens no gap.** The conventions repo's `gh_repo_text_visibility` treats `public` and `pre-public` alike. `private_refs.sh` reads which repos are private from GitHub, not from the marker. The `--public-clean` pre-flight in `/claude-md-init` refuses only on `--pre-public`. `.Rbuildignore` keeps `^\.claude$`, `.gitignore` does not ignore `.claude/`, and both `.claude` files are tracked.
- **The merge-then-flip window.** The site deploys indexed and with `llms.txt` while the repo is still private, which is intended. Until the flip, the README's token-free `pak::pak()` line and the site's links to github.com fail for outside readers. The window is short and is expected.

## Findings

- **[severity: fragile]** `research/public.md:5`, `:7`, `:50-51`, the bar table's reader and release rows (`:25`, `:27`) — the research file this branch's new `CLAUDE.md` opening cites as the authority now contradicts what the branch does.
  - Line 7: "peek stays private until it releases something well tested". Line 5's status: "the bar is not met ... nothing has been flipped".
  - Lines 50-51: "From 2026-11-29 `.claude/visibility` reads `pre-public`". HEAD sets it to `public`.
  - The reader row still reads "not met". The release row "waits on every row above".
  - #8's body, decision 4 (owner, 2026-11-30), says only a tagged release remains, cut at or after the flip. The file does not carry that.
  - Once this merges and the owner flips, the durable verdict says the flip has not happened and could not have. The new `CLAUDE.md` line 4 ("public since the flip (#8: the bar a release clears first, `research/public.md`)") then sends readers to it.
  - Fix: update the status line, line 7, lines 50-51 and the reader and release rows to decision 4 and the flip steps this branch completes. That can be this branch or the flip's follow-up, but say which.
  - **Rule:** code-check.md, "Documentation Staleness". The CLAUDE.md research convention ("When code changes a behaviour a research file describes, grep `research/` for the sentence") applies too.

- **[severity: fragile]** `NEWS.md:29` — the unreleased development section, which is published on the site's news page and becomes the first release's notes, says "`.claude/visibility` reads `pre-public`". After this branch it reads `public`, so the first release would describe a state that ended before it.
  - Fix: reword the bullet so it is not a present-tense claim about the marker, or add the flip to it.
  - **Rule:** code-check.md, "Documentation Staleness".

- **[severity: fragile]** `CLAUDE.md:48-49` — "the site was published from 2026-11-15, peek#3". 2026-11-15 is the date the owner decided, from the old text "(owner, 2026-11-15, peek#3)", not the date the site was published.
  - `gh-pages` begins with "Initial gh-pages commit" at 2026-11-16T14:00:45Z, deployed from `9a327c3` right after PR #16 merged (2026-11-16T13:58Z). `noindex` was added in `65966c5`, so the site was never published without it.
  - Fix: "published from 2026-11-16" or "(owner, 2026-11-15, peek#3)".
  - **Rule:** none (a sentence the branch wrote that is untrue).

- **[severity: fragile]** `dev/dev.R:14` — "The repo stays private, and Pages from a private repo is public." The branch removed every other present-tense claim that the repo is private, but this public-tree comment still says it.
  - Fix: past tense ("The repo was private at setup...").
  - **Rule:** code-check.md, "Documentation Staleness".

No bug or security finding: the workflow, the pkgdown config and the markers are sound.
