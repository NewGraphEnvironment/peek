## Checklist read
/tmp/peek8_scan/checklist.txt (index) and the headings applied below in ck/code-check.md ("A guard that fails toward pass", "A guard's scope, escape hatches, and remedies", "Verification that reads its own output", "One fact derived twice"); ck/code-check-shell.md ("`gh run list`/`git log` defaults" family); public_scan.py and research/public.md in full; round2fix.diff. Probes: `git rev-list --count origin/gh-pages --not origin/main` (19, matches), /tmp/peek8_scan/hits4.tsv (102 history commits, 205 distinct archive tree lines: match), `git ls-files | file -I` (18 binary tracked files).

## Mechanism
The reader's coverage is assumed to equal the population, so a zero (or a total) is read as "none there" without proof the reader saw the whole set. Rounds 1-10 are instances: a split that saw the wrong boundary, a list cut at a page, 4 of 184 logs, a pattern narrower than its label. The rule that came out of each fix was local; the shared check missing is a statement, per surface, of what the reader did NOT read, plus a positive control for a zero.

## Enumeration
run() calls (all exit loudly via sys.exit unless noted):
- repo_name (git remote get-url): loud. Holds.
- kinds_build: `gh repo list` (loud; floor check guards a short list; only org private repos, `internal` and other owners' private repos are not in the list: scope word "a private repo" is the org's). `shell_list` loud. Holds.
- main: rev-parse, rev-list: loud. Holds.
- history `git log -p`: loud, but it reads only `%H` and `%B`. Author and committer names and emails, tag names and branch names are not scanned, and they become public with the history. Merge commits show no diff. Not stated as unread.
- tree `git ls-tree`, `git show`: loud on failure (except SystemExit re-raised). BUT a file with a NUL in its first 8000 bytes is skipped with `continue`: 18 tracked binary files (rds bundles, png) are counted as zero and the doc never says so. Same in history (git prints "Binary files differ").
- github: `gh api graphql` loud; list pages checked by totalCount; paging by hasNextPage. Not read, not stated: commit comments, labels, milestones, discussions, release notes, wiki, Actions artifacts. The doc's "every issue and pull request with its earlier revisions" is true for what is read.
- actions `gh run list --limit 1000`: loud, but no check that 184 < 1000 (a cut list would be silent). `gh run view --log` caught by `except SystemExit`: named and counted (fix holds; loud but does not stop, which is the deliberate choice). `--log` returns the latest attempt only; earlier attempts of a re-run are unread.
- `with open(args.hits)`, JSON loads of terms: loud.

Quantified claims in research/public.md vs the script:
- line 57 "Nothing is in the Actions logs" and line 101 "Every Actions run's log is read": contradict line 83 (183 of 184 read, one not). 
- line 36-38 "Each was read ... for names that must not be published": binaries and author/committer metadata were not read.
- line 8x "the bar is not met: five of its ten rows": 5 not met of 10, holds. 19 gh-pages-only commits: holds (probed). 102 commits, 205 archive lines: reproduce from hits file; the 245, 102 and 205 totals are distinct counts the script does not print (producer is an uncommitted hits file), the table sums (293) differ by design.
- "a client or project slug 0": no positive control that the pattern can match; untestable here.

## Findings
- **[severity: fragile]** data-raw/public_scan.py:113-114 — a tracked file with a NUL byte is skipped silently, as is binary content in history. 18 tracked binary files (`inst/vignette-data/*.rds`, which carry a `built$machine` host label, and PNGs) are counted as zero in "tree", and research/public.md says the tree was read. Count the skipped files and print and record them (or scan `strings` output). **Rule:** ck/code-check.md, "A guard that fails toward pass".
- **[severity: fragile]** data-raw/public_scan.py:98 — `--format=%x00%H%n%B` omits author/committer name and email, tag and branch names; all publish at the flip and the owner's login is one of the scanned kinds. Add `%an %ae %cn %ce` to the scanned text, or say in public.md that metadata is unread. **Rule:** ck/code-check.md, "A guard's scope, escape hatches, and remedies".
- **[severity: fragile]** research/public.md:57 and :101 — "Nothing is in the Actions logs" and "Every Actions run's log is read" contradict line 83 (one log unread). Say "none of the 183 logs read". **Rule:** ck/code-check.md, "A guard's scope, escape hatches, and remedies" (quantifier words).
- **[severity: fragile]** data-raw/public_scan.py:192 — `--limit 1000` has no truncation check (`len(runs) == 1000` should stop), and `--log` reads only the latest attempt. **Rule:** ck/code-check.md, "A guard that fails toward pass".
- **[severity: fragile]** research/public.md:59-64 — the 102 / 245 / 205 / 2 / 4 figures come from a hits file the script does not summarise, so they cannot be re-derived from the script's printed output (the table sums differ). Have the script print distinct commits and tree lines and the archive share. **Rule:** ck/code-check.md, "One fact derived twice".
